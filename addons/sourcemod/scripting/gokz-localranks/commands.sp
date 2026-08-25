void RegisterCommands()
{
	RegAdminCmd("sm_updatemappool", CommandUpdateMapPool, ADMFLAG_ROOT, "[KZ] Update the ranked map pool with the list of maps in cfg/sourcemod/gokz/gokz-localranks-mappool.cfg.");
	RegAdminCmd("sm_deletetime", CommandDeleteTime, ADMFLAG_ROOT, "[KZ] Remove a time by it's id. Usage: !deletetime <id>");
	RegAdminCmd("sm_setcheater", CommandSetCheater, ADMFLAG_ROOT, "[KZ] Set a SteamID as a cheater. Usage: !setcheater <STEAM_1:X:X>");
	RegAdminCmd("sm_setnotcheater", CommandSetNotCheater, ADMFLAG_ROOT, "[KZ] Set a SteamID as not a cheater. Usage: !setnotcheater <STEAM_1:X:X>");
	RegAdminCmd("sm_deletejump", CommandDeleteJump, ADMFLAG_ROOT, "[KZ] Remove a jumpstat by it's id. Usage: !deletejump <id>");
	RegAdminCmd("sm_deletealljumps", CommandDeleteAllJumps, ADMFLAG_ROOT, "[KZ] Remove all jumpstats of a SteamID. Usage: !deletealljumps <STEAM_1:X:X>");
	RegAdminCmd("sm_cachejs", CommandCacheJS, ADMFLAG_ROOT);
}

static Action CommandUpdateMapPool(int client, int args)
{
	DB_UpdateRankedMapPool(client);
	return Plugin_Handled;
}

static Action CommandDeleteTime(int client, int args)
{
	int timeID;
	if (!GetCmdArgIntEx(1, timeID))
	{
		GOKZ_PrintToChat(client, true, "%t", "Delete Time Usage");
		return Plugin_Handled;
	}
	DeleteTime(client, timeID);
	GOKZ_PrintToChat(client, true, "%t", "Time Deleted", timeID);
	return Plugin_Handled;
}

static Action CommandSetCheater(int client, int args)
{
	char steamID2[64];
	GetCmdArgString(steamID2, sizeof(steamID2));
	int steamAccountID = Steam2ToSteamAccountID(steamID2);
	if (steamAccountID == -1)
	{
		GOKZ_PrintToChat(client, true, "%t", "Invalid SteamID");
		return Plugin_Handled;
	}
	SetCheaterBySteamAccountID(steamAccountID, true, client);
	GOKZ_PrintToChat(client, true, "%t", "Set Cheater", steamID2);
	return Plugin_Handled;
}

static Action CommandSetNotCheater(int client, int args)
{
	char steamID2[64];
	GetCmdArgString(steamID2, sizeof(steamID2));
	int steamAccountID = Steam2ToSteamAccountID(steamID2);
	if (steamAccountID == -1)
	{
		GOKZ_PrintToChat(client, true, "%t", "Invalid SteamID");
		return Plugin_Handled;
	}
	SetCheaterBySteamAccountID(steamAccountID, false, client);
	GOKZ_PrintToChat(client, true, "%t", "Set Not Cheater", steamID2);
	return Plugin_Handled;
}

static Action CommandDeleteJump(int client, int args)
{
	int jumpID;
	if (!GetCmdArgIntEx(1, jumpID))
	{
		GOKZ_PrintToChat(client, true, "%t", "Delete Jump Usage");
		return Plugin_Handled;
	}
	DeleteJump(client, jumpID);
	GOKZ_PrintToChat(client, true, "%t", "Jump Deleted", jumpID);
	return Plugin_Handled;
}

static Action CommandDeleteAllJumps(int client, int args)
{
	char steamID2[64];
	GetCmdArgString(steamID2, sizeof(steamID2));
	int steamAccountID = Steam2ToSteamAccountID(steamID2);
	if (steamAccountID == -1)
	{
		GOKZ_PrintToChat(client, true, "%t", "Invalid SteamID");
		return Plugin_Handled;
	}
	DeleteAllJumps(client, steamAccountID);
	GOKZ_PrintToChat(client, true, "%t", "All Jumps Deleted", steamID2);
	return Plugin_Handled;
}

static Action CommandCacheJS(int client, int args)
{
	CachePBJumpStats(client);
	return Plugin_Handled;
}
