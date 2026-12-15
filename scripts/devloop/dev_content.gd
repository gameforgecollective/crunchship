class_name DevContent
extends RefCounted



const TAGS:= ["Action", "Explore", "Art", "Tech", "Cozy", "Chaos"]

const TAG_COLORS:= {
	"Action": Color("ff7a59"), 
	"Explore": Color("4fd1c5"), 
	"Art": Color("c792ff"), 
	"Tech": Color("6ea8ff"), 
	"Cozy": Color("ffc857"), 
	"Chaos": Color("ff5c8a"), 
}


const FEATURES:= {
	"player": {"name": "Player Controller", "desc": "Movement that feels good. Every game needs this.", "tags": ["Action"], "work": 5, "fun": 12, "risk": 0.18, "sprite": ["chars", 0], "core": true}, 
	"jump": {"name": "Jump & Gravity", "desc": "Floaty or snappy? Either way, it jumps.", "tags": ["Action"], "work": 4, "fun": 12, "risk": 0.15, "sprite": ["tiles", 107]}, 
	"enemies": {"name": "Patrolling Enemies", "desc": "Spiky critters pacing back and forth.", "tags": ["Action", "Chaos"], "work": 6, "fun": 18, "risk": 0.25, "sprite": ["chars", 15]}, 
	"coins": {"name": "Coin Collecting", "desc": "Shiny, jingly, deeply satisfying.", "tags": ["Explore"], "work": 3, "fun": 9, "risk": 0.1, "sprite": ["tiles", 151]}, 
	"health": {"name": "Health & Hearts", "desc": "Three hearts and a sense of danger.", "tags": ["Action"], "work": 4, "fun": 11, "risk": 0.18, "sprite": ["tiles", 44]}, 
	"gems": {"name": "Hidden Gems", "desc": "Secret collectibles tucked off the path.", "tags": ["Explore"], "work": 3, "fun": 10, "risk": 0.12, "sprite": ["tiles", 67]}, 
	"keys": {"name": "Keys & Locked Doors", "desc": "Find the key, open the way forward.", "tags": ["Explore"], "work": 6, "fun": 17, "risk": 0.25, "sprite": ["tiles", 27]}, 
	"flags": {"name": "Checkpoint Flags", "desc": "Respawn kindness for tired players.", "tags": ["Cozy"], "work": 4, "fun": 11, "risk": 0.15, "sprite": ["tiles", 111]}, 
	"boss": {"name": "Boss Fight", "desc": "A huge foe at the end. Big risk, big wow.", "tags": ["Action", "Chaos"], "work": 13, "fun": 42, "risk": 0.42, "sprite": ["chars", 21]}, 
	"bats": {"name": "Flying Bats", "desc": "Airborne enemies that swoop and flap.", "tags": ["Chaos"], "work": 6, "fun": 17, "risk": 0.28, "sprite": ["chars", 24]}, 
	"water": {"name": "Water Zones", "desc": "Splashy swimming sections.", "tags": ["Explore"], "work": 8, "fun": 22, "risk": 0.35, "sprite": ["tiles", 33]}, 
	"parallax": {"name": "Parallax Backdrop", "desc": "Layered scenery that scrolls with depth.", "tags": ["Art"], "work": 4, "fun": 12, "risk": 0.1, "sprite": ["bg", 9]}, 
	"tileset": {"name": "Tileset Art Pass", "desc": "Replace the grey boxes with real pixel art.", "tags": ["Art"], "work": 5, "fun": 16, "risk": 0.08, "sprite": ["tiles", 2]}, 
	"sunset": {"name": "Sunset Palette", "desc": "Warm evening colors across the world.", "tags": ["Art", "Cozy"], "work": 4, "fun": 12, "risk": 0.12, "sprite": ["bg", 13]}, 
	"snow": {"name": "Snowy Biome", "desc": "A frosty level with a friendly snowman.", "tags": ["Art", "Cozy"], "work": 6, "fun": 17, "risk": 0.2, "sprite": ["tiles", 145]}, 
	"shake": {"name": "Juicy Screen Shake", "desc": "Every landing goes THUMP.", "tags": ["Chaos"], "work": 2, "fun": 7, "risk": 0.1, "sprite": ["tiles", 10]}, 
	"procgen": {"name": "Procedural Levels", "desc": "Endless layouts from clever code.", "tags": ["Tech", "Explore"], "work": 14, "fun": 44, "risk": 0.5, "sprite": ["tiles", 26]}, 
	"platforms": {"name": "Moving Platforms", "desc": "Little rides that bob up and down.", "tags": ["Tech"], "work": 6, "fun": 16, "risk": 0.3, "sprite": ["tiles", 48]}, 
	"coop": {"name": "Local Co-op", "desc": "A second hero joins the adventure.", "tags": ["Tech", "Cozy"], "work": 16, "fun": 50, "risk": 0.55, "sprite": ["chars", 2]}, 
	"signs": {"name": "Tutorial Signs", "desc": "Friendly hints along the path.", "tags": ["Cozy"], "work": 2, "fun": 7, "risk": 0.06, "sprite": ["tiles", 86]}, 
	"pet": {"name": "Pet Companion", "desc": "A loyal buddy that follows you around.", "tags": ["Cozy"], "work": 5, "fun": 15, "risk": 0.2, "sprite": ["chars", 4]}, 
	"ladders": {"name": "Ladders & Climbing", "desc": "Vertical paths and secret heights.", "tags": ["Explore"], "work": 5, "fun": 14, "risk": 0.22, "sprite": ["tiles", 51]}, 
	"spikes": {"name": "Spike Traps", "desc": "Pointy floors. Mind your step.", "tags": ["Chaos"], "work": 3, "fun": 9, "risk": 0.14, "sprite": ["tiles", 68]}, 
	"levers": {"name": "Levers & Secrets", "desc": "Pull a lever, reveal a hidden room.", "tags": ["Tech", "Explore"], "work": 6, "fun": 18, "risk": 0.3, "sprite": ["tiles", 64]}, 
}

const THEMES:= {
	"cozy_chaos": {"name": "Cozy Catastrophe", "blurb": "Something warm. Something is on fire.", "tags": ["Cozy", "Chaos"]}, 
	"hidden": {"name": "Hidden in Plain Sight", "blurb": "Secrets, switches and sneaky systems.", "tags": ["Explore", "Tech"]}, 
	"frozen": {"name": "Frozen in Time", "blurb": "Still, beautiful, a little bit chilly.", "tags": ["Art", "Cozy"]}, 
	"more": {"name": "More Is More", "blurb": "Excess is a design pillar.", "tags": ["Chaos", "Action"]}, 
	"break": {"name": "Built to Break", "blurb": "Systems that snap in interesting ways.", "tags": ["Tech", "Chaos"]}, 
	"tiny": {"name": "Tiny Adventures", "blurb": "Small hero, big journey.", "tags": ["Explore", "Action"]}, 
	"paint": {"name": "Paint the World", "blurb": "Color is the mechanic.", "tags": ["Art", "Explore"]}, 
}

const TOOLS:= {
	"duck": {"name": "Rubber Duck", "desc": "Debug fixes 1 extra bug.", "icon": "tool_duck"}, 
	"drink": {"name": "Energy Drink Stash", "desc": "Coffee restores +10 more energy and never builds tolerance.", "icon": "tool_drink"}, 
	"git": {"name": "Version Control", "desc": "Immune to lost work and merge chaos. Cutting features takes no time.", "icon": "tool_git"}, 
	"tests": {"name": "Test Suite", "desc": "Playtests find more hidden bugs, and fixes never cause regressions.", "icon": "tool_tests"}, 
	"headphones": {"name": "Noise-Cancelling Headphones", "desc": "Code adds +1 progress while energy is 50 or more.", "icon": "tool_headphones"}, 
	"webcam": {"name": "Stream Setup", "desc": "+2 hype every time you finish a feature.", "icon": "tool_webcam"}, 
	"monitor": {"name": "Ultrawide Monitor", "desc": "Code and Debug cost 4 less energy.", "icon": "tool_monitor"}, 
	"luckycat": {"name": "Lucky Cat", "desc": "25% less chance to write bugs.", "icon": "tool_luckycat"}, 
}

const ARCHETYPES:= {
	"generalist": {"name": "Generalist", "desc": "Balanced and steady. No quirks, no excuses.", "unlock": "", "portrait_tint": Color(1, 1, 1)}, 
	"hacker": {"name": "Hacker", "desc": "Code +1 progress, but 50% more bugs.", "unlock": "Ship any game", "portrait_tint": Color(0.82, 1.0, 0.9)}, 
	"artist": {"name": "Artist", "desc": "Art and Cozy features +40% fun. Polish takes 1h.", "unlock": "Earn rank B or better", "portrait_tint": Color(1.0, 0.88, 1.0)}, 
	"designer": {"name": "Designer", "desc": "Playtests find 90% of bugs and always build hype. 4 pitch choices.", "unlock": "Earn rank A or better", "portrait_tint": Color(1.0, 0.95, 0.82)}, 
}

const ARCHETYPE_ORDER:= ["generalist", "hacker", "artist", "designer"]


const ACTIONS:= {
	"code": {"name": "Code", "hours": 2.0, "energy": -12, "icon": "act_code", "hint": "Build the focused feature. May write bugs."}, 
	"debug": {"name": "Debug", "hours": 2.0, "energy": -10, "icon": "act_debug", "hint": "Fix 1 known bug, then Bug Bash: click escaping bugs to fix more."}, 
	"playtest": {"name": "Playtest", "hours": 1.0, "energy": -5, "icon": "act_playtest", "hint": "Reveal hidden bugs. Builds hype once 2+ features work."}, 
	"polish": {"name": "Polish", "hours": 2.0, "energy": -10, "icon": "act_polish", "hint": "Add a star to a finished feature (+30% fun each)."}, 
	"coffee": {"name": "Coffee", "hours": 0.5, "energy": 20, "icon": "act_coffee", "hint": "+20 energy fast. Jittery hands write more bugs."}, 
	"nap": {"name": "Nap", "hours": 3.0, "energy": 45, "icon": "act_nap", "hint": "Recover 45 energy."}, 
	"sleep": {"name": "Sleep", "hours": 7.0, "energy": 100, "icon": "act_nap", "hint": "Full recovery. Costs a big chunk of the jam."}, 
	"post": {"name": "Post", "hours": 1.0, "energy": -5, "icon": "act_post", "hint": "Post a devlog. New progress turns into hype; a buggy build gets roasted."}, 
}

const ACTION_ORDER:= ["code", "debug", "playtest", "polish", "coffee", "nap", "sleep", "post"]


const RULES:= ["tiny_laptop", "decaf", "buggy_engine", "short_jam", "grumpy_critics"]
const RULE_ICONS:= {
	"tiny_laptop": "rule_tiny_laptop", "decaf": "rule_decaf", "buggy_engine": "rule_buggy", 
	"short_jam": "rule_short_jam", "grumpy_critics": "rule_grumpy", 
}
const RULE_STEP:= 1.1


const BUDDIES:= ["artist", "composer", "tester"]
const BUDDY_NAMES:= {"artist": "Rui", "composer": "Mika", "tester": "Tess"}


const RIVALS:= {
	"pete": {"name": "Pixel Pete", "target": 1650}, 
	"bea": {"name": "Beret Bea", "target": 1350}, 
	"ronin": {"name": "Null Ronin", "target": 2100}, 
	"gus": {"name": "Gamejam Gus", "target": 1100}, 
	"luna": {"name": "Luna Loop", "target": 1500}, 
	"otto": {"name": "Old Man Otto", "target": 1850}, 
}


const CHAT_HANDLES:= ["PixelPanda", "RogueCoder", "LunaByte", "MapleDev", "ChocoByte", "TinyPixels", 
	"NeonNacho", "BitBard", "QuestKid", "SpriteSprout", "CozyCactus", "LagWizard", "MochiMod", "RetroRin"]
const CHAT_COLORS:= ["ff8fb1", "7ee0c3", "8fb8ff", "ffcf6e", "c9a2ff", "ff9f6e", "9ff08a", "6ee0ff"]


static func rules_for_tier(tier: int) -> Array:
	return RULES.slice(0, clampi(tier, 0, RULES.size()))


static func rules_mult(tier: int) -> float:
	return pow(RULE_STEP, clampi(tier, 0, RULES.size()))

const EVENTS:= {
	"cat": {"title": "Keyboard Cat", "text": "Your cat has claimed the warm keyboard and is typing something very confident.", "image": "ev_cat", 
		"choices": [{"label": "Gently relocate the cat", "hint": "-0.5h"}, {"label": "Let it cook", "hint": "+10 energy, +1 hidden bug"}]}, 
	"pizza": {"title": "Pizza Night", "text": "The delivery arrives. The smell alone restores your will to live.", "image": "ev_pizza", 
		"choices": [{"label": "Proper feast", "hint": "+35 energy, -1h"}, {"label": "Eat over the keyboard", "hint": "+15 energy"}]}, 
	"outage": {"title": "Power Flicker", "text": "The lights stutter. Your monitor blinks. When did you last save?", "image": "ev_outage", 
		"choices": [{"label": "Pray it holds", "hint": "50%: lose 3 progress"}, {"label": "Save everything, twice", "hint": "-1h, safe"}]}, 
	"stream": {"title": "A Streamer Wants a Demo", "text": "A mid-size streamer saw your devlog and wants to play the build live. Right now.", "image": "ev_stream", 
		"choices": [{"label": "Send the build", "hint": "+2 hype per working feature, -1 per bug"}, {"label": "Not ready yet", "hint": "No change"}]}, 
	"scope": {"title": "Scope Creep Whispers", "text": "A voice in the dark: what if it also had... one more huge feature?", "image": "ev_scope", 
		"choices": [{"label": "Add it! (+3 head start)", "hint": "New big feature, +2 hype"}, {"label": "Stay focused", "hint": "Next Code gets double progress"}]}, 
	"merge": {"title": "Merge Conflict", "text": "Two versions of the same file are fighting for their lives.", "image": "ev_merge", 
		"choices": [{"label": "Resolve carefully", "hint": "-2h"}, {"label": "Accept both and pray", "hint": "+2 hidden bugs"}]}, 
	"flow": {"title": "Flow State", "text": "Everything clicks. Time melts. Your fingers know the way.", "image": "ev_flow", 
		"choices": [{"label": "Ride the wave", "hint": "Next 3 Codes double progress"}, {"label": "Make tea first", "hint": "+15 energy, 1 boosted Code"}]}, 
	"crash": {"title": "Mysterious Crash", "text": "The build froze on a black screen. Then it worked again. Suspicious.", "image": "ev_crash", 
		"choices": [{"label": "Investigate", "hint": "-1h, reveal all hidden bugs"}, {"label": "Probably fine", "hint": "+1 hidden bug"}]}, 
	"update": {"title": "Engine Update Available", "text": "A shiny new engine version promises fixes. And, surely, no new problems.", "image": "ev_update", 
		"choices": [{"label": "Update now", "hint": "-1.5h, 50/50: fix 3 or add 3 bugs"}, {"label": "Never touch a running build", "hint": "No change"}]}, 
	"duck": {"title": "Rubber Duck Epiphany", "text": "You explain the code out loud to a rubber duck. The duck seems to understand.", "image": "ev_duck", 
		"choices": [{"label": "Explain everything", "hint": "-1h, fix every known bug in one feature"}, {"label": "Thanks, duck", "hint": "+8 energy"}]}, 
	"doom": {"title": "Doomscrolling Trap", "text": "You opened your phone to check the time. That was a while ago.", "image": "ev_doom", 
		"choices": [{"label": "Put the phone down", "hint": "-8 energy"}, {"label": "Post a GIF of the build", "hint": "-1.5h, +hype"}]}, 
	"friend": {"title": "A Friend Offers Help", "text": "A friend pings you: they have a free evening and opinions about your code.", "image": "ev_friend", 
		"choices": [{"label": "Accept the help", "hint": "+4 progress, 40%: +1 hidden bug"}, {"label": "Decline politely", "hint": "+5 energy"}]}, 
	"idea": {"title": "Shower Thought", "text": "Mid-shower, a brilliant idea arrives fully formed.", "image": "ev_idea", 
		"choices": [{"label": "Apply it to a finished feature", "hint": "+1 star (or +2 hype)"}, {"label": "Tweet the idea", "hint": "+2 hype"}]}, 
	"sale": {"title": "Asset Pack Flash Sale", "text": "A gorgeous asset pack is 90% off for the next hour.", "image": "ev_sale", 
		"choices": [{"label": "Grab it", "hint": "+4 progress to an Art feature (or focus)"}, {"label": "Resist", "hint": "+5 energy (pride)"}]}, 
	"rival": {"title": "The Rival Posts a Teaser", "text": "Your jam rival just posted a gorgeous teaser. The comments are glowing.", "image": "ev_rival", 
		"choices": [{"label": "Challenge accepted", "hint": "+3 hype, -10 energy"}, {"label": "Ignore them", "hint": "+5 energy"}]}, 
}

const RANKS:= [
	{"rank": "S", "min": 2400, "title": "Jam Legend"}, 
	{"rank": "A", "min": 1700, "title": "Crowd Favorite"}, 
	{"rank": "B", "min": 1100, "title": "Solid Entry"}, 
	{"rank": "C", "min": 550, "title": "Charming Mess"}, 
	{"rank": "D", "min": 0, "title": "It Technically Runs"}, 
]

const TITLE_ADJECTIVES:= {
	"Action": ["Hyper", "Turbo", "Blazing"], 
	"Explore": ["Hidden", "Wandering", "Secret"], 
	"Art": ["Painted", "Pastel", "Glowing"], 
	"Tech": ["Clockwork", "Glitch", "Quantum"], 
	"Cozy": ["Cozy", "Sleepy", "Snuggly"], 
	"Chaos": ["Chaotic", "Unhinged", "Wobbly"], 
}

const TITLE_NOUNS:= {
	"player": "Hero", "jump": "Hop", "enemies": "Critters", "coins": "Coins", "health": "Hearts", 
	"gems": "Gems", "keys": "Keys", "flags": "Flags", "boss": "Titan", "bats": "Bats", "water": "Tides", 
	"parallax": "Horizon", "tileset": "Tiles", "sunset": "Sunset", "snow": "Frost", "shake": "Quake", 
	"procgen": "Infinity", "platforms": "Lifts", "coop": "Buddies", "signs": "Trail", "pet": "Pal", 
	"ladders": "Heights", "spikes": "Spikes", "levers": "Secrets", 
}

const TITLE_SUFFIXES:= ["Quest", "Deluxe", "Land", "Odyssey", "Party", "Saga", "Rush", "Dreams"]


static func feature(id: String) -> Dictionary:
	return FEATURES.get(id, {})


static func feature_ids() -> Array:
	return FEATURES.keys()


static func rank_for_score(score: int) -> Dictionary:
	for row: Dictionary in RANKS:
		if score >= int(row.min):
			return row
	return RANKS[RANKS.size() - 1]


static func rank_value(rank: String) -> int:
	match rank:
		"S": return 5
		"A": return 4
		"B": return 3
		"C": return 2
		"D": return 1
	return 0
