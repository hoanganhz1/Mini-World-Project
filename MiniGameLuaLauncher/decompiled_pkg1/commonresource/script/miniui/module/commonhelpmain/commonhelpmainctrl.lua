local commonHelpMainCtrl = Class("commonHelpMainCtrl", ClassList.UIBaseCtrl)

function commonHelpMainCtrl:Create(param)
  return ClassList.commonHelpMainCtrl.new(param)
end

function commonHelpMainCtrl:Init(param)
  self.super:Init(param)
end

function commonHelpMainCtrl:Start()
  self.super:Start()
end

function commonHelpMainCtrl:Refresh()
  self.super:Refresh()
  local param = self.model:GetIncomingParam()
  self.view:InitView(param)
end

function commonHelpMainCtrl:Reset()
  self.super:Reset()
end

function commonHelpMainCtrl:FGUIHandleEvent(eventName)
end

function commonHelpMainCtrl:Btn_closeClick()
  CloseCommonHelp()
end

return commonHelpMainCtrl
