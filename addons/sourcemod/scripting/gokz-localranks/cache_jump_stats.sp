void OnClientConnected_CacheJumpStats(int client)
{
	
	for (int mode = 0; mode < MODE_COUNT; mode += 1)
	{
		for (int type = 0; type < JUMPTYPE_COUNT; type += 1)
		{
			for (int cache = 0; cache < JUMPSTAT_CACHE_COUNT; cache += 1)
			{
				gI_PBJSCache[client][mode][type][cache] = 0;
			}
		}
	}
}

void OnClientAuthorized_CacheJumpStats(int client)
{
	CachePBJumpStats(client);
}

static void CachePBJumpStats(int client)
{
	char query[1024];

	int steamAccountID = GetSteamAccountID(client);
	
	Transaction txn = SQL_CreateTransaction();
	
	FormatEx(query, sizeof(query), sql_jumpstats_getpbs_cache, steamAccountID);
	txn.AddQuery(query);
	FormatEx(query, sizeof(query), sql_jumpstats_getblockpbs_cache, steamAccountID);
	txn.AddQuery(query);
	
	SQL_ExecuteTransaction(gH_DB, txn, TxnSuccess_CachePBJumpStats, TxnFailure_Generic, GetClientUserId(client), DBPrio_High);
}

static void TxnSuccess_CachePBJumpStats(Handle db, int userID, int numQueries, Handle[] results, any[] queryData)
{
	int client = GetClientOfUserId(userID);
	if (client == 0)
	{
		return;
	}
	
	while (SQL_FetchRow(results[0]))
	{
		int intDistance = SQL_FetchInt(results[0], 0);
		int mode = SQL_FetchInt(results[0], 1);
		int jumpType = SQL_FetchInt(results[0], 2);
		
		if (gI_PBJSCache[client][mode][jumpType][Jumpstat_Cache_Distance] < intDistance)
		{
			gI_PBJSCache[client][mode][jumpType][Jumpstat_Cache_Distance] = intDistance;
		}
	}
	
	while (SQL_FetchRow(results[1]))
	{
		int intDistance = SQL_FetchInt(results[1], 0);
		int mode = SQL_FetchInt(results[1], 1);
		int jumpType = SQL_FetchInt(results[1], 2);
		int block = SQL_FetchInt(results[1], 3);
		
		if (gI_PBJSCache[client][mode][jumpType][Jumpstat_Cache_Block] < block
			|| (gI_PBJSCache[client][mode][jumpType][Jumpstat_Cache_Block] == block
				&& gI_PBJSCache[client][mode][jumpType][Jumpstat_Cache_BlockDistance] < intDistance))
		{
			gI_PBJSCache[client][mode][jumpType][Jumpstat_Cache_Block] = block;
			gI_PBJSCache[client][mode][jumpType][Jumpstat_Cache_BlockDistance] = intDistance;
		}
	}
}
