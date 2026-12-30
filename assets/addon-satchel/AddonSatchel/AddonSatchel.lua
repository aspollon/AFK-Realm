-- Addon Satchel: the minimap buttons of all add-ons in one bag. A click on the bag opens a small drawer with them; an
-- Alt-click on a button takes it out to the map or puts it back. The buttons stay the add-ons' own: only their place
-- changes, so everything they do and say keeps working. The game's own buttons are left alone.
local CELL, COLUMNS, PAD = 38, 5, 12
local known, order = {}, {}      -- button -> what it was before; in the order they were found
local raw = getmetatable(CreateFrame("Button")).__index   -- the real methods, below the ones laid over a button
local db = { pinned = {} }

local satchel = CreateFrame("Button", "AddonSatchelButton", Minimap)
local drawer = CreateFrame("Frame", "AddonSatchelDrawer", UIParent)

-- ---- which buttons ------------------------------------------------------------------------------------------------
-- the game's own, and marks that belong to a spot on the map
local LEAVE = { "^MiniMap", "^MinimapZoom", "^MinimapBackdrop", "^GameTime", "^TimeManager", "^HelpOpen", "^QueueStatus", "^Ascension",
  "^HearthboundNight", "^AddonSatchel", "Pin%d*$", "Note%d*$", "Node%d*$", "POI" }

local function Border(f)
  for _, r in ipairs({ f:GetRegions() }) do
    local file = r.GetTexture and r:GetTexture()
    if type(file) == "string" and file:lower():find("minimap-trackingborder", 1, true) then return r end
  end
end

local function Fits(f)
  local name = f:GetName()
  if not name or f:GetObjectType() ~= "Button" or f:IsProtected() then return false end
  for _, p in ipairs(LEAVE) do if name:find(p) then return false end end
  return f.hbRing or name:find("^LibDBIcon") or Border(f) or name:find("MinimapButton") or name:find("MinimapIcon")
end

-- ---- in and out ---------------------------------------------------------------------------------------------------
local Layout

-- the ring of the Hearthbound interface; it looks for buttons on the map only, so one in the bag gets it here
local function Ring(f)
  local HB = HearthboundUI
  if not (HB and HB.MEDIA) or f.hbRing then return end
  local border = Border(f)
  if not border then return end
  border:SetTexture(nil)
  local r = f:CreateTexture(nil, "OVERLAY")
  r:SetTexture(HB.MEDIA .. "RoundRing")
  r:SetPoint("CENTER", f.icon or _G[f:GetName() .. "Icon"] or f, "CENTER")
  local s = math.max(f:GetWidth(), 20) * 1.05
  r:SetSize(s, s)
  f.hbRing = r
end

local function PutIn(f)
  local was = known[f]
  if was.inside then return end
  was.inside = true
  was.parent, was.strata, was.level, was.alpha = f:GetParent(), f:GetFrameStrata(), f:GetFrameLevel(), f:GetAlpha()
  was.points = {}
  for i = 1, f:GetNumPoints() do was.points[i] = { f:GetPoint(i) } end
  was.dragStart, was.dragStop = f:GetScript("OnDragStart"), f:GetScript("OnDragStop")
  f:SetScript("OnDragStart", nil)
  -- an add-on that sets its button back to the rim is heard later, when the button goes back there
  f.ClearAllPoints = function() wipe(was.points) end
  f.SetPoint = function(_, ...) was.points[#was.points + 1] = { ... } end
  raw.SetParent(f, drawer)
  raw.SetFrameStrata(f, "DIALOG")
  raw.SetFrameLevel(f, drawer:GetFrameLevel() + 5)
  Ring(f)
end

local function TakeOut(f)
  local was = known[f]
  if not was.inside then return end
  was.inside = nil
  f.ClearAllPoints, f.SetPoint = nil, nil
  raw.SetParent(f, was.parent or Minimap)
  raw.SetFrameStrata(f, was.strata)
  raw.SetFrameLevel(f, was.level)
  f:SetAlpha(was.alpha)
  f:ClearAllPoints()
  if #was.points == 0 then was.points[1] = { "CENTER", Minimap, "CENTER", -80, 0 } end
  for _, p in ipairs(was.points) do f:SetPoint(unpack(p)) end
  f:SetScript("OnDragStart", was.dragStart)
  f:SetScript("OnDragStop", was.dragStop)
end

local function Sort(f)
  if db.off or db.pinned[f:GetName()] then TakeOut(f) else PutIn(f) end
end

local function Know(f)
  known[f] = {}
  order[#order + 1] = f
  local click = f:GetScript("OnClick")
  f:SetScript("OnClick", function(self, ...)
    if IsAltKeyDown() and not db.off then
      db.pinned[self:GetName()] = not db.pinned[self:GetName()] or nil
      GameTooltip:Hide()
      Sort(self)
      Layout()
    elseif click then
      return click(self, ...)
    end
  end)
end

local function Collect()
  for _, home in ipairs({ Minimap, MinimapBackdrop or false }) do
    if home then
      for _, f in ipairs({ home:GetChildren() }) do
        if not known[f] and Fits(f) then Know(f) end
      end
    end
  end
  for _, f in ipairs(order) do Sort(f) end
  Layout()
end

-- ---- the drawer ---------------------------------------------------------------------------------------------------
drawer:SetFrameStrata("DIALOG")
drawer:SetClampedToScreen(true)
drawer:EnableMouse(true)
drawer:Hide()
tinsert(UISpecialFrames, "AddonSatchelDrawer")
local empty = drawer:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
empty:SetPoint("CENTER")
empty:SetText("All buttons are on the map.")

local function Dress()
  if drawer.dressed then return end
  drawer.dressed = true
  local HB = HearthboundUI
  if HB and HB.Nine9 and pcall(HB.Nine9, drawer, "Tooltip", 14, 0.0504, 0.18, "BACKGROUND", 2) then return end
  drawer:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile = true, tileSize = 16, edgeSize = 16, insets = { left = 4, right = 4, top = 4, bottom = 4 } })
  drawer:SetBackdropColor(0.07, 0.05, 0.03, 0.95)
  drawer:SetBackdropBorderColor(0.7, 0.55, 0.3)
end

local seen
function Layout()
  local n, any = 0, #order > 0
  for _, f in ipairs(order) do if known[f].inside and f:IsShown() then n = n + 1 end end
  local columns, i = math.min(math.max(n, 1), COLUMNS), 0
  local rows = math.max(1, math.ceil(n / COLUMNS))
  for _, f in ipairs(order) do
    if known[f].inside and f:IsShown() then
      raw.ClearAllPoints(f)
      raw.SetPoint(f, "CENTER", drawer, "TOPLEFT", PAD + CELL * (i % COLUMNS + 0.5), -PAD - CELL * (math.floor(i / COLUMNS) + 0.5))
      f:SetAlpha(1)   -- some interfaces fade the buttons on the map
      i = i + 1
    end
  end
  seen = n
  if n == 0 then empty:Show() else empty:Hide() end
  drawer:SetSize(n == 0 and 200 or columns * CELL + 2 * PAD, rows * CELL + 2 * PAD)
  if any and not db.off then satchel:Show() else satchel:Hide() drawer:Hide() end
end

local function Open()
  Dress()
  Collect()
  drawer:ClearAllPoints()
  -- towards the middle of the screen, whichever corner the map is in
  local x, y = satchel:GetCenter()
  local s = satchel:GetEffectiveScale() / UIParent:GetEffectiveScale()
  local right, top = (x or 0) * s > UIParent:GetWidth() / 2, (y or 0) * s > UIParent:GetHeight() / 2
  drawer:SetPoint((top and "TOP" or "BOTTOM") .. (right and "RIGHT" or "LEFT"), satchel, (top and "BOTTOM" or "TOP") .. (right and "LEFT" or "RIGHT"))
  drawer.away, drawer.tick = 0, 0
  drawer:Show()
end

drawer:SetScript("OnUpdate", function(self, passed)
  self.away = (self:IsMouseOver() or satchel:IsMouseOver()) and 0 or (self.away or 0) + passed
  if self.away > 3 then self:Hide() return end
  self.tick = (self.tick or 0) + passed
  if self.tick < 0.3 then return end
  self.tick = 0
  local n = 0
  for _, f in ipairs(order) do if known[f].inside and f:IsShown() then n = n + 1 end end
  if n ~= seen then Layout() end   -- an add-on hid or showed its button
end)

-- ---- the bag ------------------------------------------------------------------------------------------------------
satchel:SetSize(31, 31)
satchel:SetFrameStrata("MEDIUM")
satchel:SetFrameLevel(Minimap:GetFrameLevel() + 9)
satchel:RegisterForDrag("LeftButton")
satchel:Hide()
local icon = satchel:CreateTexture("$parentIcon", "ARTWORK")
satchel.icon = icon
icon:SetTexture("Interface\\Icons\\INV_Misc_Bag_08")
icon:SetSize(20, 20)
icon:SetPoint("TOPLEFT", 7, -6)
local ring = satchel:CreateTexture(nil, "OVERLAY")
ring:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
ring:SetSize(53, 53)
ring:SetPoint("TOPLEFT")
satchel:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight", "ADD")

local function Place()
  local a = math.rad(db.angle or 200)
  local r = Minimap:GetWidth() / 2 + 8
  satchel:ClearAllPoints()
  satchel:SetPoint("CENTER", Minimap, "CENTER", math.cos(a) * r, math.sin(a) * r)
end

satchel:SetScript("OnClick", function()
  if drawer:IsShown() then drawer:Hide() else Open() end
  PlaySound(drawer:IsShown() and "igBackPackOpen" or "igBackPackClose")
end)
satchel:SetScript("OnDragStart", function(self)
  drawer:Hide()
  self:SetScript("OnUpdate", function()
    local mx, my = Minimap:GetCenter()
    local cx, cy = GetCursorPosition()
    local s = Minimap:GetEffectiveScale()
    db.angle = math.deg(math.atan2(cy / s - my, cx / s - mx)) % 360
    Place()
  end)
end)
satchel:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
satchel:SetScript("OnEnter", function(self)
  if drawer:IsShown() then return end
  GameTooltip:SetOwner(self, "ANCHOR_LEFT")
  GameTooltip:AddLine("Addon Satchel")
  GameTooltip:AddLine("Click to open: the buttons of your add-ons.", 1, 1, 1)
  GameTooltip:AddLine("Alt-click a button to keep it on the map, or to put it back.", 1, 1, 1)
  GameTooltip:AddLine("Drag to slide the bag round the map.", 0.7, 0.7, 0.7)
  GameTooltip:Show()
end)
satchel:SetScript("OnLeave", function() GameTooltip:Hide() end)

SLASH_ADDONSATCHEL1 = "/satchel"
SlashCmdList.ADDONSATCHEL = function(text)
  text = (text or ""):lower():match("^%s*(.-)%s*$")
  local say = function(t) DEFAULT_CHAT_FRAME:AddMessage("|cffd8a24aAddon Satchel:|r " .. t) end
  if text == "off" or text == "on" then
    db.off = text == "off" or nil
    Collect()
    say(db.off and "off, every button is back on the map. /satchel on" or "on.")
  elseif text == "reset" then
    wipe(db.pinned)
    db.angle, db.off = nil, nil
    Place()
    Collect()
    say("every button is in the bag again.")
  else
    say("/satchel off, /satchel on, /satchel reset. Alt-click a button to keep it on the map.")
  end
end

-- ---- when ---------------------------------------------------------------------------------------------------------
-- add-ons make their buttons at any time in the first seconds, and some only when they are loaded later
local wait = {}
satchel:RegisterEvent("PLAYER_LOGIN")
satchel:SetScript("OnEvent", function(self, event)
  if event == "PLAYER_LOGIN" then
    AddonSatchelDB = AddonSatchelDB or {}
    db = AddonSatchelDB
    db.pinned = db.pinned or {}
    self:RegisterEvent("ADDON_LOADED")
    Place()
    -- Leatrix Plus can do the same; two add-ons must not pull at one button
    if LeaPlusDB and LeaPlusDB["CombineAddonButtons"] == "On" then
      self:UnregisterAllEvents()
      return
    end
    wait = { 0.5, 2, 5, 12, 30 }
  else
    wait[#wait + 1] = 1
  end
end)
local clock = CreateFrame("Frame")
clock:SetScript("OnUpdate", function(_, passed)
  local due
  for i = #wait, 1, -1 do
    wait[i] = wait[i] - passed
    if wait[i] <= 0 then table.remove(wait, i) due = true end
  end
  if due then Collect() end
end)
