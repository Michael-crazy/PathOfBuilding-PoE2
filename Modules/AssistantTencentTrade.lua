-- PoE2 assistant (M04): PoB's Trader on the Tencent trade site (poe.game.qq.com).
--
-- The Tencent site does not accept PoB's OAuth. Its searches go through the in-game
-- assistant instead: the assistant's local server (127.0.0.1, port in assistant-status.json)
-- forwards them in the Electron session the user logged in with (EE2 main/src/PobTrade.ts).
-- PoB never sees cookies or tokens; it sends the same search bodies as on the international
-- site and gets the fetched items back in English. Prices are converted with the Tencent
-- rates typed into the assistant options (M08b): the Tencent site has no currency exchange.
local dkjson = require "dkjson"
local settings = LoadModule("Modules/AssistantSettings")

local M = { }

M.REALM = "tencent"
M.REALM_LABEL = "国服 PoE2"
M.WEB = "https://poe.game.qq.com/"
-- curl sends no Origin; the custom header keeps browser pages out of the bridge.
M.HEADER = "Content-Type: application/json\nX-PoB-Trade: 1"
M.MISSING_RATES = "^4国服汇率未填全，改按属性提升排序。汇率在“选项 → 助手”的腾讯服汇率里填写。"
M.TOOLTIP = [[

^7国服 PoE2
- 搜索经游戏内助手转发，使用助手里登录的国服市集账号，不需要 pathofexile.com 授权。
- 需要先启动助手；点此按钮打开助手的国服市集登录窗口，登录后关闭窗口即可。
- 价格按“选项 → 助手”里手填的腾讯服汇率折算成神圣石。]]

function M.IsTencent(realm)
	return realm == M.REALM
end

-- The assistant's server setting decides which realm the Trader opens with.
function M.Preferred(config)
	config = config or settings.ReadConfig() or { }
	local found, realm = settings.GetValue(config, "realm")
	return found and realm == "pc-tencent"
end

-- Base URL of the assistant's bridge, or nil and a message for the user.
function M.Base(status)
	status = status or settings.ReadStatus()
	if status.state ~= "running" then
		return nil, "国服市集需要游戏内助手：请先启动助手。"
	end
	if type(status.port) ~= "number" then
		return nil, "当前助手版本不支持 PoB 国服市集，请使用同一安装包里的助手。"
	end
	return string.format("http://127.0.0.1:%d/pob-trade/", status.port)
end

-- Tencent prices in Divine Orbs: { [currency] = divines per 1 }, from the manual rates.
function M.Rates(config)
	config = config or settings.ReadConfig() or { }
	local function rate(key)
		local found, value = settings.GetValue(config, "widget:assistant-eval." .. key)
		return found and type(value) == "number" and value > 0 and value or nil
	end
	local rates = { divine = 1 }
	local exalted, chaos, mirror = rate("tencentExaltedPerDivine"), rate("tencentChaosPerDivine"), rate("tencentDivinePerMirror")
	rates.exalted = exalted and 1 / exalted
	rates.chaos = chaos and 1 / chaos
	rates.mirror = mirror
	return rates
end

-- The Trader keeps rates per realm and league; Tencent rates are the same for every league.
function M.Conversion(now, config)
	local rates = M.Rates(config)
	return setmetatable({ timestamp = now }, { __index = function()
		return rates
	end })
end

-- Error text for a failed bridge request: the assistant's own message when it sent one.
function M.ErrorMessage(body, errMsg)
	local answer = type(body) == "string" and dkjson.decode(body)
	local message = type(answer) == "table" and type(answer.error) == "table" and answer.error.message
	if type(message) == "string" and message ~= "" then
		return message
	end
	if errMsg and errMsg:find("couldn't connect") or errMsg and errMsg:find("Couldn't connect") then
		return "连不上游戏内助手，请确认助手正在运行。"
	end
	return errMsg
end

-- Leagues from the Tencent data/leagues answer (PoE2 ones, in the site's order).
function M.Leagues(answer)
	local leagues = { }
	for _, value in ipairs(type(answer) == "table" and answer.result or { }) do
		if value.realm == "poe2" and type(value.id) == "string" then
			table.insert(leagues, value.id)
		end
	end
	return leagues
end

-- Opens the assistant's Tencent login window; onDone(message) reports the result.
function M.OpenLogin(onDone)
	local base, err = M.Base()
	if not base then
		return onDone(colorCodes.NEGATIVE .. err)
	end
	launch:DownloadPage(base .. "login", function(response, errMsg)
		if errMsg then
			onDone(colorCodes.NEGATIVE .. M.ErrorMessage(response and response.body, errMsg))
		else
			onDone("已在助手里打开国服市集登录窗口，登录后关闭该窗口再搜索。")
		end
	end, { header = M.HEADER })
end

-- Total of the given { [currency] = amount } in Divine Orbs, or nil when a rate is missing.
function M.TotalDivines(prices, convert)
	local total = 0
	for currency, amount in pairs(prices) do
		local divines = convert(currency, amount)
		if not divines then
			return nil
		end
		total = total + divines
	end
	return total
end

return M
