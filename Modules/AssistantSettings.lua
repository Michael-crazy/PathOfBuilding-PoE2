-- PoE2 assistant (U03): the "Assistant" group in the Options popup.
--
-- The in-game assistant (Exiled Exchange 2) keeps its settings in
-- <data dir>/apt-data/config.json; that file stays the only source of truth.
-- PoB reads it to show the current values, and writes the values the user
-- changed to pob-settings-request.json next to it. The running assistant
-- applies the request the same way its own settings window saves (hotkeys are
-- re-registered at once) and deletes the file; a request left while the
-- assistant is not running is applied when it next starts. The assistant
-- rewrites assistant-status.json every 2 seconds while it runs.
--
-- <data dir> is %APPDATA%\exiled-exchange-2, or POE2_ASSISTANT_DATA_DIR
-- (tests; the assistant then runs with --user-data-dir=<same dir>).
--
-- To add a setting, add one entry to S.settings below. `path` is a top-level
-- key of the assistant's config, or "widget:<wmType>.<key>" for a key of one
-- of its widgets. A key missing from config.json (an older assistant wrote
-- the file before its upgrade added the key) shows the entry's `default`;
-- a change is saved the usual way and the assistant applies it to its
-- upgraded config. Only entries without a `default` are hidden then.
local dkjson = require("dkjson")
local terms = LoadModule("Modules/AssistantTerms")

local S = { }

local chinese = os.getenv("POE2_ASSISTANT_LOCALE") == "zh-CN"
local function uiLabel(english, simplifiedChinese)
	return chinese and simplifiedChinese or english
end

local REQUEST_PROTOCOL = "pob-settings/1"
local STALE_SECONDS = 6 -- the assistant writes its status every 2 seconds

-- kind: "hotkey" (modifiers + key, `required` = cannot be cleared),
-- "holdHotkey" (price check: Ctrl or Alt held + one key; `path` is the key,
-- `holdPath` the held modifier), "bool", "choice" (`choices` = { value, label }),
-- "number" (a number box; empty = 0, which the assistant reads as "not set").
-- `default` is the assistant's own default, shown before it has ever run and
-- while its config.json does not have the key yet.
S.settings = {
	{ id = "evaluateKey", kind = "hotkey", path = "widget:assistant-eval.hotkey", default = "Ctrl + Shift + D",
		label = uiLabel("Evaluate item:", "装备评估快捷键："),
		tooltip = uiLabel("Copies the item under the mouse in game and evaluates it against the build open in PoB.", "在游戏里复制鼠标所指的装备，按 PoB 当前打开的 BD 评估。") },
	-- M08a: evaluate the item text already on the clipboard (key name as in the assistant's config).
	{ id = "evaluateClipboardKey", kind = "hotkey", path = "widget:assistant-eval.clipboardHotkey", default = "Ctrl + Shift + V",
		label = uiLabel("Evaluate clipboard item:", "评估剪贴板装备快捷键："),
		tooltip = uiLabel("Evaluates the item text already on the clipboard, without copying again.", "直接评估剪贴板里已有的装备文本，不再复制。") },
	-- U06: add the item under the mouse (or the market copy on the clipboard) to the item list open in PoB.
	{ id = "addToPobKey", kind = "hotkey", path = "widget:assistant-eval.addToPobHotkey", default = "Ctrl + Shift + A",
		label = uiLabel("Add item to PoB:", "加入 PoB 快捷键："),
		tooltip = uiLabel("Adds the item under the mouse, or the item copied in the market, to the item list of the build open in PoB. It is not equipped and the build is not saved.", "把鼠标所指的装备（或市集复制的装备）加入 PoB 当前 BD 的装备列表；不会穿上，也不会自动保存 BD。") },
	{ id = "priceCheckKey", kind = "holdHotkey", path = "widget:price-check.hotkey", holdPath = "widget:price-check.hotkeyHold", default = "Ctrl + D",
		label = uiLabel("Price check:", "查价快捷键："),
		tooltip = uiLabel("Hold Ctrl or Alt and press one key.", "按住 Ctrl 或 Alt 再按一个键。") },
	{ id = "overlayKey", kind = "hotkey", path = "overlayKey", required = true, default = "Shift + Space",
		label = uiLabel("Show overlay:", "打开浮层快捷键：") },
	-- M08a: evaluate items copied from the trade site automatically.
	{ id = "watchClipboard", kind = "bool", path = "widget:assistant-eval.watchClipboard", default = true,
		label = uiLabel("Auto-evaluate trade copies:", "自动评估市集复制的装备："),
		tooltip = uiLabel("When an item is copied in game, evaluate it without pressing a hotkey.", "在游戏里复制装备（如市集的“复制”）后自动评估，不用按快捷键。") },
	-- M08b: value for money in the evaluation overlay.
	{ id = "valueCurrency", kind = "choice", path = "widget:assistant-eval.valueCurrency", default = "divine",
		label = uiLabel("Value per 1:", "性价比按每 1 个："),
		tooltip = uiLabel("The overlay shows the DPS % and effective life an item adds per 1 of this currency.", "评估浮层显示每花 1 个该通货带来的 DPS 百分比和有效生命提升。"),
		choices = { { "divine", uiLabel("Divine Orb", "神圣石") }, { "exalted", uiLabel("Exalted Orb", "崇高石") }, { "chaos", uiLabel("Chaos Orb", "混沌石") } } },
	-- M08b: Tencent rates typed in; since M08 only the backup of the rates the assistant
	-- fetches from poecurrency.top (shown above them, see TencentRatesLines).
	{ id = "tencentExaltedPerDivine", kind = "number", path = "widget:assistant-eval.tencentExaltedPerDivine", default = 0,
		label = uiLabel("Tencent backup: 1 Divine = Exalted:", "国服后备汇率 1 神圣石 = 崇高石："),
		tooltip = uiLabel("Used only while the assistant has no rates from poecurrency.top or they are more than 24 hours old. Exalted Orbs per Divine Orb on the Tencent server. Empty = not set.", "只在助手取不到 poecurrency.top 的国服汇率、或汇率超过 24 小时未更新时使用。腾讯服 1 个神圣石换多少崇高石，留空表示未填写。") },
	{ id = "tencentChaosPerDivine", kind = "number", path = "widget:assistant-eval.tencentChaosPerDivine", default = 0,
		label = uiLabel("Tencent backup: 1 Divine = Chaos:", "国服后备汇率 1 神圣石 = 混沌石："),
		tooltip = uiLabel("Used only without current rates from poecurrency.top. Chaos Orbs per Divine Orb on the Tencent server. Empty = not set.", "只在没有 poecurrency.top 的当前汇率时使用。腾讯服 1 个神圣石换多少混沌石，留空表示未填写。") },
	{ id = "tencentDivinePerMirror", kind = "number", path = "widget:assistant-eval.tencentDivinePerMirror", default = 0,
		label = uiLabel("Tencent backup: 1 Mirror = Divine:", "国服后备汇率 1 魔镜 = 神圣石："),
		tooltip = uiLabel("Used only without current rates from poecurrency.top. Divine Orbs per Mirror of Kalandra on the Tencent server. Empty = not set.", "只在没有 poecurrency.top 的当前汇率时使用。腾讯服 1 个卡兰德的魔镜值多少神圣石，留空表示未填写。") },
	-- M09a: the trade-site browser extension asks the assistant on this computer.
	{ id = "webPreview", kind = "bool", path = "widget:assistant-eval.webPreview", default = true,
		label = uiLabel("Trade site preview:", "网页市集预览："),
		tooltip = uiLabel("Let the browser extension show the evaluation next to each result on the trade site. Only the extension is answered, on this computer.", "允许浏览器扩展在国际服网页市集的每条结果旁显示试算。只回应本机的助手扩展，不改 BD。") },
	{ id = "webPreviewPort", kind = "number", path = "widget:assistant-eval.webPreviewPort", default = 37428,
		label = uiLabel("Trade site preview port:", "网页预览端口："),
		tooltip = uiLabel("Port on 127.0.0.1 the extension connects to (1024-65535). Change it in the extension's options too.", "扩展连接的本机端口（1024–65535），改了要在扩展的选项里改成同一个。") },
	{ id = "followGame", kind = "bool", path = "followGame", default = true,
		label = uiLabel("Server and language follow the game:", "服务器和语言跟随游戏："),
		tooltip = uiLabel("Detect the server and client language from the running game. Turn off to choose them below.", "按正在运行的游戏自动识别服务器和客户端语言。关闭后用下面两项手动选择。") },
	{ id = "realm", kind = "choice", path = "realm", default = "pc-ggg", disabledBy = "followGame",
		label = uiLabel("Server:", "服务器："),
		choices = { { "pc-ggg", uiLabel("International", "国际服") }, { "pc-tencent", uiLabel("Tencent (China)", "腾讯服") }, { "pc-garena", uiLabel("Garena (Taiwan)", "Garena 台服") } } },
	{ id = "language", kind = "choice", path = "language", default = "en", disabledBy = "followGame",
		label = uiLabel("Game language:", "游戏语言："),
		choices = { { "en", uiLabel("English", "英文") }, { "cmn-Hant", uiLabel("Traditional Chinese", "繁体中文") }, { "ru", uiLabel("Russian", "俄文") },
			{ "ko", uiLabel("Korean", "韩文") }, { "ja", uiLabel("Japanese", "日文") }, { "de", uiLabel("German", "德文") },
			{ "es", uiLabel("Spanish", "西班牙文") }, { "pt", uiLabel("Portuguese (Brazil)", "葡萄牙文（巴西）") }, { "fr", uiLabel("French", "法文") } } },
	{ id = "fontSize", kind = "choice", path = "fontSize", default = 16,
		label = uiLabel("Overlay font size:", "浮层字号："),
		choices = { { 12, "12" }, { 13, "13" }, { 14, "14" }, { 15, "15" }, { 16, "16" }, { 17, "17" }, { 18, "18" }, { 20, "20" }, { 22, "22" }, { 24, "24" } } },
	{ id = "overlayBackgroundClose", kind = "bool", path = "overlayBackgroundClose", default = true,
		label = uiLabel("Click background to return to game:", "点击浮层背景回到游戏：") },
	{ id = "hideOverlayOnBlur", kind = "bool", path = "hideOverlayOnBlur", default = false,
		label = uiLabel("Hide overlay when it loses focus:", "浮层失去焦点时完全隐藏："),
		tooltip = uiLabel("Instead of making it transparent.", "而不是变为半透明。") },
	{ id = "restoreClipboard", kind = "bool", path = "restoreClipboard", default = false,
		label = uiLabel("Restore clipboard after copying:", "复制装备后恢复剪贴板：") },
}

---------------------------------------------------------------------------
-- Files

function S.DataDir()
	local dir = os.getenv("POE2_ASSISTANT_DATA_DIR")
	if not dir or dir == "" then
		local appData = os.getenv("APPDATA")
		dir = appData and (appData .. "/exiled-exchange-2") or nil
	end
	return dir and (dir:gsub("[\\/]$", "") .. "/apt-data/") or nil
end

local function readFile(path)
	local file = path and io.open(path, "rb")
	if not file then
		return nil
	end
	local text = file:read("*a")
	file:close()
	return text
end

local function readJson(path)
	local text = readFile(path)
	if not text then
		return nil
	end
	local value = dkjson.decode(text, 1, dkjson.null)
	return type(value) == "table" and value or nil
end

-- Returns the object that holds a path's key, and the key.
local function locate(config, path)
	local wmType, key = path:match("^widget:([^.]+)%.(.+)$")
	if not wmType then
		return config, path
	end
	for _, widget in ipairs(type(config.widgets) == "table" and config.widgets or { }) do
		if type(widget) == "table" and widget.wmType == wmType then
			return widget, key
		end
	end
	return nil, key
end

-- Value of a path in the assistant's config: (true, value) with value nil for
-- JSON null, or false when the config has no such key.
function S.GetValue(config, path)
	local holder, key = locate(config, path)
	if type(holder) ~= "table" then
		return false
	end
	local value = holder[key]
	if value == nil then
		return false
	end
	if value == dkjson.null then
		return true, nil
	end
	return true, value
end

function S.ReadConfig(dir)
	dir = dir or S.DataDir()
	return dir and readJson(dir .. "config.json")
end

-- Current values by setting id; nil config = assistant never ran (defaults).
function S.ReadValues(config)
	local values, present = { }, { }
	for _, setting in ipairs(S.settings) do
		if config then
			local found, value = S.GetValue(config, setting.path)
			if found and setting.kind == "holdHotkey" then
				local holdFound, hold = S.GetValue(config, setting.holdPath)
				found = holdFound
				value = (holdFound and hold and value) and (hold .. " + " .. value) or nil
			end
			if found then
				present[setting.id] = true
				values[setting.id] = value
			elseif setting.default ~= nil then
				-- not in the file yet: the assistant uses its default
				present[setting.id] = true
				values[setting.id] = setting.default
			end
		elseif setting.default ~= nil then
			present[setting.id] = true
			values[setting.id] = setting.default
		end
	end
	return values, present
end

-- The config entries ({ path = value }, nil = JSON null) for changed settings.
function S.ConfigChanges(changes)
	local set = { }
	for _, setting in ipairs(S.settings) do
		if changes[setting.id] ~= nil then
			local value = changes[setting.id]
			if value == dkjson.null then
				set[setting.path] = dkjson.null
			elseif setting.kind == "holdHotkey" then
				local hold, key = value:match("^(%a+) %+ (.+)$")
				set[setting.holdPath] = hold
				set[setting.path] = key
			else
				set[setting.path] = value
			end
		end
	end
	return set
end

-- Writes (or merges into a request not yet picked up) the given config
-- entries. Returns the request's sequence number, or nil and an error.
function S.WriteRequest(set, dir)
	dir = dir or S.DataDir()
	if not dir then
		return nil, "no data dir"
	end
	MakeDir((dir:gsub("/apt%-data/$", "")))
	MakeDir(dir)
	local path = dir .. "pob-settings-request.json"
	local request = readJson(path)
	if not request or request.protocol ~= REQUEST_PROTOCOL or type(request.set) ~= "table" then
		request = { protocol = REQUEST_PROTOCOL, set = { } }
	end
	for key, value in pairs(set) do
		request.set[key] = value
	end
	S.seq = math.max((S.seq or 0) + 1, os.time() * 1000)
	request.seq = S.seq
	local tmpPath = path .. ".tmp"
	local file, err = io.open(tmpPath, "wb")
	if not file then
		return nil, err
	end
	file:write(dkjson.encode(request, { keyorder = { "protocol", "seq", "set" } }))
	file:close()
	os.remove(path)
	local ok, renameErr = os.rename(tmpPath, path)
	if not ok then
		return nil, renameErr
	end
	return S.seq
end

-- { state = "running" | "stopped", pid, pending = request waiting, rejected = { path = reason } }
function S.ReadStatus(dir, now)
	dir = dir or S.DataDir()
	local status = { state = "stopped" }
	if not dir then
		return status
	end
	status.pending = readFile(dir .. "pob-settings-request.json") ~= nil
	local data = readJson(dir .. "assistant-status.json")
	if data and type(data.time) == "number" and (now or os.time()) - data.time <= STALE_SECONDS then
		status.state = "running"
		status.pid = data.pid
		status.port = data.port -- M04: local server for the Trader on the Tencent site
		if type(data.applied) == "table" and type(data.applied.rejected) == "table" then
			status.rejected = data.applied.rejected
		end
	end
	return status
end

---------------------------------------------------------------------------
-- M08: Tencent exchange rates the assistant fetched from poecurrency.top
-- (EE2 main/src/TencentRates.ts): apt-data/tencent-rates.json, with
-- divines = { [trade id] = Divine Orbs per 1 } and updated = data time.

S.TENCENT_RATES_MAX_AGE = 24 * 60 * 60

-- The saved rates (or nil) and whether they are recent enough to use.
function S.ReadTencentRates(dir, now)
	dir = dir or S.DataDir()
	local data = dir and readJson(dir .. "tencent-rates.json")
	if not data or data.protocol ~= "tencent-rates/1" or type(data.divines) ~= "table" or type(data.updated) ~= "number" then
		return nil, false
	end
	return data, data.updated > 0 and (now or os.time()) - data.updated <= S.TENCENT_RATES_MAX_AGE
end

local function rateText(value)
	if value >= 100 then
		return string.format("%d", math.floor(value + 0.5))
	end
	return (string.format("%.2f", value):gsub("0+$", ""):gsub("%.$", ""))
end

-- Two lines for the options: the rates, and where they come from.
function S.TencentRatesLines(dir, now)
	local data, fresh = S.ReadTencentRates(dir, now)
	local backup = uiLabel("using the backup rates below", "使用下面的后备汇率")
	if not data or data.updated == 0 then
		local failed = data and data.error
		return uiLabel("^8Not fetched yet", "^8尚未取到"),
			"^8poecurrency.top" .. (failed and uiLabel(" (last fetch failed)", "（最近一次获取失败）") or "") .. uiLabel("; ", "；") .. backup
	end
	local d = data.divines
	local parts = { }
	if type(d.exalted) == "number" and d.exalted > 0 then
		parts[#parts + 1] = rateText(1 / d.exalted) .. uiLabel(" Exalted", " 崇高石")
	end
	if type(d.chaos) == "number" and d.chaos > 0 then
		parts[#parts + 1] = rateText(1 / d.chaos) .. uiLabel(" Chaos", " 混沌石")
	end
	local text = uiLabel("1 Divine = ", "1 神圣石 = ") .. table.concat(parts, " / ")
	if type(d.mirror) == "number" and d.mirror > 0 then
		text = text .. uiLabel(", 1 Mirror = ", "，1 魔镜 = ") .. rateText(d.mirror) .. uiLabel(" Divine", " 神圣石")
	end
	local time = os.date("!%m-%d %H:%M", data.updated + 8 * 3600)
	local season = tostring(data.season or "?")
	if not data.seasonMatched then
		season = season .. uiLabel(" (current; no recent data for the assistant's league)", "（当前赛季；助手所选赛季未对上或没有近期数据）")
	end
	local source = "poecurrency.top" .. uiLabel(", season ", "，赛季 ") .. season .. uiLabel(", updated ", "，更新于 ") .. time
	if data.error then
		source = source .. uiLabel(" (last fetch failed)", "（最近一次获取失败）")
	end
	if not fresh then
		return "^8" .. text, "^8" .. source .. uiLabel("; more than 24 hours old, ", "；超过 24 小时未更新，") .. backup
	end
	return "^7" .. text, "^8" .. source
end

---------------------------------------------------------------------------
-- Hotkeys in the assistant's notation ("Ctrl + Shift + D")

local keyNames = {
	SPACE = "Space", [" "] = "Space", RETURN = "Enter", TAB = "Tab", BACK = "Backspace", INSERT = "Insert", DELETE = "Delete",
	HOME = "Home", END = "End", PAGEUP = "PageUp", PAGEDOWN = "PageDown",
	UP = "ArrowUp", DOWN = "ArrowDown", LEFT = "ArrowLeft", RIGHT = "ArrowRight",
	[";"] = "Semicolon", ["="] = "Equal", [","] = "Comma", ["-"] = "Minus", ["."] = "Period", ["/"] = "Slash",
	["`"] = "Backquote", ["["] = "BracketLeft", ["\\"] = "Backslash", ["]"] = "BracketRight", ["'"] = "Quote",
}

-- PoB key name -> assistant key name, nil for keys the assistant cannot bind.
function S.KeyName(key)
	if keyNames[key] then
		return keyNames[key]
	elseif key:match("^%w$") then
		return key:upper()
	elseif key:match("^F%d%d?$") and tonumber(key:sub(2)) <= 24 and key ~= "F12" then
		return key -- F12 is reserved by the assistant
	end
end

function S.FormatHotkey(ctrl, shift, alt, keyName)
	local mods = { }
	if ctrl then mods[#mods + 1] = "Ctrl" end
	if shift then mods[#mods + 1] = "Shift" end
	if alt then mods[#mods + 1] = "Alt" end
	mods[#mods + 1] = keyName
	return table.concat(mods, " + ")
end

local function hotkeyText(value)
	return value or uiLabel("(none)", "（无）")
end

---------------------------------------------------------------------------
-- Options popup

local ui -- state of the open popup

local function numberText(value)
	if type(value) ~= "number" or value <= 0 then
		return ""
	end
	return value == math.floor(value) and string.format("%d", value) or tostring(value)
end

local function controlValue(setting, control)
	if setting.kind == "bool" then
		return control.state and true or false
	elseif setting.kind == "choice" then
		return control:GetSelValueByKey("value")
	elseif setting.kind == "number" then
		return tonumber(control.buf) or 0
	end
	return control.hotkey
end

local function setControlValue(setting, control, value)
	if setting.kind == "bool" then
		control.state = value and true or false
	elseif setting.kind == "choice" then
		local found = false
		for _, item in ipairs(control.list) do
			found = found or item.value == value
		end
		if not found and value ~= nil then -- a value set elsewhere that the list lacks
			table.insert(control.list, { value = value, label = tostring(value) })
		end
		control:SelByValue(value, "value")
	elseif setting.kind == "number" then
		control:SetText(numberText(value))
	else
		control.hotkey = value
	end
end

-- A button that records the next key combination pressed while it is selected.
local function newHotkeyButton(anchor, rect, setting)
	local button = new("ButtonControl"):ButtonControl(anchor, rect, nil, nil)
	button.isHotkey = true
	button.label = function()
		if button.capturing then
			return uiLabel("^xFFD700Press keys... (Esc cancels)", "^xFFD700请按下快捷键…（Esc 取消）")
		end
		return "^7" .. hotkeyText(button.hotkey)
	end
	button.onClick = function()
		button.capturing = true
		return button
	end
	local buttonKeyUp = button.OnKeyUp
	button.OnKeyUp = function(self, key)
		if self.capturing then
			return self
		end
		return buttonKeyUp(self, key)
	end
	local buttonKeyDown = button.OnKeyDown
	button.OnKeyDown = function(self, key, doubleClick)
		if not self.capturing then
			return buttonKeyDown(self, key, doubleClick)
		end
		if key == "CTRL" or key == "SHIFT" or key == "ALT" then
			return self
		elseif key == "ESCAPE" or key:match("BUTTON") or key:match("^WHEEL") then
			self.capturing = false
			return nil
		elseif (key == "BACK" or key == "DELETE") and not IsKeyDown("CTRL") and not IsKeyDown("SHIFT") and not IsKeyDown("ALT") then
			self.capturing = false
			if not setting.required and setting.kind ~= "holdHotkey" then
				self.hotkey = nil
			end
			return nil
		end
		local name = S.KeyName(key)
		if not name then
			return self -- not a key the assistant can bind; keep waiting
		end
		local ctrl, shift, alt = IsKeyDown("CTRL"), IsKeyDown("SHIFT"), IsKeyDown("ALT")
		if setting.kind == "holdHotkey" then
			if shift or (ctrl == alt) then
				return self -- exactly one of Ctrl / Alt
			end
			shift = false
		end
		self.hotkey = S.FormatHotkey(ctrl, shift, alt, name)
		self.capturing = false
		return nil
	end
	button.tooltipText = setting.tooltip and (setting.tooltip .. "\n") or ""
	button.tooltipText = button.tooltipText .. uiLabel("Click, then press the key combination.", "点击后按下新的组合键。")
		.. ((setting.required or setting.kind == "holdHotkey") and "" or uiLabel(" Backspace clears it.", "按退格键清除。"))
	return button
end

local function statusText()
	local now = os.time()
	if not ui.statusTime or now ~= ui.statusTime then
		ui.statusTime = now
		ui.status = S.ReadStatus(ui.dir, now)
		S.Refresh()
	end
	local status = ui.status
	if not ui.dir then
		return uiLabel("^1Cannot find the assistant's settings folder", "^1找不到助手的设置目录")
	elseif status.state ~= "running" then
		if status.pending then
			return uiLabel("^8Not running ^7(changes apply when it starts)", "^8未运行 ^7（修改将在助手启动时生效）")
		end
		return uiLabel("^8Not running", "^8未运行")
	elseif status.rejected and next(status.rejected) then
		local names = { }
		for _, setting in ipairs(S.settings) do
			if status.rejected[setting.path] or (setting.holdPath and status.rejected[setting.holdPath]) then
				local name = setting.label:gsub("：$", "")
				names[#names + 1] = name:gsub(":$", "")
			end
		end
		return uiLabel("^1The assistant rejected: ", "^1助手未接受：") .. table.concat(names, uiLabel(", ", "、"))
	elseif status.pending then
		return uiLabel("^xFFD700Connected, applying changes...", "^xFFD700已连接，正在应用修改…")
	end
	return uiLabel("^2Connected", "^2已连接") .. (status.pid and string.format(uiLabel(" (process %d)", "（进程 %d）"), status.pid) or "")
end

-- Re-reads the assistant's config; controls the user has not changed follow
-- it, so edits made in the assistant's own settings window show up here.
function S.Refresh()
	local config = S.ReadConfig(ui.dir)
	if not config then
		return
	end
	local values = S.ReadValues(config)
	for _, setting in ipairs(S.settings) do
		local control = ui.controls[setting.id]
		if control and controlValue(setting, control) == ui.loaded[setting.id] and values[setting.id] ~= ui.loaded[setting.id] then
			setControlValue(setting, control, values[setting.id])
			ui.loaded[setting.id] = values[setting.id]
		end
	end
end

-- Number of rows S.AddOptions adds (for the popup's height budget).
function S.Rows()
	return #S.settings + 7
end

-- M09b: asks the running assistant to open its own trade window (the trade site of its
-- current server, with the evaluation next to each result), through the local bridge of
-- the Tencent Trader (M04, EE2 main/src/PobTrade.ts). onDone(message) reports the result.
local BRIDGE_HEADER = "Content-Type: application/json\nX-PoB-Trade: 1"
function S.OpenMarket(onDone, status)
	status = status or S.ReadStatus()
	if status.state ~= "running" then
		return onDone(uiLabel("^1The assistant is not running: start it first.", "^1助手未运行：请先启动游戏内助手。"))
	end
	if type(status.port) ~= "number" then
		return onDone(uiLabel("^1This assistant version has no trade window.", "^1当前助手版本没有市集窗口，请使用同一安装包里的助手。"))
	end
	launch:DownloadPage(string.format("http://127.0.0.1:%d/pob-trade/market", status.port), function(response, errMsg)
		local answer = not errMsg and response and type(response.body) == "string" and dkjson.decode(response.body)
		if type(answer) ~= "table" or answer.state ~= "opened" then
			return onDone(uiLabel("^1Could not open the trade window: ", "^1没能打开市集窗口：") .. tostring(errMsg or (response and response.body) or "?"))
		end
		onDone(answer.realm == "pc-tencent"
			and uiLabel("^7Opened the Tencent trade window.", "^7已在助手里打开国服市集窗口。")
			or uiLabel("^7Opened the international trade window.", "^7已在助手里打开国际服市集窗口。"))
	end, { header = BRIDGE_HEADER })
end

-- Adds the group to the Options popup. `position()` returns the current x and
-- y, `nextRow` and `drawSectionHeader` are the popup's own layout helpers.
function S.AddOptions(controls, position, nextRow, drawSectionHeader, labelX, labelSpacing)
	ui = { dir = S.DataDir(), controls = { }, loaded = { } }
	local config = S.ReadConfig(ui.dir)
	local values, present = S.ReadValues(config)
	ui.loaded = values
	local anchor = controls.sectionAnchor
	drawSectionHeader("assistant", uiLabel("In-game assistant", "游戏内助手"))

	local x, y = position()
	controls.assistantStatus = new("LabelControl"):LabelControl({ "TOPLEFT", anchor, "TOPLEFT" }, { x + labelX, y, 0, 16 }, statusText)
	controls.assistantStatusLabel = new("LabelControl"):LabelControl({ "RIGHT", controls.assistantStatus, "LEFT" }, { labelSpacing, 0, 0, 16 }, uiLabel("^7Status:", "^7状态："))

	-- Language of game terms in PoB itself (AssistantTerms.savedLanguage); not an assistant setting.
	nextRow()
	x, y = position()
	controls.assistantTermsLanguage = new("DropDownControl"):DropDownControl({ "TOPLEFT", anchor, "TOPLEFT" }, { x + labelX, y, 220, 18 },
		{ { value = "zh_hans", label = uiLabel("Simplified (Tencent)", "简体中文（国服）") }, { value = "zh_hant", label = uiLabel("Traditional (international)", "繁體中文（国际服）") } }, nil,
		uiLabel("Language of passives, items, modifiers and gems in PoB. The interface does not change. Takes effect after PoB restarts.",
			"PoB 里天赋、装备、词缀和宝石显示的语言，界面文字仍是简体。重启 PoB 后生效。"))
	ui.termsLanguage = terms.savedLanguage()
	controls.assistantTermsLanguage:SelByValue(ui.termsLanguage, "value")
	controls.assistantTermsLanguage.enabled = chinese
	ui.termsLanguageControl = controls.assistantTermsLanguage
	controls.assistantTermsLanguageLabel = new("LabelControl"):LabelControl({ "RIGHT", controls.assistantTermsLanguage, "LEFT" }, { labelSpacing, 0, 0, 16 },
		uiLabel("^7Game terms:", "^7游戏术语语言："))

	-- M09b: the assistant's own trade window.
	nextRow()
	x, y = position()
	local marketUi = ui
	controls.assistantMarket = new("ButtonControl"):ButtonControl({ "TOPLEFT", anchor, "TOPLEFT" }, { x + labelX, y, 100, 18 },
		uiLabel("Open", "打开市集"), function()
			marketUi.marketMessage = uiLabel("^8Opening...", "^8正在打开…")
			S.OpenMarket(function(message)
				marketUi.marketMessage = message
			end)
		end)
	controls.assistantMarket.tooltipText = uiLabel(
		"Opens the trade site of the assistant's current server in the assistant's own window, with the evaluation next to each result. On the Tencent server it uses the assistant's Tencent login; on the international server pass the site's check and log in in that window.",
		"在助手自己的窗口里打开当前服的市集网页（国服或国际服），每条结果旁显示试算。国服用助手里的国服登录；国际服请在该窗口里自己通过人机验证并登录。")
	controls.assistantMarketLabel = new("LabelControl"):LabelControl({ "RIGHT", controls.assistantMarket, "LEFT" }, { labelSpacing, 0, 0, 16 }, uiLabel("^7Trade window:", "^7市集窗口："))
	controls.assistantMarketResult = new("LabelControl"):LabelControl({ "LEFT", controls.assistantMarket, "RIGHT" }, { 8, 0, 0, 14 }, function()
		return marketUi.marketMessage or ""
	end)

	for _, setting in ipairs(S.settings) do
		if setting.id == "tencentExaltedPerDivine" then
			-- M08: the rates in use, above their typed-in backups.
			local function lines()
				local now = os.time()
				if ui.ratesTime ~= now then
					ui.ratesTime = now
					ui.ratesLines = { S.TencentRatesLines(ui.dir, now) }
				end
				return ui.ratesLines
			end
			for i, label in ipairs({ uiLabel("^7Tencent rates:", "^7国服汇率："), uiLabel("^7Source:", "^7汇率来源：") }) do
				nextRow()
				x, y = position()
				local id = "assistantTencentRates" .. i
				controls[id] = new("LabelControl"):LabelControl({ "TOPLEFT", anchor, "TOPLEFT" }, { x + labelX, y, 0, 16 }, function()
					return lines()[i]
				end)
				controls[id .. "Label"] = new("LabelControl"):LabelControl({ "RIGHT", controls[id], "LEFT" }, { labelSpacing, 0, 0, 16 }, label)
			end
		end
		if present[setting.id] then
			nextRow()
			x, y = position()
			local rect = { x + labelX, y, 0, 18 }
			local control
			if setting.kind == "bool" then
				rect[3] = 20
				control = new("CheckBoxControl"):CheckBoxControl({ "TOPLEFT", anchor, "TOPLEFT" }, rect, "^7" .. setting.label, nil, setting.tooltip)
			elseif setting.kind == "choice" then
				local list = { }
				for _, choice in ipairs(setting.choices) do
					list[#list + 1] = { value = choice[1], label = choice[2] }
				end
				rect[3] = 160
				control = new("DropDownControl"):DropDownControl({ "TOPLEFT", anchor, "TOPLEFT" }, rect, list, nil, setting.tooltip)
			elseif setting.kind == "number" then
				rect[3] = 100
				control = new("EditControl"):EditControl({ "TOPLEFT", anchor, "TOPLEFT" }, rect, nil, nil, "^%d.", 10)
				control.tooltipText = setting.tooltip
			else
				rect[3] = 220
				control = newHotkeyButton({ "TOPLEFT", anchor, "TOPLEFT" }, rect, setting)
			end
			if setting.kind ~= "bool" then
				controls["assistant_" .. setting.id .. "_label"] = new("LabelControl"):LabelControl({ "RIGHT", control, "LEFT" }, { labelSpacing, 0, 0, 16 }, "^7" .. setting.label)
			end
			if setting.disabledBy then
				control.enabled = function()
					local by = ui.controls[setting.disabledBy]
					return not (by and by.state)
				end
			end
			setControlValue(setting, control, values[setting.id])
			ui.controls[setting.id] = control
			controls["assistant_" .. setting.id] = control
		end
	end
	nextRow()
	x, y = position()
	controls.assistantNote = new("LabelControl"):LabelControl({ "TOPLEFT", anchor, "TOPLEFT" }, { x + 20, y, 0, 14 },
		uiLabel("^8Saved to the assistant's own settings; a running assistant uses them at once.", "^8保存到助手自己的设置，正在运行的助手立即生效。"))
	nextRow()
end

-- Settings changed in the popup: { id = value } (dkjson.null for cleared).
function S.Changes()
	local changes = { }
	for _, setting in ipairs(S.settings) do
		local control = ui and ui.controls[setting.id]
		if control then
			local value = controlValue(setting, control)
			if value ~= ui.loaded[setting.id] then
				changes[setting.id] = value == nil and dkjson.null or value
			end
		end
	end
	return changes
end

-- Called by the popup's Save button. Returns true when the language of game terms changed
-- (S.ShowRestartNote then tells the user; the popup has to be closed first).
function S.Save()
	if not ui then
		return
	end
	local language = ui.termsLanguageControl and ui.termsLanguageControl:GetSelValueByKey("value")
	local languageChanged = language ~= nil and language ~= ui.termsLanguage
	if languageChanged then
		local ok, err = terms.saveLanguage(language)
		if not ok then
			ConPrintf("Assistant settings: cannot save the language of game terms: %s", tostring(err))
			S.languageError = tostring(err)
		end
	end
	local set = S.ConfigChanges(S.Changes())
	if next(set) then
		local seq, err = S.WriteRequest(set, ui.dir)
		if not seq then
			ConPrintf("Assistant settings: cannot write the request: %s", tostring(err))
		end
	end
	ui = nil
	return languageChanged
end

function S.ShowRestartNote()
	if S.languageError then
		main:OpenMessagePopup(uiLabel("Game terms", "游戏术语语言"),
			uiLabel("^1Could not save the language: ", "^1没能保存语言设置：") .. S.languageError)
		S.languageError = nil
		return
	end
	main:OpenMessagePopup(uiLabel("Game terms", "游戏术语语言"),
		uiLabel("^7The new language is used after PoB restarts.\nSave your build, then close PoB and open it again.",
			"^7新的语言在重启 PoB 后生效。\n请先保存当前 BD，再关闭并重新打开 PoB。"))
end

return S
