local ManualEmitterMainAutoGen = Class("ManualEmitterMainAutoGen", ClassList.MiniUICommonNodeClass)
local ManualEmitterMainCtrl, ManualEmitterMainModel, ManualEmitterMainView = GetInst("MiniUIManager"):GetMVC("ManualEmitterMainAutoGen")

function ManualEmitterMainAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("ManualEmitterMainAutoGen", {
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

function ManualEmitterMainAutoGen:onShow()
  self.ctrl:Refresh()
end

function ManualEmitterMainAutoGen:onHide()
  self.ctrl:Reset()
end

function ManualEmitterMainAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function ManualEmitterMainCtrl:RegisterUIEvents()
end

function ManualEmitterMainView:GetHandleNodes()
  self.widgets = {}
end
