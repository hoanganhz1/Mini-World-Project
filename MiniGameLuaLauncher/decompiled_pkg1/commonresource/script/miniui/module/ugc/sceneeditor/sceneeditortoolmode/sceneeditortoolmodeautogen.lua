local SceneEditorToolModeAutoGen = Class("SceneEditorToolModeAutoGen", ClassList.MiniUICommonNodeClass)
local SceneEditorToolModeCtrl, SceneEditorToolModeModel, SceneEditorToolModeView = GetInst("MiniUIManager"):GetMVC("SceneEditorToolModeAutoGen")

function SceneEditorToolModeAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("SceneEditorToolModeAutoGen", {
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

function SceneEditorToolModeAutoGen:onShow()
  self.ctrl:Refresh()
end

function SceneEditorToolModeAutoGen:onHide()
  self.ctrl:Reset()
end

function SceneEditorToolModeAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function SceneEditorToolModeCtrl:RegisterUIEvents()
end

function SceneEditorToolModeView:GetHandleNodes()
  self.widgets = {}
end
