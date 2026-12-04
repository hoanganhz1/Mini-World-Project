local TransferBoxAutoGen = Class("TransferBoxAutoGen", ClassList.MiniUICommonNodeClass)
local TransferBoxCtrl, TransferBoxModel, TransferBoxView = GetInst("MiniUIManager"):GetMVC("TransferBoxAutoGen")

function TransferBoxAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("TransferBoxAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function TransferBoxAutoGen:onShow()
  self.ctrl:Refresh()
end

function TransferBoxAutoGen:onHide()
  self.ctrl:Reset()
end

function TransferBoxAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
  GetInst("CloudPortalInterface"):SetShowPanel(false, 2)
end

function TransferBoxCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.button_close, UIEventType_Click, function(obj, context)
    if self.Button_closeClick then
      self:Button_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.button_sure, UIEventType_Click, function(obj, context)
    if self.Button_sureClick then
      self:Button_sureClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.button_cancel, UIEventType_Click, function(obj, context)
    if self.Button_cancelClick then
      self:Button_cancelClick(obj, context)
    end
  end)
end

function TransferBoxView:GetHandleNodes()
  self.widgets = {}
  self.widgets.content = self.root:getChildByPath("mainframe.m2_content")
  self.widgets.inviteLabel = self.root:getChildByPath("mainframe.m2_inviteLabel")
  self.widgets.button_close = self.root:getChildByPath("mainframe.m2_button_close")
  self.widgets.button_sure = self.root:getChildByPath("mainframe.m2_button_sure")
  self.widgets.button_cancel = self.root:getChildByPath("mainframe.m2_button_cancel")
end
