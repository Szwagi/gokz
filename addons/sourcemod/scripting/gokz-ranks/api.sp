static GlobalForward H_PrintWRTimes;



// =====[ FORWARDS ]=====

void CreateGlobalForwards()
{
	H_PrintWRTimes = new GlobalForward("GOKZ_RK_PrintWRTimes", ET_Ignore, Param_Cell, Param_String, Param_Cell, Param_Cell);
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
