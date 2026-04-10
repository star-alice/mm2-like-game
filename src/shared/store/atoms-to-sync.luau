local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CharmSync = require(ReplicatedStorage.shared_packages["charm-sync"])
local PlayerData = require(ReplicatedStorage.Shared.store.atoms["players-data"])

local atomsToSync = CharmSync.flatten({
	player_data = PlayerData.atom,
})

return atomsToSync
