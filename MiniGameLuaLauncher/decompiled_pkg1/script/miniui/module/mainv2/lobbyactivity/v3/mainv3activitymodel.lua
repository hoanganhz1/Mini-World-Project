local MainV3ActivityModel = Class("MainV3ActivityModel", ClassList.MainV2ActivityModel)
local matchShow, BPShow

function MainV3ActivityModel:SetMatchShow(isShow)
  matchShow = isShow
end

function MainV3ActivityModel:getMatchInfo(retCfg)
  local matchBtn = {
    FrameName = "matchBtn",
    icon = "ui://mainv3lobby/icon/icon_match",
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

function MainV3ActivityModel:SetBPShow(isShow)
  BPShow = isShow
end

function MainV3ActivityModel:getBPInfo(retCfg)
  if BPShow then
    local _uniqueId = GetInst("NewBattlePassDataManager"):GetCurSeasonId()
    local battlePass = {
      FrameName = "battlePass",
      icon = "ui://mainv3lobby/icon/icon_battlepass",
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

function MainV3ActivityModel:GetBtnShowInfo()
  local retCfg = {}
  self:getAccountBindInfo(retCfg)
  self:getBPInfo(retCfg)
  self:getMatchInfo(retCfg)
  self:getNoticeModeInfo(retCfg)
  self:getNoviceTaskInfo(retCfg)
  self:getComebackInfo(retCfg)
  return retCfg
end
