-- The settings page: a list of macros on the left, the selected one on the right: its icon to drag
-- to an action bar, name, spells, fallbacks and text. Options.lua shows the page in the game's
-- options, in a window of its own or inside EllesmereUI. It is built from stock Blizzard
-- templates; for the flat look Skin.lua restyles every widget.

local _, ns = ...
local L = ns.L

local Page = {}
Page.__index = Page
ns.Page = Page

local Macro = ns.Macro
local Macros = ns.Macros
local Profile = ns.Profile
local Skin = ns.Skin
local Spellbook = ns.Spellbook
local Guard = ns.Guard

Page.WIDTH, Page.HEIGHT = 640, 548
-- The spell boxes of every page: a shift-clicked spell goes into the one that has the keyboard.
Page.boxes = {}

local TOP = 40 -- the help text above the list and the editor: up to three lines
local LIST_WIDTH, LIST_HEIGHT, ROW_HEIGHT = 176, 300, 36
local EDITOR_X = LIST_WIDTH + 36
local EDITOR_WIDTH = Page.WIDTH - EDITOR_X
-- A spell row: label, icon, box, the arrow of the spellbook list, the rank menu.
local SPELL_ROW_HEIGHT, SPELL_LABEL_WIDTH, RANK_WIDTH = 28, 62, 100
local SPELL_BOX_X = SPELL_LABEL_WIDTH + 34
local SPELL_BOX_WIDTH = EDITOR_WIDTH - SPELL_BOX_X - 30 - RANK_WIDTH
local SUGGEST_ROWS, SUGGEST_ROW_HEIGHT = 8, 22
local SUGGEST_WIDTH = SPELL_BOX_WIDTH + 80 -- wider than the box: names with a rank are long

local GREEN, YELLOW, RED, GREY = "|cFF33DD33", "|cFFFFCC33", "|cFFFF4444", "|cFF999999"
local QUESTION_ICON = "Interface\\Icons\\INV_Misc_QuestionMark"

local STATUS_TEXT = {
	ok = GREEN .. L["in your macros: drag it to a bar"] .. "|r",
	new = YELLOW .. L["not created yet"] .. "|r",
	missing = YELLOW .. L["deleted from your macros"] .. "|r",
	empty = YELLOW .. L["no spells"] .. "|r",
	toolong = RED .. L["macro is too long"] .. "|r",
	full = RED .. L["no free macro slot"] .. "|r",
}

-- The spell rows of the editor, top to bottom. kind tells which spells suit the box.
local SPELL_ROWS = {
	{ field = "help", kind = "help", label = L["Friend"], color = { 0.4, 1, 0.4 }, tip = L["Helpful spell: friend under the mouse"] },
	{ field = "shift", kind = "help", label = "+ Shift", key = "Shift" },
	{ field = "ctrl", kind = "help", label = "+ Ctrl", key = "Ctrl" },
	{ field = "alt", kind = "help", label = "+ Alt", key = "Alt" },
	{ field = "harm", kind = "harm", label = L["Enemy"], color = { 1, 0.4, 0.4 }, tip = L["Harmful spell: enemy under the mouse"] },
}

------------------------------------------------------------------------
-- Helpers
------------------------------------------------------------------------

local function Selected()
	return ns.Options.selected
end

-- Sets the text unless the user is typing in the box.
local function SetBoxText(editBox, text)
	if not editBox:HasFocus() then
		editBox:SetText(text or "")
	end
end

-- Older clients have no EditBox:SetEnabled.
local function SetWidgetEnabled(widget, enabled)
	if widget.SetEnabled then
		widget:SetEnabled(enabled)
	else
		widget:EnableMouse(enabled)
	end
	widget:SetAlpha(enabled and 1 or 0.4)
end

local function Confirm(text, onAccept)
	StaticPopupDialogs.DMOUSEOVERCASTS_CONFIRM = StaticPopupDialogs.DMOUSEOVERCASTS_CONFIRM or {
		text = "%s",
		button1 = YES,
		button2 = NO,
		OnAccept = function(_, data)
			if data then
				data()
			end
		end,
		timeout = 0,
		whileDead = true,
		hideOnEscape = true,
		preferredIndex = 3,
	}
	StaticPopup_Show("DMOUSEOVERCASTS_CONFIRM", text, nil, onAccept)
end

-- A tooltip of one or two paragraphs. Hooked, so a template's own hover scripts stay.
local function Tooltip(frame, title, text)
	frame:HookScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:SetText(title, 1, 1, 1, 1, true)
		if text then
			GameTooltip:AddLine(text, nil, nil, nil, true)
		end
		GameTooltip:Show()
	end)
	frame:HookScript("OnLeave", function()
		GameTooltip:Hide()
	end)
end

-- Text for /cast from whatever is on the cursor: a spell from the spellbook or an item.
local function CursorSpellText()
	local kind, id, _, spellID = GetCursorInfo()
	if kind == "spell" and spellID then
		return (ns.GetSpellNameAndIcon(spellID))
	elseif kind == "item" and id then
		if C_Item and C_Item.GetItemNameByID then
			return C_Item.GetItemNameByID(id)
		end
		return GetItemInfo and (GetItemInfo(id))
	end
end

-- Text for /cast from a shift-clicked spell or item link.
function Page.LinkSpellText(link)
	local spellID = tonumber(link:match("|Hspell:(%d+)") or "")
	if spellID then
		return (ns.GetSpellNameAndIcon(spellID))
	end
	if link:find("|Hitem:") then
		return link:match("|h%[(.-)%]|h")
	end
end

local function SpellIcon(text)
	local _, icon = ns.ResolveSpell(text)
	return icon
end

-- The icon of an entry on this page: its first spell. On the bar the game picks the icon itself,
-- from the spell the macro would cast right now.
local function EntryIcon(entry)
	if entry.custom then
		return nil
	end
	for _, field in ipairs(Macro.SPELLS) do
		local icon = SpellIcon(entry[field])
		if icon then
			return icon
		end
	end
end

local function EntryName(entry)
	if entry.created then
		return entry.name
	end
	return entry.customName ~= "" and entry.customName or Macros.AutoName(entry)
end

-- The spells of an entry in one line: helpful ones green, the harmful one red.
local function EntrySpells(entry)
	if entry.custom then
		return L["own macro"]
	end
	local spells = {}
	for _, field in ipairs(Macro.SPELLS) do
		local text = entry[field]
		if text ~= "" then
			spells[#spells + 1] = (field == "harm" and "|cFFFF6666" or "|cFF66FF66") .. text .. "|r"
		end
	end
	return table.concat(spells, " / ")
end

local function Commit(field, value)
	local entry = Selected()
	if entry then
		entry[field] = value
		Profile:Changed(entry)
	end
end

-- Stores a spell typed, pasted, dropped, linked or picked into a spell box.
local function CommitSpell(field, input)
	local text = strtrim(input or "")
	if text == "" then
		Commit(field, "")
		return
	end
	local resolved = ns.ResolveSpell(text)
	if not resolved then
		ns:Print(string.format(L["Unknown spell: %s"], text))
		ns.Options:Refresh()
		return
	end
	Commit(field, resolved)
end

local function CommitName(input)
	local entry = Selected()
	if not entry then
		return
	end
	local name = ns.Utf8Truncate(strtrim(input or ""), Macros.NAME_LENGTH)
	if name ~= "" and Macros.IsNameTaken(name, entry) then
		ns:Print(string.format(L["There is already a macro named %s."], name))
		ns.Options:Refresh()
		return
	end
	Commit("customName", name)
end

------------------------------------------------------------------------
-- Widgets: stock templates, restyled for the flat look
------------------------------------------------------------------------

function Page:Text(parent, text, template, size)
	local fontString = parent:CreateFontString(nil, "OVERLAY", template or "GameFontHighlight")
	if self.flat then
		Skin:FontString(fontString, size or 12)
	end
	fontString:SetJustifyH("LEFT")
	fontString:SetText(text or "")
	return fontString
end

function Page:Small(parent, text)
	return self:Text(parent, text, "GameFontHighlightSmall", 11)
end

function Page:Label(parent, text)
	local label = self:Text(parent, text, "GameFontNormalSmall", 11)
	if self.flat then
		label:SetTextColor(1, 1, 1, 0.6)
	end
	return label
end

function Page:Button(parent, text, width, onClick)
	local button = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
	button:SetSize(width or 110, 22)
	button:SetText(text)
	button:SetScript("OnClick", onClick and Guard(onClick))
	if self.flat then
		Skin:Button(button)
	end
	return button
end

function Page:Check(parent, text, onClick)
	local check = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
	check:SetSize(24, 24)
	check.Text:SetText(text)
	check:SetScript("OnClick", Guard(function(self)
		onClick(self:GetChecked() and true or false)
	end))
	if self.flat then
		Skin:CheckBox(check)
	end
	return check
end

function Page:EditBox(parent, width, onCommit)
	local editBox = CreateFrame("EditBox", nil, parent, "InputBoxTemplate")
	editBox:SetSize(width, 20)
	editBox:SetAutoFocus(false)
	editBox:SetScript("OnEnterPressed", function(self)
		self:ClearFocus()
	end)
	editBox:SetScript("OnEscapePressed", function(self)
		self.revert = true
		self:ClearFocus()
	end)
	editBox:SetScript("OnEditFocusLost", Guard(function(self)
		if self.revert then
			self.revert = nil
			ns.Options:Refresh()
			return
		end
		onCommit(self:GetText())
	end))
	if self.flat then
		Skin:EditBox(editBox)
	end
	return editBox
end

-- Dropdown with radio entries: entries is { { text =, value =, disabled = }, ... } or a function
-- that returns such a list.
function Page:Dropdown(parent, width, entries, getValue, onSelect)
	local dropdown = CreateFrame("DropdownButton", nil, parent, "WowStyle1DropdownTemplate")
	dropdown:SetWidth(width)
	dropdown:SetupMenu(function(_, root)
		for _, entry in ipairs(type(entries) == "function" and entries() or entries) do
			local item = root:CreateRadio(entry.text, function()
				return getValue() == entry.value
			end, Guard(function()
				onSelect(entry.value)
			end), entry.value)
			if entry.disabled and item and item.SetEnabled then
				item:SetEnabled(false)
			end
		end
	end)
	if self.flat then
		Skin:Dropdown(dropdown)
	end
	return dropdown
end

-- Background and border of the list and of the macro text.
function Page:Panel(frame)
	if self.flat then
		Skin:Panel(frame)
		return
	end
	frame:SetBackdrop({
		bgFile = "Interface\\Buttons\\WHITE8X8",
		edgeFile = "Interface\\Buttons\\WHITE8X8",
		edgeSize = 1,
	})
	frame:SetBackdropColor(0, 0, 0, 0.35)
	frame:SetBackdropBorderColor(0.3, 0.3, 0.3, 1)
end

-- The color of a selected row.
function Page:SelectionColor(alpha)
	if self.flat then
		local r, g, b = Skin:AccentColor()
		return r, g, b, alpha
	end
	return 0.2, 0.73, 1, alpha
end

------------------------------------------------------------------------
-- Page
------------------------------------------------------------------------

-- Builds a page into parent. flat: the flat look instead of the game's own.
function Page.New(parent, flat)
	local self = setmetatable({ flat = flat and true or false, rows = {} }, Page)
	local frame = CreateFrame("Frame", nil, parent)
	frame:SetSize(Page.WIDTH, Page.HEIGHT)
	self.frame = frame

	local help = self:Small(frame, L["HELP"])
	help:SetPoint("TOPLEFT", 0, 0)
	help:SetPoint("RIGHT", frame, "RIGHT", 0, 0)
	if self.flat then
		help:SetTextColor(1, 1, 1, 0.6)
	else
		help:SetTextColor(0.8, 0.8, 0.8)
	end

	self:BuildList(frame)
	self:BuildEditor(frame)

	-- The book changes when a spell is learned, and the rank texts of its spells are loaded after
	-- the spells themselves: the rank menus follow. A client may lack one of the events.
	for _, event in ipairs({ "SPELLS_CHANGED", "SPELL_TEXT_UPDATE", "SPELL_DATA_LOAD_RESULT" }) do
		pcall(frame.RegisterEvent, frame, event)
	end
	frame:SetScript("OnEvent", function(_, event)
		-- The load events come for every spell anyone asks about: they matter only while the book
		-- waits for a rank text.
		if self.queued or not frame:IsVisible() or (event ~= "SPELLS_CHANGED" and not Spellbook.waiting) then
			return
		end
		self.queued = true
		C_Timer.After(0.3, Guard(function()
			self.queued = nil
			ns.Options:Refresh()
		end))
	end)
	return self
end

------------------------------------------------------------------------
-- Macro list
------------------------------------------------------------------------

function Page:SetupRow(row)
	if row.created then
		return
	end
	row.created = true
	row:SetHeight(ROW_HEIGHT)

	row.selectedTexture = row:CreateTexture(nil, "BACKGROUND")
	row.selectedTexture:SetAllPoints()
	row.selectedTexture:SetColorTexture(self:SelectionColor(0.25))

	row.highlight = row:CreateTexture(nil, "HIGHLIGHT")
	row.highlight:SetAllPoints()
	row.highlight:SetColorTexture(1, 1, 1, 0.08)

	row.icon = row:CreateTexture(nil, "ARTWORK")
	row.icon:SetSize(ROW_HEIGHT - 6, ROW_HEIGHT - 6)
	row.icon:SetPoint("LEFT", 4, 0)
	row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

	row.title = self:Text(row, "")
	row.title:SetPoint("TOPLEFT", ROW_HEIGHT + 4, -3)
	row.title:SetPoint("RIGHT", -4, 0)
	row.title:SetWordWrap(false)

	row.sub = self:Small(row, "")
	row.sub:SetPoint("BOTTOMLEFT", ROW_HEIGHT + 4, 4)
	row.sub:SetPoint("RIGHT", -4, 0)
	row.sub:SetWordWrap(false)
end

function Page:BuildList(panel)
	local page = self
	local scrollBox = CreateFrame("Frame", nil, panel, "WowScrollBoxList")
	scrollBox:SetSize(LIST_WIDTH, LIST_HEIGHT)
	scrollBox:SetPoint("TOPLEFT", 3, -TOP - 3)
	local scrollBar = CreateFrame("EventFrame", nil, panel, "MinimalScrollBar")
	scrollBar:SetPoint("TOPLEFT", scrollBox, "TOPRIGHT", 6, 0)
	scrollBar:SetPoint("BOTTOMLEFT", scrollBox, "BOTTOMRIGHT", 6, 0)

	local view = CreateScrollBoxListLinearView()
	view:SetElementExtent(ROW_HEIGHT)
	view:SetElementInitializer("Button", function(row, entry)
		page:SetupRow(row)
		local status = Macros:Status(entry)
		row.selectedTexture:SetShown(entry == Selected())
		row.icon:SetTexture(EntryIcon(entry) or QUESTION_ICON)
		row.title:SetText(EntryName(entry))
		row.sub:SetText(status == "ok" and EntrySpells(entry) or STATUS_TEXT[status])
		row:SetScript("OnClick", Guard(function()
			ns.Options:Select(entry)
		end))
	end)
	ScrollUtil.InitScrollBoxListWithScrollBar(scrollBox, scrollBar, view)
	if self.flat then
		Skin:ScrollBar(scrollBar)
	end
	function scrollBox:SetItems(items)
		self:SetDataProvider(CreateDataProvider(items), ScrollBoxConstants.RetainScrollPosition)
	end

	local background = CreateFrame("Frame", nil, panel, "BackdropTemplate")
	background:SetPoint("TOPLEFT", scrollBox, -3, 3)
	background:SetPoint("BOTTOMRIGHT", scrollBox, 3, -3)
	background:SetFrameLevel(math.max(scrollBox:GetFrameLevel() - 1, 0))
	self:Panel(background)
	self.list = scrollBox

	self.emptyText = self:Text(panel, L["No macros yet: press \"New macro\"."], "GameFontDisableSmall", 11)
	self.emptyText:SetPoint("TOP", scrollBox, "TOP", 0, -20)
	self.emptyText:SetWidth(LIST_WIDTH - 16)

	local add = self:Button(panel, L["New macro"], (LIST_WIDTH + 2) / 2, function()
		local entry = Profile:AddEntry()
		if entry then
			ns.Options:Select(entry)
		end
	end)
	add:SetPoint("TOPLEFT", scrollBox, "BOTTOMLEFT", -3, -10)
	self.addButton = add

	self.deleteButton = self:Button(panel, L["Delete"], (LIST_WIDTH + 2) / 2, function()
		local entry = Selected()
		if not entry then
			return
		end
		local question = Macros:Find(entry) and L["Delete the macro %s? It disappears from your macros and action bars."]
			or L["Delete %s from the list?"]
		Confirm(string.format(question, EntryName(entry)), function()
			if Macros:Delete(entry) then
				Profile:RemoveEntry(entry)
			end
		end)
	end)
	self.deleteButton:SetPoint("LEFT", add, "RIGHT", 4, 0)

	-- The look of the settings: this page moves to another place and is drawn in another style.
	local styleLabel = self:Label(panel, L["Settings look"])
	styleLabel:SetPoint("TOPLEFT", add, "BOTTOMLEFT", 2, -16)
	self.styleDropdown = self:Dropdown(panel, LIST_WIDTH + 6, function()
		return ns.Options:StyleEntries()
	end, function()
		return ns.Options:Style()
	end, function(style)
		ns.Options:SetStyle(style)
	end)
	self.styleDropdown:SetPoint("TOPLEFT", styleLabel, "BOTTOMLEFT", -2, -4)
end

------------------------------------------------------------------------
-- Spell suggestions
------------------------------------------------------------------------

-- The list under a spell box: the spellbook, narrowed down by the text typed in the box. It opens
-- when the user types or presses the arrow next to the box. Up and Down move the highlight, Enter
-- takes the highlighted spell, Tab the highlighted or the first one, a click any of them. A click
-- anywhere else closes it. Every page has one.
local Suggest = {}
Suggest.__index = Suggest

function Suggest.New(page, parent)
	local self = setmetatable({ page = page, items = {} }, Suggest)

	local frame = CreateFrame("Frame", nil, parent, "BackdropTemplate")
	frame:SetClampedToScreen(true)
	frame:EnableMouse(true)
	if page.flat then
		Skin:Popup(frame)
	else
		page:Panel(frame)
		frame:SetBackdropColor(0.06, 0.06, 0.06, 0.97)
	end
	frame:Hide()
	-- Also when the page is closed with the list open: it must not come back with the page.
	frame:SetScript("OnHide", function()
		self:Close()
	end)

	local scrollBox = CreateFrame("Frame", nil, frame, "WowScrollBoxList")
	scrollBox:SetPoint("TOPLEFT", 3, -3)
	scrollBox:SetPoint("BOTTOMRIGHT", -14, 3)
	local scrollBar = CreateFrame("EventFrame", nil, frame, "MinimalScrollBar")
	scrollBar:SetPoint("TOPLEFT", scrollBox, "TOPRIGHT", 3, 0)
	scrollBar:SetPoint("BOTTOMLEFT", scrollBox, "BOTTOMRIGHT", 3, 0)

	local view = CreateScrollBoxListLinearView()
	view:SetElementExtent(SUGGEST_ROW_HEIGHT)
	view:SetElementInitializer("Button", function(row, item)
		if not row.created then
			row.created = true
			row:SetHeight(SUGGEST_ROW_HEIGHT)

			row.selectedTexture = row:CreateTexture(nil, "BACKGROUND")
			row.selectedTexture:SetAllPoints()
			row.selectedTexture:SetColorTexture(page:SelectionColor(0.3))

			row.highlight = row:CreateTexture(nil, "HIGHLIGHT")
			row.highlight:SetAllPoints()
			row.highlight:SetColorTexture(1, 1, 1, 0.1)

			row.icon = row:CreateTexture(nil, "ARTWORK")
			row.icon:SetSize(SUGGEST_ROW_HEIGHT - 4, SUGGEST_ROW_HEIGHT - 4)
			row.icon:SetPoint("LEFT", 2, 0)
			row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

			row.text = page:Text(row, "")
			row.text:SetPoint("LEFT", row.icon, "RIGHT", 6, 0)
			row.text:SetPoint("RIGHT", -4, 0)
			row.text:SetWordWrap(false)
		end
		local spell = item.spell
		row.icon:SetTexture(spell.icon or QUESTION_ICON)
		row.text:SetText(spell.rank and (spell.name .. " " .. GREY .. spell.rank .. "|r") or spell.name)
		-- Spells that do not suit the box (a harmful one for friends) are listed last and dimmed.
		local shade = item.fit and 1 or 0.6
		row.text:SetTextColor(shade, shade, shade)
		row.selectedTexture:SetShown(item == self.items[self.selected])
		-- Taken on the press, not on the click: the client may take the keyboard from the box on the
		-- press already, and the list must not wait for the release to know what was chosen.
		row:SetScript("OnMouseDown", Guard(function()
			self:Pick(item)
		end))
	end)
	ScrollUtil.InitScrollBoxListWithScrollBar(scrollBox, scrollBar, view)
	if scrollBar.SetHideIfUnscrollable then
		scrollBar:SetHideIfUnscrollable(true)
	end
	if page.flat then
		Skin:ScrollBar(scrollBar)
	end

	frame:RegisterEvent("GLOBAL_MOUSE_DOWN")
	frame:SetScript("OnEvent", Guard(function()
		if self.row and not self:UnderMouse() then
			self:Dismiss()
		end
	end))

	self.frame, self.list = frame, scrollBox
	return self
end

-- Shows the spells for the text under the box of a spell row; closes the list if there are none.
function Suggest:Show(row, query)
	if self.row ~= row then
		self:Close()
		self.row = row
	end
	self.spells = self.spells or Spellbook.Read()
	local items = Spellbook.Search(self.spells, query, row.kind)
	if #items == 0 then
		self:Close()
		return
	end
	self.items = items
	-- What Enter takes: the first spell if its name starts with the text typed. Otherwise nothing
	-- is highlighted and Enter keeps the text, which may well be an item.
	self.selected = (strtrim(query) ~= "" and items[1].first) and 1 or nil

	local frame = self.frame
	-- Over everything on the page, wherever the page is shown: inside EllesmereUI the page itself is
	-- in the dialog layer. A frame takes the layer of a new parent, so it is set on every show.
	frame:SetFrameStrata("FULLSCREEN_DIALOG")
	frame:ClearAllPoints()
	frame:SetPoint("TOPLEFT", row.box, "BOTTOMLEFT", -6, -2)
	frame:SetSize(SUGGEST_WIDTH, math.min(#items, SUGGEST_ROWS) * SUGGEST_ROW_HEIGHT + 6)
	frame:Show()
	self.list:SetDataProvider(CreateDataProvider(items), ScrollBoxConstants.DiscardScrollPosition)
end

function Suggest:Close()
	self.row, self.spells, self.items, self.selected = nil, nil, {}, nil
	self.frame:Hide()
end

function Suggest:IsOpen(row)
	return self.row == row
end

-- The mouse is over the list or over the box and the arrow it belongs to.
function Suggest:UnderMouse()
	local row = self.row
	return row and (self.frame:IsMouseOver() or row.box:IsMouseOver() or row.browse:IsMouseOver()) or false
end

-- Closes the list without taking a spell from it. If the box has lost the keyboard meanwhile (a
-- click on the list's scroll bar does that on some clients), its text was not stored then: it is now.
function Suggest:Dismiss()
	local row = self.row
	self:Close()
	if row and not row.box:HasFocus() then
		CommitSpell(row.field, row.box:GetText())
	end
end

-- Moves the highlight. Past either end nothing is highlighted: Enter keeps the text as typed.
function Suggest:Move(step)
	local index = ((self.selected or 0) + step) % (#self.items + 1)
	self.selected = index > 0 and index or nil
	if self.selected then
		self.list:ScrollToElementDataIndex(index, ScrollBoxConstants.AlignNearest, 0, ScrollBoxConstants.NoScrollInterpolation)
	end
	local chosen = self.items[index]
	self.list:ForEachFrame(function(frame, item)
		frame.selectedTexture:SetShown(item == chosen)
	end)
end

-- Takes the highlighted spell of a row's list, or with any the first one if none is highlighted.
-- False if there is nothing to take.
function Suggest:Take(row, any)
	if self.row ~= row then
		return false
	end
	local item = self.items[self.selected] or (any and self.items[1])
	if not item then
		return false
	end
	self:Pick(item)
	return true
end

-- Puts a spell of the list into its box and stores it.
function Suggest:Pick(item)
	local row = self.row
	if not row then
		return
	end
	local text = item.spell.text
	self:Close()
	row.box:SetText(text)
	if row.box:HasFocus() then
		row.box:ClearFocus() -- stores the text of the box
	else
		CommitSpell(row.field, text)
	end
end

------------------------------------------------------------------------
-- Macro editor
------------------------------------------------------------------------

-- One spell: what it is for, its icon (spells can be dropped on it), the box with the spellbook
-- list and the rank menu. y is the top of the row in the editor.
function Page:BuildSpellRow(parent, spec, y)
	local field, suggest = spec.field, self.suggest
	local row = { field = field, kind = spec.kind }
	local tip = spec.tip or string.format(L["Helpful spell while %s is held"], spec.key)
	local hint = spec.key and string.format(L["Cast instead of the one above: another spell or another rank. %s with the key of the macro must not be bound to anything else: the addon tells you when it is."], spec.key)
	if spec.field == "alt" then
		hint = hint .. " " .. L["Alt is also the game's self-cast key by default: with it held, a cast without a unit may go to you."]
	end

	local label = self:Label(parent, spec.label)
	label:SetPoint("TOPLEFT", 0, y - 7)
	label:SetWidth(SPELL_LABEL_WIDTH)
	label:SetWordWrap(false)
	if spec.color then
		label:SetTextColor(spec.color[1], spec.color[2], spec.color[3])
	end
	row.label = label

	local icon = CreateFrame("Button", nil, parent)
	icon:SetSize(24, 24)
	icon:SetPoint("TOPLEFT", SPELL_LABEL_WIDTH, y)
	icon:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	icon.texture = icon:CreateTexture(nil, "ARTWORK")
	icon.texture:SetAllPoints()
	icon.texture:SetTexCoord(0.08, 0.92, 0.08, 0.92)
	local function Drop()
		local text = CursorSpellText()
		if text then
			ClearCursor()
			Commit(field, text)
		end
	end
	icon:SetScript("OnReceiveDrag", Guard(Drop))
	icon:SetScript("OnClick", Guard(function(_, mouse)
		if mouse == "RightButton" then
			Commit(field, "")
		elseif GetCursorInfo() then
			Drop()
		end
	end))
	Tooltip(icon, tip, (hint and (hint .. "\n\n") or "") .. L["Drag a spell from the spellbook here. Right click: clear."])
	row.icon = icon

	local box = self:EditBox(parent, SPELL_BOX_WIDTH, function(text)
		CommitSpell(field, text)
	end)
	box:SetPoint("TOPLEFT", SPELL_BOX_X, y - 2)
	box:SetScript("OnReceiveDrag", Guard(Drop))
	row.box = box

	-- The spellbook list: the arrow opens the whole book, typing narrows it down.
	local browse
	if self.flat then
		browse = CreateFrame("Button", nil, parent)
		browse:SetSize(20, 20)
		Skin:ArrowButton(browse)
	else
		browse = CreateFrame("Button", nil, parent, "UIPanelScrollDownButtonTemplate")
	end
	browse:SetPoint("LEFT", box, "RIGHT", 4, 0)
	browse:SetScript("OnClick", Guard(function()
		if suggest:IsOpen(row) then
			suggest:Dismiss()
		else
			box:SetFocus()
			suggest:Show(row, "")
		end
	end))
	Tooltip(browse, L["Pick a spell from your spellbook. Or just type in the box: the list shows the matching spells."])
	row.browse = browse

	-- The rank: shown for a spell the book has several ranks of.
	row.rank = self:Dropdown(parent, RANK_WIDTH, function()
		return row.rankEntries or {}
	end, function()
		return row.rankValue
	end, function(text)
		CommitSpell(field, text)
	end)
	row.rank:SetPoint("LEFT", box, "RIGHT", 30, 0)
	if row.rank.SetDefaultText then
		row.rank:SetDefaultText("?")
	end
	row.rank:Hide()
	Tooltip(row.rank, L["Rank to cast"], L["The highest one follows you as you learn new ranks; a rank chosen here stays."])

	-- Shares the place of the rank menu: a name that is not in the book has no ranks.
	row.note = self:Small(parent, "")
	row.note:SetPoint("LEFT", box, "RIGHT", 32, 0)
	row.note:SetWidth(RANK_WIDTH - 4)

	box:SetAltArrowKeyMode(false) -- Up and Down without Alt
	box:HookScript("OnTextChanged", Guard(function(self, userInput)
		if userInput then
			suggest:Show(row, self:GetText())
		end
	end))
	box:SetScript("OnArrowPressed", Guard(function(_, key)
		if key == "UP" or key == "DOWN" then
			if suggest:IsOpen(row) then
				suggest:Move(key == "DOWN" and 1 or -1)
			elseif key == "DOWN" then
				suggest:Show(row, "")
			end
		end
	end))
	box:SetScript("OnTabPressed", Guard(function()
		suggest:Take(row, true)
	end))
	box:SetScript("OnEnterPressed", Guard(function(self)
		if not suggest:Take(row) then
			if suggest:IsOpen(row) then
				suggest:Close() -- before the keyboard goes: the text is stored even with the mouse on the list
			end
			self:ClearFocus()
		end
	end))
	box:SetScript("OnEditFocusLost", Guard(function(self)
		if self.revert then
			self.revert = nil
			if suggest:IsOpen(row) then
				suggest:Close()
			end
			ns.Options:Refresh()
			return
		end
		if suggest:IsOpen(row) then
			-- A press on the list or the arrow: the client may take the keyboard from the box before
			-- the row or the arrow gets it. They decide; the list stays and the text is not stored yet.
			if suggest:UnderMouse() then
				return
			end
			suggest:Close()
		end
		CommitSpell(field, self:GetText())
	end))

	Page.boxes[#Page.boxes + 1] = box
	self.rows[field] = row
	return row
end

function Page:BuildEditor(panel)
	local editor = CreateFrame("Frame", nil, panel)
	editor:SetPoint("TOPLEFT", EDITOR_X, -TOP)
	editor:SetPoint("BOTTOMRIGHT", 0, 0)
	self.editor = editor

	-- The macro itself: drag the icon to an action bar.
	local macroIcon = CreateFrame("Button", nil, editor)
	macroIcon:SetSize(40, 40)
	macroIcon:SetPoint("TOPLEFT", 0, 0)
	macroIcon:RegisterForDrag("LeftButton")
	macroIcon.texture = macroIcon:CreateTexture(nil, "ARTWORK")
	macroIcon.texture:SetAllPoints()
	macroIcon.texture:SetTexCoord(0.08, 0.92, 0.08, 0.92)
	local highlight = macroIcon:CreateTexture(nil, "HIGHLIGHT")
	highlight:SetAllPoints()
	highlight:SetColorTexture(1, 1, 1, 0.15)
	local PickUp = Guard(function()
		if Selected() then
			Macros:PickUp(Selected())
		end
	end)
	macroIcon:SetScript("OnDragStart", PickUp)
	macroIcon:SetScript("OnClick", PickUp)
	Tooltip(macroIcon, L["Drag this icon to an action bar. The macro is also in the game's macro window (/macro)."])
	self.macroIcon = macroIcon

	local nameLabel = self:Label(editor, L["Macro name"])
	nameLabel:SetPoint("TOPLEFT", macroIcon, "TOPRIGHT", 12, 0)
	self.nameBox = self:EditBox(editor, 136, CommitName)
	self.nameBox:SetMaxLetters(Macros.NAME_LENGTH)
	self.nameBox:SetPoint("TOPLEFT", nameLabel, "BOTTOMLEFT", 4, -5)

	local scopeLabel = self:Label(editor, L["Stored in"])
	scopeLabel:SetPoint("TOPLEFT", nameLabel, "TOPLEFT", 156, 0)
	self.scopeDropdown = self:Dropdown(editor, 170, {
		{ text = L["character macros"], value = "char" },
		{ text = L["general macros"], value = "general" },
	}, function()
		return Selected() and Selected().scope
	end, function(scope)
		if Selected() then
			Macros:SetScope(Selected(), scope)
		end
	end)
	self.scopeDropdown:SetPoint("TOPLEFT", scopeLabel, "BOTTOMLEFT", 0, -2)

	self.pickupButton = self:Button(editor, L["Pick up the macro"], 150, PickUp)
	self.pickupButton:SetPoint("TOPLEFT", 0, -50)
	self.statusText = self:Small(editor, "")
	self.statusText:SetPoint("LEFT", self.pickupButton, "RIGHT", 10, 0)
	self.statusText:SetPoint("RIGHT", editor, "RIGHT", 0, 0)

	-- Spells
	self.suggest = Suggest.New(self, editor)
	local y = -84
	for _, spec in ipairs(SPELL_ROWS) do
		self:BuildSpellRow(editor, spec, y)
		y = y - SPELL_ROW_HEIGHT
	end
	self.helpRow, self.harmRow = self.rows.help, self.rows.harm

	-- An area spell at the cursor instead of a unit: which of the two it is.
	local cursorLabel = self:Label(editor, L["Area spell, at the cursor"])
	cursorLabel:SetPoint("TOPLEFT", 0, y - 7)
	self.cursorDropdown = self:Dropdown(editor, 170, {
		{ text = L["no"], value = "none" },
		{ text = L["the harmful spell"], value = "harm" },
		{ text = L["the helpful spell"], value = "help" },
	}, function()
		return Selected() and Selected().cursor
	end, function(side)
		Commit("cursor", side)
	end)
	self.cursorDropdown:SetPoint("LEFT", cursorLabel, "RIGHT", 10, 0)
	Tooltip(self.cursorDropdown, L["Area spell, at the cursor"],
		L["The spell lands on the ground under the mouse at once, without the targeting circle (Blizzard, Rain of Fire). The other spell still goes to the unit under the mouse. The focus, the target and yourself are left out."])
	y = y - SPELL_ROW_HEIGHT

	-- Fallbacks: each one can be left out.
	self.focusCheck = self:Check(editor, L["Nobody suitable under the mouse: the focus first"], function(checked)
		Commit("focus", checked)
	end)
	self.focusCheck:SetPoint("TOPLEFT", -4, y - 2)

	self.targetCheck = self:Check(editor, L["Nobody suitable under the mouse: cast on the target"], function(checked)
		Commit("fallback", checked and "target" or "none")
	end)
	self.targetCheck:SetPoint("TOPLEFT", self.focusCheck, "BOTTOMLEFT", 0, 0)

	self.selfCheck = self:Check(editor, L["Otherwise the helpful spell on yourself"], function(checked)
		Commit("selfCast", checked)
	end)
	self.selfCheck:SetPoint("TOPLEFT", self.targetCheck, "BOTTOMLEFT", 0, 0)

	self.deadCheck = self:Check(editor, L["Skip dead units (turn off for resurrection)"], function(checked)
		Commit("skipDead", checked)
	end)
	self.deadCheck:SetPoint("TOPLEFT", self.selfCheck, "BOTTOMLEFT", 0, 0)

	self.customCheck = self:Check(editor, L["Edit the macro by hand"], function(checked)
		local entry = Selected()
		if entry and checked and strtrim(entry.macro) == "" then
			entry.macro = Macro.Build(entry) or "#showtooltip\n/cast "
		end
		Commit("custom", checked)
	end)
	self.customCheck:SetPoint("TOPLEFT", self.deadCheck, "BOTTOMLEFT", 0, 0)

	-- Macro text
	local page = self
	local holder = CreateFrame("Frame", nil, editor, "BackdropTemplate")
	holder:SetPoint("TOPLEFT", self.customCheck, "BOTTOMLEFT", 4, -4)
	holder:SetPoint("RIGHT", editor, "RIGHT", 0, 0)
	holder:SetHeight(82)
	self:Panel(holder)
	holder:EnableMouse(true)

	local macroBox = CreateFrame("EditBox", nil, holder)
	macroBox:SetPoint("TOPLEFT", 6, -5)
	macroBox:SetPoint("BOTTOMRIGHT", -6, 5)
	macroBox:SetMultiLine(true)
	macroBox:SetAutoFocus(false)
	macroBox:SetFontObject(ChatFontNormal or "GameFontHighlightSmall")
	if self.flat then
		Skin:FontString(macroBox, 12)
	end
	macroBox:SetScript("OnEscapePressed", function(self)
		self.revert = true
		self:ClearFocus()
	end)
	macroBox:SetScript("OnTextChanged", function(self, userInput)
		local entry = Selected()
		if userInput and not (entry and entry.custom) then
			-- Generated macros are read-only: turn on "Edit the macro by hand" to change one.
			self:SetText(page.macroText or "")
		end
	end)
	macroBox:SetScript("OnEditFocusLost", Guard(function(self)
		local entry = Selected()
		if self.revert then
			self.revert = nil
			ns.Options:Refresh()
		elseif entry and entry.custom then
			Commit("macro", self:GetText())
		end
	end))
	holder:SetScript("OnMouseDown", function()
		macroBox:SetFocus()
	end)
	self.macroBox = macroBox

	self.macroNote = self:Small(editor, "")
	self.macroNote:SetPoint("TOPLEFT", holder, "BOTTOMLEFT", 0, -6)
	self.macroNote:SetPoint("RIGHT", editor, "RIGHT", 0, 0)

	-- The keys of the macro that run something else with Shift, Ctrl or Alt held (see "Keys" in
	-- Macros.lua): what they are, and a button that frees them. Shown only when there are any.
	self.keysButton = self:Button(editor, L["Free the keys"], 130, function()
		local entry = Selected()
		local conflicts = entry and Macros:KeyConflicts(entry) or {}
		if #conflicts == 0 then
			return
		end
		Confirm(string.format(L["Unbind %s? With the key of the macro they will then reach the macro. You can bind them again in the game's key bindings."],
			Macros.KeyList(conflicts)), function()
			local freed = Macros:FreeKeys(entry)
			if freed and #freed > 0 then
				ns:Print(string.format(L["Freed: %s."], table.concat(freed, ", ")))
			end
			ns.Options:Refresh()
		end)
	end)
	self.keysButton:SetSize(130, 20)
	self.keysButton:SetPoint("TOPRIGHT", holder, "BOTTOMRIGHT", 0, -3)
	self.keysNote = self:Small(editor, "")
	self.keysNote:SetPoint("TOPLEFT", self.macroNote, "BOTTOMLEFT", 0, -9)
	self.keysNote:SetPoint("RIGHT", editor, "RIGHT", 0, 0)
end

------------------------------------------------------------------------
-- Refresh
------------------------------------------------------------------------

-- book: the spellbook as Spellbook.Read returns it, for the rank menus; nil on a client without
-- ranks.
function Page:Refresh(book)
	if not self.frame:IsVisible() then
		return
	end
	local entries = Profile:GetEntries()
	local selected = Selected()
	self.list:SetItems(entries)
	self.emptyText:SetShown(#entries == 0)
	self.deleteButton:SetEnabled(selected ~= nil)
	self.styleDropdown:GenerateMenu()
	self.editor:SetShown(selected ~= nil)
	if selected then
		self:RefreshEditor(selected, book)
	end
end

function Page:RefreshSpellRow(row, entry, book)
	local text = entry[row.field]
	local _, icon, known = ns.ResolveSpell(text)
	row.icon.texture:SetTexture(icon or QUESTION_ICON)
	row.icon.texture:SetDesaturated(text == "")
	SetBoxText(row.box, text)
	if row.box.SetCursorPosition and not row.box:HasFocus() then
		row.box:SetCursorPosition(0) -- a long name shows its beginning, not its end
	end

	-- The rank menu: "highest rank" is the name alone, a rank the name with it.
	local entries, value
	if book and text ~= "" and not entry.custom then
		local name, rank, ranks = Spellbook.Ranks(book, text)
		if ranks then
			entries = { { text = L["highest"], value = name } }
			value = rank == nil and name or nil
			for _, item in ipairs(ranks) do
				entries[#entries + 1] = { text = item.rank, value = item.text }
				if rank and ns.Fold(item.rank) == ns.Fold(rank) then
					value = item.text
				end
			end
		end
	end
	row.rankEntries, row.rankValue = entries, value
	row.rank:SetShown(entries ~= nil)
	if entries then
		row.rank:GenerateMenu()
	end

	if text ~= "" and not known and not entries then
		row.note:SetText(YELLOW .. L["not in your spellbook"] .. "|r")
	else
		row.note:SetText("")
	end
	SetWidgetEnabled(row.box, not entry.custom)
	SetWidgetEnabled(row.icon, not entry.custom)
	SetWidgetEnabled(row.browse, not entry.custom)
	row.label:SetAlpha(entry.custom and 0.4 or 1)
end

function Page:RefreshEditor(entry, book)
	local status = Macros:Status(entry)
	local usable = status == "ok" or status == "new" or status == "missing"

	self.macroIcon.texture:SetTexture(EntryIcon(entry) or QUESTION_ICON)
	self.macroIcon.texture:SetDesaturated(not usable)
	SetBoxText(self.nameBox, EntryName(entry))
	self.scopeDropdown:GenerateMenu()
	self.pickupButton:SetEnabled(usable)
	local statusText = STATUS_TEXT[status]
	if Macros.pending[entry] then
		statusText = statusText .. "\n" .. YELLOW .. L["Changes made in combat are written after combat."] .. "|r"
	end
	self.statusText:SetText(statusText)

	for _, spec in ipairs(SPELL_ROWS) do
		self:RefreshSpellRow(self.rows[spec.field], entry, book)
	end

	-- An area spell at the cursor needs no unit: nothing is left to fall back to.
	local fallbacks = not entry.custom and not Macro.CursorSide(entry)
	self.cursorDropdown:SetEnabled(not entry.custom)
	self.cursorDropdown:GenerateMenu()
	self.focusCheck:SetChecked(entry.focus)
	self.focusCheck:SetEnabled(fallbacks)
	self.targetCheck:SetChecked(entry.fallback ~= "none")
	self.targetCheck:SetEnabled(fallbacks)
	self.selfCheck:SetChecked(entry.selfCast)
	self.selfCheck:SetEnabled(fallbacks)
	self.deadCheck:SetChecked(entry.skipDead)
	self.deadCheck:SetEnabled(not entry.custom)
	self.customCheck:SetChecked(entry.custom)

	local text = Macro.Build(entry)
	self.macroText = text or ""
	SetBoxText(self.macroBox, self.macroText)
	local shade = entry.custom and 1 or 0.75
	self.macroBox:SetTextColor(shade, shade, shade)

	local note = string.format("%d / %d", #self.macroText, Macro.MAX_LENGTH)
	if status == "toolong" then
		note = note .. "   " .. RED .. L["Too long: a game macro holds 255 bytes. Take out a spell or a fallback, or shorten the macro by hand."] .. "|r"
	end
	self.macroNote:SetText(note)

	-- A macro that is too long is not the one on the bar, and its note needs the room.
	local conflicts = status ~= "toolong" and Macros:KeyConflicts(entry) or {}
	self.keysButton:SetShown(#conflicts > 0)
	self.keysNote:SetShown(#conflicts > 0)
	if #conflicts > 0 then
		self.keysNote:SetText(RED .. string.format(L["Taken: %s."], Macros.KeyList(conflicts, 2)) .. " "
			.. L["The game runs that instead of the macro."] .. "|r")
	end
end
