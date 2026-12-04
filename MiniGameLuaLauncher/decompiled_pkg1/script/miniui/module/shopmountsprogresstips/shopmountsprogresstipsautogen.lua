local shopMountsProgressTipsAutoGen = Class("shopMountsProgressTipsAutoGen", ClassList.MiniUICommonNodeClass)
local shopMountsProgressTipsCtrl, shopMountsProgressTipsModel, shopMountsProgressTipsView = GetInst("MiniUIManager"):GetMVC("shopMountsProgressTipsAutoGen")

function shopMountsProgressTipsAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("shopMountsProgressTipsAutoGen", {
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

function shopMountsProgressTipsAutoGen:onShow()
  self.ctrl:Refresh()
end

function shopMountsProgressTipsAutoGen:onHide()
  self.ctrl:Reset()
end

function shopMountsProgressTipsAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function shopMountsProgressTipsCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.sureBtn, UIEventType_Click, function(obj, context)
    if self.SureBtnClick then
      self:SureBtnClick(obj, context)
    end
  end)
end

function shopMountsProgressTipsView:GetHandleNodes()
  self.widgets = {}
  self.widgets.sureBtn = self.root:getChild("sureBtn")
end
