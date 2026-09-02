/*
	Most commonly referred to in the KZ community as timer tech.
	Lets players press 'virtual' start and end buttons without looking.
*/



static const int virtualButtonIndicatorColor[VIRTUALBUTTONKIND_COUNT][4] =
{
	{0, 255, 0, 255},
	{255, 0, 0, 255},
};

static int beamSprite;
static int haloSprite;
static bool virtualButtonsLocked[MAXPLAYERS + 1];
static bool prevTimerStarted[MAXPLAYERS + 1];
static bool prevTimerFalseEnded[MAXPLAYERS + 1];
static int lastTeleportTick[MAXPLAYERS + 1];
static float lastUsePressTime[MAXPLAYERS + 1];
static bool lastUseValid[MAXPLAYERS + 1];
static int numVirtualButtons[MAXPLAYERS + 1];
static VirtualButton virtualButtons[MAXPLAYERS + 1][GOKZ_MAX_VIRTUAL_BUTTONS];



// =====[ PUBLIC ]=====

// This being here is weird but lets avoid an extra copy...
int Native_GetVirtualButton(Handle plugin, int numParams)
{
	int client = GetNativeCell(1);
	int index = GetNativeCell(2);
	if (index >= numVirtualButtons[client])
	{
		return 0;
	}
	SetNativeArray(3, virtualButtons[client][index], sizeof(VirtualButton));
	return 1;
}

bool ToggleVirtualButtonsLock(int client)
{
	virtualButtonsLocked[client] = !virtualButtonsLocked[client];
	return virtualButtonsLocked[client];
}

void SetVirtualButton(int client, VirtualButtonKind kind, int course, const float[] origin)
{
	if (!GOKZ_IsValidCourse(course)
		|| (kind != VirtualButtonKind_Start && kind != VirtualButtonKind_End))
	{
		return;
	}

	int idx = 0;
	for (; idx < numVirtualButtons[client]; idx++)
	{
		if (virtualButtons[client][idx].kind == kind && virtualButtons[client][idx].course == course)
		{
			virtualButtons[client][idx].origin[0] = origin[0];
			virtualButtons[client][idx].origin[1] = origin[1];
			virtualButtons[client][idx].origin[2] = origin[2];
			return;
		}
	}

	virtualButtons[client][idx].kind = kind;
	virtualButtons[client][idx].course = course;
	virtualButtons[client][idx].origin[0] = origin[0];
	virtualButtons[client][idx].origin[1] = origin[1];
	virtualButtons[client][idx].origin[2] = origin[2];
	numVirtualButtons[client]++;
}

bool IsInsideVirtualStart(int client, int course)
{
	float origin[3];
	Movement_GetOrigin(client, origin);

	int mode = GOKZ_GetCoreOption(client, Option_Mode);
	float range = gF_ModeVirtualButtonRanges[mode];
	for (int i = 0; i < numVirtualButtons[client]; i++)
	{
		if (virtualButtons[client][i].kind == VirtualButtonKind_Start && virtualButtons[client][i].course == course)
		{
			float dX = origin[0] - virtualButtons[client][i].origin[0];
			float dY = origin[1] - virtualButtons[client][i].origin[1];
			float dZ = origin[2] - virtualButtons[client][i].origin[2];
			float distSquared = dX*dX + dY*dY + dZ*dZ;
			return distSquared <= range*range
				&& CanReachButton(client, virtualButtons[client][i].origin);
		}
	}
	return false;
}



// =====[ EVENTS ]=====

void OnMapStart_VirtualButtons()
{
	beamSprite = PrecacheModel("materials/sprites/laserbeam.vmt");
	haloSprite = PrecacheModel("materials/sprites/glow01.vmt");
}

void OnClientConnected_VirtualButtons(int client)
{
	virtualButtonsLocked[client] = false;
	prevTimerStarted[client] = false;
	prevTimerFalseEnded[client] = false;
	lastTeleportTick[client] = 0;
	lastUsePressTime[client] = 0.0;
	lastUseValid[client] = false;
	numVirtualButtons[client] = 0;
}

void OnStartButtonPress_VirtualButtons(int client, int course)
{
	if (!virtualButtonsLocked[client]
		&& lastTeleportTick[client] + GOKZ_TIMER_START_NO_TELEPORT_TICKS < GetGameTickCount())
	{
		float origin[3];
		Movement_GetOrigin(client, origin);
		SetVirtualButton(client, VirtualButtonKind_Start, course, origin);
	}
}

void OnEndButtonPress_VirtualButtons(int client, int course)
{
	// Prevent setting end virtual button to where it would usually be unreachable
	if (IsPlayerStuck(client))
	{
		return;
	}
	
	if (!virtualButtonsLocked[client]
		&& lastTeleportTick[client] + GOKZ_TIMER_START_NO_TELEPORT_TICKS < GetGameTickCount())
	{
		float origin[3];
		Movement_GetOrigin(client, origin);
		SetVirtualButton(client, VirtualButtonKind_End, course, origin);
	}
}

void OnPlayerRunCmdPost_VirtualButtons(int client, int buttons, int cmdnum)
{
	CheckForAndHandleUsage(client, buttons);
	UpdateIndicators(client, cmdnum);
}

void OnCountedTeleport_VirtualButtons(int client)
{
	lastUseValid[client] = false;
}

void OnTeleport_DelayVirtualButtons(int client)
{
	lastTeleportTick[client] = GetGameTickCount();
}



// =====[ PRIVATE ]=====

static void CheckForAndHandleUsage(int client, int buttons)
{
	if (buttons & IN_USE && !(gI_OldButtons[client] & IN_USE))
	{
		lastUsePressTime[client] = GetGameTime();
		lastUseValid[client] = true;
	}
	
	bool useCheck = PassesUseCheck(client);
	bool startIsZone = GOKZ_GetCoreOption(client, Option_TimerButtonZoneType) == TimerButtonZoneType_BothZones;
	bool endIsZone = GOKZ_GetCoreOption(client, Option_TimerButtonZoneType) != TimerButtonZoneType_BothButtons;

	bool timerStarted = false;
	bool timerEnded = false;
	bool timerFalseEnded = false;

	if (useCheck || startIsZone || endIsZone)
	{
		float origin[3];
		Movement_GetOrigin(client, origin);

		int mode = GOKZ_GetCoreOption(client, Option_Mode);
		float range = gF_ModeVirtualButtonRanges[mode];

		for (int i = 0; i < numVirtualButtons[client]; i++)
		{
			float dX = origin[0] - virtualButtons[client][i].origin[0];
			float dY = origin[1] - virtualButtons[client][i].origin[1];
			float dZ = origin[2] - virtualButtons[client][i].origin[2];
			float distSquared = dX*dX + dY*dY + dZ*dZ;
			if (distSquared <= range*range
				&& CanReachButton(client, virtualButtons[client][i].origin))
			{
				if (virtualButtons[client][i].kind == VirtualButtonKind_Start)
				{
					if ((useCheck || startIsZone)
						&& TimerStart(client, virtualButtons[client][i].course, .playSound = false))
					{
						timerStarted = true;
						OnVirtualStartButtonPress_Teleports(client);
					}
				}
				else if (virtualButtons[client][i].kind == VirtualButtonKind_End)
				{
					if (useCheck || endIsZone)
					{
						timerEnded = TimerEnd(client, virtualButtons[client][i].course, .playSound = false);
						timerFalseEnded = !timerEnded;

						if (timerEnded)
						{
							lastUseValid[client] = false;
							PlayTimerEndSound(client);
						}
					}
				}
			}
		}
	}

	// Honestly everything about the timer sounds is and always was a disaster.
	// They would be simpler if timer start/end was run *once* as the player leaves the virtual button.
	// It's a bit late to change it now because it would offset the timer by 1 tick.
	// This change would also let players recover a run if they accidentally restarted with TimerButtonZoneType_EndZone/TimerButtonZoneType_BothZones.
	if (!timerStarted && prevTimerStarted[client])
	{
		PlayTimerStartSound(client);
	}
	if (timerFalseEnded && !prevTimerFalseEnded[client])
	{
		// Internally this will not play if the timer recently ended.
		PlayTimerFalseEndSound(client);
	}
	prevTimerStarted[client] = timerStarted;
	prevTimerFalseEnded[client] = timerFalseEnded;
}

static bool PassesUseCheck(int client)
{
	if (GetGameTime() - lastUsePressTime[client] < GOKZ_VIRTUAL_BUTTON_USE_DETECTION_TIME + EPSILON
		&& lastUseValid[client])
	{
		return true;
	}
	
	return false;
}

static bool CanReachButton(int client, const float buttonOrigin[3])
{
	float origin[3];
	Movement_GetOrigin(client, origin);
	Handle trace = TR_TraceRayFilterEx(origin, buttonOrigin, MASK_PLAYERSOLID, RayType_EndPoint, TraceEntityFilterPlayers);
	bool didHit = TR_DidHit(trace);
	delete trace;
	return !didHit;
}



// ===== [ INDICATOR ] =====

static void UpdateIndicators(int client, int cmdnum)
{
	if (cmdnum % 128 != 0 || !IsPlayerAlive(client)
		 || GOKZ_GetCoreOption(client, Option_VirtualButtonIndicators) == VirtualButtonIndicators_Disabled)
	{
		return;
	}

	float origin[3];
	Movement_GetOrigin(client, origin);
	
	int closest[2];
	float closestDistSquared[2];
	closest[0] = -1;
	closest[1] = -1;
	closestDistSquared[0] = 2048.0*2048.0;
	closestDistSquared[1] = 2048.0*2048.0;

	for (int i = 0; i < numVirtualButtons[client]; i++)
	{
		float dX = origin[0] - virtualButtons[client][i].origin[0];
		float dY = origin[1] - virtualButtons[client][i].origin[1];
		float dZ = origin[2] - virtualButtons[client][i].origin[2];
		float distSquared = dX*dX + dY*dY + dZ*dZ;

		if (distSquared < closestDistSquared[0])
		{
			closest[1] = closest[0];
			closestDistSquared[1] = closestDistSquared[0];
			closest[0] = i;
			closestDistSquared[0] = distSquared;
		}
		else if (distSquared < closestDistSquared[1])
		{
			closest[1] = i;
			closestDistSquared[1] = distSquared;
		}
	}
	
	if (closest[0] != -1)
	{
		DrawIndicator(client, virtualButtons[client][closest[0]]);
	}

	if (closest[1] != -1)
	{
		DrawIndicator(client, virtualButtons[client][closest[1]]);
	}
}

static void DrawIndicator(int client, const VirtualButton vb)
{
	float radius = gF_ModeVirtualButtonRanges[GOKZ_GetCoreOption(client, Option_Mode)];
	if (radius <= EPSILON) // Don't draw circle of radius 0
	{
		return;
	}
	
	float x, y, start[3], end[3];
	
	// Create the start position for the first part of the beam
	start[0] = vb.origin[0] + radius;
	start[1] = vb.origin[1];
	start[2] = vb.origin[2];
	
	for (int i = 1; i <= 31; i++) // Circle is broken into 31 segments
	{
		float angle = 2 * PI / 31 * i;
		x = radius * Cosine(angle);
		y = radius * Sine(angle);
		
		end[0] = vb.origin[0] + x;
		end[1] = vb.origin[1] + y;
		end[2] = vb.origin[2];
		
		TE_SetupBeamPoints(start, end, beamSprite, haloSprite, 0, 0, 0.97, 0.2, 0.2, 0, 0.0, virtualButtonIndicatorColor[vb.kind], 0);
		TE_SendToClient(client);
		
		start[0] = end[0];
		start[1] = end[1];
		start[2] = end[2];
	}
}
