static bool gB_PBMissed[MAXPLAYERS + 1][TIMETYPE_COUNT];

void OnClientConnected_MissedPBTimeTracking(int client)
{
	for (int course = 0; course < GOKZ_MAX_COURSES; course++)
	{
		for (int mode = 0; mode < MODE_COUNT; mode++)
		{
			for (int timeType = 0; timeType < TIMETYPE_COUNT; timeType++)
			{
				gF_PBTimesCache[client][course][mode][timeType] = INFINITY;
			}
		}
	}
}

void OnClientAuthorized_MissedPBTimeTracking(int client)
{
	CachePBTimes(client);
}

static void CachePBTimes(int client)
{
	char query[1024];

	DataPack data = new DataPack();
	data.WriteCell(GetClientUserId(client));
	data.WriteString(gC_CurrentMap);

	int steamAccountID = GetSteamAccountID(client);
	
	Transaction txn = SQL_CreateTransaction();
	
	FormatEx(query, sizeof(query), sql_getpbs, steamAccountID, gC_CurrentMap);
	PrintToServer("%s", query);
	txn.AddQuery(query);

	FormatEx(query, sizeof(query), sql_getpbspro, steamAccountID, gC_CurrentMap);
	PrintToServer("%s", query);
	txn.AddQuery(query);
	
	SQL_ExecuteTransaction(gH_DB, txn, TxnSuccess_CachePBs, TxnFailure_Generic_DataPack, data, DBPrio_High);
}

static void TxnSuccess_CachePBs(Handle db, DataPack data, int numQueries, Handle[] results, any[] queryData)
{
	char mapName[65];

	data.Reset();
	int client = GetClientOfUserId(data.ReadCell());
	data.ReadString(mapName, sizeof(mapName));
	delete data;

	if (client == 0 || !StrEqual(mapName, gC_CurrentMap))
	{
		return;
	}

	while (SQL_FetchRow(results[0]))
	{
		int course = SQL_FetchInt(results[0], 1);
		int mode = SQL_FetchInt(results[0], 2);
		float runTime = GOKZ_DB_TimeIntToFloat(SQL_FetchInt(results[0], 0));

		if (gF_PBTimesCache[client][course][mode][TimeType_Nub] > runTime)
		{
			gF_PBTimesCache[client][course][mode][TimeType_Nub] = runTime;
		}
	}
	
	while (SQL_FetchRow(results[1]))
	{
		int course = SQL_FetchInt(results[1], 1);
		int mode = SQL_FetchInt(results[1], 2);
		float runTime = GOKZ_DB_TimeIntToFloat(SQL_FetchInt(results[1], 0));

		if (gF_PBTimesCache[client][course][mode][TimeType_Pro] > runTime)
		{
			gF_PBTimesCache[client][course][mode][TimeType_Pro] = runTime;
		}
	}
} 

void OnTimerStart_MissedPBTimeTracking(int client)
{
	for (int timeType = 0; timeType < TIMETYPE_COUNT; timeType++)
	{
		gB_PBMissed[client][timeType] = false;
	}
}

void OnPlayerRunCmd_MissedPBTimeTracking(int client)
{
	if (!GOKZ_GetTimerRunning(client) || gB_PBMissed[client][TimeType_Nub] && gB_PBMissed[client][TimeType_Pro])
	{
		return;
	}

	int course = GOKZ_GetCourse(client);
	int mode = GOKZ_GetCoreOption(client, Option_Mode);
	float currentTime = GOKZ_GetTime(client);

	float nubPBTime = gF_PBTimesCache[client][course][mode][TimeType_Nub];
	float proPBTime = gF_PBTimesCache[client][course][mode][TimeType_Pro];
	bool nubPBMissed = gB_PBMissed[client][TimeType_Nub];
	bool proPBMissed = gB_PBMissed[client][TimeType_Pro];

	if (!nubPBMissed && currentTime >= nubPBTime)
	{
		gB_PBMissed[client][TimeType_Nub] = true;
		if (nubPBTime == proPBTime)
		{
			gB_PBMissed[client][TimeType_Pro] = true;
			OnMissedPBTime(client, nubPBTime, RecordType_NubAndPro);
		}
		else
		{
			OnMissedPBTime(client, nubPBTime, RecordType_Nub);
		}
	}
	else if (!proPBMissed && currentTime >= proPBTime)
	{
		gB_PBMissed[client][TimeType_Pro] = true;
		OnMissedPBTime(client, proPBTime, RecordType_Pro);
	}
}

static void OnMissedPBTime(int client, float pbTime, int recordType)
{
	switch (recordType)
	{
		case RecordType_Nub:GOKZ_PrintToChat(client, true, "%t", "Missed PB (NUB)", GOKZ_FormatTime(pbTime));
		case RecordType_Pro:GOKZ_PrintToChat(client, true, "%t", "Missed PB (PRO)", GOKZ_FormatTime(pbTime));
		case RecordType_NubAndPro:GOKZ_PrintToChat(client, true, "%t", "Missed PB (NUB and PRO)", GOKZ_FormatTime(pbTime));
	}
	
	GOKZ_EmitSoundToClient(client, "buttons/button18.wav", _, "Missed PB");
}
