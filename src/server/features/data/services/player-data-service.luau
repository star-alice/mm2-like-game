local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TableUtils = require(ReplicatedStorage.Shared.utils["table-utils"])
local Globals = require(ReplicatedStorage.Shared.constants.globals)
local Priorities = require(ReplicatedStorage.Shared.constants.priorities)
local ProfileStore = require(ReplicatedStorage.server_packages.profilestore)
local Loader = require(ReplicatedStorage.Shared["hineko-framework"])
local MockTemplate = require(ReplicatedStorage.Shared.templates.data["player-data-mock-template"])
local Template = require(ReplicatedStorage.Shared.templates.data["player-data-template"])
local PlayerData = require(ReplicatedStorage.Shared.store.atoms["players-data"])
local Charm = require(ReplicatedStorage.shared_packages.charm)

local PlayerDataService = {}
PlayerDataService.__index = PlayerDataService
PlayerDataService.priority = Priorities.EXTRA_HIGH

export type Props<T> = {
	store: ProfileStore.ProfileStore<T>,
	_profiles: { [Player]: ProfileStore.Profile<T> },
	_dataUpdateCleanups: { [Player]: () -> () },
}

export type Self<T> = typeof(setmetatable({} :: Props<T>, PlayerDataService))

local effect = Charm.effect

local PLAYER_STORE_KEY = "PlayerData"

function PlayerDataService.new<T>(): Self<T>
	local self = setmetatable({}, PlayerDataService)
	self.store = ProfileStore.New(PLAYER_STORE_KEY, Template)
	self._profiles = {}
	self._dataUpdateCleanups = {}

	if Globals.IS_STUDIO then
		self.store = self.store.Mock
	end

	return self
end

function PlayerDataService:OnStart()
	for _, player in Players:GetPlayers() do
		self:OnPlayerAdded(player)
	end
end

function PlayerDataService.OnPlayerAdded<T>(self: Self<T>, player: Player)
	local userId = tostring(player.UserId)
	local profile = self.store:StartSessionAsync(userId, {
		Cancel = function()
			return player.Parent ~= nil
		end,
	})

	if not profile then
		player:Kick("Profile load fail - Please rejoin")
		return
	end

	if Globals.IS_SERVER then
		profile.Data = TableUtils.deepCopy(MockTemplate)
	end

	profile:AddUserId(player.UserId)
	profile:Reconcile()
	profile.OnSessionEnd:Connect(function()
		self._profiles[player] = nil
		player:Kick("Profile session end - Please rejoin")
	end)

	if player.Parent ~= Players then
		profile:EndSession()
		return
	end

	self._dataUpdateCleanups[player] = effect(function()
		local data = PlayerData:get(player)
		if data then
			profile.Data = data
		end
	end)

	self._profiles[player] = profile
	PlayerData:set(player, profile.Data)
	print(`[DataService] Profile loaded successfully for player: {player.Name}`)
end

function PlayerDataService:OnPlayerRemoving(player: Player)
	local profile = self._profiles[player]
	if profile then
		profile:EndSession()
	end

	if self._dataUpdateCleanups[player] then
		self._dataUpdateCleanups[player]()
		self._dataUpdateCleanups[player] = nil
	end

	PlayerData:remove(player)
end

Loader:implements(PlayerDataService, "OnPlayerAdded", "OnPlayerRemoving")
return PlayerDataService
