local ExtremityDeathFrameCtrl = Class("ExtremityDeathFrameCtrl", ClassList.UIBaseCtrl)

function ExtremityDeathFrameCtrl:Create(param)
  return ClassList.ExtremityDeathFrameCtrl.new(param)
end

function ExtremityDeathFrameCtrl:Init(param)
end

function ExtremityDeathFrameCtrl:Start()
  self.view:OnStart()
end

function ExtremityDeathFrameCtrl:Refresh()
  local param = self.model:Get().incomingParam
  self.view:Refresh(param)
end

function ExtremityDeathFrameCtrl:Reset()
  if not self.realShow then
    return
  end
  self.realShow = false
  local param = {}
  param.BackMainMenuBtnName = GetS(3052)
  local textCause = ""
  textCause = ReplaceFilterString(GetS(464))
  param.textCause = textCause
  self.view:Refresh(param)
  if not getglobal("GongNengFrame"):IsShown() then
    if IsInHomeLandMap and IsInHomeLandMap() then
      getglobal("GongNengFrame"):Hide()
      ShowHomeMainUI()
    else
      getglobal("GongNengFrame"):Show()
    end
  end
  if ClientCurGame and ClientCurGame.setOperateUI then
    ClientCurGame:setOperateUI(false)
  end
end

function ExtremityDeathFrameCtrl:Hide()
  self.view:Hide()
end

function ExtremityDeathFrameCtrl:isInValid()
  return CurWorld == nil or ClientCurGame == nil or not ClientCurGame:isInGame()
end

function ExtremityDeathFrameCtrl:FGUIHandleEvent(eventName)
  if not GetInst("ExtremityDeathFrameManager") then
    return
  end
  local theCtrl = GetInst("ExtremityDeathFrameManager"):GetCtrl()
  if not theCtrl then
    return
  end
  if theCtrl:isInValid() then
    return
  end
  if eventName == "GE_MAINPLAYER_DIE" then
    local s = 0
    local reviveMode = 0
    reviveMode, s = CurWorld:getReviveMode(s)
    if CurWorld:isExtremityMode() and reviveMode == 0 then
      local param = theCtrl.model:Get().incomingParam or {}
      if HideAllFrame then
        HideAllFrame("ExtremityDeathFrameAutoGen", false)
      end
      getglobal("GongNengFrame"):Hide()
      for i = 1, #GetInst("DeathFrameManager").t_DeathNeedHideFrame do
        local frame = getglobal(GetInst("DeathFrameManager").t_DeathNeedHideFrame[i])
        if frame and frame:IsShown() then
          frame:Hide()
        end
      end
      local score = AccountManager:getAccountData():getOWScore(CurWorld:getOWID())
      local highestScore = AccountManager:getAccountData():getOWHighestScore()
      param.textTheScore = GetS(3176) .. "\239\188\154" .. "[color=#ffffffff]" .. score .. "[/color]"
      param.textHighestScore = GetS(3177) .. "\239\188\154" .. "[color=#ffffffff]" .. highestScore .. "[/color]"
      param.bShowDescTitle = false
      if score == highestScore then
        param.bShowDescTitle = true
      end
      GetMusicManager():PlaySound2D("sounds/ui/info/death.ogg", 1)
      EnterMainMenuInfo.t_RestarExtremity = {}
      if AccountManager:getMultiPlayer() == 0 then
        local worldDesc = AccountManager:getCurWorldDesc()
        if worldDesc ~= nil then
          table.insert(EnterMainMenuInfo.t_RestarExtremity, {
            worldType = worldDesc.worldtype,
            name = worldDesc.worldname,
            terrType = worldDesc.createdata.terrtype,
            seed = worldDesc.createdata.seedstr,
            roleModel = AccountManager:getRoleModel()
          })
        end
        AccountManager:requestLockOWorld(CurWorld:getOWID())
      else
      end
      if not theCtrl.realShow and ClientCurGame and ClientCurGame.setOperateUI ~= nil then
        ClientCurGame:setOperateUI(true)
      end
      GetInst("DeathFrameManager"):onFirstDayDie()
      param.BackMainMenuBtnName = GetS(3052)
      if MiniBaseManager:isMiniBaseGame() then
        param.BackMainMenuBtnName = GetS(3053)
      end
      GetInst("MiniUIManager"):OpenUI("ExtremityDeathFrame", "miniui/miniworld/ugc_extremityDeathFrame", "ExtremityDeathFrameAutoGen", param)
      theCtrl.realShow = true
    end
  end
end

function ExtremityDeathFrameCtrl:ExtremityDeathFrameBackMainMenuBtnClick(obj, context)
  if self:isInValid() then
    return
  end
  EnterMainMenuInfo.t_RestarExtremity = {}
  GetInst("MiniUIManager"):CloseUI("ExtremityDeathFrameAutoGen")
  SandboxLua.eventDispatcher:Emit(nil, "MiniBase_PreLeaveGame", MNSandbox.SandboxContext():SetData_Number("code", 0))
  SandboxLua.eventDispatcher:Emit(nil, "MiniBase_LeaveGame", MNSandbox.SandboxContext():SetData_Number("code", 1))
  GetClientGameManagerPtr():gotoGame("MainMenuStage")
end

function ExtremityDeathFrameCtrl:ExtremityDeathFrameRestartBtnClick(obj, context)
  if self:isInValid() then
    return
  end
  if GetCreateArchiveNum() >= CreateArchiveMaxNum() then
    if CanShowNotEnoughArchiveWithOperate(function()
      if not GetInst("ExtremityDeathFrameManager") then
        return
      end
      local theCtrl = GetInst("ExtremityDeathFrameManager"):GetCtrl()
      if not theCtrl then
        return
      end
      theCtrl:ExtremityDeathFrameRestartBtnClick()
    end) then
      return
    end
    MessageBox(4, GetS(10))
    GetInst("MessageBoxFrameMgr"):SetClientString("\229\136\155\229\187\186\229\156\176\229\155\190\228\184\138\233\153\144")
    return
  end
  GetInst("MiniUIManager"):CloseUI("ExtremityDeathFrameAutoGen")
  GetClientGameManagerPtr():gotoGame("MainMenuStage")
end
