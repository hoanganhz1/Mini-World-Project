local MessageBoxCheckBoxAutoGen = Class("MessageBoxCheckBoxAutoGen", ClassList.MiniUICommonNodeClass)
local MessageBoxCheckBoxCtrl, MessageBoxCheckBoxModel, MessageBoxCheckBoxView = GetInst("MiniUIManager"):GetMVC("MessageBoxCheckBoxAutoGen")

function MessageBoxCheckBoxAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("MessageBoxCheckBoxAutoGen", {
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

function MessageBoxCheckBoxAutoGen:onShow()
  self.ctrl.view.root:SetFrameStrata(FS_HIGH)
  self.ctrl.view.root:SetFrameLevel(8000)
  self.ctrl:Refresh()
end

function MessageBoxCheckBoxAutoGen:onHide()
  self.ctrl:Reset()
end

function MessageBoxCheckBoxAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function MessageBoxCheckBoxCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.button_close, UIEventType_Click, function(obj, context)
    if self.Button_closeClick then
      self:Button_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.button_cancel, UIEventType_Click, function(obj, context)
    if self.Button_cancelClick then
      self:Button_cancelClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.button_sure, UIEventType_Click, function(obj, context)
    if self.Button_sureClick then
      self:Button_sureClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.button_checkbox, UIEventType_Click, function(obj, context)
    if self.Button_checkboxClick then
      self:Button_checkboxClick(obj, context)
    end
  end)
end

function MessageBoxCheckBoxView:GetHandleNodes()
  self.widgets = {}
  self.widgets.button_close = self.root:getChild("button_close")
  self.widgets.content = self.root:getChild("m1_content")
  self.widgets.button_cancel = self.root:getChild("button_cancel")
  self.widgets.button_sure = self.root:getChild("button_sure")
  self.widgets.button_checkbox = self.root:getChild("button_checkbox")
  self.widgets.ctrl_checkBox = self.widgets.button_checkbox:getController("selStatus")
end
