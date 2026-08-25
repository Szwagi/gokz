void SetCheaterBySteamAccountID(int steamAccountID, bool cheater, int client = 0)
{
	char query[128];
	
	Transaction txn = SQL_CreateTransaction();
	
	FormatEx(query, sizeof(query), sql_players_set_cheater, cheater ? 1 : 0, steamAccountID);
	txn.AddQuery(query);
	
	SQL_ExecuteTransaction(gH_DB, txn, _, TxnFailure_Generic, _, DBPrio_High);

	LogMessage("%L set Cheater=%d for %d", client, cheater, steamAccountID);
}
