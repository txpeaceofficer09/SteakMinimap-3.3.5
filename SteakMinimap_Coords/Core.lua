local Module = {
	parent = SteakMinimap.scrollFrame,
	border = SteakMinimap.frame,
	events = {
		"PLAYER_ENTERING_WORLD"
	},
	Init = function(self)
		self.frame = CreateFrame("Frame", nil, self.parent)
		self.frame:SetSize(80, 20)
		self.frame:SetPoint("BOTTOMLEFT", self.parent, "BOTTOMLEFT", 4, 4)
		self.frame:SetFrameStrata(self.parent:GetFrameStrata())
		self.frame:SetFrameLevel(self.parent:GetFrameLevel() + 2)
		self.frame:SetBackdrop( { bgFile = "Interface\\DialogFrame\\UI-DialogBox-BackGround-Dark", edgeFile = nil, tile = true, tileSize = 32, edgeSize = 0, insets = { left = 0, right = 0, top = 0, bottom = 0 } } )

		self.text = SteakMinimap:CreateFont(self.frame, 10)
		self.text:SetPoint("BOTTOMLEFT", self.frame, "BOTTOMLEFT", 5, 5)
	end,
	OnUpdate = function(self, elapsed)
		self.timer = (self.timer or 0) + elapsed
		if self.timer < 0.2 then return end
		self.timer = 0

		self:Update()
	end,
	PLAYER_ENTERING_WORLD = function(self)
		self:Update()
	end,
	Update = function(self)
		local x, y = GetPlayerMapPosition("player")

		if not x or not y then
			self.text:SetText("")
			return
		end

		self.text:SetFormattedText("%.1f, %.1f", x * 100, y * 100)

		self.frame:SetSize(math.max(80, self.text:GetStringWidth() + 10), self.text:GetHeight() + 6)
	end
}

SteakMinimap:RegisterModule(Module)
