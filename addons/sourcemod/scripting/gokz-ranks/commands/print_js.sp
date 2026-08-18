
void RegisterCommands_PrintJS()
{
	RegConsoleCmd("sm_ljpb", CommandLJPB, "[KZ] Show Long Jump PB in chat. Usage: !ljpb <player>");
	RegConsoleCmd("sm_bhpb", CommandBHPB, "[KZ] Show Bunnyhop PB in chat. Usage: !bhpb <player>");
	RegConsoleCmd("sm_lbhpb", CommandLBHPB, "[KZ] Show PB Lowpre Bunnyhop in chat. Usage: !lbhpb <player>");
	RegConsoleCmd("sm_mbhpb", CommandMBHPB, "[KZ] Show PB Multi Bunnyhop in chat. Usage: !mbhpb <player>");
	RegConsoleCmd("sm_wjpb", CommandWJPB, "[KZ] Show PB Weird Jump in chat. Usage: !wjpb <player>");
	RegConsoleCmd("sm_lwjpb", CommandLWJPB, "[KZ] Show PB Lowpre Weird Jump in chat. Usage: !lwjpb <player>");
	RegConsoleCmd("sm_lajpb", CommandLAJPB, "[KZ] Show PB Ladder Jump in chat. Usage: !lajpb <player>");
	RegConsoleCmd("sm_lahpb", CommandLAHPB, "[KZ] Show PB Ladderhop in chat. Usage: !lahpb <player>");
	RegConsoleCmd("sm_jbpb", CommandJBPB, "[KZ] Show PB Jumpbug in chat. Usage: !jbpb <player>");
}

#define MKCOMMAND(%1,%2) 						\
static Action %1(int client, int args) 			\
{												\
	PrintPBJumpstatsFromCommand(client, %2);	\
	return Plugin_Handled;						\
}
MKCOMMAND(CommandLJPB, JumpType_LongJump)
MKCOMMAND(CommandBHPB, JumpType_Bhop)
MKCOMMAND(CommandLBHPB, JumpType_LowpreBhop)
MKCOMMAND(CommandMBHPB, JumpType_MultiBhop)
MKCOMMAND(CommandWJPB, JumpType_WeirdJump)
MKCOMMAND(CommandLWJPB, JumpType_LowpreWeirdJump)
MKCOMMAND(CommandLAJPB, JumpType_LadderJump)
MKCOMMAND(CommandLAHPB, JumpType_Ladderhop)
MKCOMMAND(CommandJBPB, JumpType_Jumpbug)
#undef MKCOMMAND

static void PrintPBJumpstatsFromCommand(int client, int jumpType)
{
	int target;
	if (!GetCmdArgTargetOrSelf(1, client, target))
	{
		PrintToChat(client, "Whomegalol?");
		return;
	}

	int mode = GOKZ_GetCoreOption(client, Option_Mode);
	PrintPBJumpstats(client, target, jumpType, mode);
}

void PrintPBJumpstats(int client, int target, int jumpType, int mode)
{
	char alias[MAX_NAME_LENGTH];
	GetClientName(target, alias, sizeof(alias));
	
	GOKZ_PrintToChat(client, true, "{lime}%s {grey}\xE2\x80\x94 {default}%s {grey}[{purple}%s{grey}]", alias, gC_JumpTypes[jumpType], gC_ModeNamesShort[mode]);

	int steamAccountID = GetSteamAccountID(target);
	Call_PrintPBJumpstats(client, steamAccountID, jumpType, mode);
}
