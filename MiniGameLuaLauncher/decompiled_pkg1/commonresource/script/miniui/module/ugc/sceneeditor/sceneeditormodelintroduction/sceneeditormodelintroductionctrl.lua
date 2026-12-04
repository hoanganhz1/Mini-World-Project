local SceneEditorModelIntroductionCtrl = Class("SceneEditorModelIntroductionCtrl", ClassList.UIBaseCtrl)

function SceneEditorModelIntroductionCtrl:Create(param)
  return ClassList.SceneEditorModelIntroductionCtrl.new(param)
end

function SceneEditorModelIntroductionCtrl:Init(param)
  self.super:Init(param)
  self.msgHandler = GetInst("SceneEditorMsgHandler")
end

function SceneEditorModelIntroductionCtrl:Start()
  self.super:Start()
  self.view:InitUI()
end

function SceneEditorModelIntroductionCtrl:Refresh()
  local param = self.model:GetIncomingParam()
  if param and param.id then
    self.view:RefreshUI(param.id)
  end
end

function SceneEditorModelIntroductionCtrl:Reset()
end

function SceneEditorModelIntroductionCtrl:FGUIHandleEvent(eventName)
end
