local WaterMarkCtrl = Class("WaterMarkCtrl", ClassList.UIBaseCtrl)

function WaterMarkCtrl:Create(param)
  return ClassList.WaterMarkCtrl.new(param)
end

function WaterMarkCtrl:Init(param)
  self.define.t_AllCharactors = {
    "A",
    "B",
    "C",
    "D",
    "E",
    "F",
    "G",
    "H",
    "I",
    "J",
    "K",
    "L",
    "M",
    "N",
    "O",
    "P",
    "Q",
    "R",
    "S",
    "T",
    "U",
    "V",
    "W",
    "X",
    "Y",
    "Z"
  }
  self.define.t_PlayCharactors = {
    [1] = {
      "A",
      "B",
      "C",
      "D",
      "E",
      "F",
      "G",
      "H"
    },
    [2] = {
      "I",
      "J",
      "K",
      "L",
      "M",
      "N",
      "O",
      "P",
      "Q",
      "R",
      "S",
      "T",
      "U",
      "V",
      "W",
      "X",
      "Y",
      "Z"
    }
  }
  self.define.t_GameModeCharactors = {
    [1] = {
      "A",
      "B",
      "C",
      "D",
      "E",
      "F",
      "G",
      "H",
      "I",
      "J",
      "K"
    },
    [2] = {
      "L",
      "M",
      "N",
      "O",
      "P",
      "Q",
      "R",
      "S",
      "T",
      "U",
      "V",
      "W",
      "X",
      "Y",
      "Z"
    }
  }
  self.define.auth = "8qUwgAm9vA3oAYGi"
end

function WaterMarkCtrl:Start()
end

function WaterMarkCtrl:Refresh()
  self:UpdateInfoAuth()
  self:UpdateInfoTime()
end

function WaterMarkCtrl:Reset()
end

function WaterMarkCtrl:Register()
end

function WaterMarkCtrl:OnShow()
  local type = IsArchiveMapCollaborationMode() and 1 or 2
  local rand = math.random(1, #self.define.t_GameModeCharactors[type])
  local mode = self.define.t_GameModeCharactors[type][rand] or ""
  self.define.mode = mode
end

function WaterMarkCtrl:HandleEvent()
end

function WaterMarkCtrl:GenerateRandomCharactor()
  local type = AccountManager:getMultiPlayer() > 0 and 2 or 1
  local flag_1 = math.random(1, #self.define.t_PlayCharactors[type])
  local flag_2 = math.random(1, 99)
  local isOddNumber = flag_2 % 2 == 1 and true or false
  local ownMap = 0
  local realowneruin = WorldMgr:getRealOwnerUin()
  if realowneruin == AccountManager:getUin() then
    ownMap = isOddNumber and 0 or -1
  else
    ownMap = not isOddNumber and 0 or flag_2 == 1 and 1 or -1
  end
  return self.define.t_PlayCharactors[type][flag_1], flag_2 + ownMap
end

function WaterMarkCtrl:UpdateInfoAuth()
  local flag1, flag2 = self:GenerateRandomCharactor()
  local param1 = flag1 .. flag2
  local auth1 = LuaInterface:string2Int(param1 .. self.define.auth)
  local auth2 = LuaInterface:string2Int(GetMyUin() .. self.define.auth)
  auth1 = math.mod(auth1, 26) + 1
  auth2 = auth2 % 26 + 1
  local realowneruin = WorldMgr:getRealOwnerUin()
  realowneruin = 0 < realowneruin and realowneruin or 0
  param1 = param1 .. self.define.t_AllCharactors[auth1] .. self.define.t_AllCharactors[auth2] .. realowneruin .. self.define.mode
  self.view:UpdateInfoAuth_UI(param1)
end

function WaterMarkCtrl:UpdateInfoTime()
  threadpool:work(function()
    while true do
      local time = AccountManager:getSvrTime()
      local timeText = "N/A"
      if 0 < time then
        timeText = "[" .. os.date("%m", time) .. "/" .. os.date("%d", time) .. "]" .. os.date("%H", time) .. ":" .. os.date("%M", time) .. "#n"
      end
      local text = GetMyUin() .. "    " .. timeText .. " " .. get_game_env() .. "   [" .. GetClientInfo():GetAppId() .. "]" .. GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()) .. getPatchVerStr() .. "#n"
      local isOversea = get_game_env() >= 10
      if isOversea then
        text = GetMyUin() .. "    " .. timeText .. " " .. get_game_env() .. "  [" .. "Global" .. "]" .. "[" .. GetClientInfo():GetAppId() .. "]" .. GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()) .. "#n"
      end
      self.view:UpdateInfoTime_UI(text)
      threadpool:wait(10)
    end
  end)
end
