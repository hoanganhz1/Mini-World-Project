local FullGuideTmmTipAutoGen = Class("FullGuideTmmTipAutoGen", ClassList.MiniUICommonNodeClass)
local FullGuideTmmTipCtrl, FullGuideTmmTipModel, FullGuideTmmTipView = GetInst("MiniUIManager"):GetMVC("FullGuideTmmTipAutoGen")

function FullGuideTmmTipAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("FullGuideTmmTipAutoGen", {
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

function FullGuideTmmTipAutoGen:onShow()
  self.ctrl:Refresh()
end

function FullGuideTmmTipAutoGen:onHide()
  self.ctrl:Reset()
end

function FullGuideTmmTipAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function FullGuideTmmTipCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.root, UIEventType_Click, function(obj, context)
    if self.RootOnClick then
      self:RootOnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.contentBaseObj, UIEventType_Click, function(obj, context)
    context:stopPropagation()
    context:preventDefault()
  end)
end

function FullGuideTmmTipView:GetHandleNodes()
  self.widgets = {}
  self.widgets.content = self.root:getChild("m2_content")
  self.widgets.contentBaseObj = self.root:getChild("m2_contentBaseObj")
end
