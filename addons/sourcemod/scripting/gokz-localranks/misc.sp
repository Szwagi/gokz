/*
	Miscellaneous functions.
*/



// =====[ ANNOUNCEMENTS ]=====

void PrecacheAnnouncementSounds()
{
	if (!LoadSounds())
	{
		SetFailState("Failed to load file: \"%s\".", LR_CFG_SOUNDS);
	}
}

static bool LoadSounds()
{
	KeyValues kv = new KeyValues("sounds");
	if (!kv.ImportFromFile(LR_CFG_SOUNDS))
	{
		return false;
	}

	char downloadPath[256];

	kv.GetString("beatrecord", gC_BeatRecordSound, sizeof(gC_BeatRecordSound));
	FormatEx(downloadPath, sizeof(downloadPath), "sound/%s", gC_BeatRecordSound);
	AddFileToDownloadsTable(downloadPath);
	PrecacheSound(gC_BeatRecordSound, true);

	delete kv;
	return true;
}

static void PlayBeatRecordSound()
{
	GOKZ_EmitSoundToAll(gC_BeatRecordSound, _, "Server Record");
}
