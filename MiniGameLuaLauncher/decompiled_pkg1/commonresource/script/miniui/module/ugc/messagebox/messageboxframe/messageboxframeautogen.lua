local MessageBoxFrameAutoGen = ClassEx("MessageBoxFrameAutoGen", ClassList.MiniUICommonNodeClass)
local MessageBoxFrameCtrl, MessageBoxFrameModel, MessageBoxFrameView = GetInst("MiniUIManager"):GetMVC("MessageBoxFrameAutoGen")

function MessageBoxFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("MessageBoxFrameAutoGen", {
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

function MessageBoxFrameAutoGen:onShow()
  self.ctrl:Refresh()
end

function MessageBoxFrameAutoGen:onHide()
  self.ctrl:Reset()
end

function MessageBoxFrameAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function MessageBoxFrameCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.messageBoxFrameCloseBtn, UIEventType_Click, function(obj, context)
    if self.MessageBoxFrameCloseBtnClick then
      self:MessageBoxFrameCloseBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.messageBoxFrameLeftBtn, UIEventType_Click, function(obj, context)
    if self.MessageBoxFrameLeftBtnClick then
      self:MessageBoxFrameLeftBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.messageBoxFrameRightBtn, UIEventType_Click, function(obj, context)
    if self.MessageBoxFrameRightBtnClick then
      self:MessageBoxFrameRightBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.messageBoxFrameCenterBtn, UIEventType_Click, function(obj, context)
    if self.MessageBoxFrameCenterBtnClick then
      self:MessageBoxFrameCenterBtnClick(obj, context)
    end
  end)
end

function MessageBoxFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.messageBoxFrameCloseBtn = self.root:getChild("MessageBoxFrameCloseBtn")
  self.widgets.messageBoxFrameLeftBtn = self.root:getChild("MessageBoxFrameLeftBtn")
  self.widgets.messageBoxFrameRightBtn = self.root:getChild("MessageBoxFrameRightBtn")
  self.widgets.messageBoxFrameCenterBtn = self.root:getChild("MessageBoxFrameCenterBtn")
end
