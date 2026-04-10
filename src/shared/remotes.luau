local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remo = require(ReplicatedStorage.shared_packages.remo)

type Remotes = {
	charm: {
		init: Remo.ClientToServer,
		sync: Remo.ServerToClient<{}>,
	},
}

return Remo.createRemotes({
	charm = Remo.namespace({
		init = Remo.remote(),
		sync = Remo.remote(),
	}),
}) :: Remotes
