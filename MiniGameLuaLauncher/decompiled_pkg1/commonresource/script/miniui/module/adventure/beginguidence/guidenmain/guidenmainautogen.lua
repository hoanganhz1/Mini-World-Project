local GuidenMainAutoGen = Class("GuidenMainAutoGen", ClassList.MiniUICommonNodeClass)
local GuidenMainCtrl, GuidenMainModel, GuidenMainView = GetInst("MiniUIManager"):GetMVC("GuidenMainAutoGen")

function GuidenMainAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("GuidenMainAutoGen", {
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

function GuidenMainAutoGen:onShow()
  self.ctrl:Refresh()
end

function GuidenMainAutoGen:onHide()
  self.ctrl:Reset()
end

function GuidenMainAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function GuidenMainCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n1, UIEventType_Click, function(obj, context)
    if self.N1Click then
      self:N1Click(obj, context)
    end
  end)
end

function GuidenMainView:GetHandleNodes()
  self.widgets = {}
  self.widgets.n1 = self.root:getChild("n1")
end
