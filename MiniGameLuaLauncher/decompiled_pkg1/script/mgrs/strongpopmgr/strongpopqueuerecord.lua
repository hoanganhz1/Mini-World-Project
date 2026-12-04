local strongPopQueueRecord = Class("strongPopQueueRecord")
local selfKey = "strongPopRecord_self"
local lastPopTime = 0
local startToCurrentPopRecord = {}
local groupTagIndex = -1

function strongPopQueueRecord:SetItemHasPop(popCfg)
  local recordTable = self:GetAllRecord()
  if not recordTable[popCfg.popType] then
    recordTable[popCfg.popType] = {}
  end
  if not startToCurrentPopRecord[popCfg.popType] then
    startToCurrentPopRecord[popCfg.popType] = {}
  end
  local strongPopRecord = self:CreateRecordInfo(popCfg)
  MiniLog("SetItemHasPop", popCfg.popType, popCfg.cfg.id)
  recordTable[popCfg.popType][popCfg.cfg.id] = strongPopRecord
  startToCurrentPopRecord[popCfg.popType][popCfg.cfg.id] = true
  setkv(selfKey, recordTable)
  lastPopTime = getServerTime()
end

function strongPopQueueRecord:CreateRecordInfo(popCfg)
  local strongPopRecord = {}
  strongPopRecord.popTime = getServerTime()
  if not popCfg.cfg.basicCondition then
    strongPopRecord.outTime = -1
  else
    strongPopRecord.outTime = popCfg.cfg.basicCondition.endTimestamp
  end
  self:GetGroupRecordIndex()
  local groupTag = groupTagIndex
  strongPopRecord.groupNum = groupTag
  return strongPopRecord
end

function strongPopQueueRecord:GetGroupRecordIndex()
  if groupTagIndex == -1 then
    local recordTable = self:GetAllRecord()
    local indexTable = {}
    local redordIndex = 1
    for cfgType, typeRecord in pairs(recordTable) do
      for i, v in pairs(typeRecord) do
        table.insert(indexTable, v.groupNum)
      end
    end
    table.sort(indexTable)
    if indexTable[1] == indexTable[#indexTable] and indexTable[1] and strongPopQueueSetGroup:GetSaveMinGroupIndex() == indexTable[1] then
      redordIndex = indexTable[1] + 1
    else
      redordIndex = indexTable[#indexTable] or redordIndex
    end
    if strongPopQueueSetGroup:GetSaveMinGroupIndex() == redordIndex then
      redordIndex = redordIndex + 1
    end
    groupTagIndex = redordIndex
  else
    return groupTagIndex
  end
end

function strongPopQueueRecord:GetAllRecord()
  return getkv(selfKey) or {}
end

function strongPopQueueRecord:CleanOutTimeData(byType)
  local recordTable = self:GetAllRecord()
  local currentTime = getServerTime()
  for cfgType, typeRecord in pairs(recordTable) do
    for i, v in pairs(typeRecord) do
      if currentTime > v.outTime and v.outTime ~= -1 then
        typeRecord[i] = nil
      end
    end
    if not next(typeRecord) then
      recordTable[cfgType] = nil
    end
  end
  setkv(selfKey, recordTable)
end

function strongPopQueueRecord:GetLastPopTime()
  return lastPopTime
end

function strongPopQueueRecord:GetCfgPopRecord(popCfg)
  self:CleanOutTimeData()
  local recordTable = self:GetAllRecord()
  if not recordTable[popCfg.popType] then
    return
  end
  return recordTable[popCfg.popType][popCfg.cfg.id]
end

function strongPopQueueRecord:GetCurrentPopRecord(popCfg)
  local recordTable = startToCurrentPopRecord
  if not recordTable[popCfg.popType] then
    return false
  end
  return recordTable[popCfg.popType][popCfg.cfg.id]
end

function strongPopQueueRecord:OnSwitchAccount()
  lastPopTime = 0
  startToCurrentPopRecord = {}
  groupTagIndex = -1
end

if not _G.strongPopQueueRecord then
  _G.strongPopQueueRecord = strongPopQueueRecord.new()
end
