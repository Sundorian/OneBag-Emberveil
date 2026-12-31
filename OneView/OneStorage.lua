OneStorage = {}

local function Ltype(s)
	return s
end

function OneStorage:CharKey()
	local name = UnitName("player")
	local realm = GetRealmName and GetRealmName() or "Emberveil"
	if not name or name == "" or name == "Unknown" then return nil, nil end
	local fac = UnitFactionGroup("player") or "Unknown"
	return fac, name .. " of " .. realm
end

function OneStorage:InitDB()
	if not OneViewStorageDB then
		OneViewStorageDB = {}
	end
	self.data = OneViewStorageDB
end

function OneStorage:Bucket()
	self:InitDB()
	local fac, charId = self:CharKey()
	if not fac or not charId then return end
	if not self.data[fac] then self.data[fac] = {} end
	if not self.data[fac][charId] then self.data[fac][charId] = {} end
	return self.data[fac][charId], fac, charId
end

function OneStorage:SaveMoney()
	local b = self:Bucket()
	if not b then return end
	b.money = GetMoney()
end

function OneStorage:SaveBag(bag)
	local b = self:Bucket()
	if not b or bag == nil or bag == -2 then return end
	local size = GetContainerNumSlots(bag) or 0
	if (bag > 4 and bag <= 10) and not self.bankOpened then return end
	if bag == -1 and not self.bankOpened then return end

	if bag > 0 then
		local invId
		if ContainerIDToInventoryID then
			invId = ContainerIDToInventoryID(bag)
		end
		if not invId then
			invId = (bag < 5) and (bag + 19) or (bag + 59)
		end
		local link = GetInventoryItemLink("player", invId)
		local _, _, code = string.find(link or "", "(item:%d+:%d+:%d+:%d+)")
		if code then
			b[bag .. "0"] = format("%s,%s,false,false,false", code, tostring(size))
		else
			b[bag .. "0"] = format("nil,%s,false,false,false", tostring(size))
		end
	elseif bag == 0 then
		b["00"] = "nil," .. tostring(size > 0 and size or 16) .. ",false,false,false"
	elseif bag == -1 then
		if size < 24 then size = 24 end
		b["-10"] = "nil," .. size .. ",false,false,false"
	end

	local slot
	for slot = 1, size do
		local link = GetContainerItemLink(bag, slot)
		local _, qty = GetContainerItemInfo(bag, slot)
		local _, _, code = string.find(link or "", "(item:%d+:%d+:%d+:%d+)")
		b[bag .. slot] = code and (code .. "," .. (qty or 1)) or nil
	end
end

function OneStorage:SaveEquipment()
	local b = self:Bucket()
	if not b then return end
	local slot
	for slot = 0, 19 do
		local link = GetInventoryItemLink("player", slot)
		if link then
			local _, _, code = string.find(link, "(item:%d+:%d+:%d+:%d+)")
			b["e" .. slot] = code
			if GetInventoryItemTexture then
				b["et" .. slot] = GetInventoryItemTexture("player", slot)
			end
		else
			b["e" .. slot] = nil
			b["et" .. slot] = nil
		end
	end
end

function OneStorage:FirstSave()
	self:SaveEquipment()
	self:SaveMoney()
	local bag
	for bag = 0, 4 do
		self:SaveBag(bag)
	end
end

function OneStorage:Split(s, sep)
	if not s or type(s) ~= "string" then return end
	local x = string.find(s, sep, 1, true) or 0
	local y = string.len(sep) or 1
	local a = string.sub(s, 1, x - 1)
	local rest = string.sub(s, x + y)
	return tonumber(a) or a, tonumber(rest) or rest
end

function OneStorage:Explode(s, sep)
	if not s or type(s) ~= "string" then return end
	local a, rest = self:Split(s, sep)
	if not rest or rest == "" then return a end
	if not string.find(rest, sep, 1, true) then return a, rest end
	return a, self:Explode(rest, sep)
end

function OneStorage:SlotInfo(faction, charId, bag, slot)
	self:InitDB()
	local t = self.data[faction] and self.data[faction][charId]
	if not t then return end
	local info = t[bag .. slot]
	if info then
		return self:Split(info, ",")
	end
end

function OneStorage:BagInfo(faction, charId, bag)
	self:InitDB()
	local t = self.data[faction] and self.data[faction][charId]
	if not t then return end
	local key = (bag == 0 and "00") or (bag == -1 and "-10") or (bag .. "0")
	local info = t[key]
	if info then
		local itemId, size = self:Explode(info, ",")
		return itemId, size
	end
end

function OneStorage:EquipmentInfo(faction, charId, slot)
	self:InitDB()
	local t = self.data[faction] and self.data[faction][charId]
	if not t then return end
	return t["e" .. slot], t["et" .. slot]
end

function OneStorage:GetMoney(faction, charId)
	self:InitDB()
	local t = self.data[faction] and self.data[faction][charId]
	if not t then return 0 end
	return t.money or 0
end

function OneStorage:GetCharList()
	self:InitDB()
	local list = {}
	local fac, chars
	for fac, chars in pairs(self.data) do
		if type(chars) == "table" then
			local charId, data
			for charId, data in pairs(chars) do
				if type(charId) == "string" and type(data) == "table" then
					table.insert(list, { faction = fac, charId = charId })
				end
			end
		end
	end
	return list
end
