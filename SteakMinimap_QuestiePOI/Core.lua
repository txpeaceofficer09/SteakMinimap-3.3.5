local Module = {
	name = "Questie",
	icons = {},
	iconBySource = {},
	updateTimer = 0,
	updateInterval = 0.5,
	questieMap = nil,

	Init = function(self)
		self.parent = SteakMinimap.scrollChild

		self:CreateIconPool()
	end,

	CreateIconPool = function(self)
		self.icons = {}
		self.iconBySource = {}
	end,

	GetQuestieMap = function(self)
		if self.questieMap then
			return self.questieMap
		end

		if not QuestieLoader then return nil end

		self.questieMap = QuestieLoader:ImportModule("QuestieMap")

		return self.questieMap
	end,

	CreateIcon = function(self, source)
		local icon = CreateFrame("Frame", nil, self.parent)
		icon:SetSize(16, 16)

		icon.texture = icon:CreateTexture(nil, "OVERLAY")
		icon.texture:SetAllPoints(icon)

		self.iconBySource[source] = icon

		return icon
	end,

	UpdateIcon = function(self, source, areaID)
		if not source or not source.texture then return end
		if source.miniMapIcon then return end
		if source.AreaID ~= areaID then return end
		if not source.x or not source.y then return end
		if source.hidden then return end

		if source.ShouldBeHidden and source:ShouldBeHidden() then
			return
		end

		local texture = source.texture:GetTexture()
		if not texture then return end

		local icon = self.iconBySource[source]

		if not icon then
			icon = self:CreateIcon(source)
		end

		icon.texture:SetTexture(texture)

		local left, right, top, bottom = source.texture:GetTexCoord()
		icon.texture:SetTexCoord(left, right, top, bottom)

		local r, g, b, a = source.texture:GetVertexColor()
		icon.texture:SetVertexColor(r, g, b, a)

		icon:ClearAllPoints()
		icon:SetPoint(
			"CENTER",
			self.parent,
			"TOPLEFT",
			(source.x / 100) * SteakMinimap.mapWidth,
			-(source.y / 100) * SteakMinimap.mapHeight
		)

		icon:Show()

		table.insert(self.icons, icon)
	end,

	ScanQuestFrames = function(self, questieMap, areaID)
		for _, questFrames in pairs(questieMap.questIdFrames or {}) do
			for _, name in pairs(questFrames) do
				local source = _G[name]

				if source then
					self:UpdateIcon(source, areaID)
				end
			end
		end
	end,

	ScanManualFrames = function(self, questieMap, areaID)
		for _, frameTypes in pairs(questieMap.manualFrames or {}) do
			for _, frameNames in pairs(frameTypes) do
				for _, name in ipairs(frameNames) do
					local source = _G[name]

					if source then
						self:UpdateIcon(source, areaID)
					end
				end
			end
		end
	end,

	Update = function(self)
		local questieMap = self:GetQuestieMap()
		if not questieMap then return end

		if not Questie or not Questie.db or not Questie.db.profile then
			return
		end

		local profile = Questie.db.profile

		if not profile.enabled or not profile.enableMapIcons then
			for _, icon in pairs(self.iconBySource) do
				icon:Hide()
			end
			return
		end

		local areaID = GetCurrentMapAreaID()
		if not areaID or areaID == 0 then return end

		for _, icon in pairs(self.iconBySource) do
			icon:Hide()
		end

		self.icons = {}

		self:ScanQuestFrames(questieMap, areaID)
		self:ScanManualFrames(questieMap, areaID)

		SteakMinimap:UpdateScale(self.icons)
	end,

	OnUpdate = function(self, elapsed)
		self.updateTimer = self.updateTimer + elapsed

		if self.updateTimer < self.updateInterval then return end

		self.updateTimer = 0
		self:Update()
	end,
}

SteakMinimap:RegisterModule(Module)
