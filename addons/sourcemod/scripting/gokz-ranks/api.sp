static GlobalForward H_PrintWRTimes;
static GlobalForward H_PrintPBTimes;
static GlobalForward H_PrintPBJumpstats;
static GlobalForward H_PrintAverageTimes;
static GlobalForward H_GetMapTopLeaderboards;
static GlobalForward H_OpenMapTopLeaderboardMenu;
static GlobalForward H_GetPlayerTopLeaderboards;
static GlobalForward H_OpenPlayerTopLeaderboardMenu;
static GlobalForward H_GetRecentRecordsCategories;
static GlobalForward H_OpenRecentRecordsMenu;



// =====[ FORWARDS ]=====

void CreateGlobalForwards()
{
	H_PrintWRTimes = new GlobalForward("GOKZ_RK_PrintWRTimes", ET_Ignore, Param_Cell, Param_String, Param_Cell, Param_Cell);
	H_PrintPBTimes = new GlobalForward("GOKZ_RK_PrintPBTimes", ET_Ignore, Param_Cell, Param_Cell, Param_String, Param_Cell, Param_Cell);
	H_PrintPBJumpstats = new GlobalForward("GOKZ_RK_PrintPBJumpstats", ET_Ignore, Param_Cell, Param_Cell, Param_Cell, Param_Cell);
	H_PrintAverageTimes = new GlobalForward("GOKZ_RK_PrintAverageTimes", ET_Ignore, Param_Cell, Param_String, Param_Cell, Param_Cell);
	H_GetMapTopLeaderboards = new GlobalForward("GOKZ_RK_GetMapTopLeaderboards", ET_Ignore, Param_Cell, Param_Cell, Param_String, Param_Cell, Param_Cell);
	H_OpenMapTopLeaderboardMenu = new GlobalForward("GOKZ_RK_OpenMapTopLeaderboardMenu", ET_Ignore, Param_String, Param_Cell, Param_String, Param_Cell, Param_Cell);
	H_GetPlayerTopLeaderboards = new GlobalForward("GOKZ_RK_GetPlayerTopLeaderboards", ET_Ignore, Param_Cell, Param_Cell, Param_Cell);
	H_OpenPlayerTopLeaderboardMenu = new GlobalForward("GOKZ_RK_OpenPlayerTopLeaderboardMenu", ET_Ignore, Param_String, Param_Cell, Param_Cell);
	H_GetRecentRecordsCategories = new GlobalForward("GOKZ_RK_GetRecentRecordsCategories", ET_Ignore, Param_Cell, Param_Cell, Param_Cell);
	H_OpenRecentRecordsMenu = new GlobalForward("GOKZ_RK_OpenRecentRecordsMenu", ET_Ignore, Param_String, Param_Cell, Param_Cell);
}

void Call_PrintWRTimes(int client, const char[] mapName, int course, int mode)
{
	Call_StartForward(H_PrintWRTimes);
	Call_PushCell(client);
	Call_PushString(mapName);
	Call_PushCell(course);
	Call_PushCell(mode);
	Call_Finish();
}

void Call_PrintPBTimes(int client, int steamAccountID, const char[] mapName, int course, int mode)
{
	Call_StartForward(H_PrintPBTimes);
	Call_PushCell(client);
	Call_PushCell(steamAccountID);
	Call_PushString(mapName);
	Call_PushCell(course);
	Call_PushCell(mode);
	Call_Finish();
}

void Call_PrintPBJumpstats(int client, int steamAccountID, int jumpType, int mode)
{
	Call_StartForward(H_PrintPBJumpstats);
	Call_PushCell(client);
	Call_PushCell(steamAccountID);
	Call_PushCell(jumpType);
	Call_PushCell(mode);
	Call_Finish();
}

void Call_PrintAverageTimes(int client, const char[] mapName, int course, int mode)
{
	Call_StartForward(H_PrintAverageTimes);
	Call_PushCell(client);
	Call_PushString(mapName);
	Call_PushCell(course);
	Call_PushCell(mode);
	Call_Finish();
}

void Call_GetMapTopLeaderboards(LeaderboardList lists, int client, const char[] mapName, int course, int mode)
{
	Call_StartForward(H_GetMapTopLeaderboards);
	Call_PushCell(lists);
	Call_PushCell(client);
	Call_PushString(mapName);
	Call_PushCell(course);
	Call_PushCell(mode);
	Call_Finish();
}

void Call_OpenMapTopLeaderboardMenu(const char[] info, int client, const char[] mapName, int course, int mode)
{
	Call_StartForward(H_OpenMapTopLeaderboardMenu);
	Call_PushString(info);
	Call_PushCell(client);
	Call_PushString(mapName);
	Call_PushCell(course);
	Call_PushCell(mode);
	Call_Finish();
}

void Call_GetPlayerTopLeaderboards(LeaderboardList lists, int client, int mode)
{
	Call_StartForward(H_GetPlayerTopLeaderboards);
	Call_PushCell(lists);
	Call_PushCell(client);
	Call_PushCell(mode);
	Call_Finish();
}

void Call_OpenPlayerTopLeaderboardMenu(const char[] info, int client, int mode)
{
	Call_StartForward(H_OpenPlayerTopLeaderboardMenu);
	Call_PushString(info);
	Call_PushCell(client);
	Call_PushCell(mode);
	Call_Finish();
}

void Call_GetRecentRecordsCategories(LeaderboardList lists, int client, int mode)
{
	Call_StartForward(H_GetRecentRecordsCategories);
	Call_PushCell(lists);
	Call_PushCell(client);
	Call_PushCell(mode);
	Call_Finish();
}

void Call_OpenRecentRecordsMenu(const char[] info, int client, int mode)
{
	Call_StartForward(H_OpenRecentRecordsMenu);
	Call_PushString(info);
	Call_PushCell(client);
	Call_PushCell(mode);
	Call_Finish();
}



// =====[ NATIVES ]=====

void CreateNatives()
{
	CreateNative("GOKZ_RK_OpenPreviousMapTopMenu", Native_OpenPreviousMapTopMenu);
	CreateNative("GOKZ_RK_OpenPreviousPlayerTopMenu", Native_OpenPreviousPlayerTopMenu);
	CreateNative("GOKZ_RK_OpenPreviousRecentRecordsMenu", Native_OpenPreviousRecentRecordsMenu);
}

public int Native_OpenPreviousMapTopMenu(Handle plugin, int numParams)
{
	OpenPreviousMapTopMenu(GetNativeCell(1));
	return 0;
}

public int Native_OpenPreviousPlayerTopMenu(Handle plugin, int numParams)
{
	OpenPreviousPlayerTopMenu(GetNativeCell(1));
	return 0;
}

public int Native_OpenPreviousRecentRecordsMenu(Handle plugin, int numParams)
{
	OpenPreviousRecentRecordsMenu(GetNativeCell(1));
	return 0;
}
