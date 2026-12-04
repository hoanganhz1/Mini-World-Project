local CompMsgDetailFrameAutoGen = Class("CompMsgDetailFrameAutoGen", ClassList.MiniUICommonNodeClass)
local CompMsgDetailFrameCtrl, CompMsgDetailFrameModel, CompMsgDetailFrameView = GetInst("MiniUIManager"):GetMVC("CompMsgDetailFrameAutoGen")

function CompMsgDetailFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("CompMsgDetailFrameAutoGen", {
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

function CompMsgDetailFrameAutoGen:onShow()
  self.ctrl:Refresh()
end

function CompMsgDetailFrameAutoGen:onHide()
  self.ctrl:Reset()
end

function CompMsgDetailFrameAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function CompMsgDetailFrameCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_preMsg, UIEventType_Click, function(obj, context)
    if self.Btn_preMsgClick then
      self:Btn_preMsgClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_nextMsg, UIEventType_Click, function(obj, context)
    if self.Btn_nextMsgClick then
      self:Btn_nextMsgClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
end

function CompMsgDetailFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_preMsg = self.root:getChild("btn_preMsg")
  self.widgets.btn_nextMsg = self.root:getChild("btn_nextMsg")
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.lbl_title = self.root:getChild("lbl_title")
  self.widgets.flag_new = self.root:getChild("flag_new")
  self.widgets.panel_container = self.root:getChild("container")
  self.widgets.panel_msgcontainer = self.root:getChild("msgContainer")
end
