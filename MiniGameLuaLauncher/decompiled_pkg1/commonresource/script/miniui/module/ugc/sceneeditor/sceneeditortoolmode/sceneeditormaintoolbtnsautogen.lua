local SceneEditorMainToolBtnsAutoGen = Class("SceneEditorMainToolBtnsAutoGen", ClassList.MiniUICommonNodeClass)
local SceneEditorMainToolBtnsCtrl, SceneEditorMainToolBtnsModel, SceneEditorMainToolBtnsView = GetInst("MiniUIManager"):GetMVC("SceneEditorMainToolBtnsAutoGen")

function SceneEditorMainToolBtnsAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("SceneEditorMainToolBtnsAutoGen", {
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

function SceneEditorMainToolBtnsAutoGen:onShow()
  self.ctrl:Refresh()
end

function SceneEditorMainToolBtnsAutoGen:onHide()
  self.ctrl:Reset()
end

function SceneEditorMainToolBtnsAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function SceneEditorMainToolBtnsCtrl:RegisterUIEvents()
end

function SceneEditorMainToolBtnsView:GetHandleNodes()
  self.widgets = {}
end
