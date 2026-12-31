local Module = {
	icons = {},
	size = 8,
	Init = function(self)
		self.parent = SteakMinimap.scrollChild
		self.frame = CreateFrame("Frame", nil, self.parent)

		self.frame:SetAllPoints(self.parent)
		self.frame:SetFrameLevel(self.parent:GetFrameLevel() + 2)
	end,
	OnUpdate = function(self, elapsed)
		local prefix = (GetNumRaidMembers() > 0) and "raid" or "party"
		local count = (prefix == "raid") and GetNumRaidMembers() or GetNumPartyMembers()

		for _, dot in pairs(self.icons) do dot:Hide() end

		for i=1,count do
			local unit = prefix..i

			if not UnitIsUnit(unit, "player") then
				local x, y = GetPlayerMapPosition(unit)

				if x > 0 and y > 0 then
					local dot = self.icons[i]

					if not dot then
						dot = CreateFrame("Frame", nil, self.frame)
						dot:SetSize(self.size, self.size)
						dot.size = self.size

						local icon = dot:CreateTexture(nil, "BACKGROUND")
						icon:SetAllPoints(dot)
						icon:SetTexture("Interface\\AddOns\\SteakMinimap_Units\\unitdot.tga")
						dot.icon = icon

						dot:EnableMouse(true)

						dot:SetScript("OnEnter", function(self)
							if not self.unit or not UnitExists(self.unit) then return end

							GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
							GameTooltip:SetUnit(self.unit)
							GameTooltip:Show()
						end)

						dot:SetScript("OnLeave", function(self) GameTooltip:Hide() end)

						self.icons[i] = dot
					end

					dot:ClearAllPoints()
					dot:SetPoint("CENTER", self.parent, "TOPLEFT", x * self.parent:GetWidth(), -y * self.parent:GetHeight())

					iconIndex = GetRaidTargetIndex(unit)
					isDead = UnitIsDead(unit)
					isOffline = not UnitIsConnected(unit)
					dot.unit = unit

					local _, class = UnitClass(unit)
					local color = RAID_CLASS_COLORS[class] or {r=1, g=1, b=1}

					if isOffline then
						dot.icon:SetTexture("Interface\\CharacterFrame\\Disconnect-Icon")
						--dot.icon:SetTexCood(0, 1, 0, 1)
					elseif isDead then
						--dot.icon:SetTexture("Interface\\Minimap\\POIIcons")
						--dot.icon:SetTexCoord(0.56640625, 0.6328125, 0.00390625, 0.0703125)
						dot.icon:SetTexture("Interface\\AddOns\\SteakMinimap_Units\\skull.tga")
						dot.icon:SetVertexColor(color.r, color.g, color.b)
					elseif iconIndex then
						dot.icon:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcon_"..iconIndex)
						--dot.icon:SetTexCood(0, 1, 0, 1)
						dot.icon:SetVertexColor(1, 1, 1)
					else
						dot.icon:SetTexture("Interface\\AddOns\\SteakMinimap_Units\\unitdot.tga")
						--dot.icon:SetTexCood(0, 1, 0, 1)
						dot.icon:SetVertexColor(color.r, color.g, color.b)
					end

					dot:Show()
				end
			end
		end

	end,
	TexCoord = function(self, object, texture, columns, rows, column, row)
		local width = 1 / columns
		local height = 1 / rows

		object:SetTexture(texture)
		object:SetTexCoord((column-1)*width, column*width, (row-1)*height, row*height)
	end,
}

SteakMinimap:RegisterModule(Module)
