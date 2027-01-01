local addonName, ns = ...

local COOLDOWN = 1.5 -- seconds between lines, so a double-press doesn't spam chat
local COLUMNS_PER_ROW = 4
local BUTTON_W, BUTTON_H = 130, 30
local GAP, PAD = 6, 14
local TITLE_H, HEADER_H, FOOTER_H = 28, 18, 66

local board
local lastPlayed = 0
local lastPick = {} -- per random pool, to avoid back-to-back repeats

local function Print(msg)
  DEFAULT_CHAT_FRAME:AddMessage("|cffffd100SoundBoard:|r " .. msg)
end

-- Must be called directly from a click, keypress or slash command: the game
-- blocks addon /say and /yell outdoors without one, so never delay this.
local function Play(entry)
  local now = GetTime()
  if now - lastPlayed < COOLDOWN then return false end
  lastPlayed = now

  if entry.emote then
    local perform = (C_ChatInfo and C_ChatInfo.PerformEmote) or DoEmote
    perform(entry.emote:upper())
  end
  if entry.text then
    local send = (C_ChatInfo and C_ChatInfo.SendChatMessage) or SendChatMessage
    send(entry.text, (entry.channel or "YELL"):upper())
  end
  return true
end

local function FindCategory(key)
  for _, category in ipairs(ns.categories) do
    if category.key == key then return category end
  end
end

-- key is a category key, or "all" for every category
local function PlayRandom(key)
  local pool = {}
  if key == "all" then
    local seen = {} -- a line listed in two categories only gets one ticket
    for _, category in ipairs(ns.categories) do
      for _, entry in ipairs(category.entries) do
        local id = entry.text or entry.label or entry.emote
        if not seen[id] then
          seen[id] = true
          pool[#pool + 1] = entry
        end
      end
    end
  else
    local category = FindCategory(key)
    if not category then
      Print("No category called \"" .. key .. "\". Try /sb help.")
      return false
    end
    pool = category.entries
  end
  if #pool == 0 then return false end

  local eligible = {}
  for _, entry in ipairs(pool) do
    if entry ~= lastPick[key] then
      eligible[#eligible + 1] = entry
    end
  end
  if #eligible > 0 then pool = eligible end
  local index = math.random(#pool)
  if not Play(pool[index]) then return false end
  lastPick[key] = pool[index]
  return true
end

local function AfterPick(played)
  if played and board and not SoundBoardDB.keepOpen then
    board:Hide()
  end
end

local function CreateTextButton(parent, label, width, onClick)
  local button = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
  button:SetSize(width, BUTTON_H)
  button:SetText(label)
  local fontString = button:GetFontString()
  fontString:SetWidth(width - 10)
  fontString:SetMaxLines(2)
  button:SetScript("OnClick", onClick)
  return button
end

local function ShowEntryTooltip(button, entry)
  GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
  GameTooltip:SetText(entry.label or entry.text or entry.emote)
  if entry.text then
    local channel = (entry.channel or "YELL"):lower()
    GameTooltip:AddLine("/" .. channel .. " " .. entry.text, 1, 1, 1, true)
  end
  if entry.emote then
    GameTooltip:AddLine("/" .. entry.emote:lower(), 0.6, 0.8, 1)
  end
  GameTooltip:Show()
end

local function SavePosition(frame)
  frame:StopMovingOrSizing()
  local point, _, relativePoint, x, y = frame:GetPoint()
  SoundBoardDB.position = { point, relativePoint, x, y }
end

local function CreateBoard()
  local frame = CreateFrame("Frame", "SoundBoardFrame", UIParent, "BasicFrameTemplateWithInset")
  frame:SetFrameStrata("DIALOG")
  frame:SetClampedToScreen(true)
  frame:EnableMouse(true)
  frame:SetMovable(true)
  frame:RegisterForDrag("LeftButton")
  frame:SetScript("OnDragStart", frame.StartMoving)
  frame:SetScript("OnDragStop", SavePosition)
  tinsert(UISpecialFrames, "SoundBoardFrame") -- Escape closes it

  local title = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  title:SetPoint("TOP", 0, -5)
  title:SetText("SoundBoard")

  local columns = math.max(1, math.min(#ns.categories, COLUMNS_PER_ROW))
  local width = PAD * 2 + columns * BUTTON_W + (columns - 1) * GAP
  local rowTop = TITLE_H + 8

  for first = 1, #ns.categories, COLUMNS_PER_ROW do
    local tallest = 0
    for column = 0, COLUMNS_PER_ROW - 1 do
      local category = ns.categories[first + column]
      if not category then break end
      local x = PAD + column * (BUTTON_W + GAP)

      local header = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
      header:SetPoint("TOP", frame, "TOPLEFT", x + BUTTON_W / 2, -rowTop)
      header:SetText(category.name)

      local y = rowTop + HEADER_H
      local random = CreateTextButton(frame, "|cff40ff40Random|r", BUTTON_W, function()
        AfterPick(PlayRandom(category.key))
      end)
      random:SetPoint("TOPLEFT", x, -y)
      y = y + BUTTON_H + GAP * 2

      for _, entry in ipairs(category.entries) do
        local button = CreateTextButton(frame, entry.label or entry.text or entry.emote, BUTTON_W, function()
          AfterPick(Play(entry))
        end)
        button:SetPoint("TOPLEFT", x, -y)
        button:SetScript("OnEnter", function(self) ShowEntryTooltip(self, entry) end)
        button:SetScript("OnLeave", GameTooltip_Hide)
        y = y + BUTTON_H + GAP
      end
      tallest = math.max(tallest, y)
    end
    rowTop = tallest + GAP * 2
  end

  frame:SetSize(width, rowTop + FOOTER_H)

  local anything = CreateTextButton(frame, "|cff40ff40Random Anything|r", math.min(width - PAD * 2, 200), function()
    AfterPick(PlayRandom("all"))
  end)
  anything:SetPoint("BOTTOM", 0, 34)

  local keepOpen = CreateFrame("CheckButton", nil, frame, "UICheckButtonTemplate")
  keepOpen:SetSize(24, 24)
  keepOpen:SetPoint("BOTTOMLEFT", PAD - 4, 8)
  keepOpen:SetChecked(SoundBoardDB.keepOpen)
  keepOpen:SetScript("OnClick", function(self)
    SoundBoardDB.keepOpen = self:GetChecked() and true or false
  end)
  local keepOpenLabel = keepOpen:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  keepOpenLabel:SetPoint("LEFT", keepOpen, "RIGHT", 2, 0)
  keepOpenLabel:SetText("Keep open after picking")

  local position = SoundBoardDB.position
  if position then
    frame:SetPoint(position[1], UIParent, position[2], position[3], position[4])
  else
    frame:SetPoint("CENTER")
  end

  frame:Hide()
  return frame
end

local function Toggle()
  if not SoundBoardDB then return end -- saved variables not loaded yet
  board = board or CreateBoard()
  board:SetShown(not board:IsShown())
end

-- Globals for Bindings.xml
SoundBoard_Toggle = Toggle
SoundBoard_Random = function(key) AfterPick(PlayRandom(key)) end

BINDING_HEADER_SOUNDBOARD = "SoundBoard"
BINDING_NAME_SOUNDBOARD_TOGGLE = "Show/hide the board"
BINDING_NAME_SOUNDBOARD_RANDOM_ALL = "Random: anything"
for _, category in ipairs(ns.categories) do
  _G["BINDING_NAME_SOUNDBOARD_RANDOM_" .. category.key:upper()] = "Random: " .. category.name
end

SLASH_SOUNDBOARD1 = "/soundboard"
SLASH_SOUNDBOARD2 = "/sb"
SlashCmdList["SOUNDBOARD"] = function(input)
  local command = strtrim(input or ""):lower()
  if command == "" then
    Toggle()
  elseif command == "help" then
    local keys = {}
    for _, category in ipairs(ns.categories) do
      keys[#keys + 1] = category.key
    end
    Print("/sb opens the board. /sb random says anything.")
    Print("/sb <category> says a random line from: " .. table.concat(keys, ", "))
  elseif command == "random" then
    AfterPick(PlayRandom("all"))
  else
    AfterPick(PlayRandom(command))
  end
end

local loader = CreateFrame("Frame")
loader:RegisterEvent("ADDON_LOADED")
loader:SetScript("OnEvent", function(self, _, name)
  if name ~= addonName then return end
  SoundBoardDB = SoundBoardDB or {}
  self:UnregisterEvent("ADDON_LOADED")
end)
