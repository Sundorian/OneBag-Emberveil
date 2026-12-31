--$Id: OneBag.lua 8277 2006-08-17 14:11:43Z kaelten $
OneBag = OneCore:NewModule("OneBag", "AceEvent-2.0", "AceHook-2.0", "AceDebug-2.0", "AceConsole-2.0", "AceDB-2.0")

local L = AceLibrary("AceLocale-2.0"):new("OneBag")

function OneBag:OnInitialize()
    local baseArgs = OneCore:GetFreshOptionsTable(self)

    local customArgs = {
        ["0"] = {
            name = L"Backpack", type = 'toggle', order = 5,
            desc = L"Turns display of your backpack on and off.",
            get = function() return self.db.profile.show[0] end,
            set = function(v) 
                self.db.profile.show[0] = v 
                self:OrganizeFrame(true)
            end,
        },
        ["1"] = {
            name = L"First Bag", type = 'toggle', order = 6,
            desc = L"Turns display of your first bag on and off.",
            get = function() return self.db.profile.show[1] end,
            set = function(v) 
                self.db.profile.show[1] = v 
                self:OrganizeFrame(true)
            end,
        },
        ["2"] = {
            name = L"Second Bag", type = 'toggle', order = 7,
            desc = L"Turns display of your second bag on and off.",
            get = function() return self.db.profile.show[2] end,
            set = function(v) 
                self.db.profile.show[2] = v 
                self:OrganizeFrame(true)
            end,
        },
        ["3"] = {
            name = L"Third Bag", type = 'toggle', order = 8,
            desc = L"Turns display of your third bag on and off.",
            get = function() return self.db.profile.show[3] end,
            set = function(v) 
                self.db.profile.show[3] = v 
                self:OrganizeFrame(true)
            end,
        },
        ["4"] = {
            name = L"Fourth Bag", type = 'toggle', order = 9,
            desc = L"Turns display of your fourth bag on and off.",
            get = function() return self.db.profile.show[4] end,
            set = function(v) 
                self.db.profile.show[4] = v 
                self:OrganizeFrame(true)
            end,
        },
    }
    
    OneCore:CopyTable(customArgs, baseArgs.args.show.args)
	
    OneCore:LoadOptionalCommands(baseArgs, self)
       
	self:RegisterDB("OneBagDB")
	self:RegisterDefaults('profile', OneCore.defaults)
	self:RegisterChatCommand({"/ob", "/OneBag"}, baseArgs, string.upper(self.title))
	
	--self:SetDebugging(true)
	-- Keyring: KEYRING_CONTAINER is -2 on TBC-style clients; Emberveil may define it
	local kr = KEYRING_CONTAINER or -2
	self.keyringBag = kr
	self.fBags			= {0, 1, 2, 3, 4, kr}
    self.rBags          = {kr, 4, 3, 2, 1, 0}
	
	self.frame = nil
	self._baseArgs = baseArgs
end


local function OneBag_KeyringId()
	if OneBag and OneBag.keyringBag then return OneBag.keyringBag end
	return KEYRING_CONTAINER or -2
end

local function OneBag_BagInv(bag)
	if not bag or bag == 0 then return nil end
	if ContainerIDToInventoryID then
		local inv = ContainerIDToInventoryID(bag)
		if inv then return inv end
	end
	return 19 + bag
end

local function OneBag_IsBagTypeName(s)
	if type(s) ~= "string" then return false end
	s = string.lower(s)
	if string.find(s, "container") or string.find(s, "bag") then return true end
	if string.find(s, "quiver") or string.find(s, "pouch") or string.find(s, "ammo") then return true end
	if string.find(s, "invtype_bag") then return true end
	return false
end

local function OneBag_CursorIsBag()
	if OneCore and OneCore._holdingPlayerBag then return true end
	local link = OneCore and OneCore._heldLink
	if (not link or link == "") and OneCore and OneCore._heldBag and OneCore._heldSlot and GetContainerItemLink then
		link = GetContainerItemLink(OneCore._heldBag, OneCore._heldSlot)
	end
	if not link or link == "" then return false end
	local function scan(a, b, c, d, e, f, g, h, i, j)
		local t = {a, b, c, d, e, f, g, h, i, j}
		local n = 1
		while n <= 10 do
			if OneBag_IsBagTypeName(t[n]) then return true end
			n = n + 1
		end
		return false
	end
	if scan(GetItemInfo(link)) then return true end
	local _, _, id = string.find(tostring(link), "item:(%d+)")
	if id and scan(GetItemInfo(tonumber(id))) then return true end
	return false
end

local function OneBag_BagFilled(bag)
	if not bag or bag == 0 then return true end
	local n = GetContainerNumSlots and GetContainerNumSlots(bag) or 0
	if n and n > 0 then return true end
	local inv = OneBag_BagInv(bag)
	if inv and GetInventoryItemLink then
		local link = GetInventoryItemLink("player", inv)
		if link and link ~= "" then return true end
	end
	return false
end

local function OneBag_ClearHeld()
	if OneCore then
		OneCore._holdingPlayerBag = nil
		OneCore._holdingPlayerBagBag = nil
		OneCore._heldLink = nil
		OneCore._heldBag = nil
		OneCore._heldSlot = nil
		OneCore._draggingItem = nil
		OneCore._holdingPlayerBagItems = nil
	end
end

local function OneBag_UseHeldBag()
	if not OneCore then return end
	local srcBag, srcSlot = OneCore._heldBag, OneCore._heldSlot
	if srcBag == nil or srcSlot == nil then return end
	if CursorHasItem() and PickupContainerItem then
		PickupContainerItem(srcBag, srcSlot)
	end
	if UseContainerItem then
		UseContainerItem(srcBag, srcSlot)
	end
end

local function OneBag_SwapBagTo(target)
	if not target or target == 0 then return end
	if OneBag_BagFilled(target) then return end
	local i = 1
	while i <= 4 do
		if i ~= target and OneBag_BagFilled(i) then
			local a = OneBag_BagInv(i)
			local b = OneBag_BagInv(target)
			if a and b and PickupInventoryItem then
				PickupInventoryItem(a)
				PickupInventoryItem(b)
				if CursorHasItem() then PickupInventoryItem(a) end
			end
			return
		end
		i = i + 1
	end
end

local function OneBag_DropOnBagButton(btn)
	local bag = btn and btn:GetID()
	if bag == nil then return end
	local hasCursor = CursorHasItem and CursorHasItem()
	local hasHeld = OneCore and OneCore._heldBag ~= nil and OneCore._heldSlot ~= nil
	if not hasCursor and not hasHeld and not (OneCore and OneCore._holdingPlayerBag) then
		return
	end
	if OneBag and OneBag._dropAt and GetTime and (GetTime() - OneBag._dropAt) < 0.35 then
		return
	end
	if bag == 0 then
		if hasCursor and PutItemInBackpack then PutItemInBackpack() end
		if not CursorHasItem() then
			OneBag_ClearHeld()
			if OneBag then OneBag._dropAt = GetTime and GetTime() or 0 end
		end
		return
	end
	local inv = OneBag_BagInv(bag)
	local already = OneBag_BagFilled(bag)
	if hasCursor then
		if (not already) or OneBag_CursorIsBag() or (OneCore and OneCore._holdingPlayerBag) then
			if inv and PickupInventoryItem then PickupInventoryItem(inv) end
		end
		if CursorHasItem() and inv and PutItemInBag then PutItemInBag(inv) end
		if CursorHasItem() and PutItemInBag then PutItemInBag(19 + bag) end
		if CursorHasItem() and PutItemInBag then PutItemInBag(bag) end
	end
	if OneBag_BagFilled(bag) and not CursorHasItem() then
		if OneBag then OneBag._dropAt = GetTime and GetTime() or 0 end
		OneBag_ClearHeld()
		return
	end
	-- Same path as right-click, which already works on Emberveil.
	-- Never UseContainerItem unless this looks like a bag (would drink potions).
	if not (OneBag_CursorIsBag() or (OneCore and OneCore._holdingPlayerBag)) then
		local srcBag, srcSlot = OneCore and OneCore._heldBag, OneCore and OneCore._heldSlot
		local tex = srcBag and GetContainerItemInfo and GetContainerItemInfo(srcBag, srcSlot)
		if type(tex) ~= "string" then
			OneBag_ClearHeld()
			return
		end
		local s = string.lower(tex)
		if not (string.find(s, "bag") or string.find(s, "pouch") or string.find(s, "quiver") or string.find(s, "ammo")) then
			OneBag_ClearHeld()
			return
		end
	end
	local was = {}
	local i = 1
	while i <= 4 do
		was[i] = OneBag_BagFilled(i)
		i = i + 1
	end
	OneBag_UseHeldBag()
	if OneBag then OneBag._dropAt = GetTime and GetTime() or 0 end
	local f = OneBag._swapFrame
	if not f then
		f = CreateFrame("Frame")
		OneBag._swapFrame = f
	end
	f.t = 0
	f.target = bag
	f.was = was
	f:SetScript("OnUpdate", function()
		this.t = (this.t or 0) + (arg1 or 0.05)
		if this.t < 0.2 then return end
		this:SetScript("OnUpdate", nil)
		local target = this.target
		if not OneBag_BagFilled(target) then
			local j = 1
			while j <= 4 do
				if (not this.was[j]) and OneBag_BagFilled(j) and j ~= target then
					local a = OneBag_BagInv(j)
					local b = OneBag_BagInv(target)
					if a and b and PickupInventoryItem then
						PickupInventoryItem(a)
						PickupInventoryItem(b)
						if CursorHasItem() then PickupInventoryItem(a) end
					end
					break
				end
				j = j + 1
			end
		end
		OneBag_ClearHeld()
	end)
end

function OneBag_CountBagItems(bag)
	local n = GetContainerNumSlots and GetContainerNumSlots(bag) or 0
	local c = 0
	local s = 1
	while s <= n do
		local link = GetContainerItemLink and GetContainerItemLink(bag, s)
		if link and link ~= "" then c = c + 1 end
		s = s + 1
	end
	return c, n
end

function OneBag_SlotLooksEmpty(bag, slot)
	-- Emberveil paints empty extra-bag squares with a dummy texture.
	-- A slot is empty when it has no item link.
	local link = GetContainerItemLink and GetContainerItemLink(bag, slot)
	if type(link) == "string" and link ~= "" then return false end
	return true
end

function OneBag_SrcStillEquipped(src)
	if not src then return false end
	local n = GetContainerNumSlots and GetContainerNumSlots(src) or 0
	return n > 0
end

function OneBag_FindEmptySlotIn(bag, skipSlot)
	local n = GetContainerNumSlots and GetContainerNumSlots(bag) or 0
	local s = 1
	while s <= n do
		if s ~= skipSlot and OneBag_SlotLooksEmpty(bag, s) then return s end
		s = s + 1
	end
	return nil
end

function OneBag_FindOccupiedSlotIn(bag)
	local n = GetContainerNumSlots and GetContainerNumSlots(bag) or 0
	local s = 1
	while s <= n do
		if not OneBag_SlotLooksEmpty(bag, s) then return s end
		s = s + 1
	end
	return nil
end

function OneBag_ItemSlotUnderCursor()
	if not (OneBag and OneBag.frame and OneBag.frame.bags and MouseIsOver) then return end
	local bag = 0
	while bag <= 4 do
		local bf = OneBag.frame.bags[bag]
		if bf then
			local n = bf.size or (GetContainerNumSlots and GetContainerNumSlots(bag)) or 0
			local s = 1
			while s <= n do
				local btn = bf[s]
				if btn and btn.IsVisible and btn:IsVisible() and MouseIsOver(btn) then
					return bag, s
				end
				s = s + 1
			end
		end
		bag = bag + 1
	end
end

function OneBag_RepickSrcBag(src)
	if not src then return end
	local inv = OneBag_BagInv(src)
	if not inv then return end
	if PickupBagFromSlot then PickupBagFromSlot(inv) end
	if not CursorHasItem() and PickupInventoryItem then PickupInventoryItem(inv) end
end

-- Emberveil takes bags in the backpack. Extra bags often reject a bag still
-- on the equipment cursor. Park in backpack, then move into an extra bag
-- as a normal item if that's where the user dropped.
function OneBag_PlaceHeldBagInInventory()
	if not CursorHasItem() then return false end
	local src = OneCore and OneCore._holdingPlayerBagBag
	local preferBag, preferSlot = OneCore and OneCore._dropBag, OneCore and OneCore._dropSlot
	if not preferBag then
		preferBag, preferSlot = OneBag_ItemSlotUnderCursor()
	end
	if OneCore then OneCore._dropBag, OneCore._dropSlot = nil, nil end
	if preferBag and src and preferBag == src then
		preferBag, preferSlot = nil, nil
	end

	local function landed()
		if CursorHasItem() then return false end
		if OneBag_SrcStillEquipped(src) then
			OneBag_RepickSrcBag(src)
			return false
		end
		return true
	end

	local function trySlot(bag, slot)
		if bag == nil or slot == nil then return false end
		if src and bag == src then return false end
		if PickupContainerItem then PickupContainerItem(bag, slot) end
		return landed()
	end

	local function moveBagFromBackpackTo(destBag, destSlot, fromSlot)
		if not (destBag and destBag >= 1 and destBag <= 4) then return end
		if PickupContainerItem then PickupContainerItem(0, fromSlot) end
		local dest = destSlot
		if (not dest) or (not OneBag_SlotLooksEmpty(destBag, dest)) then
			dest = OneBag_FindEmptySlotIn(destBag)
		end
		if dest and PickupContainerItem then PickupContainerItem(destBag, dest) end
		if CursorHasItem() and PickupContainerItem then PickupContainerItem(0, fromSlot) end
	end

	-- Drop on the square they actually aimed at first — extra bags included.
	if preferBag and preferSlot then
		if trySlot(preferBag, preferSlot) then OneBag_ClearHeld() return true end
		if preferBag >= 1 and preferBag <= 4 then
			local sl = OneBag_FindEmptySlotIn(preferBag, preferSlot)
			if sl and trySlot(preferBag, sl) then OneBag_ClearHeld() return true end
			local emptyBp = OneBag_FindEmptySlotIn(0)
			if emptyBp and trySlot(0, emptyBp) then
				moveBagFromBackpackTo(preferBag, preferSlot, emptyBp)
				OneBag_ClearHeld()
				return true
			end
			if PutItemInBackpack and src ~= 0 then
				PutItemInBackpack()
				if landed() then
					local parked = OneBag_FindOccupiedSlotIn(0)
					if parked then moveBagFromBackpackTo(preferBag, preferSlot, parked) end
					OneBag_ClearHeld()
					return true
				end
			end
		end
	end

	local emptyBp = OneBag_FindEmptySlotIn(0)
	if emptyBp and trySlot(0, emptyBp) then OneBag_ClearHeld() return true end
	if PutItemInBackpack and src ~= 0 then
		PutItemInBackpack()
		if landed() then OneBag_ClearHeld() return true end
	end

	local swapSlot = OneBag_FindOccupiedSlotIn(0)
	if swapSlot and CursorHasItem() then
		if PickupContainerItem then PickupContainerItem(0, swapSlot) end
		if CursorHasItem() then
			local parkBag, parkSlot = preferBag, preferSlot
			if not parkBag or parkBag == 0 or (src and parkBag == src) or not OneBag_SlotLooksEmpty(parkBag, parkSlot) then
				parkBag, parkSlot = nil, nil
				local i = 1
				while i <= 4 do
					if not src or i ~= src then
						local sl = OneBag_FindEmptySlotIn(i)
						if sl then parkBag, parkSlot = i, sl break end
					end
					i = i + 1
				end
			end
			if parkBag and parkSlot and PickupContainerItem then
				PickupContainerItem(parkBag, parkSlot)
			end
		end
		if not CursorHasItem() and not OneBag_SrcStillEquipped(src) then
			moveBagFromBackpackTo(preferBag, preferSlot, swapSlot)
			OneBag_ClearHeld()
			return true
		end
	end

	if preferBag and preferBag >= 1 and preferSlot then
		if trySlot(preferBag, preferSlot) then OneBag_ClearHeld() return true end
	end
	local i = 1
	while i <= 4 do
		if not src or i ~= src then
			local sl = OneBag_FindEmptySlotIn(i)
			if sl and trySlot(i, sl) then OneBag_ClearHeld() return true end
		end
		i = i + 1
	end
	return false
end

function OneBag_BagButtonFromFocus()
	local f = GetMouseFocus and GetMouseFocus()
	if f and f.GetID and f.GetName then
		local n = f:GetName() or ""
		if string.find(n, "OneBagBagBarBtn") then return f end
	end
	return nil
end

function OneBag_DropIfOverBagBar()
	local src = OneCore and OneCore._holdingPlayerBagBag
	local f = OneBag_BagButtonFromFocus()
	if f then
		local id = f:GetID()
		if not src or id ~= src then
			OneBag_DropOnBagButton(f)
			return true
		end
	end
	local i = 0
	while i <= 4 do
		if not src or i ~= src then
			local b = getglobal("OneBagBagBarBtn"..i)
			if b and MouseIsOver and MouseIsOver(b) then
				OneBag_DropOnBagButton(b)
				return true
			end
		end
		i = i + 1
	end
	return false
end

function OneBag_SchedulePlaceInInventory()
	if not OneBag then return end
	local f = OneBag._placeFrame
	if not f then
		f = CreateFrame("Frame")
		OneBag._placeFrame = f
	end
	f.t = 0
	f:SetScript("OnUpdate", function()
		this.t = (this.t or 0) + (arg1 or 0.03)
		if this.t < 0.08 then return end
		this:SetScript("OnUpdate", nil)
		if not (OneCore and OneCore._holdingPlayerBag and CursorHasItem and CursorHasItem()) then
			return
		end
		if not OneCore._dropBag then
			local mb, ms = OneBag_ItemSlotUnderCursor()
			if mb then OneCore._dropBag, OneCore._dropSlot = mb, ms end
		end
		if OneBag_DropIfOverBagBar and OneBag_DropIfOverBagBar() then return end
		if OneBag_PlaceHeldBagInInventory then
			OneBag_PlaceHeldBagInInventory()
		end
	end)
end

local function OneBag_PickupBagButton(btn)
	local bag = btn and btn:GetID()
	if not bag or bag == 0 then return end
	if CursorHasItem() then
		OneBag_DropOnBagButton(btn)
		return
	end
	if OneCore and OneCore._holdingPlayerBag and OneCore._holdingPlayerBagBag == bag then
		return
	end
	local inv = OneBag_BagInv(bag)
	if not inv then return end
	local items = 0
	if OneBag_CountBagItems then
		items = OneBag_CountBagItems(bag)
	end
	if OneCore then
		OneCore._holdingPlayerBag = true
		OneCore._holdingPlayerBagBag = bag
		OneCore._holdingPlayerBagItems = items
	end
	if PickupBagFromSlot then PickupBagFromSlot(inv) end
	if not CursorHasItem() and PickupInventoryItem then PickupInventoryItem(inv) end
	if not CursorHasItem() and OneCore then
		OneCore._holdingPlayerBag = nil
		OneCore._holdingPlayerBagBag = nil
	end
end

local function OneBag_ToggleBagShown(bag)
	if not (OneBag and OneBag.db and OneBag.db.profile and OneBag.db.profile.show) then return end
	if bag == nil then return end
	local cur = OneBag.db.profile.show[bag]
	if cur == nil then cur = true end
	OneBag.db.profile.show[bag] = not cur
	OneBag:OrganizeFrame(true)
	if OneBag.UpdateBag then OneBag:UpdateBag(bag) end
	if OneBag.RefreshAllBags then OneBag:RefreshAllBags() end
end

function OneBag_WireBagBarButton(b)
	if not b then return end
	b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	b:RegisterForDrag("LeftButton")
	b:SetScript("OnClick", nil)
	b:SetScript("OnMouseDown", function()
		this._sx, this._sy = GetCursorPosition()
		this._dragging = nil
		this._down = 1
		local holding = CursorHasItem() or (OneCore and OneCore._heldBag ~= nil)
		if holding then
			this._placed = 1
		else
			this._placed = nil
		end
	end)
	b:SetScript("OnDragStart", function()
		if this._placed or this._dragging then return end
		this._dragging = 1
		OneBag_PickupBagButton(this)
	end)
	b:SetScript("OnDragStop", function()
		if OneCore and OneCore._holdingPlayerBag then
			if OneBag_DropIfOverBagBar and OneBag_DropIfOverBagBar() then return end
			if OneBag_SchedulePlaceInInventory then OneBag_SchedulePlaceInInventory() end
		end
	end)
	b:SetScript("OnMouseUp", function()
		this._down = nil
		if this._dragging or (OneCore and OneCore._holdingPlayerBag) then
			this._dragging = nil
			this._placed = nil
			if OneBag_DropIfOverBagBar and OneBag_DropIfOverBagBar() then return end
			if OneCore and OneCore._holdingPlayerBag then
				if OneBag_SchedulePlaceInInventory then OneBag_SchedulePlaceInInventory() end
			end
			return
		end
		if this._placed or CursorHasItem() then
			OneBag_DropOnBagButton(this)
			this._placed = nil
			return
		end
		OneBag_ToggleBagShown(this:GetID())
	end)
	b:SetScript("OnReceiveDrag", function()
		OneBag_DropOnBagButton(this)
	end)
	b:SetScript("OnEnter", function()
		local bag = this:GetID()
		if OneBag and OneBag.HighlightBagSlots then
			OneBag:HighlightBagSlots(bag)
		end
		GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
		if bag == 0 then
			GameTooltip:SetText(BACKPACK_TOOLTIP or "Backpack")
		else
			local inv = OneBag_BagInv(bag)
			if not inv or not GameTooltip:SetInventoryItem("player", inv) then
				GameTooltip:SetText("Bag "..bag)
			end
		end
		GameTooltip:AddLine("Click to show/hide this bag", 0.7, 0.7, 0.7)
		if bag ~= 0 then
			GameTooltip:AddLine("Drag a bag here to equip it", 0.7, 0.7, 0.7)
			GameTooltip:AddLine("Drag this bag onto your bags to unequip", 0.7, 0.7, 0.7)
		end
		GameTooltip:Show()
	end)
	b:SetScript("OnLeave", function()
		if OneBag and OneBag.UnhighlightBagSlots then
			OneBag:UnhighlightBagSlots(this:GetID())
		end
		GameTooltip:Hide()
	end)
	b:SetScript("OnUpdate", function()
		if this._down and not this._dragging and not this._placed then
			local x, y = GetCursorPosition()
			local dx = (x or 0) - (this._sx or 0)
			local dy = (y or 0) - (this._sy or 0)
			if (dx * dx + dy * dy) > 64 then
				this._dragging = 1
				OneBag_PickupBagButton(this)
			end
		end
		local bag = this:GetID()
		local tex
		if bag == 0 then
			tex = "Interface\\Buttons\\Button-Backpack-Up"
		elseif ContainerIDToInventoryID then
			tex = GetInventoryItemTexture("player", ContainerIDToInventoryID(bag))
		end
		if this.icon then
			this.icon:SetTexture(tex or "Interface\\PaperDoll\\UI-PaperDoll-Slot-Bag")
			local dim = 1
			if OneBag and OneBag.db and OneBag.db.profile and OneBag.db.profile.show then
				local shown = OneBag.db.profile.show[bag]
				if shown == nil then shown = true end
				if not shown then dim = 0.4 end
			end
			this.icon:SetVertexColor(dim, dim, dim)
		end
	end)
end

local function OneBag_AddKeyringButton(bagBar)
	if not bagBar or getglobal("OneBagBagBarBtnKey") then return end
	bagBar:SetWidth(240)
	local kr = OneBag_KeyringId()
	local b = CreateFrame("Button", "OneBagBagBarBtnKey", bagBar)
	b:SetWidth(34)
	b:SetHeight(34)
	b.bagId = kr
	b:SetPoint("LEFT", bagBar, "LEFT", 5 * 38, 0)

	local border = b:CreateTexture(nil, "BACKGROUND")
	border:SetTexture("Interface\\Buttons\\UI-Quickslot2")
	border:SetWidth(56)
	border:SetHeight(56)
	border:SetPoint("CENTER", b, "CENTER", 0, 0)

	local icon = b:CreateTexture(nil, "ARTWORK")
	icon:SetWidth(30)
	icon:SetHeight(30)
	icon:SetPoint("CENTER", b, "CENTER", 0, 0)
	icon:SetTexture("Interface\\ContainerFrame\\KeyRing-Bag-Icon")
	if not icon:GetTexture() then
		icon:SetTexture("Interface\\Buttons\\UI-Button-KeyRing")
	end
	if not icon:GetTexture() then
		icon:SetTexture("Interface\\Icons\\INV_Misc_Key_03")
	end
	b.icon = icon

	local hl = b:CreateTexture(nil, "HIGHLIGHT")
	hl:SetTexture("Interface\\Buttons\\ButtonHilight-Square")
	hl:SetBlendMode("ADD")
	hl:SetAllPoints(b)

	b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	b:SetScript("OnClick", function()
		local bag = this.bagId or OneBag_KeyringId()
		if CursorHasItem() then
			if PutKeyInKeyRing then
				PutKeyInKeyRing()
			elseif PutItemInBag then
				PutItemInBag(bag)
			end
			return
		end
		if OneBag.db and OneBag.db.profile and OneBag.db.profile.show then
			local cur = OneBag.db.profile.show[bag]
			if cur == nil then cur = true end
			OneBag.db.profile.show[bag] = not cur
			OneBag:OrganizeFrame(true)
			if OneBag.UpdateBag then OneBag:UpdateBag(bag) end
			if OneBag.RefreshAllBags then OneBag:RefreshAllBags() end
		end
	end)
	b:SetScript("OnEnter", function()
		local bag = this.bagId or OneBag_KeyringId()
		if OneBag and OneBag.HighlightBagSlots then
			OneBag:HighlightBagSlots(bag)
		end
		GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
		GameTooltip:SetText(KEYRING or "Keyring")
		GameTooltip:AddLine("Click to show/hide keys in OneBag", 0.7, 0.7, 0.7)
		GameTooltip:Show()
	end)
	b:SetScript("OnLeave", function()
		local bag = this.bagId or OneBag_KeyringId()
		if OneBag and OneBag.UnhighlightBagSlots then
			OneBag:UnhighlightBagSlots(bag)
		end
		GameTooltip:Hide()
	end)
	b:SetScript("OnUpdate", function()
		local bag = this.bagId or OneBag_KeyringId()
		if this.icon then
			local dim = 1
			if OneBag and OneBag.db and OneBag.db.profile and OneBag.db.profile.show then
				local shown = OneBag.db.profile.show[bag]
				if shown == nil then shown = true end
				if not shown then dim = 0.4 end
			end
			this.icon:SetVertexColor(dim, dim, dim)
		end
	end)
end

function OneBag:SetupFrames()
	-- Prefer pure Lua frame; if XML created OneBagFrame, still ensure our chrome exists
	local frame = self.frame or getglobal("OneBagFrame")
	local created = false
	if not frame then
		frame = CreateFrame("Frame", "OneBagFrame", UIParent)
		frame:SetFrameStrata("MEDIUM")
		frame:SetClampedToScreen(true)
		frame:SetMovable(true)
		frame:EnableMouse(true)
		frame:SetWidth(400)
		frame:SetHeight(300)
		frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
		frame:SetBackdrop({
			bgFile = "Interface\\ChatFrame\\ChatFrameBackground",
			edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
			tile = true, tileSize = 16, edgeSize = 16,
			insets = { left = 5, right = 5, top = 5, bottom = 5 }
		})
		frame:SetBackdropColor(0, 0, 0, 0.45)
		frame:SetBackdropBorderColor(0.5, 0.5, 0.5, 1)
		frame:Hide()

		-- Title bar for dragging (item slots cover the main frame)
		local titleBar = CreateFrame("Button", "OneBagFrameTitleBar", frame)
		titleBar:SetPoint("TOPLEFT", frame, "TOPLEFT", 58, 0)
		titleBar:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -80, 0)
		titleBar:SetHeight(28)
		local function savePos()
			if OneBag.db and OneBag.db.profile then
				local left, top = frame:GetLeft(), frame:GetTop()
				if left and top then
					OneBag.db.profile.point = { left = left, top = top }
				end
			end
		end
		local function canMove()
			-- Locked blocks normal drag; Alt+drag always works so you can never get stuck
			if IsAltKeyDown and IsAltKeyDown() then return true end
			if OneBag.db and OneBag.db.profile and OneBag.db.profile.locked then
				return false
			end
			return true
		end
		titleBar:RegisterForDrag("LeftButton")
		titleBar:SetScript("OnDragStart", function()
			if canMove() then frame:StartMoving() end
		end)
		titleBar:SetScript("OnDragStop", function()
			frame:StopMovingOrSizing()
			savePos()
		end)
		-- Also allow dragging from empty frame chrome
		frame:RegisterForDrag("LeftButton")
		frame:SetScript("OnDragStart", function()
			if canMove() then frame:StartMoving() end
		end)
		frame:SetScript("OnDragStop", function()
			frame:StopMovingOrSizing()
			savePos()
		end)

		frame:SetScript("OnShow", function()
			if OneBag and OneBag.OnShow then OneBag:OnShow() end
			if OneView and OneView.AttachViewButton then OneView:AttachViewButton() end
		end)
		frame:SetScript("OnHide", function()
			if OneBag and OneBag.OnBaseHide then OneBag:OnBaseHide() end
			if OneBag and OneBag.OnCustomHide then OneBag:OnCustomHide() end
		end)

		local viewBtn = CreateFrame("Button", "OneBagFrameViewButton", frame, "UIPanelButtonTemplate")
		viewBtn:SetWidth(44)
		viewBtn:SetHeight(18)
		viewBtn:SetPoint("TOPLEFT", frame, "TOPLEFT", 8, -5)
		viewBtn:SetText("View")
		viewBtn:RegisterForClicks("LeftButtonUp")
		viewBtn:SetFrameLevel((frame:GetFrameLevel() or 1) + 12)
		viewBtn:SetScript("OnClick", function()
			if OneView and OneView.ToggleFrame then
				OneView:ToggleFrame()
			else
				DEFAULT_CHAT_FRAME:AddMessage("|cffff6666Enable the OneView addon.|r")
			end
		end)

		local title = frame:CreateFontString("OneBagFrameName", "OVERLAY", "GameFontNormal")
		title:SetPoint("LEFT", viewBtn, "RIGHT", 6, 0)
		title:SetText((UnitName("player") or "Player") .. (L and L"'s Bags" or "'s Bags"))

		local close = CreateFrame("Button", "OneBagFrameCloseButton", frame, "UIPanelCloseButton")
		close:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 0, 0)
		close:SetScript("OnClick", function() frame:Hide() end)

		local menuBtn = CreateFrame("Button", "OneBagFrameConfigButton", frame, "UIPanelButtonTemplate")
		menuBtn:SetWidth(60)
		menuBtn:SetHeight(20)
		menuBtn:SetPoint("RIGHT", close, "LEFT", 0, 0)
		menuBtn:SetText(ONEBAG_LOCALE_MENU or "Menu")
		menuBtn:SetScript("OnClick", function()
			DEFAULT_CHAT_FRAME:AddMessage("|cff00ff00OneBag:|r Type |cffffff00/ob|r for options (colors, frame, show, profile, etc.)")
			if OneBag.OpenMenu then OneBag:OpenMenu() end
		end)

		-- View button is next to the title (created above)

		-- Money frame; UpdateMoney() places number+coin side by side each time
		local moneyFrame = CreateFrame("Frame", "OneBagMoneyFrame", frame)
		moneyFrame:SetWidth(180)
		moneyFrame:SetHeight(16)
		moneyFrame:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -10, 8)

		local function makeIcon(name, left, right)
			local icon = moneyFrame:CreateTexture(name, "OVERLAY")
			icon:SetWidth(13)
			icon:SetHeight(13)
			icon:SetTexture("Interface\\MoneyFrame\\UI-MoneyIcons")
			icon:SetTexCoord(left, right, 0, 1)
			return icon
		end
		local function makeText(name)
			local fs = moneyFrame:CreateFontString(name, "OVERLAY", "GameFontNormal")
			fs:SetJustifyH("RIGHT")
			return fs
		end

		moneyFrame.copperIcon = makeIcon("OneBagCopperIcon", 0.5, 0.75)
		moneyFrame.copperText = makeText("OneBagCopperText")
		moneyFrame.silverIcon = makeIcon("OneBagSilverIcon", 0.25, 0.5)
		moneyFrame.silverText = makeText("OneBagSilverText")
		moneyFrame.goldIcon = makeIcon("OneBagGoldIcon", 0, 0.25)
		moneyFrame.goldText = makeText("OneBagGoldText")
		frame.moneyFrame = moneyFrame

		-- Individual bag buttons under the frame (toggle via Menu)
		local bagBar = CreateFrame("Frame", "OneBagBagBar", frame)
		bagBar:SetPoint("TOPLEFT", frame, "BOTTOMLEFT", 4, -4)
		bagBar:SetWidth(200)
		bagBar:SetHeight(36)
		frame.bagBar = bagBar
		for i = 0, 4 do
			local b = CreateFrame("Button", "OneBagBagBarBtn"..i, bagBar)
			b:SetWidth(34)
			b:SetHeight(34)
			b:SetID(i)
			b:SetPoint("LEFT", bagBar, "LEFT", i * 38, 0)
			-- Border sized correctly so no center square
			local border = b:CreateTexture(nil, "BACKGROUND")
			border:SetTexture("Interface\\Buttons\\UI-Quickslot2")
			border:SetWidth(56)
			border:SetHeight(56)
			border:SetPoint("CENTER", b, "CENTER", 0, 0)
			local icon = b:CreateTexture(b:GetName().."Icon", "ARTWORK")
			icon:SetWidth(30)
			icon:SetHeight(30)
			icon:SetPoint("CENTER", b, "CENTER", 0, 0)
			b.icon = icon
			local hl = b:CreateTexture(nil, "HIGHLIGHT")
			hl:SetTexture("Interface\\Buttons\\ButtonHilight-Square")
			hl:SetBlendMode("ADD")
			hl:SetAllPoints(b)
			b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
			b:RegisterForDrag("LeftButton")
			local function dropOnBag()
				local bag = this:GetID()
				if not CursorHasItem() then return end
				if bag == 0 then
					if PutItemInBackpack then PutItemInBackpack() end
				else
					local inv = ContainerIDToInventoryID and ContainerIDToInventoryID(bag)
					if inv and PutItemInBag then
						PutItemInBag(inv)
					elseif PutItemInBag then
						PutItemInBag(bag + 19)
					end
				end
			end
			b:SetScript("OnClick", function()
				local bag = this:GetID()
				if CursorHasItem() then
					dropOnBag()
					return
				end
				if OneBag.db and OneBag.db.profile and OneBag.db.profile.show then
					local cur = OneBag.db.profile.show[bag]
					if cur == nil then cur = true end
					OneBag.db.profile.show[bag] = not cur
					OneBag:OrganizeFrame(true)
					for k = 0, 4 do OneBag:UpdateBag(k) end
				end
			end)
			b:SetScript("OnReceiveDrag", dropOnBag)
			b:SetScript("OnDragStart", function()
				local bag = this:GetID()
				if bag == 0 then return end
				local inv = ContainerIDToInventoryID and ContainerIDToInventoryID(bag)
				if inv and PickupBagFromSlot then
					PickupBagFromSlot(inv)
				end
			end)
			b:SetScript("OnEnter", function()
				local bag = this:GetID()
				if OneBag and OneBag.HighlightBagSlots then
					OneBag:HighlightBagSlots(bag)
				end
				GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
				if bag == 0 then
					GameTooltip:SetText(BACKPACK_TOOLTIP or "Backpack")
				else
					local inv = ContainerIDToInventoryID and ContainerIDToInventoryID(bag)
					if not inv or not GameTooltip:SetInventoryItem("player", inv) then
						GameTooltip:SetText("Bag "..bag)
					end
				end
				GameTooltip:AddLine("Click to show/hide this bag in OneBag", 0.7, 0.7, 0.7)
				GameTooltip:Show()
			end)
			b:SetScript("OnLeave", function()
				local bag = this:GetID()
				if OneBag and OneBag.UnhighlightBagSlots then
					OneBag:UnhighlightBagSlots(bag)
				end
				GameTooltip:Hide()
			end)
			b:SetScript("OnUpdate", function()
				local bag = this:GetID()
				local tex
				if bag == 0 then
					tex = "Interface\\Buttons\\Button-Backpack-Up"
				elseif ContainerIDToInventoryID then
					tex = GetInventoryItemTexture("player", ContainerIDToInventoryID(bag))
				end
				if this.icon then
					this.icon:SetTexture(tex or "Interface\\PaperDoll\\UI-PaperDoll-Slot-Bag")
					local dim = 1
					if OneBag and OneBag.db and OneBag.db.profile and OneBag.db.profile.show then
						local shown = OneBag.db.profile.show[bag]
						if shown == nil then shown = true end
						if not shown then dim = 0.4 end
					end
					this.icon:SetVertexColor(dim, dim, dim)
				end
			end)
		end
		OneBag_AddKeyringButton(bagBar)
	end

	if getglobal("OneBagFrameName") then
		local title = getglobal("OneBagFrameName")
		title:SetText((UnitName("player") or "Player") .. (L and L"'s Bags" or "'s Bags"))
		local viewBtn = getglobal("OneBagFrameViewButton")
		if viewBtn then
			title:ClearAllPoints()
			title:SetPoint("LEFT", viewBtn, "RIGHT", 8, 0)
		end
	end

	self.frame = frame
	self.frame.handler = self

	-- Ensure movable + drag always works
	frame:SetMovable(true)
	frame:EnableMouse(true)
	frame:SetClampedToScreen(true)
	local titleBar = getglobal("OneBagFrameTitleBar")
	if not titleBar then
		titleBar = CreateFrame("Button", "OneBagFrameTitleBar", frame)
		titleBar:SetPoint("TOPLEFT", frame, "TOPLEFT", 58, 0)
		titleBar:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -80, 0)
		titleBar:SetHeight(32)
	end
	titleBar:SetFrameLevel((frame:GetFrameLevel() or 1) + 20)
	titleBar:EnableMouse(true)
	titleBar:RegisterForDrag("LeftButton")
	local function savePos()
		if OneBag.db and OneBag.db.profile then
			local left, top = frame:GetLeft(), frame:GetTop()
			if left and top then
				OneBag.db.profile.point = { left = left, top = top }
			end
		end
	end
	local function canMove()
		if IsAltKeyDown and IsAltKeyDown() then return true end
		if OneBag.db and OneBag.db.profile and OneBag.db.profile.locked then return false end
		return true
	end
	titleBar:SetScript("OnDragStart", function()
		if canMove() then frame:StartMoving() end
	end)
	titleBar:SetScript("OnDragStop", function()
		frame:StopMovingOrSizing()
		savePos()
	end)
	-- Mouse down fallback (some clients ignore RegisterForDrag on nested buttons)
	titleBar:SetScript("OnMouseDown", function()
		if arg1 == "LeftButton" and canMove() then frame:StartMoving() end
	end)
	titleBar:SetScript("OnMouseUp", function()
		frame:StopMovingOrSizing()
		savePos()
	end)

	-- Ensure bottom bag bar exists
	if not frame.bagBar then
		local bagBar = CreateFrame("Frame", "OneBagBagBar", frame)
		bagBar:SetPoint("TOPLEFT", frame, "BOTTOMLEFT", 4, -4)
		bagBar:SetWidth(200)
		bagBar:SetHeight(36)
		frame.bagBar = bagBar
		for i = 0, 4 do
			local b = CreateFrame("Button", "OneBagBagBarBtn"..i, bagBar)
			b:SetWidth(34)
			b:SetHeight(34)
			b:SetID(i)
			b:SetPoint("LEFT", bagBar, "LEFT", i * 38, 0)
			local border = b:CreateTexture(nil, "BACKGROUND")
			border:SetTexture("Interface\\Buttons\\UI-Quickslot2")
			border:SetWidth(56)
			border:SetHeight(56)
			border:SetPoint("CENTER", b, "CENTER", 0, 0)
			local icon = b:CreateTexture(nil, "ARTWORK")
			icon:SetWidth(30)
			icon:SetHeight(30)
			icon:SetPoint("CENTER", b, "CENTER", 0, 0)
			b.icon = icon
			local hl = b:CreateTexture(nil, "HIGHLIGHT")
			hl:SetTexture("Interface\\Buttons\\ButtonHilight-Square")
			hl:SetBlendMode("ADD")
			hl:SetAllPoints(b)
			b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
			b:SetScript("OnClick", function()
				local bag = this:GetID()
				if CursorHasItem() then
					if bag == 0 then PutItemInBackpack() else PutItemInBag(bag) end
					return
				end
				if OneBag.db and OneBag.db.profile and OneBag.db.profile.show then
					local cur = OneBag.db.profile.show[bag]
					if cur == nil then cur = true end
					OneBag.db.profile.show[bag] = not cur
					OneBag:OrganizeFrame(true)
					if OneBag.RefreshAllBags then OneBag:RefreshAllBags() end
				end
			end)
			b:SetScript("OnEnter", function()
				local bag = this:GetID()
				if OneBag.HighlightBagSlots then OneBag:HighlightBagSlots(bag) end
				GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
				if bag == 0 then
					GameTooltip:SetText(BACKPACK_TOOLTIP or "Backpack")
				else
					local inv = ContainerIDToInventoryID and ContainerIDToInventoryID(bag)
					if not inv or not GameTooltip:SetInventoryItem("player", inv) then
						GameTooltip:SetText("Bag "..bag)
					end
				end
				GameTooltip:AddLine("Click to show/hide this bag", 0.7, 0.7, 0.7)
				GameTooltip:Show()
			end)
			b:SetScript("OnLeave", function()
				if OneBag.UnhighlightBagSlots then OneBag:UnhighlightBagSlots(this:GetID()) end
				GameTooltip:Hide()
			end)
			b:SetScript("OnUpdate", function()
				local bag = this:GetID()
				local tex
				if bag == 0 then
					tex = "Interface\\Buttons\\Button-Backpack-Up"
				elseif ContainerIDToInventoryID then
					tex = GetInventoryItemTexture("player", ContainerIDToInventoryID(bag))
				end
				if this.icon then
					this.icon:SetTexture(tex or "Interface\\PaperDoll\\UI-PaperDoll-Slot-Bag")
					local dim = 1
					if OneBag and OneBag.db and OneBag.db.profile and OneBag.db.profile.show then
						local shown = OneBag.db.profile.show[bag]
						if shown == nil then shown = true end
						if not shown then dim = 0.4 end
					end
					this.icon:SetVertexColor(dim, dim, dim)
				end
			end)
		end
		OneBag_AddKeyringButton(bagBar)
	end
	if frame.bagBar then
		OneBag_AddKeyringButton(frame.bagBar)
	end
	frame.bagBar:SetFrameLevel((frame:GetFrameLevel() or 1) + 5)
	frame.bagBar:Show()
	for i = 0, 4 do
		local bb = getglobal("OneBagBagBarBtn"..i)
		if bb then OneBag_WireBagBarButton(bb) end
	end
	-- Old XML side bag strip (OBBagFram) — hide permanently; we use bottom bagBar instead
	self.frame.bagFrame = getglobal("OBBagFram")
	if self.frame.bagFrame then
		self.frame.bagFrame.handler = self
		self.frame.bagFrame:Hide()
		self.frame.bagFrame.Show = function() end -- prevent anything from showing it
	end
	-- Hide the arrow "BagButton" on the title bar that toggles the side strip
	local bagBtn = getglobal("OneBagFrameBagButton")
	if bagBtn then
		bagBtn:Hide()
		bagBtn:EnableMouse(false)
	end
	self.frame.bags = self.frame.bags or {}

	if self._baseArgs then
		self:RegisterDewdrop(self._baseArgs)
		self._baseArgs = nil
	end

	DEFAULT_CHAT_FRAME:AddMessage("|cff00ff00OneBag: frame ready|r")
end

function OneBag:OnEnable()
	self:SetupFrames()
	if not self.frame then return end
	if self.db and self.db.profile then
		self.db.profile.locked = false
	end
	if self.ApplyLayoutMetrics then self:ApplyLayoutMetrics() end

	self:Hook("IsBagOpen")
	self:Hook("ToggleBag")
	self:Hook("OpenBag")
	self:Hook("CloseBag")
	self:Hook("OpenBackpack", "OpenBag")
	self:Hook("CloseBackpack", "CloseBag")
	self:Hook("ToggleBackpack", "ToggleBag")
	
	self:RegisterEvent("BAG_UPDATE",			  function() self:UpdateBag(arg1) end)
	self:RegisterEvent("BAG_UPDATE_COOLDOWN",	  function() self:UpdateBag(arg1) end)
	
	self:RegisterEvent("ITEM_LOCK_CHANGED",		  function() for i = 0, 4 do self:UpdateBag(i) end end)
	self:RegisterEvent("UPDATE_INVENTORY_ALERTS", function() for i = 0, 4 do self:UpdateBag(i) end end)
	
	self:RegisterEvent("AUCTION_HOUSE_SHOW", 	function() self:OpenBag() end)
	self:RegisterEvent("AUCTION_HOUSE_CLOSED", 	function() self:CloseBag() end)
	self:RegisterEvent("BANKFRAME_OPENED", 		function() self:OpenBag() end)
	self:RegisterEvent("BANKFRAME_CLOSED", 		function() self:CloseBag() end)
	self:RegisterEvent("MAIL_CLOSED", 			function() self:CloseBag() end)
	self:RegisterEvent("MERCHANT_SHOW", 		function() self:OpenBag() end)
	self:RegisterEvent("MERCHANT_CLOSED", 		function() self:CloseBag() end)
	self:RegisterEvent("TRADE_SHOW", 			function() self:OpenBag() end)
	self:RegisterEvent("TRADE_CLOSED", 			function() self:CloseBag() end)
	self:RegisterEvent("PLAYER_MONEY",			function() self:UpdateMoney() end)
end

function OneBag:OnDisable()
	for id=1, 12 do
		local frame = getglobal("ContainerFrame"..id)
		frame:ClearAllPoints()
		frame:SetScale(1)
		frame:SetAlpha(1)        
	end
end

function OneBag:OnKeyRingButtonClick()
	-- Guarded for Emberveil / custom 1.12.1 clients
	if not KEYRING_CONTAINER then return end

	if (CursorHasItem()) then
		PutKeyInKeyRing();
	else
		ToggleKeyRing();
	end
	local shownContainerID = IsBagOpen(KEYRING_CONTAINER)
	if ( shownContainerID ) then
		local frame = getglobal("ContainerFrame"..shownContainerID)
		if frame then
			frame:ClearAllPoints()
			frame:SetPoint("BOTTOMLEFT", this:GetParent():GetName() , "TOPLEFT", -9, 0)
			frame:SetScale(OneBag.db.profile.scale)
			frame:SetAlpha(OneBag.db.profile.alpha)
		end
	else
		for id=1, 12 do
			local frame = getglobal("ContainerFrame"..id)
			if frame then
				frame:ClearAllPoints()
				frame:SetScale(1)
				frame:SetAlpha(1)
			end
		end
	end
end

--Hook responses
function OneBag:ToggleBag(bag)
	if bag and (bag < 0 or bag > 4) then
		return self.hooks.ToggleBag.orig(bag)
	end
	
	if self.frame:IsVisible() then
		self.frame:Hide()
	else
		self.frame:Show()
	end
end

function OneBag:IsBagOpen(bag)
	self:Debug(L"Checking if bag %s is open", bag)
	if bag < 0 or bag > 4 then
		return self.hooks.IsBagOpen.orig(bag)
	end
	
	if self.frame:IsVisible() then
		return bag
	else
		return nil	
	end
end

function OneBag:OpenBag(bag)
	self:Debug(L"Opening bag %s", bag)
	if bag and (bag < 0 or bag > 4) then
		return self.hooks.OpenBag.orig(bag)
	end
	
	self.frame:Show()
end


function OneBag:CloseBag(bag)
	self:Debug(L"Closing bag %s", bag)
	if bag and (bag < 0 or bag > 4) then
		return self.hooks.CloseBag.orig(bag)
	end
	
	self.frame:Hide()
end

function OneBag:OnCustomShow()
	local f = self.frame
	if not f or not self.db or not self.db.profile then return end
	local point = self.db.profile.point
	if point and point.left and point.top then
		f:ClearAllPoints()
		f:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", point.left, point.top)
	end
end

function OneBag:OnCustomHide()
	if KEYRING_CONTAINER then
		local shownContainerID = IsBagOpen(KEYRING_CONTAINER)
		if ( shownContainerID ) then
			local frame = getglobal("ContainerFrame"..shownContainerID)
			if frame then frame:Hide() end
		end
	end
	for id=1, 12 do
		local frame = getglobal("ContainerFrame"..id)
		if frame then
			frame:ClearAllPoints()
			frame:SetScale(1)
			frame:SetAlpha(1)
		end
	end
end