local activityTreasureRemindCtrl = Class("activityTreasureRemindCtrl", ClassList.UIBaseCtrl)

function activityTreasureRemindCtrl:Create(param)
  return ClassList[self.className].new(param)
end

function activityTreasureRemindCtrl:OnShow()
  self:RegisterEvent()
  standReportEvent("9815", "REDEEM_POP_UP", "RedeemPopOut", "view")
end

function activityTreasureRemindCtrl:OnRemove()
  self:UnRegisterEvent()
end

function activityTreasureRemindCtrl:RegisterUIEvents()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_close02, UIEventType_Click, self.OnClickBtn_close02, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_go, UIEventType_Click, self.OnClickBtn_go, self)
end

function activityTreasureRemindCtrl:RegisterEvent()
end

function activityTreasureRemindCtrl:UnRegisterEvent()
end

function activityTreasureRemindCtrl:OnClickBtn_close02(obj, context)
  local mgr = activityTreasureMgr
  mgr:CloseRemindView()
end

function activityTreasureRemindCtrl:OnClickBtn_go(obj, context)
  standReportEvent("9815", "REDEEM_POP_UP", "GoButton", "click")
  local mgr = activityTreasureMgr
  mgr:CloseRemindView()
  local eventMgr = GetInst("eventMgr")
  eventMgr:dispatch(EnumGameEvent.TreasureActivity_JumpToTask)
end
