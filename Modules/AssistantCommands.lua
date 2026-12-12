-- PoE2 assistant (U06): commands from the in-game assistant, the reverse of
-- AssistantLiveBuild.lua. The assistant's backend writes
-- <user dir>/Assistant/commands/<pid>.json (renamed into place whole):
--   {"protocol":"pob-command/1","seq":N,"command":"add-item","item_text":"..."}
-- PoB takes the file (deletes it), runs the command and writes
-- <pid>.result.json with the same seq:
--   {"protocol":"pob-command/1","seq":N,"status":"added"|"exists"|"error",...}
-- "add-item" adds the item to the build's item list without equipping it and
-- selects it there; the build becomes unsaved and is never written here.
-- "replace-item" (M12) also equips it in the slot the overlay names
-- ({"slot":"Ring 1",...}; also "Weapon 1 Swap", "Jewel <node>") with one undo state for both, so Ctrl+Z on the
-- items tab puts the previous item back and takes the new one off the list:
--   {"status":"replaced"|"equipped"|"error","itemId","slot","previous"}
-- "equipped": the same item already is in that slot (nothing changed).
--
-- SimpleGraphic stops running frames while the window is in the background
-- (ui_main.cpp Frame) unless a Lua coroutine is suspended, so while a build is
-- open we keep one suspended coroutine, and in the background sleep between
-- frames so PoB runs about 4 frames a second.
local dkjson = require("dkjson")

local C = { }

local PROTOCOL = "pob-command/1"
local POLL_MS = 250
local BACKGROUND_SLEEP_MS = 250

local ffi
local function windowsFfi()
	if ffi == nil then
		local ok, lib = pcall(require, "ffi")
		ffi = ok and lib.os == "Windows" and lib or false
		if ffi then
			pcall(ffi.cdef, [[
				void* GetForegroundWindow(void);
				unsigned long GetWindowThreadProcessId(void* window, unsigned long* pid);
				unsigned long GetCurrentProcessId(void);
				void Sleep(unsigned long ms);
			]])
		end
	end
	return ffi
end

local function processId()
	local ok, lib = pcall(require, "ffi")
	if not ok then
		return nil
	end
	if lib.os == "Windows" then
		pcall(lib.cdef, "unsigned long GetCurrentProcessId(void);")
		return tonumber(lib.C.GetCurrentProcessId())
	end
	pcall(lib.cdef, "int getpid(void);")
	return tonumber(lib.C.getpid())
end

-- The real application only (as AssistantLiveBuild.lua); tests set the global
-- assistantCommandDir to run commands in a headless engine.
local function isApplication()
	return debug.getinfo(GetTime, "S").what == "C"
end

local function paths()
	if C.request == nil then
		local dir = assistantCommandDir
		if not dir and isApplication() and main.userPath then
			dir = main.userPath .. "Assistant/commands/"
			MakeDir(main.userPath .. "Assistant")
			MakeDir(dir)
		end
		local pid = dir and processId()
		C.request = pid and (dir .. pid .. ".json") or false
		C.result = pid and (dir .. pid .. ".result.json") or false
	end
	return C.request or nil, C.result
end

local function writeResult(path, result)
	result.protocol = PROTOCOL
	local temp = path .. ".tmp"
	local file = io.open(temp, "wb")
	if not file then
		return
	end
	file:write(dkjson.encode(result))
	file:close()
	os.remove(path) -- Windows cannot rename over an existing file
	os.rename(temp, path)
end

local function selectItem(itemsTab, itemId)
	local list = itemsTab.controls.itemList
	if not list then
		return
	end
	list:UpdateList()
	for index, id in ipairs(list.list) do
		if id == itemId then
			list:SelectIndex(index)
			return
		end
	end
	list.selValue = itemId
end

local function addItem(build, text)
	local itemsTab = build.itemsTab
	local item = new("Item"):Item(text)
	if not item.base then
		return { status = "error", code = "unknown-base", message = "PoB 不认识这件装备的基底，无法加入" }
	end
	local raw = item:BuildRaw()
	for _, id in ipairs(itemsTab.itemOrderList) do
		local existing = itemsTab.items[id]
		if existing and existing:BuildRaw() == raw then
			selectItem(itemsTab, id)
			return { status = "exists", itemId = id }
		end
	end
	itemsTab:AddItem(item, true) -- noAutoEquip
	itemsTab:PopulateSlots()
	itemsTab:AddUndoState() -- marks the build unsaved
	build.buildFlag = true
	selectItem(itemsTab, item.id)
	return { status = "added", itemId = item.id }
end

-- The item in the list with the same raw text, or the new item added to it.
local function findOrAdd(itemsTab, item)
	local raw = item:BuildRaw()
	for _, id in ipairs(itemsTab.itemOrderList) do
		local existing = itemsTab.items[id]
		if existing and existing:BuildRaw() == raw then
			return existing, false
		end
	end
	itemsTab:AddItem(item, true) -- noAutoEquip: equipped below, in the named slot only
	return item, true
end

local function itemSummary(item)
	if not item then
		return nil
	end
	return { name = item.name, title = item.title, baseName = item.baseName, rarity = item.rarity }
end

local function replaceItem(build, text, slotName)
	local itemsTab = build.itemsTab
	local slot = type(slotName) == "string" and itemsTab.slots[slotName]
	if not slot then
		return { status = "error", code = "unknown-slot", message = "PoB 没有这个槽位：" .. tostring(slotName) }
	end
	local item = new("Item"):Item(text)
	if not item.base then
		return { status = "error", code = "unknown-base", message = "PoB 不认识这件装备的基底，无法替换" }
	end
	-- Weapon swap slots count while the items tab shows the other weapon set;
	-- other slots must be in use (Ring 3 needs its passive, for example).
	-- Socket visibility is refreshed when the items tab draws; PoB may be on
	-- another tab, so refresh it here as the trial engine does.
	if slot.nodeId then
		itemsTab:UpdateSockets()
	end
	if not slot.weaponSet and not slot:GetProperty("shown") then
		return { status = "error", code = "slot-unavailable", message = "当前 BD 没有启用这个槽位，无法替换" }
	end
	if not itemsTab:IsItemValidForSlot(item, slotName) then
		return { status = "error", code = "slot-mismatch", message = "这件装备不能放进这个槽位" }
	end
	local previous = itemsTab.items[slot.selItemId]
	local target, added = findOrAdd(itemsTab, item)
	if previous and previous.id == target.id then
		selectItem(itemsTab, target.id)
		return { status = "equipped", itemId = target.id, slot = slotName }
	end
	slot:SetSelItemId(target.id)
	-- As PoB's own equipping (ItemsTab:EquipItemInSet): a two-handed weapon
	-- takes the off hand item off.
	local offHand = slot.weaponSet and itemsTab.slots[slotName:gsub("Weapon 1", "Weapon 2")]
	local displaced
	if offHand and offHand ~= slot and itemsTab.items[offHand.selItemId]
			and not itemsTab:IsItemValidForSlot(itemsTab.items[offHand.selItemId], offHand.slotName) then
		displaced = itemSummary(itemsTab.items[offHand.selItemId])
		displaced.slot = offHand.slotName
		offHand:SetSelItemId(0)
	end
	itemsTab:PopulateSlots()
	itemsTab:AddUndoState() -- one state for list and slot; marks the build unsaved
	build.buildFlag = true
	selectItem(itemsTab, target.id)
	return { status = "replaced", itemId = target.id, slot = slotName, added = added,
		previous = itemSummary(previous), displaced = displaced }
end

local function run(build, request)
	if type(request) ~= "table" or request.protocol ~= PROTOCOL or type(request.seq) ~= "number" then
		return nil
	end
	local result
	if request.command == "add-item" and type(request.item_text) == "string" then
		local ok, value = pcall(addItem, build, request.item_text)
		result = ok and value or { status = "error", code = "add-failed", message = "PoB 加入装备时出错：" .. tostring(value) }
	elseif request.command == "replace-item" and type(request.item_text) == "string" then
		local ok, value = pcall(replaceItem, build, request.item_text, request.slot)
		result = ok and value or { status = "error", code = "replace-failed", message = "PoB 替换装备时出错：" .. tostring(value) }
	else
		result = { status = "error", code = "unknown-command", message = "PoB 不认识这个命令：" .. tostring(request.command) }
	end
	result.seq = request.seq
	return result
end

-- Takes and runs a pending command; returns the result written, if any.
function C.Poll(build)
	local requestPath, resultPath = paths()
	if not requestPath then
		return nil
	end
	local file = io.open(requestPath, "rb")
	if not file then
		return nil
	end
	local text = file:read("*a")
	file:close()
	os.remove(requestPath)
	local result = run(build, dkjson.decode(text))
	if result then
		writeResult(resultPath, result)
	end
	return result
end

-- Called every build frame.
function C.Frame(build)
	if not isApplication() then
		C.Poll(build) -- headless tests drive frames themselves
		return
	end
	if not paths() then
		return
	end
	if not C.keepAwake then
		C.keepAwake = coroutine.create(function()
			while true do
				coroutine.yield()
			end
		end)
		coroutine.resume(C.keepAwake)
	end
	local now = GetTime()
	if not C.lastPoll or now - C.lastPoll >= POLL_MS or now < C.lastPoll then
		C.lastPoll = now
		C.Poll(build)
	end
	local lib = windowsFfi()
	if lib then
		local pid = ffi.new("unsigned long[1]")
		lib.C.GetWindowThreadProcessId(lib.C.GetForegroundWindow(), pid)
		if pid[0] ~= lib.C.GetCurrentProcessId() then
			lib.C.Sleep(BACKGROUND_SLEEP_MS)
		end
	end
end

-- Called when the build closes: the build list does not need background frames.
function C.Close()
	C.keepAwake = nil
end

return C
