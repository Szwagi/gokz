/*
	Opens a menu with the top times for a map course and mode.
*/

#define MAPTOP_CATEGORY_NUB "50.GOKZ-LOCALRANKS.0.NUB"
#define MAPTOP_CATEGORY_PRO "50.GOKZ-LOCALRANKS.1.PRO"

void GetMapTopCategories(CategoryList categories)
{
	categories.AddCategory(MAPTOP_CATEGORY_NUB, "Local NUB");
	categories.AddCategory(MAPTOP_CATEGORY_PRO, "Local PRO");
}

void OpenMapTopResultsMenu(const char[] category, int client, const char[] mapName, int course, int mode)
{
	if (!StrEqual(category, MAPTOP_CATEGORY_NUB) && !StrEqual(category, MAPTOP_CATEGORY_PRO))
	{
		return;
	}

	char query[1024];
	int timeType = StrEqual(category, MAPTOP_CATEGORY_NUB) ? TimeType_Nub : TimeType_Pro;
	
	DataPack data = new DataPack();
	data.WriteCell(GetClientUserId(client));
	data.WriteString(mapName);
	data.WriteCell(course);
	data.WriteCell(mode);
	data.WriteCell(timeType);

	Transaction txn = SQL_CreateTransaction();
	
	switch (timeType)
	{
		case TimeType_Nub:FormatEx(query, sizeof(query), sql_getmaptop_name, mapName, course, mode, LR_MAP_TOP_CUTOFF);
		case TimeType_Pro:FormatEx(query, sizeof(query), sql_getmaptoppro_name, mapName, course, mode, LR_MAP_TOP_CUTOFF);
	}
	txn.AddQuery(query);
	
	SQL_ExecuteTransaction(gH_DB, txn, DB_TxnSuccess_OpenMapTopResultsMenu, DB_TxnFailure_Generic_DataPack, data, DBPrio_Low);
}

public void DB_TxnSuccess_OpenMapTopResultsMenu(Handle db, DataPack data, int numQueries, Handle[] results, any[] queryData)
{
	char mapName[65], alias[MAX_NAME_LENGTH], buffer[128];

	data.Reset();
	int client = GetClientOfUserId(data.ReadCell());
	data.ReadString(mapName, sizeof(mapName));
	int course = data.ReadCell();
	int mode = data.ReadCell();
	int timeType = data.ReadCell();
	delete data;
	
	if (!IsValidClient(client))
	{
		return;
	}

	Menu menu = new Menu(MenuHandler_MapTopMenu);
	menu.Pagination = 5;
	
	if (course == 0)
	{
		menu.SetTitle("%T", "Map Top Submenu - Title", client, 
			LR_MAP_TOP_CUTOFF, gC_TimeTypeNames[timeType], mapName, gC_ModeNames[mode]);
	}
	else
	{
		menu.SetTitle("%T", "Map Top Submenu - Title (Bonus)", client, 
			LR_MAP_TOP_CUTOFF, gC_TimeTypeNames[timeType], mapName, course, gC_ModeNames[mode]);
	}

	int rank = 0;
	while (SQL_FetchRow(results[0]))
	{
		rank++;
		
		SQL_FetchString(results[0], 2, alias, sizeof(alias));
		float runTime = GOKZ_DB_TimeIntToFloat(SQL_FetchInt(results[0], 3));

		switch (timeType)
		{
			case TimeType_Nub:
			{
				int teleports = SQL_FetchInt(results[0], 4);
				FormatEx(buffer, sizeof(buffer), "#%-2d   %11s  %3d TP     %s", rank, GOKZ_FormatTime(runTime), teleports, alias);
			}
			case TimeType_Pro:
			{
				FormatEx(buffer, sizeof(buffer), "#%-2d   %11s  %s", rank, GOKZ_FormatTime(runTime), alias);
			}
		}

		menu.AddItem("", buffer, ITEMDRAW_DISABLED);
	}

	if (menu.ItemCount == 0)
	{
		menu.AddItem("", "No times", ITEMDRAW_DISABLED);
	}
	
	menu.Display(client, MENU_TIME_FOREVER);
}

static int MenuHandler_MapTopMenu(Menu menu, MenuAction action, int client, int param)
{
	if (action == MenuAction_Select)
	{
		//
	}
	else if (action == MenuAction_Cancel && param == MenuCancel_Exit)
	{
		GOKZ_RK_OpenPreviousMapTopMenu(client);
	}
	else if (action == MenuAction_End)
	{
		delete menu;
	}
	return 0;
}
