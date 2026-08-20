static int gI_Mode[MAXPLAYERS + 1];

Action CommandRecentRecords(int client, int args)
{
	OpenRecentRecordsMenu(client);
	return Plugin_Handled;
}

void OpenRecentRecordsMenu(int client)
{
	OpenRecentRecordsModeMenu(client);
}

static void OpenRecentRecordsModeMenu(int client)
{
	Menu menu = new Menu(MenuHandler_RecentRecordsModeMenu);
	menu.Pagination = 5;
	menu.SetTitle("%T", "Recent Records Mode Menu - Title", client);

	GOKZ_MenuAddModeItems(client, menu, false);

	menu.Display(client, MENU_TIME_FOREVER);
}

static int MenuHandler_RecentRecordsModeMenu(Menu menu, MenuAction action, int client, int param)
{
	if (action == MenuAction_Select)
	{
		gI_Mode[client] = param;
		OpenRecentRecordsCategoryMenu(client);
	}
	else if (action == MenuAction_End)
	{
		delete menu;
	}
	return 0;
}

static void OpenRecentRecordsCategoryMenu(int client)
{
	Menu menu = new Menu(MenuHandler_RecentRecordsCategoryMenu);
	menu.SetTitle("%T", "Recent Records Menu - Title", client, gC_ModeNames[gI_Mode[client]]);

	Call_GetRecentRecordsCategories(view_as<CategoryList>(menu), client, gI_Mode[client]);
	if (menu.ItemCount == 0)
	{
		menu.AddItem("", "No categories", ITEMDRAW_DISABLED);
	}
	
	menu.Display(client, MENU_TIME_FOREVER);
}

static int MenuHandler_RecentRecordsCategoryMenu(Menu menu, MenuAction action, int client, int param)
{
	if (action == MenuAction_Select)
	{
		char category[64];
		menu.GetItem(param, category, sizeof(category));
		Call_OpenRecentRecordsResultsMenu(category, client, gI_Mode[client]);
	}
	else if (action == MenuAction_Cancel && param == MenuCancel_Exit)
	{
		OpenRecentRecordsModeMenu(client);
	}
	else if (action == MenuAction_End)
	{
		delete menu;
	}
	return 0;
}

void OpenPreviousRecentRecordsMenu(int client)
{
	OpenRecentRecordsCategoryMenu(client);
}
