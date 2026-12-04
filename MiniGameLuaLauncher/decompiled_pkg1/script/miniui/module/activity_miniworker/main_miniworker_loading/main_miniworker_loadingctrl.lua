local main_miniWorker_loadingCtrl = Class("main_miniWorker_loadingCtrl", ClassList.UIBaseCtrl)

function main_miniWorker_loadingCtrl:Create(param)
  return ClassList.main_miniWorker_loadingCtrl.new(param)
end

function main_miniWorker_loadingCtrl:Init(param)
  self.super:Init(param)
end

function main_miniWorker_loadingCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.view.root:makeFullScreen()
end

function main_miniWorker_loadingCtrl:Refresh()
  self.super:Refresh()
end

function main_miniWorker_loadingCtrl:Reset()
  self.super:Reset()
end

function main_miniWorker_loadingCtrl:FGUIHandleEvent(eventName)
end
