-- SpeedyMultiSave
-- Copyright (c) iSpeedyG LLC. All rights reserved.

local runBackup

local function loadComponent(_name)
	error("Run the compiled XML built by build_plugin.py.")
end

local function Main(...)
	if not runBackup then
		runBackup = loadComponent("SpeedyMultiSaveCore")

		if type(runBackup) ~= "function" then
			error("The backup component did not load correctly.")
		end
	end

	return runBackup(...)
end

return Main
