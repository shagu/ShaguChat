ShaguChat_Highlight = ShaguChat_Highlight or {}
ShaguChat_Block = ShaguChat_Block or {}
ShaguChat_Events = ShaguChat_Events or {
  CHAT_MSG_CHANNEL = true,
  CHAT_MSG_YELL = true,
  CHAT_MSG_SAY = true,
  CHAT_MSG_GUILD = true,
  CHAT_MSG_HARDCORE = true,
  CHAT_MSG_WHISPER = true
}

ShaguChat_ChatFrame_OnEvent = ChatFrame_OnEvent

local gfind = string.gmatch or string.gfind
local lastPopupMessage = nil

local KnownChatEvents = {
  "CHAT_MSG_SAY",
  "CHAT_MSG_YELL",
  "CHAT_MSG_WHISPER",
  "CHAT_MSG_CHANNEL",
  "CHAT_MSG_EMOTE",
  "CHAT_MSG_TEXT_EMOTE",
  "CHAT_MSG_GUILD",
  "CHAT_MSG_OFFICER",
  "CHAT_MSG_PARTY",
  "CHAT_MSG_PARTY_LEADER",
  "CHAT_MSG_RAID",
  "CHAT_MSG_RAID_LEADER",
  "CHAT_MSG_RAID_WARNING",
  "CHAT_MSG_SYSTEM",
  "CHAT_MSG_HARDCORE"
}

local WatchedEvents = ShaguChat_Events

local HIGHLIGHT_COLOR = "|cffffdd00"
local WRAP_PREFIX = "|cff33ffcc!! "
local WRAP_SUFFIX = " |cff33ffcc!!"
local COLOR_RESET = "|r"

local function echo(msg)
  DEFAULT_CHAT_FRAME:AddMessage(msg)
end

function ChatFrame_OnEvent(event)
  if not WatchedEvents[event] or not arg1 or not arg2 then
    return ShaguChat_ChatFrame_OnEvent(event)
  end

  local message

  if next(ShaguChat_Block) then
    message = string.lower(arg1)
    for _, scan in pairs(ShaguChat_Block) do
      if strfind(message, scan, 1, true) then
        return false
      end
    end
  end

  if next(ShaguChat_Highlight) then
    message = message or string.lower(arg1)
    for _, scan in pairs(ShaguChat_Highlight) do
      if strfind(message, scan, 1, true) then
        if strfind(arg1, COLOR_RESET, 1, true) then
          arg1 = string.gsub(arg1, COLOR_RESET, HIGHLIGHT_COLOR)
        end

        arg1 = HIGHLIGHT_COLOR .. arg1
        arg1 = WRAP_PREFIX .. arg1 .. WRAP_SUFFIX

        if arg1 ~= lastPopupMessage then
          UIErrorsFrame:AddMessage(COLOR_RESET .. arg2 .. ": " .. arg1)
          lastPopupMessage = arg1
        end

        break
      end
    end
  end

  return ShaguChat_ChatFrame_OnEvent(event)
end

SLASH_SHAGUCHAT1, SLASH_SHAGUCHAT2 = "/sc", "/shaguchat"
SlashCmdList["SHAGUCHAT"] = function(message)
  local commandlist = {}
  local command

  for command in gfind(message, "[^ ]+") do
    table.insert(commandlist, string.lower(command))
  end

  -- add highlight entry
  if commandlist[1] == "hl" then
    local addstring = table.concat(commandlist, " ", 2)
    if addstring == "" then return end
    table.insert(ShaguChat_Highlight, string.lower(addstring))
    echo("=> adding " .. addstring .. " to your highlight list")

    -- add block entry
  elseif commandlist[1] == "bl" then
    local addstring = table.concat(commandlist, " ", 2)
    if addstring == "" then return end
    table.insert(ShaguChat_Block, string.lower(addstring))
    echo("=> adding " .. addstring .. " to your block list")

    -- remove entry
  elseif commandlist[1] == "rm" then
    if ShaguChat_Highlight[tonumber(commandlist[2])] ~= nil then
      echo("=> removing entry " .. commandlist[2]
        .. " (" .. ShaguChat_Highlight[tonumber(commandlist[2])]
        .. ") from your highlight list")

      table.remove(ShaguChat_Highlight, commandlist[2])
    elseif ShaguChat_Block[tonumber(commandlist[2] - table.getn(ShaguChat_Highlight))] ~= nil then
      echo("=> removing entry " .. commandlist[2]
        .. " (" .. ShaguChat_Block[tonumber(commandlist[2] - table.getn(ShaguChat_Highlight))]
        .. ") from your block list")

      table.remove(ShaguChat_Block, commandlist[2] - table.getn(ShaguChat_Highlight))
    end
  elseif commandlist[1] == "ls" then
    echo("|cff33ee33Highlight:")
    local printID = 0
    for id, hl in pairs(ShaguChat_Highlight) do
      echo(" |r[|cff33ee33" .. id .. "|r] " .. hl)
      printID = id
    end
    echo("|cffaa3333Block:")
    for id, hl in pairs(ShaguChat_Block) do
      echo(" |r[|cffee3333" .. id + printID .. "|r] " .. hl)
    end
  elseif commandlist[1] == "clear" then
    local mode = commandlist[2]

    if mode == "hl" then
      wipe(ShaguChat_Highlight)
      echo("=> highlight list cleared")
    elseif mode == "bl" then
      wipe(ShaguChat_Block)
      echo("=> block list cleared")
    else
      wipe(ShaguChat_Highlight)
      wipe(ShaguChat_Block)
      echo("=> all lists cleared")
    end
    elseif commandlist[1] == "event" then
    local eventName = string.upper(commandlist[2] or "")
    if eventName == "" then
      echo("=> usage: /sc event CHAT_MSG_SAY")
      return
    end

    if WatchedEvents[eventName] then
      WatchedEvents[eventName] = nil
      echo("=> removed |cffffaaaa" .. eventName .. "|r from watched events")
    else
      WatchedEvents[eventName] = true
      echo("=> added |cffaaffaa" .. eventName .. "|r to watched events")
    end

  elseif commandlist[1] == "events" then
    echo("|cffaaffddAvailable Chat Events:")
    for _, evt in ipairs(KnownChatEvents) do
      local enabled = WatchedEvents[evt] and "|cff33ff00" or "|cffff4444"
      echo(" |r" .. enabled .. " " .. evt)
    end
    echo("|cffaaffddUse '/sc event <event>' to toggle")
  else
    echo("ShaguChat Examples:")
    echo("|cffaaffdd/sc hl ubrs|cffaaaaaa - |rhighlights every message containing 'ubrs'")
    echo("|cffaaffdd/sc bl l2p|cffaaaaaa - |rblocks every message containing 'l2p'")
    echo("|cffaaffdd/sc rm 3|cffaaaaaa - |rremoves entry '3' of your list")
    echo("|cffaaffdd/sc ls|cffaaaaaa - |rdisplays your current list")
    echo("|cffaaffdd/sc clear|cffaaaaaa - |rclears all highlight and block entries")
    echo("|cffaaffdd/sc clear hl|cffaaaaaa - |rclears only highlight entries")
    echo("|cffaaffdd/sc clear bl|cffaaaaaa - |rclears only block entries")
    echo("|cffaaffdd/sc event CHAT_MSG_SAY|cffaaaaaa - |rtoggles monitoring that chat event")
    echo("|cffaaffdd/sc events|cffaaaaaa - |rdisplays the list of currently watched chat events")
  end
end
