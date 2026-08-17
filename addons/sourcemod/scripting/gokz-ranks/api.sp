static GlobalForward H_PrintWRTimes;
static GlobalForward H_PrintPBTimes;
static GlobalForward H_PrintAverageTimes;



// =====[ FORWARDS ]=====

void CreateGlobalForwards()
{
	H_PrintWRTimes = new GlobalForward("GOKZ_RK_PrintWRTimes", ET_Ignore, Param_Cell, Param_String, Param_Cell, Param_Cell);
	H_PrintPBTimes = new GlobalForward("GOKZ_RK_PrintPBTimes", ET_Ignore, Param_Cell, Param_Cell, Param_String, Param_Cell, Param_Cell);
	H_PrintAverageTimes = new GlobalForward("GOKZ_RK_PrintAverageTimes", ET_Ignore, Param_Cell, Param_String, Param_Cell, Param_Cell);
}

void Call_PrintWRTimes(int client, const char[] mapName, int course, int mode)
{
	Call_StartForward(H_PrintWRTimes);
	Call_PushCell(client);
	Call_PushString(mapName);
	Call_PushCell(course);
	Call_PushCell(mode);
	Call_Finish();
}

void Call_PrintPBTimes(int client, int steamAccountID, const char[] mapName, int course, int mode)
{
	Call_StartForward(H_PrintPBTimes);
	Call_PushCell(client);
	Call_PushCell(steamAccountID);
	Call_PushString(mapName);
	Call_PushCell(course);
	Call_PushCell(mode);
	Call_Finish();
}

void Call_PrintAverageTimes(int client, const char[] mapName, int course, int mode)
{
	Call_StartForward(H_PrintAverageTimes);
	Call_PushCell(client);
	Call_PushString(mapName);
	Call_PushCell(course);
	Call_PushCell(mode);
	Call_Finish();
}
