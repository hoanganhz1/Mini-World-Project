local MainV2ActivityModel = Class("MainV2ActivityModel")
local noviceTaskShow, comeBackShow, accountBindShow, matchShow, BPShow
FguiLobbyActivityBtnName = {NoviceTask = "NoviceTask", Comeback = "Comeback"}

local function _DebugV2LobbyLog(...)
  DebugV2LobbyLog("MainV2ActivityModel", ...)
end

function MainV2ActivityModel:init(_param)
  _DebugV2LobbyLog("[init]_param=", _param)
end

function MainV2ActivityModel:SetNoviceTaskShow(isShow)
  noviceTaskShow = isShow
end

function MainV2ActivityModel:GetNoviceTaskShow()
  return noviceTaskShow
end

function MainV2ActivityModel:SetComeBackShow(isShow)
  comeBackShow = isShow
end

function MainV2ActivityModel:SetAccountBindShow(isShow)
  accountBindShow = isShow
end

function MainV2ActivityModel:SetMatchShow(isShow)
  matchShow = isShow
end

function MainV2ActivityModel:SetBPShow(isShow)
  BPShow = isShow
end

function MainV2ActivityModel:GetBtnShowInfo()
  local retCfg = {}
  self:getAccountBindInfo(retCfg)
  self:getBPInfo(retCfg)
  self:getMatchInfo(retCfg)
  self:getNoticeModeInfo(retCfg)
  self:getNoviceTaskInfo(retCfg)
  self:getComebackInfo(retCfg)
  return retCfg
end

function MainV2ActivityModel:getNoviceTaskInfo(retCfg)
  if noviceTaskShow then
    local noviceTask = {
      FrameName = FguiLobbyActivityBtnName.NoviceTask,
      icon = "ui://mainV2common/common/icon_new",
      clickFunc = MiniLobbyNewNoviceTaskBtn_OnClick,
      ID = 10000,
      standById = -1
    }
    table.insert(retCfg, noviceTask)
  end
end

function MainV2ActivityModel:getNoticeModeInfo(retCfg)
  local noticeModeCfg = CanViewActivity:GetUseCfg()
  for i, v in ipairs(noticeModeCfg) do
    table.insert(retCfg, v)
    print("[\233\133\141\231\189\174\229\140\150-\230\180\187\229\138\168]\229\136\183\230\150\176\229\143\175\232\167\134\229\140\150 actID=", v.ID, ",FrameName=", v.FrameName)
  end
  print("[\233\133\141\231\189\174\229\140\150-\230\180\187\229\138\168]\229\136\183\230\150\176\229\174\140\230\136\144#################")
end

function MainV2ActivityModel:getComebackInfo(retCfg)
  if comeBackShow then
    local comeback = {
      FrameName = FguiLobbyActivityBtnName.Comeback,
      icon = "ui://mainV2common/common/icon_back",
      clickFunc = MiniLobbyNewComeBackBtn_OnClick,
      ID = 10001,
      standById = -2
    }
    table.insert(retCfg, comeback)
  end
end

function MainV2ActivityModel:getAccountBindInfo(retCfg)
  if accountBindShow then
    local accountBind = {
      FrameName = "accountBindBtn",
      icon = "ui://mainV2common/common/icon_safe",
      clickFunc = function()
        self.owner:openEmailBinding()
      end,
      ID = 10002,
      standById = -3
    }
    table.insert(retCfg, accountBind)
  end
end

function MainV2ActivityModel:getBPInfo(retCfg)
  if BPShow then
    local _uniqueId = GetInst("NewBattlePassDataManager"):GetCurSeasonId()
    local battlePass = {
      FrameName = "battlePass",
      icon = "ui://mainV2common/common/icon_battlepass",
      clickFunc = function()
        self.owner:openBP()
      end,
      ID = 10003,
      standById = -4,
      uniqueId = _uniqueId
    }
    table.insert(retCfg, battlePass)
  end
end

function MainV2ActivityModel:getHomeLand(retCfg)
  local function _checkHasHomeland()
    local noticeModeCfg = CanViewActivity:GetUseCfg()
    
    if not noticeModeCfg or next(noticeModeCfg) == nil then
      return false
    end
    for i, v in ipairs(noticeModeCfg) do
      local canviewActivityCfg = v.activityCfg
      if canviewActivityCfg and canviewActivityCfg.id and CanViewActivity:IsHomeLandActId(canviewActivityCfg.id) then
        return true
      end
    end
    return false
  end
  
  if not _checkHasHomeland() then
    return
  end
  local homeland = {
    FrameName = "homeLandBtn",
    icon = "ui://mainV2common/common/icon_garden",
    clickFunc = MiniLobbyFrameCenterHomeChest_OnClick,
    ID = 10004,
    standById = -5
  }
  table.insert(retCfg, homeland)
end

function MainV2ActivityModel:getMatchInfo(retCfg)
  local matchBtn = {
    FrameName = "matchBtn",
    icon = "ui://mainV2common/common/icon_match",
    clickFunc = function()
      self.owner:openTotalMatch()
    end,
    ID = 10005,
    standById = -6
  }
  if matchShow then
    MiniLobbyFrameBottomMatchUpShow()
    table.insert(retCfg, matchBtn)
  end
end

function MainV2ActivityModel:getActivityInfo(retCfg)
  local activityBtn = {
    FrameName = "activityBtn",
    icon = "ui://mainV2common/common/icon_match",
    clickFunc = function()
      self.owner:openTotalMatch()
    end,
    ID = 10006,
    standById = -6
  }
  if self.owner.constants.uiName == "MainV3Activity" then
    table.insert(retCfg, activityBtn)
  end
end

function MainV2ActivityModel:getActivityInfoById(ID)
  local retCfg = self:GetBtnShowInfo()
  for i, v in ipairs(retCfg) do
    if v.ID == ID then
      return v
    end
  end
end

function MainV2ActivityModel:getHomeFruit(retCfg)
  local homeFruitBtn = {
    FrameName = "homeFruitBtn",
    icon = "ui://mainV2common/common/icon_match",
    clickFunc = function()
      JumpToHomeChest()
    end,
    ID = 10007,
    standById = -6
  }
  table.insert(retCfg, homeFruitBtn)
end
