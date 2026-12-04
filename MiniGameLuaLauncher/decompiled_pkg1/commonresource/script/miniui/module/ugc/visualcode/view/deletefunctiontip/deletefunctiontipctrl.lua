local deleteFunctionTipCtrl = Class("deleteFunctionTipCtrl", ClassList.UIBaseCtrl)

function deleteFunctionTipCtrl:Create(param)
  return ClassList.deleteFunctionTipCtrl.new(param)
end

function deleteFunctionTipCtrl:Init(param)
  self.super:Init(param)
end

function deleteFunctionTipCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self:RegisetEvent()
end

function deleteFunctionTipCtrl:Refresh()
  self.super:Refresh()
  local num = #self.model.data.info
  self.view.widgets.list:setNumItems(num)
end

function deleteFunctionTipCtrl:Reset()
  self.super:Reset()
end

function deleteFunctionTipCtrl:FGUIHandleEvent(eventName)
end

function deleteFunctionTipCtrl:RegisetEvent()
  FuiRegCallBack(self.view.widgets.list, "GList.itemRenderer", function(comp, idx, obj)
    self:ListItemRenderer(comp, idx, obj)
  end)
  FuiRegEventAutoRecycle(self.view.widgets.cancelBtn, UIEventType_Click, cc.handler(self, self.CancelClick), 101)
  FuiRegEventAutoRecycle(self.view.widgets.okBtn, UIEventType_Click, cc.handler(self, self.OkClick), 101)
end

function deleteFunctionTipCtrl:ListItemRenderer(comp, idx, obj)
  local data = self.model.data.info[idx + 1]
  self.view:ListItemRenderer(data, idx, obj)
end

function deleteFunctionTipCtrl:OkClick()
  if self.model.data.callBack then
    self.model.data.callBack(true)
  end
  self:Close()
end

function deleteFunctionTipCtrl:CancelClick()
  self:Close()
end

function deleteFunctionTipCtrl:Close()
  GetInst("MiniUIManager"):CloseUI("deleteFunctionTipAutoGen")
end
