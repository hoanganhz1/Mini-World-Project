local main_speed_dating_loadingCtrl = Class("main_speed_dating_loadingCtrl", ClassList.UIBaseCtrl)

function main_speed_dating_loadingCtrl:Create(param)
  return ClassList.main_speed_dating_loadingCtrl.new(param)
end

function main_speed_dating_loadingCtrl:Init(param)
  self.super:Init(param)
end

function main_speed_dating_loadingCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.loadingSpeed = 5
  self.schedulerKey = GetInst("MiniUIScheduler"):regPrivate(comp, function()
    self:OnUpdate()
  end, 0, -1, 0.05, false)
end

function main_speed_dating_loadingCtrl:Refresh()
  self.super:Refresh()
  self.view.root:SetFrameStrata(FS_TOOLTIP)
end

function main_speed_dating_loadingCtrl:Reset()
  self.super:Reset()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
end

function main_speed_dating_loadingCtrl:FGUIHandleEvent(eventName)
end

function main_speed_dating_loadingCtrl:OnUpdate()
  local angle = self.view.widgets.loading:getRotation()
  angle = angle + self.loadingSpeed
  if 360 < angle then
    angle = angle - 360
  end
  self.view.widgets.loading:setRotation(angle)
end
