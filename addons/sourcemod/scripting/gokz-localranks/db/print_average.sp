/*
	Gets the average personal best time of a course.
*/



void DB_PrintAverage(int client, const char[] mapName, int course, int mode)
{
	char query[1024];
	
	DataPack data = new DataPack();
	data.WriteCell(GetClientUserId(client));
	data.WriteString(mapName);
	data.WriteCell(course);
	data.WriteCell(mode);
	
	Transaction txn = SQL_CreateTransaction();
	
	// Get Average PB Time
	FormatEx(query, sizeof(query), sql_getaverage_name, mapName, course, mode);
	txn.AddQuery(query);
	// Get Average PRO PB Time
	FormatEx(query, sizeof(query), sql_getaverage_pro_name, mapName, course, mode);
	txn.AddQuery(query);
	
	SQL_ExecuteTransaction(gH_DB, txn, DB_TxnSuccess_PrintAverage, DB_TxnFailure_Generic_DataPack, data, DBPrio_Low);
}

public void DB_TxnSuccess_PrintAverage(Handle db, DataPack data, int numQueries, Handle[] results, any[] queryData)
{
	char mapName[65];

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
		GOKZ_PrintToChat(client, true, "%t", "Average Time Header", mapName, gC_ModeNamesShort[mode]);
	}
	else
	{
		GOKZ_PrintToChat(client, true, "%t", "Average Time Header (Bonus)", mapName, course, gC_ModeNamesShort[mode]);
	}

	// NUB
	bool nubPrinted = false;
	if (SQL_FetchRow(results[0]))
	{
		float averageTime = GOKZ_DB_TimeIntToFloat(SQL_FetchInt(results[0], 0));
		int sampleSize = SQL_FetchInt(results[0], 1);
		if (sampleSize > 0)
		{
			nubPrinted = true;
			GOKZ_PrintToChat(client, false, "%t", "Average Time - NUB", GOKZ_FormatTime(averageTime), sampleSize);
		}
	}

	if (!nubPrinted)
	{
		GOKZ_PrintToChat(client, false, "%t", "Average Time - No NUB Time");
	}
	
	// PRO
	bool proPrinted = false;
	if (SQL_FetchRow(results[1]))
	{
		float averageTime = GOKZ_DB_TimeIntToFloat(SQL_FetchInt(results[1], 0));
		int sampleSize = SQL_FetchInt(results[1], 1);
		if (sampleSize > 0)
		{
			proPrinted = true;
			GOKZ_PrintToChat(client, false, "%t", "Average Time - PRO", GOKZ_FormatTime(averageTime), sampleSize);
		}
	}
	
	if (!proPrinted)
	{
		GOKZ_PrintToChat(client, false, "%t", "Average Time - No PRO Time");
	}
}
