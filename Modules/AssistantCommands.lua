-- PoE2 assistant (U06): commands from the in-game assistant, the reverse of
-- AssistantLiveBuild.lua. The assistant's backend writes
-- <user dir>/Assistant/commands/<pid>.json (renamed into place whole):
--   {"protocol":"pob-command/1","seq":N,"command":"add-item","item_text":"..."}
-- PoB takes the file (deletes it), runs the command and writes
-- <pid>.result.json with the same seq:
--   {"protocol":"pob-command/1","seq":N,"status":"added"|"exists"|"error",...}
-- "add-item" adds the item to the build's item list without equipping it and
-- selects it there; the build becomes unsaved and is never written here.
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

local function run(build, request)
	if type(request) ~= "table" or request.protocol ~= PROTOCOL or type(request.seq) ~= "number" then
		return nil
	end
	local result
	if request.command == "add-item" and type(request.item_text) == "string" then
		local ok, value = pcall(addItem, build, request.item_text)
		result = ok and value or { status = "error", code = "add-failed", message = "PoB 加入装备时出错：" .. tostring(value) }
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
