local Module = {
	parent = SteakMinimap.scrollChild,
	icons = {},
	events = {
		"PLAYER_ENTERING_WORLD",
		"WORLD_MAP_UPDATE",
		"ZONE_CHANGED",
		"ZONE_CHANGED_NEW_AREA",
		"CLOSE_WORLD_MAP",
		"WORLD_MAP_NAME_UPDATE",
		"QUEST_LOG_UPDATE",
		"QUEST_POI_UPDATE",
		"UNIT_QUEST_LOG_CHANGED",
		"QUEST_WATCH_UPDATE",
		"QUEST_ACCEPTED",
		"QUEST_REMOVED",
		"QUEST_COMPLETE",
		"QUEST_FINISHED",
		"QUEST_DETAIL",
		"QUEST_PROGRESS",
		"QUEST_GREETING",
		"QUEST_ITEM_UPDATE",
		"QUEST_AUTOCOMPLETE",
		--"CHAT_MSG_SYSTEM"
	},
	Init = function(self)
		self.frame = CreateFrame("Frame", nil, self.parent)
		self.frame:SetFrameLevel(self.parent:GetFrameLevel() + 6)
		self.frame:SetAllPoints(self.parent)
	end,
	Update = function(self)
		local mapW, mapH = self.parent:GetSize()

		for _, poi in ipairs(self.icons) do poi:Hide() end

		local index = 1

		for i=1, GetNumQuestLogEntries() do
			local poi = self.icons[i]

			if not poi then
				poi = CreateFrame("Button", nil, self.frame)

				poi:SetSize(24, 24)
				poi.size = 24
				poi:SetFrameLevel(self.frame:GetFrameLevel()+1)

				local tex = poi:CreateTexture(nil, "BACKGROUND")
				tex:SetAllPoints(poi)
				tex:SetTexture("Interface\\WorldMap\\UI-QuestPoi-NumberIcons.tga")
				tex:SetTexCoord(0.875, 1, 0.875, 1)
				poi.tex = tex

				local num = SteakMinimap:CreateFont(poi, 8)
				num:SetPoint("CENTER", poi, "CENTER", 0, 0)
				num:SetTextColor(1, 1, 0)
				poi.num = num

				poi:SetScript("OnEnter", function(self)
					if self.questID then
						for i=1,GetNumQuestLogEntries() do
							local name, _, _, _, _, _, _, _, questID = GetQuestLogTitle(i)

							if questID == self.questID then
								GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
								GameTooltip:SetText(name)
								for j=1,GetNumQuestLeaderBoards(i) do
									local t, _, finished = GetQuestLogLeaderBoard(j, i)
									if finished then
										GameTooltip:AddLine(("|cff00ff00%s|r"):format(t))
									else
										GameTooltip:AddLine(("|cffffffff%s|r"):format(t))
									end
								end
								GameTooltip:Show()
							end
						end
					end
				end)

	   			poi:SetScript("OnLeave", function(self) GameTooltip:Hide() end)

				self.icons[i] = poi
			end

			local title, level, questTag, suggestedGroup, isHeader, isCollapsed, isComplete, isDaily, questID = GetQuestLogTitle(i)

			if not isHeader then
				local _, posX, posY, objective = QuestPOIGetIconInfo(questID)

				poi.num:SetText(isComplete and "?" or index)

				if posX and posX > 0 then
					local finalX = posX * mapW
					local finalY = -posY * mapH

					self.icons[i].x = finalX
					self.icons[i].y = finalY

					poi:ClearAllPoints()
					poi:SetPoint("CENTER", self.frame, "TOPLEFT", finalX, finalY)

					poi.questID = questID

					poi:Show()
					index = index + 1
				end
			end
		end
	end,
	SetTimer = function(self)
		self.frame:SetScript("OnUpdate", function(_, elapsed)
			self.timer = (self.timer or 0) + elapsed
			if self.timer < 0.2 then return end
			self.timer = 0
			self.frame:SetScript("OnUpdate", nil)

			if not InCombatLockdown() and not WorldMapFrame:IsShown() and not QuestLogFrame:IsShown() and not QuestFrame:IsShown() then
				--SetMapToCurrentZone()
				local mapSize = WORLDMAP_SETTINGS.size
				WORLDMAP_SETTINGS.size = WORLDMAP_WINDOWED_SIZE
				--ShowUIPanel(WorldMapFrame)
				WorldMapFrame:Show()
				WorldMapFrame:ClearAllPoints()
				WorldMapFrame:SetClampedToScreen(false)
				WorldMapFrame:SetPoint("RIGHT", UIParent, "LEFT", -1000, 0)
				HideUIPanel(WorldMapFrame)
				WorldMapFrame:ClearAllPoints()
				WorldMapFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
				WORLDMAP_SETTINGS.size = mapSize

				self.frame:SetScript("OnUpdate", function(_, elapsed)
					self.timer = (self.timer or 0) + elapsed
					if self.timer < 0.2 then return end
					self.timer = 0
					self.frame:SetScript("OnUpdate", nil)

					self:Update()
				end)
			end
		end)
	end,
	UNIT_QUEST_LOG_CHANGED = function(self)
		SetCVar("questPOI", 1)
		self:SetTimer()
		self:Update()
	end,
	ZONE_CHANGED = function(self)
		SetCVar("questPOI", 1)
		self:SetTimer()
		self:Update()
	end,
	ZONE_CHANGED_NEW_AREA = function(self)
		SetCVar("questPOI", 1)
		self:SetTimer()
		self:Update()
	end,
	PLAYER_ENTERING_WORLD = function(self)
		SetCVar("questPOI", 1)
		self:SetTimer()
		self:Update()
	end,
	QUEST_COMPLETE = function(self)
		SetCVar("questPOI", 1)
		self:SetTimer()
		self:Update()
	end,
	QUEST_PROGRESS = function(self)
		SetCVar("questPOI", 1)
		self:SetTimer()
		self:Update()
	end,
	WORLD_MAP_UPDATE = function(self)
		SetCVar("questPOI", 1)
		self:Update()
	end,
	CLOSE_WORLD_MAP = function(self)
		SetCVar("questPOI", 1)
		self:Update()
	end,
	WORLD_MAP_NAME_UPDATE = function(self)
		SetCVar("questPOI", 1)
		self:Update()
	end,
	QUEST_LOG_UPDATE = function(self)
		SetCVar("questPOI", 1)
		self:Update()
	end,
	QUEST_POI_UPDATE = function(self)
		SetCVar("questPOI", 1)
		self:Update()
	end,
	UNIT_QUEST_LOG_CHANGED = function(self)
		SetCVar("questPOI", 1)
		self:Update()
	end,
	QUEST_WATCH_UPDATE = function(self)
		SetCVar("questPOI", 1)
		self:Update()
	end,
	QUEST_ACCEPTED = function(self)
		SetCVar("questPOI", 1)
		self:Update()
	end,
	QUEST_REMOVED = function(self)
		SetCVar("questPOI", 1)
		self:Update()
	end,
	QUEST_FINISHED = function(self)
		SetCVar("questPOI", 1)
		self:Update()
	end,
	QUEST_DETAIL = function(self)
		SetCVar("questPOI", 1)
		self:Update()
	end,
	QUEST_GREETING = function(self)
		SetCVar("questPOI", 1)
		self:Update()
	end,
	QUEST_ITEM_UPDATE = function(self)
		SetCVar("questPOI", 1)
		self:Update()
	end,
	QUEST_AUTOCOMPLETE = function(self)
		SetCVar("questPOI", 1)
		self:Update()
	end
}

SteakMinimap:RegisterModule(Module)
