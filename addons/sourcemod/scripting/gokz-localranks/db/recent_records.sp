/*
	Opens the menu with a list of recently broken records.
*/


#define RECENTRECORDS_CATEGORY_NUB "50.GOKZ-LOCALRANKS.0.NUB"
#define RECENTRECORDS_CATEGORY_PRO "50.GOKZ-LOCALRANKS.1.PRO"

void GetRecentRecordsCategories(CategoryList categories)
{
	categories.AddCategory(RECENTRECORDS_CATEGORY_NUB, "Local NUB");
	categories.AddCategory(RECENTRECORDS_CATEGORY_PRO, "Local PRO");
}

void OpenRecentRecordsResultsMenu(const char[] category, int client, int mode)
{
	if (!StrEqual(category, RECENTRECORDS_CATEGORY_NUB) && !StrEqual(category, RECENTRECORDS_CATEGORY_PRO))
	{
		return;
	}

	char query[1024];
	int timeType = StrEqual(category, RECENTRECORDS_CATEGORY_NUB) ? TimeType_Nub : TimeType_Pro;

	DataPack data = new DataPack();
	data.WriteCell(GetClientUserId(client));
	data.WriteCell(mode);
	data.WriteCell(timeType);

	Transaction txn = SQL_CreateTransaction();

	switch (timeType)
	{
		case TimeType_Nub:FormatEx(query, sizeof(query), sql_getrecentrecords, mode, LR_PLAYER_TOP_CUTOFF);
		case TimeType_Pro:FormatEx(query, sizeof(query), sql_getrecentrecords_pro, mode, LR_PLAYER_TOP_CUTOFF);
	}
	txn.AddQuery(query);
	
	SQL_ExecuteTransaction(gH_DB, txn, DB_TxnSuccess_OpenRecentRecordsResultsMenu, DB_TxnFailure_Generic_DataPack, data, DBPrio_Low);
}

public void DB_TxnSuccess_OpenRecentRecordsResultsMenu(Handle db, DataPack data, int numQueries, Handle[] results, any[] queryData)
{
	char mapName[65+8], alias[MAX_NAME_LENGTH], buffer[256];

	data.Reset();
	int client = GetClientOfUserId(data.ReadCell());
	int mode = data.ReadCell();
	int timeType = data.ReadCell();
	delete data;

	if (!IsValidClient(client))
	{
		return;
	}

	Menu menu = new Menu(MenuHandler_RecentRecordsMenu);
	menu.Pagination = 5;

	menu.SetTitle("%T", "Recent Records Submenu - Title", client, gC_TimeTypeNames[timeType], gC_ModeNames[mode]);

	while (SQL_FetchRow(results[0]))
	{
		SQL_FetchString(results[0], 0, mapName, sizeof(mapName));
		int course = SQL_FetchInt(results[0], 1);
		SQL_FetchString(results[0], 3, alias, sizeof(alias));
		float runTime = GOKZ_DB_TimeIntToFloat(SQL_FetchInt(results[0], 4));

		if (course != 0)
		{
			Format(mapName, sizeof(mapName), "%s B%d", mapName, course);
		}

		FormatEx(buffer, sizeof(buffer), "%s - %s (%s)", mapName, alias, GOKZ_FormatTime(runTime));
		
		menu.AddItem("", buffer, ITEMDRAW_DISABLED);
	}

	if (menu.ItemCount == 0)
	{
		menu.AddItem("", "No times", ITEMDRAW_DISABLED);
	}

	menu.Display(client, MENU_TIME_FOREVER);
}

static int MenuHandler_RecentRecordsMenu(Menu menu, MenuAction action, int client, int param)
{
	if (action == MenuAction_Cancel && param == MenuCancel_Exit)
	{
		GOKZ_RK_OpenPreviousRecentRecordsMenu(client);
	}
	else if (action == MenuAction_End)
	{
		delete menu;
	}
	return 0;
}
