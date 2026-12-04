local MapTransitionInGameAutoGen = Class("MapTransitionInGameAutoGen", ClassList.MiniUICommonNodeClass)
local MapTransitionInGameCtrl, MapTransitionInGameModel, MapTransitionInGameView = GetInst("MiniUIManager"):GetMVC("MapTransitionInGameAutoGen")

function MapTransitionInGameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("MapTransitionInGameAutoGen", {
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

function MapTransitionInGameAutoGen:onShow()
  self.ctrl:Refresh()
end

function MapTransitionInGameAutoGen:onHide()
  if self.ctrl then
    self.ctrl:Reset()
  end
end

function MapTransitionInGameAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function MapTransitionInGameCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.playBtn, UIEventType_Click, function(obj, context)
    if self.TransitionMap then
      self:TransitionMap(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.CloseBtn_OnClick then
      self:CloseBtn_OnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.transitionBtn, UIEventType_Click, function(obj, context)
    if self.MainBtn_OnClick then
      self:MainBtn_OnClick()
    end
  end)
end

function MapTransitionInGameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.playBtn = self.root:getChild("n3")
  self.widgets.tips = self.root:getChild("n4")
  self.widgets.titleFrame = self.root:getChild("frame")
  self.widgets.title = self.widgets.titleFrame:getChild("title")
  self.widgets.closeBtn = self.widgets.titleFrame:getChild("closeButton")
  self.widgets.transitionBtn = self.root:getChild("n6")
  self.widgets.guide = self.root:getChild("n10")
  self.widgets.guideText = self.root:getChild("n11")
end
