static bool gB_Poisoned = true;
static ConVar gCV_gokz_settings_enforcer;
static ConVar gCV_EnforcedCVar[ENFORCEDCVAR_COUNT];



// =====[ PLUGIN EVENTS ]=====

void OnMapStart_SettingsEnforcer()
{
	gB_Poisoned = gB_JustLateLoaded;
	gB_JustLateLoaded = false;

	CreateTimer(1.0, Timer_ConVarChecks, .flags = TIMER_FLAG_NO_MAPCHANGE | TIMER_REPEAT);
}

void CreateConVars_SettingsEnforcer()
{
	gCV_gokz_settings_enforcer = AutoExecConfig_CreateConVar("gokz_settings_enforcer", "1", "Whether GOKZ enforces convars you could use for cheating.", _, true, 0.0, true, 1.0);
	gCV_gokz_settings_enforcer.AddChangeHook(ConVarChangeHook_SettingsEnforcer);

	for (int i = 0; i < ENFORCEDCVAR_COUNT; i++)
	{
		gCV_EnforcedCVar[i] = FindConVar(gC_EnforcedCVars[i]);
		gCV_EnforcedCVar[i].FloatValue = gF_EnforcedCVarValues[i];
		gCV_EnforcedCVar[i].AddChangeHook(ConVarChangeHook_EnforcedConVar);
	}
}



// =====[ CALLBACKS ]=====

static Action Timer_ConVarChecks(Handle timer)
{
	if (gCV_gokz_settings_enforcer.BoolValue)
	{
		for (int client = 1; client <= MaxClients; client++)
		{
			if (IsClientInGame(client) && !IsFakeClient(client))
			{
				QueryClientConVar(client, "fps_max", QueryClientConVar_FpsMax, client);
				QueryClientConVar(client, "m_yaw", QueryClientConVar_Myaw, client);
			}
		}
	}
	return Plugin_Continue;
}

static void ConVarChangeHook_SettingsEnforcer(ConVar convar, const char[] oldValue, const char[] newValue)
{
	if (gCV_gokz_settings_enforcer.BoolValue)
	{
		for (int i = 0; i < ENFORCEDCVAR_COUNT; i++)
		{
			gCV_EnforcedCVar[i].FloatValue = gF_EnforcedCVarValues[i];
		}
	}
	else
	{
		gB_Poisoned = true;
	}
}

static void ConVarChangeHook_EnforcedConVar(ConVar convar, const char[] oldValue, const char[] newValue)
{
	if (gCV_gokz_settings_enforcer.BoolValue)
	{
		for (int i = 0; i < ENFORCEDCVAR_COUNT; i++)
		{
			if (convar == gCV_EnforcedCVar[i])
			{
				gCV_EnforcedCVar[i].FloatValue = gF_EnforcedCVarValues[i];
				return;
			}
		}
	}
}

static void QueryClientConVar_FpsMax(QueryCookie cookie, int client, ConVarQueryResult result, const char[] cvarName, const char[] cvarValue, any value)
{
	if (IsClientInGame(client) && !IsFakeClient(client))
	{
		int fpsMax = StringToInt(cvarValue);
		if (fpsMax != 0 && fpsMax < AC_FPS_MAX_MIN_VALUE)
		{
			KickClient(client, "%T", "Kick Player fps_max", client, AC_FPS_MAX_MIN_VALUE);
		}
	}
}

static void QueryClientConVar_Myaw(QueryCookie cookie, int client, ConVarQueryResult result, const char[] cvarName, const char[] cvarValue, any value)
{
	if (IsClientInGame(client) && !IsFakeClient(client) && StringToFloat(cvarValue) > AC_MYAW_MAX_VALUE)
	{
		KickClient(client, "%T", "Kick Player m_yaw", client, AC_MYAW_MAX_VALUE);
	}
}
