local SceneShotFrameCtrl = Class("SceneShotFrameCtrl", ClassList.UIBaseCtrl)

function SceneShotFrameCtrl:Create(param)
  return ClassList.SceneShotFrameCtrl.new(param)
end

function SceneShotFrameCtrl:Init(param)
  self.super:Init(param)
end

function SceneShotFrameCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.msgHandler = GetInst("UgcMsgHandler"):GetGameSetting()
  self.callFuncTab = self:EventTab()
  self.msgHandler:regByEventTab(self.callFuncTab)
end

function SceneShotFrameCtrl:ChangeUIMode()
  local mainFrame = GetInst("MiniUIManager"):GetCtrl("SceneEditorMainframe")
  if mainFrame then
    mainFrame:ChangeGameType(SceneEditorUIDef.GAME_TYPE.CREATE)
  end
  getglobal("GameSetFrame"):Hide()
  HideAllUI(true)
  if GetClientInfo():isMobile() then
    CurMainPlayer:setUIHide(false)
  end
  SceneEditorUIInterface:HideNode()
end

function SceneShotFrameCtrl:OnShow(param)
  if not param then
    return
  end
  self:UnRegSnapShotUpdate()
  self.view:SetVisible(true)
  self.imgIndex = param.imgIndex
  self.fromUiNode = param.uiNode
  self:ChangeUIMode()
end

function SceneShotFrameCtrl:Reset()
  if GetClientInfo():isMobile() then
    CurMainPlayer:setUIHide(false)
  end
end

function SceneShotFrameCtrl:OnRemove()
  if GetClientInfo():isMobile() then
    CurMainPlayer:setUIHide(false)
  end
  self:UnRegisterUIEvents()
  self.msgHandler:unregByEventTab(self.callFuncTab)
end

function SceneShotFrameCtrl:EventTab()
  local switch = {
    [GameBaseSettingUIDef.common.SHOW_SCENE_SHOT] = function(eventName, param)
      self:OnShow(param)
    end
  }
  return switch
end

function SceneShotFrameCtrl:OnCloseBtnClicked()
  self.view:SetVisible(false)
  CurMainPlayer:setUIHide(false)
  GetInst("MiniUIManager"):ShowUI("SceneEditorMainframeAutoGen")
  local mainFrame = GetInst("MiniUIManager"):GetCtrl("SceneEditorMainframe")
  if mainFrame then
    mainFrame:ChangeGameType(SceneEditorUIDef.GAME_TYPE.BUILD)
  end
end

function SceneShotFrameCtrl:OnShotBtnClicked()
  self.view:SetVisible(false)
  if GetClientInfo():isMobile() then
    CurMainPlayer:setUIHide(false)
  end
  SnapshotForGame:requestSaveSnapshot(768, 432, true)
  self.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
    self:SnapShotUpdate()
  end, 0.1, -1, 0, false)
end

function SceneShotFrameCtrl:OnSwitchBtnClicked()
  if CurMainPlayer then
    local mode = CurMainPlayer:getViewMode()
    CurMainPlayer:setViewMode((mode + 1) % CurMainPlayer:getViewModeNum())
  end
end

function SceneShotFrameCtrl:UnRegisterUIEvents()
  if self.evKeyCloseBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.closeBtn, evKeyCloseBtnClicked)
    self.evKeyCloseBtnClicked = nil
  end
  if self.evKeyShotBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.shotBtn, evKeyShotBtnClicked)
    self.evKeyShotBtnClicked = nil
  end
  if self.evKeySwitchBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.switchBtn, evKeySwitchBtnClicked)
    self.evKeySwitchBtnClicked = nil
  end
end

function SceneShotFrameCtrl:SnapShotUpdate()
  if SnapshotForGame:isSnapshotFinished() then
    self.view:SetVisible(true)
    self:UnRegSnapShotUpdate()
    self:OnCloseBtnClicked()
    if SnapshotForGame:saveSnapshot(self.imgIndex) then
      GetMusicManager():PlaySound2D("sounds/ui/button/camera.ogg", 1)
      self.msgHandler:dispatcher(GameBaseSettingUIDef.common.PICTURE_CAPTURE_FINISH, {
        imgIndex = self.imgIndex,
        uiNode = self.fromUiNode
      })
    end
  end
end

function SceneShotFrameCtrl:UnRegSnapShotUpdate()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
end

function SceneShotFrameCtrl:IsVisible()
  return self.view.root:isVisible()
end
