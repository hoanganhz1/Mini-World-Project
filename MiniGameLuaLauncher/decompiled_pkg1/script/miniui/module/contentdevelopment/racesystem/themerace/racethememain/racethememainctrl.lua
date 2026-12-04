local raceThemeMainCtrl = Class("raceThemeMainCtrl", ClassList.UIBaseCtrl)

function raceThemeMainCtrl:Create(param)
  return ClassList.raceThemeMainCtrl.new(param)
end

function raceThemeMainCtrl:Init(param)
  self.super:Init(param)
end

function raceThemeMainCtrl:Start()
  self.super:Start()
  self.view:InitView()
  local IncomingData = self.model:getIncomingData()
  self.view:refreshTabBtn(IncomingData)
end

function raceThemeMainCtrl:Refresh()
  self.super:Refresh()
end

function raceThemeMainCtrl:Reset()
  self.super:Reset()
end

function raceThemeMainCtrl:FGUIHandleEvent(eventName)
end
