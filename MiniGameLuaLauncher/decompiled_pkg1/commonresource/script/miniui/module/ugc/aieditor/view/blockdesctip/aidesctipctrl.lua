local AIDescTipCtrl = Class("AIDescTipCtrl", ClassList.UIBaseCtrl)

function AIDescTipCtrl:Create(param)
  return ClassList.AIDescTipCtrl.new(param)
end

function AIDescTipCtrl:Init(param)
  self.super:Init(param)
  self._msgHandler = GetInst("UgcMsgHandler"):GetAIEditor()
end

function AIDescTipCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self:RegisetEvent()
end

function AIDescTipCtrl:Refresh()
  self.super:Refresh()
  self.view.widgets.list:setNumItems(1)
end

function AIDescTipCtrl:Reset()
  self.super:Reset()
end

function AIDescTipCtrl:OnRemove()
  GetInst("UGCCommon"):AddComonPackage()
end

function AIDescTipCtrl:FGUIHandleEvent(eventName)
end

function AIDescTipCtrl:RegisetEvent()
  GetInst("AIEditorFunction"):SetCallBack(self.view.widgets.list, "GList.itemRenderer", function(comp, idx, obj)
    self:ListItemRenderer(comp, idx, obj)
  end)
  self.view.widgets.closeBtn:addEventListener(UIEventType_Click, cc.handler(self, self.closeClick), 101)
end

function AIDescTipCtrl:ListItemRenderer(comp, idx, obj)
  self.view:ListItemRenderer(self.model.data, obj)
end

function AIDescTipCtrl:closeClick()
  self._msgHandler:dispatcher(AIDefine.msg.CLOSE_BLOCK_DESC_WINDOW)
  GetInst("MiniUIManager"):CloseUI("AIDescTipAutoGen")
end
