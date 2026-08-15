static GlobalForward H_OnDatabaseConnect;
static GlobalForward H_OnMapSetup;



// =====[ FORWARDS ]=====

void CreateGlobalForwards()
{
	H_OnDatabaseConnect = new GlobalForward("GOKZ_DB_OnDatabaseConnect", ET_Ignore, Param_Cell);
	H_OnMapSetup = new GlobalForward("GOKZ_DB_OnMapSetup", ET_Ignore, Param_Cell);
}

void Call_OnDatabaseConnect()
{
	Call_StartForward(H_OnDatabaseConnect);
	Call_PushCell(g_DBType);
	Call_Finish();
}

void Call_OnMapSetup()
{
	Call_StartForward(H_OnMapSetup);
	Call_PushCell(gI_DBCurrentMapID);
	Call_Finish();
}



// =====[ NATIVES ]=====

void CreateNatives()
{
	CreateNative("GOKZ_DB_GetDatabase", Native_GetDatabase);
	CreateNative("GOKZ_DB_GetDatabaseType", Native_GetDatabaseType);
	CreateNative("GOKZ_DB_IsMapSetUp", Native_IsMapSetUp);
	CreateNative("GOKZ_DB_GetCurrentMapID", Native_GetCurrentMapID);
	CreateNative("GOKZ_DB_FindMapCourse", Native_FindMapCourse);
}

public int Native_GetDatabase(Handle plugin, int numParams)
{
	if (gH_DB == null)
	{
		return view_as<int>(gH_DB);
	}
	return view_as<int>(CloneHandle(gH_DB));
}

public int Native_GetDatabaseType(Handle plugin, int numParams)
{
	return view_as<int>(g_DBType);
}

public int Native_IsMapSetUp(Handle plugin, int numParams)
{
	return view_as<int>(gB_MapSetUp);
}

public int Native_GetCurrentMapID(Handle plugin, int numParams)
{
	return gI_DBCurrentMapID;
}

public int Native_FindMapCourse(Handle plugin, int numParams)
{
	char mapSearch[65];
	GetNativeString(1, mapSearch, sizeof(mapSearch));
	DB_FindMapCourse(mapSearch, GetNativeCell(2), GetNativeFunction(3), GetNativeFunction(4), GetNativeCell(5), plugin);
	return 0;
}
