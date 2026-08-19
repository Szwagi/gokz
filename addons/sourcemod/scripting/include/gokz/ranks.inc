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

forward void GOKZ_RK_PrintPBJumpstats(int client, int steamAccountID, int jumpType, int mode);

methodmap LeaderboardList
{
	public void AddLeaderboard(const char[] info, const char[] display)
	{
		char buffer[64];
		Menu menu = view_as<Menu>(this);
		int count = menu.ItemCount;
		for (int i = 0; i < count; i++)
		{
			menu.GetItem(i, buffer, sizeof(buffer));
			if (strcmp(info, buffer) < 0)
			{
				menu.InsertItem(i, info, display);
				return;
			}
		}
		menu.AddItem(info, display);
	}
}

forward void GOKZ_RK_GetMapTopLeaderboards(LeaderboardList lists, int client, const char[] mapName, int course, int mode);

forward void GOKZ_RK_OpenMapTopLeaderboardMenu(const char[] info, int client, const char[] mapName, int course, int mode);

forward void GOKZ_RK_GetPlayerTopLeaderboards(LeaderboardList lists, int client, int mode);

forward void GOKZ_RK_OpenPlayerTopLeaderboardMenu(const char[] info, int client, int mode);

forward void GOKZ_RK_GetRecentRecordsCategories(LeaderboardList lists, int client, int mode);

forward void GOKZ_RK_OpenRecentRecordsMenu(const char[] info, int client, int mode);

native void GOKZ_RK_OpenPreviousMapTopMenu(int client);

native void GOKZ_RK_OpenPreviousPlayerTopMenu(int client);

native void GOKZ_RK_OpenPreviousRecentRecordsMenu(int client);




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
