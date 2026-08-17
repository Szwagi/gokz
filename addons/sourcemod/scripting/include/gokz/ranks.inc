/*
	gokz-ranks Plugin Include
	
	Website: https://bitbucket.org/kztimerglobalteam/gokz
*/

#if defined _gokz_ranks_included_
#endinput
#endif
#define _gokz_ranks_included_

forward void GOKZ_RK_PrintWRTimes(int client, const char[] mapName, int course, int mode);

forward void GOKZ_RK_PrintPBTimes(int client, int steamAccountID, const char[] mapName, int course, int mode);

forward void GOKZ_RK_PrintAverageTimes(int client, const char[] mapName, int course, int mode);



// =====[ DEPENDENCY ]=====

public SharedPlugin __pl_gokz_ranks = 
{
	name = "gokz-ranks", 
	file = "gokz-ranks.smx", 
	#if defined REQUIRE_PLUGIN
	required = 1, 
	#else
	required = 0, 
	#endif
};
