static int gI_Mode[MAXPLAYERS + 1];
static int gI_JumpType[MAXPLAYERS + 1];

Action CommandJumpTop(int client, int args)
{
	OpenJumpTopModeMenu(client);

	return Plugin_Handled;
}

void OpenJumpTopModeMenu(int client)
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
		int mode = param;
		OpenJumpTopJumpTypeMenu(client, mode);
	}
	else if (action == MenuAction_End)
	{
		delete menu;
	}
	return 0;
}

void OpenJumpTopJumpTypeMenu(int client, int mode)
{
	gI_Mode[client] = mode;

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
	if (mode == Mode_KZTimer)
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
		char buffer[8];
		menu.GetItem(param, buffer, sizeof(buffer));
		int jumpType = StringToInt(buffer);
		OpenJumpTopCategoryMenu(client, gI_Mode[client], jumpType);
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

void OpenJumpTopCategoryMenu(int client, int mode, int jumpType)
{
	gI_Mode[client] = mode;
	gI_JumpType[client] = jumpType;

	Menu menu = new Menu(MenuHandler_JumpTopCategoryMenu);
	menu.SetTitle("%T", "Jump Top Block Type Menu - Title", client, gC_ModeNames[gI_Mode[client]], gC_JumpTypes[gI_JumpType[client]]);

	Call_GetJumpTopCategories(view_as<CategoryList>(menu), client, mode, jumpType);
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
		char info[64];
		menu.GetItem(param, info, sizeof(info));
		Call_OpenJumpTopMenu(info, client, gI_Mode[client], gI_JumpType[client]);
	}
	else if (action == MenuAction_Cancel && param == MenuCancel_Exit)
	{
		OpenJumpTopJumpTypeMenu(client, gI_Mode[client]);
	}
	else if (action == MenuAction_End)
	{
		delete menu;
	}
	return 0;
}

void OpenPreviousJumpTopMenu(int client)
{
	OpenJumpTopCategoryMenu(client, gI_Mode[client], gI_JumpType[client]);
}
