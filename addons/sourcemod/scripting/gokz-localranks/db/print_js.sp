/*
	Prints the player's personal best jumps.
*/

void DB_PrintPBJumpstats(int client, int steamAccountID, int jumpType, int mode)
{
	char query[1024];

	DataPack data = new DataPack();
	data.WriteCell(GetClientUserId(client));

	Transaction txn = SQL_CreateTransaction();

	FormatEx(query, sizeof(query), sql_jumpstats_get_max_distance_and_max_block, steamAccountID, jumpType, mode);
	txn.AddQuery(query);

	SQL_ExecuteTransaction(gH_DB, txn, DB_TxnSuccess_PrintPBJumpstats, DB_TxnFailure_Generic_DataPack, data, DBPrio_Low);
}

void DB_TxnSuccess_PrintPBJumpstats(Handle db, DataPack data, int numQueries, Handle[] results, any[] queryData)
{
	data.Reset();
	int client = GetClientOfUserId(data.ReadCell());
	delete data;

	if (!IsValidClient(client))
	{
		return;
	}

	float maxDistance;
	int maxBlock;
	if (SQL_FetchRow(results[0]))
	{
		maxDistance = float(SQL_FetchInt(results[0], 0)) / 10000;
		maxBlock = SQL_FetchInt(results[0], 1);
	}

	if (maxDistance <= EPSILON)
	{
		GOKZ_PrintToChat(client, false, "{gold}LOCAL PB{grey}: None... yet.");
	}
	else if (maxBlock == 0)
	{
		GOKZ_PrintToChat(client, false, "{gold}LOCAL PB{grey}: {default}%.2f", maxDistance);
	}
	else
	{
		GOKZ_PrintToChat(client, false, "{gold}LOCAL PB{grey}: {default}%.2f {grey}& {default}%d Block", maxDistance, maxBlock);
	}
}
