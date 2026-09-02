void OnClientAuthorized_SelectTimerPositions(int client)
{
	char query[1024];

	int steamAccountID = GetSteamAccountID(client);

	DataPack data = new DataPack();
	data.WriteCell(GetClientUserId(client));
	data.WriteString(gC_CurrentMap);

	Transaction txn = SQL_CreateTransaction();

	FormatEx(query, sizeof(query), sql_vbpos_select, steamAccountID, gC_CurrentMap);
	txn.AddQuery(query);

	SQL_ExecuteTransaction(gH_DB, txn, TxnSuccess_SelectTimerPositions, TxnFailure_Generic_DataPack, data, DBPrio_Normal);
}

static void TxnSuccess_SelectTimerPositions(Handle db, DataPack data, int numQueries, Handle[] results, any[] queryData)
{
	char mapName[65];

	data.Reset();
	int client = GetClientOfUserId(data.ReadCell());
	data.ReadString(mapName, sizeof(mapName));
	delete data;

	if (!IsClientConnected(client) || IsFakeClient(client) || !StrEqual(mapName, gC_CurrentMap))
	{
		return;
	}

	while (SQL_FetchRow(results[0]))
	{
		int course = SQL_FetchInt(results[0], 0);
		float origin[3];
		origin[0] = SQL_FetchFloat(results[0], 1);
		origin[1] = SQL_FetchFloat(results[0], 2);
		origin[2] = SQL_FetchFloat(results[0], 3);
		VirtualButtonKind kind = view_as<VirtualButtonKind>(SQL_FetchInt(results[0], 4));

		GOKZ_SetVirtualButton(client, kind, course, origin);
	}
}
