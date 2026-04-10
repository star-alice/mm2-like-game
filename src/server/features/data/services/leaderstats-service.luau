local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PlayerData = require(ReplicatedStorage.Shared.store.atoms["players-data"])
local Loader = require(ReplicatedStorage.Shared["hineko-framework"])
local Charm = require(ReplicatedStorage.shared_packages.charm)
local PlayerDataTemplate = require(ReplicatedStorage.Shared.templates.data["player-data-template"])

local effect = Charm.effect

local LeaderstatsService = {}
LeaderstatsService.__index = LeaderstatsService

export type Props = {
	_dataUpdateCleanups: { [Player]: () -> () },
}

export type Self = typeof(setmetatable({} :: Props, LeaderstatsService))

function LeaderstatsService.new(): Self
	local self = setmetatable({} :: Props, LeaderstatsService)
	self._dataUpdateCleanups = {}
	return self
end

function LeaderstatsService:UpdateLeaderstatsValues(player: Player, data: PlayerDataTemplate.DataType)
	local leaderstats = player:FindFirstChild("leaderstats")
	if not leaderstats then
		return
	end

	local level = leaderstats:FindFirstChild("level")
	if not level then
		level = Instance.new("IntValue")
		level.Name = "Level"
		level.Parent = leaderstats
	end

	level.Value = data.level
end

function LeaderstatsService:OnPlayerAdded(player: Player)
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	self._dataUpdateCleanups[player] = effect(function()
		local data = PlayerData:get(player)
		if not data then
			return
		end

		self:UpdateLeaderstatsValues(player, data)
	end)
end

function LeaderstatsService:OnPlayerRemoving(player: Player)
	if self._dataUpdateCleanups[player] then
		self._dataUpdateCleanups[player]()
		self._dataUpdateCleanups[player] = nil
	end
end

Loader:implements(LeaderstatsService, "OnPlayerAdded", "OnPlayerRemoving")
return LeaderstatsService
