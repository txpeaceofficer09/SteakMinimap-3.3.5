local Module = {
	parent = SteakMinimap.scrollChild,
	events = {
		"MINIMAP_PING"
	},
	Init = function(self)
		self.parent:EnableMouse(true)

		self.parent:SetScript("OnMouseUp", function(frame, button)
			if button ~= "LeftButton" then return end

			local scale = frame:GetEffectiveScale()
			local x, y = GetCursorPosition()

			x = x / scale - frame:GetLeft()
			y = y / scale - frame:GetBottom()

			x = x / frame:GetWidth()
			y = y / frame:GetHeight()

			if Minimap.PingLocation then
				Minimap:PingLocation(x, y)
			end
		end)
	end,
	MINIMAP_PING = function(self, unit, x, y)
		MinimapPing:ClearAllPoints()
		MinimapPing:SetFrameStrata(self.parent:GetFrameStrata())
		MinimapPing:SetFrameLevel(self.parent:GetFrameLevel()+25)
		MinimapPing:SetParent(self.parent)
		MinimapPing:SetPoint("CENTER", self.parent, "TOPLEFT", x*self.parent:GetWidth(), -y*self.parent:GetHeight())
		MinimapPing:Show()
	end
}

SteakMinimap:RegisterModule(Module)
