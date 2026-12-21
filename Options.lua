-- One flat page shared between the standalone window and EllesmereUI.
local _, ns = ...
local L = ns.L

local Options = {}
ns.Options = Options

local Page = ns.Page
local Profile = ns.Profile
local Skin = ns.Skin
local Spellbook = ns.Spellbook
local Guard = ns.Guard

Options.STYLES = { "ellesmere", "flat" }
Options.STYLE_TITLES = { ellesmere = "EllesmereUI", flat = L["Shared window"] }

local HEADER_HEIGHT, PAD = 40, 16
local GREY = "|cFF999999"

local function VersionText()
	return "v" .. ns.version .. "  " .. (ns.isForever and "World of Warcraft: Forever" or "Retail")
end

------------------------------------------------------------------------
-- Startup
------------------------------------------------------------------------

function Options:Init()
	self.pages = {}

	-- Shift-click on a spell or item while a spell box has the keyboard puts its name in the box.
	local function OnInsertLink(link)
		if type(link) ~= "string" then
			return
		end
		for _, box in ipairs(Page.boxes) do
			if box:HasFocus() then
				local text = Page.LinkSpellText(link)
				if text then
					box:SetText(text)
					box:ClearFocus()
				end
				return
			end
		end
	end
	if ChatEdit_InsertLink then
		hooksecurefunc("ChatEdit_InsertLink", OnInsertLink)
	end
	if ChatFrameUtil and ChatFrameUtil.InsertLink then
		hooksecurefunc(ChatFrameUtil, "InsertLink", OnInsertLink)
	end
end

------------------------------------------------------------------------
-- Look
------------------------------------------------------------------------

-- The look in use: the player's choice, or EllesmereUI's panel with EllesmereUI installed and the
-- flat window without it. A choice of EllesmereUI falls back the same way once it is gone.
function Options:Style()
	local style = ns.db and ns.db.style
	local ellesmere = ns.Ellesmere:IsAvailable()
	if style == "ellesmere" and not ellesmere then
		style = nil
	end
	-- (the flat look, the settings window Danpiel's addons share, unless EllesmereUI's was chosen)
	return style or "flat"
end

-- The entries of the look menu. EllesmereUI is listed without EllesmereUI too, greyed out.
function Options:StyleEntries()
	local entries = {}
	for _, style in ipairs(self.STYLES) do
		local text, disabled = self.STYLE_TITLES[style], false
		if style == "ellesmere" and not ns.Ellesmere:IsAvailable() then
			text, disabled = text .. " " .. GREY .. L["(not installed)"] .. "|r", true
		end
		entries[#entries + 1] = { text = text, value = style, disabled = disabled }
	end
	return entries
end

-- Stores the look and shows the settings in it. They move on the next frame: the choice comes
-- from a menu of the page, which must not be moved or hidden in the middle of its own click.
function Options:SetStyle(style)
	if not self.STYLE_TITLES[style] then
		return
	end
	if style == "ellesmere" and not ns.Ellesmere:IsAvailable() then
		ns:Print(L["EllesmereUI is not installed."])
		return
	end
	local old = self:Style()
	ns.db.style = style
	if style ~= old then
		C_Timer.After(0, Guard(function()
			Options:ApplyStyle()
		end))
	end
end

function Options:ApplyStyle()
	local style = self:Style()
	for _, page in pairs(self.pages) do
		local menu = page.styleDropdown
		if menu.CloseMenu then
			pcall(menu.CloseMenu, menu)
		end
	end
	if self.window then
		self.window:Hide()
	end
	if style ~= "ellesmere" then
		ns.Ellesmere:Close()
	elseif ns.DanpielUI then
		ns.DanpielUI:Detach("dMouseOverCasts")
	end
	self:Open()
end

------------------------------------------------------------------------
-- Opening
------------------------------------------------------------------------

-- Opens the settings in their look: EllesmereUI's panel where that look was chosen, else the
-- settings window all of Danpiel's addons share (/daddons), at this page. Neither opens in combat:
-- then the addon's own window.
function Options:Open()
	if self:Style() == "ellesmere" and ns.Ellesmere:Open() then
		return
	end
	local ui = ns.DanpielUI
	if ui and not InCombatLockdown() then
		ui:Menu("dMouseOverCasts")
		if ui.frame and ui.frame:IsShown() and ui.active == "dMouseOverCasts" then
			return
		end
	end
	self:ShowWindow()
end

function Options:Attach(parent, x, y)
	local page = self.pages.flat
	if not page then
		page = Page.New(parent, true)
		self.pages.flat = page
	elseif page.frame:GetParent() ~= parent then
		local ui = ns.DanpielUI
		if ui.frame and parent ~= ui.frame.hosts["dMouseOverCasts"] then ui:Detach("dMouseOverCasts") end
		page.frame:SetParent(parent)
	end
	page.frame:ClearAllPoints()
	page.frame:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
	page.frame:Show()
	return page
end

function Options:CreateWindow()
	if self.window then
		return self.window
	end
	local frame = CreateFrame("Frame", "dMouseOverCastsOptionsFrame", UIParent, "BackdropTemplate")
	frame:SetSize(Page.WIDTH + 2 * PAD, HEADER_HEIGHT + 12 + Page.HEIGHT + PAD)
	frame:SetPoint("CENTER")
	frame:SetFrameStrata("HIGH")
	frame:SetClampedToScreen(true)
	frame:SetMovable(true)
	frame:EnableMouse(true)
	frame:RegisterForDrag("LeftButton")
	frame:SetScript("OnDragStart", frame.StartMoving)
	frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
	frame:Hide()
	Skin:Window(frame, HEADER_HEIGHT)
	if UISpecialFrames then
		tinsert(UISpecialFrames, frame:GetName()) -- Escape closes it
	end

	local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
	Skin:FontString(title, 16)
	title:SetPoint("TOPLEFT", 14, -12)
	title:SetText("dMouseOverCasts")
	title:SetTextColor(1, 1, 1, 0.95)
	local subtitle = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	Skin:FontString(subtitle, 11)
	subtitle:SetPoint("LEFT", title, "RIGHT", 10, -1)
	subtitle:SetText("by Danpiel  " .. GREY .. VersionText() .. "|r")
	subtitle:SetTextColor(1, 1, 1, 0.6)

	local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
	close:SetSize(28, 28)
	close:SetPoint("TOPRIGHT", -6, -6)
	close:SetScript("OnClick", function()
		frame:Hide()
	end)
	Skin:CloseButton(close)

	self.window = frame
	return frame
end

-- The settings in the addon's own window.
function Options:ShowWindow()
	local window = self:CreateWindow()
	self:Attach(window, PAD, -HEADER_HEIGHT - 12)
	window:Show()
	self:Refresh()
end

-- The settings in a tab of EllesmereUI's panel; host is the frame Ellesmere.lua made there.
function Options:ShowEmbedded(host)
	if self.window then
		self.window:Hide()
	end
	self:Attach(host, 0, 0)
	self:Refresh()
end

------------------------------------------------------------------------
-- Content
------------------------------------------------------------------------

function Options:Select(entry)
	self.selected = entry
	self:Refresh()
end

-- Redraws the page that is on screen. Called after every change to the macros.
function Options:Refresh()
	local visible = false
	for _, page in pairs(self.pages or {}) do
		visible = visible or page.frame:IsVisible()
	end
	if not visible then
		return
	end

	local entries = Profile:GetEntries()
	local found = false
	for _, entry in ipairs(entries) do
		if entry == self.selected then
			found = true
		end
	end
	if not found then
		self.selected = entries[1]
	end

	-- The rank menus need the spellbook; only WoW Forever has ranks.
	local book = Spellbook.HasRanks() and Spellbook.Read() or nil
	for _, page in pairs(self.pages) do
		page:Refresh(book)
	end
end

if ns.DanpielUI then
	ns.DanpielUI:Register("dMouseOverCasts", ns.DanpielUI.Text("Mouseover spells", "Макросы мыши", "Mouseover-Zauber", "Sorts au survol"), function(host)
		Options:ShowEmbedded(host)
	end, { width = Page.WIDTH, height = Page.HEIGHT, subtitle = ns.version and "v" .. ns.version })
end
