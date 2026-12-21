-- dMouseOverCasts tests. Globals provided by the runner: TEST_DIR, ADDON_DIR, SCENARIO.
package.path = TEST_DIR .. "/?.lua;" .. package.path
local M = require("wowmock")

M.toc = SCENARIO == "retail" and 120100 or 16001
M.locale = SCENARIO == "retail" and "enUS" or "ruRU"
-- A client may lack the events the rank menus listen to.
M.unknownEvents = SCENARIO == "retail" and { SPELL_TEXT_UPDATE = true, SPELL_DATA_LOAD_RESULT = true } or nil
M.Install(_G)
if SCENARIO == "ellesmere" or SCENARIO == "later" then
	M.InstallEllesmere(_G)
end

if SCENARIO == "later" then
	-- EllesmereUI is installed, but the player chose the flat look (the shared window).
	dMouseOverCastsDB = { version = 4, style = "flat", chars = {} }
end
if SCENARIO == "ellesmere" then
	-- The player chose EllesmereUI's look (without a choice: the shared window).
	dMouseOverCastsDB = { version = 4, style = "ellesmere", chars = {} }
end

if SCENARIO == "saved" then
	-- Saved by version 1, which bound keys per specialization.
	dMouseOverCastsDB = {
		version = 1,
		enabled = true,
		style = "bogus",
		chars = {
			["Danpiel-Forever"] = { specs = {
				[1] = { binds = {
					{ key = "E", help = "Flash Heal", harm = "Smite", fallback = "bogus", selfCast = "yes" },
					"garbage",
				} },
				[2] = { binds = {
					{ key = "Q", help = "Flash Heal", harm = "Smite" },
					{ key = "R", harm = "Mind Blast", skipDead = false },
				} },
			} },
			["Broken-Realm"] = "garbage",
		},
	}
end

-- Macros as data versions 2 and 3 wrote them, and the text they get now.
local RENEW_BODY = "#showtooltip\n/cast [@mouseover,help,nodead]Flash Heal;[@mouseover,harm,nodead]Smite;"
	.. "[help,nodead]Flash Heal;[harm,nodead]Smite;[@player]Flash Heal"
local SMITE_BODY = "#showtooltip\n/cast [@mouseover,harm,nodead]Smite;[harm,nodead]Smite"
local RENEW_SHORT = "#showtooltip\n/cast [@mouseover,help,nodead]Flash Heal;[@mouseover,harm,nodead][harm,nodead]Smite;Flash Heal"
local SMITE_SHORT = "#showtooltip\n/cast [@mouseover,harm,nodead][harm,nodead]Smite"
local FLAMESTRIKE = "/cast [@cursor] Flamestrike"

if SCENARIO == "long" then
	-- Saved by data version 3, which named the helpful spell three times and the harmful one twice.
	dMouseOverCastsDB = {
		version = 3,
		chars = {
			["Danpiel-Forever"] = { macros = {
				{ name = "Renew", customName = "Renew", scope = "general", created = true, help = "Flash Heal", harm = "Smite" },
				-- These spells did not fit, so the game macro still has the text of the pair before.
				{ name = "Touch", customName = "Touch", scope = "char", created = true, help = "Целительное прикосновение", harm = "Лунный огонь" },
				{ name = "Own", customName = "Own", scope = "char", created = true, custom = true, macro = FLAMESTRIKE },
				-- And these never did: no game macro yet.
				{ name = "", scope = "char", created = false, help = "Целительное прикосновение", harm = "Гнев" },
			} },
		},
	}
	M.macros.general[1] = { name = "Renew", icon = M.QUESTION_MARK, body = RENEW_BODY }
	M.macros.char[1] = { name = "Touch", icon = M.QUESTION_MARK, body = RENEW_BODY }
	M.macros.char[2] = { name = "Own", icon = M.QUESTION_MARK, body = FLAMESTRIKE }
end

if SCENARIO == "pinned" then
	-- Saved by data version 2, which wrote the icon of the spell shown at that moment into every
	-- macro it edited: the buttons were stuck on the helpful spell.
	dMouseOverCastsDB = {
		version = 2,
		chars = {
			["Danpiel-Forever"] = { macros = {
				{ name = "Renew", customName = "Renew", scope = "general", created = true, help = "Flash Heal", harm = "Smite" },
				{ name = "Smite", scope = "char", created = true, harm = "Smite" },
				{ name = "Gone", customName = "Gone", scope = "char", created = true, help = "Lesser Heal" },
				{ name = "", scope = "char", created = false, help = "Resurrection" },
			} },
			["Alt-Forever"] = { macros = {
				{ name = "Alt", scope = "char", created = true, harm = "Mind Blast" },
			} },
		},
	}
	M.macros.general[1] = { name = "Renew", icon = 3061, body = RENEW_BODY }
	M.macros.char[1] = { name = "Smite", icon = 1585, body = SMITE_BODY }
	M.macros.char[2] = { name = "Mine", icon = 3061, body = "#showtooltip\n/cast Flash Heal" }
	M.inCombat = true -- /reload in the middle of a fight
end

local passed, failed = 0, 0
local report = print -- the runner's: some tests catch what the addon prints
local function check(cond, label)
	if cond then
		passed = passed + 1
	else
		failed = failed + 1
		report("FAIL [" .. SCENARIO .. "] " .. label)
	end
end

M.spells = {
	[2050] = { name = "Lesser Heal", rank = "Rank 1", help = true }, [2052] = { name = "Lesser Heal", rank = "Rank 2", help = true },
	[2061] = { name = "Flash Heal", help = true }, [585] = { name = "Smite", harm = true },
	[2006] = { name = "Resurrection", help = true }, [8092] = { name = "Mind Blast", harm = true },
	[47540] = { name = "Penance", help = true, harm = true }, [15473] = { name = "Shadowform" },
	[774] = { name = "Омоложение", help = true }, [8921] = { name = "Лунный огонь", harm = true },
	[20711] = { name = "Spirit of Redemption" }, [34914] = { name = "Vampiric Touch", harm = true },
	[6603] = { name = "Auto Attack", harm = true }, [9999] = { name = "Greater Heal", help = true },
	[10059] = { name = "Portal: Stormwind" }, [11416] = { name = "Portal: Ironforge" },
}
-- The spellbook: a spell on two tabs, a passive one, a lower rank, a rank not learned yet, a
-- flyout with one known portal, the tab of another specialization and a hidden tab.
M.book = {
	{ name = "General", items = { { id = 2061 }, { id = 20711, passive = true } } },
	{ name = "Priest", items = {
		{ id = 2052 }, { id = 2050, lowRank = true }, { id = 2061 }, { id = 585 }, { id = 8092 }, { id = 2006 },
		{ id = 47540 }, { id = 15473 }, { id = 774 }, { id = 8921 }, { id = 9999, future = true }, { flyout = 1 },
	} },
	{ name = "Shadow", offSpec = 258, items = { { id = 34914 } } },
	{ name = "Hidden", hidden = true, items = { { id = 6603 } } },
}
M.flyouts = { [1] = { { id = 10059, known = true }, { id = 11416 } } }
local HAS_RANKS = M.toc == 16001 -- only WoW Forever lists lower ranks

-- Load the addon in TOC order ---------------------------------------------
local ns = {}
local files = {}
for line in io.lines(ADDON_DIR .. "/dMouseOverCasts.toc") do
	if line:match("%.lua%s*$") then
		files[#files + 1] = line:gsub("%s+$", "")
	end
end
check(#files == 11, "toc lists 11 lua files")
-- The game reads the file list when it starts: after an update with the game running /reload
-- loads the new files of the old list only, the files the new version added are missing.
local ADDED = { ["LibDanpielUI.lua"] = true, ["Skin.lua"] = true, ["Page.lua"] = true, ["Ellesmere.lua"] = true }
for _, file in ipairs(files) do
	if not (SCENARIO == "stale" and ADDED[file]) then
		local chunk = assert(loadfile(ADDON_DIR .. "/" .. file))
		chunk("dMouseOverCasts", ns)
	end
end

local Macro, Macros, Profile, Options = ns.Macro, ns.Macros, ns.Profile, ns.Options

-- Macro builder ------------------------------------------------------------
local function entry(fields)
	local e = Profile.NewEntry()
	for k, v in pairs(fields) do e[k] = v end
	return e
end

check(Macro.Build(entry({ help = "Flash Heal", harm = "Smite" }))
	== "#showtooltip\n/cast [@mouseover,help,nodead]Flash Heal;[@mouseover,harm,nodead][harm,nodead]Smite;Flash Heal",
	"both spells, all fallbacks: the mouse, the enemy target, a plain cast")
check(Macro.Build(entry({ help = "Flash Heal", harm = "Smite", selfCast = false }))
	== "#showtooltip\n/cast [@mouseover,help,nodead]Flash Heal;[@mouseover,harm,nodead][harm,nodead]Smite;[help,nodead]Flash Heal",
	"both spells, no self-cast: only a friendly target gets the helpful spell")
check(Macro.Build(entry({ help = "Flash Heal", harm = "Smite", fallback = "none" }))
	== "#showtooltip\n/cast [@mouseover,harm,nodead]Smite;[@mouseover,help,nodead][@player]Flash Heal",
	"both spells, the mouse or yourself: each name once")
check(Macro.Build(entry({ help = "Flash Heal", harm = "Smite", fallback = "none", selfCast = false }))
	== "#showtooltip\n/cast [@mouseover,help,nodead]Flash Heal;[@mouseover,harm,nodead]Smite", "both spells, the mouse only")
check(Macro.Build(entry({ help = "Flash Heal" }))
	== "#showtooltip\n/cast [@mouseover,help,nodead][]Flash Heal", "helpful only, all fallbacks")
check(Macro.Build(entry({ help = "Flash Heal", fallback = "none" }))
	== "#showtooltip\n/cast [@mouseover,help,nodead][@player]Flash Heal", "helpful only, the mouse or yourself")
check(Macro.Build(entry({ help = "Flash Heal", fallback = "none", selfCast = false }))
	== "#showtooltip\n/cast [@mouseover,help,nodead]Flash Heal", "helpful only, no fallbacks")
check(Macro.Build(entry({ harm = "Smite" }))
	== "#showtooltip\n/cast [@mouseover,harm,nodead][harm,nodead]Smite", "harmful only: no self-cast")
check(Macro.Build(entry({ help = "Resurrection", skipDead = false, selfCast = false }))
	== "#showtooltip\n/cast [@mouseover,help][help]Resurrection", "resurrection keeps dead units")
check(Macro.Build(entry({ help = "  " })) == nil, "no spells, no macro")
check(not Macro.Build(entry({ harm = "Smite; [@player] Evil\n/run x()" })):find("[;\n]/run"), "spell text cannot add clauses or lines")
check(Macro.Build(entry({ custom = true, macro = " /cast [@cursor] Flamestrike ", help = "x" })) == "/cast [@cursor] Flamestrike", "custom macro")
local russian = Macro.Build(entry({ help = "Быстрое исцеление", harm = "Кара" }))
check(#russian <= 255 and Macro.Problem(russian) == nil, "typical Russian macro fits in 255 bytes (" .. #russian .. ")")
-- Long names: 49 and 23 bytes. Named three and two times, as before, they took 299 bytes.
local long = Macro.Build(entry({ help = "Целительное прикосновение", harm = "Лунный огонь" }))
check(long == "#showtooltip\n/cast [@mouseover,help,nodead]Целительное прикосновение;"
	.. "[@mouseover,harm,nodead][harm,nodead]Лунный огонь;Целительное прикосновение" and #long == 203 and Macro.Problem(long) == nil,
	"long Russian names fit: the helpful spell twice, the harmful one once")
local function times(text, name)
	return select(2, text:gsub(name, ""))
end
for _, selfCast in ipairs({ true, false }) do
	local once = Macro.Build(entry({ help = "Flash Heal", harm = "Smite", fallback = "none", selfCast = selfCast }))
	check(times(once, "Flash Heal") == 1 and times(once, "Smite") == 1, "without the target every name is written once")
	for _, fallback in ipairs({ "target", "none" }) do
		local single = Macro.Build(entry({ help = "Flash Heal", fallback = fallback, selfCast = selfCast }))
		check(times(single, "Flash Heal") == 1, "one spell is always written once")
	end
end
check(Macro.Problem(string.rep("a", 256)) == "toolong" and Macro.Problem(nil) == "empty", "macro problems")

-- Helpful spells for Shift, Ctrl and Alt
check(Macro.Build(entry({ help = "Flash Heal", shift = "Lesser Heal", harm = "Smite" }))
	== "#showtooltip\n/cast [mod:shift,@mouseover,help,nodead]Lesser Heal;[@mouseover,help,nodead]Flash Heal;"
	.. "[@mouseover,harm,nodead][harm,nodead]Smite;[mod:shift]Lesser Heal;Flash Heal",
	"a variant for Shift, all fallbacks: the friend under the mouse, the enemies, then a plain cast")
check(Macro.Build(entry({ help = "Flash Heal", shift = "Lesser Heal", harm = "Smite", skipDead = false }))
	== "#showtooltip\n/cast [mod:shift,@mouseover,help]Lesser Heal;[@mouseover,help]Flash Heal;[@mouseover,harm][harm]Smite;[mod:shift]Lesser Heal;Flash Heal",
	"the same with dead units kept")
check(Macro.Build(entry({ help = "Flash Heal", shift = "Lesser Heal", harm = "Smite", selfCast = false }))
	== "#showtooltip\n/cast [mod:shift,@mouseover,help,nodead]Lesser Heal;[@mouseover,help,nodead]Flash Heal;"
	.. "[@mouseover,harm,nodead][harm,nodead]Smite;[mod:shift,help,nodead]Lesser Heal;[help,nodead]Flash Heal",
	"a variant, no self-cast")
check(Macro.Build(entry({ help = "Flash Heal", shift = "Lesser Heal", harm = "Smite", fallback = "none" }))
	== "#showtooltip\n/cast [@mouseover,harm,nodead]Smite;[mod:shift,@mouseover,help,nodead][mod:shift,@player]Lesser Heal;"
	.. "[@mouseover,help,nodead][@player]Flash Heal",
	"a variant, the mouse or yourself")
check(Macro.Build(entry({ help = "Flash Heal", shift = "Lesser Heal", harm = "Smite", fallback = "none", selfCast = false }))
	== "#showtooltip\n/cast [mod:shift,@mouseover,help,nodead]Lesser Heal;[@mouseover,help,nodead]Flash Heal;[@mouseover,harm,nodead]Smite",
	"a variant, the mouse only")
check(Macro.Build(entry({ help = "Flash Heal", shift = "Lesser Heal" }))
	== "#showtooltip\n/cast [mod:shift,@mouseover,help,nodead][mod:shift]Lesser Heal;[@mouseover,help,nodead][]Flash Heal",
	"helpful spells only: a plain cast for each")
check(Macro.Build(entry({ help = "Flash Heal", ctrl = "Lesser Heal(Rank 1)", alt = "Resurrection", shift = " ", fallback = "none", selfCast = false }))
	== "#showtooltip\n/cast [mod:ctrl,@mouseover,help,nodead]Lesser Heal(Rank 1);[mod:alt,@mouseover,help,nodead]Resurrection;[@mouseover,help,nodead]Flash Heal",
	"Ctrl and Alt, in the order of the keys, with a rank")
check(Macro.Build(entry({ alt = "Lesser Heal", fallback = "none", selfCast = false }))
	== "#showtooltip\n/cast [mod:alt,@mouseover,help,nodead]Lesser Heal", "a variant alone makes a macro")
check(Macro.Build(entry({ shift = "Lesser Heal", harm = "Smite" }))
	== "#showtooltip\n/cast [mod:shift,@mouseover,help,nodead]Lesser Heal;[@mouseover,harm,nodead][harm,nodead]Smite;[mod:shift]Lesser Heal",
	"a variant and a harmful spell, nothing helpful without the key")

-- Two ways to write both spells with the target: the helpful names twice with short conditions, or
-- once with long ones. The first while it fits, otherwise the shorter.
local pair = { help = "Быстрое исцеление", shift = "Малое исцеление", harm = "Кара" }
local layouts = Macro.Layouts(entry(pair))
local ONCE = "#showtooltip\n/cast [@mouseover,harm,nodead]Кара;[mod:shift,@mouseover,help,nodead][mod:shift,noharm][mod:shift,dead]Малое исцеление;"
	.. "[@mouseover,help,nodead][noharm][dead]Быстрое исцеление;[harm,nodead]Кара"
check(#layouts == 2 and #layouts[1] == 261 and layouts[2] == ONCE and #ONCE == 243, "Russian names with a variant: 261 bytes with the names twice, 243 with them once")
check(Macro.Build(entry(pair)) == ONCE and Macro.Problem(ONCE) == nil, "the one that fits is used")
check(#Macro.Layouts(entry({ help = "Flash Heal", shift = "Lesser Heal", harm = "Smite" })) == 2
	and #Macro.Layouts(entry({ help = "Flash Heal", shift = "Lesser Heal", harm = "Smite", fallback = "none" })) == 1
	and #Macro.Layouts(entry({ help = "Flash Heal", shift = "Lesser Heal" })) == 1 and #Macro.Layouts(entry({ harm = "Smite" })) == 1
	and #Macro.Layouts(entry({})) == 0, "only both spells with the target can be written in two ways")
local wide = string.rep("я", 40)
local rescued = Macro.Build(entry({ help = wide, harm = "Лунный огонь" }))
check(rescued == "#showtooltip\n/cast [@mouseover,harm,nodead]Лунный огонь;[@mouseover,help,nodead][noharm][dead]" .. wide .. ";[harm,nodead]Лунный огонь"
	and Macro.Problem(rescued) == nil, "a name too long to be written twice is written once (" .. #rescued .. ")")
local two = Macro.Build(entry({ help = "Flash Heal", shift = "Lesser Heal", alt = "Resurrection", harm = "Smite" }))
check(Macro.Problem(two) == nil and times(two, "Resurrection") == 2, "two variants and a harmful spell with all fallbacks fit (" .. #two .. ")")
local full = Macro.Build(entry({ help = "Flash Heal", shift = "Lesser Heal", ctrl = "Resurrection", alt = "Penance", harm = "Smite" }))
check(Macro.Problem(full) == "toolong", "three variants with all fallbacks do not fit either way (" .. #full .. ")")
full = Macro.Build(entry({ help = "Flash Heal", shift = "Lesser Heal", ctrl = "Resurrection", alt = "Penance", harm = "Smite", fallback = "none", selfCast = false }))
check(Macro.Problem(full) == nil and times(full, "Flash Heal") == 1 and times(full, "Penance") == 1 and times(full, "Smite") == 1,
	"for the unit under the mouse alone they do, every name once (" .. #full .. ")")
check(Macro.First(entry({ shift = "Lesser Heal(Rank 1)", harm = "Smite" })) == "Lesser Heal(Rank 1)" and Macro.First(entry({})) == nil
	and Macros.AutoName(entry({ shift = "Lesser Heal(Rank 1)", harm = "Smite" })) == "Lesser Heal" and Macros.AutoName(entry({})) == "dMouseOver",
	"a macro is named after its first spell")
check(ns.Utf8Truncate("Быстрое исцеление", 7) == "Быстрое" and ns.Utf8Truncate("abc", 16) == "abc", "UTF-8 truncation")

-- What the generated macro casts, read the way the game reads it --------------
local function casts(fields, units)
	M.units = units
	local spell = M.MacroSpell(Macro.Build(entry(fields)))
	M.units = {}
	return spell
end
local FRIEND, ENEMY, CORPSE = { friend = true }, { friend = false }, { friend = false, dead = true }
local both = { help = "Flash Heal", harm = "Smite" }
check(casts(both, { mouseover = FRIEND }) == "Flash Heal", "friend under the mouse: helpful spell")
check(casts(both, { mouseover = ENEMY }) == "Smite", "enemy under the mouse: harmful spell")
check(casts(both, { mouseover = ENEMY, target = FRIEND }) == "Smite", "enemy under the mouse wins over a friendly target")
check(casts(both, { mouseover = FRIEND, target = ENEMY }) == "Flash Heal", "friend under the mouse wins over an enemy target")
check(casts(both, { target = ENEMY }) == "Smite", "nothing under the mouse: harmful spell on the enemy target")
check(casts(both, { target = FRIEND }) == "Flash Heal", "nothing under the mouse: helpful spell on the friendly target")
check(casts(both, {}) == "Flash Heal", "nobody around: the helpful spell, cast the way its button casts it")
check(casts(both, { mouseover = CORPSE }) == "Flash Heal", "dead enemy under the mouse is skipped")
check(casts({ harm = "Smite" }, { mouseover = ENEMY }) == "Smite", "harmful only: enemy under the mouse")
check(casts({ harm = "Smite" }, { mouseover = FRIEND }) == nil, "harmful only: nothing cast on a friend")
check(casts({ harm = "Smite", fallback = "none" }, { target = ENEMY }) == nil, "no fallback: the target is ignored")
check(casts({ help = "Flash Heal", harm = "Smite", selfCast = false }, {}) == nil, "no self-cast: nothing cast with nobody around")

-- Variants: the key that is held picks the helpful spell
local keyed = { help = "Flash Heal", shift = "Lesser Heal", alt = "Resurrection", harm = "Smite" }
local function held(fields, units, mods)
	M.mods = mods
	local spell = casts(fields, units)
	M.mods = {}
	return spell
end
check(held(keyed, { mouseover = FRIEND }, {}) == "Flash Heal", "no key: the helpful spell")
check(held(keyed, { mouseover = FRIEND }, { shift = true }) == "Lesser Heal", "Shift: its variant")
check(held(keyed, { mouseover = FRIEND }, { alt = true }) == "Resurrection", "Alt: its variant")
check(held(keyed, { mouseover = FRIEND }, { ctrl = true }) == "Flash Heal", "a key without a variant: the helpful spell")
check(held(keyed, { mouseover = FRIEND }, { shift = true, alt = true }) == "Lesser Heal", "two keys: the first in the order Shift, Ctrl, Alt")
check(held(keyed, { mouseover = ENEMY }, { shift = true }) == "Smite", "the harmful spell does not look at the keys")
check(held(keyed, { target = ENEMY }, { shift = true }) == "Smite", "an enemy target still gets the harmful spell")
check(held(keyed, { target = FRIEND }, { shift = true }) == "Lesser Heal" and held(keyed, {}, { alt = true }) == "Resurrection",
	"the variant goes to the friendly target or yourself like the spell itself")

-- Every set of options and spells, with every unit under the mouse and in the target and every key
-- held, against the order the options stand for: the unit under the mouse, then the target, then
-- yourself. The second value is the unit the macro names; nil is a cast the game aims itself.
local DEAD_FRIEND = { friend = true, dead = true }
local UNITS = { false, FRIEND, ENEMY, DEAD_FRIEND, CORPSE }
local function wanted(fields, units, mods)
	local function suits(unit, friend)
		return unit and unit.friend == friend and not (fields.skipDead and unit.dead)
	end
	local help = fields.help
	for index = #Macro.MODS, 1, -1 do
		local mod = Macro.MODS[index]
		if mods[mod] and fields[mod] then
			help = fields[mod]
		end
	end
	local harm, target = fields.harm, fields.fallback == "target"
	-- (an area spell counts as one only while its side has a spell for some key)
	if fields.cursor == "harm" and harm then
		if help and suits(units.mouseover, true) then
			return help, "mouseover"
		end
		return harm, "cursor"
	elseif fields.cursor == "help" and (fields.help or fields.shift or fields.ctrl or fields.alt) then
		if harm and suits(units.mouseover, false) then
			return harm, "mouseover"
		elseif help then
			return help, "cursor"
		end
		return nil
	end
	if help and suits(units.mouseover, true) then
		return help, "mouseover"
	elseif harm and suits(units.mouseover, false) then
		return harm, "mouseover"
	elseif fields.focus and help and suits(units.focus, true) then
		return help, "focus"
	elseif fields.focus and harm and suits(units.focus, false) then
		return harm, "focus"
	elseif target and harm and suits(units.target, false) then
		return harm
	elseif target and help and (fields.selfCast or suits(units.target, true)) then
		return help -- with the self-cast a plain cast: the friendly target, else yourself
	elseif help and fields.selfCast then
		return help, "player"
	end
end
local SPELL_SETS = {
	both, { help = "Flash Heal" }, { harm = "Smite" },
	{ help = "Flash Heal", shift = "Renew", harm = "Smite" },
	{ help = "Flash Heal", ctrl = "Renew", alt = "Heal" },
	{ help = "Flash Heal", shift = "Renew", ctrl = "Heal", alt = "Lesser Heal", harm = "Smite" },
	{ shift = "Renew", harm = "Smite" },
	{ alt = "Renew" },
}
local MOD_SETS = { {}, { shift = true }, { ctrl = true }, { alt = true }, { shift = true, alt = true }, { ctrl = true, alt = true } }
local cases, layoutCount, wrong = 0, 0, {}
for _, spells in ipairs(SPELL_SETS) do
	for _, fallback in ipairs({ "target", "none" }) do
		for _, selfCast in ipairs({ true, false }) do
			for _, skipDead in ipairs({ true, false }) do
				local fields = { fallback = fallback, selfCast = selfCast, skipDead = skipDead }
				for field, spell in pairs(spells) do
					fields[field] = spell
				end
				-- Every way the macro can be written has to cast the same.
				local texts = Macro.Layouts(entry(fields))
				local built = Macro.Build(entry(fields))
				if built ~= texts[1] and built ~= texts[2] then
					wrong[#wrong + 1] = "not a layout: " .. tostring(built)
				end
				for _, text in ipairs(texts) do
					layoutCount = layoutCount + 1
					for _, mods in ipairs(MOD_SETS) do
						M.mods = mods
						for _, mouseover in ipairs(UNITS) do
							for _, target in ipairs(UNITS) do
								M.units = { mouseover = mouseover or nil, target = target or nil }
								local spell, unit = M.MacroSpell(text)
								local wantedSpell, wantedUnit = wanted(fields, M.units, mods)
								cases = cases + 1
								if spell ~= wantedSpell or unit ~= wantedUnit then
									wrong[#wrong + 1] = text
								end
							end
						end
					end
				end
			end
		end
	end
end
M.units, M.mods = {}, {}
check(layoutCount == 80 and cases == 12000 and #wrong == 0, "every set of options casts the right spell at the right unit, however it is written (" .. #wrong .. " of " .. cases .. " wrong: " .. tostring(wrong[1]) .. ")")

-- The same with the focus, and with an area spell at the cursor (the focus changes nothing there).
cases, wrong = 0, {}
for _, spells in ipairs(SPELL_SETS) do
	for option = 0, 7 do
		for _, extra in ipairs({ { focus = true }, { cursor = "harm" }, { cursor = "help", focus = true } }) do
			local fields = { fallback = option % 2 == 0 and "target" or "none", selfCast = option % 4 < 2, skipDead = option < 4 }
			for field, value in pairs(spells) do fields[field] = value end
			for field, value in pairs(extra) do fields[field] = value end
			for _, text in ipairs(Macro.Layouts(entry(fields))) do
				for _, mods in ipairs(MOD_SETS) do
					M.mods = mods
					for _, mouseover in ipairs(UNITS) do
						for _, focus in ipairs(UNITS) do
							for _, target in ipairs({ false, FRIEND, ENEMY }) do
								M.units = { mouseover = mouseover or nil, focus = focus or nil, target = target or nil }
								local spell, unit = M.MacroSpell(text)
								local wantedSpell, wantedUnit = wanted(fields, M.units, mods)
								cases = cases + 1
								if spell ~= wantedSpell or unit ~= wantedUnit then
									wrong[#wrong + 1] = text
								end
							end
						end
					end
				end
			end
		end
	end
end
M.units, M.mods = {}, {}
check(cases > 80000 and #wrong == 0, "the focus and the cursor (" .. #wrong .. " of " .. cases .. " wrong: " .. tostring(wrong[1]) .. ")")
check(Macro.Build(entry({ help = "Flash Heal", harm = "Smite", focus = true }))
	== "#showtooltip\n/cast [@mouseover,harm,nodead]Smite;[@mouseover,help,nodead][@focus,help,nodead]Flash Heal;"
	.. "[@focus,harm,nodead][harm,nodead]Smite;Flash Heal", "both spells with the focus")
check(Macro.Build(entry({ help = "Flash Heal", harm = "Blizzard", cursor = "harm" }))
	== "#showtooltip\n/cast [@mouseover,help,nodead]Flash Heal;[@cursor]Blizzard", "a harmful area spell")
check(Macro.Build(entry({ harm = "Blizzard", cursor = "harm" })) == "#showtooltip\n/cast [@cursor]Blizzard", "an area spell alone")
check(Macro.Build(entry({ harm = "Smite", cursor = "help" })) == SMITE_SHORT, "an area spell that is not there: the usual macro")
check(#Macro.Build(entry({ help = "Быстрое исцеление", harm = "Кара", focus = true })) <= 255, "Russian names with the focus fit")

-- Spell input ---------------------------------------------------------------
local text, icon, known = ns.ResolveSpell("2061")
check(text == "Flash Heal" and icon == 3061 and known, "spell ID resolves to its name")
check(ns.ResolveSpell("|cff71d5ff|Hspell:585:0|h[Smite]|h|r") == "Smite", "spell link resolves")
text, icon, known = ns.ResolveSpell("Lesser Heal(Rank 1)")
check(text == "Lesser Heal(Rank 1)" and known and icon == 3052, "explicit rank is kept")
text, icon, known = ns.ResolveSpell("Healthstone")
check(text == "Healthstone" and not known, "unknown names are kept as typed")
check(ns.ResolveSpell("999999") == nil, "unknown spell ID is rejected")

-- Spellbook list: what is offered -----------------------------------------------
local function texts(items)
	local list = {}
	for i, item in ipairs(items) do
		list[i] = (item.spell or item).text
	end
	return table.concat(list, ", ")
end
local RANK1 = HAS_RANKS and ", Lesser Heal(Rank 1)" or ""
local book = ns.Spellbook.Read()
check(texts(book) == "Flash Heal, Lesser Heal" .. RANK1 .. ", Smite, Mind Blast, Resurrection, Penance, Shadowform, Омоложение, Лунный огонь, Portal: Stormwind",
	"spellbook: castable spells once, known flyout spells, nothing passive, unlearned, off-spec or hidden")
check(book[1].icon == 3061 and book[#book].icon == 11059, "spellbook icons")
local function search(query, kind)
	return texts(ns.Spellbook.Search(book, query, kind))
end
check(search("", "help") == "Flash Heal, Lesser Heal, Penance, Resurrection, Омоложение, Mind Blast, Portal: Stormwind, Shadowform, Smite, Лунный огонь",
	"no text: the whole book, spells for friends first")
check(search("", "harm") == "Mind Blast, Penance, Smite, Лунный огонь, Flash Heal, Lesser Heal, Portal: Stormwind, Resurrection, Shadowform, Омоложение",
	"no text: the whole book, spells for enemies first")
check(search("he", "help") == "Flash Heal, Lesser Heal", "text anywhere in the name")
check(search("s", "harm") == "Smite, Mind Blast, Shadowform, Flash Heal, Lesser Heal, Portal: Stormwind, Resurrection",
	"fitting spells first, then names starting with the text")
check(search("ОМОЛ", "help") == "Омоложение" and search(" лунный О", "harm") == "Лунный огонь", "Cyrillic letters match in any case")
check(ns.Fold("ЁЖ в ÄÖ Abc") == "ёж в äö abc", "capitals folded")
check(search("lesser h", "help") == "Lesser Heal", "lower ranks stay out while the name is being typed")
check(search("Lesser Heal", "help") == "Lesser Heal" .. RANK1, "whole name typed: its lower ranks follow")
check(search("lesser heal(rank 1)", "help") == (HAS_RANKS and "Lesser Heal(Rank 1)" or ""), "a rank typed in full")
check(search("healthstone", "help") == "", "nothing for a name the book does not have")
local heals = {
	{ text = "Healing Rain", name = "Healing Rain", key = "healing rain", nameKey = "healing rain", harm = true },
	{ text = "Heal", name = "Heal", key = "heal", nameKey = "heal" },
}
check(texts(ns.Spellbook.Search(heals, "heal", "harm")) == "Heal, Healing Rain", "the spell typed in full comes first")
-- The ranks of a spell, for the rank menu
local function ranks(text)
	local name, rank, list = ns.Spellbook.Ranks(book, text)
	local parts = {}
	for i, item in ipairs(list or {}) do
		parts[i] = item.rank .. "=" .. item.text
	end
	return name .. "|" .. tostring(rank) .. "|" .. (list and table.concat(parts, ",") or "none")
end
check(ns.Spellbook.HasRanks() == HAS_RANKS, "only WoW Forever keeps the lower ranks")
if HAS_RANKS then
	local LESSER = "Rank 2=Lesser Heal(Rank 2),Rank 1=Lesser Heal(Rank 1)"
	check(ranks("Lesser Heal") == "Lesser Heal|nil|" .. LESSER, "ranks of a spell, highest first, the name alone is the highest")
	check(ranks(" lesser heal(rank 1) ") == "Lesser Heal|rank 1|" .. LESSER and ranks("Lesser Heal (Rank 2)") == "Lesser Heal|Rank 2|" .. LESSER,
		"a rank in the text is found in any case")
else
	check(ranks("Lesser Heal") == "Lesser Heal|nil|none", "no ranks to choose from without them in the book")
end
check(ranks("Flash Heal") == "Flash Heal|nil|none" and ranks("Healthstone") == "Healthstone|nil|none" and ranks("") == "|nil|none",
	"no ranks for a spell with one rank or a name the book does not have")
C_SpellBook.GetSpellBookItemInfo, heals = nil, C_SpellBook.GetSpellBookItemInfo
check(#ns.Spellbook.Read() == 0, "a client without this spellbook API: no list, no error")
C_SpellBook.GetSpellBookItemInfo = heals

-- Startup ------------------------------------------------------------------
if SCENARIO == "stale" then
	local said = {}
	local realPrint = print
	print = function(...) said[#said + 1] = table.concat({ ... }, " ") end
	local ok, err = pcall(function()
		M.FireEvent("ADDON_LOADED", "dMouseOverCasts")
		M.FireEvent("PLAYER_LOGIN")
		SlashCmdList.DMOUSEOVERCASTS("")
		dMouseOverCasts_OnAddonCompartmentClick()
		M.FireEvent("UPDATE_MACROS")
		M.FireEvent("PLAYER_REGEN_ENABLED")
	end)
	print = realPrint
	check(ok, "new files missing after /reload: no error (" .. tostring(err) .. ")")
	check(#said == 3 and said[1]:find("/reload", 1, true) and said[3] == said[1], "the addon asks for a restart of the game: at login and on every try to open it")
	check(#M.categories == 0 and (M.macroWrites or 0) == 0 and dMouseOverCastsDB == nil, "and touches nothing until then")
	return print(string.format("RESULT %s passed=%d failed=%d", SCENARIO, passed, failed))
end
M.FireEvent("ADDON_LOADED", "dMouseOverCasts")
M.FireEvent("PLAYER_LOGIN")
-- The settings window Danpiel's addons share (/daddons), at this addon's page.
local function Shared()
	local ui = ns.DanpielUI
	return ui.frame and ui.frame:IsShown() and ui.active == "dMouseOverCasts" or false
end
local function SharedHost()
	local ui = ns.DanpielUI
	return ui.frame and ui.frame.hosts.dMouseOverCasts
end
check(ns.isForever == (SCENARIO ~= "retail"), "game detection")
check(dMouseOverCastsDB.version == 4 and dMouseOverCastsDB.chars["Danpiel-Forever"], "character profile created")
check(#M.categories == 0 and ns.DanpielUI.actions["dMouseOverCasts"], "shared settings only")
check(M.euiRegistered == (SCENARIO == "ellesmere" and 1 or nil), "a section in EllesmereUI's panel only in the EllesmereUI look")
local Ellesmere = ns.Ellesmere

if SCENARIO == "later" then
	check(dMouseOverCastsDB.style == "flat" and Options:Style() == "flat", "the chosen look is kept")
	SlashCmdList.DMOUSEOVERCASTS("")
	check(Shared() and not M.euiPanel:IsShown(), "flat look with EllesmereUI installed: the shared window")
	local entries = Options:StyleEntries()
	check(entries[1].value == "ellesmere" and not entries[1].disabled, "EllesmereUI can be chosen")
	SlashCmdList.DMOUSEOVERCASTS("style ellesmere")
	check(Shared(), "the settings move on the next frame")
	M.RunTimers()
	check(dMouseOverCastsDB.style == "ellesmere" and M.euiRegistered == 1 and M.euiPanel:IsShown() and not Shared()
		and Options.pages.flat.frame:GetParent() == Ellesmere.host and Options.pages.flat.frame:IsVisible(),
		"EllesmereUI chosen later: the section is added then and the page moves into it")
	return print(string.format("RESULT %s passed=%d failed=%d", SCENARIO, passed, failed))
end

-- The icon the game shows for a macro right now.
local function shown(name)
	local _, icon = GetMacroInfo(GetMacroIndexByName(name))
	return icon
end

if SCENARIO == "pinned" then
	local entries = Profile:GetEntries()
	check(#entries == 4 and (M.macroWrites or 0) == 0 and M.Macro("Renew").icon == 3061, "no macro touched in combat")
	M.units = { mouseover = ENEMY }
	check(shown("Renew") == 3061, "pinned icon ignores the enemy under the mouse")
	M.inCombat = false
	M.FireEvent("PLAYER_REGEN_ENABLED")
	check(M.Macro("Renew").icon == Macros.ICON and M.Macro("Smite").icon == Macros.ICON, "pinned icons replaced by the question mark after combat")
	check(M.Macro("Renew").body == RENEW_SHORT and M.Macro("Renew").scope == "general" and M.Macro("Smite").body == SMITE_SHORT,
		"the same write shortens the text, the place is untouched")
	check(M.Macro("Mine").icon == 3061, "the player's own macro keeps its icon")
	check(M.macroWrites == 2 and #M.macros.char == 2 and #M.macros.general == 1, "one write per pinned macro, none created")
	check(shown("Renew") == 1585, "enemy under the mouse: the button shows the harmful spell")
	M.units = { mouseover = FRIEND }
	check(shown("Renew") == 3061, "friend under the mouse: the button shows the helpful spell")
	M.units = {}
	check(shown("Smite") == Macros.ICON, "harmful only, nobody to hit: question mark")
	check(not entries[1].rewrite and not entries[2].rewrite, "restored macros are not flagged any more")
	check(entries[3].rewrite == true and not entries[4].rewrite, "a deleted macro waits, a macro never created needs nothing")
	check(dMouseOverCastsDB.chars["Alt-Forever"].macros[1].rewrite == true, "another character's macro waits for that character")
	M.FireEvent("UPDATE_MACROS")
	M.FireEvent("PLAYER_REGEN_ENABLED")
	check(M.macroWrites == 2, "icons restored once")
	Macros:PickUp(entries[3])
	check(M.Macro("Gone").icon == Macros.ICON and not entries[3].rewrite and M.macroWrites == 3, "deleted macro created again with the question mark")
	-- Next login: the data is of the current version now.
	Profile:Init()
	M.FireEvent("PLAYER_LOGIN")
	local flagged = 0
	for _, e in ipairs(Profile:GetEntries()) do
		flagged = flagged + (e.rewrite and 1 or 0)
	end
	check(flagged == 0 and M.macroWrites == 3, "nothing left to restore on the next login")
	check(dMouseOverCastsDB.chars["Alt-Forever"].macros[1].rewrite == true, "the other character is still waiting")
	return print(string.format("RESULT %s passed=%d failed=%d", SCENARIO, passed, failed))
end

if SCENARIO == "long" then
	local entries = Profile:GetEntries()
	check(M.Macro("Renew").body == RENEW_SHORT and M.Macro("Renew").scope == "general", "macro of data version 3 shortened on login")
	local touch = M.Macro("Touch").body
	check(touch == Macro.Build(entries[2]) and touch:find("Целительное прикосновение", 1, true) and #touch == 203,
		"spells that did not fit before are in the macro now")
	check(M.Macro("Own").body == FLAMESTRIKE, "a macro edited by hand keeps its text")
	check(M.macroWrites == 3 and #M.macros.char == 2 and #M.macros.general == 1, "one write per macro, none created")
	check(Macros:Status(entries[4]) == "new" and not entries[4].created, "spells that never fit: the macro can be created now")
	local flagged = 0
	for _, e in ipairs(entries) do
		flagged = flagged + (e.rewrite and 1 or 0)
	end
	check(flagged == 0, "no macro left to write again")
	Profile:Init()
	M.FireEvent("PLAYER_LOGIN")
	M.FireEvent("UPDATE_MACROS")
	check(M.macroWrites == 3, "nothing written on the next login")
	return print(string.format("RESULT %s passed=%d failed=%d", SCENARIO, passed, failed))
end

if SCENARIO == "saved" then
	check(dMouseOverCastsDB.chars["Broken-Realm"] == nil and dMouseOverCastsDB.enabled == nil and dMouseOverCastsDB.style == nil, "old data cleaned up")
	local entries = Profile:GetEntries()
	check(#entries == 2, "binds of both specs became macros, duplicates merged")
	check(entries[1].help == "Flash Heal" and entries[1].fallback == "target" and entries[1].selfCast == true and entries[1].key == nil, "bind converted")
	check(entries[2].harm == "Mind Blast" and entries[2].skipDead == false, "second spec bind kept")
	check(not entries[1].created and #M.macros.char == 0, "no game macros written on login")
	check(Macros:Status(entries[1]) == "new", "converted entry waits to be created")
	Macros:PickUp(entries[1])
	check(M.Macro("Flash Heal") and M.cursor[1] == "macro", "picking it up creates the macro")
	return print(string.format("RESULT %s passed=%d failed=%d", SCENARIO, passed, failed))
end

-- The player's own macros, which the addon must never touch.
M.macros.char[1] = { name = "Flash Heal", icon = 1, body = "/cast Flash Heal" }
M.macros.general[1] = { name = "Mount", icon = 2, body = "/cast Swift Horse" }

-- Settings page --------------------------------------------------------------
-- Where the settings open: EllesmereUI's panel where its look was chosen, else the shared window.
local page
SlashCmdList.DMOUSEOVERCASTS("")
if SCENARIO == "ellesmere" then
	check(Options:Style() == "ellesmere" and M.euiPanel:IsShown() and not dMouseOverCastsOptionsFrame, "/dmo opens EllesmereUI's panel")
	page = Options.pages.flat
	check(page and page.flat and page.frame:GetParent() == Ellesmere.host and page.frame:IsVisible(), "the page is in EllesmereUI's tab")
	check(M.euiHeight == ns.Page.HEIGHT * 1.25 + 10 + 12, "the tab is as high as the enlarged page")
else
	check(Options:Style() == "flat" and Shared() and not dMouseOverCastsOptionsFrame and M.openedCategory == nil, "/dmo opens the shared window")
	page = Options.pages.flat
	check(page and page.flat and page.frame:GetParent() == SharedHost() and page.frame:IsVisible(), "the page is in the shared window")
	check(UISpecialFrames[1] == "LibDanpielUI1Menu", "Escape closes the window")
end
check(not page.editor:IsShown() and page.emptyText:IsShown(), "empty list")
if SCENARIO == "forever" then
	do
		local host = CreateFrame("Frame", nil, UIParent)
		ns.DanpielUI.actions["dMouseOverCasts"].run(host)
		check(page.frame:GetParent() == host, "editor in shared settings")
		Options:ShowWindow()
		check(page.frame:GetParent() == Options.window, "editor back in standalone window")
	end
end

M.Click(page.addButton)
local e1 = Profile:GetEntries()[1]
check(e1 and Options.selected == e1 and page.editor:IsShown(), "new macro selected")
check(Macros:Status(e1) == "empty" and #M.macros.char == 1, "no game macro without spells")
check(not page.pickupButton:IsEnabled(), "nothing to pick up yet")

-- Spells create the macro
M.Type(page.helpRow.box, "2061")
check(e1.help == "Flash Heal", "typed spell ID stored as name")
check(e1.created and e1.name == "Flash Heal 2", "macro named after the spell, the player's own name avoided")
local own = M.Macro("Flash Heal")
check(own.body == "/cast Flash Heal" and own.icon == 1, "the player's macro untouched")
local mine = M.Macro("Flash Heal 2")
check(mine and mine.scope == "char" and mine.icon == Macros.ICON and mine.body == Macro.Build(e1), "character macro created")
check(Macros:Status(e1) == "ok" and page.pickupButton:IsEnabled(), "ready to drag")

M.Type(page.harmRow.box, "Smite")
check(M.Macro("Flash Heal 2").body == Macro.Build(e1) and #M.macros.char == 2, "macro updated in place")

-- The button follows the spell: the macro keeps the question mark icon through every edit
check(M.Macro("Flash Heal 2").icon == Macros.ICON, "edited macro keeps the question mark icon")
check(shown("Flash Heal 2") == 3061, "nobody around: the button shows the helpful spell")
M.units = { mouseover = ENEMY }
check(shown("Flash Heal 2") == 1585, "enemy under the mouse: the button shows the harmful spell")
M.Type(page.harmRow.box, "Mind Blast")
check(M.Macro("Flash Heal 2").icon == Macros.ICON and shown("Flash Heal 2") == 9092, "edit with an enemy under the mouse does not pin the icon")
M.Type(page.harmRow.box, "Smite")
M.units = { mouseover = FRIEND }
check(M.Macro("Flash Heal 2").icon == Macros.ICON and shown("Flash Heal 2") == 3061, "friend under the mouse: the button shows the helpful spell")
M.units = {}
M.Type(page.helpRow.box, "999999")
check(e1.help == "Flash Heal" and page.helpRow.box:GetText() == "Flash Heal", "unknown ID rejected")

-- Drag to the action bar
M.cursor = nil
page.macroIcon.__scripts.OnDragStart(page.macroIcon)
check(M.cursor and M.cursor[1] == "macro" and select(1, GetMacroInfo(M.cursor[2])) == "Flash Heal 2", "icon drag picks up the macro")
M.cursor = nil
M.Click(page.pickupButton)
check(M.cursor and M.cursor[1] == "macro", "button picks up the macro")
M.cursor = nil

-- Name
M.Type(page.nameBox, "Mount")
check(e1.customName == "" and M.Macro("Mount").body == "/cast Swift Horse", "name of another macro rejected")
M.Type(page.nameBox, "Хил и Кара по маусоверу")
check(e1.customName == "Хил и Кара по ма" and M.Macro("Хил и Кара по ма") and #M.macros.char == 2, "own name, cut to 16 letters, macro renamed")
M.Type(page.nameBox, "")
check(e1.customName == "" and e1.name == "Flash Heal 2", "empty name: back to the spell name")

-- Options
local writes = M.macroWrites
check(M.Macro("Flash Heal 2").body == RENEW_SHORT, "all fallbacks: the macro ends with a plain cast of the helpful spell")
page.selfCheck:SetChecked(false)
M.Click(page.selfCheck)
check(e1.selfCast == false and M.Macro("Flash Heal 2").body == RENEW_SHORT:gsub(";Flash Heal$", ";[help,nodead]Flash Heal"),
	"self-cast option: off, only a friendly target gets the helpful spell")
check(M.macroWrites == writes + 1, "one write per change")
page.deadCheck:SetChecked(false)
M.Click(page.deadCheck)
check(e1.skipDead == false and not M.Macro("Flash Heal 2").body:find("nodead"), "dead units option")
check(page.targetCheck:GetChecked(), "the target counts until it is turned off")
page.targetCheck:SetChecked(false)
M.Click(page.targetCheck)
check(e1.fallback == "none" and M.Macro("Flash Heal 2").body == "#showtooltip\n/cast [@mouseover,help]Flash Heal;[@mouseover,harm]Smite",
	"target option: off, only the unit under the mouse")
check(page.macroBox:GetText() == Macro.Build(e1), "macro preview")

-- Scope
page.scopeDropdown.__lastMenu.items[2][3]()
local moved = M.Macro("Flash Heal 2")
check(e1.scope == "general" and moved and moved.scope == "general" and #M.macros.char == 1, "moved to general macros")

-- Generated macro is read-only; custom macro is editable
M.Type(page.macroBox, "/cast hacked")
check(not e1.custom and page.macroBox:GetText() == Macro.Build(e1), "generated macro cannot be edited")
page.customCheck:SetChecked(true)
M.Click(page.customCheck)
check(e1.custom and e1.macro == "#showtooltip\n/cast [@mouseover,help]Flash Heal;[@mouseover,harm]Smite", "custom macro seeded from the generated one")
M.Type(page.macroBox, "#showtooltip\n/cast [@cursor] Blizzard")
check(M.Macro("Flash Heal 2").body == "#showtooltip\n/cast [@cursor] Blizzard", "custom macro written")
M.Type(page.macroBox, "/cast " .. string.rep("x", 300))
check(Macros:Status(e1) == "toolong" and M.Macro("Flash Heal 2").body == "#showtooltip\n/cast [@cursor] Blizzard", "too long macro not written")
check(page.macroNote:GetText():find("306 / 255", 1, true), "length counter")
page.customCheck:SetChecked(false)
M.Click(page.customCheck)

-- Deleted in the macro window
DeleteMacro(GetMacroIndexByName("Flash Heal 2"))
M.FireEvent("UPDATE_MACROS")
check(Macros:Status(e1) == "missing", "deleted macro noticed")
M.Click(page.pickupButton)
check(M.Macro("Flash Heal 2") and M.cursor and M.cursor[1] == "macro", "picking it up creates it again")
M.cursor = nil

-- Combat
M.inCombat = true
local ok, err = pcall(M.Type, page.helpRow.box, "Lesser Heal")
check(ok, "change in combat does not call protected API: " .. tostring(err))
check(Macros.pending[e1] and M.Macro("Flash Heal 2"), "change waits for the end of combat")
check(page.statusText:GetText():find("\n", 1, true), "combat note shown")
M.inCombat = false
M.FireEvent("PLAYER_REGEN_ENABLED")
check(not Macros.pending[e1] and M.Macro("Lesser Heal") and not M.Macro("Flash Heal 2"), "written after combat")

-- Spell input by drag and link
M.Click(page.addButton)
local e2 = Options.selected
check(e2 ~= e1 and #Profile:GetEntries() == 2, "second macro")
M.cursor = { "spell", 12, "spell", 8092 }
page.harmRow.icon.__scripts.OnReceiveDrag(page.harmRow.icon)
check(e2.harm == "Mind Blast" and M.cursor == nil and M.Macro("Mind Blast").scope == "char", "spell dragged from the spellbook")
page.helpRow.box:SetFocus()
ChatEdit_InsertLink("|cff71d5ff|Hspell:2006:0|h[Resurrection]|h|r")
check(e2.help == "Resurrection" and not page.helpRow.box:HasFocus(), "shift-clicked spell link inserted")
check(e2.name == "Resurrection" and M.Macro("Resurrection") and not M.Macro("Mind Blast"), "name follows the first spell")
M.cursor = { "item", 5512, "|Hitem:5512|h[Healthstone]|h" }
M.Click(page.helpRow.icon, "LeftButton")
check(e2.help == "Healthstone" and page.helpRow.note:GetText() ~= "", "item dropped, flagged as not a spell")
M.Click(page.helpRow.icon, "RightButton")
check(e2.help == "" and M.Macro("Mind Blast"), "right click clears spell")

-- Spellbook list under the spell boxes ---------------------------------------
local Suggest, helpBox, harmBox = page.suggest, page.helpRow.box, page.harmRow.box
local function open()
	return Suggest.frame:IsShown()
end
local function offered()
	return texts(Suggest.items)
end
local function highlighted()
	for index, row in ipairs(Suggest.list.__rows) do
		if row.selectedTexture:IsShown() then
			return index
		end
	end
end
check(not open(), "no list until asked for")

-- Typing: Enter takes the highlighted spell
M.Input(helpBox, "fl")
check(open() and offered() == "Flash Heal" and Suggest.selected == 1 and highlighted() == 1, "typing opens the list, the spell starting with the text is highlighted")
check(Suggest.list.__rows[1].text:GetText() == "Flash Heal" and Suggest.list.__rows[1].icon:GetTexture() == 3061, "row shows the icon and the name")
M.Key(helpBox, "ENTER")
check(e2.help == "Flash Heal" and not open() and not helpBox:HasFocus(), "Enter takes the highlighted spell")
check(M.Macro(e2.name).body == Macro.Build(e2) and Macro.Build(e2):find("]Flash Heal;", 1, true), "and it goes into the macro")

-- Text inside the names: nothing highlighted, Tab takes the first, Enter keeps the text
M.Input(helpBox, "sur")
check(offered() == "Resurrection" and Suggest.selected == nil and highlighted() == nil, "text inside a name: nothing highlighted")
M.Key(helpBox, "TAB")
check(e2.help == "Resurrection" and not open() and not helpBox:HasFocus(), "Tab takes the first spell")
M.Input(helpBox, "heal")
check(offered() == "Flash Heal, Lesser Heal", "two spells offered")
M.Key(helpBox, "ENTER")
check(e2.help == "heal" and not open() and page.helpRow.note:GetText() ~= "", "Enter without a highlight keeps the text as typed")

-- Up and Down
M.Input(harmBox, "s")
check(offered() == "Smite, Mind Blast, Shadowform, Flash Heal, Lesser Heal, Portal: Stormwind, Resurrection" and Suggest.selected == 1, "harmful box: spells for enemies first")
M.Key(harmBox, "DOWN")
check(Suggest.selected == 2 and highlighted() == 2 and Suggest.list.__scrolledTo == 2, "Down moves the highlight and keeps it in view")
M.Key(harmBox, "UP")
M.Key(harmBox, "UP")
check(Suggest.selected == nil and highlighted() == nil, "Up past the first row: nothing highlighted")
M.Key(harmBox, "UP")
check(Suggest.selected == 7 and highlighted() == 7, "and on to the last row")
M.Key(harmBox, "ENTER")
check(e2.harm == "Resurrection" and not open(), "Enter takes the row chosen with the arrows")

-- Mouse
M.Input(helpBox, "p")
check(offered() == "Penance, Portal: Stormwind", "helpful box: spells for friends first")
M.MouseClick(Suggest.list.__rows[2])
check(e2.help == "Portal: Stormwind" and not open() and not helpBox:HasFocus() and helpBox:GetText() == "Portal: Stormwind", "a click takes the spell")

-- The arrow button: the whole book
M.MouseClick(page.harmRow.browse)
check(open() and harmBox:HasFocus() and Suggest.selected == nil, "arrow button opens the list and gives the box the keyboard")
check(offered() == "Mind Blast, Penance, Smite, Лунный огонь, Flash Heal, Lesser Heal, Portal: Stormwind, Resurrection, Shadowform, Омоложение", "whole book in the list")
M.Input(harmBox, "лун")
check(offered() == "Лунный огонь" and Suggest.selected == 1, "typing narrows the open list down")
M.MouseClick(page.harmRow.browse)
check(not open() and e2.harm == "Resurrection", "arrow button again closes the list")
M.Key(harmBox, "ESCAPE")
check(e2.harm == "Resurrection" and harmBox:GetText() == "Resurrection", "Escape puts the spell back in the box")
harmBox:SetFocus()
M.Key(harmBox, "UP")
check(not open(), "Up does not open the list")
M.Key(harmBox, "DOWN")
check(open() and #Suggest.items == 10 and Suggest.selected == nil, "Down opens the whole book")
M.Key(harmBox, "DOWN")
M.Key(harmBox, "ENTER")
check(e2.harm == "Mind Blast" and not open(), "Down and Enter take the first spell of the book")

-- Ways out that change nothing
M.Input(helpBox, "fl")
M.Key(helpBox, "ESCAPE")
check(not open() and not helpBox:HasFocus() and e2.help == "Portal: Stormwind" and helpBox:GetText() == "Portal: Stormwind", "Escape closes the list and keeps the spell")
M.Input(helpBox, "fl")
Suggest.frame.__mouseOver = true
M.FireEvent("GLOBAL_MOUSE_DOWN", "LeftButton")
check(open(), "a click on the list does not close it")
Suggest.frame.__mouseOver = nil
M.FireEvent("GLOBAL_MOUSE_DOWN", "LeftButton")
check(not open() and helpBox:HasFocus(), "a click anywhere else does")
M.Key(helpBox, "ENTER")
check(e2.help == "fl", "with the list closed Enter keeps the text")
M.Input(helpBox, "fl")
harmBox:SetFocus()
check(not open() and not Suggest:IsOpen(page.harmRow), "the list goes away with the keyboard")
harmBox:ClearFocus()

-- Not in the book
M.Input(helpBox, "Healthstone")
check(not open(), "no list for a name the book does not have")
M.Key(helpBox, "ENTER")
check(e2.help == "Healthstone", "such a name is kept: items work too")
M.Input(helpBox, "")
check(open() and #Suggest.items == 10 and Suggest.selected == nil, "emptied box: the whole book")
M.Key(helpBox, "ENTER")
check(e2.help == "" and not open(), "Enter in an empty box clears the spell")

-- A client that takes the keyboard from the box on the mouse press, before the click reaches the
-- list (WoW Forever 1.60.1.71091)
M.clickClearsFocus = true
M.Input(helpBox, "p")
M.MouseClick(Suggest.list.__rows[2])
check(e2.help == "Portal: Stormwind" and not open() and helpBox:GetText() == "Portal: Stormwind", "keyboard taken on the press: a click still takes the spell")
M.Input(helpBox, "fl")
M.MouseClick(Suggest.frame)
check(open() and not helpBox:HasFocus() and e2.help == "Portal: Stormwind", "a click on the list itself keeps it open and stores nothing yet")
M.MouseClick(Suggest.list.__rows[1])
check(e2.help == "Flash Heal" and not open(), "a row after that still takes the spell")
M.Input(helpBox, "heal")
M.MouseClick(Suggest.frame)
M.MouseClick(page.frame)
check(not open() and e2.help == "heal", "a click elsewhere then stores the text as typed")
M.MouseClick(page.harmRow.browse)
check(open() and harmBox:HasFocus(), "arrow opens the book")
M.MouseClick(page.harmRow.browse)
check(not open() and e2.harm == "Mind Blast" and harmBox:GetText() == "Mind Blast", "arrow again closes it, the spell unchanged")
M.Input(helpBox, "heal")
helpBox.__mouseOver = true
M.Key(helpBox, "ENTER")
helpBox.__mouseOver = nil
check(e2.help == "heal" and not open(), "Enter with the mouse over the box still stores the text")
M.Input(helpBox, "")
M.Key(helpBox, "ENTER")
M.clickClearsFocus = false

-- Errors in the page's handlers reach the chat instead of being swallowed
local printed = {}
local realPrint = print
print = function(...) printed[#printed + 1] = table.concat({ ... }, " ") end
local realRead = ns.Spellbook.Read
ns.Spellbook.Read = function() error("spellbook broke") end
M.Input(helpBox, "fl")
M.Input(helpBox, "fla")
ns.Spellbook.Read = realRead
print = realPrint
check(#printed == 1 and printed[1]:find("spellbook broke", 1, true), "a handler error is printed once")
M.Key(helpBox, "ESCAPE")

if HAS_RANKS then
	M.Input(helpBox, "lesser heal")
	check(offered() == "Lesser Heal, Lesser Heal(Rank 1)" and Suggest.list.__rows[2].text:GetText():find("Rank 1", 1, true), "lower ranks listed under their spell")
	M.Key(helpBox, "DOWN")
	M.Key(helpBox, "ENTER")
	check(e2.help == "Lesser Heal(Rank 1)" and M.Macro(e2.name).body:find("]Lesser Heal(Rank 1);", 1, true), "a lower rank goes into the macro with its rank")
	M.Click(page.helpRow.icon, "RightButton")
end

-- A hand-written macro has no spell boxes to fill
page.customCheck:SetChecked(true)
M.Click(page.customCheck)
check(not page.helpRow.browse:IsEnabled() and not page.harmRow.browse:IsEnabled(), "no list for a hand-written macro")
page.customCheck:SetChecked(false)
M.Click(page.customCheck)
check(page.helpRow.browse:IsEnabled() and e2.help == "" and e2.harm == "Mind Blast" and M.Macro("Mind Blast"), "back to the generated macro")

-- No room
for i = #M.macros.char + 1, 18 do M.macros.char[i] = { name = "Filler" .. i, icon = 1, body = "" } end
M.Click(page.addButton)
local e3 = Options.selected
M.Type(page.helpRow.box, "Flash Heal")
check(Macros:Status(e3) == "full" and not e3.created, "full macro list reported")

-- List rows
check(#page.list.__rows == 3, "list shows macros")
M.Click(page.list.__rows[1])
check(Options.selected == e1, "row click selects")

-- Delete
M.Click(page.deleteButton)
check(M.lastPopup and M.lastPopup.which == "DMOUSEOVERCASTS_CONFIRM", "delete asks first")
M.inCombat = true
M.lastPopup.data()
check(#Profile:GetEntries() == 3 and M.Macro("Lesser Heal"), "no delete in combat")
M.inCombat = false
M.lastPopup.data()
check(#Profile:GetEntries() == 2 and not M.Macro("Lesser Heal") and Options.selected == e2, "entry and game macro deleted")
check(M.Macro("Flash Heal").body == "/cast Flash Heal" and M.Macro("Mount"), "the player's macros survived")

-- Variants for Shift, Ctrl and Alt ---------------------------------------------
check(Options.selected == e2 and e2.help == "" and e2.harm == "Mind Blast", "the second macro: a harmful spell only")
M.Type(page.rows.help.box, "Flash Heal")
M.Type(page.rows.shift.box, "Lesser Heal")
check(e2.shift == "Lesser Heal" and M.Macro(e2.name).body
	== "#showtooltip\n/cast [mod:shift,@mouseover,help,nodead]Lesser Heal;[@mouseover,help,nodead]Flash Heal;"
	.. "[@mouseover,harm,nodead][harm,nodead]Mind Blast;[mod:shift]Lesser Heal;Flash Heal", "a spell in the Shift row goes into the macro")
M.units = { mouseover = FRIEND }
check(shown(e2.name) == 3061, "no key held: the button shows the helpful spell")
M.mods = { shift = true }
check(shown(e2.name) == 3052, "Shift held: the button shows its variant")
M.units, M.mods = {}, {}
M.cursor = { "spell", 12, "spell", 2006 }
M.Click(page.rows.alt.icon, "LeftButton")
check(e2.alt == "Resurrection" and M.Macro(e2.name).body:find("[mod:alt,@mouseover,help,nodead]Resurrection;", 1, true)
	and M.Macro(e2.name).body:find(";[mod:alt]Resurrection;Flash Heal", 1, true), "a spell dropped on the Alt row")
M.Click(page.rows.alt.icon, "RightButton")
check(e2.alt == "" and not M.Macro(e2.name).body:find("mod:alt", 1, true), "and cleared again")
local listed
for _, row in ipairs(page.list.__rows) do
	if row.__data == e2 then
		listed = row.sub:GetText()
	end
end
check(listed and listed:find("Flash Heal", 1, true) and listed:find("Lesser Heal", 1, true) and listed:find("Mind Blast", 1, true),
	"the list row names every spell of the macro")

-- Ranks
local rankMenu = page.rows.shift.rank
if HAS_RANKS then
	local function chosen()
		for index, item in ipairs(rankMenu.__lastMenu.items) do
			if item[5] then
				return index
			end
		end
	end
	check(rankMenu:IsShown() and #rankMenu.__lastMenu.items == 3 and chosen() == 1, "rank menu next to a spell with ranks: the highest is chosen")
	check(not page.rows.help.rank:IsShown() and not page.rows.ctrl.rank:IsShown(), "no rank menu for a spell with one rank or an empty row")
	rankMenu.__lastMenu.items[3][3]()
	check(e2.shift == "Lesser Heal(Rank 1)" and chosen() == 3 and page.rows.shift.box:GetText() == "Lesser Heal(Rank 1)"
		and M.Macro(e2.name).body:find("[mod:shift,@mouseover,help,nodead]Lesser Heal(Rank 1);", 1, true)
		and M.Macro(e2.name).body:find(";[mod:shift]Lesser Heal(Rank 1);", 1, true), "a rank chosen in the menu goes into the macro")
	rankMenu.__lastMenu.items[2][3]()
	check(e2.shift == "Lesser Heal(Rank 2)" and chosen() == 2, "the highest rank can be fixed too")
	rankMenu.__lastMenu.items[1][3]()
	check(e2.shift == "Lesser Heal" and chosen() == 1, "and back to the highest one, whatever it becomes")
	-- The same spell with two ranks: Shift for the lower one
	M.Type(page.rows.help.box, "Lesser Heal")
	M.Type(page.rows.shift.box, "lesser heal(rank 1)")
	check(page.rows.help.rank:IsShown() and chosen() == 3 and M.Macro(e2.name).body:find("[mod:shift,@mouseover,help,nodead]lesser heal(rank 1);[@mouseover,help,nodead]Lesser Heal;", 1, true),
		"two ranks of one spell in one macro")
	M.Type(page.rows.help.box, "Flash Heal")
	M.Type(page.rows.shift.box, "Lesser Heal")

	-- A lower rank whose rank text the client has not loaded yet
	M.spells[25315] = { name = "Renew", rank = "Rank 2", help = true }
	M.spells[139] = { name = "Renew", rank = "", help = true }
	table.insert(M.book[2].items, { id = 25315 })
	table.insert(M.book[2].items, { id = 139, lowRank = true })
	M.Type(page.rows.ctrl.box, "Renew")
	check(e2.ctrl == "Renew" and not page.rows.ctrl.rank:IsShown() and M.loadRequests[139] == 1 and ns.Spellbook.waiting, "a rank without its text is asked for")
	Options:Refresh()
	check(M.loadRequests[139] == 1, "once")
	M.RunTimers() -- the check of the keys that follows every change of a macro
	M.spells[139].rank = "Rank 1"
	M.FireEvent("SPELL_DATA_LOAD_RESULT", 139, true)
	M.FireEvent("SPELL_TEXT_UPDATE", 139)
	check(not page.rows.ctrl.rank:IsShown() and #M.timers == 1, "the page waits a moment for the rest of the texts")
	M.RunTimers()
	check(page.rows.ctrl.rank:IsShown() and #page.rows.ctrl.rank.__lastMenu.items == 3 and not ns.Spellbook.waiting, "the rank menu appears once the text is loaded")
	M.FireEvent("SPELL_DATA_LOAD_RESULT", 2061, true)
	check(#M.timers == 0, "spell data loaded for others is none of the page's business")
	M.FireEvent("SPELLS_CHANGED")
	check(#M.timers == 1, "a change to the book is")
	M.RunTimers()
	M.Click(page.rows.ctrl.icon, "RightButton")
else
	check(not rankMenu:IsShown() and not page.rows.help.rank:IsShown(), "no rank menus on a client without ranks")
end
M.Click(page.rows.shift.icon, "RightButton")
M.Click(page.rows.help.icon, "RightButton")
check(e2.help == "" and e2.shift == "" and M.Macro(e2.name).body == "#showtooltip\n/cast [@mouseover,harm,nodead][harm,nodead]Mind Blast",
	"with the variants cleared the macro is the short one again")

-- A hand-written macro has no variant rows either
page.customCheck:SetChecked(true)
M.Click(page.customCheck)
check(not page.rows.shift.browse:IsEnabled() and not page.rows.alt.box:IsEnabled() and not page.targetCheck:IsEnabled(), "no variants for a hand-written macro")
page.customCheck:SetChecked(false)
M.Click(page.customCheck)

-- Keys taken by other actions --------------------------------------------------------
local asked = Macro.Mods("#showtooltip\n/cast [mod:ctrl,@mouseover,help,nodead]A;[@mouseover,nodead]B")
check(asked.ctrl and not asked.shift and not asked.alt, "the macro asks about Ctrl only")
asked = Macro.Mods("/cast [nomodifier:Shift/ALT] A; [@mouseover, mod:lctrl] B")
check(asked.shift and asked.alt and asked.ctrl, "long names, lists and one-sided keys count")
asked = Macro.Mods("/cast [nomod] A; B")
check(asked.shift and asked.ctrl and asked.alt, "a bare [nomod] asks about every key")
check(not next(Macro.Mods("/cast [@mouseover,help,nodead]A;[harm,nodead]B")) and not next(Macro.Mods(nil)), "a macro without keys asks about none")

M.RunTimers()
local said = {}
realPrint = print
print = function(...) said[#said + 1] = table.concat({ ... }, " ") end
-- The macro sits on the button of the key 5, and the game has Ctrl+5 and Shift+5 for itself.
M.Place(e2.name, 8)
M.bindings = { ["5"] = "ACTIONBUTTON8", ["CTRL-5"] = "BONUSACTIONBUTTON5", ["SHIFT-5"] = "ACTIONPAGE5" }
M.FireEvent("ACTIONBAR_SLOT_CHANGED", 8)
M.RunTimers()
check(#said == 0 and #Macros:KeyConflicts(e2) == 0 and not page.keysButton:IsShown() and not page.keysNote:IsShown(),
	"a macro without a spell for a key: its combinations are nobody's business")
M.Type(page.rows.help.box, "Flash Heal")
M.Type(page.rows.ctrl.box, "Lesser Heal")
check(page.keysButton:IsShown() and page.keysNote:IsShown() and page.keysNote:GetText():find("Ctrl+5", 1, true)
	and page.keysNote:GetText():find("Pet Button 5", 1, true) and not page.keysNote:GetText():find("Shift+5", 1, true),
	"a spell for Ctrl: the page says Ctrl+5 is taken, and by what")
M.RunTimers()
M.FireEvent("ACTIONBAR_SLOT_CHANGED", 8)
M.FireEvent("UPDATE_BINDINGS")
M.RunTimers()
check(#said == 1 and said[1]:find(e2.name, 1, true) and said[1]:find("Ctrl+5", 1, true) and said[1]:find("Pet Button 5", 1, true),
	"and the chat says it once")
M.Type(page.rows.shift.box, "Lesser Heal")
M.RunTimers()
check(#said == 2 and said[2]:find("Shift+5", 1, true) and #Macros:KeyConflicts(e2) == 2, "a spell for Shift: its combination is checked too")
local listFrom = #said + 1
SlashCmdList.DMOUSEOVERCASTS("list")
local listed = table.concat(said, " ", listFrom)
check(listed:find("Shift+5", 1, true) and listed:find("Ctrl+5", 1, true), "/dmo list shows the taken combinations")
M.inCombat = true
M.FireEvent("UPDATE_BINDINGS")
M.RunTimers()
M.Click(page.keysButton)
check(M.lastPopup.text:find("Ctrl+5", 1, true) and M.lastPopup.text:find("Action Page 5", 1, true), "the button asks before it changes bindings")
M.lastPopup.data()
check(M.bindings["CTRL-5"] == "BONUSACTIONBUTTON5" and M.savedBindings == nil and said[#said]:find(SCENARIO == "retail" and "combat" or "бою", 1, true),
	"and changes none in combat")
M.inCombat = false
M.lastPopup.data()
M.RunTimers()
check(M.bindings["CTRL-5"] == nil and M.bindings["SHIFT-5"] == nil and M.bindings["5"] == "ACTIONBUTTON8" and M.savedBindings == 2,
	"out of combat the combinations are unbound and the bindings saved")
check(said[#said]:find("Ctrl+5, Shift+5", 1, true) or said[#said]:find("Shift+5, Ctrl+5", 1, true), "the chat lists what was freed")
check(#Macros:KeyConflicts(e2) == 0 and not page.keysButton:IsShown() and not page.keysNote:IsShown() and next(dMouseOverCastsDB.warned) == nil,
	"nothing is taken any more, and the report is forgotten")

-- A bar addon presses its own button from the key: the plain key and the combination still agree.
M.overrides = { ["5"] = "CLICK Bar8:LeftButton" }
check(#Macros:KeyConflicts(e2) == 0, "a key of a bar addon is not a conflict by itself")
M.bindings["CTRL-5"] = "BONUSACTIONBUTTON5"
local taken = Macros:KeyConflicts(e2)
check(#taken == 1 and taken[1].key == "CTRL-5" and taken[1].bound and taken[1].command == "ACTIONBUTTON8", "but a combination bound to something else is")
M.overrides = {}

-- The bar of a form, a mouse button and a key with a modifier of its own.
M.actions = {}
M.Place(e2.name, 100, 61)
M.bindings = {
	["BUTTON4"] = "ACTIONBUTTON4", ["CTRL-BUTTON4"] = "SHAPESHIFTBUTTON1",
	["ALT-1"] = "MULTIACTIONBAR1BUTTON1", ["CTRL-1"] = "BONUSACTIONBUTTON5",
}
taken = Macros:KeyConflicts(e2)
check(#taken == 1 and taken[1].label == "Ctrl+Mouse Button 4" and taken[1].name == "Stance 1" and taken[1].command == "ACTIONBUTTON4",
	"slots of a form belong to the main bar; a mouse button is named; Alt+Ctrl+1 falls back to Alt+1")
-- A game that drops Alt first gets to Ctrl+1 from Alt+Ctrl+1: that binding is not the macro's to
-- take, so the whole combination is given to the button instead.
local realByKey = GetBindingByKey
GetBindingByKey = function(key)
	if key == "ALT-CTRL-1" and not M.bindings[key] then
		return M.bindings["CTRL-1"]
	end
	return realByKey(key)
end
taken = Macros:KeyConflicts(e2)
check(#taken == 2 and taken[1].key == "ALT-CTRL-1" and not taken[1].bound and taken[1].command == "MULTIACTIONBAR1BUTTON1"
	and taken[2].key == "CTRL-BUTTON4" and taken[2].bound, "a conflict the game reaches by leaving a modifier out")
Macros:FreeKeys(e2)
check(M.bindings["ALT-CTRL-1"] == "MULTIACTIONBAR1BUTTON1" and M.bindings["CTRL-1"] == "BONUSACTIONBUTTON5" and M.bindings["CTRL-BUTTON4"] == nil
	and #Macros:KeyConflicts(e2) == 0, "is solved by binding the combination to the macro's button")
GetBindingByKey = realByKey
local realInfo = GetActionInfo
GetBindingByKey, GetActionInfo = nil, nil
M.bindings["CTRL-BUTTON4"] = "SHAPESHIFTBUTTON1"
check(#Macros:KeyConflicts(e2) == 0 and #Macros:Commands(e2) == 0, "a client without these functions: no conflicts, no error")
GetBindingByKey, GetActionInfo = realByKey, realInfo
M.actions, M.bindings, M.savedBindings = {}, {}, nil
M.RunTimers()
print = realPrint
M.Click(page.rows.shift.icon, "RightButton")
M.Click(page.rows.ctrl.icon, "RightButton")
M.Click(page.rows.help.icon, "RightButton")
M.RunTimers()
check(e2.help == "" and e2.ctrl == "" and M.Macro(e2.name).body == "#showtooltip\n/cast [@mouseover,harm,nodead][harm,nodead]Mind Blast" and next(dMouseOverCastsDB.warned) == nil,
	"the macro of the tests is as it was")

-- Looks ---------------------------------------------------------------------------
local function look()
	for index, item in ipairs(page.styleDropdown.__lastMenu.items) do
		if item[5] then
			return item[4], index
		end
	end
end
local styles = Options:StyleEntries()
check(#styles == 2 and styles[1].value == "ellesmere" and styles[2].value == "flat", "two looks")
check(#page.styleDropdown.__lastMenu.items == 2 and look() == Options:Style(), "the look menu shows the look in use")
SlashCmdList.DMOUSEOVERCASTS("style bogus")
check(Options:Style() == look() and #M.timers == 0, "an unknown look is not taken")

if SCENARIO == "ellesmere" then
	check(not styles[1].disabled and dMouseOverCastsDB.style == "ellesmere" and look() == "ellesmere", "EllesmereUI is the look until another is chosen")
	-- EllesmereUI's panel does not open in combat
	M.eui:Hide()
	check(not page.frame:IsVisible(), "the page goes with EllesmereUI's panel")
	M.inCombat = true
	SlashCmdList.DMOUSEOVERCASTS("")
	check(dMouseOverCastsOptionsFrame:IsShown() and not M.euiPanel:IsShown() and page.frame:GetParent() == dMouseOverCastsOptionsFrame and page.frame:IsVisible(),
		"in combat the settings open in the addon's window")
	M.inCombat = false
	SlashCmdList.DMOUSEOVERCASTS("")
	check(M.euiPanel:IsShown() and not dMouseOverCastsOptionsFrame:IsShown() and page.frame:GetParent() == Ellesmere.host and page.frame:IsVisible(),
		"after combat back in EllesmereUI's panel: the page moves there")
	check(#page.list.__rows == #Profile:GetEntries() and Options.selected == e2, "with its macros and the selection")

	-- The flat look: the addon's window
	page.styleDropdown.__lastMenu.items[2][3]()
	check(M.euiPanel:IsShown(), "nothing moves in the middle of the click")
	M.RunTimers()
	check(dMouseOverCastsDB.style == "flat" and not M.euiPanel:IsShown() and Shared() and not dMouseOverCastsOptionsFrame:IsShown()
		and page.frame:GetParent() == SharedHost() and look() == "flat", "flat look chosen: EllesmereUI's panel closes, the shared window opens")
	M.eui.OpenPlugin("dMouseOverCasts")
	check(page.frame:GetParent() == Ellesmere.host and not dMouseOverCastsOptionsFrame:IsShown() and page.frame:IsVisible(),
		"the section stays in EllesmereUI's panel until a reload and still shows the page")
	M.eui:Hide()
	SlashCmdList.DMOUSEOVERCASTS("")
	check(Shared() and not M.euiPanel:IsShown(), "/dmo opens the shared window now")

	-- The search of EllesmereUI builds its pages out of sight: nothing of ours to build
	local host = Ellesmere.host
	M.euiPrebuild = true
	check(Ellesmere:BuildPage(M.euiPanel, -10) == M.euiHeight and Ellesmere.host == host, "the search pass builds nothing")
	M.euiPrebuild = false

	SlashCmdList.DMOUSEOVERCASTS("style ellesmere")
	M.RunTimers()
	check(dMouseOverCastsDB.style == "ellesmere" and M.euiPanel:IsShown() and not dMouseOverCastsOptionsFrame:IsShown() and M.euiRegistered == 1
		and page.frame:GetParent() == Ellesmere.host, "/dmo style ellesmere: back in EllesmereUI's panel, the section added once")

	-- EllesmereUI gone on the next login
	local eui = EllesmereUI
	EllesmereUI = nil
	check(Options:Style() == "flat" and Options:StyleEntries()[1].disabled and not Ellesmere:Open(), "without EllesmereUI its look falls back to the flat one")
	EllesmereUI = eui
else
	check(styles[1].disabled and styles[1].text:find("(", 1, true) and not styles[2].disabled, "EllesmereUI is listed as not installed")
	local before = dMouseOverCastsDB.style
	SlashCmdList.DMOUSEOVERCASTS("style ellesmere")
	check(dMouseOverCastsDB.style == before and #M.timers == 0, "and cannot be chosen")
	dMouseOverCastsDB.style = "ellesmere"
	check(Options:Style() == "flat", "its look saved by a client that had it falls back to the flat one")
	dMouseOverCastsDB.style = before

	dMouseOverCastsDB.style = "blizzard"
	Profile:Init()
	check(Options:Style() == "flat" and M.openedCategory == nil, "legacy look migrates to standalone")
end

-- The look survives a login
local style = dMouseOverCastsDB.style
Profile:Init()
check(dMouseOverCastsDB.style == style, "the chosen look is saved")

-- Slash commands
ok, err = pcall(SlashCmdList.DMOUSEOVERCASTS, "list")
check(ok, "/dmo list: " .. tostring(err))
ok, err = pcall(SlashCmdList.DMOUSEOVERCASTS, "help")
check(ok, "/dmo help: " .. tostring(err))

print(string.format("RESULT %s passed=%d failed=%d", SCENARIO, passed, failed))
