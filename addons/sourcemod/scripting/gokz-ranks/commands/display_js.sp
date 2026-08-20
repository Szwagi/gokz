static int gI_SteamAccountID[MAXPLAYERS + 1];
static char gC_Alias[MAXPLAYERS + 1][MAX_NAME_LENGTH];
static int gI_Mode[MAXPLAYERS + 1];

Action CommandJumpStats(int client, int args)
{
	int target;
	if (!GetCmdArgTargetOrSelf(1, client, target))
	{
		PrintToChat(client, "Whomegalol?");
		return Plugin_Handled;
	}

	OpenJumpStatsMenu(client, target);
	return Plugin_Handled;
}

void OpenJumpStatsMenu(int client, int target)
{
	if (!IsValidClient(target))
	{
		return;
	}

	gI_SteamAccountID[client] = GetSteamAccountID(target);
	GetClientName(target, gC_Alias[client], sizeof(gC_Alias[]));

	OpenJumpStatsModeMenu(client);
}

static void OpenJumpStatsModeMenu(int client)
{
	Menu menu = new Menu(MenuHandler_JumpStatsModeMenu);
	menu.Pagination = 5;
	menu.SetTitle("%T", "Jump Stats Mode Menu - Title", client, gC_Alias[client])

	GOKZ_MenuAddModeItems(client, menu, false);

	menu.Display(client, MENU_TIME_FOREVER);
}

static int MenuHandler_JumpStatsModeMenu(Menu menu, MenuAction action, int client, int param)
{
	if (action == MenuAction_Select)
	{
		gI_Mode[client] = param;
		OpenJumpStatsCategoryMenu(client);
	}
	else if (action == MenuAction_End)
	{
		delete menu;
	}
	return 0;
}

static void OpenJumpStatsCategoryMenu(int client)
{
	Menu menu = new Menu(MenuHandler_JumpStatsCategoryMenu);
	menu.SetTitle("%T", "Jump Stats Block Type Menu - Title", client, gC_Alias[client], gC_ModeNames[gI_Mode[client]]);
	
	Call_GetJumpStatsCategories(view_as<CategoryList>(menu), client, gI_Mode[client]);
	if (menu.ItemCount == 0)
	{
		menu.AddItem("", "No categories", ITEMDRAW_DISABLED);
	}

	menu.Display(client, MENU_TIME_FOREVER);
}

static int MenuHandler_JumpStatsCategoryMenu(Menu menu, MenuAction action, int client, int param)
{
	if (action == MenuAction_Select)
	{
		char category[64];
		menu.GetItem(param, category, sizeof(category));
		Call_OpenJumpStatsResultsMenu(category, client, gI_SteamAccountID[client], gC_Alias[client], gI_Mode[client]);
	}
	else if (action == MenuAction_Cancel && param == MenuCancel_Exit)
	{
		OpenJumpStatsModeMenu(client);
	}
	else if (action == MenuAction_End)
	{
		delete menu;
	}
	return 0;
}

void OpenPreviousJumpStatsMenu(int client)
{
	OpenJumpStatsCategoryMenu(client);
}
