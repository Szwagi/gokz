void OnLanding_InsertJumpStat(Jump jump, int mode)
{
	// No tiers given for 'Invalid' jumps.
	if (jump.type == JumpType_Invalid || jump.type == JumpType_FullInvalid
		 || jump.type == JumpType_Fall || jump.type == JumpType_Other
		 || jump.type != JumpType_LadderJump && jump.offset < -JS_OFFSET_EPSILON
		 || jump.distance > JS_MAX_JUMP_DISTANCE
		 || jump.type == JumpType_LadderJump && jump.distance < JS_MIN_LAJ_BLOCK_DISTANCE
		 || jump.type != JumpType_LadderJump && jump.distance < JS_MIN_BLOCK_DISTANCE)
	{
		return;
	}
	
	int intDist = RoundToNearest(jump.distance * GOKZ_DB_JS_DISTANCE_PRECISION);
	bool isBlockJump = (jump.block > 0);

	bool isDistancePB = (intDist > gI_PBJSCache[jump.jumper][mode][jump.type][JumpstatDB_Cache_Distance]);
	bool isBlockPB = isBlockJump &&
		((jump.block > gI_PBJSCache[jump.jumper][mode][jump.type][JumpstatDB_Cache_Block])
		|| (jump.block == gI_PBJSCache[jump.jumper][mode][jump.type][JumpstatDB_Cache_Block] 
			&& intDist > gI_PBJSCache[jump.jumper][mode][jump.type][JumpstatDB_Cache_BlockDistance]));
	if (!isDistancePB && !isBlockPB)
	{
		return;
	}

	char query[1024];

	int steamAccountID = GetSteamAccountID(jump.jumper);
	int intSync = RoundToNearest(jump.sync * GOKZ_DB_JS_SYNC_PRECISION);
	int intPre = RoundToNearest(jump.preSpeed * GOKZ_DB_JS_PRE_PRECISION);
	int intMax = RoundToNearest(jump.maxSpeed * GOKZ_DB_JS_PRE_PRECISION);
	int intAirtime = RoundToNearest(jump.duration * GetTickInterval() * GOKZ_DB_JS_AIRTIME_PRECISION);

	Transaction txn = SQL_CreateTransaction();
	int keepTop = 3; // TODO: Make this a constant

	FormatEx(query, sizeof(query), sql_jumpstats_insert, steamAccountID, jump.type, mode, intDist, isBlockJump, jump.block, jump.strafes, intSync, intPre, intMax, intAirtime);
	txn.AddQuery(query);
	FormatEx(query, sizeof(query), sql_jumpstats_clean, steamAccountID, jump.type, mode, keepTop, keepTop);
	txn.AddQuery(query);

	SQL_ExecuteTransaction(gH_DB, txn, _, TxnFailure_Generic, _, DBPrio_Low);

	if (isDistancePB)
	{
		gI_PBJSCache[jump.jumper][mode][jump.type][JumpstatDB_Cache_Distance] = intDist;
		GOKZ_PrintToChat(jump.jumper, true, "%t", "New Jump Record", jump.jumper, gC_JumpTypes[jump.type], jump.distance, gC_ModeNamesShort[mode]);
	}

	if (isBlockPB)
	{
		gI_PBJSCache[jump.jumper][mode][jump.type][JumpstatDB_Cache_Block] = jump.block;
		gI_PBJSCache[jump.jumper][mode][jump.type][JumpstatDB_Cache_BlockDistance] = intDist;
		GOKZ_PrintToChat(jump.jumper, true, "%t", "New Block Jump Record", jump.jumper, gC_JumpTypes[jump.type], jump.block, gC_ModeNamesShort[mode]);
	}

	Call_OnJumpstatPB(jump.jumper, jump.type, mode, jump.distance, jump.block, jump.strafes, jump.sync, jump.preSpeed, jump.maxSpeed, jump.duration, isDistancePB, isBlockPB);
}
