describe("Radius jewel effect of passive skills", function()
	local socket, small

	local function lifeWith(...)
		local item = new("Item"):Item("Rarity: RARE\nTest\nTime-Lost Sapphire\nRadius: Small\nImplicits: 0\n" .. table.concat({ ... }, "\n"))
		for _, modLine in ipairs(item.explicitModLines) do
			assert.is_nil(modLine.extra)
		end
		build.itemsTab:AddItem(item, true)
		build.itemsTab.sockets[socket.id]:SetSelItemId(item.id)
		build.buildFlag = true
		runCallback("OnFrame")
		build.calcsTab:BuildOutput()
		return build.calcsTab.mainEnv.player.modDB:Sum("BASE", nil, "Life")
	end

	before_each(function()
		newBuild()
		runCallback("OnFrame")
		-- the socket whose shortest path has the most small passives in its Large radius
		socket, small = nil, 0
		for id, node in pairs(build.spec.nodes) do
			if node.type == "Socket" and node.nodesInRadius and node.path and build.itemsTab.sockets[id] then
				local count = 0
				for _, pathNode in ipairs(node.path) do
					if node.nodesInRadius[3][pathNode.id] and pathNode.type == "Normal" and not pathNode.isAttribute then
						count = count + 1
					end
				end
				if count > small or (count == small and socket and id < socket.id) then
					socket, small = node, count
				end
			end
		end
		build.spec:AllocNode(socket)
		build.buildFlag = true
		runCallback("OnFrame")
		assert.is_true(small > 0)
	end)

	local grant, large = "Small Passive Skills in Radius also grant +8 to maximum Life", "Upgrades Radius to Large"

	it("is lowered by the Large radius prefix", function()
		local base = lifeWith(large)
		assert.are.equals(8 * small, lifeWith(large, grant) - base)
		assert.are.equals(6 * small, lifeWith(large, grant, "25% reduced Effect of Small Passive Skills in Radius") - base)
	end)

	it("adds reductions and increases on one jewel", function()
		local base = lifeWith(large)
		assert.are.equals(8 * small, lifeWith(large, grant, "25% reduced Effect of Small Passive Skills in Radius", "25% increased Effect of Small Passive Skills in Radius") - base)
		assert.are.equals(8 * small, lifeWith(large, grant, "25% increased Effect of Small Passive Skills in Radius", "25% reduced Effect of Small Passive Skills in Radius") - base)
	end)

	it("reads 1.0 wordings of granted modifiers", function()
		for _, line in ipairs({ "3% increased Impale Magnitude", "Hazards have 5% Surpassing Chance to Rearm" }) do
			local modList, extra = modLib.parseMod(line)
			assert.is_nil(extra)
			assert.are.equals(1, #modList)
		end
	end)
end)
