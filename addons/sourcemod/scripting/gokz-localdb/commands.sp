void RegisterCommands()
{
	RegConsoleCmd("sm_savetimersetup", Command_SaveTimerSetup, "[KZ] Save the current timer setup (virtual buttons and start position).");
	RegConsoleCmd("sm_sts", Command_SaveTimerSetup, "[KZ] Save the current timer setup (virtual buttons and start position).");
	RegConsoleCmd("sm_loadtimersetup", Command_LoadTimerSetup, "[KZ] Load the saved timer setup (virtual buttons and start position).");
	RegConsoleCmd("sm_lts", Command_LoadTimerSetup, "[KZ] Load the saved timer setup (virtual buttons and start position).");
}

public Action Command_SaveTimerSetup(int client, int args)
{
	DB_SaveTimerSetup(client);
	return Plugin_Handled;
}

public Action Command_LoadTimerSetup(int client, int args)
{
	DB_LoadTimerSetup(client, true);
	return Plugin_Handled;
}
