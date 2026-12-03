-- Builds the macro text for an entry. Pure string work, no game state.
--
-- With both spells, all fallbacks on and dead units skipped:
--   #showtooltip
--   /cast [@mouseover,help,nodead]Heal;[@mouseover,harm,nodead][harm,nodead]Smite;Heal
-- The unit under the mouse always wins (unit frames count too). With nobody suitable there an
-- enemy target gets the harmful spell; otherwise the helpful spell is cast the way its own button
-- casts it: on a friendly target, else on yourself (the game's auto self-cast).
--
-- Every part is optional: one spell alone makes a macro, and both fallbacks can be turned off.
--
-- A helpful spell can have variants for Shift, Ctrl and Alt: another spell, or another rank of the
-- same one, cast instead while the key is held. They go to the same units:
--   /cast [mod:shift,@mouseover,help,nodead]Renew;[@mouseover,help,nodead]Heal;
--         [@mouseover,harm,nodead][harm,nodead]Smite;[mod:shift]Renew;Heal
--
-- A macro holds 255 bytes and a Cyrillic name takes two per letter. Conditions of one spell share
-- a clause: [a][b]Spell casts it if either holds. When both spells and the target count, the
-- enemy target has to be checked between the friend under the mouse and the rest of the helpful
-- spells, and there are two ways to write that:
--   helpful spells twice   as above: short conditions, every helpful name two times
--   helpful spells once    [@mouseover,harm,nodead]Smite;[@mouseover,help,nodead][noharm][dead]Heal;[harm,nodead]Smite
--                          long conditions, the harmful name two times
-- They cast the same. The first is used while it fits; when it does not, the shorter of the two.
--
-- #showtooltip and the question mark icon the macro is saved with (Macros.ICON) make the action
-- button show the spell the macro would cast right now: the harmful one over an enemy just like
-- the helpful one over a friend, and the variant of the key that is held.

local _, ns = ...

local Macro = {}
ns.Macro = Macro

-- A game macro holds 255 bytes; Cyrillic letters take two each.
Macro.MAX_LENGTH = 255

-- The keys a helpful spell can have a variant for, in the order they are checked: with two of them
-- held the first one counts. An entry keeps the variant in the field of the same name.
Macro.MODS = { "shift", "ctrl", "alt" }

-- The fields of an entry that hold a spell, in the order they are shown.
Macro.SPELLS = { "help", "shift", "ctrl", "alt", "harm" }

local function Spell(text)
	text = text and strtrim(text) or ""
	if text == "" then
		return nil
	end
	-- A line break or ';' would let a spell name inject its own macro clauses.
	return (text:gsub("[\r\n;]", " "))
end

-- The first spell of an entry as it was typed, or nil: the entry is named after it.
function Macro.First(entry)
	for _, field in ipairs(Macro.SPELLS) do
		local text = entry[field]
		if type(text) == "string" and strtrim(text) ~= "" then
			return text
		end
	end
end

-- One set of conditions, with the key of a variant in front.
local function Set(mod, conditions)
	if mod then
		conditions = conditions == "" and ("mod:" .. mod) or ("mod:" .. mod .. "," .. conditions)
	end
	return "[" .. conditions .. "]"
end

local PREFIX = "#showtooltip\n/cast "

-- The /cast line of an entry without the prefix: the text Build prefers, and for the entries that
-- can be written in two ways the other one (see the top of this file). Nil without spells.
local function Layouts(entry)
	-- The helpful spells: the variants in the order of their keys, then the one cast without a key.
	-- A variant comes first, so the spell without a key never needs "nomod".
	local helps = {}
	for _, mod in ipairs(Macro.MODS) do
		local spell = Spell(entry[mod])
		if spell then
			helps[#helps + 1] = { mod = mod, spell = spell }
		end
	end
	local help, harm = Spell(entry.help), Spell(entry.harm)
	if help then
		helps[#helps + 1] = { spell = help }
	end
	if #helps == 0 and not harm then
		return nil
	end

	local alive = entry.skipDead ~= false and ",nodead" or ""
	local target, own = entry.fallback ~= "none", entry.selfCast and true or false
	local friend = "@mouseover,help" .. alive
	local enemy = "[@mouseover,harm" .. alive .. "]"
	-- Without a unit the conditions check the current target.
	local enemyTarget = "[harm" .. alive .. "]"

	-- A clause per helpful spell: the friend under the mouse, then the sets rest gives for its key.
	local function Helps(rest)
		local clauses = {}
		for index, variant in ipairs(helps) do
			clauses[index] = Set(variant.mod, friend) .. (rest and rest(variant.mod) or "") .. variant.spell
		end
		return table.concat(clauses, ";")
	end

	if #helps == 0 then
		return enemy .. (target and enemyTarget or "") .. harm
	end
	if not harm then
		return Helps(function(mod)
			if target and own then
				return Set(mod, "") -- a plain cast: the friendly target, else yourself
			elseif target then
				return Set(mod, "help" .. alive)
			elseif own then
				return Set(mod, "@player")
			end
			return ""
		end)
	end
	if not target then
		if own then
			-- The unit under the mouse is never both friend and enemy, so the enemy can be checked
			-- first: every name is written once.
			return enemy .. harm .. ";" .. Helps(function(mod)
				return Set(mod, "@player")
			end)
		end
		return Helps() .. ";" .. enemy .. harm
	end

	-- Both spells and the target. Helpful spells twice: the friend under the mouse, the enemies,
	-- then the helpful spells again for the target or yourself.
	local again = {}
	for index, variant in ipairs(helps) do
		local set
		if own then
			set = variant.mod and Set(variant.mod, "") or "" -- a plain cast
		else
			set = Set(variant.mod, "help" .. alive)
		end
		again[index] = set .. variant.spell
	end
	local twice = Helps() .. ";" .. enemy .. enemyTarget .. harm .. ";" .. table.concat(again, ";")

	-- Helpful spells once: the enemy under the mouse first and the enemy target last, with the
	-- helpful spells kept away from an enemy target in between. A dead enemy is skipped, so it
	-- does not hold the helpful cast back.
	local once = enemy .. harm .. ";" .. Helps(function(mod)
		if own then
			return Set(mod, "noharm") .. (alive ~= "" and Set(mod, "dead") or "")
		end
		return Set(mod, "help" .. alive)
	end) .. ";" .. enemyTarget .. harm
	return twice, once
end

-- Every way the macro of an entry can be written, for the tests: they all have to cast the same.
function Macro.Layouts(entry)
	local texts = {}
	for index, text in ipairs({ Layouts(entry) }) do
		texts[index] = PREFIX .. text
	end
	return texts
end

function Macro.Build(entry)
	if entry.custom then
		local text = entry.macro and strtrim(entry.macro) or ""
		return text ~= "" and text or nil
	end
	local text, other = Layouts(entry)
	if not text then
		return nil
	end
	if other and #PREFIX + #text > Macro.MAX_LENGTH and #other < #text then
		text = other
	end
	return PREFIX .. text
end

-- The keys a macro text asks about, a hand-written one too: { ctrl = true } for [mod:ctrl]. A bare
-- [mod] or [nomod] asks about all of them.
function Macro.Mods(text)
	local mods = {}
	for list in (text or ""):gmatch("[%[,]%s*n?o?mod%a*:?([%a/]*)") do
		list = list:lower()
		for _, mod in ipairs(Macro.MODS) do
			if list == "" or list:find(mod, 1, true) then
				mods[mod] = true
			end
		end
	end
	return mods
end

-- nil if the text fits in a game macro, otherwise the reason.
function Macro.Problem(text)
	if not text then
		return "empty"
	end
	if #text > Macro.MAX_LENGTH then
		return "toolong"
	end
end
