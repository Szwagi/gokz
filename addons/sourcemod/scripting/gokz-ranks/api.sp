static GlobalForward H_PrintWRTimes;
static GlobalForward H_PrintPBTimes;
static GlobalForward H_PrintPBJumpstats;
static GlobalForward H_PrintAverageTimes;
static GlobalForward H_GetMapTopCategories;
static GlobalForward H_OpenMapTopResultsMenu;
static GlobalForward H_GetJumpTopCategories;
static GlobalForward H_OpenJumpTopResultsMenu;
static GlobalForward H_GetPlayerTopCategories;
static GlobalForward H_OpenPlayerTopResultsMenu;
static GlobalForward H_GetRecentRecordsCategories;
static GlobalForward H_OpenRecentRecordsResultsMenu;
static GlobalForward H_GetJumpStatsCategories;
static GlobalForward H_OpenJumpStatsResultsMenu;

// =====[ FORWARDS ]=====

void CreateGlobalForwards()
{
	H_PrintWRTimes = new GlobalForward("GOKZ_RK_PrintWRTimes", ET_Ignore, Param_Cell, Param_String, Param_Cell, Param_Cell);
	H_PrintPBTimes = new GlobalForward("GOKZ_RK_PrintPBTimes", ET_Ignore, Param_Cell, Param_Cell, Param_String, Param_Cell, Param_Cell);
	H_PrintPBJumpstats = new GlobalForward("GOKZ_RK_PrintPBJumpstats", ET_Ignore, Param_Cell, Param_Cell, Param_Cell, Param_Cell);
	H_PrintAverageTimes = new GlobalForward("GOKZ_RK_PrintAverageTimes", ET_Ignore, Param_Cell, Param_String, Param_Cell, Param_Cell);
	H_GetMapTopCategories = new GlobalForward("GOKZ_RK_GetMapTopCategories", ET_Ignore, Param_Cell, Param_Cell, Param_String, Param_Cell, Param_Cell);
	H_OpenMapTopResultsMenu = new GlobalForward("GOKZ_RK_OpenMapTopResultsMenu", ET_Ignore, Param_String, Param_Cell, Param_String, Param_Cell, Param_Cell);
	H_GetJumpTopCategories = new GlobalForward("GOKZ_RK_GetJumpTopCategories", ET_Ignore, Param_Cell, Param_Cell, Param_Cell, Param_Cell);
	H_OpenJumpTopResultsMenu = new GlobalForward("GOKZ_RK_OpenJumpTopResultsMenu", ET_Ignore, Param_String, Param_Cell, Param_Cell, Param_Cell);
	H_GetPlayerTopCategories = new GlobalForward("GOKZ_RK_GetPlayerTopCategories", ET_Ignore, Param_Cell, Param_Cell, Param_Cell);
	H_OpenPlayerTopResultsMenu = new GlobalForward("GOKZ_RK_OpenPlayerTopResultsMenu", ET_Ignore, Param_String, Param_Cell, Param_Cell);
	H_GetRecentRecordsCategories = new GlobalForward("GOKZ_RK_GetRecentRecordsCategories", ET_Ignore, Param_Cell, Param_Cell, Param_Cell);
	H_OpenRecentRecordsResultsMenu = new GlobalForward("GOKZ_RK_OpenRecentRecordsResultsMenu", ET_Ignore, Param_String, Param_Cell, Param_Cell);
	H_GetJumpStatsCategories = new GlobalForward("GOKZ_RK_GetJumpStatsCategories", ET_Ignore, Param_Cell, Param_Cell, Param_Cell);
	H_OpenJumpStatsResultsMenu = new GlobalForward("GOKZ_RK_OpenJumpStatsResultsMenu", ET_Ignore, Param_String, Param_Cell, Param_Cell, Param_String, Param_Cell);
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

void Call_GetMapTopCategories(CategoryList categories, int client, const char[] mapName, int course, int mode)
{
	Call_StartForward(H_GetMapTopCategories);
	Call_PushCell(categories);
	Call_PushCell(client);
	Call_PushString(mapName);
	Call_PushCell(course);
	Call_PushCell(mode);
	Call_Finish();
}

void Call_OpenMapTopResultsMenu(const char[] category, int client, const char[] mapName, int course, int mode)
{
	Call_StartForward(H_OpenMapTopResultsMenu);
	Call_PushString(category);
	Call_PushCell(client);
	Call_PushString(mapName);
	Call_PushCell(course);
	Call_PushCell(mode);
	Call_Finish();
}

void Call_GetJumpTopCategories(CategoryList categories, int client, int mode, int jumpType)
{
	Call_StartForward(H_GetJumpTopCategories);
	Call_PushCell(categories);
	Call_PushCell(client);
	Call_PushCell(mode);
	Call_PushCell(jumpType);
	Call_Finish();
}

void Call_OpenJumpTopResultsMenu(const char[] category, int client, int mode, int jumpType)
{
	Call_StartForward(H_OpenJumpTopResultsMenu);
	Call_PushString(category);
	Call_PushCell(client);
	Call_PushCell(mode);
	Call_PushCell(jumpType);
	Call_Finish();
}

void Call_GetPlayerTopCategories(CategoryList categories, int client, int mode)
{
	Call_StartForward(H_GetPlayerTopCategories);
	Call_PushCell(categories);
	Call_PushCell(client);
	Call_PushCell(mode);
	Call_Finish();
}

void Call_OpenPlayerTopResultsMenu(const char[] category, int client, int mode)
{
	Call_StartForward(H_OpenPlayerTopResultsMenu);
	Call_PushString(category);
	Call_PushCell(client);
	Call_PushCell(mode);
	Call_Finish();
}

void Call_GetRecentRecordsCategories(CategoryList categories, int client, int mode)
{
	Call_StartForward(H_GetRecentRecordsCategories);
	Call_PushCell(categories);
	Call_PushCell(client);
	Call_PushCell(mode);
	Call_Finish();
}

void Call_OpenRecentRecordsResultsMenu(const char[] category, int client, int mode)
{
	Call_StartForward(H_OpenRecentRecordsResultsMenu);
	Call_PushString(category);
	Call_PushCell(client);
	Call_PushCell(mode);
	Call_Finish();
}

void Call_GetJumpStatsCategories(CategoryList categories, int client, int mode)
{
	Call_StartForward(H_GetJumpStatsCategories);
	Call_PushCell(categories);
	Call_PushCell(client);
	Call_PushCell(mode);
	Call_Finish();
}

void Call_OpenJumpStatsResultsMenu(const char[] category, int client, int steamAccountID, const char[] alias, int mode)
{
	Call_StartForward(H_OpenJumpStatsResultsMenu);
	Call_PushString(category);
	Call_PushCell(client);
	Call_PushCell(steamAccountID);
	Call_PushString(alias);
	Call_PushCell(mode);
	Call_Finish();
}



// =====[ NATIVES ]=====

void CreateNatives()
{
	CreateNative("GOKZ_RK_OpenPreviousMapTopMenu", Native_OpenPreviousMapTopMenu);
	CreateNative("GOKZ_RK_OpenPreviousJumpTopMenu", Native_OpenPreviousJumpTopMenu);
	CreateNative("GOKZ_RK_OpenPreviousPlayerTopMenu", Native_OpenPreviousPlayerTopMenu);
	CreateNative("GOKZ_RK_OpenPreviousRecentRecordsMenu", Native_OpenPreviousRecentRecordsMenu);
	CreateNative("GOKZ_RK_OpenPreviousJumpStatsMenu", Native_OpenPreviousJumpStatsMenu);
}

public int Native_OpenPreviousMapTopMenu(Handle plugin, int numParams)
{
	OpenPreviousMapTopMenu(GetNativeCell(1));
	return 0;
}

public int Native_OpenPreviousJumpTopMenu(Handle plugin, int numParams)
{
	OpenPreviousJumpTopMenu(GetNativeCell(1));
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

public int Native_OpenPreviousJumpStatsMenu(Handle plugin, int numParams)
{
	OpenPreviousJumpStatsMenu(GetNativeCell(1));
	return 0;
}
