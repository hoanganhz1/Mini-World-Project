local SceneEditorObjInspectorAutoGen = Class("SceneEditorObjInspectorAutoGen", ClassList.MiniUICommonNodeClass)
local SceneEditorObjInspectorCtrl, SceneEditorObjInspectorModel, SceneEditorObjInspectorView = GetInst("MiniUIManager"):GetMVC("SceneEditorObjInspectorAutoGen")

function SceneEditorObjInspectorAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("SceneEditorObjInspectorAutoGen", {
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

function SceneEditorObjInspectorAutoGen:onShow()
  self.ctrl:Refresh()
end

function SceneEditorObjInspectorAutoGen:onHide()
  self.ctrl:Reset()
end

function SceneEditorObjInspectorAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:onRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function SceneEditorObjInspectorCtrl:RegisterUIEvents()
end

function SceneEditorObjInspectorView:GetHandleNodes()
  self.widgets = {}
end
