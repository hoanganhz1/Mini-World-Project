local UGCSelectorDescTipCtrl = Class("UGCSelectorDescTipCtrl", ClassList.UIBaseCtrl)

function UGCSelectorDescTipCtrl:Create(param)
  return ClassList.UGCSelectorDescTipCtrl.new(param)
end

function UGCSelectorDescTipCtrl:Init(param)
  self.super:Init(param)
  self._msgHandler = GetInst("UGCSelectorMsgHandler")
end

function UGCSelectorDescTipCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self:RegisetEvent()
end

function UGCSelectorDescTipCtrl:Refresh()
  self.super:Refresh()
  self.view.widgets.list:setNumItems(1)
end

function UGCSelectorDescTipCtrl:Reset()
  self.super:Reset()
end

function UGCSelectorDescTipCtrl:OnRemove()
end

function UGCSelectorDescTipCtrl:FGUIHandleEvent(eventName)
end

function UGCSelectorDescTipCtrl:RegisetEvent()
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list, "GList.itemRenderer", function(comp, idx, obj)
    self:ListItemRenderer(comp, idx, obj)
  end)
  self.view.widgets.closeBtn:addEventListener(UIEventType_Click, self.closeClick, 100)
end

function UGCSelectorDescTipCtrl:ListItemRenderer(comp, idx, obj)
  self.view:ListItemRenderer(self.model.data, obj)
end

function UGCSelectorDescTipCtrl:closeClick()
  self._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_BLOCK_DESC_WINDOW)
  GetInst("MiniUIManager"):CloseUI("UGCSelectorDescTipAutoGen")
end
