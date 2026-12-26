local Module = {
	parent = SteakMinimap.scrollFrame,
	border = SteakMinimap.frame,
	events = {
		"PLAYER_ENTERING_WORLD",
		"ZONE_CHANGED",
		"ZONE_CHANGED_INDOORS",
		"ZONE_CHANGED_NEW_AREA"
	},
	Init = function(self)
		self.frame = CreateFrame("Frame", nil, self.parent)
		self.frame:SetPoint("TOPLEFT", self.parent, "TOPLEFT", 4, -4)
		self.frame:SetFrameStrata(self.parent:GetFrameStrata())
		self.frame:SetFrameLevel(self.parent:GetFrameLevel() + 2)
		self.frame:SetBackdrop( { bgFile = "Interface\\DialogFrame\\UI-DialogBox-BackGround-Dark", edgeFile = nil, tile = true, tileSize = 32, edgeSize = 0, insets = { left = 0, right = 0, top = 0, bottom = 0 } } )

		self.text = SteakMinimap:CreateFont(self.frame, 10)
		self.text:SetPoint("CENTER", self.frame, "CENTER")
	end,
	PLAYER_ENTERING_WORLD = function(self)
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
	Update = function(self)
		local zone = GetRealZoneText()

		self.text:SetText(zone)

		self.frame:SetSize(self.text:GetWidth() + 20, self.text:GetHeight() + 6)
	end
}

SteakMinimap:RegisterModule(Module)
