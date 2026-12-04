local confirmTipCtrl = Class("confirmTipCtrl", ClassList.UIBaseCtrl)

function confirmTipCtrl:Create(param)
  return ClassList.confirmTipCtrl.new(param)
end

function confirmTipCtrl:Init(param)
  self.super:Init(param)
end

function confirmTipCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self:RegisetEvent()
end

function confirmTipCtrl:Refresh()
  self.super:Refresh()
  local data = self.model.data
  self.view:SetBtnInfo(data.leftIcon, data.rightIcon, data.leftText, data.rightText, data.leftTextColor, data.rightTextColor)
  self.view:SetShowText(self.model.data.text)
end

function confirmTipCtrl:Reset()
  self.super:Reset()
end

function confirmTipCtrl:FGUIHandleEvent(eventName)
end

function confirmTipCtrl:RegisetEvent(eventName)
  FuiRegEventAutoRecycle(self.view.widgets.okBtn, UIEventType_Click, cc.handler(self, self.OkBtnOnClick), 101)
  FuiRegEventAutoRecycle(self.view.widgets.cancelBtn, UIEventType_Click, cc.handler(self, self.CancelBtnClick), 101)
end

function confirmTipCtrl:OkBtnOnClick()
  if self.model.data.callBackRight then
    self.model.data.callBackRight()
  end
  self:Close()
end

function confirmTipCtrl:CancelBtnClick()
  if self.model.data.callBackLeft then
    self.model.data.callBackLeft()
  end
  self:Close()
end

function confirmTipCtrl:Close()
  GetInst("MiniUIManager"):CloseUI("confirmTipAutoGen")
  GetInst("UGCCommon"):AddComonPackage(true)
end
