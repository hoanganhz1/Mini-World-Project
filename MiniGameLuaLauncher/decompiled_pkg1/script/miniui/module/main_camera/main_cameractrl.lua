local main_cameraCtrl = Class("main_cameraCtrl", ClassList.UIBaseCtrl)

function main_cameraCtrl:Create(param)
  return ClassList.main_cameraCtrl.new(param)
end

function main_cameraCtrl:Init(param)
  self.super:Init(param)
end

function main_cameraCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function main_cameraCtrl:Refresh()
  self.super:Refresh()
  HideAllUI()
  ClientCurGame:setOperateUI(false)
  CurMainPlayer:setUIHide(false)
  getglobal("UIHideFrameScreenshotBtn"):Hide()
  getglobal("UIHideFrameExitBtn"):Hide()
  self.old_view = GetClientInfo():getGameData("view")
  self:ReportEvent("CAMARA_MAP", "-", "view")
  GetInst("MiniUIManager"):HideUI("DeveloperUIRoot")
end

function main_cameraCtrl:Reset()
  self.super:Reset()
  if self.old_view then
    GetIWorldConfig():setGameData("view", self.old_view)
    ClientMgrAppalyGameSetData()
    self.old_view = nil
  end
end

function main_cameraCtrl:onHide()
  ClientCurGame:setOperateUI(false)
  UnhideAllUI()
end

function main_cameraCtrl:FGUIHandleEvent(eventName)
end

function main_cameraCtrl:Btn_closeClick()
  GetInst("MiniUIManager"):CloseUI("main_cameraAutoGen")
  ClientCurGame:setOperateUI(false)
  UnhideAllUI()
  self:ReportEvent("CAMARA_MAP", "CloseButton", "click")
  GetInst("MiniUIManager"):ShowUI("DeveloperUIRoot")
end

function main_cameraCtrl:Btn_mainperspective_hClick()
  threadpool:work(function()
    self:changeCamera(1)
    self:ReportEvent("CAMARA_MAP", "ForwardButton", "click")
  end)
end

function main_cameraCtrl:Btn_backview_nClick()
  threadpool:work(function()
    self:changeCamera(3)
    self:ReportEvent("CAMARA_MAP", "BackButton", "click")
  end)
end

function main_cameraCtrl:Btn_lookdown_nClick()
  threadpool:work(function()
    self:changeCamera(2)
    self:ReportEvent("CAMARA_MAP", "OverlookButton", "click")
  end)
end

function main_cameraCtrl:changeCamera(id)
  local old_view = GetClientInfo():getGameData("view")
  if id == 1 then
    GetIWorldConfig():setGameData("view", 1)
  elseif id == 2 then
    GetIWorldConfig():setGameData("view", 3)
  elseif id == 4 then
    GetIWorldConfig():setGameData("view", 4)
  else
    GetIWorldConfig():setGameData("view", 2)
  end
  local viewChange = old_view ~= GetClientInfo():getGameData("view")
  GetClientInfo():appalyGameSetData(viewChange)
end

function main_cameraCtrl:Btn_photographClick()
  threadpool:work(function()
    GongNengFrameCameraModeTakePicBtn_OnClick()
    GetInst("MiniUIManager"):ShowUI("DeveloperUIRoot")
  end)
end

function main_cameraCtrl:ReportEvent(programID, componentID, event_code, ext)
  standReportEvent("1003", programID, componentID, event_code, ext)
end

return main_cameraCtrl
