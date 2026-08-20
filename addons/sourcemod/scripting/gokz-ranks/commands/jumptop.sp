static int gI_Mode[MAXPLAYERS + 1];
static int gI_JumpType[MAXPLAYERS + 1];

Action CommandJumpTop(int client, int args)
{
	OpenJumpTopMenu(client);
	return Plugin_Handled;
}

void OpenJumpTopMenu(int client)
{
	OpenJumpTopModeMenu(client);
}

static void OpenJumpTopModeMenu(int client)
{
	Menu menu = new Menu(MenuHandler_JumpTopModeMenu);
	menu.Pagination = 5;
	menu.SetTitle("%T", "Jump Top Mode Menu - Title", client);

	GOKZ_MenuAddModeItems(client, menu, false);

	menu.Display(client, MENU_TIME_FOREVER);
}

static int MenuHandler_JumpTopModeMenu(Menu menu, MenuAction action, int client, int param)
{
	if (action == MenuAction_Select)
	{
		gI_Mode[client] = param;
		OpenJumpTopJumpTypeMenu(client);
	}
	else if (action == MenuAction_End)
	{
		delete menu;
	}
	return 0;
}

static void OpenJumpTopJumpTypeMenu(int client)
{
	Menu menu = new Menu(MenuHandler_JumpTopJumpTypeMenu);
	menu.SetTitle("%T", "Jump Top Type Menu - Title", client, gC_ModeNames[gI_Mode[client]]);

	// TODO: Why is stuff that nobody cares about polluting the enum?
	menu.AddItem(IntToStringEx(JumpType_LongJump), gC_JumpTypes[JumpType_LongJump]);
	menu.AddItem(IntToStringEx(JumpType_Bhop), gC_JumpTypes[JumpType_Bhop]);
	menu.AddItem(IntToStringEx(JumpType_MultiBhop), gC_JumpTypes[JumpType_MultiBhop]);
	menu.AddItem(IntToStringEx(JumpType_WeirdJump), gC_JumpTypes[JumpType_WeirdJump]);
	menu.AddItem(IntToStringEx(JumpType_LadderJump), gC_JumpTypes[JumpType_LadderJump]);
	menu.AddItem(IntToStringEx(JumpType_Ladderhop), gC_JumpTypes[JumpType_Ladderhop]);
	menu.AddItem(IntToStringEx(JumpType_Jumpbug), gC_JumpTypes[JumpType_Jumpbug]);
	if (gI_Mode[client] == Mode_KZTimer)
	{
		menu.AddItem(IntToStringEx(JumpType_LowpreBhop), gC_JumpTypes[JumpType_LowpreBhop]);
		menu.AddItem(IntToStringEx(JumpType_LowpreWeirdJump), gC_JumpTypes[JumpType_LowpreWeirdJump]);
	}

	menu.Display(client, MENU_TIME_FOREVER);
}

static int MenuHandler_JumpTopJumpTypeMenu(Menu menu, MenuAction action, int client, int param)
{
	if (action == MenuAction_Select)
	{
		char jumpTypeStr[8];
		menu.GetItem(param, jumpTypeStr, sizeof(jumpTypeStr));
		gI_JumpType[client] = StringToInt(jumpTypeStr);
		OpenJumpTopCategoryMenu(client);
	}
	else if (action == MenuAction_Cancel && param == MenuCancel_Exit)
	{
		OpenJumpTopModeMenu(client);
	}
	else if (action == MenuAction_End)
	{
		delete menu;
	}
	return 0;
}

static void OpenJumpTopCategoryMenu(int client)
{
	Menu menu = new Menu(MenuHandler_JumpTopCategoryMenu);
	menu.SetTitle("%T", "Jump Top Block Type Menu - Title", client, gC_ModeNames[gI_Mode[client]], gC_JumpTypes[gI_JumpType[client]]);

	Call_GetJumpTopCategories(view_as<CategoryList>(menu), client, gI_Mode[client], gI_JumpType[client]);
	if (menu.ItemCount == 0)
	{
		menu.AddItem("", "No categories", ITEMDRAW_DISABLED);
	}
	
	menu.Display(client, MENU_TIME_FOREVER);
}

static int MenuHandler_JumpTopCategoryMenu(Menu menu, MenuAction action, int client, int param)
{
	if (action == MenuAction_Select)
	{
		char category[64];
		menu.GetItem(param, category, sizeof(category));
		Call_OpenJumpTopResultsMenu(category, client, gI_Mode[client], gI_JumpType[client]);
	}
	else if (action == MenuAction_Cancel && param == MenuCancel_Exit)
	{
		OpenJumpTopJumpTypeMenu(client);
	}
	else if (action == MenuAction_End)
	{
		delete menu;
	}
	return 0;
}

void OpenPreviousJumpTopMenu(int client)
{
	OpenJumpTopCategoryMenu(client);
}
