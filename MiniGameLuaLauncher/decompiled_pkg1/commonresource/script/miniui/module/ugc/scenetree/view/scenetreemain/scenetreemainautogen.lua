local SceneTreeMainAutoGen = Class("SceneTreeMainAutoGen", ClassList.MiniUICommonNodeClass)
local SceneTreeMainCtrl, SceneTreeMainModel, SceneTreeMainView = GetInst("MiniUIManager"):GetMVC("SceneTreeMainAutoGen")

function SceneTreeMainAutoGen:init(param)
  if self.firstInit == nil then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("SceneTreeMainAutoGen", {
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

function SceneTreeMainAutoGen:onShow()
  self.ctrl:Refresh()
end

function SceneTreeMainAutoGen:onHide()
  self.ctrl:Reset()
end

function SceneTreeMainAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function SceneTreeMainCtrl:RegisterUIEvents()
end

function SceneTreeMainView:GetHandleNodes()
  self.widgets = {}
end
