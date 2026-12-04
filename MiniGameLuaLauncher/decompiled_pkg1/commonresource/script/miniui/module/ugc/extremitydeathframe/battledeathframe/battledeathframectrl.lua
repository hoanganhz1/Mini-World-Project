local BattleDeathFrameCtrl = Class("BattleDeathFrameCtrl", ClassList.UIBaseCtrl)

function BattleDeathFrameCtrl:Create(param)
  return ClassList.BattleDeathFrameCtrl.new(param)
end

function BattleDeathFrameCtrl:Init(param)
  self.DeathTime = 3
  self.onUpdateScheduler = nil
  self.realShow = false
end

function BattleDeathFrameCtrl:Start()
  local param = {
    parent = self,
    model = self.model
  }
  self.view:OnStart(param)
end

function BattleDeathFrameCtrl:Refresh()
end

function BattleDeathFrameCtrl:Reset()
  if not self.realShow then
    return
  end
  self.realShow = false
  if IsInHomeLandMap and IsInHomeLandMap() then
    getglobal("GongNengFrame"):Hide()
    ShowHomeMainUI()
  else
    getglobal("GongNengFrame"):Show()
  end
  if ClientCurGame and ClientCurGame.setOperateUI then
    ClientCurGame:setOperateUI(false)
  end
  GetInst("UGCCommon"):AfterHideAllUI()
  RemoveNativeAd(60)
  if self.onUpdateScheduler then
    GetInst("MiniUIScheduler"):unreg(self.onUpdateScheduler)
    self.onUpdateScheduler = nil
  end
end

function BattleDeathFrameCtrl:isInValid()
  return CurWorld == nil or ClientCurGame == nil or not ClientCurGame:isInGame()
end

function BattleDeathFrameCtrl:Hide()
  self.view:Hide()
end

function BattleDeathFrameCtrl:BeforeRefresh()
  HideAllFrame("BattleDeathFrameAutoGen", false)
  getglobal("GongNengFrame"):Hide()
  for i = 1, #GetInst("DeathFrameManager").t_DeathNeedHideFrame do
    local frame = getglobal(GetInst("DeathFrameManager").t_DeathNeedHideFrame[i])
    if frame and frame:IsShown() then
      frame:Hide()
    end
  end
  if ClientCurGame and ClientCurGame.setOperateUI then
    ClientCurGame:setOperateUI(true)
  end
  standReportEvent("412", "GAME_DIE_RE", "DieRe", "view", G_GetGameStandReportDataA())
  AddReviveAd(2)
  self.onUpdateScheduler = GetInst("MiniUIScheduler"):regGloabel(function(dt)
    if not ClientCurGame:isInGame() and GetInst("MiniUIManager"):IsShown("BattleDeathFrameAutoGen") then
      GetInst("MiniUIManager"):CloseUI("BattleDeathFrameAutoGen")
    end
  end, 0.2, nil, 0, false)
end

function BattleDeathFrameCtrl:FGUIHandleEvent(eventName)
  if self:isInValid() then
    return
  end
  if eventName == "GE_MAINPLAYER_DIE" then
    if ClientCurGame:isInGame() and (ClientCurGame:getGameStage() == 4 or CurMainPlayer ~= nil and CurMainPlayer.getGameResults and CurMainPlayer:getGameResults() > 0) then
      return
    end
    if not CurWorld then
      return
    end
    local s = 0
    local reviveMode = 0
    reviveMode, s = CurWorld:getReviveMode(s)
    if reviveMode == 1 and ClientCurGame:isInGame() then
      self.DeathTime = s
      local param = self.model:Get().incomingParam or {}
      if not GetInst("MiniUIManager"):IsShown("BattleDeathFrameAutoGen") then
        self:BeforeRefresh()
        GetInst("MiniUIManager"):OpenUI("BattleDeathFrame", "miniui/miniworld/ugc_extremityDeathFrame", "BattleDeathFrameAutoGen", param)
        self.realShow = true
      end
    end
  elseif eventName == "GE_CUSTOMGAME_STAGE" then
    if GetInst("MiniUIManager"):IsShown("BattleDeathFrameAutoGen") then
      local s = self.DeathTime
      self.view:setBattleDeathFrameTime(GenerateUBBStr(GetS(449, s)))
      if self.DeathTime == 0 then
        self.DeathTime = 3
        if ClientCurGame:getMainPlayer():revive(0) then
          GetInst("MiniUIManager"):CloseUI("BattleDeathFrameAutoGen")
        end
        return
      end
      self.DeathTime = self.DeathTime - 1
    end
  elseif eventName == "GE_PLAYERATTR_CHANGE" and 0 < MainPlayerAttrib:getHP() and GetInst("MiniUIManager"):IsShown("BattleDeathFrameAutoGen") then
    GetInst("MiniUIManager"):CloseUI("BattleDeathFrameAutoGen")
  end
end

function BattleDeathFrameCtrl:getNativeAdWH()
  return self.view:getNativeAdWH()
end
