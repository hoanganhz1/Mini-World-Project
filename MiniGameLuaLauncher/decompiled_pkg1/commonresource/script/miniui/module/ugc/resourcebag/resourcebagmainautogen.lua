local ResourceBagMainAutoGen = Class("ResourceBagMainAutoGen", ClassList.MiniUICommonNodeClass)
local ResourceBagMainCtrl, ResourceBagMainModel, ResourceBagMainView = GetInst("MiniUIManager"):GetMVC("ResourceBagMainAutoGen")

function ResourceBagMainAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("ResourceBagMainAutoGen", {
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

function ResourceBagMainAutoGen:onShow()
  self.ctrl:Refresh()
end

function ResourceBagMainAutoGen:onHide()
  self.ctrl:Reset()
end

function ResourceBagMainAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:OnRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function ResourceBagMainCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mask, UIEventType_Click, function(obj, context)
    if self.MaskClick then
      self:MaskClick(obj, context)
    end
  end)
end

function ResourceBagMainView:GetHandleNodes()
  self.widgets = {}
end
