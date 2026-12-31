local Module = {
	parent = SteakMinimap.scrollChild,
	icons = {},
	awaitingHerbLoot = false,
	herbItemIDs = {
		["Peacebloom"]= 2447,
		["Silverleaf"]= 765,
		["Earthroot"] = 2449,
		["Mageroyal"] = 785,
		["Briarthorn"]= 2450,
		["Bruiseweed"]= 2453,
		["Wild Steelbloom"] = 3355,
		["Kingsblood"]= 3356,
		["Grave Moss"]= 3369,
		["Liferoot"]= 3357,
		["Fadeleaf"]= 3818,
		["Khadgar's Whisker"] = 3358,
		["Wintersbite"] = 3819,
		["Stranglekelp"]= 3820,
		["Goldthorn"] = 3821,
		["Firebloom"] = 4625,
		["Sungrass"]= 8838,
		["Arthas' Tears"] = 8836,
		["Blindweed"] = 8839,
		["Ghost Mushroom"]= 8845,
		["Gromsblood"]= 8846,
		["Golden Sansam"] = 13464,
		["Dreamfoil"] = 13463,
		["Mountain Silversage"]= 13465,
		["Plaguebloom"] = 13466,
		["Icecap"]= 13467,
		["Black Lotus"] = 13468,
		["Felweed"] = 22785,
		["Dreaming Glory"]= 22786,
		["Ragveil"] = 22787,
		["Flame Cap"] = 22788,
		["Terocone"]= 22789,
		["Ancient Lichen"]= 22790,
		["Netherbloom"] = 22791,
		["Nightmare Vine"]= 22792,
		["Mana Thistle"]= 22793,
		["Goldclover"]= 36901,
		["Tiger Lily"]= 36904,
		["Talandra's Rose"] = 36907,
		["Lichbloom"] = 36905,
		["Icethorn"]= 36906,
		["Frozen Herb"] = 39970
	},
	events = {
		"VARIABLES_LOADED",
		"UNIT_SPELLCAST_SUCCEEDED",
		"CHAT_MSG_LOOT",
		"PLAYER_ENTERING_WORLD",
		"WORLD_MAP_UPDATE",
		"WORLD_MAP_NAME_UPDATE",
		"ZONE_CHANGED",
		"ZONE_CHANGED_INDOORS",
		"ZONE_CHANGED_NEW_AREA"
	},
	Init = function(self)
		self.frame = CreateFrame("Frame", nil, self.parent)
		self.frame:SetFrameLevel(self.parent:GetFrameLevel() + 1)
		self.frame:SetAllPoints(self.parent)
	end,
	ExtractItem = function(self, msg)
		return msg:match("%[(.+)%]")
	end,
	SaveHerbNode = function(self, herbName)
		if not herbName or not self.awaitingHerbLoot then return end

		SetMapToCurrentZone()
		local mapID = GetCurrentMapAreaID()
		if not mapID or mapID == 0 then return end

		local x, y = GetPlayerMapPosition("player")
		if x == 0 and y == 0 then return end

		SteakHerbDB[mapID] = SteakHerbDB[mapID] or {}

		for _, v in ipairs(SteakHerbDB[mapID]) do
			if v.name == herbName and math.abs(v.x - x) < 0.01 and math.abs(v.y - y) < 0.01 then
				return
			end
		end

		table.insert(SteakHerbDB[mapID], { x = x, y = y, name = herbName })
	end,
	UpdateHerbNodes = function(self)
	    if not self.frame or not self.parent then return end

	    local mapID = GetCurrentMapAreaID()

		--[[
	    if not mapID or mapID == 0 then
	        SetMapToCurrentZone()
	        mapID = GetCurrentMapAreaID()
	    end
		]]

	    if not mapID or mapID == 0 then return end

	    local herbs = SteakHerbDB and SteakHerbDB[mapID]

	    for _, icon in ipairs(self.icons) do
	        icon:Hide()
	    end

	    if not herbs then return end

	    local mapW = self.parent:GetWidth()
	    local mapH = self.parent:GetHeight()

	    if mapW <= 0 or mapH <= 0 then
	        return
	    end

	    for i, v in ipairs(herbs) do
	        local icon = self.icons[i]

	        if not icon then
	            --icon = CreateFrame("Button", nil, self.frame)
				icon = CreateFrame("Button", nil, self.parent)
	            icon:SetSize(12, 12)
				icon.size = 12
	            --icon:SetFrameStrata("HIGH")
				icon:SetFrameStrata(self.parent:GetFrameStrata())
	            --icon:SetFrameLevel(self.frame:GetFrameLevel() + 5)
				icon:SetFrameLevel(self.parent:GetFrameLevel() + 1)

	            local tex = icon:CreateTexture(nil, "ARTWORK")
	            tex:SetAllPoints(icon)

	            --local iconPath = "Interface\\AddOns\\SteakMinimap_Herbs\\Herb\\" .. v.name:gsub("'", ""):gsub("%s+", "_"):lower() .. ".tga"
				local iconPath = GetItemIcon(self.herbItemIDs[v.name])

	            tex:SetTexture(iconPath)

	            -- Temporary fallback if the custom texture cannot be loaded.
	            if not tex:GetTexture() then
	                tex:SetTexture("Interface\\MINIMAP\\TRACKING\\ObjectHerb.blp")
	            end

	            icon.tex = tex

	            icon.text = SteakMinimap:CreateFont(icon, 7)
	            icon.text:SetPoint("TOP", icon, "BOTTOM", 0, -2)
	            icon.text:Hide()

	            icon:SetScript("OnEnter", function(button)
	                button.text:Show()
	            end)

	            icon:SetScript("OnLeave", function(button)
	                button.text:Hide()
	            end)

	            self.icons[i] = icon
	        end

	        icon:ClearAllPoints()

	        --icon:SetPoint("CENTER", self.frame, "TOPLEFT", v.x * mapW, -v.y * mapH)
			icon:SetPoint("CENTER", self.parent, "TOPLEFT", v.x * mapW, -v.y * mapH)

	        icon.text:SetText(v.name)
	        icon:Show()
	    end
	end,
	VARIABLES_LOADED = function(self)
		SteakHerbDB = SteakHerbDB or {}
	end,
	UNIT_SPELLCAST_SUCCEEDED = function(self, unit, spellName, spellRank)
		if unit == "player" and spellName == "Herb Gathering" then
			self.awaitingHerbLoot = true

			self.frame:SetScript("OnUpdate", function(_, elapsed)
				self.timer = (self.timer or 0) + elapsed
				if self.timer < 0.5 then return end
				self.timer = 0

				self.awaitingHerbLoot = false
			end)
		end
	end,
	CHAT_MSG_LOOT = function(self, msg)
		local herb = self:ExtractItem(msg)

		if not herb then return end

		if herb:match("Lotus$") then return end
		if herb:match("^Crystallized") then return end

		self:SaveHerbNode(herb)
		self:UpdateHerbNodes()
	end,
	PLAYER_ENTERING_WORLD = function(self)
		self:UpdateHerbNodes()
	end,
	WORLD_MAP_UPDATE = function(self)
		self:UpdateHerbNodes()
	end,
	WORLD_MAP_NAME_UPDATE = function(self)
		self:UpdateHerbNodes()
	end,
	ZONE_CHANGED = function(self)
		self:UpdateHerbNodes()
	end,
	ZONE_CHANGED_INDOORS = function(self)
		self:UpdateHerbNodes()
	end,
	ZONE_CHANGED_NEW_AREA = function(self)
		self:UpdateHerbNodes()
	end
}

SteakMinimap:RegisterModule(Module)
