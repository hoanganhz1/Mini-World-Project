local MainV4ActivityModel = Class("MainV4ActivityModel", ClassList.MainV2ActivityModel)
local matchShow

function MainV4ActivityModel:SetMatchShow(isShow)
  matchShow = isShow
end

function MainV4ActivityModel:getHomeLand(retCfg)
  local homeland = {
    FrameName = "homeLandBtn",
    icon = "ui://mainv4lobby/icon/icon_gardenscene",
    clickFunc = MiniLobbyFrameCenterHomeChest_OnClick,
    ID = 10004,
    standById = -5
  }
  table.insert(retCfg, homeland)
end

function MainV4ActivityModel:getMatchInfo(retCfg)
  local matchBtn = {
    FrameName = "matchBtn",
    icon = "ui://mainv4lobby/icon/icon_match",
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

function MainV4ActivityModel:getHomeFruit(retCfg)
  local homeFruitBtn = {
    FrameName = "homeFruitBtn",
    icon = "ui://mainv4lobby/icon/icon_homefruit",
    clickFunc = function()
      JumpToHomeChest()
    end,
    ID = 10007,
    standById = -6
  }
  table.insert(retCfg, homeFruitBtn)
end

function MainV4ActivityModel:GetBtnShowInfo()
  local retCfg = {}
  self:getAccountBindInfo(retCfg)
  self:getBPInfo(retCfg)
  self:getMatchInfo(retCfg)
  self:getNoticeModeInfo(retCfg)
  self:getNoviceTaskInfo(retCfg)
  self:getComebackInfo(retCfg)
  return retCfg
end
