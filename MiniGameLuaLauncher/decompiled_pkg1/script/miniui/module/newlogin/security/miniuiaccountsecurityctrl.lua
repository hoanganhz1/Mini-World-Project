local MiniUIAccountSecurityCtrl = Class("MiniUIAccountSecurityCtrl", ClassList.UIBaseCtrl)

function MiniUIAccountSecurityCtrl:Create(param)
  return ClassList[self.className].new(param)
end

function MiniUIAccountSecurityCtrl:Init(param)
  self.super.Init(self, param)
  print("MiniUIAccountSecurityCtrl Init", param)
end

function MiniUIAccountSecurityCtrl:RegisterUIEvents()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_close, UIEventType_Click, self.OnBtnCloseClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_back, UIEventType_Click, self.OnBtnBackClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_accountDelete, UIEventType_Click, self.OnBtnAccountDeleteClick, self)
end

function MiniUIAccountSecurityCtrl:OnBtnAccountDeleteClick()
  standReportEvent("9999", "MINI_HOMEPAGE_ACCMGMT_1", "Accountdelete", "click")
  GetInst("MiniUIManager"):OpenUI("main_account_cancellation", "miniui/miniworld/AccountMgr_new", "MiniUIAccountCancellationAutoGen")
  LoginPopUIMgr:PushReturnEvent(LoginPopUIMgr.ReturnEventName.AccountSafe, {})
  GetInst("MiniUIManager"):CloseUI("MiniUIAccountSecurityAutoGen")
end

function MiniUIAccountSecurityCtrl:OnShow()
end

function MiniUIAccountSecurityCtrl:Refresh()
end

function MiniUIAccountSecurityCtrl:OnRemove()
end

function MiniUIAccountSecurityCtrl:OnBtnBackClick()
  GetInst("MiniUIManager"):CloseUI("MiniUIAccountSecurityAutoGen")
  LoginPopUIMgr:PopEventHandle()
end

function MiniUIAccountSecurityCtrl:OnBtnCloseClick()
  GetInst("MiniUIManager"):CloseUI("MiniUIAccountSecurityAutoGen")
  LoginPopUIMgr:ClearReturnEvent()
end
