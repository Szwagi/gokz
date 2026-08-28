/*
	gokz-localranks Plugin Include
	
	Website: https://bitbucket.org/kztimerglobalteam/gokz
*/

#if defined _gokz_localranks_included_
#endinput
#endif
#define _gokz_localranks_included_



// =====[ ENUMS ]=====

enum
{
	RecordType_Nub = 0, 
	RecordType_Pro, 
	RecordType_NubAndPro, 
	RECORDTYPE_COUNT
};

enum
{
	Jumpstat_Cache_Distance = 0, 
	Jumpstat_Cache_Block, 
	Jumpstat_Cache_BlockDistance, 
	JUMPSTAT_CACHE_COUNT
};



// =====[ CONSTANTS ]=====

#define LR_JS_DISTANCE_PRECISION 10000
#define LR_JS_SYNC_PRECISION 100
#define LR_JS_PRE_PRECISION 100
#define LR_JS_MAX_PRECISION 100
#define LR_JS_AIRTIME_PRECISION 10000
#define LR_JS_MAX_JUMPS_PER_PLAYER 100

#define LR_CFG_MAP_POOL "cfg/sourcemod/gokz/gokz-localranks-mappool.cfg"
#define LR_CFG_SOUNDS "cfg/sourcemod/gokz/gokz-localranks-sounds.cfg"
#define LR_COMMAND_COOLDOWN 2.5
#define LR_MAP_TOP_CUTOFF 20
#define LR_PLAYER_TOP_CUTOFF 20
#define LR_MAX_JUMPSTATS_HISTORY 50



// =====[ FORWARDS ]=====

forward void GOKZ_LR_OnJumpstatPB(
	int client,
	int jumptype,
	int mode,
	float distance,
	int block,
	int strafes,
	float sync,
	float pre,
	float max,
	int airtime,
	bool isDistancePB,
	bool isBlockPB);



// =====[ DEPENDENCY ]=====

public SharedPlugin __pl_gokz_localranks = 
{
	name = "gokz-localranks", 
	file = "gokz-localranks.smx", 
	#if defined REQUIRE_PLUGIN
	required = 1, 
	#else
	required = 0, 
	#endif
};
