local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Priorities = require(ReplicatedStorage.Shared.constants.priorities)
local CharmSync = require(ReplicatedStorage.shared_packages["charm-sync"])
local AtomsToSync = require(ReplicatedStorage.Shared.store["atoms-to-sync"])
local Remotes = require(ReplicatedStorage.Shared.remotes)

local SyncService = {}
SyncService.__index = SyncService
SyncService.priority = Priorities.EXTRA_HIGH

export type Props = {
	syncer: typeof(CharmSync.server({ atoms = {} })),
}

export type Self = typeof(setmetatable({} :: Props, SyncService))

function SyncService.new(): Self
	local self = setmetatable({} :: Props, SyncService)

	self.syncer = CharmSync.server({
		atoms = AtomsToSync,
		autoSerialize = true,
		preserveHistory = false,
	})

	return self
end

function SyncService:OnStart()
	self.syncer:connect(function(player, payload)
		Remotes.charm.sync:fire(player, payload)
	end)

	Remotes.charm.init:connect(function(player)
		self.syncer:hydrate(player)
	end)
end

return SyncService
