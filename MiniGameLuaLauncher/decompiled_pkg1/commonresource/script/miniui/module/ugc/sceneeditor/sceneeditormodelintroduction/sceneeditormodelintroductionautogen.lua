local SceneEditorModelIntroductionAutoGen = Class("SceneEditorModelIntroductionAutoGen", ClassList.MiniUICommonNodeClass)
local ModelIntroductionCtrl, ModelIntroductionModel, ModelIntroductionView = GetInst("MiniUIManager"):GetMVC("SceneEditorModelIntroductionAutoGen")

function SceneEditorModelIntroductionAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("SceneEditorModelIntroductionAutoGen", {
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

function SceneEditorModelIntroductionAutoGen:onShow()
  self.ctrl:Refresh()
end

function SceneEditorModelIntroductionAutoGen:onHide()
  self.ctrl:Reset()
end

function SceneEditorModelIntroductionAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function ModelIntroductionCtrl:RegisterUIEvents()
end

function ModelIntroductionView:GetHandleNodes()
  self.widgets = {}
end
