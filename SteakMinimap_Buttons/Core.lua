	local Module = {
		maxColumns = 10, -- maxRows 6
		parent = SteakMinimap.scrollFrame,
		border = SteakMinimap.frame,
		containers = {
			Minimap,
			MinimapCluster,
			MinimapBackdrop
		},
		hideThese = {
			MinimapCluster,
			MinimapBackdrop,
			TimeManagerClockButton,
			MinimapZoomOut,
			MinimapZoomIn,
			MiniMapWorldMapButton,
			MinimapZoneTextButton,
			GameTimeFrame
		},
		priority = {
			MiniMapMailFrame,
			MiniMapTrackingButton,
			MiniMapLFGFrame,
			MiniMapBattlefieldFrame
		},
		hidden = {},
		buttons = {},
		Init = function(self)
			self.frame = CreateFrame("Frame", "SteakMinimapButtons", self.border)

			--self.frame:SetSize(50, 50)
			self.frame:SetPoint("BOTTOMRIGHT", self.border, "TOPRIGHT", 0, 4)
			self.frame:SetPoint("BOTTOMLEFT", self.border, "TOPLEFT", 0, 4)
			self.frame:SetFrameStrata("HIGH")
			--self.frame:SetFrameLevel(self.frame:GetFrameLevel() + 30)

			--[[
			self.ToggleMap = SteakMinimap.ToggleMap
			SteakMinimap.ToggleMap = function(_)
				self.ToggleMap(SteakMinimap)

				if SteakMinimap.currentView or "mini" == "full" then
					self.frame:SetFrameStrata("DIALOG")
					self.frame:SetFrameLevel(100)
				else
					self.frame:SetFrameStrata("HIGH")
					self.frame:SetFrameLevel(25)
				end
			end)
			]]

			local _, class = UnitClass("player")
			local borderColor = RAID_CLASS_COLORS[class]

			self.frame:SetBackdrop( { bgFile = "Interface\\DialogFrame\\UI-DialogBox-BackGround-Dark", edgeFile = "Interface\\Buttons\\WHITE8X8", tile = true, tileSize = 32, edgeSize = 1, insets = { left = 1, right = 1, top = 1, bottom = 1 } } )
			self.frame:SetBackdropBorderColor(borderColor.r, borderColor.g, borderColor.b, 1)

			Minimap:SetParent(UIParent)

			for _, frame in pairs(self.hideThese) do
				frame:SetParent(UIParent)
				self:HideFrame(frame)
			end

			WatchFrame:SetParent(UIParent)
			WatchFrame:ClearAllPoints()
			WatchFrame:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -20, -20)
		end,
		OnUpdate = function(self, elapsed)
			if LFGSearchStatus then
				LFGSearchStatus:ClearAllPoints()
				LFGSearchStatus:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
			end

			--self.OnUpdate = nil

			self.timer = (self.timer or 0) + elapsed
			if self.timer < 0.2 then return end
			self.timer = 0

			self:Update()
		end,
		PLAYER_ENTERING_WORLD = function(self)
			self:Update()
		end,
		Contains = function(self, tbl, value)
			for _, v in ipairs(tbl) do
				if v == value then
					return true
				end
			end

			return false
		end,
		IsQuestieFrame = function(self, frame)
			local name = frame:GetName()

			return name and name:match("^Questie") ~= nil
		end,
		IsGathererFrame = function(self, frame)
			local name = frame:GetName()

			return name and name:match("^GatherNote") ~= nil
		end,
		HideFrame = function(self, frame)
			if not frame then return end

			if not self.hidden[frame] then
				self.hidden[frame] = true

				frame:HookScript("OnShow", function(self) self:Hide() end)
			end

			frame:Hide()
		end,
		GetMaxSize = function(self, tbl)
			local w, h = 0, 0

			for _, button in pairs(tbl) do
				local w2, h2 = button:GetSize()

				if w2 > w then w = w2 end
				if h2 > h then h = h2 end
			end

			if h > w then w = h end

			return w
		end,
		RegisterButton = function(self, button)
			if not self:Contains(self.buttons, button) then
				table.insert(self.buttons, button)
			end
		end,
		CollectChildren = function(self, parent)
			if not parent then return end

			local children = { parent:GetChildren() }

			for _, child in pairs(children) do
				if self:Contains(self.hideThese, child) then
					child:SetParent(UIParent)
					self:HideFrame(child)
				elseif self:IsDifficultyFrame(child) then
					self:MoveDifficulty(child)
				elseif child:GetName() ~= nil and child ~= MinimapPing and not self:IsQuestieFrame(child) and not self:IsGathererFrame(child) and not self:Contains(self.containers, child) then
					self:RegisterButton(child)
				end
			end
		end,
		IsDifficultyFrame = function(self, frame)
			if not frame then return false end

			local name = frame:GetName()

			return name == "GuildInstanceDifficulty" or name == "MiniMapInstanceDifficulty"
		end,
		MoveDifficulty = function(self, frame)
			if not frame or type(frame.SetParent) ~= "function" then return end

			frame:SetParent(self.parent)
			frame:SetFrameStrata(self.parent:GetFrameStrata())
			frame:SetFrameLevel(self.parent:GetFrameLevel() + 2)
			frame:ClearAllPoints()
			frame:SetPoint("TOPRIGHT", self.parent, "TOPRIGHT", 0, 0)
		end,
		Update = function(self)
			for _, frame in ipairs({"GuildInstanceDifficulty", "MiniMapInstanceDifficulty"}) do
				self:MoveDifficulty(frame)
			end

			self:CollectChildren(Minimap)
			self:CollectChildren(MinimapCluster)
			self:CollectChildren(MinimapBackdrop)

			local buttons = {}

			for _, button in pairs(self.buttons) do
				if button:IsShown() and button ~= GatherMiniNoteUpdateFrame and not self:IsDifficultyFrame(button) then
					if self:Contains(self.priority, button) then
						table.insert(buttons, 1, button)
					else
						table.insert(buttons, button)
					end
				end
			end

			local x, y = 0, 0

			local size = self:GetMaxSize(buttons)

			for i, button in ipairs(buttons) do
				button:ClearAllPoints()
				button:SetParent(self.frame)
				button:SetFrameStrata(self.frame:GetFrameStrata())
				button:SetFrameLevel(self.frame:GetFrameLevel()+1)

				if i % self.maxColumns == 1 and i ~= 1 then
					x = 0
					y = y + size
				end

				button:SetPoint("BOTTOMRIGHT", self.frame, "BOTTOMRIGHT", -x, y)

				x = x + size
			end

			local visibleCount = 0

			for i, button in ipairs(buttons) do
				if button:IsVisible() and button:GetName() ~= nil then visibleCount = visibleCount + 1 end
				--print(button:GetName() or "nil", button:IsVisible(), i)
			end

			local rows = math.ceil(visibleCount / self.maxColumns)

			--self.frame:SetHeight(y + size)
			self.frame:SetHeight(rows > 0 and rows * size or size)
		end
	}

	SteakMinimap:RegisterModule(Module)
