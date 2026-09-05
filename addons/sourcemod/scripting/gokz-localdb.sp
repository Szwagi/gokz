#include <sourcemod>

#include <gokz/core>
#include <gokz/localdb>

#undef REQUIRE_EXTENSIONS
#undef REQUIRE_PLUGIN
#include <gokz/jumpstats>

#pragma newdecls required
#pragma semicolon 1



public Plugin myinfo = 
{
	name = "GOKZ Local DB", 
	author = "DanZay", 
	description = "Provides database for players, maps, courses and times", 
	version = GOKZ_VERSION, 
	url = GOKZ_SOURCE_URL
};

Database gH_DB = null;
DatabaseType g_DBType = DatabaseType_None;
char gC_CurrentMap[65];

#include "gokz-localdb/api.sp"
#include "gokz-localdb/sql.sp"

#include "gokz-localdb/create_tables.sp"
#include "gokz-localdb/find_map_course.sp"
#include "gokz-localdb/insert_map_and_course.sp"
#include "gokz-localdb/select_timer_positions.sp"
#include "gokz-localdb/upsert_timer_positions.sp"



// =====[ PLUGIN EVENTS ]=====

public APLRes AskPluginLoad2(Handle myself, bool late, char[] error, int err_max)
{
	CreateNatives();
	RegPluginLibrary("gokz-localdb");
	return APLRes_Success;
}

public void OnPluginStart()
{
	LoadTranslations("gokz-localdb.phrases");
	
	CreateGlobalForwards();
}

public void OnAllPluginsLoaded()
{
	ConnectToDatabase();
}

public void OnMapStart()
{
	GetCurrentMapDisplayName(gC_CurrentMap, sizeof(gC_CurrentMap));

	OnMapStart_InsertMap();
}

public void GOKZ_OnCourseRegistered(int course)
{
	OnCourseRegistered_InsertCourse(course);
}



// =====[ CLIENT EVENTS ]=====

public void OnClientAuthorized(int client, const char[] auth)
{
	OnClientAuthorized_SelectTimerPositions(client);
}

public void OnClientDisconnect(int client)
{
	OnClientDisconnect_UpsertTimerPositions(client);
}



// =====[ PRIVATE ]=====

static void ConnectToDatabase()
{
	char error[255];
	gH_DB = SQL_Connect("gokz", true, error, sizeof(error));
	if (gH_DB == null)
	{
		SetFailState("Database connection failed. Error: \"%s\".", error);
	}

	char databaseType[8];
	SQL_ReadDriver(gH_DB, databaseType, sizeof(databaseType));
	if (StrEqual(databaseType, "sqlite", false))
	{
		g_DBType = DatabaseType_SQLite;
	}
	else if (StrEqual(databaseType, "mysql", false))
	{
		g_DBType = DatabaseType_MySQL;
	}
	else
	{
		SetFailState("Incompatible database driver. Use SQLite or MySQL.");
	}

	// We need to create tables first...
	OnDatabaseConnect_CreateTables();
	Call_OnDatabaseConnect();
}
