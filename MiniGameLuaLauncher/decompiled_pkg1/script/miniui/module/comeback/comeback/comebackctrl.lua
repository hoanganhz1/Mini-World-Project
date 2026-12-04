local ComeBackCtrl = Class("ComeBackCtrl", ClassList.UIBaseCtrl)

function ComeBackCtrl:Create(param)
  return ClassList.ComeBackCtrl.new(param)
end

function ComeBackCtrl:Init(param)
  self.super:Init(param)
end

function ComeBackCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function ComeBackCtrl:Refresh()
  self.super:Refresh()
  standReportEvent("9914", "RETURN_POPUP_NEW", "-", "view", {})
end

function ComeBackCtrl:Reset()
  self.super:Reset()
end

function ComeBackCtrl:FGUIHandleEvent(eventName)
end

function ComeBackCtrl:Btn_goClick(obj, context)
  standReportEvent("9914", "RETURN_POPUP_NEW", "GoButton", "click", {})
  GetInst("UIManager"):Open("NewComeBackEntrance")
  GetInst("MiniUIManager"):CloseUI("ComeBackAutoGen", true)
end

function ComeBackCtrl:Btn_closeClick(obj, context)
  standReportEvent("9914", "RETURN_POPUP_NEW", "Close", "click", {})
  GetInst("UIManager"):Open("NewComeBackEntrance")
  GetInst("MiniUIManager"):CloseUI("ComeBackAutoGen", true)
end
