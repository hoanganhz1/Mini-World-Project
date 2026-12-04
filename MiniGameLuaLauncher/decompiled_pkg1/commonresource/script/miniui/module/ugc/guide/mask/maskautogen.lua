local MaskAutoGen = Class("MaskAutoGen", ClassList.MiniUICommonNodeClass)
local MaskCtrl, MaskModel, MaskView = GetInst("MiniUIManager"):GetMVC("MaskAutoGen")

function MaskAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("MaskAutoGen", {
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

function MaskAutoGen:onShow()
  self.ctrl:Refresh()
end

function MaskAutoGen:onHide()
  self.ctrl:Reset()
end

function MaskAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function MaskCtrl:RegisterUIEvents()
end

function MaskView:GetHandleNodes()
  self.widgets = {}
end
