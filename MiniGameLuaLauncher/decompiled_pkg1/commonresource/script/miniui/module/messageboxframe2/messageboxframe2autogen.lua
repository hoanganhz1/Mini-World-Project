local MessageBoxFrame2AutoGen = Class("MessageBoxFrame2AutoGen", ClassList.MiniUICommonNodeClass)
local MessageBoxFrame2Ctrl, MessageBoxFrame2Model, MessageBoxFrame2View = GetInst("MiniUIManager"):GetMVC("MessageBoxFrame2AutoGen")

function MessageBoxFrame2AutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("MessageBoxFrame2AutoGen", {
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

function MessageBoxFrame2AutoGen:onShow()
  self.ctrl:Refresh()
end

function MessageBoxFrame2AutoGen:onHide()
  self.ctrl:Reset()
end

function MessageBoxFrame2AutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function MessageBoxFrame2Ctrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_left, UIEventType_Click, function(obj, context)
    if self.Btn_leftClick then
      self:Btn_leftClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_center, UIEventType_Click, function(obj, context)
    if self.Btn_centerClick then
      self:Btn_centerClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_right, UIEventType_Click, function(obj, context)
    if self.Btn_rightClick then
      self:Btn_rightClick(obj, context)
    end
  end)
end

function MessageBoxFrame2View:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.btn_left = self.root:getChild("btn_left")
  self.widgets.btn_center = self.root:getChild("btn_center")
  self.widgets.btn_right = self.root:getChild("btn_right")
  self.widgets.loader_icon = self.widgets.btn_right:getChild("loader_icon")
  self.widgets.rbl_title = self.root:getChild("rbl_title")
  self.widgets.rbl_content = self.root:getChild("rbl_content")
  self.controller_btnsType = self.root:getController("btnsType")
end
