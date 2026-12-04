local ShopKillEffectAutoGen = Class("ShopKillEffectAutoGen", ClassList.MiniUICommonNodeClass)
local ShopKillEffectCtrl, ShopKillEffectModel, ShopKillEffectView = GetInst("MiniUIManager"):GetMVC("ShopKillEffectAutoGen")

function ShopKillEffectAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("ShopKillEffectAutoGen", {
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

function ShopKillEffectAutoGen:onShow()
  self.ctrl:Refresh()
end

function ShopKillEffectAutoGen:onHide()
  self.ctrl:Reset()
end

function ShopKillEffectAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function ShopKillEffectCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n6, UIEventType_Click, function(obj, context)
    if self.N6Click then
      self:N6Click(obj, context)
    end
  end)
end

function ShopKillEffectView:GetHandleNodes()
  self.widgets = {}
  self.widgets.n6 = self.root:getChild("n6")
end
