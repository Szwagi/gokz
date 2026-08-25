void DeleteTime(int client, int timeID)
{
	char query[1024];
	FormatEx(query, sizeof(query), sql_times_delete, timeID);

	Transaction txn = SQL_CreateTransaction();
	txn.AddQuery(query);

	SQL_ExecuteTransaction(gH_DB, txn, _, TxnFailure_Generic, _, DBPrio_Low);

	LogMessage("%L deleted time with TimeID=%d", client, timeID);
}
