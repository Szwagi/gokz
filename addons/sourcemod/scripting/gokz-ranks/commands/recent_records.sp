static int gI_Mode[MAXPLAYERS + 1];

Action CommandRecentRecords(int client, int args)
{
	OpenRecentRecordsModeMenu(client);

	return Plugin_Handled;
}

void OpenRecentRecordsModeMenu(int client)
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
		int mode = param;
		OpenRecentRecordsCategoryMenu(client, mode);
	}
	else if (action == MenuAction_End)
	{
		delete menu;
	}
	return 0;
}

void OpenRecentRecordsCategoryMenu(int client, int mode)
{
	gI_Mode[client] = mode;

	Menu menu = new Menu(MenuHandler_RecentRecordsCategoryMenu);
	menu.SetTitle("%T", "Recent Records Menu - Title", client, gC_ModeNames[gI_Mode[client]]);

	Call_GetRecentRecordsCategories(view_as<LeaderboardList>(menu), client, mode);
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
		char info[64];
		menu.GetItem(param, info, sizeof(info));
		Call_OpenRecentRecordsMenu(info, client, gI_Mode[client]);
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
	OpenRecentRecordsCategoryMenu(client, gI_Mode[client]);
}
