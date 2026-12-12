--[[

	Minecart
	========

	Copyright (C) 2019-2021 Joachim Stolberg

	MIT
	See license.txt for more information

	Wrapper functions to get hopper support for other mods

]]--

-- for lazy programmers
local M = minetest.get_meta

local CacheForFuelNodeNames = {}

local function is_fuel(stack)
	local name = stack:get_name()
	if CacheForFuelNodeNames[name] then
		return true
	end
	if minetest.get_craft_result({method="fuel", width=1, items={stack}}).time ~= 0 then
		CacheForFuelNodeNames[name] = true
	end
	return CacheForFuelNodeNames[name]
end

------------------------------------------------------------------------------
-- Signs Bot
------------------------------------------------------------------------------

minecart.register_inventory({"signs_bot:box"}, {
	put = {
		listname = "main",
	},
	take = {
		listname = "main",
	},
})

------------------------------------------------------------------------------
-- default
------------------------------------------------------------------------------

minecart.register_inventory({"default:chest", "default:chest_open"}, {
	put = {
		listname = "main",
	},
	take = {
		listname = "main",
	},
})

minecart.register_inventory({"default:chest_locked", "default:chest_locked_open"}, {
	put = {
		allow_inventory_put = function(pos, stack, player_name)
			local owner = M(pos):get_string("owner")
			return owner == player_name
		end,
		listname = "main",
	},
	take = {
		allow_inventory_take = function(pos, stack, player_name)
			local owner = M(pos):get_string("owner")
			return owner == player_name
		end,
		listname = "main",
	},
})

minecart.register_inventory({"default:furnace", "default:furnace_active"}, {
	put = {
		-- distinguish between fuel and other items
		put_item = function(pos, stack, player_name)
			local inv = minetest.get_inventory({type="node", pos=pos})
			local listname = is_fuel(stack) and "fuel" or "src"
			local leftover = inv:add_item(listname, stack)
			minetest.get_node_timer(pos):start(1.0)
			if leftover:get_count() > 0 then
				return leftover
			end
		end,
	},
	take = {
		-- fuel can't be taken
		listname = "dst",
	},
})

------------------------------------------------------------------------------
-- connected_chests
------------------------------------------------------------------------------

local ConnectedChestOffset = {
	[0] = {x = -1, z = 0},
	[1] = {x = 0, z = 1},
	[2] = {x = 1, z = 0},
	[3] = {x = 0, z = -1},
}

local function connected_chest_inventory(pos)
	local node = minetest.get_node(pos)
	if node.name:find("_connected_right", 1, true) then
		local offset = ConnectedChestOffset[node.param2]
		if not offset then
			return nil
		end
		local left_pos = {x = pos.x + offset.x, y = pos.y, z = pos.z + offset.z}
		local left_node = minetest.get_node(left_pos)
		if not left_node.name:find("_connected_left", 1, true)
				or left_node.param2 ~= node.param2 then
			return nil
		end
		return minetest.get_inventory({type = "node", pos = left_pos}), left_pos
	end
	return minetest.get_inventory({type = "node", pos = pos}), pos
end

local function connected_chest_put_item(pos, stack, player_name)
	local inv = connected_chest_inventory(pos)
	if not inv then
		return stack
	end
	return inv:add_item("main", stack)
end

local function connected_chest_take_item(pos, num, player_name)
	local inv = connected_chest_inventory(pos)
	if not inv then
		return nil
	end
	return minecart.inv_take_items(inv, "main", num)
end

local function connected_chest_untake_item(pos, stack)
	local inv = connected_chest_inventory(pos)
	if not inv then
		return stack
	end
	return inv:add_item("main", stack)
end

local function connected_chest_locked_put_item(pos, stack, player_name)
	local inv, inv_pos = connected_chest_inventory(pos)
	if not inv or M(inv_pos):get_string("owner") ~= player_name then
		return stack
	end
	return inv:add_item("main", stack)
end

local function connected_chest_locked_take_item(pos, num, player_name)
	local inv, inv_pos = connected_chest_inventory(pos)
	if not inv or M(inv_pos):get_string("owner") ~= player_name then
		return nil
	end
	return minecart.inv_take_items(inv, "main", num)
end

minecart.register_inventory({
	"default:chest_connected_left",
	"default:chest_connected_right",
	"default:chest_connected_left_open",
	"default:chest_connected_right_open",
}, {
	put = {
		put_item = connected_chest_put_item,
	},
	take = {
		take_item = connected_chest_take_item,
		untake_item = connected_chest_untake_item,
	},
})

minecart.register_inventory({
	"default:chest_locked_connected_left",
	"default:chest_locked_connected_right",
	"default:chest_locked_connected_left_open",
	"default:chest_locked_connected_right_open",
}, {
	put = {
		put_item = connected_chest_locked_put_item,
	},
	take = {
		take_item = connected_chest_locked_take_item,
		untake_item = connected_chest_untake_item,
	},
})

------------------------------------------------------------------------------
-- digtron
------------------------------------------------------------------------------

minecart.register_inventory({"digtron:inventory"}, {
	put = {
		listname = "main",
	},
	take = {
		listname = "main",
	},
})

minecart.register_inventory({"digtron:fuelstore"}, {
	put = {
		listname = "fuel",
	},
	take = {
		listname = "fuel",
	},
})

minecart.register_inventory({"digtron:combined_storage"}, {
	put = {
		-- distinguish between fuel and other items
		put_item = function(pos, stack, player_name)
			local inv = minetest.get_inventory({type="node", pos=pos})
			local listname = is_fuel(stack) and "fuel" or "main"
			local leftover = inv:add_item(listname, stack)
			if leftover:get_count() > 0 then
				return leftover
			end
		end,
	},
	take = {
		-- fuel can't be taken
		listname = "main",
	},
})

------------------------------------------------------------------------------
-- protector
------------------------------------------------------------------------------

minecart.register_inventory({"protector:chest"}, {
	put = {
		listname = "main",
	},
	take = {
		listname = "main",
	},
})
