local IceFieldHomePageRedPointCtrl = ClassEx("IceFieldHomePageRedPointCtrl")
local instance

function IceFieldHomePageRedPointCtrl:GetInst()
  if instance == nil then
    instance = ClassList.IceFieldHomePageRedPointCtrl.instance()
  end
  return instance
end

function IceFieldHomePageRedPointCtrl:Init()
  self.Local_KV_Hollow_Night_Guide_1 = "Local_KV_Hollow_Night_Guide_1"
  self.Local_KV_Hollow_Night_Guide_2 = "Local_KV_Hollow_Night_Guide_2"
  self.Local_KV_Hollow_Night_Guide_3 = "Local_KV_Hollow_Night_Guide_3"
  self.Local_KV_Hollow_Night_Guide_MD5 = "Local_KV_Hollow_Night_Guide_MD5"
end

function IceFieldHomePageRedPointCtrl:CheckTaskRedByTab(taskTabIdx)
  local cfgtaskList = GetInst("IceFieldHomePageInterface"):GetTaskCfg()
  local tagType = taskTabIdx
  if not cfgtaskList[tagType] then
    return false
  end
  local cfgtask = cfgtaskList[tagType]
  for index, oneTask in ipairs(cfgtask) do
    local task = GetInst("IceFieldHomePageData"):GetTaskDataFromUserData(oneTask.task_id)
    if task and task.status == 1 then
      return true
    end
  end
  return false
end

function IceFieldHomePageRedPointCtrl:CheckAllTaskTabRed()
  local taskTab1 = self:CheckTaskRedByTab(1)
  local taskTab2 = self:CheckTaskRedByTab(2)
  local taskTab3 = self:CheckTaskRedByTab(3)
  return taskTab1 or taskTab2 or taskTab3
end

function IceFieldHomePageRedPointCtrl:CheckGuideNodeRed(nodeIdx)
  if not nodeIdx then
    return false
  end
  local targetKey = self.Local_KV_Hollow_Night_Guide_MD5 .. tostring(nodeIdx)
  local data = getkv(targetKey)
  local nowMd5 = GetInst("IceFieldHomePageInterface"):GetGuideNodeCfgMD5(nodeIdx)
  if data and data == nowMd5 then
    return false
  end
  return true
end

function IceFieldHomePageRedPointCtrl:SaveGuideNodeMd5(nodeIdx)
  if not nodeIdx then
    return
  end
  local targetKey = self.Local_KV_Hollow_Night_Guide_MD5 .. tostring(nodeIdx)
  local nowMd5 = GetInst("IceFieldHomePageInterface"):GetGuideNodeCfgMD5(nodeIdx)
  setkv(targetKey, nowMd5)
end

function IceFieldHomePageRedPointCtrl:TestSaveGuideNodeMd5(nodeIdx, value)
  if not nodeIdx then
    return
  end
  local targetKey = self.Local_KV_Hollow_Night_Guide_MD5 .. tostring(nodeIdx)
  setkv(targetKey, value)
end

function IceFieldHomePageRedPointCtrl:CheckAllGuideNodeRed()
  local bigTab1 = self:CheckGuideNodeRed(1)
  local bigTab2 = self:CheckGuideNodeRed(2)
  local bigTab3 = self:CheckGuideNodeRed(3)
  return bigTab1 or bigTab2 or bigTab3
end

function IceFieldHomePageRedPointCtrl:CheckAllActivityRed()
  local bigTab1 = self:CheckBigTabRed(1)
  local bigTab2 = self:CheckBigTabRed(2)
  MiniLog("IceFieldHomePageRedPointCtrl:CheckAllActivityRed()", bigTab1, bigTab2)
  self.allRedCache = bigTab1 or bigTab2
  return self.allRedCache
end

function IceFieldHomePageRedPointCtrl:GetCacheAllActivityRed()
  if self.allRedCache ~= nil then
    return self.allRedCache
  end
end

function IceFieldHomePageRedPointCtrl:CheckBigTabRed(tabType)
  local isRed = false
  if tabType == 1 then
    isRed = self:CheckAllGuideNodeRed()
  elseif tabType == 2 then
    isRed = self:CheckAllTaskTabRed()
  end
  return isRed
end
