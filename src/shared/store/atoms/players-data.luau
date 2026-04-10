local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PlayerDataTemplate = require(ReplicatedStorage.Shared.templates.data["player-data-template"])
local Charm = require(ReplicatedStorage.shared_packages.charm)

local PlayerData = {}
PlayerData.atom = Charm.atom({} :: { [string]: PlayerDataTemplate.DataType })

function PlayerData:set(player: Player, data: PlayerDataTemplate.DataType)
	self.atom(function(oldState)
		local newState = table.clone(oldState)
		newState[tostring(player.UserId)] = data
		return newState
	end)
end

function PlayerData:get(player: Player): PlayerDataTemplate.DataType?
	return self.atom()[tostring(player.UserId)]
end

function PlayerData:remove(player: Player)
	self.atom(function(oldState)
		local newState = table.clone(oldState)
		newState[tostring(player.UserId)] = nil
		return newState
	end)
end

function PlayerData:update(player: Player, updater: (PlayerDataTemplate.DataType) -> PlayerDataTemplate.DataType)
	local userId = tostring(player.UserId)

	self.atom(function(oldState)
		local newState = table.clone(oldState)
		local playerData = newState[userId]
		if playerData then
			newState[userId] = updater(playerData)
		end
		return newState
	end)
end

return PlayerData
