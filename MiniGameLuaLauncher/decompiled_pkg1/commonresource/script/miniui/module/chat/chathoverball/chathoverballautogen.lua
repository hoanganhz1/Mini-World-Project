local ChatHoverBallAutoGen = Class("ChatHoverBallAutoGen", ClassList.MiniUICommonNodeClass)
local ChatHoverBallCtrl, ChatHoverBallModel, ChatHoverBallView = GetInst("MiniUIManager"):GetMVC("ChatHoverBallAutoGen")

function ChatHoverBallAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("ChatHoverBallAutoGen", {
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

function ChatHoverBallAutoGen:onShow()
  self.ctrl:Refresh()
end

function ChatHoverBallAutoGen:onHide()
  self.ctrl:Reset()
end

function ChatHoverBallAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function ChatHoverBallCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_hoverBall, UIEventType_Click, function(obj, context)
    if self.Btn_hoverBallClick then
      self:Btn_hoverBallClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_hoverBall, UIEventType_TouchBegin, function(obj, context)
    if self.Btn_hoverBallTouchBegin then
      self:Btn_hoverBallTouchBegin(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_hoverBall, UIEventType_TouchEnd, function(obj, context)
    if self.Btn_hoverBallTouchEnd then
      self:Btn_hoverBallTouchEnd(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_hoverBall, UIEventType_TouchMove, function(obj, context)
    if self.Btn_hoverBallTouchMove then
      self:Btn_hoverBallTouchMove(obj, context)
    end
  end)
end

function ChatHoverBallView:GetHandleNodes()
  self.root:SetFrameLevel(3000)
  self.widgets = {}
  self.widgets.btn_hoverBall = self.root:getChild("btn_hoverBall")
end
