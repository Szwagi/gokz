#define JUMPTOP_CATEGORY_JUMPS      "50.GOKZ-LOCALRANKS.0.JUMPS"
#define JUMPTOP_CATEGORY_BLOCKJUMPS "50.GOKZ-LOCALRANKS.1.BLOCKJUMPS"

void GetJumpTopCategories(CategoryList categories)
{
	categories.AddCategory(JUMPTOP_CATEGORY_JUMPS, "Local Jumps");
	categories.AddCategory(JUMPTOP_CATEGORY_BLOCKJUMPS, "Local Block Jumps");
}

void OpenJumpTopResultsMenu(const char[] category, int client, int mode, int jumpType)
{
	if (!StrEqual(category, JUMPTOP_CATEGORY_JUMPS) && !StrEqual(category, JUMPTOP_CATEGORY_BLOCKJUMPS))
	{
		return;
	}

	char query[1024];
	bool blockJumps = StrEqual(category, JUMPTOP_CATEGORY_BLOCKJUMPS);

	DataPack data = new DataPack();
	data.WriteCell(GetClientUserId(client));
	data.WriteCell(mode);
	data.WriteCell(jumpType);
	data.WriteCell(blockJumps);

	Transaction txn = SQL_CreateTransaction();

	FormatEx(query, sizeof(query), sql_jumpstats_gettop, jumpType, mode, blockJumps, jumpType, mode, blockJumps, JS_TOP_RECORD_COUNT);
	txn.AddQuery(query);

	SQL_ExecuteTransaction(gH_DB, txn, DB_TxnSuccess_OpenJumpTopResultsMenu, DB_TxnFailure_Generic_DataPack, data, DBPrio_Low);
}

static void DB_TxnSuccess_OpenJumpTopResultsMenu(Handle db, DataPack data, int numQueries, Handle[] results, any[] queryData)
{
	char alias[MAX_NAME_LENGTH], buffer[128];

	data.Reset();
	int client = GetClientOfUserId(data.ReadCell());
	int mode = data.ReadCell();
	int jumpType = data.ReadCell();
	int blockJumps = data.ReadCell();
	delete data;

	Menu menu = new Menu(MenuHandler_JumpTopMenu);
	menu.Pagination = 5;

	if (blockJumps)
	{
		menu.SetTitle("%T", "Jump Top Submenu - Title (Block Jump)", client, gC_ModeNames[mode], gC_JumpTypes[jumpType]);
	}
	else
	{
		menu.SetTitle("%T", "Jump Top Submenu - Title (Jump)", client, gC_ModeNames[mode], gC_JumpTypes[jumpType]);
	}

	int rank = 0;
	while (SQL_FetchRow(results[0]))
	{
		rank++;

		SQL_FetchString(results[0], 2, alias, sizeof(alias));
		int block = SQL_FetchInt(results[0], 3);
		float distance = float(SQL_FetchInt(results[0], 4)) / GOKZ_DB_JS_DISTANCE_PRECISION;

		if (blockJumps)
		{
			FormatEx(buffer, sizeof(buffer), "#%-2d   %d Block (%.2f)   %s", rank, block, distance, alias);
		}
		else
		{
			FormatEx(buffer, sizeof(buffer), "#%-2d   %.2f   %s", rank, distance, alias);
		}
		
		menu.AddItem("", buffer, ITEMDRAW_DISABLED);
	}

	if (menu.ItemCount == 0)
	{
		menu.AddItem("", "No jumps", ITEMDRAW_DISABLED);
	}
	
	menu.Display(client, MENU_TIME_FOREVER);
}

static int MenuHandler_JumpTopMenu(Menu menu, MenuAction action, int client, int param)
{
	if (action == MenuAction_Select)
	{
		//
	}
	else if (action == MenuAction_Cancel && param == MenuCancel_Exit)
	{
		GOKZ_RK_OpenPreviousJumpTopMenu(client);
	}
	else if (action == MenuAction_End)
	{
		delete menu;
	}
	return 0;
}
