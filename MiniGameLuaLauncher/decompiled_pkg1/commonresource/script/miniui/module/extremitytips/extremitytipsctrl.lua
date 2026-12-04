local extremityTipsCtrl = Class("extremityTipsCtrl", ClassList.UIBaseCtrl)

function extremityTipsCtrl:Create(param)
  return ClassList.extremityTipsCtrl.new(param)
end

function extremityTipsCtrl:Init(param)
  self.super:Init(param)
end

function extremityTipsCtrl:Start()
  self.super:Start()
end

function extremityTipsCtrl:Refresh()
  self.super:Refresh()
  self.view:InitView()
  if IsUGCEditing() then
    GetInst("MiniUIManager"):ShowUI("SceneEditorMainframeAutoGen")
  end
end

function extremityTipsCtrl:Reset()
  self.super:Reset()
end

function extremityTipsCtrl:FGUIHandleEvent(eventName)
end

function extremityTipsCtrl:Btn_closeClick()
  CloseExtremityTipsFrame()
end

return extremityTipsCtrl
