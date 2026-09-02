void OnClientDisconnect_UpsertTimerPositions(int client)
{
	char query[1024];

	int steamAccountID = GetSteamAccountID(client);

	Transaction txn = SQL_CreateTransaction();

	int index = 0;
	VirtualButton virtualButton;
	while (GOKZ_GetVirtualButton(client, index++, virtualButton))
	{
		FormatEx(query, sizeof(query), sql_vbpos_upsert, 
			steamAccountID,
			virtualButton.origin[0],
			virtualButton.origin[1],
			virtualButton.origin[2],
			virtualButton.kind,
			gC_CurrentMap,
			virtualButton.course);
		txn.AddQuery(query);
	}

	SQL_ExecuteTransaction(gH_DB, txn, _, TxnFailure_Generic, _, DBPrio_InsertMapAndCourses);
}
