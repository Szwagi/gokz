/*
	Opens a menu with top record holders of a time type and mode.
*/

#define PLAYERTOP_CATEGORY_NUB "50.GOKZ-LOCALRANKS.0.NUB"
#define PLAYERTOP_CATEGORY_PRO "50.GOKZ-LOCALRANKS.1.PRO"

void GetPlayerTopCategories(CategoryList categories)
{
	categories.AddCategory(PLAYERTOP_CATEGORY_NUB, "Local NUB");
	categories.AddCategory(PLAYERTOP_CATEGORY_PRO, "Local PRO");
}

void OpenPlayerTopResultsMenu(const char[] category, int client, int mode)
{
	if (!StrEqual(category, PLAYERTOP_CATEGORY_NUB) && !StrEqual(category, PLAYERTOP_CATEGORY_PRO))
	{
		return;
	}

	char query[1024];
	int timeType = StrEqual(category, PLAYERTOP_CATEGORY_NUB) ? TimeType_Nub : TimeType_Pro;

	DataPack data = new DataPack();
	data.WriteCell(GetClientUserId(client));
	data.WriteCell(mode);
	data.WriteCell(timeType);

	Transaction txn = SQL_CreateTransaction();

	switch (timeType)
	{
		case TimeType_Nub:FormatEx(query, sizeof(query), sql_gettopplayers, mode, LR_MAP_TOP_CUTOFF);
		case TimeType_Pro:FormatEx(query, sizeof(query), sql_gettopplayerspro, mode, LR_MAP_TOP_CUTOFF);
	}
	txn.AddQuery(query);
	
	SQL_ExecuteTransaction(gH_DB, txn, DB_TxnSuccess_OpenPlayerTopResultsMenu, DB_TxnFailure_Generic_DataPack, data, DBPrio_Low);
}

public void DB_TxnSuccess_OpenPlayerTopResultsMenu(Handle db, DataPack data, int numQueries, Handle[] results, any[] queryData)
{
	char alias[MAX_NAME_LENGTH], buffer[256];

	data.Reset();
	int client = GetClientOfUserId(data.ReadCell());
	int mode = data.ReadCell();
	int timeType = data.ReadCell();
	delete data;

	if (!IsValidClient(client))
	{
		return;
	}

	Menu menu = new Menu(MenuHandler_PlayerTopMenu);
	menu.Pagination = 5;

	menu.SetTitle("%T", "Player Top Submenu - Title", client, LR_PLAYER_TOP_CUTOFF, gC_TimeTypeNames[timeType], gC_ModeNames[mode]);

	int rank = 0;
	while (SQL_FetchRow(results[0]))
	{
		rank++;

		SQL_FetchString(results[0], 1, alias, sizeof(alias));
		int numRecords = SQL_FetchInt(results[0], 2);

		FormatEx(buffer, sizeof(buffer), "#%-2d  %4d     %s", rank, numRecords, alias);
		menu.AddItem("", buffer, ITEMDRAW_DISABLED);
	}

	if (menu.ItemCount == 0)
	{
		menu.AddItem("", "No times", ITEMDRAW_DISABLED);
	}

	menu.Display(client, MENU_TIME_FOREVER);
}

static int MenuHandler_PlayerTopMenu(Menu menu, MenuAction action, int client, int param)
{
	if (action == MenuAction_Cancel && param == MenuCancel_Exit)
	{
		GOKZ_RK_OpenPreviousPlayerTopMenu(client);
	}
	else if (action == MenuAction_End)
	{
		delete menu;
	}
	return 0;
}
