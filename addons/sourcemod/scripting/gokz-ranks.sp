#include <sourcemod>

#include <gokz/core>
#include <gokz/localdb>

#pragma newdecls required
#pragma semicolon 1



public Plugin myinfo = 
{
	name = "GOKZ Ranks", 
	author = "Szwagi", 
	description = "Provides in-game functionality for databases", 
	version = GOKZ_VERSION, 
	url = GOKZ_SOURCE_URL
};

Database gH_DB;
char gC_CurrentMap[65];

#include "gokz-ranks/api.sp"



// =====[ PLUGIN EVENTS ]=====

public APLRes AskPluginLoad2(Handle myself, bool late, char[] error, int err_max)
{
	RegPluginLibrary("gokz-ranks");
	return APLRes_Success;
}

public void OnPluginStart()
{
	LoadTranslations("common.phrases");
	LoadTranslations("gokz-localranks.phrases");
	LoadTranslations("gokz-localdb.phrases");

	CreateGlobalForwards();
	RegisterCommands();

	gH_DB = GOKZ_DB_GetDatabase();
}

public void OnMapStart()
{
	GetCurrentMapDisplayName(gC_CurrentMap, sizeof(gC_CurrentMap));
}

// TODO: GOKZ_DB_OnDatabaseConnect ???
// I don't think it's even possible we ever get this event called since gokz-localdb is 
// required so we don't exist when OnPluginStart gets called there...



// =====[ COMMANDS ]=====

#define MAX_MAP_NAME_LENGTH 65
static void GetCmdArgMapCourse(int argnum, char[] mapName, int& course)
{
	char buffer[MAX_MAP_NAME_LENGTH + 16];
	GetCmdArg(argnum, buffer, sizeof(buffer));
	TrimString(buffer);

	strcopy(mapName, MAX_MAP_NAME_LENGTH, gC_CurrentMap);
	course = 0;

	if (buffer[0] == 0)
	{
		return;
	}

	int colonIndex = FindCharInString(buffer, ',');

	if (colonIndex != -1)
	{
		buffer[colonIndex] = 0;

		TrimString(buffer);
		if (buffer[0] != 0)
		{
			strcopy(mapName, MAX_MAP_NAME_LENGTH, buffer);
		}

		course = StringToInt(buffer[colonIndex + 1]);
	}
	else
	{
		if ((buffer[0] >= '0' && buffer[0] <= '9') || buffer[0] == '-' || buffer[0] == '+')
		{
			course = StringToInt(buffer);
		}
		else
		{
			strcopy(mapName, MAX_MAP_NAME_LENGTH, buffer);
		}
	}
}

public void FindMapCourse_Failed(const char[] mapSearch, int course, bool mapFound, const char[] mapName, DataPack data)
{
	data.Reset();
	int userid = data.ReadCell();
	delete data;

	int client = GetClientOfUserId(userid);
	if (!IsValidClient(client))
	{
		return;
	}

	if (!mapFound)
	{
		GOKZ_PrintToChat(client, true, "Map '%s' not found", mapSearch);
	}
	else
	{
		GOKZ_PrintToChat(client, true, "Map '%s' does not have course %d", mapName, course);
	}
}

void RegisterCommands()
{
	RegConsoleCmd("sm_wr", CommandWR, "[KZ] Show course world record times in chat. Usage: !wr <map>,<course>");
}

public Action CommandWR(int client, int args)
{
	char mapSearch[MAX_MAP_NAME_LENGTH];
	int course;
	int mode = GOKZ_GetCoreOption(client, Option_Mode);

	GetCmdArgMapCourse(1, mapSearch, course);

	DataPack data = new DataPack();
	data.WriteCell(GetClientUserId(client));
	data.WriteCell(mode);

	GOKZ_DB_FindMapCourse(mapSearch, course, FindMapCourse_CommandWR, FindMapCourse_Failed, data);

	return Plugin_Handled;
}

public void FindMapCourse_CommandWR(const char[] mapName, int course, DataPack data)
{
	data.Reset();
	int userid = data.ReadCell();
	int mode = data.ReadCell();
	delete data;

	int client = GetClientOfUserId(userid);
	if (!IsValidClient(client))
	{
		return;
	}

	Call_PrintWRTimes(client, mapName, course, mode);
}
