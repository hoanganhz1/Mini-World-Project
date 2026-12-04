local main_loadingCtrl = Class("main_loadingCtrl", ClassList.UIBaseCtrl)

function main_loadingCtrl:Create(param)
  return ClassList.main_loadingCtrl.new(param)
end

function main_loadingCtrl:Init(param)
  self.super:Init(param)
end

function main_loadingCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function main_loadingCtrl:Refresh()
  self.super:Refresh()
end

function main_loadingCtrl:Reset()
  self.super:Reset()
end

function main_loadingCtrl:FGUIHandleEvent(eventName)
end
