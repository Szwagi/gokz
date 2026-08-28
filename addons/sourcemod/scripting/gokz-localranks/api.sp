static GlobalForward H_OnJumpstatPB;



// =====[ FORWARDS ]=====

void CreateGlobalForwards()
{
	H_OnJumpstatPB = new GlobalForward("GOKZ_LR_OnJumpstatPB", ET_Ignore, Param_Cell, Param_Cell, Param_Cell, Param_Cell, Param_Cell, Param_Cell, Param_Cell, Param_Cell, Param_Cell, Param_Cell, Param_Cell, Param_Cell);
}

void Call_OnJumpstatPB(int client, int jumptype, int mode, float distance, int block, int strafes, float sync, float pre, float max, int airtime, bool isDistancePB, bool isBlockPB)
{
	Call_StartForward(H_OnJumpstatPB);
	Call_PushCell(client);
	Call_PushCell(jumptype);
	Call_PushCell(mode);
	Call_PushCell(distance);
	Call_PushCell(block);
	Call_PushCell(strafes);
	Call_PushCell(sync);
	Call_PushCell(pre);
	Call_PushCell(max);
	Call_PushCell(airtime);
	Call_PushCell(isDistancePB);
	Call_PushCell(isBlockPB);
	Call_Finish();
}
