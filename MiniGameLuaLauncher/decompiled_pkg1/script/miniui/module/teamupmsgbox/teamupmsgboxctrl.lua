local TeamupMsgBoxCtrl = Class("TeamupMsgBoxCtrl", ClassList.UIBaseCtrl)

function TeamupMsgBoxCtrl:Create(param)
  return ClassList.TeamupMsgBoxCtrl.new(param)
end

function TeamupMsgBoxCtrl:Init(param)
  self.super:Init(param)
end

function TeamupMsgBoxCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function TeamupMsgBoxCtrl:Refresh()
  self.super:Refresh()
  standReportEvent("1005", "TEAM_EXIT_POPUP", "-", "view")
  standReportEvent("1005", "TEAM_EXIT_POPUP", "ConfirmButton", "view")
  standReportEvent("1005", "TEAM_EXIT_POPUP", "CancleButton", "view")
end

function TeamupMsgBoxCtrl:Reset()
  self.super:Reset()
end

function TeamupMsgBoxCtrl:FGUIHandleEvent(eventName)
end

function TeamupMsgBoxCtrl:Btn_cancelClick(obj, context)
  standReportEvent("1005", "TEAM_EXIT_POPUP", "CancleButton", "click")
  GetInst("MiniUIManager"):CloseUI("TeamupMsgBoxAutoGen")
end

function TeamupMsgBoxCtrl:Btn_sureClick(obj, context)
  local data = self.model:GetIncomingParam()
  standReportEvent("1005", "TEAM_EXIT_POPUP", "ConfirmButton", "click")
  if data.okFun then
    data.okFun()
  end
  GetInst("MiniUIManager"):CloseUI("TeamupMsgBoxAutoGen")
end
