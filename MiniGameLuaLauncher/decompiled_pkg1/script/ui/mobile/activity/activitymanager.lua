local ActivityManager = Class("ActivityManager")

function ActivityManager:Init()
  self.currentActivity = {ZhaiYueActivity}
  if #self.currentActivity == 0 then
    print("not have zhaiyue activity")
  end
end

function ActivityManager:OnEnterLobby()
  for i, v in ipairs(self.currentActivity) do
    v:onEnterLobby()
  end
end

function ActivityManager:TriggerOnLine()
  for i, v in ipairs(self.currentActivity) do
    v:TriggerOnLine(os.time())
    v:TriggerEveryOnLine(os.time() + 10)
    v.EnterStartTime = 0
    v.CurrentMapId = 0
  end
end

function ActivityManager:OnEnterMap(mapId)
  for i, v in ipairs(self.currentActivity) do
    v.EnterStartTime = os.time()
    v.CurrentMapId = mapId
  end
end

function ActivityManager:TriggerAddFriend()
  for i, v in ipairs(self.currentActivity) do
    v:TriggerAddFriend()
  end
end

function ActivityManager:CanOpeateUI()
  for i, v in ipairs(self.currentActivity) do
    if not v:CanOperateUI() then
      return false
    end
  end
  return true
end

function ActivityManager:GetInst()
  if not _G.ActivityManager then
    _G.ActivityManager = ClassList.ActivityManager.instance()
    self:Init()
  end
  return _G.ActivityManager
end

ActivityManager:GetInst()
