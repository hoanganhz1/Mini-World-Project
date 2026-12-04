local BlockDescTipCtrl = Class("BlockDescTipCtrl", ClassList.UIBaseCtrl)

function BlockDescTipCtrl:Create(param)
  return ClassList.BlockDescTipCtrl.new(param)
end

function BlockDescTipCtrl:Init(param)
  self.super:Init(param)
  self._msgHandler = GetInst("VisualCodeMsgHandler")
end

function BlockDescTipCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self:RegisetEvent()
end

function BlockDescTipCtrl:Refresh()
  self.super:Refresh()
  self.view.widgets.list:setNumItems(1)
end

function BlockDescTipCtrl:Reset()
  self.super:Reset()
end

function BlockDescTipCtrl:OnRemove()
end

function BlockDescTipCtrl:FGUIHandleEvent(eventName)
end

function BlockDescTipCtrl:RegisetEvent()
  FuiRegCallBack(self.view.widgets.list, "GList.itemRenderer", function(comp, idx, obj)
    self:ListItemRenderer(comp, idx, obj)
  end)
  FuiRegEventAutoRecycle(self.view.widgets.closeBtn, UIEventType_Click, cc.handler(self, self.closeClick), 101)
end

function BlockDescTipCtrl:ListItemRenderer(comp, idx, obj)
  self.view:ListItemRenderer(self.model.data, obj)
end

function BlockDescTipCtrl:closeClick()
  self._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_BLOCK_DESC_WINDOW)
  GetInst("MiniUIManager"):CloseUI("BlockDescTipAutoGen")
end
