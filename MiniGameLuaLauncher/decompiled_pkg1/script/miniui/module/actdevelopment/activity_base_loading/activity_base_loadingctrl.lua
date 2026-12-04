local activity_base_loadingCtrl = Class("activity_base_loadingCtrl", ClassList.UIBaseCtrl)

function activity_base_loadingCtrl:Create(param)
  return ClassList.activity_base_loadingCtrl.new(param)
end

function activity_base_loadingCtrl:Init(param)
  self.super:Init(param)
end

function activity_base_loadingCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.view.root:makeFullScreen()
end

function activity_base_loadingCtrl:Refresh()
  self.super:Refresh()
end

function activity_base_loadingCtrl:Reset()
  self.super:Reset()
end

function activity_base_loadingCtrl:FGUIHandleEvent(eventName)
end
