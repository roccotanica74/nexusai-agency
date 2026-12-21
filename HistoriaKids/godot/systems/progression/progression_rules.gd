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

const XP_PER_LEVEL := 500


static func points_for(tipo: String) -> int:
	return int(POINTS.get(tipo, 0))


static func level_for_xp(xp_totale: int) -> int:
	if xp_totale <= 0:
		return 1
	return 1 + int(floor(float(xp_totale) / float(XP_PER_LEVEL)))


static func xp_for_next_level(xp_totale: int) -> int:
	return level_for_xp(xp_totale) * XP_PER_LEVEL
