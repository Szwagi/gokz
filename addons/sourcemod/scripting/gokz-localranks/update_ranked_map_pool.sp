void UpdateRankedMapPool(int client = 0)
{
	char query[1024];

	Transaction txn = new Transaction();
	
	gH_DB.Format(query, sizeof(query), sql_maps_getallnames);
	txn.AddQuery(query);

	gH_DB.Execute(txn, TxnSuccess_UpdateRankedMapPool_GetAllMaps, TxnFailure_Generic, GetClientUserId(client));
}

static void TxnSuccess_UpdateRankedMapPool_GetAllMaps(Handle db, int userid, int numQueries, Handle[] results, any[] queryData)
{
	char mapName[1024], query[1024];

	StringMap existingMaps = new StringMap();
	while (SQL_FetchRow(results[0]))
	{
		SQL_FetchString(results[0], 0, mapName, sizeof(mapName));
		existingMaps.SetValue(mapName, 0);
	}

	File file = OpenFile(LR_CFG_MAP_POOL, "r");
	if (file == null)
	{
		LogError("Failed to load file: '%s'", LR_CFG_MAP_POOL);
		delete existingMaps;
		return;
	}

	Transaction txn = new Transaction();

	txn.AddQuery(sql_maps_reset_mappool);

	while (file.ReadLine(mapName, sizeof(mapName)))
	{
		TrimString(mapName);
		String_ToLower(mapName, mapName, sizeof(mapName));

		if (mapName[0] == 0 || mapName[0] == ';' || (mapName[0] == '/' && mapName[1] == '/'))
		{
			continue;
		}

		// This seems silly, but a regular UPSERT will always auto-increment the ID on the table.
		if (existingMaps.ContainsKey(mapName))
		{
			gH_DB.Format(query, sizeof(query), sql_maps_updateranked, 1, mapName);
		}
		else
		{
			gH_DB.Format(query, sizeof(query), sql_maps_insertranked, 1, mapName);
		}
		txn.AddQuery(query);
	}

	delete existingMaps;
	delete file;

	gH_DB.Execute(txn, TxnSuccess_UpdateRankedMapPool, TxnFailure_Generic, userid);
}

static void TxnSuccess_UpdateRankedMapPool(Handle db, int userid, int numQueries, Handle[] results, any[] queryData)
{
	int client = GetClientOfUserId(userid);
	if (IsValidClient(client))
	{
		GOKZ_PrintToChatAndLog(client, true, "%t", "Ranked Map Pool - Success");
	}
}
