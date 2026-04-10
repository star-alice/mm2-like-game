local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Priorities = require(ReplicatedStorage.Shared.constants.priorities)
local AtomsToSync = require(ReplicatedStorage.Shared.store["atoms-to-sync"])
local CharmSync = require(ReplicatedStorage.shared_packages["charm-sync"])
local Remotes = require(ReplicatedStorage.Shared.remotes)

local SyncController = {}
SyncController.__index = SyncController
SyncController.priority = Priorities.EXTRA_HIGH

export type Props = {
	syncer: typeof(CharmSync.client({ atoms = {} })),
}

export type Self = typeof(setmetatable({} :: Props, SyncController))

function SyncController.new(): Self
	local self = setmetatable({} :: Props, SyncController)

	self.syncer = CharmSync.client({
		atoms = AtomsToSync,
	})

	return self
end

function SyncController:OnStart()
	Remotes.charm.sync:connect(function(...)
		self.syncer:sync(...)
	end)

	Remotes.charm.init:fire()
end

return SyncController
