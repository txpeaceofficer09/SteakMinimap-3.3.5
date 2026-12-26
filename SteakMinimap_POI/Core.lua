local Module = {
	parent = SteakMinimap.scrollChild,
	poiDots = {},
	events = {
		"PLAYER_ENTERING_WORLD",
		"WORLD_MAP_UPDATE",
		"ZONE_CHANGED",
		"ZONE_CHANGED_INDOORS",
		"ZONE_CHANGED_NEW_AREA",
		"CLOSE_WORLD_MAP",
		"WORLD_MAP_NAME_UPDATE"
	},
	Init = function(self)
		self.frame = CreateFrame("Frame", nil, self.parent)
		self.frame:SetFrameLevel(self.parent:GetFrameLevel() + 1)
		self.frame:SetAllPoints(self.parent)

		SteakMinimap.scrollFrame:HookScript("OnMouseWheel", function(_, delta)
			SteakMinimap:UpdateScale(self.poiDots)
		end)
	end,
	UpdatePOI = function(self)
		for _, poi in ipairs(self.poiDots) do poi:Hide() end

		for i=1,GetNumMapLandmarks() do
			local icon = self.poiDots[i]

			if not icon then
				icon = CreateFrame("Button", nil, self.frame)

				icon:SetSize(32, 32)
				icon:SetFrameStrata(self.frame:GetFrameStrata())
				icon:SetFrameLevel(self.frame:GetFrameLevel()+1)

				icon:SetScript("OnEnter", WorldMapPOI_OnEnter)
				icon:SetScript("OnLeave", WorldMapPOI_OnLeave)
				icon:SetScript("OnClick", WorldMapPOI_OnClick)

				local tex = icon:CreateTexture(nil, "OVERLAY")
				tex:SetSize(16, 16)
				tex:SetPoint("CENTER", 0, 0)
				tex:SetTexture("Interface\\Minimap\\POIIcons")

				icon.tex = tex
				self.poiDots[i] = icon
			end

			local name, description, textureIndex, x, y, mapLinkID = GetMapLandmarkInfo(i)
			local x1, x2, y1, y2 = WorldMap_GetPOITextureCoords(textureIndex)

			icon.tex:SetTexCoord(x1, x2, y1, y2)

			x = x * self.frame:GetWidth()
			y = -y * self.frame:GetHeight()

			icon:SetPoint("CENTER", self.frame, "TOPLEFT", x, y)
			icon.name = name
			icon.description = description
			icon.mapLinkID = mapLinkID

			icon:Show()
		end
	end,
	PLAYER_ENTERING_WORLD = function(self)
		self:UpdatePOI()
	end,
	WORLD_MAP_UPDATE = function(self)
		self:UpdatePOI()
	end,
	ZONE_CHANGED = function(self)
		self:UpdatePOI()
	end,
	ZONE_CHANGED_INDOORS = function(self)
		self:UpdatePOI()
	end,
	ZONE_CHANGED_NEW_AREA = function(self)
		self:UpdatePOI()
	end,
	CLOSE_WORLD_MAP = function(self)
		self:UpdatePOI()
	end,
	WORLD_MAP_NAME_UPDATE = function(self)
		self:UpdatePOI()
	end,
}

SteakMinimap:RegisterModule(Module)
