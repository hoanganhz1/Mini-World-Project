local strongPopQueueSetGroup = Class("strongPopQueueSetGroup")
local minGroupIndex = -1
local saveGroupInfo = {}

function strongPopQueueSetGroup:Invoke(data)
  self.groupInfo = {}
  MiniLog("set group data is", #data)
  local groupData = self:GetGroupInfo(data)
  self:SetGroup(groupData)
  self:GetCurrentUseGroup(data)
  strongPopQueueMgr:OnSetGroupComplete()
end

function strongPopQueueSetGroup:GetGroupInfo(data)
  self:GetMinGroupIndex(data)
  local retTable = self:GetCurrentGroup(data)
  return retTable
end

function strongPopQueueSetGroup:GetMinGroupIndex(data)
  for _, value in ipairs(data) do
    local num = 0
    num = self:GetPopCfgGroupIndex(value, 0)
    if minGroupIndex == -1 then
      minGroupIndex = num
    end
    minGroupIndex = math.min(minGroupIndex, num)
  end
end

function strongPopQueueSetGroup:GetPopCfgGroupIndex(cfg, defultValue)
  local num = defultValue
  local value = cfg
  local saveIndex = self:GetSaveGroupInfo(value)
  if saveIndex then
    num = saveIndex
  else
    local popRecord = strongPopQueueRecord:GetCfgPopRecord(value)
    if popRecord and popRecord.groupNum then
      num = popRecord.groupNum
    end
  end
  return num
end

function strongPopQueueSetGroup:GetCurrentGroup(data)
  local retTable = {}
  for _, value in ipairs(data) do
    local currentNum = self:GetPopCfgGroupIndex(value, minGroupIndex)
    self:SetSaveGroupInfo(value, currentNum)
    if currentNum == minGroupIndex or currentNum == 0 then
      table.insert(retTable, value)
    end
  end
  return retTable
end

function strongPopQueueSetGroup:GetSaveGroupInfo(value)
  if saveGroupInfo[value.popType] and saveGroupInfo[value.popType][value.cfg.id] then
    return saveGroupInfo[value.popType][value.cfg.id]
  end
  return nil
end

function strongPopQueueSetGroup:SetSaveGroupInfo(value, index)
  if not saveGroupInfo[value.popType] then
    saveGroupInfo[value.popType] = {}
  end
  if not saveGroupInfo[value.popType][value.cfg.id] then
    saveGroupInfo[value.popType][value.cfg.id] = index
  end
end

function strongPopQueueSetGroup:SetPopViewNum(data)
  local retTable = {}
  local popViewNume = 0
  for index, value in ipairs(data) do
    if value.popType == strongPopQueueCfg.popType_strongPopView then
      popViewNume = popViewNume + 1
      if popViewNume <= strongPopQueueCfg.maxPopViewNum then
        table.insert(retTable, value)
      end
    else
      table.insert(retTable, value)
    end
  end
  return retTable
end

function strongPopQueueSetGroup:SetGroup(data)
  for i, v in ipairs(data) do
    local groupIndex, itemIndex = math.modf(i / strongPopQueueCfg.groupNum)
    groupIndex = groupIndex + 1
    itemIndex = itemIndex * strongPopQueueCfg.groupNum
    if itemIndex == 0 then
      itemIndex = strongPopQueueCfg.groupNum
      groupIndex = groupIndex - 1
    end
    if not self.groupInfo[groupIndex] then
      self.groupInfo[groupIndex] = {}
    end
    self.groupInfo[groupIndex][itemIndex] = v
  end
end

function strongPopQueueSetGroup:GetCurrentUseGroup(data)
  local groupIndex, itemIndex = 1, 1
  for i, v in ipairs(data) do
    data[i] = nil
  end
  local currentGroup = self.groupInfo[groupIndex]
  if currentGroup then
    for i = itemIndex, #currentGroup do
      table.insert(data, currentGroup[i])
    end
  end
end

function strongPopQueueSetGroup:GetSaveMinGroupIndex()
  return minGroupIndex
end

function strongPopQueueSetGroup:OnSwitchAccount()
  minGroupIndex = -1
  saveGroupInfo = {}
end

if not _G.strongPopQueueSetGroup then
  _G.strongPopQueueSetGroup = strongPopQueueSetGroup.new()
end
