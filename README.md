# BrainrotLogger

A small server-side Roblox ModuleScript for recording inventory count changes to the server output. It does not persist data or send it over the network.

## Install

1. In Roblox Studio, create a `ModuleScript` named `BrainrotLogger` under `ServerScriptService`.
2. Copy the contents of [`BrainrotLogger.lua`](BrainrotLogger.lua) into it.
3. Require it from a normal server `Script` and call it only after your server has validated the inventory operation.

```lua
local Players = game:GetService("Players")
local Logger = require(game:GetService("ServerScriptService"):WaitForChild("BrainrotLogger"))
local inventories = {}

Players.PlayerAdded:Connect(function(player)
	local inventory = {
		Brainrot_Capybara = 1,
	}
	inventories[player.UserId] = inventory

	Logger.Add(player, inventory, "Brainrot_Capybara", 1, "purchase")
end)

Players.PlayerRemoving:Connect(function(player)
	inventories[player.UserId] = nil
end)
```

`Add` and `Remove` mutate the supplied server-side table and print the before/after counts, delta, player, item, and reason. Counts must be non-negative integers; removals larger than the current count raise an error. Integrate these calls into server-authoritative game logic—never let a client directly choose arbitrary inventory changes.

This logger is intentionally a regular ModuleScript, not a `loadstring(HttpGet())` loader. Keep it in `ServerScriptService` so clients cannot access its code.
