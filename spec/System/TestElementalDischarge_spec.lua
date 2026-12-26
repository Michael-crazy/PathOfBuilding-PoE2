describe("TestElementalDischarge", function()
	before_each(function()
		newBuild()
	end)

	local function skill(consumed, customMods)
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nAshen Staff")
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Firebolt 15/0  1\nElemental Discharge 1/0  1")
		build.mainSocketGroup = #build.skillsTab.socketGroupList
		local group = build.skillsTab.socketGroupList[build.mainSocketGroup]
		for _, name in ipairs({ "Ignite", "Freeze", "Shock" }) do
			build.configTab.input["condition"..name.."Consumed"] = consumed[name] or false
		end
		build.configTab.input.customMods = customMods or ""
		build.configTab:BuildModList()
		runCallback("OnFrame")
		for index, activeSkill in ipairs(group.displaySkillList) do
			if activeSkill.activeEffect.grantedEffect.id == "TriggeredElementalDischargePlayer" then
				group.mainActiveSkill = index
			end
		end
		build.buildFlag = true
		runCallback("OnFrame")
		assert.are.equals("TriggeredElementalDischargePlayer", build.calcsTab.mainEnv.player.mainSkill.activeEffect.grantedEffect.id)
		return build.calcsTab.mainOutput
	end
	local toChaos = "100% of Elemental Damage Converted to Chaos Damage"

	it("deals only the elements of the consumed ailments", function()
		local out = skill({ Ignite = true })
		assert.is_true(out.FireHitAverage > 0)
		assert.are.equals(0, out.ColdHitAverage)
		assert.are.equals(0, out.LightningHitAverage)
	end)

	it("deals nothing without a consumed ailment, even when converted", function()
		assert.are.equals(0, skill({ }).AverageDamage)
		newBuild()
		assert.are.equals(0, skill({ }, toChaos).AverageDamage)
	end)

	it("keeps the consumed element's damage after conversion to chaos", function()
		local fire = skill({ Ignite = true }).FireSummedMinBase
		newBuild()
		local out = skill({ Ignite = true }, toChaos)
		assert.is_true(fire > 0 and math.abs(fire - out.ChaosSummedMinBase) < 0.01)
		assert.are.equals(0, out.FireHitAverage)
		assert.are.equals(0, out.ColdHitAverage)
	end)

	it("converts only the consumed elements", function()
		local one = skill({ Ignite = true }, toChaos).ChaosMin
		newBuild()
		local all = skill({ Ignite = true, Freeze = true, Shock = true }, toChaos).ChaosMin
		assert.is_true(all > one)
	end)

	it("applies the same rule to the skill triggered by consuming Ignite", function()
		local rule = data.skills.TriggeredElementalDischargeOnConsumeIgnitePlayer.statSets[1].statMap["elemental_discharge_no_physical_chaos_damage"]
		local names = { }
		for _, mod in ipairs(rule) do names[mod.name] = true end
		assert.is_true(names.DealNoBaseCold and names.DealNoBaseLightning and names.DealNoBaseChaos and names.DealNoBasePhysical)
		assert.is_nil(names.DealNoBaseFire)
	end)
end)
