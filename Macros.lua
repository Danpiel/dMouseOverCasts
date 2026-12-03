-- Game macros. Every entry owns one regular macro (character or general) that the addon creates
-- and keeps up to date; the player drags it to an action bar like any other macro. The addon finds
-- its macro by name and never touches macros it did not create. Macros cannot be created or
-- edited in combat: changes made then are written right after it.

local _, ns = ...
local L = ns.L

local Macros = {}
ns.Macros = Macros

local Macro = ns.Macro
local Profile = ns.Profile

-- The question mark. Only a macro with this icon shows the spell it would cast right now, the
-- helpful one over a friend and the harmful one over an enemy; with any other icon the button
-- shows that icon whatever #showtooltip says. Every macro the addon writes gets it.
Macros.ICON = 134400
Macros.NAME_LENGTH = 16
Macros.pending = {}

function Macros:Init()
	local frame = CreateFrame("Frame")
	frame:RegisterEvent("PLAYER_REGEN_ENABLED")
	frame:RegisterEvent("UPDATE_MACROS")
	-- For the keys of the macros, see "Keys" below. A client may lack one of the events.
	for _, event in ipairs({ "UPDATE_BINDINGS", "ACTIONBAR_SLOT_CHANGED" }) do
		pcall(frame.RegisterEvent, frame, event)
	end
	frame:SetScript("OnEvent", function(_, event)
		if event == "UPDATE_BINDINGS" or event == "ACTIONBAR_SLOT_CHANGED" then
			Macros:QueueKeyCheck()
			return
		end
		Macros:QueueKeyCheck()
		if event == "PLAYER_REGEN_ENABLED" then
			local pending = Macros.pending
			Macros.pending = {}
			for _, entry in ipairs(Profile:GetEntries()) do
				if pending[entry] then
					Macros:Sync(entry)
				end
			end
		end
		Macros:RewriteOld()
		ns.Options:Refresh()
	end)
	self:RewriteOld()
	self:QueueKeyCheck()
end

-- Macros written by an older version of the addon are written again once, as soon as they are
-- loaded and combat is over. Data version 2 wrote the icon of the helpful spell into every macro
-- it edited (see Sync), so the button stopped changing over an enemy; version 3 wrote a longer
-- text with each spell named up to three times. Profile flags the entries saved by them.
function Macros:RewriteOld()
	if InCombatLockdown() then
		return -- PLAYER_REGEN_ENABLED comes back here
	end
	for _, entry in ipairs(Profile:GetEntries()) do
		if entry.rewrite and self:Find(entry) then
			self:Sync(entry)
		end
	end
end

local function IndexByName(name)
	local index = name and name ~= "" and GetMacroIndexByName(name)
	return (index and index > 0) and index or nil
end

-- Index of the entry's game macro, or nil if it has none (yet or any more).
function Macros:Find(entry)
	return entry.created and IndexByName(entry.name) or nil
end

-- Default name: the first spell without its rank.
function Macros.AutoName(entry)
	local base = Macro.First(entry) or ""
	base = strtrim((base:gsub("%s*%(.-%)%s*$", "")))
	if base == "" then
		base = "dMouseOver"
	end
	return ns.Utf8Truncate(base, Macros.NAME_LENGTH)
end

-- A name no other macro has. ownIndex is the entry's own macro, which may keep its name.
function Macros.FreeName(base, ownIndex)
	base = ns.Utf8Truncate(base, Macros.NAME_LENGTH)
	for number = 1, 99 do
		local candidate = base
		if number > 1 then
			candidate = ns.Utf8Truncate(base, Macros.NAME_LENGTH - #tostring(number) - 1) .. " " .. number
		end
		local index = IndexByName(candidate)
		if not index or index == ownIndex then
			return candidate
		end
	end
end

function Macros.IsNameTaken(name, entry)
	local index = IndexByName(name)
	return index ~= nil and index ~= Macros:Find(entry)
end

function Macros.HasFreeSlot(scope)
	local general, character = GetNumMacros()
	if scope == "general" then
		return general < (MAX_ACCOUNT_MACROS or 120)
	end
	return character < (MAX_CHARACTER_MACROS or 18)
end

-- "ok", "new" (not created yet), "missing" (deleted in the macro window), "empty" (no spells),
-- "toolong" or "full" (no free macro slot).
function Macros:Status(entry)
	local problem = Macro.Problem(Macro.Build(entry))
	if problem then
		return problem
	end
	if self:Find(entry) then
		return "ok"
	end
	if not Macros.HasFreeSlot(entry.scope) then
		return "full"
	end
	return entry.created and "missing" or "new"
end

-- Creates or updates the entry's game macro. Returns true if the macro is up to date.
function Macros:Sync(entry)
	local text = Macro.Build(entry)
	if Macro.Problem(text) then
		return false
	end
	if InCombatLockdown() then
		self.pending[entry] = true
		return false
	end
	self.pending[entry] = nil

	local index = self:Find(entry)
	local name = Macros.FreeName(entry.customName ~= "" and entry.customName or Macros.AutoName(entry), index)
	if index then
		local oldName, _, oldBody = GetMacroInfo(index)
		if oldName ~= name or oldBody ~= text or entry.rewrite then
			-- Cleared first: EditMacro fires UPDATE_MACROS, which looks at the flag again.
			entry.rewrite = nil
			-- Never the icon GetMacroInfo returns: for a macro with the question mark that is the
			-- icon of the spell shown at this moment, and writing it back pins the button to it.
			EditMacro(index, name, Macros.ICON, text)
		end
	else
		if not Macros.HasFreeSlot(entry.scope) then
			return false
		end
		entry.rewrite = nil
		CreateMacro(name, Macros.ICON, text, entry.scope == "char")
		entry.created = true
	end
	entry.name = name
	return true
end

-- Moves the macro between character and general macros. The game has no way to move one, so it
-- is created anew and has to be put on the bar again.
function Macros:SetScope(entry, scope)
	if entry.scope == scope then
		return
	end
	if InCombatLockdown() then
		ns:Print(L["Macros cannot be changed in combat."])
		return
	end
	if not Macros.HasFreeSlot(scope) then
		ns:Print(L["No free macro slot there."])
		return
	end
	local index = self:Find(entry)
	if index then
		DeleteMacro(index)
		entry.created = false
	end
	entry.scope = scope
	Profile:Changed(entry)
end

-- Deletes the entry's game macro. False in combat.
function Macros:Delete(entry)
	if InCombatLockdown() then
		ns:Print(L["Macros cannot be changed in combat."])
		return false
	end
	local index = self:Find(entry)
	if index then
		DeleteMacro(index)
	end
	self.pending[entry] = nil
	return true
end

-- Puts the macro on the cursor so it can be dropped on an action bar; creates it first if needed.
function Macros:PickUp(entry)
	if not self:Find(entry) then
		if InCombatLockdown() then
			ns:Print(L["Macros cannot be changed in combat."])
			return
		end
		self:Sync(entry)
		ns.Options:Refresh()
	end
	local index = self:Find(entry)
	if index then
		PickupMacro(index)
	end
end

function Macros:PrintAll()
	local entries = Profile:GetEntries()
	if #entries == 0 then
		ns:Print(L["No macros yet. Open the settings with /dmo."])
		return
	end
	local bars = self:Bars()
	for _, entry in ipairs(entries) do
		local status = self:Status(entry)
		local color = status == "ok" and "|cFF33DD33" or "|cFFFFCC33"
		local text = (Macro.Build(entry) or L["no spells"]):gsub("\n", " ")
		print(color .. (entry.created and entry.name or Macros.AutoName(entry)) .. "|r  " .. text)
		local conflicts = self:KeyConflicts(entry, bars)
		if #conflicts > 0 then
			print("    |cFFFF4444" .. string.format(L["Taken: %s."], Macros.KeyList(conflicts)) .. "|r")
		end
	end
end

------------------------------------------------------------------------
-- Keys
------------------------------------------------------------------------

-- A spell for Shift, Ctrl or Alt is cast only if the key of the macro's button still presses that
-- button with the modifier held. The game looks for a binding of the whole combination first and
-- goes on to the plain key only when there is none, and out of the box many are taken: Ctrl+1 is
-- a pet button, Shift+1 an action bar page, Ctrl+F1 a stance. Such a combination never reaches
-- the macro, and nothing is cast. The addon finds them for the buttons its macros are on, tells
-- the player and, when asked, frees them.

-- The binding command of an action slot on the game's own bars, 12 slots to a page. Bar addons
-- keep these commands for their buttons. Pages 1, 2 and 7-10 are the main bar: its pages and the
-- bars of stances and forms.
local PAGE_COMMANDS = {
	[1] = "ACTIONBUTTON", [2] = "ACTIONBUTTON",
	[3] = "MULTIACTIONBAR3BUTTON", [4] = "MULTIACTIONBAR4BUTTON",
	[5] = "MULTIACTIONBAR2BUTTON", [6] = "MULTIACTIONBAR1BUTTON",
	[7] = "ACTIONBUTTON", [8] = "ACTIONBUTTON", [9] = "ACTIONBUTTON", [10] = "ACTIONBUTTON",
	[13] = "MULTIACTIONBAR5BUTTON", [14] = "MULTIACTIONBAR6BUTTON", [15] = "MULTIACTIONBAR7BUTTON",
}
local SLOTS = 180

-- The modifiers of a key as the game writes them, in its order: "ALT-CTRL-SHIFT-5".
local KEY_MODS = { "ALT", "CTRL", "SHIFT", "META" }
local MOD_LABELS = { ALT = "Alt", CTRL = "Ctrl", SHIFT = "Shift", META = "Meta" }

-- "ALT-CTRL-5" -> { ALT = true, CTRL = true }, "5". The key itself can be "-".
local function SplitKey(key)
	local mods = {}
	while true do
		local mod, rest = key:match("^(%u+)%-(.+)$")
		if not (mod and MOD_LABELS[mod]) then
			return mods, key
		end
		mods[mod], key = true, rest
	end
end

local function JoinKey(mods, base)
	local parts = {}
	for _, mod in ipairs(KEY_MODS) do
		if mods[mod] then
			parts[#parts + 1] = mod
		end
	end
	parts[#parts + 1] = base
	return table.concat(parts, "-")
end

-- "CTRL-BUTTON4" -> "Ctrl+Mouse Button 4"
function Macros.KeyLabel(key)
	local mods, base = SplitKey(key)
	local parts = {}
	for _, mod in ipairs(KEY_MODS) do
		if mods[mod] then
			parts[#parts + 1] = MOD_LABELS[mod]
		end
	end
	local name = type(GetBindingText) == "function" and GetBindingText(base) or nil
	parts[#parts + 1] = (type(name) == "string" and name ~= "") and name or base
	return table.concat(parts, "+")
end

-- What a binding command is called in the game's key bindings.
local function ActionName(action)
	local name = type(GetBindingName) == "function" and GetBindingName(action) or _G["BINDING_NAME_" .. action]
	return (type(name) == "string" and name ~= "") and name or action
end

-- 'Ctrl+5 ("Pet Button 5"), Shift+5 ("Action Page 5")' for a list of conflicts; the rest after
-- limit of them is an ellipsis.
function Macros.KeyList(conflicts, limit)
	local parts = {}
	for index, conflict in ipairs(conflicts) do
		if limit and index > limit then
			parts[#parts + 1] = "…"
			break
		end
		parts[#parts + 1] = string.format(L["%s (\"%s\")"], conflict.label, conflict.name)
	end
	return table.concat(parts, ", ")
end

-- The bar buttons with macros on them: { [name of the macro] = { binding command, ... } }.
function Macros:Bars()
	local bars = {}
	if type(GetActionInfo) ~= "function" or type(GetActionText) ~= "function" then
		return bars
	end
	for slot = 1, SLOTS do
		local prefix = PAGE_COMMANDS[math.floor((slot - 1) / 12) + 1]
		if prefix and GetActionInfo(slot) == "macro" then
			-- The text of a macro on a bar is its name.
			local name = GetActionText(slot)
			if type(name) == "string" and name ~= "" then
				local command = prefix .. ((slot - 1) % 12 + 1)
				local commands = bars[name]
				if not commands then
					commands = {}
					bars[name] = commands
				end
				if not commands[command] then
					commands[command] = true
					commands[#commands + 1] = command
				end
			end
		end
	end
	return bars
end

-- The binding commands of the bar buttons the entry's macro is on: the addon's macros have names
-- of their own. bars: what Macros:Bars returned, for a caller that asks about many entries.
function Macros:Commands(entry, bars)
	if not self:Find(entry) then
		return {}
	end
	return (bars or self:Bars())[entry.name] or {}
end

-- The combinations that should reach the entry's macro and run something else instead: its keys
-- with each modifier the macro asks about. A list of
--   { key = "CTRL-5", label = "Ctrl+5", action = "BONUSACTIONBUTTON5", name = "Pet Button 5",
--     command = "ACTIONBUTTON8", bound = true }
-- command is the button of the macro. bound: the combination itself is bound to the action;
-- without it the game got there by leaving modifiers out. bars: see Macros:Commands.
function Macros:KeyConflicts(entry, bars)
	local conflicts = {}
	if type(GetBindingKey) ~= "function" or type(GetBindingByKey) ~= "function" then
		return conflicts
	end
	local mods = Macro.Mods(Macro.Build(entry))
	if not next(mods) then
		return conflicts
	end
	local seen = {}
	for _, command in ipairs(self:Commands(entry, bars)) do
		for _, key in ipairs({ GetBindingKey(command) }) do
			-- What the plain key runs is asked the same way as what the combination runs: bar
			-- addons put their own buttons on the keys, and then both answers are theirs.
			local plain = GetBindingByKey(key)
			local held, base = SplitKey(key)
			for _, mod in ipairs(Macro.MODS) do
				local upper = mod:upper()
				if mods[mod] and not held[upper] and type(plain) == "string" and plain ~= "" then
					held[upper] = true
					local combo = JoinKey(held, base)
					held[upper] = nil
					local action = GetBindingByKey(combo)
					if type(action) == "string" and action ~= "" and action ~= plain and not seen[combo] then
						seen[combo] = true
						conflicts[#conflicts + 1] = {
							key = combo,
							label = Macros.KeyLabel(combo),
							action = action,
							name = ActionName(action),
							command = command,
							bound = type(GetBindingAction) == "function" and GetBindingAction(combo) == action,
						}
					end
				end
			end
		end
	end
	return conflicts
end

-- Makes the conflicting combinations of an entry press the button of its macro. A combination
-- bound to something else is unbound: from then on it follows the plain key wherever that goes.
-- One the game resolves by leaving modifiers out is bound to the button itself. Returns the
-- labels of the combinations, or nil in combat, where bindings cannot be changed.
function Macros:FreeKeys(entry)
	if InCombatLockdown() then
		ns:Print(L["Key bindings cannot be changed in combat."])
		return nil
	end
	local freed, seen = {}, {}
	for _ = 1, 3 do
		local conflicts = self:KeyConflicts(entry)
		if #conflicts == 0 then
			break
		end
		for _, conflict in ipairs(conflicts) do
			if conflict.bound then
				SetBinding(conflict.key)
			else
				SetBinding(conflict.key, conflict.command)
			end
			if not seen[conflict.key] then
				seen[conflict.key] = true
				freed[#freed + 1] = conflict.label
			end
		end
	end
	local save = SaveBindings or AttemptToSaveBindings
	if #freed > 0 and save and GetCurrentBindingSet then
		save(GetCurrentBindingSet())
	end
	return freed
end

-- Tells the player in chat about every conflict once: it is remembered with the settings until
-- it goes away. Returns true if the conflicts are not the ones of the last check.
function Macros:CheckKeys()
	local warned = ns.db and ns.db.warned
	if not warned then
		return false
	end
	local prefix = Profile.charKey .. ":"
	local current, signature = {}, {}
	local bars = self:Bars()
	for _, entry in ipairs(Profile:GetEntries()) do
		for _, conflict in ipairs(self:KeyConflicts(entry, bars)) do
			local id = prefix .. entry.name .. ":" .. conflict.key
			current[id] = conflict.action
			signature[#signature + 1] = id .. "=" .. conflict.action
			if warned[id] ~= conflict.action then
				warned[id] = conflict.action
				ns:Print(string.format(
					L["%s: %s runs \"%s\" instead of the macro, so the spell for that key is not cast. The addon's settings (/dmo) can free it."],
					entry.name, conflict.label, conflict.name))
			end
		end
	end
	for id in pairs(warned) do
		if id:sub(1, #prefix) == prefix and not current[id] then
			warned[id] = nil
		end
	end
	signature = table.concat(signature, "\n")
	local changed = signature ~= (self.keySignature or "")
	self.keySignature = signature
	return changed
end

-- Bindings and bar buttons change in bursts, and a button with a mouseover macro reports a change
-- whenever the macro shows another spell: the check runs once a moment later, and never in combat
-- (the end of combat asks again).
function Macros:QueueKeyCheck()
	if self.keyCheckQueued or not (C_Timer and C_Timer.After) then
		return
	end
	self.keyCheckQueued = true
	C_Timer.After(1, ns.Guard(function()
		self.keyCheckQueued = nil
		if not InCombatLockdown() and self:CheckKeys() then
			ns.Options:Refresh()
		end
	end))
end
