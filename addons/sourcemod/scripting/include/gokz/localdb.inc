/*
	gokz-localdb Plugin Include
	
	Website: https://bitbucket.org/kztimerglobalteam/gokz
*/

#if defined _gokz_localdb_included_
#endinput
#endif
#define _gokz_localdb_included_



// =====[ ENUMS ]=====

enum DatabaseType
{
	DatabaseType_None = -1, 
	DatabaseType_MySQL, 
	DatabaseType_SQLite
};

enum DBOption
{
	DBOption_AutoLoadTimerSetup = 0, 
	DBOPTION_COUNT
};

enum
{
	DBOption_Disabled = 0, 
	DBOption_Enabled, 
	DBOPTIONBOOL_COUNT
};



// =====[ TYPES ]=====

typeset GetVBPositionCallback
{
	function Action(int client, const float position[3], int course, bool isStart);
};

typeset GetStartPositionCallback
{
	function Action(int client, const float position[3], const float angles[3]);
};

typedef FindMapCourseSuccessCallback = function void(const char[] mapName, int course, any userData);
typedef FindMapCourseFailedCallback = function void(const char[] mapSearch, int course, bool mapFound, const char[] mapName, any userData);



// =====[ CONSTANTS ]=====

stock char gC_DBOptionNames[DBOPTION_COUNT][] = 
{
	"GOKZ DB - Auto Load Setup"
};

stock char gC_DBOptionDescriptions[DBOPTION_COUNT][] = 
{
	"Automatically load timer setup on map start - 0 = Disabled, 1 = Enabled"
}

stock int gI_DBOptionDefaultValues[DBOPTION_COUNT] = 
{
	DBOption_Disabled
};

stock int gI_DBOptionCounts[DBOPTION_COUNT] = 
{
	DBOPTIONBOOL_COUNT
};

stock char gC_DBOptionPhrases[DBOPTION_COUNT][] = 
{
	"Options Menu - Auto Load Timer Setup"
};



// =====[ FORWARDS ]=====

forward void GOKZ_DB_OnDatabaseConnect(DatabaseType DBType);



// =====[ NATIVES ]=====

native Database GOKZ_DB_GetDatabase();
native DatabaseType GOKZ_DB_GetDatabaseType();

native void GOKZ_DB_FindMapCourse(const char[] mapSearch, int course, FindMapCourseSuccessCallback success, FindMapCourseFailedCallback failed, any data);



// =====[ STOCKS ]=====

stock void TxnFailure_Generic(Handle db, any data, int numQueries, const char[] error, int failIndex, any[] queryData)
{
	LogError("Database transaction error: %s", error);
}

stock void TxnFailure_Generic_DataPack(Handle db, DataPack data, int numQueries, const char[] error, int failIndex, any[] queryData)
{
	delete data;
	LogError("Database transaction error: %s", error);
}

// Converts a time float (seconds) to an integer (milliseconds).
stock int GOKZ_DB_TimeFloatToInt(float time)
{
	return RoundFloat(time * 1000.0);
}

// Converts a time integer (milliseconds) to a float (seconds).
stock float GOKZ_DB_TimeIntToFloat(int time)
{
	return time / 1000.0;
}



// =====[ DEPENDENCY ]=====

public SharedPlugin __pl_gokz_localdb = 
{
	name = "gokz-localdb", 
	file = "gokz-localdb.smx", 
	#if defined REQUIRE_PLUGIN
	required = 1, 
	#else
	required = 0, 
	#endif
};

#if !defined REQUIRE_PLUGIN
public void __pl_gokz_localdb_SetNTVOptional()
{
	MarkNativeAsOptional("GOKZ_DB_GetDatabase");
	MarkNativeAsOptional("GOKZ_DB_GetDatabaseType");
}
#endif
