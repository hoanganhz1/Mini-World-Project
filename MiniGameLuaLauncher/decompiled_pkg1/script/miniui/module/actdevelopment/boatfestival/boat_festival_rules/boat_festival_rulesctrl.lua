local boat_festival_rulesCtrl = Class("boat_festival_rulesCtrl", ClassList.UIBaseCtrl)

function boat_festival_rulesCtrl:Create(param)
  return ClassList.boat_festival_rulesCtrl.new(param)
end

function boat_festival_rulesCtrl:Init(param)
  self.super:Init(param)
end

function boat_festival_rulesCtrl:Start()
  self.super:Start()
end

function boat_festival_rulesCtrl:Refresh()
  self.super:Refresh()
  local param = self.model:GetIncomingParam()
  if param then
    self.view.widgets.content:setText(param)
  end
end

function boat_festival_rulesCtrl:Reset()
  self.super:Reset()
end

function boat_festival_rulesCtrl:FGUIHandleEvent(eventName)
end

function boat_festival_rulesCtrl:FrameClosebtnClick()
  GetInst("MiniUIManager"):CloseUI("boat_festival_rulesAutoGen")
end
