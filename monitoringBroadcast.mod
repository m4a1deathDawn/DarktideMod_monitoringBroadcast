return {
	run = function()
		fassert(rawget(_G, "new_mod"), "`monitoringBroadcast` encountered an error loading the Darktide Mod Framework.")

		new_mod("monitoringBroadcast", {
			mod_script       = "monitoringBroadcast/scripts/mods/monitoringBroadcast/monitoringBroadcast",
			mod_data         = "monitoringBroadcast/scripts/mods/monitoringBroadcast/monitoringBroadcast_data",
			mod_localization = "monitoringBroadcast/scripts/mods/monitoringBroadcast/monitoringBroadcast_localization",
		})
	end,
	packages = {},
}
