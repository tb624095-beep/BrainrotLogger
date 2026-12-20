local Logger = {}

local function validatePlayer(player)
	if typeof(player) ~= "Instance" or not player:IsA("Player") then
		error("player must be a Player", 3)
	end
end

local function validateItemId(itemId)
	if type(itemId) ~= "string" or itemId == "" then
		error("itemId must be a non-empty string", 3)
	end
end

local function validateCount(value, name)
	if type(value) ~= "number" or value < 0 or value % 1 ~= 0 then
		error(name .. " must be a non-negative integer", 3)
	end
end

local function validateInventory(inventory)
	if type(inventory) ~= "table" then
		error("inventory must be a table", 3)
	end
end

function Logger.Record(player, itemId, before, after, reason)
	validatePlayer(player)
	validateItemId(itemId)
	validateCount(before, "before")
	validateCount(after, "after")

	local delta = after - before
	if delta == 0 then
		return
	end

	print(string.format(
		"[Inventory] %s (%d): %s %d -> %d (%+d), reason=%s",
		player.Name,
		player.UserId,
		itemId,
		before,
		after,
		delta,
		tostring(reason or "unspecified")
	))
end

function Logger.Add(player, inventory, itemId, amount, reason)
	validatePlayer(player)
	validateInventory(inventory)
	validateItemId(itemId)
	if type(amount) ~= "number" or amount <= 0 or amount % 1 ~= 0 then
		error("amount must be a positive integer", 2)
	end

	local before = inventory[itemId] or 0
	validateCount(before, "inventory count")
	local after = before + amount

	inventory[itemId] = after
	Logger.Record(player, itemId, before, after, reason)
end

function Logger.Remove(player, inventory, itemId, amount, reason)
	validatePlayer(player)
	validateInventory(inventory)
	validateItemId(itemId)
	if type(amount) ~= "number" or amount <= 0 or amount % 1 ~= 0 then
		error("amount must be a positive integer", 2)
	end

	local before = inventory[itemId] or 0
	validateCount(before, "inventory count")
	if amount > before then
		error("cannot remove more items than the inventory contains", 2)
	end

	local after = before - amount
	inventory[itemId] = after
	Logger.Record(player, itemId, before, after, reason)
end

return Logger
