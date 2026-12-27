class_name ProgressionRules
extends RefCounted

## Punteggi configurabili centralmente per la progressione locale.
## I futuri punteggi online verificati dal server resteranno separati da questi.

const POINTS := {
	"monumento": 100,
	"reperto": 50,
	"scoperta": 50,
	"enigma": 200,
	"secondaria": 250,
	"principale": 500,
	"capitolo": 1000,
}

## Unico sistema di punteggio: Monete del Tempo.
## I valori sono configurabili qui e vengono usati da GameState/Quests.
const COINS := {
	"missione_facile": 150,
	"missione_facile_bonus": 50,
	"missione_media": 300,
	"missione_media_bonus": 100,
	"missione_principale": 600,
	"missione_principale_bonus": 150,
	"reperto": 100,
	"luogo": 30,
	"incontro_animale": 15,
	"scheda": 10,
	"minigioco": 40,
	"fuoco": 10,
	"fonte": 10,
	"panorama": 20,
	"incontro_npc": 10,
	"badge_speciale": 100,
	"area_100": 300,
	"corona": 1000,
}

const XP_PER_LEVEL := 500


static func coins_for(tipo: String) -> int:
	return int(COINS.get(tipo, 0))


static func points_for(tipo: String) -> int:
	return int(POINTS.get(tipo, 0))


static func level_for_xp(xp_totale: int) -> int:
	if xp_totale <= 0:
		return 1
	return 1 + int(floor(float(xp_totale) / float(XP_PER_LEVEL)))


static func xp_for_next_level(xp_totale: int) -> int:
	return level_for_xp(xp_totale) * XP_PER_LEVEL
