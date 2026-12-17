extends RefCounted

# Sorteio controlado de padrões de ataque: pesos por situação e nunca o mesmo
# padrão três vezes seguidas, para o inimigo não ficar previsível nem injusto.
const REPEAT_LIMIT := 2

var rng := RandomNumberGenerator.new()
var history: Array[String] = []

func reset(seed_value := -1) -> void:
	history.clear()
	if seed_value >= 0:
		rng.seed = seed_value
	else:
		rng.randomize()

func choose(weights: Dictionary) -> String:
	var options := weights.duplicate()
	if history.size() >= REPEAT_LIMIT:
		var last: String = history[-1]
		var repeated := true
		for i in REPEAT_LIMIT:
			repeated = repeated and history[-1-i] == last
		if repeated and options.size() > 1:
			options.erase(last)
	var total := 0.0
	for key in options:
		total += maxf(0,options[key])
	var roll := rng.randf()*total
	var pick: String = options.keys()[0]
	for key in options:
		roll -= maxf(0,options[key])
		if roll < 0:
			pick = key
			break
	remember(pick)
	return pick

func remember(pick: String) -> void:
	history.append(pick)
	if history.size() > 6:
		history.pop_front()

func chance(probability: float) -> bool:
	return rng.randf() < probability
