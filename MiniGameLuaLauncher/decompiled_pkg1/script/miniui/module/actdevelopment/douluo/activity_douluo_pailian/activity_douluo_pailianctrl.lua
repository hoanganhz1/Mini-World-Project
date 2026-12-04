local activity_douluo_pailianCtrl = Class("activity_douluo_pailianCtrl", ClassList.UIBaseCtrl)

function activity_douluo_pailianCtrl:Create(param)
  return ClassList.activity_douluo_pailianCtrl.new(param)
end

function activity_douluo_pailianCtrl:Init(param)
  self.super:Init(param)
end

function activity_douluo_pailianCtrl:Start()
  self.super:Start()
end

function activity_douluo_pailianCtrl:Refresh()
  self.super:Refresh()
  standReportEvent("9935", "MINI_DOULUO", "-", "view")
  self.view.widgets.pn0dldl:setURL("ui/mobile/texture0/bigtex/img_pn0dldl.png")
end

function activity_douluo_pailianCtrl:Reset()
  self.super:Reset()
end

function activity_douluo_pailianCtrl:FGUIHandleEvent(eventName)
end

function activity_douluo_pailianCtrl:Btn_goClick(obj, context)
  standReportEvent("9935", "MINI_DOULUO", "DouluoActivityButton", "click")
  global_jump_ui(70)
  GetInst("MiniUIManager"):CloseUI("activity_douluo_pailianAutoGen", true)
end

function activity_douluo_pailianCtrl:Btn_closeClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("activity_douluo_pailianAutoGen", true)
end
