/*
	Prints the record times on a map course and given mode.
*/



void DB_PrintRecords(int client, const char[] mapName, int course, int mode)
{
	char query[1024];
	
	DataPack data = new DataPack();
	data.WriteCell(GetClientUserId(client));
	data.WriteString(mapName);
	data.WriteCell(course);
	data.WriteCell(mode);
	
	Transaction txn = SQL_CreateTransaction();
	
	// Get NUB WR
	FormatEx(query, sizeof(query), sql_getmaptop_name, mapName, course, mode, 1);
	txn.AddQuery(query);
	// Get PRO WR
	FormatEx(query, sizeof(query), sql_getmaptoppro_name, mapName, course, mode, 1);
	txn.AddQuery(query);
	
	SQL_ExecuteTransaction(gH_DB, txn, DB_TxnSuccess_PrintRecords, DB_TxnFailure_Generic_DataPack, data, DBPrio_Low);
}

public void DB_TxnSuccess_PrintRecords(Handle db, DataPack data, int numQueries, Handle[] results, any[] queryData)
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

	// Header
	if (course == 0)
	{
		GOKZ_PrintToChat(client, true, "%t", "WR Header", mapName, gC_ModeNamesShort[mode]);
	}
	else
	{
		GOKZ_PrintToChat(client, true, "%t", "WR Header (Bonus)", mapName, course, gC_ModeNamesShort[mode]);
	}

	// NUB
	if (SQL_FetchRow(results[0]))
	{
		SQL_FetchString(results[0], 2, alias, sizeof(alias));
		float runTime = GOKZ_DB_TimeIntToFloat(SQL_FetchInt(results[0], 3));
		int teleportsUsed = SQL_FetchInt(results[0], 4);
		GOKZ_PrintToChat(client, false, "%t", "WR Time - NUB", GOKZ_FormatTime(runTime), teleportsUsed, alias);
	}
	else
	{
		GOKZ_PrintToChat(client, false, "%t", "WR Time - No NUB Time");
	}

	// PRO
	if (SQL_FetchRow(results[1]))
	{
		SQL_FetchString(results[1], 2, alias, sizeof(alias));
		float runTime = GOKZ_DB_TimeIntToFloat(SQL_FetchInt(results[1], 3));
		GOKZ_PrintToChat(client, false, "%t", "WR Time - PRO", GOKZ_FormatTime(runTime), alias);
	}
	else
	{
		GOKZ_PrintToChat(client, false, "%t", "WR Time - No PRO Time");
	}
}
