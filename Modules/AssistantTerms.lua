-- PoE2 assistant (P03): show game terms (gems, passives, items, mods) in Chinese.
-- Display only: callers pass the English text PoB would draw and get the text to draw back.
-- IDs, item text, build XML and every value used by the calculations stay English.
-- The tables come from PoE2DB via the project's scripts/pob_localization.py and live in
-- ../poe2-assistant/terms/ (see poe2-assistant/terms/source.json). Anything that is not in
-- the tables, or whose numbers cannot be placed exactly, is returned unchanged (English).
local cached = rawget(_G, "assistantTerms")
if cached then
	return cached
end

local M = { }
rawset(_G, "assistantTerms", M)

local languages = { ["zh-CN"] = "zh_hans", ["zh-TW"] = "zh_hant" }
local lang = languages[os.getenv("POE2_ASSISTANT_LOCALE") or ""]

-- The user's choice for game terms (Options > In-game assistant): in the Chinese build, passives,
-- items, mods and gems can use the international client's Traditional Chinese while the interface
-- stays Simplified. Kept in its own small file next to the assistant's config, because every
-- module that shows a term loads before PoB reads Settings.xml. Read once: a change needs a restart.
local function choicePath()
	local dir = os.getenv("POE2_ASSISTANT_DATA_DIR")
	if not dir or dir == "" then
		local appData = os.getenv("APPDATA")
		dir = appData and appData ~= "" and (appData .. "/exiled-exchange-2") or nil
	end
	return dir and (dir:gsub("[\\/]$", "") .. "/apt-data/pob-terms-language.txt") or nil
end

-- "zh_hans" or "zh_hant" as saved (Simplified when nothing is).
function M.savedLanguage()
	local path = choicePath()
	local file = path and io.open(path, "rb")
	if not file then
		return "zh_hans"
	end
	local text = file:read(20) or ""
	file:close()
	return text:match("^%s*zh_hant%s*$") and "zh_hant" or "zh_hans"
end

-- Returns true, or nil and the reason.
function M.saveLanguage(value)
	local path = choicePath()
	if not path then
		return nil, "no data dir"
	end
	MakeDir((path:gsub("/apt%-data/[^/]+$", "")))
	MakeDir((path:gsub("/[^/]+$", "")))
	local file, err = io.open(path, "wb")
	if not file then
		return nil, err
	end
	file:write(value == "zh_hant" and "zh_hant" or "zh_hans", "\n")
	file:close()
	return true
end

if lang == "zh_hans" then
	lang = M.savedLanguage()
end
M.lang = lang
M.enabled = lang ~= nil

local function dataDir()
	local dir = os.getenv("POE2_ASSISTANT_TERMS_DIR")
	if dir and dir ~= "" then
		return dir
	end
	-- Release layout (R02): poe2-assistant/ next to the scripts; repository layout: one level up.
	local scripts = GetScriptPath and GetScriptPath() or "."
	local file = io.open(scripts .. "/poe2-assistant/terms/source.json", "rb")
	if file then
		file:close()
		return scripts .. "/poe2-assistant/terms"
	end
	return scripts .. "/../poe2-assistant/terms"
end

local tables = { }
local function load(name)
	local t = tables[name]
	if t == nil then
		t = false
		local file = io.open(dataDir() .. "/" .. name .. ".json", "rb")
		if file then
			local text = file:read("*a")
			file:close()
			local ok, decoded = pcall(function() return require("dkjson").decode(text) end)
			if ok and type(decoded) == "table" then
				t = decoded
			end
		end
		if not t and ConPrintf then
			ConPrintf("AssistantTerms: could not load %s.json", name)
		end
		tables[name] = t
	end
	return t or nil
end

-- Template key, same rules as poe2db_terms.number_key: every number or (a-b) range becomes '#',
-- '+#'/'-#' become '#', whitespace collapses, ASCII lower case.
local function numberEnd(s, i)
	local j = i
	if s:sub(j, j) == "-" then
		j = j + 1
	end
	local _, b = s:find("^%d+", j)
	if not b then
		return nil
	end
	local _, d = s:find("^%.%d+", b + 1)
	return d or b
end

local function rangeEnd(s, i, dashes, signs)
	if s:sub(i, i) ~= "(" then
		return nil
	end
	local j = i + 1
	if signs and s:sub(j, j) == "+" then
		j = j + 1
	end
	local a = numberEnd(s, j)
	if not a then
		return nil
	end
	local k
	if s:sub(a + 1, a + 1) == "-" then
		k = a + 2
	elseif dashes and s:sub(a + 1, a + 3) == "\226\128\148" then
		k = a + 4
	else
		return nil
	end
	if signs and s:sub(k, k) == "+" then
		k = k + 1
	end
	local b = numberEnd(s, k)
	if not b or s:sub(b + 1, b + 1) ~= ")" then
		return nil
	end
	return b + 1
end

function M.numberKey(text)
	text = text:gsub("{%d+}", "#")
	local out, i, n = { }, 1, #text
	while i <= n do
		local e = rangeEnd(text, i, true, false) or numberEnd(text, i)
		if e then
			out[#out + 1] = "#"
			i = e + 1
		else
			out[#out + 1] = text:sub(i, i)
			i = i + 1
		end
	end
	text = table.concat(out):gsub("[+-]#", "#"):gsub("%s+", " ")
	return text:match("^%s*(.-)%s*$"):lower()
end

-- Values as written in the English line: (a-b) ranges, signed numbers.
local function lineValues(line)
	local values, i, n = { }, 1, #line
	while i <= n do
		local e = rangeEnd(line, i, false, true)
		if not e then
			local j = i
			local c = line:sub(j, j)
			if c == "+" then
				j = j + 1
			end
			-- numberEnd also takes a leading '-', so "+-5" is not a value: keep '[+-]?' semantics
			if c == "+" and line:sub(j, j) == "-" then
				e = nil
			else
				e = numberEnd(line, j)
			end
		end
		if e then
			values[#values + 1] = line:sub(i, e)
			i = e + 1
		else
			i = i + 1
		end
	end
	return values
end
M.lineValues = lineValues

-- Same rules as pob_localization.localize_line: values fill '#' in order (or in `order`, 0-based
-- English value indexes); a sign written in the template wins, otherwise '-' is kept and '+' dropped.
function M.fill(line, template, order, orderLang)
	-- Tables keep one order per language ({ zh_hans = { ... } }); a plain list is used as it is.
	if type(order) == "table" and order[1] == nil then
		order = order[orderLang or lang]
	end
	local values = lineValues(line)
	local _, count = template:gsub("#", "")
	if #values ~= count then
		return nil
	end
	if order then
		local reordered = { }
		for i, index in ipairs(order) do
			reordered[i] = values[index + 1]
		end
		values = reordered
		if #values ~= count then
			return nil
		end
	end
	local parts = { }
	local start = 1
	while true do
		local hash = template:find("#", start, true)
		if not hash then
			parts[#parts + 1] = template:sub(start)
			break
		end
		parts[#parts + 1] = template:sub(start, hash - 1)
		start = hash + 1
	end
	local out = { parts[1] }
	for i = 2, #parts do
		local value = values[i - 1]
		if value:sub(1, 1) ~= "(" then
			local last = out[#out]:sub(-1)
			local sign = value:match("^[+-]")
			if last == "+" or last == "-" then
				-- The template's sign stays unless the English value carries the other one.
				value = value:gsub("^[+-]", "")
				if sign and sign ~= last then
					out[#out] = out[#out]:sub(1, -2) .. sign
				end
			else
				value = value:gsub("^%+", "")
			end
		end
		out[#out + 1] = value
		out[#out + 1] = parts[i]
	end
	return table.concat(out)
end

-- Colour codes PoB puts in front of a line ("^7", "^xRRGGBB"). A coloured note after the
-- text (" ^8(Not supported in PoB yet)") is kept as it is; only the text before it is localized.
local function splitColour(text)
	local prefix = ""
	while true do
		local code = text:match("^%^x%x%x%x%x%x%x") or text:match("^%^%d")
		if not code then
			break
		end
		prefix = prefix .. code
		text = text:sub(#code + 1)
	end
	local suffix = ""
	local at = text:find("^", 1, true)
	if at then
		suffix = text:sub(at)
		text = text:sub(1, at - 1)
		local trimmed = text:match("^(.-)%s+$")
		if trimmed then
			suffix = text:sub(#trimmed + 1) .. suffix
			text = trimmed
		end
	end
	return prefix, text, suffix
end

-- Text of an entry and the language it is in. Traditional falls back to the Simplified text where
-- no source has a translation (or the source left it in English).
local function zh(entry)
	if not entry then
		return nil
	end
	local text = entry[lang]
	if lang == "zh_hant" and not (text and text:find("[\228-\233]")) and entry.zh_hans then
		return entry.zh_hans, "zh_hans"
	end
	return text, lang
end

-- Localize one line with the first matching template map (key -> { zh_hans=..., order=... }).
local function localizeWith(line, ...)
	local prefix, body, suffix = splitColour(line)
	if body == "" then
		return line
	end
	local key = M.numberKey(body)
	for i = 1, select("#", ...) do
		local map = select(i, ...)
		local entry = map and map[key]
		local template, templateLang = zh(entry)
		if template then
			local filled = M.fill(body, template, entry.order, templateLang)
			if not filled and templateLang == "zh_hant" and entry.zh_hans then
				filled = M.fill(body, entry.zh_hans, entry.order, "zh_hans")
			end
			if filled then
				return prefix .. filled .. suffix
			end
		end
	end
	return line
end

-- Names that map to one translation only; conflicting entries are dropped (shown in English).
local function addUnique(index, key, value, conflicts)
	if not key or not value then
		return
	end
	if conflicts[key] then
		return
	end
	if index[key] == nil then
		index[key] = value
	elseif index[key] ~= value then
		index[key] = nil
		conflicts[key] = true
	end
end

-- Gems and skills ------------------------------------------------------------------------------

local gemIndex
local function gems()
	if gemIndex == nil then
		gemIndex = false
		local t = load("gems")
		if t then
			gemIndex = { byGem = { }, bySkill = { }, byName = { } }
			-- Traditional terms: an entry with only a Simplified name takes the Traditional one of
			-- another entry with the same English name (a skill and its minion's or item's copy).
			local lists = { { t.gems or { }, gemIndex.byGem }, { t.skills or { }, gemIndex.bySkill } }
			local own, ownConflicts, conflicts = { }, { }, { }
			for _, list in ipairs(lists) do
				for _, entry in pairs(list[1]) do
					local name, nameLang = zh(entry)
					if nameLang == lang then
						addUnique(own, entry.en, name, ownConflicts)
					end
				end
			end
			for _, list in ipairs(lists) do
				for id, entry in pairs(list[1]) do
					local name, nameLang = zh(entry)
					if nameLang ~= lang then
						name = own[entry.en] or name
					end
					list[2][id] = name
					addUnique(gemIndex.byName, entry.en, name, conflicts)
				end
			end
		end
	end
	return gemIndex or nil
end

-- gemData (data.gems entry) -> display name.
function M.gemName(gemData)
	if not M.enabled or not gemData then
		return gemData and gemData.name
	end
	local g = gems()
	return g and (g.byGem[gemData.id] or g.bySkill[gemData.grantedEffectId or ""]) or gemData.name
end

-- grantedEffect -> display name.
function M.skillName(grantedEffect)
	if not M.enabled or not grantedEffect then
		return grantedEffect and grantedEffect.name
	end
	local g = gems()
	return g and g.bySkill[grantedEffect.id] or (g and g.byName[grantedEffect.name]) or grantedEffect.name
end

-- English gem or skill name -> display name.
function M.gemNameText(name)
	if not M.enabled or type(name) ~= "string" then
		return name
	end
	local g = gems()
	return g and g.byName[name] or name
end

-- Socket group labels are gem names joined by ", "; each exact name is replaced.
function M.skillLabel(label)
	if not M.enabled or type(label) ~= "string" then
		return label
	end
	local g = gems()
	if not g then
		return label
	end
	if g.byName[label] then
		return g.byName[label]
	end
	local parts = { }
	for part in (label .. ", "):gmatch("(.-), ") do
		parts[#parts + 1] = g.byName[part] or part
	end
	return table.concat(parts, ", ")
end

-- P10: skill and buff names as the calculations write them. Buff names sometimes drop the
-- spaces of the skill name ("EternalRage"), so names are also looked up without spaces.
local squashedIndex
-- Buffs in the calcs lists that are not skills; wording from PoE2DB keyword text.
local buffTerms = {
	zh_hans = { ["Rage"] = "怒火", ["Onslaught"] = "猛攻", ["Arcane Surge"] = "秘术增强" },
	zh_hant = { ["Rage"] = "盛怒", ["Onslaught"] = "猛攻", ["Arcane Surge"] = "秘能波動" },
}
local function squash(name)
	return (name:gsub("[%s']", ""):lower())
end

function M.skillNameLoose(name)
	if not M.enabled or type(name) ~= "string" then
		return name
	end
	local g = gems()
	if not g then
		return name
	end
	if g.byName[name] then
		return g.byName[name]
	end
	if squashedIndex == nil then
		squashedIndex = { }
		local conflicts = { }
		for english, value in pairs(g.byName) do
			addUnique(squashedIndex, squash(english), value, conflicts)
		end
	end
	return squashedIndex[squash(name)] or buffTerms[lang][name] or name
end

-- "Berserk, Plague Bearer (2 stacks)": every name replaced, stack counts kept.
function M.skillList(text)
	if not M.enabled or type(text) ~= "string" or text == "" then
		return text
	end
	local parts = { }
	for part in (text .. ", "):gmatch("(.-), ") do
		local name, count = part:match("^(.-) %((%d+) stacks?%)$")
		if name then
			parts[#parts + 1] = M.skillNameLoose(name) .. " (" .. count .. " 层)"
		else
			parts[#parts + 1] = M.skillNameLoose(part)
		end
	end
	return table.concat(parts, ", ")
end

-- Calc section cell: the skill lists ({output:BuffList}, CurseList, ...) get localized names.
function M.calcCell(format, text)
	if not M.enabled or type(format) ~= "string" or not format:match("^{output:[%w.]*List}$") then
		return text
	end
	return M.skillList(text)
end

-- Reservation breakdown rows (Spirit/Life/Mana): a copy with localized skill names.
function M.reservationRows(rows)
	if not M.enabled or type(rows) ~= "table" then
		return rows
	end
	local out = { }
	for i, row in ipairs(rows) do
		local copy = { }
		for k, v in pairs(row) do
			copy[k] = v
		end
		copy.skillName = M.skillNameLoose(row.skillName)
		out[i] = copy
	end
	return out
end

-- True when the localized gem name contains the (plain) search text.
function M.gemMatches(gemData, search)
	if not M.enabled or search == "" or not search:find("[\128-\255]") then
		return false
	end
	local name = M.gemName(gemData)
	return name ~= gemData.name and name:find(search, 1, true) ~= nil
end

-- Display name -> gemData, for a Chinese name typed into a gem slot.
function M.findGemByName(gemList, name)
	if not M.enabled or not name:find("[\128-\255]") then
		return nil
	end
	for _, gemData in pairs(gemList) do
		if M.gemName(gemData) == name then
			return gemData
		end
	end
end

-- Items ----------------------------------------------------------------------------------------

local itemIndex
local function items()
	if itemIndex == nil then
		itemIndex = false
		local bases, uniques, mods = load("bases"), load("uniques"), load("mods")
		if bases or uniques or mods then
			itemIndex = { bases = { }, uniques = { }, uniqueLines = { }, lines = { } }
			for name, entry in pairs(bases and bases.bases or { }) do
				itemIndex.bases[name] = zh(entry)
			end
			for name, entry in pairs(uniques and uniques.uniques or { }) do
				itemIndex.uniques[name] = zh(entry)
				itemIndex.uniqueLines[name] = entry.lines
			end
			-- Mod line templates by key: the generator's 'lines' table first, then templates of
			-- joined mod IDs when every mod with that key uses the same translation.
			for key, entry in pairs(mods and mods.lines or { }) do
				itemIndex.lines[key] = entry
			end
			local byKey, conflicts = { }, { }
			for _, mod in pairs(mods and mods.mods or { }) do
				for _, line in ipairs(mod.lines or { }) do
					if line.key and zh(line) then
						addUnique(byKey, line.key, (zh(line)), conflicts)
					end
				end
			end
			for key, template in pairs(byKey) do
				if not itemIndex.lines[key] then
					itemIndex.lines[key] = { [lang] = template }
				end
			end
		end
	end
	return itemIndex or nil
end

function M.baseName(name)
	if not M.enabled or type(name) ~= "string" then
		return name
	end
	local t = items()
	return t and t.bases[name] or name
end

function M.uniqueName(name)
	if not M.enabled or type(name) ~= "string" then
		return name
	end
	local t = items()
	return t and t.uniques[name] or name
end

-- Item title as the tooltip shows it (unique/rare name; rare names are random and stay English).
function M.itemTitle(item)
	if not M.enabled or not item.title then
		return item.title
	end
	if item.rarity == "UNIQUE" or item.rarity == "RELIC" then
		return M.uniqueName(item.title)
	end
	return item.title
end

-- Item name as lists show it: "Title, Base" or the base type line.
function M.itemName(item)
	if not M.enabled or not item or type(item.name) ~= "string" then
		return item and item.name
	end
	if item.title and item.baseName and item.name == item.title .. ", " .. item.baseName then
		return M.itemTitle(item) .. ", " .. M.baseName(item.baseName)
	end
	if item.baseName and item.name == item.baseName then
		return M.baseName(item.baseName)
	end
	return item.name
end

-- One mod line of an item (already formatted for display, may start with a colour code).
function M.modLine(line, item)
	if not M.enabled or type(line) ~= "string" then
		return line
	end
	local t = items()
	if not t then
		return line
	end
	local uniqueLines = item and item.title and (item.rarity == "UNIQUE" or item.rarity == "RELIC") and t.uniqueLines[item.title]
	return localizeWith(line, uniqueLines, t.lines)
end

-- Passive tree ---------------------------------------------------------------------------------

local passiveIndex
local function passives()
	if passiveIndex == nil then
		passiveIndex = false
		local t = load("passives")
		if t then
			passiveIndex = { nodes = t.nodes or { }, hosts = { }, options = { }, ascendancies = t.ascendancies or { }, classes = t.classes or { }, lines = { }, keyMaps = { } }
			local opts = t.node_options or { }
			passiveIndex.hosts = opts.hosts or { }
			passiveIndex.options = opts.options or { }
			-- Unanimous line templates across the tree, for stat lines a node gains from jewels.
			local conflicts, orders = { }, { }
			local function collect(entry)
				for _, line in ipairs(entry.lines or { }) do
					if type(line) == "table" and zh(line) then
						local text, textLang = zh(line)
						local value = text .. "\0" .. table.concat(type(line.order) == "table" and (line.order[1] and line.order or line.order[textLang]) or { }, ",")
						addUnique(passiveIndex.lines, line.key, value, conflicts)
						orders[value] = line
					end
				end
			end
			for _, entry in pairs(passiveIndex.nodes) do
				collect(entry)
			end
			for _, entry in pairs(passiveIndex.options) do
				collect(entry)
			end
			for key, value in pairs(passiveIndex.lines) do
				passiveIndex.lines[key] = orders[value]
			end
		end
	end
	return passiveIndex or nil
end

-- Table entry for a node as it is now (after class/ascendancy/attribute replacement), or nil.
local function nodeEntry(p, node)
	local id = tostring(node.id)
	local entry = p.nodes[id]
	if entry and entry.en == node.dn then
		return entry
	end
	for _, optionId in pairs(p.hosts[id] or { }) do
		local option = p.options[tostring(optionId)]
		if option and option.en == node.dn then
			return option
		end
	end
end

local function keyMap(p, entry)
	local map = p.keyMaps[entry]
	if not map then
		map = { }
		for _, line in ipairs(entry.lines or { }) do
			if type(line) == "table" and line.key then
				map[line.key] = line
			end
		end
		p.keyMaps[entry] = map
	end
	return map
end

-- Last-resort names for nodes the tree tables miss (fallback.json node_names: Traditional text
-- of the i18n project, shown until PoE2DB has the node).
local function fallbackNodeName(name)
	local f = load("fallback")
	return f and f.node_names and zh(f.node_names[name])
end

function M.nodeName(node)
	if not M.enabled or not node or type(node.dn) ~= "string" then
		return node and node.dn
	end
	local p = passives()
	local entry = p and nodeEntry(p, node)
	-- Ascendancy start nodes carry the ascendancy's name.
	local name = zh(entry) or (p and node.type == "AscendClassStart" and zh(p.ascendancies[node.dn]))
	if name then
		return name
	end
	-- Another node of the same name (the same notable in another tree version), then the fallback.
	local other = M.nodeNameText(node.dn)
	if other ~= node.dn then
		return other
	end
	return fallbackNodeName(node.dn) or node.dn
end

-- Stat line `index` of node.sd (`line` is the text about to be drawn; it can differ from
-- node.sd[index] when jewels scale the numbers).
function M.nodeLine(node, index, line)
	if not M.enabled or type(line) ~= "string" then
		return line
	end
	local p = passives()
	if not p then
		return line
	end
	local entry = nodeEntry(p, node)
	local map = entry and keyMap(p, entry)
	-- Wrapped stats (continuation lines start lower case) only use the node's own table, where a
	-- group is either complete or absent, so a sentence is never half Chinese.
	local sd = node.sd or { }
	local function wrapped(i)
		local text = sd[i]
		return type(text) == "string" and text:match("^%l") ~= nil
	end
	local whole = not (wrapped(index) or wrapped(index + 1))
	local global = whole and p.lines or nil
	-- Last, a whole line the tree tables miss ("8% increased Accuracy Rating" on a node of a newer
	-- tree) uses the item mod line templates, which say the same stat the same way.
	local t = whole and items()
	return localizeWith(line, map, global, t and t.lines or nil)
end

function M.ascendancyName(name)
	if not M.enabled or type(name) ~= "string" then
		return name
	end
	local p = passives()
	return p and zh(p.ascendancies[name]) or name
end

-- P10: base class name (class dropdown).
function M.className(name)
	if not M.enabled or type(name) ~= "string" then
		return name
	end
	local p = passives()
	return p and zh(p.classes[name]) or name
end

-- Localized name and stat lines of a node, for the tree search ("" when nothing is localized).
function M.nodeSearchText(node)
	if not M.enabled or not node or type(node.dn) ~= "string" then
		return ""
	end
	local parts = { }
	local name = M.nodeName(node)
	if name ~= node.dn then
		parts[#parts + 1] = name
	end
	for i, line in ipairs(node.sd or { }) do
		local text = M.nodeLine(node, i, line)
		if text ~= line then
			parts[#parts + 1] = text
		end
	end
	return table.concat(parts, "\n")
end

-- True when the localized item name or one of its mod lines contains the search text.
function M.itemMatches(item, search)
	if not M.enabled or search == "" or not search:find("[\128-\255]") then
		return false
	end
	local name = M.itemName(item)
	if name and name ~= item.name and name:find(search, 1, true) then
		return true
	end
	for _, list in ipairs{ item.enchantModLines or { }, item.runeModLines or { }, item.implicitModLines or { }, item.explicitModLines or { } } do
		for _, modLine in ipairs(list) do
			local text = M.modLine(modLine.line, item)
			if text ~= modLine.line and text:find(search, 1, true) then
				return true
			end
		end
	end
	return false
end

-- V10: lookups by English text alone, for text PoB draws directly (Compare tab, power report,
-- Trader query options) where no node, item or gem object is at hand.

-- Passive node name -> display name; names used by nodes with different translations stay English.
local nodeNames
function M.nodeNameText(name)
	if not M.enabled or type(name) ~= "string" then
		return name
	end
	if nodeNames == nil then
		nodeNames = { }
		local p = passives()
		local conflicts = { }
		for _, entry in pairs(p and p.nodes or { }) do
			addUnique(nodeNames, entry.en, (zh(entry)), conflicts)
		end
	end
	return nodeNames[name] or fallbackNodeName(name) or name
end

-- Trade site mod text ("#% increased Attack Speed (Local)", "# to Level of all Cold Spell Skills")
-- -> the PoE2DB mod template with '#' kept; "(Local)" is the trade site's word for a weapon or
-- armour's own stat (Tencent trade: "(区域)").
function M.tradeModText(text)
	if not M.enabled or type(text) ~= "string" or not text:find("#", 1, true) then
		return text
	end
	local t = items()
	if not t then
		return text
	end
	local body, isLocal = text:gsub("%s*%(Local%)$", "")
	local entry = t.lines[M.numberKey(body)]
	local template = zh(entry)
	if not template then
		return text
	end
	return template .. (isLocal > 0 and " (区域)" or "")
end

-- Any game name: gem/skill, passive node, unique, base type, class, ascendancy.
function M.nameText(name)
	if not M.enabled or type(name) ~= "string" or name == "" then
		return name
	end
	for _, lookup in ipairs({ M.gemNameText, M.uniqueName, M.baseName, M.nodeNameText, M.className, M.ascendancyName }) do
		local out = lookup(name)
		if out ~= name then
			return out
		end
	end
	return name
end

-- Game text for a string the interface tables also know in Simplified (AssistantUiFallback.lua has names
-- such as "Herald of Ash" and "Tabula Rasa"): the Traditional gem, item, notable or class name or mod
-- line, or nil. Only for Traditional terms. Words PoB mostly uses for a state or an item class stay
-- interface text.
local interfaceWords = { ["Shock"] = true, ["Freeze"] = true, ["Electrocute"] = true, ["Knockback"] = true, ["Ring"] = true, ["Corrosion"] = true, ["Momentum"] = true, ["Endurance"] = true }
local notables
function M.gameText(text)
	if lang ~= "zh_hant" or type(text) ~= "string" or text == "" or interfaceWords[text] then
		return nil
	end
	for _, lookup in ipairs({ M.gemNameText, M.uniqueName, M.baseName, M.className, M.ascendancyName }) do
		local out = lookup(text)
		if out ~= text then
			return out
		end
	end
	if notables == nil then
		notables = { }
		local p, conflicts = passives(), { }
		for _, entry in pairs(p and p.nodes or { }) do
			if entry.kind == "notable" or entry.kind == "keystone" then
				addUnique(notables, entry.en, (zh(entry)), conflicts)
			end
		end
	end
	if notables[text] then
		return notables[text]
	end
	local line = M.modLine(text)
	return line ~= text and line or nil
end

-- Gem tooltips (D02) ---------------------------------------------------------------------------
-- gem_tooltips.json (scripts/pob_gem_tooltips.py): per granted effect the stat/quality line
-- templates and the description, plus tags, header labels, header values and statSet labels.
-- GemTooltip.lua hands its tooltip to M.gemTooltip(tooltip, grantedEffect); the returned object
-- passes everything through to the tooltip and only rewrites AddLine text, by colour:
--   GEM          statSet / additional skill titles   -> gem names, then statset_labels
--   GEMINFO      "   Label: ^7value" header lines    -> labels + values; type line -> tags
--   ^x7F7F7F     tag line "Spell, AoE, Fire"           -> tags, one by one
--   GEMDESCRIPTION  description                       -> effects[id].description
--   anything else   stat and quality lines            -> effects[id].lines / quality
-- Not found means English; header lines with an unknown value are left whole for P10b.
local gemTipData
local function gemTips()
	if gemTipData == nil then
		local t = load("gem_tooltips") or false
		if t and lang == "zh_hant" and t.zh_hant then
			-- The word tables are Simplified { English = Chinese }; the Traditional ones lie over them.
			t = setmetatable({ }, { __index = t })
			for _, name in ipairs({ "tags", "labels", "statset_labels" }) do
				local simplified = getmetatable(t).__index
				t[name] = setmetatable(simplified.zh_hant[name] or { }, { __index = simplified[name] })
			end
		end
		gemTipData = t
	end
	return gemTipData or nil
end

local function spaces(text)
	return (text:gsub("%s+", " "):match("^ ?(.-) ?$"))
end

local function tipValue(t, value)
	if not value:find("%a") then
		return value
	end
	local entry = t.values[M.numberKey(value)]
	local template, templateLang = zh(entry)
	local filled = template and M.fill(value, template, entry.order, templateLang)
	-- Category values are gem family names ("Fork").
	local name = M.gemNameText(value)
	return filled or t.tags[value] or t.statset_labels[value] or (name ~= value and name or nil)
end

local uiTextModule
local function tipHeader(t, colour, line)
	local indent, label, value = line:match("^(%s*)([^:%^]+): %^7(.*)$")
	local zhLabel = label and t.labels[label]
	if not zhLabel then
		return nil
	end
	local valueColour = ""
	while true do
		local code = value:match("^%^x%x%x%x%x%x%x") or value:match("^%^%d")
		if not code then
			break
		end
		valueColour = valueColour .. code
		value = value:sub(#code + 1)
	end
	local zhValue = tipValue(t, value)
	if not zhValue then
		-- A value PoE2DB has no text for ("20 (Max)", "Instant"): when P10b knows the whole
		-- line it draws it in Tooltip:AddLine; otherwise only the label is translated.
		uiTextModule = uiTextModule or LoadModule("Modules/AssistantUiText")
		if uiTextModule.draw(colour .. line) ~= colour .. line then
			return nil
		end
		zhValue = value
	end
	return colour .. indent .. zhLabel .. "：^7" .. valueColour .. zhValue
end

local function tipTags(t, text)
	local parts = { }
	for part in (text .. ", "):gmatch("(.-), ") do
		parts[#parts + 1] = t.tags[part] or part
	end
	return table.concat(parts, ", ")
end

local GEM_COLOUR, INFO_COLOUR, DESC_COLOUR, TAG_COLOUR = "^x74CABF", "^x6F9A98", "^xBAAD85", "^x7F7F7F"

-- One line as GemTooltip draws it -> display line (English when not covered).
function M.gemTooltipLine(text, grantedEffect)
	if not M.enabled or type(text) ~= "string" then
		return text
	end
	local t = gemTips()
	if not t then
		return text
	end
	local colour = text:match("^%^x%x%x%x%x%x%x") or ""
	local body = text:sub(#colour + 1)
	if colour == GEM_COLOUR then
		local indent, name = body:match("^(%s*)(.-)$")
		local out = M.gemNameText(name)
		out = out ~= name and out or t.statset_labels[name] or t.tags[name]
		return out and colour .. indent .. out or text
	elseif colour == INFO_COLOUR then
		local out = tipHeader(t, colour, body)
		if out then
			return out
		end
		local indent, word = body:match("^(%s*)(%a[%a ]*)$")
		return word and t.tags[word] and colour .. indent .. t.tags[word] or text
	elseif colour == "" and body:match("^%s*%^x7F7F7F[^:]+$") then
		local indent, rest = body:match("^(%s*)%^x7F7F7F(.*)$")
		return indent .. TAG_COLOUR .. tipTags(t, rest)
	end
	local effect = grantedEffect and t.effects[grantedEffect.id]
	if not effect then
		return text
	end
	if colour == DESC_COLOUR then
		-- The gem's description line gets PoE2DB's Chinese, also where PoB still carries an older
		-- English text than PoE2DB's 1.0 one (119 gems, e.g. Blade of Night): the game shows the
		-- 1.0 text, and PoB's stat lines for these gems are 1.0 already.
		local d = effect.description
		if d and zh(d) and grantedEffect.description and spaces(body) == spaces(grantedEffect.description) then
			return colour .. zh(d)
		end
		return text
	end
	return localizeWith(text, effect.lines, effect.quality)
end

-- Tooltip wrapper for GemTooltip.lua. English mode gets the tooltip itself back.
local wrapped = setmetatable({ }, { __mode = "k" })
function M.gemTooltip(tooltip, grantedEffect)
	if not M.enabled or not gemTips() then
		return tooltip
	end
	local inner = wrapped[tooltip] and wrapped[tooltip].tooltip or tooltip
	local function addLine(self, size, text, ...)
		return inner:AddLine(size, M.gemTooltipLine(text, grantedEffect), ...)
	end
	local proxy = setmetatable({ }, {
		__index = function(_, key)
			if key == "AddLine" then
				return addLine
			end
			return inner[key]
		end,
		__newindex = inner,
	})
	wrapped[proxy] = { tooltip = inner }
	return proxy
end

-- Keyword popups (hold Alt over a passive's tooltip) ------------------------------------------

local function keywordEntry(id)
	if not M.enabled then
		return nil
	end
	local t = load("keywords")
	return t and t.keywords and t.keywords[id]
end

-- The words that mark a keyword in a tooltip, PoB's { shown word = keyword id }, with the Chinese
-- wordings added: the drawn lines are Chinese, or English where no translation exists.
function M.keywordWords(words)
	if not M.enabled or type(words) ~= "table" then
		return words
	end
	local out = { }
	for word, id in pairs(words) do
		out[word] = id
	end
	for _, id in pairs(words) do
		local entry = keywordEntry(id)
		if entry then
			for _, column in ipairs({ "zh_hans", lang }) do
				local list = { entry[column] or "", unpack(entry.words and entry.words[column] or { }) }
				for _, word in ipairs(list) do
					if word ~= "" then
						out[word] = out[word] or id
					end
				end
			end
		end
	end
	return out
end

-- Breaks text without spaces between words into rows of at most `width`, never inside a character
-- and not before closing punctuation.
local closing = { ["，"] = true, ["。"] = true, ["、"] = true, ["；"] = true, ["："] = true, ["）"] = true, ["！"] = true, ["？"] = true, ["%"] = true, ["」"] = true, ["”"] = true }
local function wrapChinese(text, size, width)
	local rows = { }
	for paragraph in (text .. "\n"):gmatch("([^\n]*)\n") do
		local row = ""
		-- one piece: a run of ASCII letters and digits, or a single character
		local pos = 1
		while pos <= #paragraph do
			local piece = paragraph:match("^[%w%.%+%-%%/']+", pos) or paragraph:match("^[%z\1-\127\194-\244][\128-\191]*", pos) or paragraph:sub(pos, pos)
			if row ~= "" and not closing[piece] and DrawStringWidth(size, "VAR", row .. piece) > width then
				rows[#rows + 1] = row
				row = piece == " " and "" or piece
			else
				row = row .. piece
			end
			pos = pos + #piece
		end
		rows[#rows + 1] = row
	end
	return table.concat(rows, "\n")
end

-- Name and explanation of a keyword as shown, or PoB's own where there is no translation.
function M.keywordPopup(id, name, text, size, width)
	local entry = keywordEntry(id)
	if not entry then
		return name, text
	end
	local shownName = entry.en == name and zh(entry) or name
	local shownText = zh(entry.text)
	return shownName, shownText and wrapChinese(shownText, size, width) or text
end

return M
