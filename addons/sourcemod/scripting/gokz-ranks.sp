#include <sourcemod>

#include <gokz/core>
#include <gokz/localdb>
#include <gokz/jumpstats>
#include <gokz/ranks>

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

char gC_CurrentMap[65];
#define MAX_MAP_NAME_LENGTH 65

#include "gokz-ranks/api.sp"

#include "gokz-ranks/commands/maptop.sp"
#include "gokz-ranks/commands/jumptop.sp"
#include "gokz-ranks/commands/playertop.sp"
#include "gokz-ranks/commands/print_js.sp"
#include "gokz-ranks/commands/recent_records.sp"
#include "gokz-ranks/commands/display_js.sp"



// =====[ PLUGIN EVENTS ]=====

public APLRes AskPluginLoad2(Handle myself, bool late, char[] error, int err_max)
{
	CreateNatives();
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
}

public void OnMapStart()
{
	GetCurrentMapDisplayName(gC_CurrentMap, sizeof(gC_CurrentMap));
}

// TODO: GOKZ_DB_OnDatabaseConnect ???
// I don't think it's even possible we ever get this event called since gokz-localdb is 
// required so we don't exist when OnPluginStart gets called there...



// =====[ COMMANDS ]=====

void GetCmdArgMapCourseOrCurrentMapMainCourse(int argnum, char[] mapName, int& course)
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

bool GetCmdArgTargetOrSelf(int argnum, int client, int& outTarget, bool nobots = true)
{
	outTarget = client;
	
	char targetSearch[MAX_NAME_LENGTH];
	if (GetCmdArg(argnum, targetSearch, sizeof(targetSearch)) == 0)
	{
		return true;
	}

	int target = FindTarget(client, targetSearch, nobots, false);
	if (!IsValidClient(target))
	{
		return false;
	}

	outTarget = target;
	return true;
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
	RegConsoleCmd("sm_pb", CommandPB, "[KZ] Show course personal record times in chat. Usage: !pb <map>,<course> <player>");
	RegConsoleCmd("sm_avg", CommandAVG, "[KZ] Show the average main course run time in chat. Usage !avg <map>,<course>");
	RegConsoleCmd("sm_maptop", CommandMapTop, "[KZ] Open a menu showing the top course times of a map. Usage: !maptop <map>,<course>");
	RegConsoleCmd("sm_jumptop", CommandJumpTop, "[KZ] Open a menu showing the top jumpstats.");
	RegConsoleCmd("sm_playertop", CommandPlayerTop, "[KZ] Open a menu showing the top players.");
	RegConsoleCmd("sm_rr", CommandRecentRecords, "[KZ] Open a menu showing recently broken records.");
	RegConsoleCmd("sm_js", CommandJumpStats, "[KZ] Open a menu showing jumpstat PBs. Usage: !js <player>");

	RegisterCommands_PrintJS();
}

public Action CommandWR(int client, int args)
{
	char mapSearch[MAX_MAP_NAME_LENGTH];
	int course;
	GetCmdArgMapCourseOrCurrentMapMainCourse(1, mapSearch, course);

	int mode = GOKZ_GetCoreOption(client, Option_Mode);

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

public Action CommandPB(int client, int args)
{
	char mapSearch[MAX_MAP_NAME_LENGTH];
	int course;
	GetCmdArgMapCourseOrCurrentMapMainCourse(1, mapSearch, course);

	int target;
	if (!GetCmdArgTargetOrSelf(2, client, target))
	{
		PrintToChat(client, "Whomegalol?");
		return Plugin_Handled;
	}

	int steamAccountID = GetSteamAccountID(target);
	int mode = GOKZ_GetCoreOption(client, Option_Mode);

	DataPack data = new DataPack();
	data.WriteCell(GetClientUserId(client));
	data.WriteCell(steamAccountID);
	data.WriteCell(mode);
	GOKZ_DB_FindMapCourse(mapSearch, course, FindMapCourse_CommandPB, FindMapCourse_Failed, data);

	return Plugin_Handled;
}

public void FindMapCourse_CommandPB(const char[] mapName, int course, DataPack data)
{
	data.Reset();
	int userid = data.ReadCell();
	int steamAccountID = data.ReadCell();
	int mode = data.ReadCell();
	delete data;

	int client = GetClientOfUserId(userid);
	if (!IsValidClient(client))
	{
		return;
	}

	Call_PrintPBTimes(client, steamAccountID, mapName, course, mode);
}

public Action CommandAVG(int client, int args)
{
	char mapSearch[MAX_MAP_NAME_LENGTH];
	int course;
	GetCmdArgMapCourseOrCurrentMapMainCourse(1, mapSearch, course);

	int mode = GOKZ_GetCoreOption(client, Option_Mode);

	DataPack data = new DataPack();
	data.WriteCell(GetClientUserId(client));
	data.WriteCell(mode);
	GOKZ_DB_FindMapCourse(mapSearch, course, FindMapCourse_CommandAVG, FindMapCourse_Failed, data);

	return Plugin_Handled;
}

public void FindMapCourse_CommandAVG(const char[] mapName, int course, DataPack data)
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

	Call_PrintAverageTimes(client, mapName, course, mode);
}
