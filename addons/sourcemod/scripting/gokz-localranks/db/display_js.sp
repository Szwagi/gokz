/*
	Displays player's best jumpstats in a menu.
*/

#define JUMPSTATS_CATEGORY_JUMPS      "50.GOKZ-LOCALRANKS.0.JUMPS"
#define JUMPSTATS_CATEGORY_BLOCKJUMPS "50.GOKZ-LOCALRANKS.1.BLOCKJUMPS"

void GetJumpStatsCategories(CategoryList categories)
{
	categories.AddCategory(JUMPSTATS_CATEGORY_JUMPS, "Local Jumps");
	categories.AddCategory(JUMPSTATS_CATEGORY_BLOCKJUMPS, "Local Block Jumps");
}

void OpenJumpStatsResultsMenu(const char[] category, int client, int steamAccountID, const char[] alias, int mode)
{
	if (!StrEqual(category, JUMPSTATS_CATEGORY_JUMPS) && !StrEqual(category, JUMPSTATS_CATEGORY_BLOCKJUMPS))
	{
		return;
	}

	char query[1024];
	bool blockJumps = StrEqual(category, JUMPSTATS_CATEGORY_BLOCKJUMPS);

	DataPack data = new DataPack();
	data.WriteCell(GetClientUserId(client));
	data.WriteString(alias);
	data.WriteCell(mode);
	data.WriteCell(blockJumps);

	Transaction txn = SQL_CreateTransaction();

	FormatEx(query, sizeof(query), sql_jumpstats_getpbs, steamAccountID, mode, blockJumps);
	txn.AddQuery(query);

	SQL_ExecuteTransaction(gH_DB, txn, DB_TxnSuccess_OpenJumpStatsResultsMenu, DB_TxnFailure_Generic_DataPack, data, DBPrio_Low);
}

static void DB_TxnSuccess_OpenJumpStatsResultsMenu(Handle db, DataPack data, int numQueries, Handle[] results, any[] queryData)
{
	char alias[MAX_NAME_LENGTH], buffer[128];

	data.Reset();
	int client = GetClientOfUserId(data.ReadCell());
	data.ReadString(alias, sizeof(alias));
	int mode = data.ReadCell();
	bool blockJumps = data.ReadCell();
	delete data;

	Menu menu = new Menu(MenuHandler_JumpStatsResultsMenu);

	if (blockJumps)
	{
		menu.SetTitle("%T", "Jump Stats Submenu - Title (Block Jump)", client, alias, gC_ModeNames[mode]);
	}
	else
	{
		menu.SetTitle("%T", "Jump Stats Submenu - Title (Jump)", client, alias, gC_ModeNames[mode]);
	}

	while (SQL_FetchRow(results[0]))
	{
		int jumpType = SQL_FetchInt(results[0], 0);
		float distance = float(SQL_FetchInt(results[0], 1)) / GOKZ_DB_JS_DISTANCE_PRECISION;
		
		if (blockJumps)
		{
			int block = SQL_FetchInt(results[0], 2);
			FormatEx(buffer, sizeof(buffer), "%d Block (%0.2f)   %s", block, distance, gC_JumpTypes[jumpType]);
		}
		else
		{
			FormatEx(buffer, sizeof(buffer), "%0.2f   %s", distance, gC_JumpTypes[jumpType]);
		}
		
		menu.AddItem("", buffer, ITEMDRAW_DISABLED);
	}

	if (menu.ItemCount == 0)
	{
		menu.AddItem("", "No jumps", ITEMDRAW_DISABLED);
	}

	menu.Display(client, MENU_TIME_FOREVER);
}

static int MenuHandler_JumpStatsResultsMenu(Menu menu, MenuAction action, int client, int param)
{
	if (action == MenuAction_Select)
	{
		//
	}
	else if (action == MenuAction_Cancel && param == MenuCancel_Exit)
	{
		GOKZ_RK_OpenPreviousJumpStatsMenu(client);
	}
	else if (action == MenuAction_End)
	{
		delete menu;
	}
	return 0;
}
