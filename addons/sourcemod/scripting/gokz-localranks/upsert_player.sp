void OnClientAuthorized_UpsertPlayer(int client)
{
	char query[1024], alias[MAX_NAME_LENGTH], aliasEscaped[MAX_NAME_LENGTH * 2 + 1];
	
	int steamAccountID = GetSteamAccountID(client);

	GetClientName(client, alias, sizeof(alias));
	SQL_EscapeString(gH_DB, alias, aliasEscaped, sizeof(aliasEscaped));
	
	Transaction txn = SQL_CreateTransaction();
	
	switch (g_DBType)
	{
		case DatabaseType_SQLite: FormatEx(query, sizeof(query), sqlite_players_upsert, aliasEscaped, steamAccountID);
		case DatabaseType_MySQL:  FormatEx(query, sizeof(query), mysql_players_upsert, aliasEscaped, steamAccountID);
	}
	txn.AddQuery(query);
	
	SQL_ExecuteTransaction(gH_DB, txn, _, TxnFailure_Generic, _, DBPrio_High);
}
