static int gI_Mode[MAXPLAYERS + 1];

Action CommandPlayerTop(int client, int args)
{
	OpenPlayerTopModeMenu(client);

	return Plugin_Handled;
}

void OpenPlayerTopModeMenu(int client)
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
		int mode = param;
		OpenPlayerTopCategoryMenu(client, mode);
	}
	else if (action == MenuAction_End)
	{
		delete menu;
	}
	return 0;
}

void OpenPlayerTopCategoryMenu(int client, int mode)
{
	gI_Mode[client] = mode;

	Menu menu = new Menu(MenuHandler_PlayerTopCategoryMenu);
	menu.SetTitle("%T", "Player Top Menu - Title", client, gC_ModeNames[gI_Mode[client]]);

	Call_GetPlayerTopCategories(view_as<CategoryList>(menu), client, mode);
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
		char info[64];
		menu.GetItem(param, info, sizeof(info));
		Call_OpenPlayerTopMenu(info, client, gI_Mode[client]);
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
	OpenPlayerTopCategoryMenu(client, gI_Mode[client]);
}
