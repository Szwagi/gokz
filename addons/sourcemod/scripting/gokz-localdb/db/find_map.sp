
// TODO(Szwagi):
// If I remember correctly, SourceMod has a bug and view_as does not want to coerce function types. 
// FindMapCourseSuccessCallback success
// FindMapCourseFailedCallback failed
void DB_FindMapCourse(const char[] mapSearch, int course, Function success, Function failed, any userData = 0, Handle plugin = null)
{
	DataPack data = new DataPack();
	data.WriteString(mapSearch);
	data.WriteCell(course);
	data.WriteFunction(success);
	data.WriteFunction(failed);
	data.WriteCell(userData);
	data.WriteCell(plugin);

	char query[1024], searchEscaped[129];
	SQL_EscapeString(gH_DB, mapSearch, searchEscaped, sizeof(searchEscaped));
	
	Transaction txn = SQL_CreateTransaction();
	
	FormatEx(query, sizeof(query), sql_maps_findmapcourse, course, searchEscaped, searchEscaped);
	txn.AddQuery(query);
	
	SQL_ExecuteTransaction(gH_DB, txn, DB_TxnSuccess_FindMap, TxnFailure_Generic_DataPack, data, DBPrio_Low);
}

public void DB_TxnSuccess_FindMap(Handle db, DataPack data, int numQueries, Handle[] results, any[] queryData)
{
	char mapSearch[65];

	data.Reset();
	data.ReadString(mapSearch, sizeof(mapSearch));
	int course = data.ReadCell();
	Function success = data.ReadFunction();
	Function failed = data.ReadFunction();
	any userData = data.ReadCell();
	Handle plugin = data.ReadCell();
	delete data;

	bool mapFound = false;
	bool mapCourseFound = false;
	char mapName[65];
	
	if (SQL_FetchRow(results[0]))
	{
		mapFound = true;
		SQL_FetchString(results[0], 0, mapName, sizeof(mapName));
		mapCourseFound = (SQL_FetchInt(results[0], 1) != 0);
	}

	if (mapCourseFound)
	{
		Call_StartFunction(plugin, success);
		Call_PushString(mapName);
		Call_PushCell(course);
		Call_PushCell(userData);
		Call_Finish();
	}
	else
	{
		Call_StartFunction(plugin, failed);
		Call_PushString(mapSearch);
		Call_PushCell(course);
		Call_PushCell(mapFound);
		Call_PushString(mapName);
		Call_PushCell(userData);
		Call_Finish();
	}
}
