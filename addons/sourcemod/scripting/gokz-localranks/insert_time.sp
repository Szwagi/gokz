void OnTimerEnd_InsertTime(int client, int course, int mode, float runTime, int teleportsUsed)
{
	if (IsFakeClient(client))
	{
		return;
	}

	char query[1024];

	char alias[MAX_NAME_LENGTH];
	GetClientName(client, alias, sizeof(alias));

	int steamAccountID = GetSteamAccountID(client);
	int runTimeMS = GOKZ_DB_TimeFloatToInt(runTime);

	float nubPBTimeDiff = runTime - gF_PBTimesCache[client][course][mode][TimeType_Nub];
	float proPBTimeDiff = runTime - gF_PBTimesCache[client][course][mode][TimeType_Pro];

	DataPack data = new DataPack();
	data.WriteString(alias);
	data.WriteCell(teleportsUsed);
	data.WriteFloat(nubPBTimeDiff);
	data.WriteFloat(proPBTimeDiff);

	Transaction txn = SQL_CreateTransaction();

	FormatEx(query, sizeof(query), sql_times_insert, steamAccountID, mode, Style_Normal, runTimeMS, teleportsUsed, gC_CurrentMap, course);
	txn.AddQuery(query);

	// NUB
	FormatEx(query, sizeof(query), sql_getmaprank_name, gC_CurrentMap, course, mode, steamAccountID, gC_CurrentMap, course, mode);
	txn.AddQuery(query);
	FormatEx(query, sizeof(query), sql_getlowestmaprank_name, gC_CurrentMap, course, mode);
	txn.AddQuery(query);

	// PRO
	if (teleportsUsed == 0)
	{
		FormatEx(query, sizeof(query), sql_getmaprankpro_name, gC_CurrentMap, course, mode, steamAccountID, gC_CurrentMap, course, mode);
		txn.AddQuery(query);
		FormatEx(query, sizeof(query), sql_getlowestmaprankpro_name, gC_CurrentMap, course, mode);
		txn.AddQuery(query);
	}

	SQL_ExecuteTransaction(gH_DB, txn, TxnSuccess_InsertTime, TxnFailure_Generic_DataPack, data, DBPrio_Normal);
}

static void TxnSuccess_InsertTime(Handle db, DataPack data, int numQueries, Handle[] results, any[] queryData)
{
	char alias[MAX_NAME_LENGTH];

	data.Reset();
	data.ReadString(alias, sizeof(alias));
	int teleportsUsed = data.ReadCell();
	float nubPBTimeDiff = data.ReadFloat();
	float proPBTimeDiff = data.ReadFloat();
	delete data;

	bool playRecordSound = false;

	if (SQL_FetchRow(results[1]) && SQL_FetchRow(results[2]))
	{
		int rank = SQL_FetchInt(results[1], 0);
		int maxRank = SQL_FetchInt(results[2], 0);

		playRecordSound = playRecordSound || rank == 1;

		if (nubPBTimeDiff < 0.0)
		{
			if (nubPBTimeDiff == -INFINITY)
			{
				if (rank == 1)
				{
					GOKZ_PrintToChatAll(true, "{lime}%s {grey} set a new {yellow}LOCAL NUB RECORD", 
						alias);
				}
				else
				{
					GOKZ_PrintToChatAll(true, "{lime}%s {grey}is now #{default}%d{grey}/{default}%d {grey}in the {yellow}LOCAL NUB TOP",
						alias, rank, maxRank);
				}
			}
			else
			{
				if (rank == 1)
				{
					GOKZ_PrintToChatAll(true, "{lime}%s {grey} set a new {yellow}LOCAL NUB RECORD {grey}({green}-%s{grey})", 
						alias, GOKZ_FormatTime(-nubPBTimeDiff));
				}
				else
				{
					GOKZ_PrintToChatAll(true, "{lime}%s {grey}is now #{default}%d{grey}/{default}%d {grey}in the {yellow}LOCAL NUB TOP {grey}({green}-%s{grey})",
						alias, rank, maxRank, GOKZ_FormatTime(-nubPBTimeDiff));
				}
			}
		}
	}

	if (teleportsUsed == 0 && SQL_FetchRow(results[3]) && SQL_FetchRow(results[4]))
	{
		int rank = SQL_FetchInt(results[3], 0);
		int maxRank = SQL_FetchInt(results[4], 0);

		playRecordSound = playRecordSound || rank == 1;

		if (proPBTimeDiff < 0.0)
		{
			if (proPBTimeDiff == -INFINITY)
			{
				if (rank == 1)
				{
					GOKZ_PrintToChatAll(true, "{lime}%s {grey}set a new {blue}LOCAL PRO RECORD", 
						alias);
				}
				else
				{
					GOKZ_PrintToChatAll(true, "{lime}%s {grey}is now #{default}%d{grey}/{default}%d {grey}in the {blue}LOCAL PRO TOP",
						alias, rank, maxRank);
				}
			}
			else
			{
				if (rank == 1)
				{
					GOKZ_PrintToChatAll(true, "{lime}%s {grey}set a new {blue}LOCAL PRO RECORD {grey}({green}-%s{grey})", 
						alias, GOKZ_FormatTime(-proPBTimeDiff));
				}
				else
				{
					GOKZ_PrintToChatAll(true, "{lime}%s {grey}is now #{default}%d{grey}/{default}%d {grey}in the {blue}LOCAL PRO TOP {grey}({green}-%s{grey})",
						alias, rank, maxRank, GOKZ_FormatTime(-proPBTimeDiff));
				}
			}
		}
	}

	if (playRecordSound)
	{
		GOKZ_EmitSoundToAll(gC_BeatRecordSound, _, "Server Record");
	}
}
