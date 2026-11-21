-- PoE2 assistant (M05): build-driven search conditions and value sorting for PoB's Trader.
--
-- Gap filters: with the slot emptied, the resistances below their cap (`Missing<Elem>Resist`)
-- and the attributes below what the build requires (`Req<Attr>` - `<Attr>`) become trade
-- "and" filters on the pseudo totals, capped at what one item can reasonably carry.
-- Value sorting uses the same measures as the overlay (M06 / M08b): DPS = CombinedDPS (the
-- minion's for minion builds), survival = TotalEHP, percent change against the build as it is,
-- and value = percent per Divine Orb of price.
local M = { }

local chinese = os.getenv("POE2_ASSISTANT_LOCALE") == "zh-CN"
local function label(english, simplifiedChinese)
	return chinese and simplifiedChinese or english
end

-- Largest value one item is asked to bring (higher filters find nothing).
M.RESIST_CAP_PER_ITEM = 40
M.ATTRIBUTE_CAP_PER_ITEM = 50
M.RESISTS = {
	{ elem = "Fire", tradeId = "pseudo.pseudo_total_fire_resistance", name = label("Fire Resistance", "火焰抗性") },
	{ elem = "Cold", tradeId = "pseudo.pseudo_total_cold_resistance", name = label("Cold Resistance", "冰霜抗性") },
	{ elem = "Lightning", tradeId = "pseudo.pseudo_total_lightning_resistance", name = label("Lightning Resistance", "闪电抗性") },
}
M.ATTRIBUTES = {
	{ attr = "Str", tradeId = "pseudo.pseudo_total_strength", name = label("Strength", "力量") },
	{ attr = "Dex", tradeId = "pseudo.pseudo_total_dexterity", name = label("Dexterity", "敏捷") },
	{ attr = "Int", tradeId = "pseudo.pseudo_total_intelligence", name = label("Intelligence", "智慧") },
}

M.FILL_GAPS_LABEL = label("Fill res/attr gaps:", "补足抗性/属性缺口：")
M.FILL_GAPS_TOOLTIP = label(
	"Adds required filters for the resistances below cap and the missing attributes,\ncounted with this slot emptied (at most 40 resistance / 50 attribute per item).",
	"按清空本槽后的缺口加入必须满足的条件：未满的火/冰/电抗性、不足的力量/敏捷/智慧。\n单件最多要求抗性 40、属性 50。混沌抗性不自动加入。")
M.BUDGET_LABEL = label("Budget (Divine):", "整套预算（神圣石）：")
M.BUDGET_TOOLTIP = label(
	"When set, Find best fills its maximum price with what is left of the budget after the other slots' chosen items.",
	"填写后，“寻找最佳”的最高价格默认填入“预算 − 其他槽已选装备价格”（神圣石）。")
M.REMAINING_FORMAT = label("budget left %.1f divine", "预算剩余 %.1f 神圣石")
M.SEPARATOR = label(", ", "，")

-- Gaps of the build with `slotName` emptied: { { tradeId, value, name } } for the trade query.
function M.GapFilters(calcFunc, slotName)
	local output = calcFunc({ repSlotName = slotName, repItem = nil })
	local filters = { }
	for _, resist in ipairs(M.RESISTS) do
		local gap = output["Missing" .. resist.elem .. "Resist"] or 0
		if gap > 0 then
			table.insert(filters, { tradeId = resist.tradeId, value = math.min(math.ceil(gap), M.RESIST_CAP_PER_ITEM), name = resist.name })
		end
	end
	for _, attribute in ipairs(M.ATTRIBUTES) do
		local gap = (output["Req" .. attribute.attr] or 0) - (output[attribute.attr] or 0)
		if gap > 0 then
			table.insert(filters, { tradeId = attribute.tradeId, value = math.min(math.ceil(gap), M.ATTRIBUTE_CAP_PER_ITEM), name = attribute.name })
		end
	end
	return filters
end

-- Required mods for the generator: the user's own first, gap filters for stats not already required.
function M.MergeRequired(requiredMods, gapFilters)
	local merged, seen = { }, { }
	for _, entry in ipairs(requiredMods or { }) do
		table.insert(merged, entry)
		seen[entry.tradeId] = true
	end
	for _, entry in ipairs(gapFilters) do
		if not seen[entry.tradeId] then
			table.insert(merged, { tradeId = entry.tradeId, value = entry.value })
		end
	end
	return merged
end

-- Remaining budget in Divine Orbs: budget minus the other rows' chosen prices; nil without
-- a budget or when a chosen price has no rate.
function M.RemainingBudget(budget, totalPrice, exceptRow, convert)
	if not budget or budget <= 0 then
		return nil
	end
	local spent = 0
	for row, entry in pairs(totalPrice) do
		if row ~= exceptRow then
			local divines = convert(entry.currency, entry.amount)
			if not divines then
				return nil
			end
			spent = spent + divines
		end
	end
	return budget - spent
end

local function dps(output)
	if output.Minion and (output.CombinedDPS or 0) == 0 then
		return output.Minion.CombinedDPS or 0
	end
	return output.CombinedDPS or 0
end

-- DPS and effective life change of a tried item against the build as it is.
function M.Metrics(baseOutput, newOutput)
	local function change(before, after)
		return { before = before, after = after, absolute = after - before,
			percent = before ~= 0 and (after - before) / before * 100 or nil }
	end
	return {
		dps = change(dps(baseOutput), dps(newOutput)),
		ehp = change(baseOutput.TotalEHP or 0, newOutput.TotalEHP or 0),
	}
end

M.SORT_MODES = {
	DPS = label("DPS gain", "DPS 提升"),
	EHP = label("Effective life gain", "有效生命提升"),
	DPSPerDivine = label("DPS gain per Divine", "每神圣石 DPS 提升"),
	EHPPerDivine = label("Effective life gain per Divine", "每神圣石有效生命提升"),
}
M.SORT_ORDER = { "DPS", "EHP", "DPSPerDivine", "EHPPerDivine" }

-- Sort key for one mode: percent when the build has a base value, else the absolute change;
-- per Divine divides by the price (nil price -> nil key).
function M.SortKey(mode, metrics, divines)
	local metric = (mode == "DPS" or mode == "DPSPerDivine") and metrics.dps or metrics.ehp
	local value = metric.percent or metric.absolute
	if mode == "DPSPerDivine" or mode == "EHPPerDivine" then
		if not divines then
			return nil
		end
		return value / math.max(divines, 0.01)
	end
	return value
end

-- Short text for the result list and tooltip.
function M.Describe(mode, metrics, divines)
	local metric = (mode == "DPS" or mode == "DPSPerDivine") and metrics.dps or metrics.ehp
	local name = metric == metrics.dps and "DPS" or label("EHP", "有效生命")
	local text = metric.percent and string.format("%s %+.1f%%", name, metric.percent) or string.format("%s %+.0f", name, metric.absolute)
	if (mode == "DPSPerDivine" or mode == "EHPPerDivine") and divines then
		local key = M.SortKey(mode, metrics, divines)
		text = text .. string.format(metric.percent and label(" (%+.2f%% / div)", "（每神圣石 %+.2f%%）") or label(" (%+.1f / div)", "（每神圣石 %+.1f）"), key)
	end
	return text
end

function M.TooltipLines(metrics, divines)
	local lines = {
		string.format(label("DPS: %s", "DPS：%s"), metrics.dps.percent and string.format("%+.1f%%", metrics.dps.percent) or string.format("%+.0f", metrics.dps.absolute)),
		string.format(label("Effective life: %+.0f", "有效生命：%+.0f"), metrics.ehp.absolute),
	}
	if divines then
		table.insert(lines, string.format(label("Price: %.2f Divine", "价格：约 %.2f 神圣石"), divines))
	end
	return lines
end

return M
