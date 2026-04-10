local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Globals = require(ReplicatedStorage.Shared.constants.globals)
local HinekoFramework = require(ReplicatedStorage.Shared["hineko-framework"])

HinekoFramework:debugMode(Globals.IS_STUDIO)
HinekoFramework:addPath(script.Parent.features)
HinekoFramework:ignite()
