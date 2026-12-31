OneView = AceLibrary("AceAddon-2.0"):new("AceEvent-2.0", "AceDB-2.0", "AceConsole-2.0", "AceDebug-2.0")
local L = AceLibrary("AceLocale-2.0"):new("OneView")

local SLOT_SIZE = 36
local COLS = 10
-- Character-sheet style: 2 columns, 10 rows (must be above PlaceEquipment)
local EQUIP_LEFT  = { 1, 2, 3, 15, 5, 4, 19, 9, 16, 18 }
local EQUIP_RIGHT = { 10, 6, 7, 8, 11, 12, 13, 14, 17, 0 }

function OneView:SlotSize()
	local s = 1
	if self.db and self.db.profile and self.db.profile.scale then
		s = self.db.profile.scale
	end
	return math.floor(SLOT_SIZE * s + 0.5)
end
function OneView:Cols()
	if self.db and self.db.profile then
		return self.db.profile.cols or self.db.profile.columns or COLS
	end
	return COLS
end
function OneView:Pad()
	local p = 2
	if self.db and self.db.profile and self.db.profile.padding then
		p = self.db.profile.padding
	end
	if p < 0 then p = 0 end
	if p > 12 then p = 12 end
	return p
end
function OneView:FrameScale()
	return 1
end

function OneView:FitEdges(btn)
	if not btn or not btn.obEdges then return end
	local bw = btn:GetWidth() or self:SlotSize()
	local bh = btn:GetHeight() or self:SlotSize()
	if bw < 4 then bw = self:SlotSize() end
	if bh < 4 then bh = self:SlotSize() end
	local thick = 2
	local inset = 1
	local ew = bw - (inset * 2)
	local eh = bh - (inset * 2)
	if ew < 4 then ew = bw end
	if eh < 4 then eh = bh end
	if btn.obEdges.top then
		btn.obEdges.top:SetWidth(ew)
		btn.obEdges.top:SetHeight(thick)
	end
	if btn.obEdges.bottom then
		btn.obEdges.bottom:SetWidth(ew)
		btn.obEdges.bottom:SetHeight(thick)
	end
	if btn.obEdges.left then
		btn.obEdges.left:SetWidth(thick)
		btn.obEdges.left:SetHeight(eh)
	end
	if btn.obEdges.right then
		btn.obEdges.right:SetWidth(thick)
		btn.obEdges.right:SetHeight(eh)
	end
end

function OneView:SizeButton(btn)
	if not btn then return end
	local s = self:SlotSize()
	btn:SetWidth(s)
	btn:SetHeight(s)
	if btn.icon then
		btn.icon:SetWidth(s * (32 / 37))
		btn.icon:SetHeight(s * (32 / 37))
		btn.icon:ClearAllPoints()
		btn.icon:SetPoint("CENTER", btn, "CENTER", 0, 0)
	end
	if btn.border then
		local b = s * (64 / 37)
		btn.border:SetWidth(b)
		btn.border:SetHeight(b)
	end
	self:FitEdges(btn)
end

function OneView:EnsureEdges(btn)
	if not btn then return end
	if not btn.obEdges then
		btn.obEdges = {}
		local function edge(point, w, h)
			local tex = btn:CreateTexture(nil, "OVERLAY")
			tex:SetTexture("Interface\\ChatFrame\\ChatFrameBackground")
			tex:SetWidth(w)
			tex:SetHeight(h)
			tex:SetPoint(point, btn, point, 0, 0)
			tex:Hide()
			return tex
		end
		btn.obEdges.top = edge("TOP", 4, 2)
		btn.obEdges.bottom = edge("BOTTOM", 4, 2)
		btn.obEdges.left = edge("LEFT", 2, 4)
		btn.obEdges.right = edge("RIGHT", 2, 4)
	end
	self:FitEdges(btn)
end

function OneView:ColorEdges(btn, r, g, b, show)
	self:EnsureEdges(btn)
	self:SizeButton(btn)
	if show then
		local e
		for _, e in pairs(btn.obEdges) do
			e:SetVertexColor(r, g, b)
			e:SetAlpha(1)
			e:Show()
		end
	else
		local e
		for _, e in pairs(btn.obEdges) do
			e:Hide()
		end
	end
end

function OneView:ShortName(id)
	if not id or id == "" then return "?" end
	local _, _, n = string.find(id, "([^ ]+)")
	return n or id
end

function OneView:PlaceEquipment()
	local eq = self.equipFrame
	if not eq then return 80, 400 end
	if not EQUIP_LEFT or not EQUIP_RIGHT then return 80, 400 end
	local ss = self:SlotSize()
	local pad = 4
	local step = ss + pad
	local i, slot
	for i, slot in ipairs(EQUIP_LEFT) do
		local btn = self.equipBtns[slot]
		if btn then
			self:SizeButton(btn)
			btn:ClearAllPoints()
			btn:SetPoint("TOPLEFT", eq, "TOPLEFT", 0, -((i - 1) * step))
			btn:Show()
		end
	end
	for i, slot in ipairs(EQUIP_RIGHT) do
		local btn = self.equipBtns[slot]
		if btn then
			self:SizeButton(btn)
			btn:ClearAllPoints()
			btn:SetPoint("TOPLEFT", eq, "TOPLEFT", step, -((i - 1) * step))
			btn:Show()
		end
	end
	local w = step * 2 + 4
	local h = step * 10 + 4
	eq:SetWidth(w)
	eq:SetHeight(h)
	return w, h
end

function OneView:ApplyScale(scale)
	self.db.profile.scale = scale
	self:OrganizeFrame()
end

function OneView:ApplyPadding(pad)
	pad = tonumber(pad) or 2
	if pad < 0 then pad = 0 end
	if pad > 12 then pad = 12 end
	self.db.profile.padding = pad
	self:OrganizeFrame()
end

function OneView:OrganizeFrame()
	self:RefreshAll(true)
end

local EQUIP_EMPTY = {
	[0]  = "Interface\\AddOns\\OneView\\Textures\\Slot-Ammo",
	[1]  = "Interface\\AddOns\\OneView\\Textures\\Slot-Head",
	[2]  = "Interface\\AddOns\\OneView\\Textures\\Slot-Neck",
	[3]  = "Interface\\AddOns\\OneView\\Textures\\Slot-Shoulder",
	[4]  = "Interface\\AddOns\\OneView\\Textures\\Slot-Shirt",
	[5]  = "Interface\\AddOns\\OneView\\Textures\\Slot-Chest",
	[6]  = "Interface\\AddOns\\OneView\\Textures\\Slot-Waist",
	[7]  = "Interface\\AddOns\\OneView\\Textures\\Slot-Legs",
	[8]  = "Interface\\AddOns\\OneView\\Textures\\Slot-Feet",
	[9]  = "Interface\\AddOns\\OneView\\Textures\\Slot-Wrists",
	[10] = "Interface\\AddOns\\OneView\\Textures\\Slot-Hands",
	[11] = "Interface\\AddOns\\OneView\\Textures\\Slot-Finger",
	[12] = "Interface\\AddOns\\OneView\\Textures\\Slot-Finger",
	[13] = "Interface\\AddOns\\OneView\\Textures\\Slot-Trinket",
	[14] = "Interface\\AddOns\\OneView\\Textures\\Slot-Trinket",
	[15] = "Interface\\AddOns\\OneView\\Textures\\Slot-Back",
	[16] = "Interface\\AddOns\\OneView\\Textures\\Slot-MainHand",
	[17] = "Interface\\AddOns\\OneView\\Textures\\Slot-SecondaryHand",
	[18] = "Interface\\AddOns\\OneView\\Textures\\Slot-Ranged",
	[19] = "Interface\\AddOns\\OneView\\Textures\\Slot-Tabard",
}

local EQUIP_SLOT_NAME = {
	[0] = "Ammo", [1] = "Head", [2] = "Neck", [3] = "Shoulder", [4] = "Shirt",
	[5] = "Chest", [6] = "Waist", [7] = "Legs", [8] = "Feet", [9] = "Wrist",
	[10] = "Hands", [11] = "Finger", [12] = "Finger", [13] = "Trinket",
	[14] = "Trinket", [15] = "Back", [16] = "Main Hand", [17] = "Off Hand",
	[18] = "Ranged", [19] = "Tabard",
}

local EQUIP_INV_INFO = {
	[0] = "AmmoSlot", [1] = "HeadSlot", [2] = "NeckSlot", [3] = "ShoulderSlot",
	[4] = "ShirtSlot", [5] = "ChestSlot", [6] = "WaistSlot", [7] = "LegsSlot",
	[8] = "FeetSlot", [9] = "WristSlot", [10] = "HandsSlot", [11] = "Finger0Slot",
	[12] = "Finger1Slot", [13] = "Trinket0Slot", [14] = "Trinket1Slot",
	[15] = "BackSlot", [16] = "MainHandSlot", [17] = "SecondaryHandSlot",
	[18] = "RangedSlot", [19] = "TabardSlot",
}

local EQUIP_CHAR_SLOT = {
	[0] = "CharacterAmmoSlot",
	[1] = "CharacterHeadSlot",
	[2] = "CharacterNeckSlot",
	[3] = "CharacterShoulderSlot",
	[15] = "CharacterBackSlot",
	[5] = "CharacterChestSlot",
	[4] = "CharacterShirtSlot",
	[19] = "CharacterTabardSlot",
	[9] = "CharacterWristSlot",
	[10] = "CharacterHandsSlot",
	[6] = "CharacterWaistSlot",
	[7] = "CharacterLegsSlot",
	[8] = "CharacterFeetSlot",
	[11] = "CharacterFinger0Slot",
	[12] = "CharacterFinger1Slot",
	[13] = "CharacterTrinket0Slot",
	[14] = "CharacterTrinket1Slot",
	[16] = "CharacterMainHandSlot",
	[17] = "CharacterSecondaryHandSlot",
	[18] = "CharacterRangedSlot",
}

function OneView:HasItemId(itemId)
	if itemId == nil then return false end
	if itemId == 0 or itemId == "" or itemId == "nil" then return false end
	local s = tostring(itemId)
	if s == "0" or s == "" then return false end
	return true
end

function OneView:TexLooksOk(p)
	if not p or p == "" then return false end
	local l = string.lower(tostring(p))
	if string.find(l, "questionmark") then return false end
	if string.find(l, "inv_misc_question") then return false end
	return true
end

function OneView:ReadPaperdollEmpty(slot)
	local name = EQUIP_CHAR_SLOT[slot]
	if not name then return end
	local frame = getglobal(name)
	if not frame then return end
	local function grab(tex)
		if tex and tex.GetTexture then
			local p = tex:GetTexture()
			if self:TexLooksOk(p) then return p end
		end
	end
	-- Empty silhouettes live on NormalTexture, not IconTexture
	if frame.GetNormalTexture then
		local p = grab(frame:GetNormalTexture())
		if p then return p end
	end
	local p = grab(getglobal(name.."NormalTexture"))
	if p then return p end
	if frame.GetPushedTexture then
		p = grab(frame:GetPushedTexture())
		if p then return p end
	end
	return nil
end

function OneView:CacheEmptyEquipArt()
	self.emptyArt = self.emptyArt or {}
	local slot, name
	for slot, name in pairs(EQUIP_CHAR_SLOT) do
		local p = self:ReadPaperdollEmpty(slot)
		if p then
			self.emptyArt[slot] = p
		elseif not self.emptyArt[slot] or not self:TexLooksOk(self.emptyArt[slot]) then
			self.emptyArt[slot] = EQUIP_EMPTY[slot]
		end
	end
end

function OneView:EmptyEquipTex(slot)
	-- Addon TGAs always exist; client PaperDoll files do not on Emberveil
	return EQUIP_EMPTY[slot]
end

local EQUIP_LAYOUT = {
	{ slot = 1,  x = 44, y = 0 },
	{ slot = 2,  x = 0,  y = 38 },
	{ slot = 3,  x = 88, y = 38 },
	{ slot = 15, x = 0,  y = 76 },
	{ slot = 5,  x = 44, y = 76 },
	{ slot = 4,  x = 0,  y = 114 },
	{ slot = 19, x = 88, y = 114 },
	{ slot = 9,  x = 0,  y = 152 },
	{ slot = 10, x = 88, y = 152 },
	{ slot = 6,  x = 44, y = 190 },
	{ slot = 7,  x = 44, y = 228 },
	{ slot = 8,  x = 44, y = 266 },
	{ slot = 11, x = 0,  y = 304 },
	{ slot = 12, x = 88, y = 304 },
	{ slot = 13, x = 0,  y = 342 },
	{ slot = 14, x = 88, y = 342 },
	{ slot = 16, x = 8,  y = 390 },
	{ slot = 17, x = 48, y = 390 },
	{ slot = 18, x = 88, y = 390 },
	{ slot = 0,  x = 48, y = 416 },
}

function OneView:OnInitialize()
	self:RegisterDB("OneViewDB")
	self:RegisterDefaults("profile", {
		point = nil,
		scale = 1,
		cols = 10,
		columns = 10,
		padding = 2,
		optionsScale = 0.85,
		colorRarity = false,
		locked = false,
		clamped = true,
		bagBreak = false,
		colors = {
			mouseover = { r = 0, g = 0.7, b = 1 },
			ammo = { r = 1, g = 1, b = 0 },
			soul = { r = 0.5, g = 0.5, b = 1 },
			prof = { r = 1, g = 0, b = 1 },
			bground = { r = 0, g = 0, b = 0, a = 0.45 },
			rarity = false,
		},
		bg = { r = 0, g = 0, b = 0, a = 0.45 },
	})
	SLASH_ONEVIEW1 = "/ov"
	SLASH_ONEVIEW2 = "/oneview"
	SLASH_ONEVIEW3 = "/ovshow"
	SlashCmdList["ONEVIEW"] = function(msg)
		if OneView and OneView.HandleSlash then
			OneView:HandleSlash(msg)
		end
	end
	self:RegisterChatCommand({ "/ov", "/oneview", "/ovshow" }, {
		type = "execute",
		func = function()
			self:HandleSlash("")
		end,
	})
	SlashCmdList["ONEVIEW"] = function(msg)
		if OneView and OneView.HandleSlash then
			OneView:HandleSlash(msg)
		end
	end

	self.storage = OneStorage
	self.charIndex = 1
	self:CreateFrame()
end

function OneView:OnEnable()
	self.storage = OneStorage
	if OneStorage.InitDB then OneStorage:InitDB() end
	if OneStorage.CharKey then
		self.faction, self.charId = OneStorage:CharKey()
	end
	self:RegisterEvent("PLAYER_ENTERING_WORLD", function()
		if OneStorage.FirstSave then OneStorage:FirstSave() end
		if OneStorage.CharKey then
			self.faction, self.charId = OneStorage:CharKey()
		end
		OneView:AttachViewButton()
	end)
	self:RegisterEvent("BAG_UPDATE", function()
		if OneStorage.SaveBag then OneStorage:SaveBag(arg1) end
	end)
	self:RegisterEvent("BANKFRAME_OPENED", function()
		OneStorage.bankOpened = true
		OneStorage:SaveBag(-1)
		local i
		for i = 5, 10 do OneStorage:SaveBag(i) end
	end)
	self:RegisterEvent("BANKFRAME_CLOSED", function()
		OneStorage.bankOpened = false
	end)
	self:RegisterEvent("PLAYERBANKSLOTS_CHANGED", function()
		OneStorage:SaveBag(-1)
	end)
	self:RegisterEvent("UNIT_INVENTORY_CHANGED", function()
		if arg1 == "player" or not arg1 then
			OneStorage:SaveEquipment()
		end
	end)
	self:RegisterEvent("PLAYER_MONEY", function()
		OneStorage:SaveMoney()
	end)
	self:CacheEmptyEquipArt()
	self:AttachViewButton()
	DEFAULT_CHAT_FRAME:AddMessage("|cff00ff00OneView:|r loaded. Type |cffffff00/ov|r or press View on OneBag.")
end

function OneView:HandleSlash(msg)
	msg = msg or ""
	local _, _, n = string.find(msg, "(%d+)")
	if n and (string.find(msg, "scale") or string.find(msg, "^%s*%d+%s*$")) then
		local v = tonumber(n)
		if v > 3 then v = v / 100 end
		if v < 0.35 then v = 0.35 end
		if v > 1.5 then v = 1.5 end
		if self.db and self.db.profile then
			self.db.profile.scale = v
		end
		if not self.frame then self:CreateFrame() end
		if self.frame then
			self.frame:Show()
			self.frame:ClearAllPoints()
			self.frame:SetPoint("TOP", UIParent, "TOP", 0, -16)
			self:RefreshAll(true)
		end
		DEFAULT_CHAT_FRAME:AddMessage("|cff00ff00OneView:|r scale "..math.floor(v * 100).."%")
		return
	end
	self:ToggleFrame()
end

function OneView:ToggleFrame()
	if not self.frame then self:CreateFrame() end
	if not self.frame then
		DEFAULT_CHAT_FRAME:AddMessage("|cffff6666OneView:|r frame could not be created.")
		return
	end
	if self.frame:IsVisible() then
		self.frame:Hide()
	else
		self.frame:Show()
		self.frame:Raise()
	end
end

function OneView:CreateItemButton(parent, name)
	local btn = CreateFrame("Button", name, parent)
	btn:SetWidth(SLOT_SIZE)
	btn:SetHeight(SLOT_SIZE)
	local bg = btn:CreateTexture(nil, "BACKGROUND")
	bg:SetAllPoints(btn)
	bg:SetTexture(0.05, 0.05, 0.05, 0.9)
	local border = btn:CreateTexture(nil, "BORDER")
	border:SetTexture("Interface\\Buttons\\UI-Quickslot2")
	border:SetWidth(SLOT_SIZE * 64 / 37)
	border:SetHeight(SLOT_SIZE * 64 / 37)
	border:SetPoint("CENTER", btn, "CENTER", 0, 0)
	btn.border = border
	btn.bg = border
	local icon = btn:CreateTexture(name .. "IconTexture", "ARTWORK")
	icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
	icon:SetWidth(SLOT_SIZE - 4)
	icon:SetHeight(SLOT_SIZE - 4)
	icon:SetPoint("CENTER", btn, "CENTER", 0, 0)
	btn.icon = icon
	local count = btn:CreateFontString(name .. "Count", "OVERLAY", "NumberFontNormal")
	count:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", -2, 2)
	btn.count = count
	btn:SetScript("OnEnter", function()
		if not OneView:HasItemId(this.itemId) then
			if GameTooltip then GameTooltip:Hide() end
			return
		end
		GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
		GameTooltip:SetHyperlink(this.itemId)
		GameTooltip:Show()
	end)
	btn:SetScript("OnLeave", function() GameTooltip:Hide() end)
	btn:SetScript("OnClick", function()
		if this.itemId and IsShiftKeyDown() then
			local name, link = GetItemInfo(this.itemId)
			link = link or this.itemId
			if ChatEdit_InsertLink then
				ChatEdit_InsertLink(link)
			elseif ChatFrameEditBox and ChatFrameEditBox.Insert then
				ChatFrameEditBox:Insert(link)
			end
		end
	end)
	return btn
end

function OneView:CreateFrame()
	if self.frame then return end
	local f = CreateFrame("Frame", "OneViewFrame", UIParent)
	f:SetWidth(720)
	f:SetHeight(560)
	f:SetPoint("TOP", UIParent, "TOP", 0, -16)
	f:SetFrameStrata("HIGH")
	f:SetMovable(true)
	f:EnableMouse(true)
	f:SetClampedToScreen(false)
	f:RegisterForDrag("LeftButton")
	f:SetScript("OnDragStart", function()
		if OneView.db and OneView.db.profile and OneView.db.profile.locked then
			if not (IsAltKeyDown and IsAltKeyDown()) then return end
		end
		this:StartMoving()
	end)
	f:SetScript("OnDragStop", function()
		this:StopMovingOrSizing()
		local p, _, rp, x, y = this:GetPoint()
		if OneView.db and OneView.db.profile then
			OneView.db.profile.point = { p, rp, x, y }
		end
	end)
	f:SetBackdrop({
		bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
		edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
		tile = true, tileSize = 32, edgeSize = 32,
		insets = { left = 8, right = 8, top = 8, bottom = 8 },
	})
	local drag = CreateFrame("Button", nil, f)
	drag:SetPoint("TOPLEFT", f, "TOPLEFT", 130, -8)
	drag:SetPoint("TOPRIGHT", f, "TOPRIGHT", -90, -8)
	drag:SetHeight(28)
	drag:RegisterForDrag("LeftButton")
	drag:SetScript("OnDragStart", function()
		if OneView.db and OneView.db.profile and OneView.db.profile.locked then
			if not (IsAltKeyDown and IsAltKeyDown()) then return end
		end
		f:StartMoving()
	end)
	drag:SetScript("OnDragStop", function()
		f:StopMovingOrSizing()
		local p, _, rp, x, y = f:GetPoint()
		if OneView.db and OneView.db.profile then
			OneView.db.profile.point = { p, rp, x, y }
		end
	end)
	f:SetScript("OnShow", function()
		OneView:RefreshAll()
	end)
	tinsert(UISpecialFrames, "OneViewFrame")
	f:Hide()
	self.frame = f
	f.handler = self

	local title = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
	title:SetPoint("TOP", f, "TOP", 0, -14)
	title:SetText("OneView")
	self.titleFS = title

	local close = CreateFrame("Button", nil, f, "UIPanelCloseButton")
	close:SetPoint("TOPRIGHT", f, "TOPRIGHT", -4, -4)

	local menuBtn = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
	menuBtn:SetWidth(60)
	menuBtn:SetHeight(20)
	menuBtn:SetPoint("RIGHT", close, "LEFT", -2, 0)
	menuBtn:SetText("Menu")
	menuBtn:SetFrameLevel((f:GetFrameLevel() or 1) + 8)
	menuBtn:SetScript("OnClick", function()
		if OneView.ShowOptions then OneView:ShowOptions() end
	end)

	local prev = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
	prev:SetWidth(28)
	prev:SetHeight(20)
	prev:SetPoint("TOPLEFT", f, "TOPLEFT", 16, -14)
	prev:SetText("<")
	prev:SetFrameLevel((f:GetFrameLevel() or 1) + 8)
	prev:SetScript("OnClick", function() OneView:CycleChar(-1) end)

	local next = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
	next:SetWidth(28)
	next:SetHeight(20)
	next:SetPoint("LEFT", prev, "RIGHT", 4, 0)
	next:SetText(">")
	next:SetFrameLevel((f:GetFrameLevel() or 1) + 8)
	next:SetScript("OnClick", function() OneView:CycleChar(1) end)

	local charName = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	charName:SetPoint("LEFT", next, "RIGHT", 8, 0)
	charName:Hide()
	self.charNameFS = charName

	-- Equipment column (paperdoll 2-col)
	local eq = CreateFrame("Frame", "OneViewEquip", f)
	eq:SetPoint("TOPLEFT", f, "TOPLEFT", 18, -48)
	eq:SetWidth(80)
	eq:SetHeight(400)
	self.equipFrame = eq
	self.equipBtns = {}
	local i, slot
	for i, slot in ipairs(EQUIP_LEFT) do
		self.equipBtns[slot] = self:CreateItemButton(eq, "OneViewEquip"..slot)
	end
	for i, slot in ipairs(EQUIP_RIGHT) do
		self.equipBtns[slot] = self:CreateItemButton(eq, "OneViewEquip"..slot)
	end

	local eqLabel = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	eqLabel:SetPoint("TOP", eq, "TOP", 0, 14)
	eqLabel:SetText("Equipment")

	-- Bank + bags grids
	self.bankBtns = {}
	self.invBtns = {}
	self.bankLabel = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	self.bankLabel:SetPoint("TOPLEFT", f, "TOPLEFT", 160, -48)
	self.bankLabel:SetText("Bank")

	self.invLabel = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	self.invLabel:SetText("Bags")

	local mf = CreateFrame("Frame", "OneViewMoneyFrame", f)
	mf:SetWidth(180)
	mf:SetHeight(16)
	mf:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -16, 12)
	local function coin(name, left, right)
		local icon = mf:CreateTexture(name, "OVERLAY")
		icon:SetWidth(13)
		icon:SetHeight(13)
		icon:SetTexture("Interface\\MoneyFrame\\UI-MoneyIcons")
		icon:SetTexCoord(left, right, 0, 1)
		return icon
	end
	mf.goldIcon = coin("OneViewGoldIcon", 0, 0.25)
	mf.silverIcon = coin("OneViewSilverIcon", 0.25, 0.5)
	mf.copperIcon = coin("OneViewCopperIcon", 0.5, 0.75)
	mf.goldText = mf:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	mf.silverText = mf:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	mf.copperText = mf:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	self.moneyFrame = mf
end

function OneView:GetChars()
	local list = {}
	if self.storage and self.storage.GetCharList then
		list = self.storage:GetCharList() or {}
	end
	local n = 0
	local i
	for i = 1, 50 do
		if list[i] then n = i end
	end
	list._n = n
	return list
end

function OneView:CycleChar(dir)
	local list = self:GetChars()
	local n = list._n or table.getn(list)
	if n == 0 then
		DEFAULT_CHAT_FRAME:AddMessage("|cffffff00OneView:|r no characters saved yet. Open bags on each alt once.")
		return
	end
	if n == 1 then
		DEFAULT_CHAT_FRAME:AddMessage("|cffffff00OneView:|r only |cff00ff00"..(list[1].charId or "?").."|r is saved. Log another character, open bags (and bank), then the arrows will switch.")
		self.faction = list[1].faction
		self.charId = list[1].charId
		self:RefreshAll()
		return
	end
	self.charIndex = (self.charIndex or 1) + dir
	if self.charIndex < 1 then self.charIndex = n end
	if self.charIndex > n then self.charIndex = 1 end
	local c = list[self.charIndex]
	self.faction = c.faction
	self.charId = c.charId
	self:RefreshAll()
	DEFAULT_CHAT_FRAME:AddMessage("|cff00ff00OneView:|r showing "..self.charId.." ("..self.charIndex.."/"..n..")")
end

function OneView:EnsureGrid(store, parent, count, prefix)
	local i
	for i = 1, count do
		if not store[i] then
			store[i] = self:CreateItemButton(parent, prefix..i)
		end
	end
end

function OneView:BagTypeColor(bag)
	local colors = self.db and self.db.profile and self.db.profile.colors
	if not colors then return end
	local t
	if OneBag and OneBag.db and OneBag.db.profile and OneBag.db.profile.bagTypes then
		t = OneBag.db.profile.bagTypes[bag]
	end
	if (not t or t == "auto") and GetBagName then
		local n = GetBagName(bag)
		if n then
			n = string.lower(n)
			if string.find(n, "quiver") or string.find(n, "ammo") or string.find(n, "pouch") then
				t = "ammo"
			elseif string.find(n, "soul") then
				t = "soul"
			elseif string.find(n, "herb") or string.find(n, "enchant") or string.find(n, "mining") or string.find(n, "engineering") then
				t = "prof"
			end
		end
	end
	if t == "ammo" then return colors.ammo
	elseif t == "soul" then return colors.soul
	elseif t == "prof" then return colors.prof
	end
end

function OneView:PlaceGrid(store, startX, startY, bags)
	local col, row, shown = 0, 0, 0
	local step = self:SlotSize() + self:Pad()
	local bag, slot
	for _, bag in ipairs(bags) do
		local itemId, bagSize = self.storage:BagInfo(self.faction, self.charId, bag)
		bagSize = tonumber(bagSize) or 0
		if bag == -1 and bagSize < 1 then bagSize = 24 end
		if self.db and self.db.profile and self.db.profile.bagBreak and shown > 0 and col ~= 0 then
			col = 0
			row = row + 1
		end
		for slot = 1, bagSize do
			shown = shown + 1
			self:EnsureGrid(store, self.frame, shown, store._prefix)
			local btn = store[shown]
			btn:ClearAllPoints()
			self:SizeButton(btn)
			btn:SetPoint("TOPLEFT", self.frame, "TOPLEFT", startX + col * step, -(startY + row * step))
			btn:Show()
			local code, qty = self.storage:SlotInfo(self.faction, self.charId, bag, slot)
			self:FillButton(btn, code, qty)
			local rarityOn = self.db.profile.colors and self.db.profile.colors.rarity or self.db.profile.colorRarity
			local hasItem = code and code ~= "nil" and code ~= ""
			if not (rarityOn and hasItem) then
				local tint = self:BagTypeColor(bag)
				if tint then
					self:ColorEdges(btn, tint.r or 1, tint.g or 1, tint.b or 1, true)
				end
			end
			col = col + 1
			if col >= self:Cols() then
				col = 0
				row = row + 1
			end
		end
	end
	local i
	for i = shown + 1, table.getn(store) do
		if store[i] then store[i]:Hide() end
	end
	if shown > 0 and col ~= 0 then row = row + 1 end
	return row
end

function OneView:ItemTexture(itemId, savedTex)
	if savedTex then return savedTex end
	if not itemId or itemId == "nil" or itemId == "" then return end
	local _, _, _, _, _, _, _, _, tex = GetItemInfo(itemId)
	if tex then return tex end
	local _, _, id = string.find(tostring(itemId), "(%d+)")
	if id then
		_, _, _, _, _, _, _, _, tex = GetItemInfo(tonumber(id))
	end
	return tex
end

function OneView:FillButton(btn, itemId, qty, savedTex)
	if not self:HasItemId(itemId) then itemId = nil end
	btn.itemId = itemId
	if itemId then
		local tex = self:ItemTexture(itemId, savedTex)
		if self:TexLooksOk(tex) then
			btn.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
			btn.icon:SetVertexColor(1, 1, 1)
			btn.icon:SetTexture(tex)
			btn.icon:Show()
		else
			-- missing icon: show empty silhouette instead of red ?
			local empty = btn.emptyTex or (self.EmptyEquipTex and self:EmptyEquipTex(btn.equipSlot))
			if self:TexLooksOk(empty) then
				btn.icon:SetTexCoord(0, 1, 0, 1)
				btn.icon:SetVertexColor(1, 1, 1)
				btn.icon:SetTexture(empty)
				btn.icon:Show()
			else
				btn.icon:SetTexture(nil)
				btn.icon:Hide()
			end
		end
		if qty and tonumber(qty) and tonumber(qty) > 1 then
			btn.count:SetText(qty)
			btn.count:Show()
		else
			btn.count:SetText("")
			btn.count:Hide()
		end
	else
		local empty = btn.emptyTex or (self.EmptyEquipTex and self:EmptyEquipTex(btn.equipSlot))
		if self:TexLooksOk(empty) then
			btn.icon:SetTexCoord(0, 1, 0, 1)
			btn.icon:SetVertexColor(1, 1, 1)
			btn.icon:SetTexture(empty)
			btn.icon:Show()
		else
			btn.icon:SetTexture(nil)
			btn.icon:Hide()
		end
		btn.count:Hide()
	end
	if btn.bg then
		btn.bg:SetVertexColor(1, 1, 1)
	end
	local rarityOn = self.db and self.db.profile and ((self.db.profile.colors and self.db.profile.colors.rarity) or self.db.profile.colorRarity)
	local r, g, b, show
	if itemId and itemId ~= "nil" and itemId ~= "" and rarityOn then
		local _, _, q = GetItemInfo(itemId)
		if not q then
			local _, _, id = string.find(tostring(itemId), "(%d+)")
			if id then _, _, q = GetItemInfo(tonumber(id)) end
		end
		if q == 2 then r, g, b, show = 0.12, 1, 0, true
		elseif q == 3 then r, g, b, show = 0, 0.44, 0.87, true
		elseif q == 4 then r, g, b, show = 0.64, 0.21, 0.93, true
		elseif q == 5 then r, g, b, show = 1, 0.5, 0, true
		end
	end
	if show then
		self:ColorEdges(btn, r, g, b, true)
	else
		self:ColorEdges(btn, 1, 1, 1, false)
	end
end

function OneView:RefreshAll(skipSave)
	if not self.frame then return end
	self:CacheEmptyEquipArt()
	if not skipSave then
		if self.storage and self.storage.SaveBag then
			local bag
			for bag = 0, 4 do self.storage:SaveBag(bag) end
			self.storage:SaveEquipment()
			self.storage:SaveMoney()
		end
	end

	local list = self:GetChars()
	if (not self.charId) and table.getn(list) > 0 then
		self.faction = list[1].faction
		self.charId = list[1].charId
		self.charIndex = 1
	end
	local i
	for i = 1, table.getn(list) do
		if list[i].charId == self.charId then self.charIndex = i end
	end

	if self.charNameFS then
		self.charNameFS:SetText("")
		self.charNameFS:Hide()
	end
	self.titleFS:SetText("OneView")

	-- Equipment
	local slot
	local fac, me
	if self.storage and self.storage.CharKey then
		fac, me = self.storage:CharKey()
		if not self.charId then
			self.faction = fac
			self.charId = me
		end
	end
	local playerName = UnitName("player") or ""
	local live = false
	if self.charId and playerName ~= "" and string.find(self.charId, playerName, 1, true) then
		live = true
	end
	if me and self.charId == me then live = true end
	self:PlaceEquipment()
	for slot = 0, 19 do
		local btn = self.equipBtns[slot]
		if btn then
			local code, savedTex
			if self.storage.EquipmentInfo then
				code, savedTex = self.storage:EquipmentInfo(self.faction, self.charId, slot)
			end
			if live then
				local link = GetInventoryItemLink and GetInventoryItemLink("player", slot)
				local liveTex = GetInventoryItemTexture and GetInventoryItemTexture("player", slot)
				if not link and not liveTex then
					code = nil
					savedTex = nil
				else
					if link then
						local _, _, c = string.find(link, "(item:%d+:%d+:%d+:%d+)")
						code = c or code
					end
					savedTex = liveTex or savedTex
				end
			end
			btn.equipSlot = slot
			btn.emptyTex = self:EmptyEquipTex(slot)
			self:FillButton(btn, code, 1, savedTex)
		end
	end

	local ss = self:SlotSize()
	local pad = self:Pad()
	local step = ss + pad
	local eqW, eqH = self:PlaceEquipment()
	local left = 18 + eqW + 16

	self.bankBtns._prefix = "OneViewBankItem"
	self.invBtns._prefix = "OneViewInvItem"

	self.bankLabel:ClearAllPoints()
	self.bankLabel:SetPoint("TOPLEFT", self.frame, "TOPLEFT", left, -48)
	local bankRows = self:PlaceGrid(self.bankBtns, left, 70, { -1, 5, 6, 7, 8, 9, 10 })
	local short = self:ShortName(self.charId)
	self.bankLabel:SetText(short.." - Bank")

	local invY = 70 + bankRows * step + 24
	self.invLabel:ClearAllPoints()
	self.invLabel:SetPoint("TOPLEFT", self.frame, "TOPLEFT", left, -invY + 16)
	self.invLabel:SetText(short.." - Bags")
	local invRows = self:PlaceGrid(self.invBtns, left, invY + 4, { 0, 1, 2, 3, 4 })

	local money = 0
	if self.storage and self.storage.GetMoney then
		money = self.storage:GetMoney(self.faction, self.charId) or 0
	end
	local g = math.floor(money / 10000)
	local s = math.floor(math.mod(money, 10000) / 100)
	local c = math.mod(money, 100)
	local mf = self.moneyFrame
	if mf then
		local x = 0
		local function putIcon(icon)
			icon:ClearAllPoints()
			icon:SetPoint("RIGHT", mf, "RIGHT", x, 2)
			icon:Show()
			x = x - 13
		end
		local function putText(fs, value)
			fs:SetText(tostring(value))
			local w = fs:GetStringWidth() or 8
			fs:ClearAllPoints()
			fs:SetPoint("RIGHT", mf, "RIGHT", x - 1, 2)
			fs:Show()
			x = x - w - 1
		end
		putIcon(mf.copperIcon)
		putText(mf.copperText, c)
		x = x - 6
		if g > 0 or s > 0 then
			putIcon(mf.silverIcon)
			putText(mf.silverText, s)
			x = x - 6
		else
			mf.silverIcon:Hide()
			mf.silverText:Hide()
		end
		if g > 0 then
			putIcon(mf.goldIcon)
			putText(mf.goldText, g)
		else
			mf.goldIcon:Hide()
			mf.goldText:Hide()
		end
	end

	local h = invY + 4 + invRows * step + 40
	local eqBottom = 48 + (eqH or 0) + 24
	if eqBottom > h then h = eqBottom end
	if h < 220 then h = 220 end
	self.frame:SetHeight(h)
	self.frame:SetWidth(left + self:Cols() * step + 24)
	self.frame:SetScale(1)

	if not self._fitting and self.db and self.db.profile then
		local screenH = 768
		if GetScreenHeight then screenH = GetScreenHeight() end
		local maxH = screenH * 0.84
		if h > maxH then
			local cur = self.db.profile.scale or 1
			local target = cur * (maxH / h)
			if target < 0.35 then target = 0.35 end
			target = math.floor(target * 20 + 0.5) / 20
			if target < cur - 0.02 then
				self.db.profile.scale = target
				self._fitting = true
				self:RefreshAll(true)
				self._fitting = nil
				self.frame:ClearAllPoints()
				self.frame:SetPoint("TOP", UIParent, "TOP", 0, -16)
				if not self._fitTold then
					self._fitTold = true
					DEFAULT_CHAT_FRAME:AddMessage("|cff00ff00OneView:|r scaled to "..math.floor(target * 100).."% so Menu stays on screen.")
				end
				return
			end
		end
	end

	local screenH = 768
	if GetScreenHeight then screenH = GetScreenHeight() end
	local top = self.frame:GetTop()
	if (not top) or top > (screenH - 4) then
		self.frame:ClearAllPoints()
		self.frame:SetPoint("TOP", UIParent, "TOP", 0, -16)
		self.frame:SetClampedToScreen(false)
	elseif self.db and self.db.profile and self.db.profile.clamped then
		self.frame:SetClampedToScreen(true)
	else
		self.frame:SetClampedToScreen(false)
	end
	local bg = self.db and self.db.profile and ((self.db.profile.colors and self.db.profile.colors.bground) or self.db.profile.bg)
	if bg and self.frame.SetBackdropColor then
		self.frame:SetBackdropColor(bg.r or 0, bg.g or 0, bg.b or 0, bg.a or 0.45)
	end
end

function OneView:AttachViewButton()
	local frame = getglobal("OneBagFrame") or (OneBag and OneBag.frame)
	if not frame then return end
	local viewBtn = getglobal("OneBagFrameViewButton")
	if not viewBtn then
		viewBtn = CreateFrame("Button", "OneBagFrameViewButton", frame, "UIPanelButtonTemplate")
		viewBtn:SetWidth(44)
		viewBtn:SetHeight(18)
		viewBtn:SetText("View")
	end
	viewBtn:SetScript("OnClick", function()
		if OneView and OneView.ToggleFrame then
			OneView:ToggleFrame()
		else
			DEFAULT_CHAT_FRAME:AddMessage("|cffff6666OneView is not loaded.|r")
		end
	end)
	viewBtn:ClearAllPoints()
	viewBtn:SetPoint("TOPLEFT", frame, "TOPLEFT", 8, -5)
	viewBtn:SetParent(frame)
	viewBtn:SetFrameLevel((frame:GetFrameLevel() or 1) + 12)
	local title = getglobal("OneBagFrameName")
	if title then
		title:ClearAllPoints()
		title:SetPoint("LEFT", viewBtn, "RIGHT", 8, 0)
	end
	local bagBtn = getglobal("OneBagFrameBagButton")
	if bagBtn then bagBtn:Hide() end
	viewBtn:RegisterForClicks("LeftButtonUp")
	viewBtn:SetScript("OnClick", function()
		if OneView and OneView.ToggleFrame then OneView:ToggleFrame() end
	end)
	viewBtn:SetScript("OnMouseUp", nil)
	viewBtn:Show()
end

function OneView:OpenColorPicker(colorKey, opacity)
	if not self.db.profile.colors then
		self.db.profile.colors = {
			ammo = { r = 1, g = 1, b = 0 },
			soul = { r = 0.5, g = 0.5, b = 1 },
			prof = { r = 1, g = 0, b = 1 },
			bground = { r = 0, g = 0, b = 0, a = 0.45 },
		}
	end
	colorKey = colorKey or "bground"
	local c = self.db.profile.colors[colorKey]
	if not c then
		c = { r = 0, g = 0, b = 0, a = 0.45 }
		self.db.profile.colors[colorKey] = c
	end
	local sm = self
	if self.optionsFrame then self.optionsFrame:Hide() end
	if self.colorFrame then
		self.colorFrame:Hide()
		self.colorFrame = nil
	end

	local f = CreateFrame("Frame", "OneViewColorFrame", UIParent)
	f:SetWidth(300)
	f:SetHeight(340)
	f:SetFrameStrata("FULLSCREEN_DIALOG")
	f:SetMovable(true)
	f:EnableMouse(true)
	f:SetClampedToScreen(true)
	f:SetBackdrop({
		bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
		edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
		tile = true, tileSize = 32, edgeSize = 32,
		insets = { left = 8, right = 8, top = 8, bottom = 8 }
	})
	f:RegisterForDrag("LeftButton")
	f:SetScript("OnDragStart", function() this:StartMoving() end)
	f:SetScript("OnDragStop", function() this:StopMovingOrSizing() end)
	tinsert(UISpecialFrames, "OneViewColorFrame")

	local title = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	title:SetPoint("TOP", f, "TOP", 0, -14)
	title:SetText("Click a color")

	local preview = f:CreateTexture(nil, "ARTWORK")
	preview:SetWidth(36)
	preview:SetHeight(36)
	preview:SetPoint("TOP", f, "TOP", 0, -36)
	preview:SetTexture("Interface\\ChatFrame\\ChatFrameBackground")
	preview:SetVertexColor(c.r or 1, c.g or 1, c.b or 1)

	local function applyColor(r, g, b)
		preview:SetVertexColor(r, g, b)
		local col = sm.db.profile.colors[colorKey]
		if col then
			col.r, col.g, col.b = r, g, b
		end
		if colorKey == "bground" then
			sm.db.profile.bg = sm.db.profile.bg or {}
			sm.db.profile.bg.r, sm.db.profile.bg.g, sm.db.profile.bg.b = r, g, b
			if sm.frame then
				sm.frame:SetBackdropColor(r, g, b, col.a or 0.45)
			end
		else
			sm:OrganizeFrame()
		end
	end

	local function hsvToRgb(h, s, v)
		local h6 = h * 6
		local hi = math.floor(h6)
		local fpart = h6 - hi
		local p = v * (1 - s)
		local q = v * (1 - fpart * s)
		local t = v * (1 - (1 - fpart) * s)
		if hi == 0 or hi == 6 then return v, t, p
		elseif hi == 1 then return q, v, p
		elseif hi == 2 then return p, v, t
		elseif hi == 3 then return p, q, v
		elseif hi == 4 then return t, p, v
		else return v, p, q end
	end

	local cx, cy = 140, -155
	local rings = 8
	local segments = 36
	for ring = 1, rings do
		local sat = ring / rings
		local radius = 18 + ring * 10
		for i = 0, segments - 1 do
			local angle = (i / segments) * 6.28318530718
			local hue = i / segments
			local r, g, b = hsvToRgb(hue, sat, 1)
			local btn = CreateFrame("Button", nil, f)
			btn:SetWidth(12)
			btn:SetHeight(12)
			btn:SetPoint("TOPLEFT", f, "TOPLEFT", cx + math.cos(angle) * radius - 6, cy + math.sin(angle) * radius - 6)
			local tex = btn:CreateTexture(nil, "ARTWORK")
			tex:SetAllPoints(btn)
			tex:SetTexture("Interface\\ChatFrame\\ChatFrameBackground")
			tex:SetVertexColor(r, g, b)
			local rr, gg, bb = r, g, b
			btn:SetScript("OnClick", function() applyColor(rr, gg, bb) end)
		end
	end

	local neutrals = {
		{1, 1, 1},
		{0.75, 0.75, 0.75},
		{0.5, 0.5, 0.5},
		{0.25, 0.25, 0.25},
		{0.05, 0.05, 0.05},
		{0, 0, 0},
	}
	for i, col in ipairs(neutrals) do
		local btn = CreateFrame("Button", nil, f)
		btn:SetWidth(18)
		btn:SetHeight(18)
		btn:SetFrameLevel(f:GetFrameLevel() + 5)
		btn:SetPoint("TOPLEFT", f, "TOPLEFT", cx - 9, cy - 9 - (i - 3.5) * 18)
		local tex = btn:CreateTexture(nil, "ARTWORK")
		tex:SetAllPoints(btn)
		tex:SetTexture("Interface\\ChatFrame\\ChatFrameBackground")
		tex:SetVertexColor(col[1], col[2], col[3])
		local rr, gg, bb = col[1], col[2], col[3]
		btn:SetScript("OnClick", function() applyColor(rr, gg, bb) end)
	end

	local defaultColors = {
		ammo = {r = 1, g = 1, b = 0},
		soul = {r = 0.5, g = 0.5, b = 1},
		prof = {r = 1, g = 0, b = 1},
		bground = {r = 0, g = 0, b = 0, a = 0.45},
	}

	local blackBtn = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
	blackBtn:SetWidth(70)
	blackBtn:SetHeight(22)
	blackBtn:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 20, 16)
	blackBtn:SetText("Black")
	blackBtn:SetScript("OnClick", function() applyColor(0, 0, 0) end)

	local defBtn = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
	defBtn:SetWidth(90)
	defBtn:SetHeight(22)
	defBtn:SetPoint("BOTTOM", f, "BOTTOM", 0, 16)
	defBtn:SetText("Default")
	defBtn:SetScript("OnClick", function()
		local d = defaultColors[colorKey]
		if d then
			applyColor(d.r, d.g, d.b)
			if colorKey == "bground" and sm.db.profile.colors.bground then
				sm.db.profile.colors.bground.a = d.a or 0.45
			end
		end
	end)

	local ok = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
	ok:SetWidth(70)
	ok:SetHeight(22)
	ok:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -20, 16)
	ok:SetText("Done")
	ok:SetScript("OnClick", function() f:Hide() end)

	f:ClearAllPoints()
	f:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
	f:Show()
	self.colorFrame = f
end

function OneView:ShowOptions()
	local mod = self
	if self.optionsFrame and self.optionsFrame:IsVisible() then
		self.optionsFrame:Hide()
		return
	end
	local prefix = "OneView"
	local frameName = "OneViewOptionsFrame"
	if not self.optionsFrame then
		local f = CreateFrame("Frame", frameName, UIParent)
		f:SetWidth(300)
		f:SetHeight(640)
		f:SetFrameStrata("FULLSCREEN_DIALOG")
		f:SetMovable(true)
		f:EnableMouse(true)
		f:SetClampedToScreen(true)
		f:SetBackdrop({
			bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
			edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
			tile = true, tileSize = 32, edgeSize = 32,
			insets = { left = 8, right = 8, top = 8, bottom = 8 }
		})
		tinsert(UISpecialFrames, frameName)

		local dragBar = CreateFrame("Button", nil, f)
		dragBar:SetPoint("TOPLEFT", f, "TOPLEFT", 8, -8)
		dragBar:SetPoint("TOPRIGHT", f, "TOPRIGHT", -32, -8)
		dragBar:SetHeight(28)
		dragBar:RegisterForDrag("LeftButton")
		dragBar:SetScript("OnDragStart", function() f:StartMoving() end)
		dragBar:SetScript("OnDragStop", function() f:StopMovingOrSizing() end)

		local title = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
		title:SetPoint("TOP", f, "TOP", 0, -14)
		title:SetText("OneView Options")

		local close = CreateFrame("Button", nil, f, "UIPanelCloseButton")
		close:SetPoint("TOPRIGHT", f, "TOPRIGHT", -4, -4)

		local y = -40
		local menuScaleLabel = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		menuScaleLabel:SetPoint("TOPLEFT", f, "TOPLEFT", 25, y)
		menuScaleLabel:SetText("Menu scale: "..floor(((self.db.profile.optionsScale or 0.85) * 100)).."%")
		y = y - 16
		local menuScaleSlider = CreateFrame("Slider", prefix.."MenuScaleSlider", f, "OptionsSliderTemplate")
		menuScaleSlider:SetPoint("TOPLEFT", f, "TOPLEFT", 25, y)
		menuScaleSlider:SetWidth(250)
		menuScaleSlider:SetMinMaxValues(60, 100)
		menuScaleSlider:SetValueStep(5)
		menuScaleSlider:SetValue((mod.db.profile.optionsScale or 0.85) * 100)
		if getglobal(prefix.."MenuScaleSliderLow") then getglobal(prefix.."MenuScaleSliderLow"):SetText("60%") end
		if getglobal(prefix.."MenuScaleSliderHigh") then getglobal(prefix.."MenuScaleSliderHigh"):SetText("100%") end
		if getglobal(prefix.."MenuScaleSliderText") then getglobal(prefix.."MenuScaleSliderText"):SetText("") end
		menuScaleSlider:SetScript("OnValueChanged", function()
			if mod._ignoreSliders then return end
			local v = floor(this:GetValue() + 0.5)
			mod.db.profile.optionsScale = v / 100
			menuScaleLabel:SetText("Menu scale: "..v.."%")
		end)
		local function applyMenuScale()
			f:SetScale(mod.db.profile.optionsScale or 0.85)
		end
		menuScaleSlider:SetScript("OnMouseUp", applyMenuScale)
		menuScaleSlider:SetScript("OnLeave", applyMenuScale)
		y = y - 36
		f.menuScaleSlider = menuScaleSlider
		f.menuScaleLabel = menuScaleLabel

		local function tip(widget, titleText, body)
			widget:SetScript("OnEnter", function()
				GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
				GameTooltip:SetText(titleText, 1, 1, 1)
				if body then GameTooltip:AddLine(body, 0.8, 0.8, 0.8, 1) end
				GameTooltip:Show()
			end)
			widget:SetScript("OnLeave", function() GameTooltip:Hide() end)
		end

		local function addCheck(label, desc, getFn, setFn)
			local cb = CreateFrame("CheckButton", nil, f, "UICheckButtonTemplate")
			cb:SetPoint("TOPLEFT", f, "TOPLEFT", 20, y)
			cb:SetWidth(24)
			cb:SetHeight(24)
			local text = cb:CreateFontString(nil, "OVERLAY", "GameFontNormal")
			text:SetPoint("LEFT", cb, "RIGHT", 4, 0)
			text:SetText(label)
			cb:SetScript("OnShow", function() this:SetChecked(getFn() and 1 or 0) end)
			cb:SetScript("OnClick", function() setFn(this:GetChecked() and true or false) end)
			tip(cb, label, desc)
			y = y - 28
			return cb
		end

		local function addButton(label, desc, onClick)
			local btn = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
			btn:SetWidth(250)
			btn:SetHeight(22)
			btn:SetPoint("TOPLEFT", f, "TOPLEFT", 25, y)
			btn:SetText(label)
			btn:SetScript("OnClick", onClick)
			tip(btn, label, desc)
			y = y - 28
			return btn
		end

		addCheck("Lock frame", "Prevents dragging. Hold Alt and drag to move even while locked.",
			function() return self.db.profile.locked end,
			function(v) self.db.profile.locked = v end)

		addCheck("Clamp to screen", "Keeps the window from being dragged off screen.",
			function()
				if self.db.profile.clamped == nil then return true end
				return self.db.profile.clamped
			end,
			function(v)
				self.db.profile.clamped = v
				if self.frame then self.frame:SetClampedToScreen(v) end
			end)

		addCheck("Bag break (new row per bag)", "Starts a new row at the beginning of each bag.",
			function() return self.db.profile.bagBreak end,
			function(v)
				self.db.profile.bagBreak = v
				self:OrganizeFrame()
			end)

		addCheck("Color by rarity", "Tint slots based on item quality (green/blue/purple borders).",
			function()
				if self.db.profile.colors and self.db.profile.colors.rarity then return true end
				return self.db.profile.colorRarity
			end,
			function(v)
				self.db.profile.colors = self.db.profile.colors or {}
				self.db.profile.colors.rarity = v
				self.db.profile.colorRarity = v
				self:OrganizeFrame()
			end)

		y = y - 4
		addButton("Ammo bag color...", "Highlight color for ammo / quiver slots.", function()
			self:OpenColorPicker("ammo")
		end)
		addButton("Soul bag color...", "Highlight color for soul bag slots.", function()
			self:OpenColorPicker("soul")
		end)
		addButton("Profession bag color...", "Highlight color for profession bag slots.", function()
			self:OpenColorPicker("prof")
		end)
		addButton("Background color...", "Window background color.", function()
			self:OpenColorPicker("bground", true)
		end)

		y = y - 10
		local colsLabel = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		colsLabel:SetPoint("TOPLEFT", f, "TOPLEFT", 25, y)
		colsLabel:SetText("Columns: "..(self.db.profile.cols or self.db.profile.columns or 10))
		y = y - 18
		local colsSlider = CreateFrame("Slider", prefix.."ColsSlider", f, "OptionsSliderTemplate")
		colsSlider:SetPoint("TOPLEFT", f, "TOPLEFT", 25, y)
		colsSlider:SetWidth(250)
		colsSlider:SetMinMaxValues(5, 20)
		colsSlider:SetValueStep(1)
		colsSlider:SetValue(self.db.profile.cols or self.db.profile.columns or 10)
		if getglobal(prefix.."ColsSliderLow") then getglobal(prefix.."ColsSliderLow"):SetText("5") end
		if getglobal(prefix.."ColsSliderHigh") then getglobal(prefix.."ColsSliderHigh"):SetText("20") end
		if getglobal(prefix.."ColsSliderText") then getglobal(prefix.."ColsSliderText"):SetText("") end
		colsSlider:SetScript("OnValueChanged", function()
			if self._ignoreSliders then return end
			local v = floor(this:GetValue() + 0.5)
			self.db.profile.cols = v
			self.db.profile.columns = v
			colsLabel:SetText("Columns: "..v)
			self:OrganizeFrame()
		end)
		tip(colsSlider, "Columns", "How many item slots per row.")
		y = y - 40

		local scaleLabel = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		scaleLabel:SetPoint("TOPLEFT", f, "TOPLEFT", 25, y)
		scaleLabel:SetText("Scale: "..floor((self.db.profile.scale or 1) * 100).."%")
		y = y - 18
		local scaleSlider = CreateFrame("Slider", prefix.."ScaleSlider", f, "OptionsSliderTemplate")
		scaleSlider:SetPoint("TOPLEFT", f, "TOPLEFT", 25, y)
		scaleSlider:SetWidth(250)
		scaleSlider:SetMinMaxValues(35, 150)
		scaleSlider:SetValueStep(5)
		scaleSlider:SetValue((self.db.profile.scale or 1) * 100)
		if getglobal(prefix.."ScaleSliderLow") then getglobal(prefix.."ScaleSliderLow"):SetText("35%") end
		if getglobal(prefix.."ScaleSliderHigh") then getglobal(prefix.."ScaleSliderHigh"):SetText("150%") end
		if getglobal(prefix.."ScaleSliderText") then getglobal(prefix.."ScaleSliderText"):SetText("") end
		scaleSlider:SetScript("OnValueChanged", function()
			if self._ignoreSliders then return end
			local v = floor(this:GetValue() + 0.5)
			scaleLabel:SetText("Scale: "..v.."%")
			self:ApplyScale(v / 100)
		end)
		tip(scaleSlider, "Scale", "Overall size of the window. Icons and padding grow together.")
		y = y - 40

		local padLabel = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		padLabel:SetPoint("TOPLEFT", f, "TOPLEFT", 25, y)
		padLabel:SetText("Padding: "..(self.db.profile.padding or 2))
		y = y - 18
		local padSlider = CreateFrame("Slider", prefix.."PadSlider", f, "OptionsSliderTemplate")
		padSlider:SetPoint("TOPLEFT", f, "TOPLEFT", 25, y)
		padSlider:SetWidth(250)
		padSlider:SetMinMaxValues(0, 12)
		padSlider:SetValueStep(1)
		padSlider:SetValue(self.db.profile.padding or 2)
		if getglobal(prefix.."PadSliderLow") then getglobal(prefix.."PadSliderLow"):SetText("0") end
		if getglobal(prefix.."PadSliderHigh") then getglobal(prefix.."PadSliderHigh"):SetText("12") end
		if getglobal(prefix.."PadSliderText") then getglobal(prefix.."PadSliderText"):SetText("") end
		padSlider:SetScript("OnValueChanged", function()
			if self._ignoreSliders then return end
			local v = floor(this:GetValue() + 0.5)
			padLabel:SetText("Padding: "..v)
			self:ApplyPadding(v)
		end)
		tip(padSlider, "Padding", "Space between item slots. 0 = tight, higher = more gap.")
		y = y - 40

		local need = (-y) + 24
		if need > f:GetHeight() then
			f:SetHeight(need)
		end

		f.colsSlider = colsSlider
		f.scaleSlider = scaleSlider
		f.padSlider = padSlider
		f.colsLabel = colsLabel
		f.scaleLabel = scaleLabel
		f.padLabel = padLabel
		mod.optionsFrame = f
	end

	mod.optionsFrame:Hide()
	mod.optionsFrame:Show()
	mod.optionsFrame:Raise()
	mod.optionsFrame:SetFrameStrata("FULLSCREEN_DIALOG")
	mod.optionsFrame:ClearAllPoints()
	mod.optionsFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
	mod.optionsFrame:SetScale(mod.db.profile.optionsScale or 0.85)
	mod._ignoreSliders = true
	if mod.optionsFrame.menuScaleSlider then
		local ms = (mod.db.profile.optionsScale or 0.85) * 100
		mod.optionsFrame.menuScaleSlider:SetValue(ms)
		if mod.optionsFrame.menuScaleLabel then
			mod.optionsFrame.menuScaleLabel:SetText("Menu scale: "..floor(ms).."%")
		end
	end
	if self.optionsFrame.colsSlider then
		local c = self.db.profile.cols or self.db.profile.columns or 10
		self.optionsFrame.colsSlider:SetValue(c)
		if self.optionsFrame.colsLabel then
			self.optionsFrame.colsLabel:SetText("Columns: "..c)
		end
	end
	if self.optionsFrame.scaleSlider then
		local s = (self.db.profile.scale or 1) * 100
		self.optionsFrame.scaleSlider:SetValue(s)
		if self.optionsFrame.scaleLabel then
			self.optionsFrame.scaleLabel:SetText("Scale: "..floor(s).."%")
		end
	end
	if self.optionsFrame.padSlider then
		local p = self.db.profile.padding or 2
		self.optionsFrame.padSlider:SetValue(p)
		if self.optionsFrame.padLabel then
			self.optionsFrame.padLabel:SetText("Padding: "..p)
		end
	end
	self._ignoreSliders = false
end
