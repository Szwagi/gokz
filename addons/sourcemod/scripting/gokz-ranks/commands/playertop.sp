static int gI_Mode[MAXPLAYERS + 1];

Action CommandPlayerTop(int client, int args)
{
	OpenPlayerTopMenu(client);
	return Plugin_Handled;
}

void OpenPlayerTopMenu(int client)
{
	OpenPlayerTopModeMenu(client);
}

static void OpenPlayerTopModeMenu(int client)
{
	Menu menu = new Menu(MenuHandler_PlayerTopModeMenu);
	menu.Pagination = 5;
	menu.SetTitle("%T", "Player Top Mode Menu - Title", client);

	GOKZ_MenuAddModeItems(client, menu, false);

	menu.Display(client, MENU_TIME_FOREVER);
}

static int MenuHandler_PlayerTopModeMenu(Menu menu, MenuAction action, int client, int param)
{
	if (action == MenuAction_Select)
	{
		gI_Mode[client] = param;
		OpenPlayerTopCategoryMenu(client);
	}
	else if (action == MenuAction_End)
	{
		delete menu;
	}
	return 0;
}

static void OpenPlayerTopCategoryMenu(int client)
{
	Menu menu = new Menu(MenuHandler_PlayerTopCategoryMenu);
	menu.SetTitle("%T", "Player Top Menu - Title", client, gC_ModeNames[gI_Mode[client]]);

	Call_GetPlayerTopCategories(view_as<CategoryList>(menu), client, gI_Mode[client]);
	if (menu.ItemCount == 0)
	{
		menu.AddItem("", "No categories", ITEMDRAW_DISABLED);
	}
	
	menu.Display(client, MENU_TIME_FOREVER);
}

static int MenuHandler_PlayerTopCategoryMenu(Menu menu, MenuAction action, int client, int param)
{
	if (action == MenuAction_Select)
	{
		char category[64];
		menu.GetItem(param, category, sizeof(category));
		Call_OpenPlayerTopResultsMenu(category, client, gI_Mode[client]);
	}
	else if (action == MenuAction_Cancel && param == MenuCancel_Exit)
	{
		OpenPlayerTopModeMenu(client);
	}
	else if (action == MenuAction_End)
	{
		delete menu;
	}
	return 0;
}

void OpenPreviousPlayerTopMenu(int client)
{
	OpenPlayerTopCategoryMenu(client);
}
