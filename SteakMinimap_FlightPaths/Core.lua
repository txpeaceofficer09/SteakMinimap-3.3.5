local Module = {
	parent = SteakMinimap.scrollChild,
	icons = {},
	events = {
		"VARIABLES_LOADED",
		"TAXIMAP_OPENED",
		"PLAYER_ENTERING_WORLD",
		"WORLD_MAP_UPDATE",
		"ZONE_CHANGED",
		"ZONE_CHANGED_INDOORS",
		"ZONE_CHANGED_NEW_AREA",
		"WORLD_MAP_NAME_UPDATE"
	},
	Init = function(self)
		self.frame = CreateFrame("Frame", nil, self.parent)
		self.frame:SetFrameLevel(self.parent:GetFrameLevel() + 6)
		self.frame:SetAllPoints(self.parent)
	end,
	Update = function(self)
		for _, poi in ipairs(self.icons) do poi:Hide() end

		local mapID = GetCurrentMapAreaID()
		if not mapID or mapID == 0 or not SteakFlightPathDB or not SteakFlightPathDB[mapID] then return end

		local mapW, mapH = self.parent:GetSize()

		local index = 1

		for _, data in pairs(SteakFlightPathDB[mapID]) do
			local icon = self.icons[index]

			if not icon then
				icon = CreateFrame("Button", nil, self.frame)
				icon:SetSize(16, 16)
				icon:SetFrameStrata(self.frame:GetFrameStrata())
				icon:SetFrameLevel(self.frame:GetFrameLevel()+1)

				local tex = icon:CreateTexture(nil, "BACKGROUND")
				tex:SetAllPoints(icon)
				tex:SetTexture("Interface\\MINIMAP\\TRACKING\\FlightMaster.blp")
				icon.tex = tex
				icon.text = SteakMinimap:CreateFont(icon, 7)
				icon.text:SetPoint("TOP", icon, "BOTTOM", 0, -2)
				icon.text:Hide()

				icon:SetScript("OnEnter", function(self) self.text:Show() end)
				icon:SetScript("OnLeave", function(self) self.text:Hide() end)

				self.icons[index] = icon
			end

			icon:ClearAllPoints()
			icon:SetPoint("CENTER", self.frame, "TOPLEFT", data.x *  W, -data.y * mapH)
			icon:Show()
			index = index + 1
		end
	end,
	VARIABLES_LOADED = function(self)
		SteakFlightPathDB = SteakFlightPathDB or {}
	end,
	TAXIMAP_OPENED = function(self)
		local x, y = GetPlayerMapPosition("player")
		local mapID = GetCurrentMapAreaID()

		if not mapID or mapID == 0 then return end
		if ( not x or x == 0 ) or ( not y or y == 0 ) then return end

		SteakFlightPathDB[mapID] = SteakFlightPathDB[mapID] or {}

		for _, v in ipairs(SteakFlightPathDB[mapID]) do
			if math.abs(v.x - x) < 0.01 and math.abs(v.y - y) < 0.01 then return end
		end

		local name = UnitName("target") or "Flight Path"

		table.insert(SteakFlightPathDB[mapID], { x = x, y = y, name = name })

		self:Update()
	end,
	PLAYER_ENTERING_WORLD = function(self)
		self:Update()
	end,
	WORLD_MAP_UPDATE = function(self)
		self:Update()
	end,
	ZONE_CHANGED = function(self)
		self:Update()
	end,
	ZONE_CHANGED_INDOORS = function(self)
		self:Update()
	end,
	ZONE_CHANGED_NEW_AREA = function(self)
		self:Update()
	end,
	WORLD_MAP_NAME_UPDATE = function(self)
		self:Update()
	end
}

SteakMinimap:RegisterModule(Module)
