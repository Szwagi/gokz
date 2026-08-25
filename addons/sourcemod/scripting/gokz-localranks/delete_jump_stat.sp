void DeleteJump(int client, int jumpID)
{
	char query[1024];

	Transaction txn = SQL_CreateTransaction();

	FormatEx(query, sizeof(query), sql_jumpstats_deletejump, jumpID);
	txn.AddQuery(query);

	SQL_ExecuteTransaction(gH_DB, txn, _, TxnFailure_Generic, _, DBPrio_Low);

	LogMessage("%L deleted jump with JumpID=%d", client, jumpID);
}

void DeleteAllJumps(int client, int steamAccountID)
{
	char query[1024];

	Transaction txn = SQL_CreateTransaction();

	FormatEx(query, sizeof(query), sql_jumpstats_deleteallrecords, steamAccountID);
	txn.AddQuery(query);
	
	SQL_ExecuteTransaction(gH_DB, txn, _, TxnFailure_Generic, _, DBPrio_Low);

	LogMessage("%L deleted all jumps for SteamID32=%d", client, steamAccountID);
}
