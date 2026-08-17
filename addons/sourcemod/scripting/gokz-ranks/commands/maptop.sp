static char gC_MapName[MAXPLAYERS + 1][65];
static int gI_Course[MAXPLAYERS + 1];
static int gI_Mode[MAXPLAYERS + 1];

Action CommandMapTop(int client, int args)
{
	char mapSearch[MAX_MAP_NAME_LENGTH];
	int course;
	GetCmdArgMapCourseOrCurrentMapMainCourse(1, mapSearch, course);

	DataPack data = new DataPack();
	data.WriteCell(GetClientUserId(client));
	GOKZ_DB_FindMapCourse(mapSearch, course, FindMapCourse_OpenMapTopModeMenu, FindMapCourse_Failed, data);

	return Plugin_Handled;
}

static void FindMapCourse_OpenMapTopModeMenu(const char[] mapName, int course, DataPack data)
{
	data.Reset();
	int client = GetClientOfUserId(data.ReadCell());
	delete data;

	if (!IsValidClient(client))
	{
		return;
	}

	OpenMapTopModeMenu(client, mapName, course);
}

void OpenMapTopModeMenu(int client, const char[] mapName, int course)
{
	strcopy(gC_MapName[client], sizeof(gC_MapName[]), mapName);
	gI_Course[client] = course;

	Menu menu = new Menu(MenuHandler_MapTopModeMenu);
	menu.Pagination = 5;

	if (gI_Course[client] == 0)
	{
		menu.SetTitle("%T", "Map Top Mode Menu - Title", client, gC_MapName[client]);
	}
	else
	{
		menu.SetTitle("%T", "Map Top Mode Menu - Title (Bonus)", client, gC_MapName[client], gI_Course[client]);
	}

	GOKZ_MenuAddModeItems(client, menu, false);

	menu.Display(client, MENU_TIME_FOREVER);
}

static int MenuHandler_MapTopModeMenu(Menu menu, MenuAction action, int client, int param)
{
	if (action == MenuAction_Select)
	{
		int mode = param;
		OpenMapTopLeaderboardListMenu(client, gC_MapName[client], gI_Course[client], mode);
	}
	else if (action == MenuAction_End)
	{
		delete menu;
	}
	return 0;
}

void OpenMapTopLeaderboardListMenu(int client, const char[] mapName, int course, int mode)
{
	strcopy(gC_MapName[client], sizeof(gC_MapName[]), mapName);
	gI_Course[client] = course;
	gI_Mode[client] = mode;

	Menu menu = new Menu(MenuHandler_MapTopLeaderboardListMenu);

	if (gI_Course[client] == 0)
	{
		menu.SetTitle("%T", "Map Top Menu - Title", client, 
			gC_MapName[client], gC_ModeNames[gI_Mode[client]]);
	}
	else
	{
		menu.SetTitle("%T", "Map Top Menu - Title (Bonus)", client, 
			gC_MapName[client], gI_Course[client], gC_ModeNames[gI_Mode[client]]);
	}

	Call_GetMapTopLeaderboards(view_as<MapTopLeaderboardList>(menu), client, mapName, course, mode);
	if (menu.ItemCount == 0)
	{
		menu.AddItem("", "No leaderboards", ITEMDRAW_DISABLED);
	}
	
	menu.Display(client, MENU_TIME_FOREVER);
}

static int MenuHandler_MapTopLeaderboardListMenu(Menu menu, MenuAction action, int client, int param)
{
	if (action == MenuAction_Select)
	{
		char info[64];
		menu.GetItem(param, info, sizeof(info));
		Call_OpenMapTopLeaderboardMenu(info, client, gC_MapName[client], gI_Course[client], gI_Mode[client]);
	}
	else if (action == MenuAction_Cancel && param == MenuCancel_Exit)
	{
		OpenMapTopModeMenu(client, gC_MapName[client], gI_Course[client]);
	}
	else if (action == MenuAction_End)
	{
		delete menu;
	}
	return 0;
}

void OpenPreviousMapTopMenu(int client)
{
	OpenMapTopLeaderboardListMenu(client, gC_MapName[client], gI_Course[client], gI_Mode[client]);
}
