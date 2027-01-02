extends GutTest

## Test del client online e della configurazione pubblica Lovable Cloud.


func test_configurazione_pubblica() -> void:
	assert_true(OnlineConfig.SUPABASE_URL.begins_with("https://"), "URL Supabase non HTTPS")
	assert_gt(OnlineConfig.SUPABASE_PUBLISHABLE_KEY.length(), 20, "chiave publishable mancante")
	assert_true(OnlineConfig.COINS_URL.begins_with("https://"), "URL acquisto monete non HTTPS")


func test_autoload_online_pronto() -> void:
	var online := get_node_or_null("/root/Online")
	assert_not_null(online, "autoload Online mancante")
	if online == null:
		return
	for metodo in [
		"login",
		"register",
		"logout",
		"fetch_account",
		"fetch_leaderboards",
		"fetch_own_properties",
		"fetch_world_properties",
		"track_property_visit",
		"maybe_submit_score",
		"maybe_submit_progress",
		"fetch_account",
	]:
		assert_true(online.has_method(metodo), "metodo Online mancante: " + metodo)
	assert_true(online.has_signal("properties_updated"), "segnale properties_updated mancante")
	assert_true(online.has_signal("wallet_changed"), "segnale wallet_changed mancante")
	assert_true(online.has_signal("progress_updated"), "segnale progress_updated mancante")
	assert_true(GameState.has_method("get_progress_online"), "GameState.get_progress_online mancante")
