/*
	gokz-ranks Plugin Include
	
	Website: https://bitbucket.org/kztimerglobalteam/gokz
*/

#if defined _gokz_ranks_included_
#endinput
#endif
#define _gokz_ranks_included_



// =====[ TYPES ]=====

methodmap CategoryList
{
	public void AddCategory(const char[] category, const char[] display)
	{
		char buffer[64];
		Menu menu = view_as<Menu>(this);
		int count = menu.ItemCount;
		for (int i = 0; i < count; i++)
		{
			menu.GetItem(i, buffer, sizeof(buffer));
			if (strcmp(category, buffer) < 0)
			{
				menu.InsertItem(i, category, display);
				return;
			}
		}
		menu.AddItem(category, display);
	}
}



// =====[ FORWARDS ]=====

forward void GOKZ_RK_PrintWRTimes(int client, const char[] mapName, int course, int mode);

forward void GOKZ_RK_PrintPBTimes(int client, int steamAccountID, const char[] mapName, int course, int mode);

forward void GOKZ_RK_PrintAverageTimes(int client, const char[] mapName, int course, int mode);

forward void GOKZ_RK_PrintPBJumpstats(int client, int steamAccountID, int jumpType, int mode);

forward void GOKZ_RK_GetMapTopCategories(CategoryList categories, int client, const char[] mapName, int course, int mode);

forward void GOKZ_RK_OpenMapTopResultsMenu(const char[] category, int client, const char[] mapName, int course, int mode);

forward void GOKZ_RK_GetJumpTopCategories(CategoryList categories, int client, int mode, int jumpType);

forward void GOKZ_RK_OpenJumpTopResultsMenu(const char[] category, int client, int mode, int jumpType);

forward void GOKZ_RK_GetPlayerTopCategories(CategoryList categories, int client, int mode);

forward void GOKZ_RK_OpenPlayerTopResultsMenu(const char[] category, int client, int mode);

forward void GOKZ_RK_GetRecentRecordsCategories(CategoryList categories, int client, int mode);

forward void GOKZ_RK_OpenRecentRecordsResultsMenu(const char[] category, int client, int mode);

forward void GOKZ_RK_GetJumpStatsCategories(CategoryList categories, int client, int mode);

forward void GOKZ_RK_OpenJumpStatsResultsMenu(const char[] category, int client, int steamAccountID, const char[] alias, int mode);



// =====[ NATIVES ]=====

native void GOKZ_RK_OpenPreviousMapTopMenu(int client);

native void GOKZ_RK_OpenPreviousJumpTopMenu(int client);

native void GOKZ_RK_OpenPreviousPlayerTopMenu(int client);

native void GOKZ_RK_OpenPreviousRecentRecordsMenu(int client);

native void GOKZ_RK_OpenPreviousJumpStatsMenu(int client);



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

#if !defined REQUIRE_PLUGIN
public void __pl_gokz_ranks_SetNTVOptional()
{
	MarkNativeAsOptional("GOKZ_RK_OpenPreviousMapTopMenu");
	MarkNativeAsOptional("GOKZ_RK_OpenPreviousJumpTopMenu");
	MarkNativeAsOptional("GOKZ_RK_OpenPreviousPlayerTopMenu");
	MarkNativeAsOptional("GOKZ_RK_OpenPreviousRecentRecordsMenu");
	MarkNativeAsOptional("GOKZ_RK_OpenPreviousJumpStatsMenu");
}
#endif
