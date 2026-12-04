local main_miniWorker_rulesCtrl = Class("main_miniWorker_rulesCtrl", ClassList.UIBaseCtrl)

function main_miniWorker_rulesCtrl:Create(param)
  return ClassList.main_miniWorker_rulesCtrl.new(param)
end

function main_miniWorker_rulesCtrl:Init(param)
  self.super:Init(param)
end

function main_miniWorker_rulesCtrl:Start()
  self.super:Start()
end

function main_miniWorker_rulesCtrl:Refresh()
  self.super:Refresh()
  local param = self.model:GetIncomingParam()
  if param then
    self.view.widgets.content:setText(param)
  end
end

function main_miniWorker_rulesCtrl:Reset()
  self.super:Reset()
end

function main_miniWorker_rulesCtrl:FGUIHandleEvent(eventName)
end

function main_miniWorker_rulesCtrl:FrameClosebtnClick()
  GetInst("MiniUIManager"):CloseUI("main_miniWorker_rulesAutoGen")
end
