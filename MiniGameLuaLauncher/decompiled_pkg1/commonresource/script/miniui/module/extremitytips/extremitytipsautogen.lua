local extremityTipsAutoGen = Class("extremityTipsAutoGen", ClassList.MiniUICommonNodeClass)
local extremityTipsCtrl, extremityTipsModel, extremityTipsView = GetInst("MiniUIManager"):GetMVC("extremityTipsAutoGen")

function extremityTipsAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("extremityTipsAutoGen", {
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

function extremityTipsAutoGen:onShow()
  self.ctrl:Refresh()
end

function extremityTipsAutoGen:onHide()
  self.ctrl:Reset()
end

function extremityTipsAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function extremityTipsCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_empty, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
end

function extremityTipsView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.btn_empty = self.root:getChild("btn_empty")
end

return extremityTipsAutoGen
