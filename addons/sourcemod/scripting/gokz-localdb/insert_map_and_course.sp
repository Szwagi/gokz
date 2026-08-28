// Map insertion has be equal or higher priority than course insertion
#define DBPrio_InsertMapAndCourses DBPrio_High

void OnMapStart_InsertMap()
{
	char query[1024];

	Transaction txn = SQL_CreateTransaction();
	
	// Known non-issue: INSERT ... ON DUPLICATE will always auto-increment the global MapID counter.
	switch (g_DBType)
	{
		case DatabaseType_SQLite:FormatEx(query, sizeof(query), sqlite_maps_upsert, gC_CurrentMap);
		case DatabaseType_MySQL:FormatEx(query, sizeof(query), mysql_maps_upsert, gC_CurrentMap);
	}
	txn.AddQuery(query);

	SQL_ExecuteTransaction(gH_DB, txn, _, TxnFailure_Generic, _, DBPrio_InsertMapAndCourses);
}

void OnCourseRegistered_InsertCourse(int course)
{
	char query[512];

	Transaction txn = SQL_CreateTransaction();

	// Known non-issue: INSERT OR IGNORE will always auto-increment the global MapCourseID counter.
	switch (g_DBType)
	{
		case DatabaseType_SQLite: FormatEx(query, sizeof(query), sqlite_mapcourses_insert, course, gC_CurrentMap);
		case DatabaseType_MySQL: FormatEx(query, sizeof(query), mysql_mapcourses_insert, course, gC_CurrentMap);
	}
	txn.AddQuery(query);

	SQL_ExecuteTransaction(gH_DB, txn, _, TxnFailure_Generic, _, DBPrio_InsertMapAndCourses);
}
