class_name JamSim
extends RefCounted



const WEEKDAYS:= ["Fri", "Sat", "Sun", "Mon", "Tue"]
const START_HOUR_OF_DAY:= 18
const MAX_ENTRY_PROGRESS_LOG:= 60
const CRASH_BUG_LIMIT:= 12
const FINAL_STRETCH_HOURS:= 8.0
const STREAK_MULTS:= [1.0, 1.0, 1.15, 1.3, 1.5]
const FRESH_BUG_CHANCE:= 0.65
const HALL_OF_FAME_REVIEW:= 32
const BUDDY_START_MORALE:= 70.0
const BUDDY_GRUMPY:= 30.0
const BASH_MAX:= 2
const NEWS_CAP:= 3

const CRITIC_QUOTES:= {
	"cat": ["I fell asleep. On the keyboard. On purpose.", "It has moments. Mostly naps.", 
		"Fun! I only knocked it off the table twice.", "Purr-fection. I'd chase this cursor all night."], 
	"robot": ["FATAL ERROR. I have seen things.", "Several exceptions. Some were even caught.", 
		"Mostly stable. My fans only spun up once.", "Zero crashes detected. Beep of approval."], 
	"wizard": ["The theme? I cast Detect Theme. Nothing.", "A hint of the theme, like a distant spell.", 
		"The theme shines through. Nicely enchanted.", "A true conjuration of the theme. Sparkling!"], 
	"punk": ["Who? Never heard of it.", "Small scene, but it has a vibe.", 
		"Chat was buzzing. I respect the hustle.", "The hype is REAL. Absolute banger!"], 
}
const CRITICS:= [
	{"id": "cat", "name": "Whiskers", "role": "Fun", "portrait": "critic_cat"}, 
	{"id": "robot", "name": "Byte", "role": "Stability", "portrait": "critic_robot"}, 
	{"id": "wizard", "name": "Merlin", "role": "Theme & Polish", "portrait": "critic_wizard"}, 
	{"id": "punk", "name": "Riot", "role": "Hype & Scope", "portrait": "critic_punk"}, 
]

var rng:= RandomNumberGenerator.new()
var seed_value:= 0
var jam_hours:= 48.0
var hours:= 0.0
var energy:= 100.0
var max_energy:= 100.0
var hype:= 0
var theme_id:= ""
var archetype_id:= "generalist"
var backlog: Array = []
var focus_id:= ""
var tools: Array = []
var flow:= 0
var jitter:= 0
var coffees:= 0
var bug_rate:= 1.0
var event_chance:= 0.3
var pending: Array = []
var pitch_marks: Array = [8.0, 16.0, 24.0, 32.0]
var tool_marks: Array = [10.0, 22.0, 34.0]
var events_seen: Array = []
var last_event_hour:= 0.0
var final_stretch_announced:= false
var shipped:= false
var result: Dictionary = {}
var log_lines: Array = []

var streak:= 0
var streak_feature:= ""
var best_streak:= 0

var fresh_bugs: Array = []

var rules_tier:= 0
var rules: Array = []

var buddy_id:= ""
var buddy_morale:= 0.0
var buddy_quit:= false
var buddy_quit_clock:= ""
var buddy_offered:= false
var buddy_mark:= 6.0
var buddy_acc:= 0.0
var buddy_grumpy:= false

var bash: Dictionary = {}

var posts:= 0
var news_features:= 0
var news_progress:= 0.0

var rivals: Array = []
var stats:= {"bugs_written": 0, "bugs_fixed": 0, "actions": 0, "features_done": 0, "passouts": 0, "playtests": 0, 
	"squashed": 0, "best_streak": 0, "bashed": 0, "posts": 0}


func setup(new_seed: int, archetype: String = "generalist", options: Dictionary = {}) -> void :
	seed_value = new_seed
	rng.seed = new_seed
	archetype_id = archetype if DevContent.ARCHETYPES.has(archetype) else "generalist"
	jam_hours = float(options.get("jam_hours", 48.0))
	rules_tier = clampi(int(options.get("rules", 0)), 0, DevContent.RULES.size())
	rules = DevContent.rules_for_tier(rules_tier)
	if has_rule("short_jam"):
		jam_hours = minf(jam_hours, 24.0)
	max_energy = float(options.get("start_energy", 100.0))
	energy = max_energy
	bug_rate = float(options.get("bug_rate", 1.0))
	event_chance = float(options.get("event_chance", 0.3))
	var scale:= jam_hours / 48.0
	pitch_marks = [8.0 * scale, 16.0 * scale, 24.0 * scale, 32.0 * scale]
	tool_marks = [10.0 * scale, 22.0 * scale, 34.0 * scale]
	buddy_mark = 6.0 * scale
	var theme_ids: Array = DevContent.THEMES.keys()
	theme_id = str(theme_ids[rng.randi_range(0, theme_ids.size() - 1)])
	if options.has("theme") and DevContent.THEMES.has(str(options.theme)):
		theme_id = str(options.theme)
	hours = 0.0
	hype = 0
	backlog = []
	tools = []
	pending = []
	events_seen = []
	flow = 0
	jitter = 0
	coffees = 0
	shipped = false
	result = {}
	log_lines = []
	last_event_hour = 0.0
	final_stretch_announced = false
	streak = 0
	streak_feature = ""
	best_streak = 0
	fresh_bugs = []
	buddy_id = ""
	buddy_morale = 0.0
	buddy_quit = false
	buddy_quit_clock = ""
	buddy_offered = bool(options.get("no_buddy", false))
	buddy_acc = 0.0
	buddy_grumpy = false
	bash = {}
	posts = 0
	news_features = 0
	news_progress = 0.0
	for key: String in stats.keys():
		stats[key] = 0
	_seed_rivals()
	_add_feature("player", 0.0)
	focus_id = "player"
	_log(msg("sim.log.jam_begins", {"theme": "@theme:" + theme_id}), "info")
	_queue_pitch(true)




func theme_name() -> String:
	return Loc.theme_name(theme_id)


func theme_tags() -> Array:
	return DevContent.THEMES.get(theme_id, {}).get("tags", [])


func matches_theme(feature_id: String) -> bool:
	for tag: String in DevContent.feature(feature_id).get("tags", []):
		if tag in theme_tags():
			return true
	return false


func get_entry(feature_id: String) -> Dictionary:
	for entry: Dictionary in backlog:
		if str(entry.id) == feature_id:
			return entry
	return {}


func has_feature(feature_id: String) -> bool:
	return not get_entry(feature_id).is_empty()


func is_complete(feature_id: String) -> bool:
	var entry:= get_entry(feature_id)
	return not entry.is_empty() and bool(entry.complete)


func complete_ids() -> Array:
	var ids: Array = []
	for entry: Dictionary in backlog:
		if bool(entry.complete):
			ids.append(str(entry.id))
	return ids


func complete_count() -> int:
	return complete_ids().size()


func known_bugs() -> int:
	var total:= 0
	for entry: Dictionary in backlog:
		total += int(entry.known)
	return total


func hidden_bugs() -> int:
	var total:= 0
	for entry: Dictionary in backlog:
		total += int(entry.hidden)
	return total


func hours_left() -> float:
	return maxf(0.0, jam_hours - hours)


func in_final_stretch() -> bool:
	return hours >= jam_hours - FINAL_STRETCH_HOURS


func has_tool(tool_id: String) -> bool:
	return tool_id in tools


func has_rule(rule_id: String) -> bool:
	return rule_id in rules


func rules_mult() -> float:
	return DevContent.rules_mult(rules_tier)


func has_buddy() -> bool:
	return buddy_id != "" and not buddy_quit


func buddy_efficiency() -> float:
	return 1.0 if buddy_morale >= BUDDY_GRUMPY else 0.5


func is_bashing() -> bool:
	return bool(bash.get("active", false))


func bash_left() -> int:
	return maxi(0, int(bash.get("count", 0)) - int(bash.get("hits", 0))) if is_bashing() else 0


func news_value() -> int:
	return mini(NEWS_CAP, news_features + int(floor(news_progress / 6.0)))


func viewers() -> int:
	return 8 + 9 * hype + 6 * posts



func rival_live(row: Dictionary) -> int:
	var x:= clampf(hours / maxf(1.0, jam_hours), 0.0, 1.0)
	return int(round(float(row.final) * (x * x * (3.0 - 2.0 * x))))


func is_busy() -> bool:
	return shipped or not pending.is_empty()


func current_pending() -> Dictionary:
	return {} if pending.is_empty() else pending[0]


func clock_label() -> String:
	var total:= START_HOUR_OF_DAY + int(floor(hours))
	var day:= int(total / 24.0)
	var hour:= total % 24
	var minutes:= int(round((hours - floor(hours)) * 60.0)) % 60
	return "%s %02d:%02d" % [WEEKDAYS[clampi(day, 0, WEEKDAYS.size() - 1)], hour, minutes]


func hour_of_day() -> float:
	return fmod(float(START_HOUR_OF_DAY) + hours, 24.0)


static func streak_mult_for(value: int) -> float:
	return float(STREAK_MULTS[clampi(value, 0, STREAK_MULTS.size() - 1)])



func next_streak() -> int:
	return streak + 1 if streak > 0 and streak_feature == focus_id else 1


func tag_counts() -> Dictionary:
	var counts:= {}
	for feature_id: String in complete_ids():
		for tag: String in DevContent.feature(feature_id).get("tags", []):
			counts[tag] = int(counts.get(tag, 0)) + 1
	return counts


static func synergy_for_count(count: int) -> float:
	if count >= 3:
		return 1.3
	if count == 2:
		return 1.15
	return 1.0


func synergy_mult(feature_id: String, counts: Dictionary = {}) -> float:
	if counts.is_empty():
		counts = tag_counts()
	var best:= 0
	for tag: String in DevContent.feature(feature_id).get("tags", []):
		best = maxi(best, int(counts.get(tag, 0)))
	return synergy_for_count(best)



func active_synergies() -> Array:
	var counts:= tag_counts()
	var rows: Array = []
	for tag: String in DevContent.TAGS:
		if int(counts.get(tag, 0)) >= 2:
			rows.append({"tag": tag, "count": int(counts[tag]), "mult": synergy_for_count(int(counts[tag]))})
	rows.sort_custom( func(a: Dictionary, b: Dictionary) -> bool: return int(a.count) > int(b.count))
	return rows



func synergy_preview(feature_id: String) -> Dictionary:
	var counts:= tag_counts()
	var best_tag:= ""
	var best:= 0
	for tag: String in DevContent.feature(feature_id).get("tags", []):
		if int(counts.get(tag, 0)) > best:
			best = int(counts.get(tag, 0))
			best_tag = tag
	return {"tag": best_tag, "have": best}



func fresh_bug_window() -> float:
	return 1.2 + 1.3 * clampf(energy / maxf(1.0, max_energy), 0.0, 1.0)


func squash_fresh(index: int) -> bool:
	if index < 0 or index >= fresh_bugs.size():
		return false
	var bug: Dictionary = fresh_bugs[index]
	if not bool(bug.alive):
		return false
	bug.alive = false
	var entry:= get_entry(str(bug.feature))
	if entry.is_empty() or int(entry.hidden) <= 0:
		return false
	entry.hidden = int(entry.hidden) - 1
	stats.bugs_fixed = int(stats.bugs_fixed) + 1
	stats.squashed = int(stats.squashed) + 1
	_log(msg("sim.log.squashed_fresh", {"feature": "@feature:" + str(bug.feature)}), "good")
	return true


func alive_fresh_count() -> int:
	var total:= 0
	for bug: Dictionary in fresh_bugs:
		if bool(bug.alive):
			total += 1
	return total


func mood() -> String:
	if shipped:
		return "celebrate" if str(result.get("outcome", "")) == "shipped" else "stressed"
	if energy < 25.0:
		return "exhausted"
	if known_bugs() >= 5 or hours_left() <= 4.0:
		return "stressed"
	if flow > 0 or streak >= 3:
		return "happy"
	return "focused"


func action_hours(action_id: String) -> float:
	var hours_cost:= float(DevContent.ACTIONS.get(action_id, {}).get("hours", 0.0))
	if action_id == "polish" and archetype_id == "artist":
		hours_cost = 1.0
	return hours_cost


func action_energy(action_id: String) -> float:
	var delta:= float(DevContent.ACTIONS.get(action_id, {}).get("energy", 0.0))
	if action_id in ["code", "debug"] and has_tool("monitor"):
		delta += 4.0
	if action_id == "coffee":
		delta = _coffee_gain()
	if action_id == "sleep":
		delta = max_energy
	return delta


func code_gain_preview() -> float:
	var gain:= 2.0
	if archetype_id == "hacker":
		gain += 1.0
	if has_tool("headphones") and energy >= 50.0:
		gain += 1.0
	if flow > 0:
		gain *= 2.0
	if has_rule("tiny_laptop"):
		gain *= 0.9
	gain *= streak_mult_for(next_streak())
	return gain * _fatigue_progress()


func bug_chance(feature_id: String) -> float:
	var chance:= float(DevContent.feature(feature_id).get("risk", 0.2)) * bug_rate
	chance *= _fatigue_bug()
	if jitter > 0:
		chance *= 1.6
	if archetype_id == "hacker":
		chance *= 1.5
	if has_tool("luckycat"):
		chance *= 0.75
	if in_final_stretch():
		chance *= 1.25
	if has_rule("buggy_engine"):
		chance *= 1.25
	return clampf(chance, 0.0, 0.9)


func can_act(action_id: String) -> Dictionary:
	if shipped:
		return {"ok": false, "reason": msg("sim.reason.over")}
	if not pending.is_empty():
		return {"ok": false, "reason": msg("sim.reason.pending")}
	match action_id:
		"code":
			var entry:= get_entry(focus_id)
			if entry.is_empty() or bool(entry.complete):
				return {"ok": false, "reason": msg("sim.reason.code_focus")}
		"debug":
			if known_bugs() <= 0:
				return {"ok": false, "reason": msg("sim.reason.no_bugs")}
		"playtest":
			var any_progress:= false
			for entry: Dictionary in backlog:
				if float(entry.progress) > 0.0:
					any_progress = true
			if not any_progress:
				return {"ok": false, "reason": msg("sim.reason.nothing_to_test")}
		"polish":
			var entry:= get_entry(focus_id)
			if entry.is_empty() or not bool(entry.complete):
				return {"ok": false, "reason": msg("sim.reason.polish_focus")}
			if int(entry.stars) >= 3:
				return {"ok": false, "reason": msg("sim.reason.max_polish")}
		"coffee", "nap", "sleep":
			if energy >= max_energy - 0.5:
				return {"ok": false, "reason": msg("sim.reason.rested")}
		"post":
			if news_value() <= 0:
				return {"ok": false, "reason": msg("sim.reason.no_news")}
		_:
			if not DevContent.ACTIONS.has(action_id):
				return {"ok": false, "reason": msg("sim.reason.unknown")}
	return {"ok": true, "reason": ""}




func set_focus(feature_id: String) -> bool:
	if shipped or not has_feature(feature_id):
		return false
	focus_id = feature_id
	return true


func perform(action_id: String) -> Dictionary:
	var check:= can_act(action_id)
	if not bool(check.ok):
		return {"ok": false, "reason": check.reason, "fx": []}
	var fx: Array = []
	fresh_bugs.clear()
	end_bash()
	stats.actions = int(stats.actions) + 1
	_buddy_action_morale(action_id, fx)
	if action_id not in ["code", "coffee"]:
		if streak >= 2:
			fx.append({"kind": "streak_break", "text": msg("sim.fx.streak_lost"), "value": streak})
		streak = 0
		streak_feature = ""
	match action_id:
		"code":
			_do_code(fx)
		"debug":
			_do_debug(fx)
		"playtest":
			_do_playtest(fx)
		"polish":
			_do_polish(fx)
		"coffee":
			var gain:= _coffee_gain()
			coffees += 1
			jitter = 2
			_change_energy(gain)
			fx.append({"kind": "energy", "text": msg("sim.fx.energy", {"amount": "+%d" % int(gain)})})
			_log(msg("sim.log.coffee"), "rest")
		"nap":
			_change_energy(45.0)
			fx.append({"kind": "energy", "text": msg("sim.fx.energy", {"amount": "+45"})})
			_log(msg("sim.log.nap"), "rest")
		"sleep":
			coffees = 0
			_change_energy(max_energy)
			fx.append({"kind": "energy", "text": msg("sim.fx.rested")})
			_log(msg("sim.log.sleep"), "rest")
		"post":
			_do_post(fx)
	if action_id in ["code", "debug", "playtest", "polish", "post"]:
		_change_energy(action_energy(action_id))
	_advance(action_hours(action_id), fx)
	if energy <= 0.0 and not shipped:
		stats.passouts = int(stats.passouts) + 1
		energy = max_energy * 0.5
		streak = 0
		streak_feature = ""
		fresh_bugs.clear()
		fx.append({"kind": "passout", "text": msg("sim.fx.passout")})
		_change_morale(-20.0, fx)
		_log(msg("sim.log.passout"), "bad")
		_advance(4.0, fx)
	if not shipped and pending.is_empty():
		_roll_event()
	return {"ok": true, "reason": "", "fx": fx}


func cut_feature(feature_id: String) -> Dictionary:
	var entry:= get_entry(feature_id)
	fresh_bugs.clear()
	end_bash()
	if shipped or not pending.is_empty():
		return {"ok": false, "reason": msg("sim.reason.not_now")}
	if entry.is_empty() or bool(entry.complete):
		return {"ok": false, "reason": msg("sim.reason.cut_unfinished")}
	if bool(DevContent.feature(feature_id).get("core", false)):
		return {"ok": false, "reason": msg("sim.reason.cut_player")}
	backlog.erase(entry)
	var fx: Array = [{"kind": "info", "text": msg("sim.fx.cut", {"feature": "@feature:" + feature_id})}]
	_log(msg("sim.log.cut", {"feature": "@feature:" + feature_id}), "info")
	_change_morale(-10.0, fx)
	if focus_id == feature_id:
		_auto_focus()
	if not has_tool("git"):
		_advance(0.5, fx)
	return {"ok": true, "reason": "", "fx": fx}


func choose_pitch(index: int) -> Dictionary:
	var item:= current_pending()
	fresh_bugs.clear()
	if item.is_empty() or str(item.type) != "pitch":
		return {"ok": false, "fx": []}
	pending.pop_front()
	var fx: Array = []
	var options: Array = item.options
	if index >= 0 and index < options.size():
		var feature_id:= str(options[index])
		_add_feature(feature_id, 0.0)
		var entry:= get_entry(focus_id)
		if entry.is_empty() or bool(entry.complete):
			focus_id = feature_id
		fx.append({"kind": "good", "text": msg("sim.fx.added", {"feature": "@feature:" + feature_id})})
		_log(msg("sim.log.added", {"feature": "@feature:" + feature_id}), "info")
	else:
		_change_energy(10.0)
		fx.append({"kind": "energy", "text": msg("sim.fx.focus_energy")})
		_log(msg("sim.log.kept_scope"), "good")
	return {"ok": true, "fx": fx}


func choose_tool(index: int) -> Dictionary:
	var item:= current_pending()
	fresh_bugs.clear()
	if item.is_empty() or str(item.type) != "tool":
		return {"ok": false, "fx": []}
	pending.pop_front()
	var options: Array = item.options
	if index < 0 or index >= options.size():
		return {"ok": true, "fx": []}
	var tool_id:= str(options[index])
	tools.append(tool_id)
	_log(msg("sim.log.new_gear", {"tool": "@tool:" + tool_id}), "good")
	return {"ok": true, "fx": [{"kind": "good", "text": msg("sim.fx.gear", {"tool": "@tool:" + tool_id})}]}


func choose_event(choice: int) -> Dictionary:
	var item:= current_pending()
	fresh_bugs.clear()
	if item.is_empty() or str(item.type) != "event":
		return {"ok": false, "fx": []}
	pending.pop_front()
	var fx: Array = []
	_resolve_event(str(item.id), clampi(choice, 0, 1), fx)
	if energy <= 0.0:
		energy = maxf(5.0, energy)
	return {"ok": true, "fx": fx}


func choose_buddy(index: int) -> Dictionary:
	var item:= current_pending()
	fresh_bugs.clear()
	if item.is_empty() or str(item.type) != "buddy":
		return {"ok": false, "fx": []}
	pending.pop_front()
	var options: Array = item.options
	if index >= 0 and index < options.size():
		buddy_id = str(options[index])
		buddy_morale = BUDDY_START_MORALE
		buddy_acc = 0.0
		_log(msg("sim.log.buddy_hired", {"buddy": "@buddy:" + buddy_id}), "good")
		return {"ok": true, "fx": [{"kind": "buddy_hired", "buddy": buddy_id, 
			"text": msg("sim.fx.buddy_hired", {"buddy": "@buddy:" + buddy_id})}]}
	_change_energy(10.0)
	_log(msg("sim.log.buddy_solo"), "info")
	return {"ok": true, "fx": [{"kind": "energy", "text": msg("sim.fx.solo_energy")}]}



func bash_hit() -> bool:
	if not is_bashing() or bash_left() <= 0 or known_bugs() <= 0:
		return false
	var target:= get_entry(focus_id)
	if target.is_empty() or int(target.known) <= 0:
		target = {}
		for entry: Dictionary in backlog:
			if int(entry.known) > 0 and (target.is_empty() or int(entry.known) > int(target.known)):
				target = entry
	target.known = int(target.known) - 1
	bash.hits = int(bash.hits) + 1
	stats.bugs_fixed = int(stats.bugs_fixed) + 1
	stats.bashed = int(stats.bashed) + 1
	if bash_left() <= 0 or known_bugs() <= 0:
		end_bash()
	return true


func end_bash() -> void :
	if not is_bashing():
		return
	bash.active = false
	if int(bash.get("hits", 0)) > 0:
		_log(msg("sim.log.bashed", {}, int(bash.hits)), "good")


func ship(auto: bool = false) -> Dictionary:
	if shipped:
		return result
	end_bash()
	pending.clear()
	shipped = true
	var notes: Array = []
	for entry: Dictionary in backlog:
		if not bool(entry.complete) and float(entry.progress) > 0.0:
			entry.hidden = int(entry.hidden) + 1
			notes.append(msg("sim.note.stub", {"feature": "@feature:" + str(entry.id)}))
	if auto:
		notes.append(msg("sim.note.auto"))
	fresh_bugs.clear()
	var complete:= complete_ids()
	var parts:= score_parts(true)
	var fun_total:= float(parts.fun_all)
	var matched:= int(parts.matched)
	var star_total:= int(parts.star_total)
	var known:= known_bugs()
	var hidden:= hidden_bugs()
	var stability:= float(parts.stability)
	var hype_mult:= float(parts.hype_mult)
	var base:= int(parts.base)
	var early_bonus:= int(parts.early_bonus)
	var outcome:= "shipped"
	var score:= int(round((base + early_bonus) * rules_mult()))
	var rank_row:= DevContent.rank_for_score(score)
	var rank:= str(rank_row.rank)
	var rank_title:= msg("content.rank.%s.title" % rank)
	if not is_complete("player"):
		outcome = "unplayable"
		score = int(round(base * 0.3))
		rank = "F"
		rank_title = msg("sim.rank.unplayable")
	elif known + hidden >= CRASH_BUG_LIMIT:
		outcome = "crashed"
		score = int(round(base * 0.25))
		rank = "F"
		rank_title = msg("sim.rank.crashed")
	var entries:= 280 + rng.randi_range(0, 120)
	var placement:= clampi(int(round(entries * exp( - float(score) / 520.0))), 1, entries)
	if outcome != "shipped":
		placement = clampi(entries - rng.randi_range(0, 25), 1, entries)
	var polish_avg:= float(star_total) / maxf(1.0, complete.size())
	var critics:= _critic_scores(parts, outcome, complete.size(), known, hidden)
	var review_total:= 0
	for row: Dictionary in critics:
		review_total += int(row.score)
	var title_code:= _game_title_code(complete)
	var standings: Array = [{"id": "you", "score": score}]
	var beaten:= 0
	for row: Dictionary in rivals:
		standings.append({"id": str(row.id), "score": int(row.final)})
		if outcome == "shipped" and score > int(row.final):
			beaten += 1
	standings.sort_custom( func(a: Dictionary, b: Dictionary) -> bool: return int(a.score) > int(b.score))
	result = {
		"outcome": outcome, 
		"score": score, 
		"rank": rank, 
		"rank_title": rank_title, 
		"title_code": title_code, 
		"title": Loc.game_title(title_code), 
		"theme_id": theme_id, 
		"theme": theme_name(), 
		"archetype": archetype_id, 
		"features": complete.size(), 
		"feature_ids": complete, 
		"fun": int(round(fun_total)), 
		"stability": stability, 
		"hype": hype, 
		"hype_mult": hype_mult, 
		"early_bonus": early_bonus if outcome == "shipped" else 0, 
		"base": base, 
		"known": known, 
		"hidden": hidden, 
		"hours_used": hours, 
		"entries": entries, 
		"placement": placement, 
		"jury": {
			"fun": clampi(int(round(fun_total / 45.0)), 1, 5), 
			"stability": clampi(int(round(stability * 5.0)), 1, 5), 
			"theme": clampi(int(round(5.0 * matched / maxf(1.0, complete.size()))), 1, 5), 
			"polish": clampi(1 + int(round(polish_avg * 4.0 / 3.0)), 1, 5), 
		}, 
		"fun_raw": float(parts.fun_raw), 
		"theme_mult": float(parts.theme_mult), 
		"synergy_mult": float(parts.synergy_mult), 
		"synergies": active_synergies(), 
		"matched": matched, 
		"critics": critics, 
		"review_total": review_total, 
		"hall_of_fame": outcome == "shipped" and review_total >= HALL_OF_FAME_REVIEW, 
		"best_streak": best_streak, 
		"squashed": int(stats.squashed), 
		"notes": notes, 
		"seed": seed_value, 
		"stats": stats.duplicate(), 
		"tools": tools.duplicate(), 
		"rules_tier": rules_tier, 
		"rules_mult": rules_mult(), 
		"rules": rules.duplicate(), 
		"buddy": {"id": buddy_id, "morale": int(round(buddy_morale)), "quit": buddy_quit, "quit_clock": buddy_quit_clock}, 
		"standings": standings, 
		"rivals_beaten": beaten, 
		"rivals_total": rivals.size(), 
		"posts": posts, 
		"viewers": viewers(), 
		"bashed": int(stats.bashed), 
	}
	_log(msg("sim.log.shipped", {"title": "@title:" + title_code, "score": score, "rank": rank}), "good")
	return result


func estimate_score() -> int:
	var parts:= score_parts(false)
	return int(round((int(parts.base) + int(parts.early_bonus)) * rules_mult()))




func score_parts(include_hidden: bool) -> Dictionary:
	var counts:= tag_counts()
	var fun_raw:= 0.0
	var fun_theme:= 0.0
	var fun_all:= 0.0
	var matched:= 0
	var star_total:= 0
	var complete:= complete_ids()
	for feature_id: String in complete:
		var entry:= get_entry(feature_id)
		var data:= DevContent.feature(feature_id)
		var value:= float(data.fun) * (1.0 + 0.3 * int(entry.stars))
		if archetype_id == "artist" and ("Art" in data.tags or "Cozy" in data.tags):
			value *= 1.4
		fun_raw += value
		if matches_theme(feature_id):
			value *= 1.5
			matched += 1
		fun_theme += value
		fun_all += value * synergy_mult(feature_id, counts)
		star_total += int(entry.stars)
	var hidden_penalty:= 0.08 * hidden_bugs() if include_hidden else 0.0
	var stability:= clampf(1.0 - 0.05 * known_bugs() - hidden_penalty, 0.15, 1.0)
	var hype_mult:= 1.0 + 0.04 * mini(hype, 25)
	var base:= int(round(fun_all * stability * hype_mult * 10.0))
	var early_bonus:= int(floor(hours_left())) * 12 if complete.size() >= 3 else 0
	return {
		"fun_raw": fun_raw, 
		"fun_all": fun_all, 
		"theme_mult": fun_theme / fun_raw if fun_raw > 0.0 else 1.0, 
		"synergy_mult": fun_all / fun_theme if fun_theme > 0.0 else 1.0, 
		"matched": matched, 
		"star_total": star_total, 
		"stability": stability, 
		"hype_mult": hype_mult, 
		"base": base, 
		"early_bonus": early_bonus, 
		"rules_mult": rules_mult(), 
	}


func _critic_scores(parts: Dictionary, outcome: String, feature_count: int, known: int, hidden: int) -> Array:
	var fun_score:= clampi(int(round(float(parts.fun_all) / 24.0)), 1, 10)
	var stab_score:= clampi(10 - int(round(known * 1.5 + hidden * 2.0)), 1, 10)
	var theme_score:= clampi(int(round(1.0 + 1.1 * int(parts.matched) + 0.45 * int(parts.star_total))), 1, 10)
	var hype_score:= clampi(int(round(0.3 * hype + 0.7 * feature_count)), 1, 10)
	if outcome == "crashed":
		stab_score = 1
	var scores:= [fun_score, stab_score, theme_score, hype_score]
	if has_rule("grumpy_critics"):
		for i: int in scores.size():
			scores[i] = maxi(1, int(scores[i]) - 1)
	if outcome != "shipped":
		for i: int in scores.size():
			scores[i] = mini(int(scores[i]), 3)
	var rows: Array = []
	for i: int in CRITICS.size():
		var critic: Dictionary = CRITICS[i]
		var score:= int(scores[i])
		var tier:= 0 if score <= 3 else (1 if score <= 5 else (2 if score <= 8 else 3))
		rows.append({"id": critic.id, "name": critic.name, "role": critic.role, "portrait": critic.portrait, 
			"score": score, "tier": tier, "quote": msg("content.critic.%s.q%d" % [critic.id, tier])})
	return rows




func _add_feature(feature_id: String, progress: float) -> void :
	if has_feature(feature_id):
		return
	var data:= DevContent.feature(feature_id)
	backlog.append({"id": feature_id, "progress": progress, "work": float(data.work), "stars": 0, 
		"known": 0, "hidden": 0, "complete": false})


func _auto_focus() -> void :
	for entry: Dictionary in backlog:
		if not bool(entry.complete):
			focus_id = str(entry.id)
			return
	focus_id = "" if backlog.is_empty() else str(backlog[0].id)


func _fatigue_progress() -> float:
	if energy < 10.0:
		return 0.5
	if energy < 25.0:
		return 0.75
	return 1.0


func _fatigue_bug() -> float:
	if energy < 10.0:
		return 2.2
	if energy < 25.0:
		return 1.6
	return 1.0


func _coffee_gain() -> float:
	var gain:= 30.0 if has_tool("drink") else (10.0 if coffees >= 3 else 20.0)
	return gain * 0.5 if has_rule("decaf") else gain


func _change_energy(delta: float) -> void :
	energy = clampf(energy + delta, -50.0, max_energy)


func _do_code(fx: Array) -> void :
	var entry:= get_entry(focus_id)
	var gain:= code_gain_preview()
	var previous_mult:= streak_mult_for(streak if streak_feature == focus_id else 0)
	streak = next_streak()
	streak_feature = focus_id
	best_streak = maxi(best_streak, streak)
	stats.best_streak = best_streak
	if streak >= 2:
		fx.append({"kind": "streak", "text": msg("sim.fx.streak", {"n": streak}), "value": streak, 
			"up": streak_mult_for(streak) > previous_mult})
	if flow > 0:
		flow -= 1
	var chance:= bug_chance(focus_id)
	if jitter > 0:
		jitter -= 1
	var before:= float(entry.progress)
	entry.progress = minf(float(entry.work), float(entry.progress) + gain)
	news_progress += float(entry.progress) - before
	var data:= DevContent.feature(focus_id)
	fx.append({"kind": "progress", "text": msg("sim.fx.progress", {"amount": _fmt(gain)}), "feature": focus_id})
	var roll:= rng.randf()
	var new_bugs:= 0
	if roll < chance:
		new_bugs = 2 if roll < chance * 0.25 else 1
	var known_added:= 0
	var fresh:= 0
	for i: int in new_bugs:
		var is_known:= rng.randf() < 0.3
		_add_bug(entry, is_known)
		if is_known:
			known_added += 1
		elif rng.randf() < FRESH_BUG_CHANCE:
			fresh_bugs.append({"feature": focus_id, "alive": true})
			fresh += 1
		stats.bugs_written = int(stats.bugs_written) + 1
	if fresh > 0:
		fx.append({"kind": "fresh_bug", "text": msg("sim.fx.fresh_bug", {}, fresh), 
			"count": fresh, "feature": focus_id})
	if known_added > 0:
		fx.append({"kind": "bug", "text": msg("sim.fx.wrote_bugs", {}, known_added), "feature": focus_id})
	if float(entry.progress) >= float(entry.work) - 0.001:
		entry.progress = float(entry.work)
		entry.complete = true
		stats.features_done = int(stats.features_done) + 1
		fx.append({"kind": "complete", "text": msg("sim.fx.works", {"feature": "@feature:" + focus_id}), "feature": focus_id})
		_log(msg("sim.log.complete", {"feature": "@feature:" + focus_id}), "good")
		news_features += 1
		_change_morale(6.0, fx)
		_synergy_fx(focus_id, fx)
		streak = 0
		streak_feature = ""
		if has_tool("webcam"):
			hype += 2
			fx.append({"kind": "hype", "text": msg("sim.fx.stream_hype")})
		_auto_focus()
	else:
		_log(msg("sim.log.coded", {"feature": "@feature:" + focus_id, "progress": _fmt(float(entry.progress)), "work": _fmt(float(entry.work))}), "work")


func _synergy_fx(feature_id: String, fx: Array) -> void :
	var counts:= tag_counts()
	for tag: String in DevContent.feature(feature_id).get("tags", []):
		var count:= int(counts.get(tag, 0))
		if count == 2 or count == 3:
			fx.append({"kind": "synergy", "text": msg("sim.fx.synergy", {"tag": "@tagup:" + tag, "mult": "%.2f" % synergy_for_count(count)}), 
				"tag": tag, "count": count, "feature": feature_id})
			_log(msg("sim.log.synergy", {"tag": "@tag:" + tag, "count": count}), "good")
			return


func _add_bug(entry: Dictionary, known: bool) -> void :
	if known:
		entry.known = int(entry.known) + 1
	else:
		entry.hidden = int(entry.hidden) + 1


func _do_debug(fx: Array) -> void :
	var fixes:= 1 + (1 if has_tool("duck") else 0)
	var fixed:= 0
	var regressions:= 0
	while fixes > 0 and known_bugs() > 0:
		var target:= get_entry(focus_id)
		if target.is_empty() or int(target.known) <= 0:
			target = {}
			for entry: Dictionary in backlog:
				if int(entry.known) > 0 and (target.is_empty() or int(entry.known) > int(target.known)):
					target = entry
		target.known = int(target.known) - 1
		fixed += 1
		fixes -= 1
		if not has_tool("tests") and rng.randf() < 0.1:
			target.hidden = int(target.hidden) + 1
			regressions += 1
	stats.bugs_fixed = int(stats.bugs_fixed) + fixed
	fx.append({"kind": "fix", "text": msg("sim.fx.fixed", {}, fixed)})
	_log(msg("sim.log.squashed", {}, fixed), "good")
	if regressions > 0:
		_log(msg("sim.log.regression"), "bad")
	var bash_count:= mini(BASH_MAX, known_bugs())
	bash = {"count": bash_count, "hits": 0, "active": bash_count > 0}
	if bash_count > 0:
		fx.append({"kind": "bash", "count": bash_count, "text": msg("sim.fx.bash", {}, bash_count)})


func _do_playtest(fx: Array) -> void :
	stats.playtests = int(stats.playtests) + 1
	var chance:= 0.9 if archetype_id == "designer" else 0.6
	if has_tool("tests"):
		chance = minf(0.95, chance + 0.25)
	var found:= 0
	for entry: Dictionary in backlog:
		var hidden:= int(entry.hidden)
		for i: int in hidden:
			if rng.randf() < chance:
				entry.hidden = int(entry.hidden) - 1
				entry.known = int(entry.known) + 1
				found += 1
	if found > 0:
		fx.append({"kind": "bug", "text": msg("sim.fx.found", {}, found)})
		_log(msg("sim.log.found", {}, found), "bad")
	else:
		fx.append({"kind": "good", "text": msg("sim.fx.no_bugs")})
		_log(msg("sim.log.playtest_ok"), "good")
	if complete_count() >= 2 or archetype_id == "designer":
		hype += 1
		fx.append({"kind": "hype", "text": msg("sim.fx.hype", {"amount": "+1"})})


func _do_polish(fx: Array) -> void :
	var entry:= get_entry(focus_id)
	entry.stars = int(entry.stars) + 1
	var data:= DevContent.feature(focus_id)
	fx.append({"kind": "polish", "text": msg("sim.fx.polished", {"feature": "@feature:" + focus_id}), "feature": focus_id})
	_log(msg("sim.log.polished", {"feature": "@feature:" + focus_id}, int(entry.stars)), "good")


func _advance(delta: float, fx: Array) -> void :
	var start:= hours
	hours = minf(jam_hours, hours + delta)
	var spent:= hours - start
	if has_buddy() and spent > 0.0:
		_buddy_tick(spent, fx)
		var stretch_hours:= hours - maxf(start, jam_hours - FINAL_STRETCH_HOURS)
		if stretch_hours > 0.0:
			_change_morale(-1.0 * stretch_hours, fx)
	_rival_milestones(fx)
	if not buddy_offered and hours >= buddy_mark and hours < jam_hours:
		buddy_offered = true
		pending.append({"type": "buddy", "options": DevContent.BUDDIES.duplicate()})
	while not pitch_marks.is_empty() and hours >= float(pitch_marks[0]) and hours < jam_hours:
		pitch_marks.pop_front()
		_queue_pitch(false)
	while not tool_marks.is_empty() and hours >= float(tool_marks[0]) and hours < jam_hours:
		tool_marks.pop_front()
		_queue_tool()
	if in_final_stretch() and not final_stretch_announced and hours < jam_hours:
		final_stretch_announced = true
		fx.append({"kind": "warn", "text": msg("sim.fx.final_stretch")})
		_log(msg("sim.log.final_stretch", {"hours": int(ceil(hours_left()))}), "bad")
	if hours >= jam_hours - 0.001:
		fx.append({"kind": "warn", "text": msg("sim.fx.times_up")})
		ship(true)


func _queue_pitch(first: bool) -> void :
	var count:= 4 if archetype_id == "designer" else 3
	var pool: Array = []
	for feature_id: String in DevContent.feature_ids():
		if not has_feature(feature_id) and not bool(DevContent.feature(feature_id).get("core", false)):
			pool.append(feature_id)
	_shuffle(pool)
	var options: Array = []

	for feature_id: String in pool:
		if matches_theme(feature_id):
			options.append(feature_id)
			break
	for feature_id: String in pool:
		if options.size() >= count:
			break
		if feature_id not in options:
			options.append(feature_id)
	_shuffle(options)
	pending.append({"type": "pitch", "options": options, "first": first})


func _queue_tool() -> void :
	var pool: Array = []
	for tool_id: String in DevContent.TOOLS.keys():
		if not has_tool(tool_id):
			pool.append(tool_id)
	if pool.is_empty():
		return
	_shuffle(pool)
	pending.append({"type": "tool", "options": pool.slice(0, mini(3, pool.size()))})


func _roll_event() -> void :
	if hours - last_event_hour < 3.0 or hours >= jam_hours - 1.0:
		return
	if rng.randf() >= event_chance:
		return
	var pool: Array = []
	for event_id: String in DevContent.EVENTS.keys():
		if event_id in events_seen:
			continue
		if event_id == "stream" and complete_count() < 1:
			continue
		if event_id == "scope" and hours_left() < 12.0:
			continue
		pool.append(event_id)
	if pool.is_empty():
		return
	var picked:= str(pool[rng.randi_range(0, pool.size() - 1)])
	events_seen.append(picked)
	last_event_hour = hours
	pending.append({"type": "event", "id": picked})


func _unfinished_focus() -> Dictionary:
	var entry:= get_entry(focus_id)
	if not entry.is_empty() and not bool(entry.complete):
		return entry
	for candidate: Dictionary in backlog:
		if not bool(candidate.complete):
			return candidate
	return {}


func _add_progress(entry: Dictionary, amount: float, fx: Array) -> void :
	if entry.is_empty():
		return
	var before:= float(entry.progress)
	entry.progress = minf(float(entry.work), float(entry.progress) + amount)
	news_progress += float(entry.progress) - before
	fx.append({"kind": "progress", "text": msg("sim.fx.progress", {"amount": _fmt(amount)}), "feature": str(entry.id)})
	if float(entry.progress) >= float(entry.work) - 0.001 and not bool(entry.complete):
		entry.complete = true
		stats.features_done = int(stats.features_done) + 1
		fx.append({"kind": "complete", "text": msg("sim.fx.works", {"feature": "@feature:" + str(entry.id)}), "feature": str(entry.id)})
		_log(msg("sim.log.complete", {"feature": "@feature:" + str(entry.id)}), "good")
		news_features += 1
		_change_morale(6.0, fx)
		_synergy_fx(str(entry.id), fx)
		if has_tool("webcam"):
			hype += 2
		if focus_id == str(entry.id):
			_auto_focus()


func _random_entry(filter_complete: int = -1) -> Dictionary:
	var candidates: Array = []
	for entry: Dictionary in backlog:
		if filter_complete == -1 or bool(entry.complete) == (filter_complete == 1):
			candidates.append(entry)
	if candidates.is_empty():
		return {}
	return candidates[rng.randi_range(0, candidates.size() - 1)]


func _resolve_event(event_id: String, choice: int, fx: Array) -> void :
	match event_id:
		"cat":
			if choice == 0:
				_advance(0.5, fx)
				_log(msg("sim.log.ev.cat0"), "info")
			else:
				_change_energy(10.0)
				var target:= _unfinished_focus()
				if target.is_empty():
					target = _random_entry()
				if not target.is_empty():
					target.hidden = int(target.hidden) + 1
				fx.append({"kind": "energy", "text": msg("sim.fx.purring")})
				_log(msg("sim.log.ev.cat1"), "bad")
		"pizza":
			if choice == 0:
				_change_energy(35.0)
				fx.append({"kind": "energy", "text": msg("sim.fx.energy", {"amount": "+35"})})
				_advance(1.0, fx)
			else:
				_change_energy(15.0)
				fx.append({"kind": "energy", "text": msg("sim.fx.energy", {"amount": "+15"})})
			_log(msg("sim.log.ev.pizza"), "rest")
		"outage":
			if choice == 0:
				if not has_tool("git") and rng.randf() < 0.5:
					var target:= _unfinished_focus()
					if not target.is_empty() and float(target.progress) > 0.0:
						target.progress = maxf(0.0, float(target.progress) - 3.0)
						fx.append({"kind": "bad", "text": msg("sim.fx.lost_progress")})
						_log(msg("sim.log.ev.outage_lost", {"feature": "@feature:" + str(target.id)}), "bad")
					else:
						_log(msg("sim.log.ev.outage_nothing"), "info")
				else:
					fx.append({"kind": "good", "text": msg("sim.fx.phew")})
					_log(msg("sim.log.ev.outage_held"), "good")
			else:
				_advance(1.0, fx)
				_log(msg("sim.log.ev.outage_saved"), "info")
		"stream":
			if choice == 0:
				var gain:= 2 * complete_count() - (known_bugs() + hidden_bugs())
				for entry: Dictionary in backlog:
					entry.known = int(entry.known) + int(entry.hidden)
					entry.hidden = 0
				hype = maxi(0, hype + gain)
				fx.append({"kind": "hype", "text": msg("sim.fx.hype", {"amount": "%+d" % gain})})
				_log(msg("sim.log.ev.stream", {"amount": "%+d" % gain}), "good" if gain >= 0 else "bad")
			else:
				_log(msg("sim.log.ev.stream_no"), "info")
		"scope":
			if choice == 0:
				var big: Array = []
				for feature_id: String in DevContent.feature_ids():
					if not has_feature(feature_id) and float(DevContent.feature(feature_id).work) >= 8.0:
						big.append(feature_id)
				if big.is_empty():
					hype += 2
				else:
					var picked:= str(big[rng.randi_range(0, big.size() - 1)])
					_add_feature(picked, 3.0)
					hype += 2
					fx.append({"kind": "good", "text": msg("sim.fx.added", {"feature": "@feature:" + picked})})
					_log(msg("sim.log.ev.scope", {"feature": "@feature:" + picked}), "info")
			else:
				flow = maxi(flow, 1)
				fx.append({"kind": "good", "text": msg("sim.fx.focused")})
				_log(msg("sim.log.ev.scope_no"), "good")
		"merge":
			if choice == 0:
				_advance(2.0, fx)
				_log(msg("sim.log.ev.merge0"), "info")
			else:
				if has_tool("git"):
					_log(msg("sim.log.ev.merge_git"), "good")
				else:
					var target:= _random_entry()
					if not target.is_empty():
						target.hidden = int(target.hidden) + 2
					_log(msg("sim.log.ev.merge1"), "bad")
		"flow":
			if choice == 0:
				flow = 3
				_log(msg("sim.log.ev.flow0"), "good")
			else:
				_change_energy(15.0)
				flow = maxi(flow, 1)
				_log(msg("sim.log.ev.flow1"), "good")
			fx.append({"kind": "good", "text": msg("sim.fx.flow")})
		"crash":
			if choice == 0:
				var found:= hidden_bugs()
				for entry: Dictionary in backlog:
					entry.known = int(entry.known) + int(entry.hidden)
					entry.hidden = 0
				_advance(1.0, fx)
				fx.append({"kind": "bug", "text": msg("sim.fx.revealed", {}, found)})
				_log(msg("sim.log.ev.crash0", {}, found), "info")
			else:
				var target:= _random_entry()
				if not target.is_empty():
					target.hidden = int(target.hidden) + 1
				_log(msg("sim.log.ev.crash1"), "bad")
		"update":
			if choice == 0:
				_advance(1.5, fx)
				if rng.randf() < 0.5:
					var fixed:= 0
					for i: int in 3:
						for entry: Dictionary in backlog:
							if int(entry.known) > 0:
								entry.known = int(entry.known) - 1
								fixed += 1
								break
					fx.append({"kind": "fix", "text": msg("sim.fx.update_fixed", {}, fixed)})
					_log(msg("sim.log.ev.update_fixed", {}, fixed), "good")
				else:
					for i: int in 3:
						var target:= _random_entry()
						if not target.is_empty():
							target.hidden = int(target.hidden) + 1
					fx.append({"kind": "bad", "text": msg("sim.fx.broke")})
					_log(msg("sim.log.ev.update_broke"), "bad")
			else:
				_log(msg("sim.log.ev.update_no"), "info")
		"duck":
			if choice == 0:
				var worst:= {}
				for entry: Dictionary in backlog:
					if int(entry.known) > 0 and (worst.is_empty() or int(entry.known) > int(worst.known)):
						worst = entry
				_advance(1.0, fx)
				if worst.is_empty():
					_log(msg("sim.log.ev.duck_none"), "info")
				else:
					var fixed:= int(worst.known)
					worst.known = 0
					stats.bugs_fixed = int(stats.bugs_fixed) + fixed
					fx.append({"kind": "fix", "text": msg("sim.fx.fixed", {}, fixed)})
					_log(msg("sim.log.ev.duck_fixed", {"feature": "@feature:" + str(worst.id)}), "good")
			else:
				_change_energy(8.0)
				_log(msg("sim.log.ev.duck_no"), "rest")
		"doom":
			if choice == 0:
				_change_energy(-8.0)
				_log(msg("sim.log.ev.doom0"), "info")
			else:
				_advance(1.5, fx)
				var gain:= 3 if complete_count() > 0 else 1
				hype += gain
				fx.append({"kind": "hype", "text": msg("sim.fx.hype", {"amount": "+%d" % gain})})
				_log(msg("sim.log.ev.doom1", {"amount": "+%d" % gain}), "good")
		"friend":
			if choice == 0:
				var target:= _unfinished_focus()
				_add_progress(target, 4.0, fx)
				if not target.is_empty() and rng.randf() < 0.4:
					target.hidden = int(target.hidden) + 1
				_log(msg("sim.log.ev.friend0"), "good")
			else:
				_change_energy(5.0)
				_log(msg("sim.log.ev.friend1"), "info")
		"idea":
			var polished:= false
			if choice == 0:
				var candidates: Array = []
				for entry: Dictionary in backlog:
					if bool(entry.complete) and int(entry.stars) < 3:
						candidates.append(entry)
				if not candidates.is_empty():
					var target: Dictionary = candidates[rng.randi_range(0, candidates.size() - 1)]
					target.stars = int(target.stars) + 1
					polished = true
					fx.append({"kind": "polish", "text": msg("sim.fx.star"), "feature": str(target.id)})
					_log(msg("sim.log.ev.idea0", {"feature": "@feature:" + str(target.id)}), "good")
			if not polished:
				hype += 2
				fx.append({"kind": "hype", "text": msg("sim.fx.hype", {"amount": "+2"})})
				_log(msg("sim.log.ev.idea1"), "good")
		"sale":
			if choice == 0:
				var target:= {}
				for entry: Dictionary in backlog:
					if not bool(entry.complete) and "Art" in DevContent.feature(str(entry.id)).tags:
						target = entry
						break
				if target.is_empty():
					target = _unfinished_focus()
				_add_progress(target, 4.0, fx)
				_log(msg("sim.log.ev.sale0"), "good")
			else:
				_change_energy(5.0)
				_log(msg("sim.log.ev.sale1"), "info")
		"rival":
			if choice == 0:
				hype += 3
				_change_energy(-10.0)
				fx.append({"kind": "hype", "text": msg("sim.fx.hype", {"amount": "+3"})})
				_log(msg("sim.log.ev.rival0"), "good")
			else:
				_change_energy(5.0)
				_log(msg("sim.log.ev.rival1"), "rest")
	if fx.is_empty():
		fx.append({"kind": "info", "text": msg("content.event.%s.title" % event_id)})


func _shuffle(values: Array) -> void :
	for i: int in range(values.size() - 1, 0, -1):
		var j:= rng.randi_range(0, i)
		var tmp: Variant = values[i]
		values[i] = values[j]
		values[j] = tmp



func _game_title_code(complete: Array) -> String:
	if complete.is_empty():
		return "untitled"
	var counts:= {}
	var best_fun:= -1.0
	var hero:= str(complete[0])
	for feature_id: String in complete:
		var data:= DevContent.feature(feature_id)
		for tag: String in data.tags:
			counts[tag] = int(counts.get(tag, 0)) + 1
		if feature_id != "player" and float(data.fun) > best_fun:
			best_fun = float(data.fun)
			hero = feature_id
	var top_tag:= "Action"
	var top_count:= -1
	for tag: String in DevContent.TAGS:
		if int(counts.get(tag, 0)) > top_count:
			top_count = int(counts.get(tag, 0))
			top_tag = tag
	var adjectives: Array = DevContent.TITLE_ADJECTIVES[top_tag]
	var adj_index:= seed_value % adjectives.size()
	var noun_id:= hero if DevContent.TITLE_NOUNS.has(hero) else "player"
	var suffix_index:= (seed_value / 7) % DevContent.TITLE_SUFFIXES.size()
	return "%s|%d|%s|%d" % [top_tag, adj_index, noun_id, suffix_index]



func _do_post(fx: Array) -> void :
	var news:= news_value()
	var roast:= known_bugs() >= 3
	var gain:= maxi(0, news - 2) if roast else news
	hype += gain
	posts += 1
	stats.posts = posts
	news_features = 0
	news_progress = 0.0
	fx.append({"kind": "post", "mood": "roast" if roast else "hype", "gain": gain, 
		"text": msg("sim.fx.post_roast" if roast else "sim.fx.post", {"amount": "+%d" % gain})})
	_log(msg("sim.log.post_roast" if roast else "sim.log.post", {"amount": gain}), "bad" if roast else "good")
	if not roast:
		_change_morale(4.0, fx)


func _buddy_action_morale(action_id: String, fx: Array) -> void :
	if not has_buddy():
		return
	match action_id:
		"code":
			if energy < 25.0:
				_change_morale(-8.0, fx)
				fx.append({"kind": "buddy_crunch", "text": msg("sim.fx.buddy_crunch", {"buddy": "@buddy:" + buddy_id})})
		"coffee":
			_change_morale(3.0, fx)
		"nap":
			_change_morale(8.0, fx)
		"sleep":
			_change_morale(15.0, fx)


func _change_morale(delta: float, fx: Array) -> void :
	if not has_buddy():
		return
	var before:= buddy_morale
	buddy_morale = clampf(buddy_morale + delta, 0.0, 100.0)
	if delta > 0.0 and buddy_morale > before:
		fx.append({"kind": "morale_up", "value": buddy_morale})
	elif delta < 0.0 and buddy_morale < before:
		fx.append({"kind": "morale_down", "value": buddy_morale})
	if buddy_morale <= 0.0:
		buddy_quit = true
		buddy_quit_clock = clock_label()
		fx.append({"kind": "buddy_quit", "buddy": buddy_id, "text": msg("sim.fx.buddy_quit", {"buddy": "@buddy:" + buddy_id})})
		_log(msg("sim.log.buddy_quit", {"buddy": "@buddy:" + buddy_id}), "bad")
		return
	if buddy_morale < BUDDY_GRUMPY and not buddy_grumpy:
		buddy_grumpy = true
		fx.append({"kind": "buddy_grumpy", "buddy": buddy_id, "text": msg("sim.fx.buddy_grumpy", {"buddy": "@buddy:" + buddy_id})})
		_log(msg("sim.log.buddy_grumpy", {"buddy": "@buddy:" + buddy_id}), "bad")
	elif buddy_morale >= BUDDY_GRUMPY and buddy_grumpy:
		buddy_grumpy = false
		_log(msg("sim.log.buddy_cheered", {"buddy": "@buddy:" + buddy_id}), "good")


func _buddy_tick(spent: float, fx: Array) -> void :
	var eff:= buddy_efficiency()
	match buddy_id:
		"artist":
			var entry:= _unfinished_focus()
			if entry.is_empty():
				return
			var tags: Array = DevContent.feature(str(entry.id)).get("tags", [])
			var amount:= 0.25 * spent * eff * (1.5 if ("Art" in tags or "Cozy" in tags) else 1.0)
			var tmp: Array = []
			_add_progress(entry, amount, tmp)
			for row: Dictionary in tmp:
				if str(row.kind) == "progress":
					row.kind = "buddy_progress"
					row["buddy"] = buddy_id
				fx.append(row)
		"composer":
			buddy_acc += spent * eff
			while buddy_acc >= 4.0:
				buddy_acc -= 4.0
				hype += 1
				fx.append({"kind": "buddy_hype", "buddy": buddy_id, "text": msg("sim.fx.buddy_hype", {"buddy": "@buddy:" + buddy_id})})
		"tester":
			buddy_acc += spent * eff
			while buddy_acc >= 4.0:
				buddy_acc -= 4.0
				var hidden_entries: Array = []
				for entry: Dictionary in backlog:
					if int(entry.hidden) > 0:
						hidden_entries.append(entry)
				if not hidden_entries.is_empty():
					var target: Dictionary = hidden_entries[rng.randi_range(0, hidden_entries.size() - 1)]
					target.hidden = int(target.hidden) - 1
					target.known = int(target.known) + 1
					fx.append({"kind": "buddy_found", "buddy": buddy_id, "feature": str(target.id), 
						"text": msg("sim.fx.buddy_found", {"buddy": "@buddy:" + buddy_id})})
					_log(msg("sim.log.buddy_found", {"buddy": "@buddy:" + buddy_id, "feature": "@feature:" + str(target.id)}), "work")
				if known_bugs() > 0 and rng.randf() < 0.25:
					for entry: Dictionary in backlog:
						if int(entry.known) > 0:
							entry.known = int(entry.known) - 1
							stats.bugs_fixed = int(stats.bugs_fixed) + 1
							fx.append({"kind": "buddy_fixed", "buddy": buddy_id, "text": msg("sim.fx.buddy_fixed", {"buddy": "@buddy:" + buddy_id})})
							break


func _seed_rivals() -> void :
	var rr:= RandomNumberGenerator.new()
	rr.seed = hash("rivals:%d" % seed_value)
	var ids: Array = DevContent.RIVALS.keys()
	for i: int in range(ids.size() - 1, 0, -1):
		var j:= rr.randi_range(0, i)
		var tmp: Variant = ids[i]
		ids[i] = ids[j]
		ids[j] = tmp
	var feature_pool: Array = []
	for feature_id: String in DevContent.feature_ids():
		if not bool(DevContent.feature(feature_id).get("core", false)):
			feature_pool.append(feature_id)
	rivals = []
	for k: int in 3:
		var id:= str(ids[k])
		var marks: Array = []
		var picks: Array = []
		for m: int in 4:
			marks.append(jam_hours * rr.randf_range(0.12, 0.95))
			picks.append(str(feature_pool[rr.randi_range(0, feature_pool.size() - 1)]))
		marks.sort()
		var final:= float(DevContent.RIVALS[id].target) * rr.randf_range(0.85, 1.15) * rules_mult() * pow(jam_hours / 48.0, 1.1)
		rivals.append({"id": id, "final": int(round(final)), "milestones": marks, "features": picks, "done": 0})


func _rival_milestones(fx: Array) -> void :
	var latest: Dictionary = {}
	for row: Dictionary in rivals:
		var marks: Array = row.milestones
		while int(row.done) < marks.size() and hours >= float(marks[int(row.done)]):
			var feature_id:= str(row.features[int(row.done)])
			row.done = int(row.done) + 1
			_log(msg("sim.log.rival_feature", {"rival": "@rival:" + str(row.id), "feature": "@feature:" + feature_id}), "info")
			latest = {"kind": "rival", "rival": str(row.id), "feature": feature_id, 
				"text": msg("sim.fx.rival", {"rival": "@rival:" + str(row.id), "feature": "@feature:" + feature_id})}
	if not latest.is_empty():
		fx.append(latest)


static func msg(key: String, args: Dictionary = {}, n: int = -1) -> Dictionary:
	var m:= {"key": key, "args": args}
	if n >= 0:
		m["n"] = n
	return m


func _log(message: Dictionary, kind: String) -> void :
	log_lines.append({"msg": message, "kind": kind, "clock": clock_label()})
	while log_lines.size() > MAX_ENTRY_PROGRESS_LOG:
		log_lines.pop_front()


static func _fmt(value: float) -> String:
	if absf(value - round(value)) < 0.05:
		return str(int(round(value)))
	return "%.1f" % value
