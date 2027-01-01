class_name Progress
## Progreso del jugador. Es estático para sobrevivir al cambio de escena.

const MIN_DNA := 4
const XP_PER_DNA := 100.0
const SECONDS_PER_AGE := 100.0
const BONUS_PER_AGE := 0.25
const MAX_BONUS_AGE := 8  # tope para que esconderse a envejecer no rinda sin fin
const DEATH_PENALTY := 0.25  # fracción del costo de la criatura

# Sandbox: sin límite de ADN, sin hambre ni progreso. true = partir activado
static var sandbox := false
static var dna: int = MIN_DNA
static var xp := 0.0
static var age_seconds := 0.0
# Proporción de vida y energía, para que evolucionar no las rellene
static var hp_ratio := 1.0
static var energy_ratio := 1.0


static func age() -> int:
	return int(age_seconds / SECONDS_PER_AGE)


static func add_xp(amount: float) -> void:
	if sandbox:
		return
	xp += maxf(amount, 0.0)
	while xp >= XP_PER_DNA:
		xp -= XP_PER_DNA
		dna += floori(1.0 + BONUS_PER_AGE * mini(age(), MAX_BONUS_AGE))


static func die(creature_cost: int) -> void:
	if sandbox:
		return
	dna = maxi(dna - floori(creature_cost * DEATH_PENALTY), MIN_DNA)
	xp = 0.0
	age_seconds = 0.0
	hp_ratio = 1.0
	energy_ratio = 1.0
