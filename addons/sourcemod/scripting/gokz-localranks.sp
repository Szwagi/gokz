#include <sourcemod>

#include <geoip>

#include <cstrike>
#include <sdktools>

#include <gokz/core>
#include <gokz/localdb>
#include <gokz/localranks>
#include <gokz/ranks>

#include <sourcemod-colors>

#undef REQUIRE_EXTENSIONS
#undef REQUIRE_PLUGIN
#include <gokz/jumpstats>
#include <gokz/replays>

#pragma newdecls required
#pragma semicolon 1



public Plugin myinfo = 
{
	name = "GOKZ Local Ranks", 
	author = "DanZay", 
	description = "Extends and provides in-game functionality for local database", 
	version = GOKZ_VERSION, 
	url = GOKZ_SOURCE_URL
};

Database gH_DB = null;
DatabaseType g_DBType = DatabaseType_None;
char gC_CurrentMap[65];
char gC_BeatRecordSound[256];

float gF_PBTimesCache[MAXPLAYERS + 1][GOKZ_MAX_COURSES][MODE_COUNT][TIMETYPE_COUNT];
int gI_PBJSCache[MAXPLAYERS + 1][MODE_COUNT][JUMPTYPE_COUNT][JUMPSTATDB_CACHE_COUNT];

#include "gokz-localranks/db/sql.sp"

#include "gokz-localranks/api.sp"
#include "gokz-localranks/commands.sp"
#include "gokz-localranks/misc.sp"
#include "gokz-localranks/missed_pb_time_tracking.sp"
#include "gokz-localranks/open_jump_top.sp"
#include "gokz-localranks/open_map_top.sp"
#include "gokz-localranks/open_player_top.sp"
#include "gokz-localranks/print_pb_jumpstats.sp"
#include "gokz-localranks/print_pb_times.sp"
#include "gokz-localranks/print_average_times.sp"
#include "gokz-localranks/open_jump_stats.sp"
#include "gokz-localranks/upsert_player.sp"
#include "gokz-localranks/create_tables.sp"
#include "gokz-localranks/print_wr_times.sp"
#include "gokz-localranks/open_recent_records.sp"
#include "gokz-localranks/insert_time.sp"
#include "gokz-localranks/delete_time.sp"
#include "gokz-localranks/set_cheater.sp"
#include "gokz-localranks/insert_jump_stat.sp"
#include "gokz-localranks/delete_jump_stat.sp"
#include "gokz-localranks/cache_jump_stats.sp"

#include "gokz-localranks/db/update_ranked_map_pool.sp"



// =====[ PLUGIN EVENTS ]=====

public APLRes AskPluginLoad2(Handle myself, bool late, char[] error, int err_max)
{
	RegPluginLibrary("gokz-localranks");
	return APLRes_Success;
}

public void OnPluginStart()
{
	LoadTranslations("gokz-common.phrases");
	LoadTranslations("gokz-localranks.phrases");
	
	CreateGlobalForwards();
	RegisterCommands();
}

public void OnAllPluginsLoaded()
{
	gH_DB = GOKZ_DB_GetDatabase();
	g_DBType = GOKZ_DB_GetDatabaseType();

	OnAllPluginsLoaded_CreateTables();
}

public void OnMapStart()
{
	PrecacheAnnouncementSounds();
	GetCurrentMapDisplayName(gC_CurrentMap, sizeof(gC_CurrentMap));
}



// =====[ CLIENT EVENTS ]=====

public void OnClientConnected(int client)
{
	OnClientConnected_MissedPBTimeTracking(client);
	OnClientConnected_CacheJumpStats(client);
}

public void OnClientAuthorized(int client)
{
	OnClientAuthorized_UpsertPlayer(client);
	OnClientAuthorized_MissedPBTimeTracking(client);
	OnClientAuthorized_CacheJumpStats(client);
}

public Action OnPlayerRunCmd(int client, int &buttons, int &impulse, float vel[3], float angles[3], int &weapon, int &subtype, int &cmdnum, int &tickcount, int &seed, int mouse[2])
{
	OnPlayerRunCmd_MissedPBTimeTracking(client);
	return Plugin_Continue;
}

public void GOKZ_OnTimerStart_Post(int client, int course)
{
	OnTimerStart_MissedPBTimeTracking(client);
}

public void GOKZ_OnTimerEnd_Post(int client, int course, float runTime, int teleportsUsed)
{
	// This should really be part of the forward...
	int mode = GOKZ_GetCoreOption(client, Option_Mode);

	OnTimerEnd_InsertTime(client, course, mode, runTime, teleportsUsed);

	// Update the cache as last... (I don't know where else to put this atm)
	gF_PBTimesCache[client][course][mode][TimeType_Nub] = FloatMin(runTime, gF_PBTimesCache[client][course][mode][TimeType_Nub]);
	if (teleportsUsed == 0)
	{
		gF_PBTimesCache[client][course][mode][TimeType_Pro] = FloatMin(runTime, gF_PBTimesCache[client][course][mode][TimeType_Pro]);
	}
}

public void GOKZ_JS_OnLanding(Jump jump)
{
	// This should really be part of the forward...
	int mode = GOKZ_GetCoreOption(jump.jumper, Option_Mode);

	OnLanding_InsertJumpStat(jump, mode);
}



// =====[ GOKZ-RANKS EVENTS ]=====

public void GOKZ_RK_PrintWRTimes(int client, const char[] mapName, int course, int mode)
{
	PrintWRTimes(client, mapName, course, mode);
}

public void GOKZ_RK_PrintPBTimes(int client, int steamAccountID, const char[] mapName, int course, int mode)
{
	PrintPBTimes(client, steamAccountID, mapName, course, mode);
}

public void GOKZ_RK_PrintAverageTimes(int client, const char[] mapName, int course, int mode)
{
	PrintAverageTimes(client, mapName, course, mode);
}

public void GOKZ_RK_PrintPBJumpstats(int client, int steamAccountID, int jumpType, int mode)
{
	PrintPBJumpstats(client, steamAccountID, jumpType, mode);
}

public void GOKZ_RK_GetMapTopCategories(CategoryList categories, int client, const char[] mapName, int course, int mode)
{
	GetMapTopCategories(categories);
}

public void GOKZ_RK_OpenMapTopResultsMenu(const char[] category, int client, const char[] mapName, int course, int mode)
{
	OpenMapTopResultsMenu(category, client, mapName, course, mode);
}

public void GOKZ_RK_GetJumpTopCategories(CategoryList categories, int client, int mode, int jumpType)
{
	GetJumpTopCategories(categories);
}

public void GOKZ_RK_OpenJumpTopResultsMenu(const char[] category, int client, int mode, int jumpType)
{
	OpenJumpTopResultsMenu(category, client, mode, jumpType);
}

public void GOKZ_RK_GetPlayerTopCategories(CategoryList categories, int client, int mode)
{
	GetPlayerTopCategories(categories);
}

public void GOKZ_RK_OpenPlayerTopResultsMenu(const char[] category, int client, int mode)
{
	OpenPlayerTopResultsMenu(category, client, mode);
}

public void GOKZ_RK_GetRecentRecordsCategories(CategoryList categories, int client, int mode)
{
	GetRecentRecordsCategories(categories);
}

public void GOKZ_RK_OpenRecentRecordsResultsMenu(const char[] category, int client, int mode)
{
	OpenRecentRecordsResultsMenu(category, client, mode);
}

public void GOKZ_RK_GetJumpStatsCategories(CategoryList categories, int client, int mode)
{
	GetJumpStatsCategories(categories);
}

public void GOKZ_RK_OpenJumpStatsResultsMenu(const char[] category, int client, int steamAccountID, const char[] alias, int mode)
{
	OpenJumpStatsResultsMenu(category, client, steamAccountID, alias, mode);
}
