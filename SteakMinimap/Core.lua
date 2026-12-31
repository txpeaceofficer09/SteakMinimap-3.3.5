SteakMinimap = {
	--hotKey = "SHIFT-M",
	hotKey = "M",
	mapWidth = 1002,
	mapHeight = 662,
	textureWidth = 256,
	textureHeight = 256,
	mmWidth = 330, --312
	mmHeight = 220,
	tiles = {},
	modules = {},
	events = {
		"PLAYER_ENTERING_WORLD",
		"WORLD_MAP_UPDATE",
		"ZONE_CHANGED",
		"ZONE_CHANGED_INDOORS",
		--"WORLD_MAP_NAME_UPDATE",
		"ZONE_CHANGED_NEW_AREA"
	},
	currentMap = {},
	--overlays = {},
	Settings = {
		[493] = {
			["mini"] = {
				["size"] = 60,
				["scale"] = 1,
				["alpha"] = 0,
				["zoom"] = 1
			},
			["full"] = {
				["size"] = 60,
				["scale"] = 1,
				["alpha"] = 0,
				["zoom"] = 1
			}
		},
		[496] = {
			["mini"] = {
				["size"] = 90,
				["scale"] = 1.4,
				["alpha"] = 0,
				["zoom"] = 1
			},
			["full"] = {
				["size"] = 60,
				["scale"] = 1,
				["alpha"] = 0,
				["zoom"] = 1
			}
		},
		[505] = {
			["mini"] = {
				["size"] = 220,
				["scale"] = 0.75,
				["alpha"] = 0,
				["zoom"] = 1
			},
			["full"] = {
				["size"] = 220,
				["scale"] = 1,
				["alpha"] = 0,
				["zoom"] = 1
			}
		},
		[511] = {
			["mini"] = {
				["size"] = 150,
				["scale"] = 1,
				["alpha"] = 0,
				["zoom"] = 1
			},
			["full"] = {
				["size"] = 150,
				["scale"] = 1,
				["alpha"] = 0,
				["zoom"] = 1
			}
		},
		[522] = {
			["mini"] = {
				["size"] = 165,
				["scale"] = 1.4,
				["alpha"] = 0,
				["zoom"] = 1
			},
			["full"] = {
				["size"] = 200,
				["scale"] = 1,
				["alpha"] = 1,
				["zoom"] = 1
			}
		},
		[525] = {
			["mini"] = {
				["size"] = 165,
				["scale"] = 1.4,
				["alpha"] = 0,
				["zoom"] = 1
			},
			["full"] = {
				["size"] = 200,
				["scale"] = 1,
				["alpha"] = 1,
				["zoom"] = 1
			}
		},
		[531] = {
			["mini"] = {
				["size"] = 165,
				["scale"] = 1.4,
				["alpha"] = 0,
				["zoom"] = 1
			},
			["full"] = {
				["size"] = 200,
				["scale"] = 1,
				["alpha"] = 1,
				["zoom"] = 1
			}
		}
	},
	Minimap = Minimap,
	--Minimap = CreateFrame("Minimap", nil, self.MinimapParent),
	Init = function(self)
		self.frame = CreateFrame("Frame", nil, UIParent)
		self.scrollFrame = CreateFrame("ScrollFrame", nil, self.frame)
		self.scrollChild = CreateFrame("Frame", nil, self.scrollFrame)
		self.playerArrow = CreateFrame("Frame", nil, self.scrollChild)

		self.toggleButton = CreateFrame("Button", "SteakMinimapToggleButton", UIParent)
		self.toggleButton:SetScript("OnClick", function(_, button)
			self:ToggleMap()
		end)

		SetOverrideBindingClick(self.frame, true, self.hotKey, "SteakMinimapToggleButton")

		self.scrollFrame:EnableKeyboard(false)
		self.scrollFrame:EnableMouse(true)
		self.scrollFrame:EnableMouseWheel(true)

		self.frame:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", 0, 20)
		self.frame:SetSize(self.mmWidth, self.mmHeight)

		self.scrollFrame:SetPoint("TOPLEFT", self.frame, "TOPLEFT", 1, -1)
		self.scrollFrame:SetPoint("BOTTOMRIGHT", self.frame, "BOTTOMRIGHT", -1, 1)

		self.MinimapParent = CreateFrame("Frame", nil, UIParent, "SecureHandlerStateTemplate")
		RegisterStateDriver(self.MinimapParent, "visibility", "[nocombat,noparty,noraid] show; hide")

		--self.MinimapParent:SetFrameStrata("TOOLTIP")
		--self.Minimap:SetFrameStrata("TOOLTIP")
		--self.MinimapParent:SetFrameLevel(50)

		self.Minimap:EnableMouse(false)
		self.Minimap:SetClassBlipTexture("Interface\\AddOns\\SteakMinimap\\transparent.tga")

		self.MinimapParent:SetFrameStrata(self.scrollChild:GetFrameStrata())
		self.Minimap:SetFrameStrata(self.MinimapParent:GetFrameStrata())
		self.MinimapParent:SetFrameLevel(self.scrollChild:GetFrameLevel()+1)
		self.Minimap:SetFrameLevel(self.MinimapParent:GetFrameLevel()+1)

		self.MinimapParent:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", 0, 20)
		self.MinimapParent:SetSize(self.mmWidth, self.mmHeight)

		self.Minimap:SetParent(self.MinimapParent)
		self.Minimap:ClearAllPoints()
		self.Minimap:SetSize(135, 135)
		self.Minimap:SetAlpha(1)
		self.Minimap:Show()

		local _, class = UnitClass("player")
		local borderColor = RAID_CLASS_COLORS[class]

		self.frame:SetBackdrop( { bgFile = "Interface\\DialogFrame\\UI-DialogBox-BackGround-Dark", edgeFile = "Interface\\Buttons\\WHITE8X8", tile = true, tileSize = 32, edgeSize = 1, insets = { left = 1, right = 1, top = 1, bottom = 1 } } )
		self.frame:SetBackdropBorderColor(borderColor.r, borderColor.g, borderColor.b, 1)

		self.scrollFrame:SetFrameStrata("HIGH")
		self.scrollFrame:SetFrameLevel(25)

		self.scrollChild:SetSize(self.mapWidth, self.mapHeight)
		self.scrollFrame:SetScrollChild(self.scrollChild)

		for i=1,12,1 do
			local t = self.scrollChild:CreateTexture(nil, "ARTWORK")
			t:SetSize(self.textureWidth, self.textureHeight)
			table.insert(self.tiles, t)

			if i == 1 then
				t:SetPoint("TOPLEFT", self.scrollChild, "TOPLEFT", 0, 0)
			elseif i == 5 then
				t:SetPoint("TOPLEFT", self.tiles[1], "BOTTOMLEFT", 0, 0)
			elseif i == 9 then
				t:SetPoint("TOPLEFT", self.tiles[5], "BOTTOMLEFT", 0, 0)
			else
				t:SetPoint("LEFT", self.tiles[i-1], "RIGHT", 0, 0)
			end
		end

		self.scrollChild:SetBackdrop( { bgFile = "Interface\\DialogFrame\\UI-DialogBox-BackGround-Dark", edgeFile = nil, tile = true, tileSize = 32, edgeSize = 0, insets = { left = 0, right = 0, top = 0, bottom = 0 } } )

		self.playerArrow:SetSize(64, 64)
		self.playerArrow:SetFrameLevel(self.scrollChild:GetFrameLevel() + 250)

		self.playerArrowTexture = self.playerArrow:CreateTexture(nil, "OVERLAY")
		self.playerArrowTexture:SetAllPoints(self.playerArrow)
		self.playerArrowTexture:SetTexture("Interface\\AddOns\\SteakMinimap\\Default.tga")

		for _, event in ipairs(self.events) do
			self.scrollFrame:RegisterEvent(event)
		end

		self.scrollFrame:SetScript("OnEvent", function(_, event, ...)
			--print(event, ...)
			if self[event] then
				self[event](self, ...)
			end
		end)

		self.scrollFrame:SetScript("OnUpdate", function(_, elapsed)
			self:UpdateMapPos()

			if self.textureUpdateDelay then
				self.textureUpdateDelay = self.textureUpdateDelay - elapsed

				if self.textureUpdateDelay <= 0 then
					self.textureUpdateDelay = nil
					self:UpdateTextures()
				end
			end
		end)

		self.scrollFrame:SetScript("OnMouseWheel", function(_, delta)
			if self.currentView or "mini" == "full" then return end

			if delta > 0 then
				--self.scrollChild:SetScale(math.min(self.scrollChild:GetScale()+0.05, 2))
				self:SetScale(math.min(self.scrollChild:GetScale()+0.05, 2))
			else
				--self.scrollChild:SetScale(math.max(self.scrollChild:GetScale()-0.05, 0.4))
				self:SetScale(math.max(self.scrollChild:GetScale()-0.05, 0.4))
			end

			--[[
			for _, module in ipairs(self.modules) do
				if module.icons then
					self:UpdateScale(module.icons)
				end
			end
			]]
		end)

		self.frame:SetScript("OnUpdate", function(_, elapsed)
			for _, module in ipairs(self.modules) do
				if module.OnUpdate then
					module:OnUpdate(elapsed)
				end
			end
		end)

		self.frame:SetScript("OnEvent", function(_, event, ...)
			for _, module in ipairs(self.modules) do
				if module[event] then
					module[event](module, ...)
				end
			end
		end)

		self.lastScrollX = 0
		self.lastScrollY = 0

		SetMapToCurrentZone()
		self:QueueTextureUpdate()
	end,
	UpdateMinimap = function(self)
		local mapID = GetCurrentMapAreaID() or 0
		local settings = self.Settings[mapID] or {}
		local view = self.currentView or "mini"
		settings = settings[view] or {}

		self:SetScale(settings.scale or 1)
		self.Minimap:SetSize(settings.size or 220, settings.size or 220)
		self.Minimap:SetZoom(settings.zoom or 3)
		self.Minimap:SetAlpha(settings.alpha or 1)

		if self.Minimap:GetFrameStrata() ~= "HIGH" then
			self.Minimap:SetFrameStrata("HIGH")
			self.Minimap:SetFrameLevel(self.frame:GetFrameLevel() + 25)
		end
	end,
	SetScale = function(self, scale)
		self.scrollChild:SetScale(scale)

		for _, module in ipairs(self.modules) do
			if module.icons then
				self:UpdateScale(module.icons)
			end
		end

		local parentScale = self.scrollChild:GetEffectiveScale()
		local uiScale = UIParent:GetEffectiveScale()
		local scale = uiScale / parentScale

		self.playerArrow:SetSize(64 * scale, 64 * scale)
	end,
	QueueTextureUpdate = function(self)
		self.textureUpdateDelay = 0.25
	end,
	MoveMinimap = function(self)
		Minimap:SetPoint("CENTER", UIParent, "BOTTOMRIGHT", -165, 127)
		Minimap:SetFrameStrata("DIALOG")
		Minimap:SetAlpha(0)
		Minimap:SetSize(135, 135)
	end,
	IsInCity = function(self)
		local channels = { GetChannelList() }

		for i=1, #channels, 2 do
			local id, name = channels[i], channels[i+1]

			if name:find("Trade") then return true end
		end

		return false
	end,
	CheckMap = function(self)
		local mapFileName, textureHeight, textureWidth = GetMapInfo()
		local dungeonLevel = GetCurrentMapDungeonLevel()
		local mapID = GetCurrentMapAreaID()
		local continent = GetCurrentMapContinent()

		if self.currentMap.mapID or 0 == mapID and self.currentMap.dungeonLevel or 0 == dungeonLevel then return end

		mapFileName = mapFileName or continent == WORLDMAP_COSMIC_ID and "Cosmic" or "World"

		self.currentMap.mapFileName = mapFileName
		self.currentMap.textureHeight = textureHeight
		self.currentMap.textureWidth = textureWidth
		self.currentMap.mapID = mapID
		self.currentMap.prefix = IsInInstance() and "Interface\\WorldMap\\" or "Interface\\AddOns\\SteakMinimap\\WorldMap\\"
		self.currentMap.dungeonTerrainMap = DungeonUsesTerrainMap()
		self.currentMap.dungeonLevel = self.currentMap.dungeonTerrainMap and dungeonLevel - 1 or dungeonLevel

		self:QueueTextureUpdate()
	end,
	UpdateTextures = function(self)
		--[[
		local mapFileName, textureHeight, textureWidth = GetMapInfo()
		local dungeonLevel = GetCurrentMapDungeonLevel()

		if DungeonUsesTerrainMap() then dungeonLevel = dungeonLevel - 1 end

		if not mapFileName then
			if GetCurrentMapContinent() == WORLDMAP_COSMIC_ID then
				mapFileName = "Cosmic"
			else
				mapFileName = "World"
			end
		end

		local prefix = IsInInstance() and "Interface\\WorldMap\\" or "Interface\\AddOns\\SteakMinimap\\WorldMap\\"
		]]

		local prefix = self.currentMap.prefix
		local mapFileName = self.currentMap.mapFileName
		local dungeonLevel = tonumber(self.currentMap.dungeonLevel or 0)

		for i=1, NUM_WORLDMAP_DETAIL_TILES, 1 do
			if dungeonLevel > 0 then
				self.tiles[i]:SetTexture(prefix..mapFileName.."\\"..mapFileName..dungeonLevel.."_"..i)
			else
				self.tiles[i]:SetTexture(prefix..mapFileName.."\\"..mapFileName..i)
			end
		end
	end,
	UpdateScale = function(self, icons)
		local parentScale = self.scrollChild:GetEffectiveScale()
		local uiScale = UIParent:GetEffectiveScale()
		local scale = uiScale / parentScale

		for _, icon in ipairs(icons) do
			icon:SetSize(icon.size or 16 * scale, icon.size or 16 * scale)
		end
	end,
	ToggleMap = function(self)
		self.currentView = self.currentView or "mini"

		self.frame:ClearAllPoints()
		self.MinimapParent:ClearAllPoints()

		if self.currentView == "full" then
			self.frame:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", 0, 20)
			self.frame:SetSize(self.mmWidth, self.mmHeight)
			self.currentView = "mini"
			--self.frame:SetFrameStrata("HIGH")
			--self.MinimapParent:SetFrameStrata("TOOLTIP")
			--self.Minimap:SetFrameStrata("TOOLTIP")
			self.MinimapParent:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", 0, 20)
			self.MinimapParent:SetSize(self.mmWidth, self.mmHeight)
		else
			self.frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
			self.frame:SetSize(self.mapWidth, self.mapHeight)
			self.currentView = "full"
			--self.frame:SetFrameStrata("HIGH")
			--self.MinimapParent:SetFrameStrata("TOOLTIP")
			--self.Minimap:SetFrameStrata("TOOLTIP")
			self.MinimapParent:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
			self.MinimapParent:SetSize(self.mapWidth, self.mapHeight)
		end

		self.lastScrollX = 0
		self.lastScrollY = 0

		SetMapToCurrentZone()
		--self:QueueTextureUpdate()
		self:CheckMap()
	end,
	UpdateMapPos = function(self)
		local unitX, unitY = GetPlayerMapPosition("player")

		if unitX == 0 and unitY == 0 then
			self.playerArrow:Hide()
			return
		end

		self.playerArrow:Show()

		local facing = GetPlayerFacing()

		if facing then self.playerArrowTexture:SetRotation(facing) end

		local mapWidth = self.scrollChild:GetWidth()
		local mapHeight = self.scrollChild:GetHeight()
		local currentScale = self.scrollChild:GetScale()

		--local scrollX = ((unitX * mapWidth * currentScale) - (self.scrollFrame:GetWidth() / 2)) / currentScale
		--local scrollY = ((unitY * mapHeight * currentScale) - (self.scrollFrame:GetHeight() / 2)) / currentScale

		local scrollX = ((unitX * mapWidth * currentScale) - (self.scrollFrame:GetWidth() / 2)) / currentScale
		local scrollY = ((unitY * mapHeight * currentScale) - (self.scrollFrame:GetHeight() / 2)) / currentScale

		self.playerArrow:SetPoint("CENTER", self.scrollChild, "TOPLEFT", unitX * mapWidth, -unitY * mapHeight)

		self.Minimap:ClearAllPoints()
		self:UpdateMinimap()

		if self.currentView == "full" then
			self.scrollFrame:SetHorizontalScroll(0)
			self.scrollFrame:SetVerticalScroll(0)
			self.Minimap:SetPoint("CENTER", self.MinimapParent, "TOPLEFT", unitX * mapWidth, -unitY * mapHeight)
			return
		end

		self.Minimap:SetPoint("CENTER", self.MinimapParent, "CENTER", 0, 0)

		if math.abs(scrollX - (self.lastScrollX or 0)) > 0.001 then
			self.scrollFrame:SetHorizontalScroll(scrollX)
			self.lastScrollX = scrollX
		end

		if math.abs(scrollY - (self.lastScrollY or 0)) > 0.001 then
			self.scrollFrame:SetVerticalScroll(scrollY)
			self.lastScrollY = scrollY
		end
	end,
	PLAYER_ENTERING_WORLD = function(self)
		self.lastScrollX = 0
		self.lastScrollY = 0

		SetMapToCurrentZone()
		--self:QueueTextureUpdate()
		self:CheckMap()
		--self:UpdateTextures()
		--self:MoveMinimap()
	end,
	WORLD_MAP_UPDATE = function(self)
		self:CheckMap()
		--self:UpdateTextures()
		--self:MoveMinimap()
	end,
	ZONE_CHANGED = function(self)
		self.lastScrollX = 0
		self.lastScrollY = 0

		SetMapToCurrentZone()
		--self:QueueTextureUpdate()
		self:CheckMap()
	end,
	ZONE_CHANGED_INDOORS = function(self)
		self.lastScrollX = 0
		self.lastScrollY = 0

		SetMapToCurrentZone()
		--self:QueueTextureUpdate()
		self:CheckMap()
	end,
	WORLD_MAP_NAME_UPDATE = function(self)
		self:CheckMap()
		--self:UpdateTextures()
	end,
	ZONE_CHANGED_NEW_AREA = function(self)
		self.lastScrollX = 0
		self.lastScrollY = 0

		SetMapToCurrentZone()
		--self:QueueTextureUpdate()
		self:CheckMap()
	end,
	RegisterModule = function(self, module)
		if not module then return end

		table.insert(self.modules, module)

		if module.events then
			for _, event in ipairs(module.events) do
				self.frame:RegisterEvent(event)
			end
		end

		if module.Init then
			module.Init(module)
		end

		-- Call certain module functions that may not be fired on initial load because the event was triggered before the module loaded.
		for _, func in ipairs({"PLAYER_LOGIN", "PLAYER_ENTERING_WORLD"}) do
			if module[func] then
				module[func](module)
			end
		end

		--[[
		if module.PLAYER_LOGIN then
			module.PLAYER_LOGIN(module)
		end

		if module.PLAYER_ENTERING_WORLD then
			module.PLAYER_ENTERING_WORLD(module)
		end
		]]
	end,
	CreateFont = function(self, frame, size)
		local text = frame:CreateFontString(nil, "OVERLAY")

		text:SetFont("Interface\\AddOns\\SteakMinimap\\Audiowide-Regular.ttf", size or 10, "OUTLINE")

		return text
	end
}

SteakMinimap:Init()
