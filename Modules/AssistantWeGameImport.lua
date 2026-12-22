-- PoE2 assistant (U07): import a Tencent-server character from a WeGame share link.
--
-- The WeGame helper share page (https://www.wegame.com.cn/helper/poe2/#/share/<code>) reads the
-- character with JSON POSTs to /api/v1/wegame.pallas.poe2.Profile/<Method>; PoB sends the same
-- requests with launch:DownloadPage (no cookies, no login: the share code is the only key).
-- The answers carry Chinese game text. The project's scripts/wegame_import.py turns them into the
-- English character object PoB's own character import reads (P05 / PoE2DB tables), so this module
-- only fetches, runs the converter next to PoB, and hands the result to ImportTab.
local dkjson = require "dkjson"
local terms = LoadModule("Modules/AssistantTerms")

-- One instance: the pending conversion must be seen by every caller (LoadModule runs the file again).
local cached = rawget(_G, "assistantWeGameImport")
if cached then
	return cached
end
local M = { }
rawset(_G, "assistantWeGameImport", M)

local API = "https://www.wegame.com.cn/api/v1/wegame.pallas.poe2.Profile/"
local FROM_SRC = "poe2_helper"
local METHODS = { { "equipments", "GetEquipments" }, { "talent_tree", "GetTalentTree" }, { "jewels", "GetJewels" }, { "skills", "GetSkills" } }

-- Share link (or bare share code) -> share code.
function M.shareCode(text)
	text = (text or ""):gsub("^%s+", ""):gsub("%s+$", "")
	local code = text:match("#/share/([%w_%-]+)/?$") or text:match("^([%w_%-]+)$")
	if code and #code >= 16 then
		return code
	end
end

local function answerError(answer, method)
	local result = type(answer) == "table" and answer.result
	if type(result) ~= "table" then
		return method .. " 返回的不是有效数据"
	end
	if result.error_code ~= 0 then
		return string.format("%s 失败：%s %s（分享可能已过期，请重新生成分享链接）", method, tostring(result.error_code), tostring(result.error_message or ""))
	end
end

local function post(method, body, callback)
	launch:DownloadPage(API .. method, function(response, errMsg)
		if errMsg then
			callback(nil, method .. " 请求失败：" .. errMsg)
			return
		end
		-- GetTalentTree marks quest-reward choices with an empty skill override ("7855": null);
		-- keep those nulls (dkjson.null) so they reach the converter, which reads them as choices.
		local answer = dkjson.decode(response.body or "", 1, method == "GetTalentTree" and dkjson.null or nil)
		callback(answer, answerError(answer, method))
	end, { header = "Content-Type: application/json", body = dkjson.encode(body) })
end

-- Fetch the bundle wegame_import.py reads; callback(bundle) or callback(nil, message).
-- GetJewels and GetSkills may fail on their own; the converter then leaves them out.
function M.fetch(code, callback)
	post("GetRoleInfo", { share_code = code, area = 0, from_src = FROM_SRC }, function(roleInfo, err)
		if err then
			return callback(nil, err)
		end
		local role = roleInfo.role or { }
		local body = { area = role.area or 0, openid = role.openid, role_id = role.role_id, share_code = code, from_src = FROM_SRC }
		local bundle = { format = "wegame-poe2-share/1", role_info = roleInfo }
		local pending = #METHODS
		for _, method in ipairs(METHODS) do
			post(method[2], body, function(answer)
				bundle[method[1]] = answer
				pending = pending - 1
				if pending == 0 then
					callback(bundle)
				end
			end)
		end
	end)
end

-- Converter next to PoB: the package's embedded Python and backend scripts (release layout,
-- R02: PoB/python, PoB/backend/scripts; U01 repository layout: PoB/runtime -> ../../python,
-- ../../backend/scripts). POE2_ASSISTANT_PYTHON and POE2_ASSISTANT_BACKEND_SCRIPTS override
-- both, for a development checkout.
function M.converter()
	local root = GetRuntimePath() .. "/"
	local probe = io.open(root .. "backend/scripts/wegame_import.py", "rb")
	if probe then
		probe:close()
	else
		root = GetRuntimePath() .. "/../../"
	end
	local python = os.getenv("POE2_ASSISTANT_PYTHON") or (root .. "python/pythonw.exe")
	local scripts = os.getenv("POE2_ASSISTANT_BACKEND_SCRIPTS") or (root .. "backend/scripts")
	local script = scripts .. "/wegame_import.py"
	local file = io.open(script, "rb")
	if not file then
		return nil, "找不到转换脚本 " .. script .. "（国服导入需要随包的助手后端）"
	end
	file:close()
	return python, script
end

local function workDir()
	local dir = main.userPath .. "Assistant/wegame/"
	MakeDir(main.userPath .. "Assistant")
	MakeDir(dir)
	return dir
end

local function readJson(path)
	local file = io.open(path, "rb")
	if not file then
		return nil
	end
	local text = file:read("*a")
	file:close()
	return dkjson.decode(text)
end

-- Start the converter on a bundle; M.poll() reports the result.
function M.convert(bundle, callback)
	local python, script = M.converter()
	if not python then
		return callback(nil, script)
	end
	local dir = workDir()
	local stamp = tostring(os.time())
	local input, output = dir .. "bundle-" .. stamp .. ".json", dir .. "character-" .. stamp .. ".json"
	os.remove(output)
	local file = io.open(input, "wb")
	if not file then
		return callback(nil, "无法写入 " .. input)
	end
	file:write(dkjson.encode(bundle))
	file:close()
	SpawnProcess(python, string.format('-B "%s" convert "%s" --out "%s"', script, input, output))
	M.pending = { input = input, output = output, callback = callback, deadline = os.time() + 60 }
	-- SimpleGraphic skips frames of a background window unless a coroutine is suspended
	-- (Modules/Common.lua tracks them); hold one so poll() runs until the result is in.
	M.pending.wake = coroutine.create(function()
		while M.pending do
			coroutine.yield()
		end
	end)
	coroutine.resume(M.pending.wake)
end

-- Called every frame by ImportTab while a conversion runs.
function M.poll()
	local job = M.pending
	if not job then
		return
	end
	local result = readJson(job.output)
	if result == nil and os.time() < job.deadline then
		return
	end
	M.pending = nil
	coroutine.resume(job.wake)
	os.remove(job.input)
	os.remove(job.output)
	if result == nil then
		job.callback(nil, "转换超时（助手后端的 Python 没有运行？）")
	elseif result.error then
		job.callback(nil, result.error)
	else
		job.callback(result.character, nil, result.report)
	end
end

-- Jewels from GetJewels name the socket node; PoB's import wants the index in jewelSlots.
function M.placeJewels(character, tree)
	local index = { }
	for i, nodeId in ipairs(tree.jewelSlots or { }) do
		index[nodeId] = i - 1
	end
	local placed = { }
	for _, jewel in ipairs(character.jewels or { }) do
		if jewel.socketNodeId and index[jewel.socketNodeId] then
			jewel.x = index[jewel.socketNodeId]
		end
		if jewel.x and tree.jewelSlots[jewel.x + 1] then
			placed[#placed + 1] = jewel
		end
	end
	character.jewels = placed
	return character
end

-- Passive hashes (tree + weapon-set specialisations) that PoB's tree does not have. PoB's import
-- drops them without a word, so a character from a newer game patch than PoB's tree data comes in
-- with fewer points and nothing says why. Recorded in the report as report.tree_unknown.
function M.unknownNodes(character, tree, report)
	local passives = character.passives or { }
	local unknown, seen = { }, { }
	local function check(hash)
		local id = tonumber(hash)
		if id and not seen[id] then
			seen[id] = true
			if not (tree.nodes or { })[id] then
				unknown[#unknown + 1] = id
			end
		end
	end
	for _, hash in ipairs(passives.hashes or { }) do
		check(hash)
	end
	for _, list in pairs(passives.specialisations or { }) do
		for _, hash in ipairs(list or { }) do
			check(hash)
		end
	end
	table.sort(unknown)
	if type(report) == "table" then
		report.tree_unknown = unknown
	end
	return unknown
end

-- A chosen option of a multiple-choice node (1.0 quest rewards: Tattoo of Ngamahu, Clan Relics, ...).
-- The share gives the option's Chinese name and lines; the converter turns the lines into English
-- (skill_overrides[hash].stats_en). PoB's import matches options by English name, so the option whose
-- lines are the same (case and a trailing plural "s" aside: "+1 Charm Slot(s)") gives that name.
-- An option no line pair settles stays unchosen. Run before ImportPassiveTreeAndJewels.
local function lineKey(line)
	return (tostring(line):lower():gsub("(%a)s%f[%A]", "%1"):gsub("%s+", " "))
end

function M.resolveChoices(character, tree)
	local passives = character.passives or { }
	for hash, info in pairs(passives.skill_overrides or { }) do
		local node = (tree.nodes or { })[tonumber(hash)]
		if type(info) == "table" and type(info.stats_en) == "table" and node and node.isMultipleChoiceVariant then
			local wanted = { }
			for _, line in ipairs(info.stats_en) do
				wanted[lineKey(line)] = true
			end
			local best, bestCount, tie = nil, 0, false
			for _, option in ipairs(node.options or { }) do
				local count = 0
				for _, line in ipairs(option.stats or option.sd or { }) do
					if wanted[lineKey(line)] then
						count = count + 1
					end
				end
				if count > bestCount then
					best, bestCount, tie = option, count, false
				elseif count == bestCount and count > 0 then
					tie = true
				end
			end
			if best and not tie then
				info.name = best.dn or best.name
			end
		end
	end
end

-- 1.0 shares carry quest rewards as tree hashes. PoB's 1.0 tree has them as quest reward nodes
-- (isQuestReward, allocated on their own) since upstream #2970, and upstream #2951 dropped the old
-- quest reward options, so ImportPassiveTreeAndJewels allocates them like any other node. The ones
-- with an empty skill override (quest_choice_hashes: Tattoo of Ngamahu, ...) are choices WeGame gives
-- no option for; they are allocated without one for the user to pick on the tree. Run after
-- ImportPassiveTreeAndJewels; records report.quest_nodes = { allocated, choices } for the summary.
function M.applyQuestNodes(build, character, report)
	if type(report) ~= "table" then
		return
	end
	local passives = character.passives or { }
	local nodes = build.spec and build.spec.nodes or { }
	local isChoice = { }
	for _, hash in ipairs(passives.quest_choice_hashes or { }) do
		isChoice[tonumber(hash)] = true
	end
	local allocated, names, choices, seen = { }, { }, { }, { }
	for _, hash in ipairs(passives.hashes or { }) do
		local id = tonumber(hash)
		local node = id and nodes[id]
		if node and not seen[id] and node.isQuestReward and node.alloc then
			seen[id] = true
			allocated[#allocated + 1] = id
			names[#names + 1] = terms.nodeName(node) or tostring(id)
			if isChoice[id] or (node.isMultipleChoiceVariant and not (build.spec.hashOverrides or { })[id]) then
				choices[#choices + 1] = id
			end
		end
	end
	if #allocated > 0 then
		report.quest_nodes = { allocated = allocated, names = names, choices = choices }
	end
end

-- Short Chinese summary for the status line.
function M.summary(report)
	if type(report) ~= "table" then
		return ""
	end
	local parts = { string.format("装备 %d 件", report.equipment or report.items or 0), string.format("珠宝 %d", report.jewels or 0), string.format("宝石 %d", report.gems or 0) }
	local missing = (report.lines_unconverted or 0) + #(report.items_skipped or { }) + #(report.gems_missing or { })
	if missing > 0 then
		parts[#parts + 1] = string.format("^xFF9922%d 处未转换（见控制台）", missing)
	end
	local quest = report.quest_nodes
	if quest then
		local text = string.format("剧情奖励 %d 个已在天赋树分配", #quest.allocated)
		if #quest.choices > 0 then
			text = text .. string.format("，^xFF9922%d 个剧情选择奖励请在天赋树上选", #quest.choices)
		end
		parts[#parts + 1] = text
	end
	local unknown = #(report.tree_unknown or { })
	if unknown > 0 then
		parts[#parts + 1] = string.format("^xFF9922%d 个天赋点 PoB 天赋树里没有（见控制台）", unknown)
	end
	return table.concat(parts, "，")
end

-- Unconverted lines go to the console so they can be reported.
function M.logReport(report)
	if type(report) ~= "table" then
		return
	end
	for _, row in ipairs(report.lines or { }) do
		ConPrintf("WeGame 导入未转换：%s %s：%s（%s）", tostring(row.where), tostring(row.field), tostring(row.text), tostring(row.note))
	end
	for _, row in ipairs(report.items_skipped or { }) do
		ConPrintf("WeGame 导入跳过装备：%s：%s（%s）", tostring(row.where), tostring(row.text), tostring(row.note))
	end
	for _, row in ipairs(report.gems_missing or { }) do
		ConPrintf("WeGame 导入未识别宝石：%s：%s", tostring(row.where), tostring(row.text))
	end
	local quest = report.quest_nodes
	if quest then
		local text = "WeGame 导入剧情奖励：天赋树剧情节点 " .. table.concat(quest.names, "、")
		if #quest.choices > 0 then
			text = text .. string.format("；选择奖励 %d 个（WeGame 没给选项，在天赋树上选）", #quest.choices)
		end
		ConPrintf("%s", text)
	end
	if #(report.tree_unknown or { }) > 0 then
		local ids = { }
		for i, id in ipairs(report.tree_unknown) do
			ids[i] = tostring(id)
		end
		ConPrintf("WeGame 导入天赋点 PoB 天赋树里没有（%d 个，未分配）：%s", #ids, table.concat(ids, ", "))
	end
end

return M
