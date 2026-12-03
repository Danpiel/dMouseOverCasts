-- The player's spellbook as a list for the spell boxes of the settings page: every spell that can
-- be cast, once, under the text /cast takes. On WoW Forever the book holds every learned rank: the
-- name alone casts the highest one, a lower rank is cast as "Name(Rank 2)".

local _, ns = ...

local Spellbook = {}
ns.Spellbook = Spellbook

-- True while the last reading left out a lower rank whose rank text is not loaded yet.
Spellbook.waiting = false
-- Spells whose data was asked for, so that a text that never comes is not asked for again.
local requested = {}

local function Flag(check, spellID)
	return (check and spellID and check(spellID)) and true or false
end

-- Known spells of a flyout: a spellbook button that opens a row of spells, like the mage portals.
local function FlyoutSpells(flyoutID, add)
	if C_Flyout and C_Flyout.GetFlyoutInfo and C_Flyout.GetFlyoutSlotInfo then
		local info = C_Flyout.GetFlyoutInfo(flyoutID)
		for index = 1, info and info.numSlots or 0 do
			local slot = C_Flyout.GetFlyoutSlotInfo(flyoutID, index)
			if slot and slot.isKnown then
				add(slot.spellID, slot.name)
			end
		end
	elseif GetFlyoutInfo and GetFlyoutSlotInfo then
		local _, _, numSlots = GetFlyoutInfo(flyoutID)
		for index = 1, numSlots or 0 do
			local spellID, _, isKnown, name = GetFlyoutSlotInfo(flyoutID, index)
			if isKnown then
				add(spellID, name)
			end
		end
	end
end

-- Reads the spellbook. Each spell is a table:
--   text     what /cast takes: the name, or "Name(Rank 2)" for a lower rank
--   name     the name alone
--   rank     the rank text of a lower rank; nil for the spell itself
--   number   the number in that text
--   top      for the spell itself: the rank text of its highest rank, if it has one
--   icon     its icon
--   help     can be cast on friends
--   harm     can be cast on enemies
--   key, nameKey   text and name folded for searching
function Spellbook.Read()
	local spells, seen = {}, {}
	Spellbook.waiting = false
	local book = C_SpellBook
	if not (book and book.GetNumSpellBookSkillLines and book.GetSpellBookSkillLineInfo and book.GetSpellBookItemInfo
		and Enum and Enum.SpellBookItemType and Enum.SpellBookSpellBank) then
		return spells
	end
	local bank = Enum.SpellBookSpellBank.Player
	local isHelpful, isHarmful = C_Spell and C_Spell.IsSpellHelpful, C_Spell and C_Spell.IsSpellHarmful

	local function add(spellID, name, icon, rank, top)
		if not name or name == "" then
			return
		end
		local text = rank and (name .. "(" .. rank .. ")") or name
		if seen[text] then
			return -- the same spell on two tabs of the book
		end
		seen[text] = true
		if not icon and spellID then
			icon = select(2, ns.GetSpellNameAndIcon(spellID))
		end
		spells[#spells + 1] = {
			text = text,
			name = name,
			rank = rank,
			number = rank and tonumber(rank:match("%d+")) or nil,
			top = (not rank and top and top ~= "") and top or nil,
			icon = icon,
			help = Flag(isHelpful, spellID),
			harm = Flag(isHarmful, spellID),
			key = ns.Fold(text),
			nameKey = ns.Fold(name),
		}
	end

	for line = 1, book.GetNumSpellBookSkillLines() or 0 do
		local info = book.GetSpellBookSkillLineInfo(line)
		-- offSpecID marks the tabs of the other specializations: listed, but not castable.
		if info and not info.shouldHide and not info.offSpecID then
			for slot = info.itemIndexOffset + 1, info.itemIndexOffset + info.numSpellBookItems do
				local item = book.GetSpellBookItemInfo(slot, bank)
				if item and not item.isPassive and not item.isOffSpec then
					if item.itemType == Enum.SpellBookItemType.Spell then
						if not (book.IsSpellBookItemLowRank and book.IsSpellBookItemLowRank(slot, bank)) then
							add(item.spellID or item.actionID, item.name, item.iconID, nil, item.subName)
						elseif item.subName and item.subName ~= "" then
							add(item.actionID, item.name, item.iconID, item.subName)
						elseif C_Spell and C_Spell.RequestLoadSpellData and item.actionID then
							-- Without its rank text a lower rank cannot be told apart. The text is
							-- loaded on request, once; an event tells when it is there (Page.lua).
							Spellbook.waiting = true
							if not requested[item.actionID] then
								requested[item.actionID] = true
								C_Spell.RequestLoadSpellData(item.actionID)
							end
						end
					elseif item.itemType == Enum.SpellBookItemType.Flyout then
						FlyoutSpells(item.actionID, add)
					end
				end
			end
		end
	end
	return spells
end

-- True on a client whose spellbook keeps the lower ranks (WoW Forever).
function Spellbook.HasRanks()
	return (C_SpellBook and C_SpellBook.IsSpellBookItemLowRank) ~= nil
end

-- The ranks the book has for the spell in a spell box, for the rank menu next to it. text is what
-- /cast takes: a name or "Name(Rank 2)". Returns the name alone, the text of the rank it holds (nil
-- for the name alone, which casts the highest rank) and the ranks, highest first:
-- { { rank = "Rank 3", text = "Name(Rank 3)" }, ... }. No ranks (nil) for a spell that has a single
-- rank or is not in the book.
function Spellbook.Ranks(spells, text)
	text = strtrim(text or "")
	local function find(name)
		local key, top, lower = ns.Fold(name), nil, {}
		for _, spell in ipairs(spells) do
			if spell.nameKey == key then
				if spell.rank then
					lower[#lower + 1] = spell
				else
					top = spell
				end
			end
		end
		return top, lower
	end

	-- The whole text first: a name may end in brackets of its own, like "Faerie Fire (Feral)".
	local rank
	local top, lower = find(text)
	if not top then
		local name, suffix = text:match("^(.+)%(([^()]*)%)$")
		if not name then
			return text
		end
		top, lower = find(strtrim(name))
		rank = strtrim(suffix)
	end
	if not top or #lower == 0 then
		return top and top.name or text, rank
	end

	table.sort(lower, function(a, b)
		return (a.number or 0) > (b.number or 0)
	end)
	local ranks = {}
	if top.top then
		ranks[1] = { rank = top.top, text = top.name .. "(" .. top.top .. ")" }
	end
	for _, spell in ipairs(lower) do
		ranks[#ranks + 1] = { rank = spell.rank, text = spell.text }
	end
	return top.name, rank, ranks
end

-- The spells to offer for the text typed in a spell box, best first: the ones that suit the box
-- (kind is "help" or "harm"), then names that start with the text, then by name. A lower rank is
-- offered only once the text holds the whole name of its spell. Without text: the whole book.
-- Returns a list of { spell =, fit = suits the box, first = its name starts with the text }.
function Spellbook.Search(spells, query, kind)
	query = ns.Fold(strtrim(query or ""))
	local items = {}
	for _, spell in ipairs(spells) do
		local position
		if spell.rank then
			if #query >= #spell.nameKey and spell.key:sub(1, #query) == query then
				position = 1
			end
		elseif query == "" then
			position = 1
		else
			position = spell.key:find(query, 1, true)
		end
		if position then
			items[#items + 1] = {
				spell = spell,
				fit = spell[kind] == true,
				first = position == 1,
				exact = spell.key == query,
			}
		end
	end
	table.sort(items, function(a, b)
		if a.exact ~= b.exact then
			return a.exact -- the spell typed in full is never pushed down by a better fitting one
		end
		if a.fit ~= b.fit then
			return a.fit
		end
		if a.first ~= b.first then
			return a.first
		end
		if a.spell.nameKey ~= b.spell.nameKey then
			return a.spell.nameKey < b.spell.nameKey
		end
		-- The spell itself, then its lower ranks from the highest down.
		return (a.spell.number or math.huge) > (b.spell.number or math.huge)
	end)
	return items
end
