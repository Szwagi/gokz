/*
	Prints the player's personal times on a map course and given mode.
*/



void DB_PrintPBs(int client, int steamAccountID, const char[] mapName, int course, int mode)
{
	char query[1024];
	
	DataPack data = new DataPack();
	data.WriteCell(GetClientUserId(client));
	data.WriteString(mapName)
	data.WriteCell(course);
	data.WriteCell(mode);
	
	Transaction txn = SQL_CreateTransaction();
	
	// Retrieve Alias of SteamID
	FormatEx(query, sizeof(query), sql_players_getalias, steamAccountID);
	txn.AddQuery(query);
	
	// Get NUB PB
	FormatEx(query, sizeof(query), sql_getpb_name, steamAccountID, mapName, course, mode, 1);
	txn.AddQuery(query);
	// Get NUB Rank
	FormatEx(query, sizeof(query), sql_getmaprank_name, mapName, course, mode, steamAccountID, mapName, course, mode);
	txn.AddQuery(query);
	// Get Number of Players with NUB Times
	FormatEx(query, sizeof(query), sql_getlowestmaprank_name, mapName, course, mode);
	txn.AddQuery(query);
	
	// Get PRO PB
	FormatEx(query, sizeof(query), sql_getpbpro_name, steamAccountID, mapName, course, mode, 1);
	txn.AddQuery(query);
	// Get PRO Rank
	FormatEx(query, sizeof(query), sql_getmaprankpro_name, mapName, course, mode, steamAccountID, mapName, course, mode);
	txn.AddQuery(query);
	// Get Number of Players with PRO Times
	FormatEx(query, sizeof(query), sql_getlowestmaprankpro_name, mapName, course, mode);
	txn.AddQuery(query);
	
	SQL_ExecuteTransaction(gH_DB, txn, DB_TxnSuccess_PrintPBs, DB_TxnFailure_Generic_DataPack, data, DBPrio_Low);
}

public void DB_TxnSuccess_PrintPBs(Handle db, DataPack data, int numQueries, Handle[] results, any[] queryData)
{
	char mapName[65], alias[MAX_NAME_LENGTH];

	data.Reset();
	int client = GetClientOfUserId(data.ReadCell());
	data.ReadString(mapName, sizeof(mapName));
	int course = data.ReadCell();
	int mode = data.ReadCell();
	delete data;
	
	if (!IsValidClient(client))
	{
		return;
	}
	
	if (SQL_FetchRow(results[0]))
	{
		SQL_FetchString(results[0], 0, alias, sizeof(alias));
	}

	// Header
	if (course == 0)
	{
		GOKZ_PrintToChat(client, true, "%t", "PB Header", alias, mapName, gC_ModeNamesShort[mode]);
	}
	else
	{
		GOKZ_PrintToChat(client, true, "%t", "PB Header (Bonus)", alias, mapName, course, gC_ModeNamesShort[mode]);
	}
	
	// NUB
	if (SQL_FetchRow(results[1]) && SQL_FetchRow(results[2]) && SQL_FetchRow(results[3]))
	{
		float runTime = GOKZ_DB_TimeIntToFloat(SQL_FetchInt(results[1], 0));
		int teleportsUsed = SQL_FetchInt(results[1], 1);
		int rank = SQL_FetchInt(results[2], 0);
		int maxRank = SQL_FetchInt(results[3], 0);
		GOKZ_PrintToChat(client, false, "%t", "PB Time - NUB", GOKZ_FormatTime(runTime), teleportsUsed, rank, maxRank);
	}
	else
	{
		GOKZ_PrintToChat(client, false, "%t", "PB Time - No NUB Time");
	}

	// PRO
	if (SQL_FetchRow(results[4]) && SQL_FetchRow(results[5]) && SQL_FetchRow(results[6]))
	{
		float runTime = GOKZ_DB_TimeIntToFloat(SQL_FetchInt(results[4], 0));
		int rank = SQL_FetchInt(results[5], 0);
		int maxRank = SQL_FetchInt(results[6], 0);
		GOKZ_PrintToChat(client, false, "%t", "PB Time - PRO", GOKZ_FormatTime(runTime), rank, maxRank);
	}
	else
	{
		GOKZ_PrintToChat(client, false, "%t", "PB Time - No PRO Time");
	}
}
