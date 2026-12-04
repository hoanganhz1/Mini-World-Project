local NewDeveloperRuntimeInfoModel = Class("NewDeveloperRuntimeInfoModel", ClassList.UIBaseModel)

function NewDeveloperRuntimeInfoModel:Create(param)
  return ClassList.NewDeveloperRuntimeInfoModel.new(param)
end

function NewDeveloperRuntimeInfoModel:Init(param)
  self.data.owid = 0
  self.data.groupDataList = {}
  self.data.infoDataList = {}
  self.data.groupFoldList = {}
  self.data.groupTickList = {}
  self.data.TriggerFilter = {
    tickState = true,
    groupList = {}
  }
  self.data.CurSelectedIndex = {
    modix = 0,
    groupIndex = 0,
    childIndex = 0
  }
  self.data.CurBlockSelectedIndex = {
    modix = 0,
    groupIndex = 0,
    childIndex = 0
  }
  self.data.InfoFoldList = {}
  self.data.FilterTickState = true
  self.data.BlockFilterTickState = true
  self.data.curLabelIndex = 1
  self.data.scriptLogFrame = {}
  self.data.scriptLogFrame.tickState = true
  self.data.scriptLogFrame.tagTickList = {}
  self.data.scriptLogFrame.tagList = {}
  self.data.blockInfo = {}
  self.data.blockRunData = {}
  self:ReSet()
end

local deep_copy

function deep_copy(obj, b_tpl)
  if type(obj) == "table" then
    if obj.__cls__ == "class" then
    elseif (type(obj.get) == "function" or type(obj.set) == "function" or obj.pre or obj.post) and not b_tpl then
    else
      local ret = {}
      for k, v in pairs(obj) do
        if b_tpl then
          if k ~= "trace" and k ~= "pre" and k ~= "post" then
            ret[k] = deep_copy(v)
          end
        else
          ret[k] = deep_copy(v)
        end
      end
      return ret
    end
  elseif type(obj) == "number" or type(obj) == "string" or type(obj) == "boolean" then
    return obj
  end
end

function NewDeveloperRuntimeInfoModel:ReSet()
end

function NewDeveloperRuntimeInfoModel:SetGroupData(groupData)
  print("NewDeveloperRuntimeInfoModel:SetGroupData:")
  print(groupData)
  self.data.groupDataList = groupData
end

function NewDeveloperRuntimeInfoModel:GetGroupData()
  return self.data.groupDataList
end

function NewDeveloperRuntimeInfoModel:CheckIsNeededClearState(owid)
  print("CheckIsNeededClearState:owid = ", owid)
  if self.data.owid == owid then
    return false
  else
    self.data.owid = owid
    self:ClearGroupFoldState()
    return true
  end
end

function NewDeveloperRuntimeInfoModel:OrganizeDataList()
  print("NewDeveloperRuntimeInfoModel:OrganizeDataList:")
  self.data.groupDataList = {}
  local configarray = ScriptSupportDebug:getTriggerConfigArray()
  print(configarray)
  if not configarray or #configarray == 0 then
    self.data.groupDataList = {
      {}
    }
  else
    local canshow = true
    for i = 1, #configarray do
      canshow = false
      local classData = deep_copy(configarray[i])
      if 0 < #classData then
        for j = #classData, 1, -1 do
          if #classData[j] == 0 then
            table.remove(classData, j)
          end
        end
        if 0 < #classData then
          canshow = true
        end
      end
      if canshow then
        table.insert(self.data.groupDataList, classData)
      end
    end
  end
end

function NewDeveloperRuntimeInfoModel:OrganizeInfoDataList()
  self.data.infoDataList = {}
  local count = ScriptSupportDebug:getLogTotal()
  for i = 1, count do
    local node = ScriptSupportDebug:getLogData(i)
    if node then
      local temp = deep_copy(node)
      table.insert(self.data.infoDataList, temp)
    end
  end
end

function NewDeveloperRuntimeInfoModel:ClearGroupFoldState()
  self.data.groupFoldList = {}
  self.data.groupTickList = {}
  self.data.InfoFoldList = {}
  self.data.blockgroupFoldList = {}
  self.data.blockgroupTickList = {}
  self.data.BlockInfoFoldList = {}
end

function NewDeveloperRuntimeInfoModel:InitGroupFoldState(isblock)
  for i = 1, #self.data.groupDataList do
    self.data.groupFoldList[i] = {}
    self.data.groupTickList[i] = {}
    for j = 1, #self.data.groupDataList[i] do
      self.data.groupFoldList[i][j] = true
      if self.data.groupTickList[i][j] == nil then
        self.data.groupTickList[i][j] = {}
        self.data.groupTickList[i][j].tickState = true
        self.data.groupTickList[i][j].childTickList = {}
      end
      for z = 1, #self.data.groupDataList[i][j] do
        if self.data.groupTickList[i][j].childTickList[z] == nil then
          self.data.groupTickList[i][j].childTickList[z] = true
        end
      end
    end
  end
  self.data.CurSelectedIndex.modix = 0
  self.data.CurSelectedIndex.groupIndex = 0
  self.data.CurSelectedIndex.childIndex = 0
end

function NewDeveloperRuntimeInfoModel:InitBlockGroupFoldState(isblock)
  for i = 1, #self.data.blockgroupDataList do
    self.data.blockgroupFoldList[i] = {}
    self.data.blockgroupTickList[i] = {}
    for j = 1, #self.data.blockgroupDataList[i] do
      self.data.blockgroupFoldList[i][j] = true
      if self.data.blockgroupTickList[i][j] == nil then
        self.data.blockgroupTickList[i][j] = {}
        self.data.blockgroupTickList[i][j].tickState = true
        self.data.blockgroupTickList[i][j].childTickList = {}
      end
      for z = 1, #self.data.blockgroupDataList[i][j] do
        if self.data.blockgroupTickList[i][j].childTickList[z] == nil then
          self.data.blockgroupTickList[i][j].childTickList[z] = true
        end
      end
    end
  end
  self.data.CurBlockSelectedIndex.modix = 0
  self.data.CurBlockSelectedIndex.groupIndex = 0
  self.data.CurBlockSelectedIndex.childIndex = 0
end

function NewDeveloperRuntimeInfoModel:GetGroupFoldState()
  return self.data.groupFoldList, self.data.groupTickList
end

function NewDeveloperRuntimeInfoModel:GetBlockGroupFoldState()
  return self.data.blockgroupFoldList, self.data.blockgroupTickList
end

function NewDeveloperRuntimeInfoModel:SwitchGroupFoldState(mobix, groupIndex)
  print("SwitchGroupFoldState:", mobix, groupIndex)
  if self.data.groupFoldList[mobix][groupIndex] then
    self.data.groupFoldList[mobix][groupIndex] = false
  else
    self.data.groupFoldList[mobix][groupIndex] = true
  end
end

function NewDeveloperRuntimeInfoModel:SwitchBlockGroupFoldState(mobix, groupIndex)
  print("SwitchGroupFoldState:", mobix, groupIndex)
  if self.data.blockgroupFoldList[mobix][groupIndex] then
    self.data.blockgroupFoldList[mobix][groupIndex] = false
  else
    self.data.blockgroupFoldList[mobix][groupIndex] = true
  end
end

function NewDeveloperRuntimeInfoModel:SwitchInfoFoldState(ItemUUID)
  self.data.InfoFoldList[ItemUUID] = self.data.InfoFoldList[ItemUUID] or false
  if self.data.InfoFoldList[ItemUUID] then
    self.data.InfoFoldList[ItemUUID] = false
  else
    self.data.InfoFoldList[ItemUUID] = true
  end
end

function NewDeveloperRuntimeInfoModel:SwitchBlockInfoFoldState(ItemUUID)
  self.data.BlockInfoFoldList[ItemUUID] = self.data.BlockInfoFoldList[ItemUUID] or false
  if self.data.BlockInfoFoldList[ItemUUID] then
    self.data.BlockInfoFoldList[ItemUUID] = false
  else
    self.data.BlockInfoFoldList[ItemUUID] = true
  end
end

function NewDeveloperRuntimeInfoModel:GetInfoFoldState()
  return self.data.InfoFoldList
end

function NewDeveloperRuntimeInfoModel:GetBlockInfoFoldState()
  return self.data.BlockInfoFoldList
end

function NewDeveloperRuntimeInfoModel:SwitckTickState()
  if self.data.FilterTickState then
    self.data.FilterTickState = false
  else
    self.data.FilterTickState = true
  end
  if self.data.groupTickList then
    for i = 1, #self.data.groupTickList do
      for j = 1, #self.data.groupTickList[i] do
        self.data.groupTickList[i][j].tickState = self.data.FilterTickState
        for z = 1, #self.data.groupTickList[i][j].childTickList do
          self.data.groupTickList[i][j].childTickList[z] = self.data.FilterTickState
        end
      end
    end
  end
end

function NewDeveloperRuntimeInfoModel:SwitckBlockTickState()
  if self.data.BlockFilterTickState then
    self.data.BlockFilterTickState = false
  else
    self.data.BlockFilterTickState = true
  end
  if self.data.blockgroupTickList then
    for i = 1, #self.data.blockgroupTickList do
      for j = 1, #self.data.blockgroupTickList[i] do
        self.data.blockgroupTickList[i][j].tickState = self.data.BlockFilterTickState
        for z = 1, #self.data.blockgroupTickList[i][j].childTickList do
          self.data.blockgroupTickList[i][j].childTickList[z] = self.data.BlockFilterTickState
        end
      end
    end
  end
end

function NewDeveloperRuntimeInfoModel:GetTickState()
  return self.data.FilterTickState
end

function NewDeveloperRuntimeInfoModel:GetBlockTickState()
  return self.data.BlockFilterTickState
end

function NewDeveloperRuntimeInfoModel:SwitchGroupTickState(mobix, groupIndex, childIndex)
  print("SwitchGroupTickState: groupIndex = ", groupIndex, ", childIndex = ", childIndex)
  if childIndex and 0 < childIndex then
    if self.data.groupTickList[mobix][groupIndex].childTickList[childIndex] then
      self.data.groupTickList[mobix][groupIndex].childTickList[childIndex] = false
    else
      self.data.groupTickList[mobix][groupIndex].childTickList[childIndex] = true
    end
  elseif groupIndex and 0 < groupIndex then
    if self.data.groupTickList[mobix][groupIndex].tickState then
      self.data.groupTickList[mobix][groupIndex].tickState = false
    else
      self.data.groupTickList[mobix][groupIndex].tickState = true
    end
    if self.data.groupTickList[mobix][groupIndex].childTickList then
      for i = 1, #self.data.groupTickList[mobix][groupIndex].childTickList do
        self.data.groupTickList[mobix][groupIndex].childTickList[i] = self.data.groupTickList[mobix][groupIndex].tickState
      end
    end
  end
end

function NewDeveloperRuntimeInfoModel:SwitchBlockGroupTickState(mobix, groupIndex, childIndex)
  print("SwitchGroupTickState: groupIndex = ", groupIndex, ", childIndex = ", childIndex)
  if childIndex and 0 < childIndex then
    if self.data.blockgroupTickList[mobix][groupIndex].childTickList[childIndex] then
      self.data.blockgroupTickList[mobix][groupIndex].childTickList[childIndex] = false
    else
      self.data.blockgroupTickList[mobix][groupIndex].childTickList[childIndex] = true
    end
  elseif groupIndex and 0 < groupIndex then
    if self.data.blockgroupTickList[mobix][groupIndex].tickState then
      self.data.blockgroupTickList[mobix][groupIndex].tickState = false
    else
      self.data.blockgroupTickList[mobix][groupIndex].tickState = true
    end
    if self.data.blockgroupTickList[mobix][groupIndex].childTickList then
      for i = 1, #self.data.blockgroupTickList[mobix][groupIndex].childTickList do
        self.data.blockgroupTickList[mobix][groupIndex].childTickList[i] = self.data.blockgroupTickList[mobix][groupIndex].tickState
      end
    end
  end
end

function NewDeveloperRuntimeInfoModel:SetCurSelectedIndex(modix, groupIndex, childIndex)
  print("SetCurSelectedIndex: groupIndex = ", groupIndex, ", childIndex = ", childIndex)
  if childIndex and 0 < childIndex then
    self.data.CurSelectedIndex.modix = modix
    self.data.CurSelectedIndex.groupIndex = groupIndex
    self.data.CurSelectedIndex.childIndex = childIndex
  end
end

function NewDeveloperRuntimeInfoModel:SetCurBlockSelectedIndex(modix, groupIndex, childIndex)
  print("SetCurSelectedIndex: groupIndex = ", groupIndex, ", childIndex = ", childIndex)
  if childIndex and 0 < childIndex then
    self.data.CurBlockSelectedIndex.modix = modix
    self.data.CurBlockSelectedIndex.groupIndex = groupIndex
    self.data.CurBlockSelectedIndex.childIndex = childIndex
  end
end

function NewDeveloperRuntimeInfoModel:GetCurSelectedIndex(groupIndex, childIndex)
  return self.data.CurSelectedIndex
end

function NewDeveloperRuntimeInfoModel:GetCurBlockSelectedIndex(groupIndex, childIndex)
  return self.data.CurBlockSelectedIndex
end

function NewDeveloperRuntimeInfoModel:GetInfoData()
  return self.data.infoDataList
end

function NewDeveloperRuntimeInfoModel:GetVarData()
  local vals = {}
  local icount = ModMgr:getMapModCount()
  for i = 1, icount do
    local modpaket = ModMgr:getMapModDescByIndex(i - 1)
    if modpaket and modpaket.uuid and modpaket.modenable then
      local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns(modpaket.uuid)
      if SSLibVar then
        local data = SSLibVar:GetRunData()
        if data and 0 < #data then
          for i = 1, #data do
            table.insert(vals, data[i])
          end
        end
      end
    end
  end
  local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns()
  if SSLibVar then
    local data = SSLibVar:GetRunData()
    if data and 0 < #data then
      for i = 1, #data do
        table.insert(vals, data[i])
      end
    end
  end
  return vals
end

function NewDeveloperRuntimeInfoModel:SetLabelState(curIndex)
  self.data.curLabelIndex = curIndex
end

function NewDeveloperRuntimeInfoModel:GetLabelState(curIndex)
  return self.data.curLabelIndex
end

function NewDeveloperRuntimeInfoModel:OrganizeTagList()
  self.data.scriptLogFrame.tagList = scriptprintDataMgr:GetTagList()
  for i = 1, #self.data.scriptLogFrame.tagList do
    if nil == self.data.scriptLogFrame.tagTickList[i] then
      self.data.scriptLogFrame.tagTickList[i] = true
    end
  end
end

function NewDeveloperRuntimeInfoModel:GetTagList()
  return self.data.scriptLogFrame.tagList
end

function NewDeveloperRuntimeInfoModel:GetTagTickList()
  return self.data.scriptLogFrame.tagTickList
end

function NewDeveloperRuntimeInfoModel:GetScriptFilterState()
  return self.data.scriptLogFrame.tickState
end

function NewDeveloperRuntimeInfoModel:SetScriptFilterState(bTick)
  self.data.scriptLogFrame.tickState = bTick
  for i = 1, #self.data.scriptLogFrame.tagTickList do
    self.data.scriptLogFrame.tagTickList[i] = bTick
  end
end

function NewDeveloperRuntimeInfoModel:SetTagTickState(index, bTick)
  self.data.scriptLogFrame.tagTickList[index] = bTick
end

function NewDeveloperRuntimeInfoModel:GetTagTickState(index)
  return self.data.scriptLogFrame.tagTickList[index]
end

function NewDeveloperRuntimeInfoModel:GetEnabledTagList()
  local tagList = {}
  for i = 1, #self.data.scriptLogFrame.tagList do
    if self.data.scriptLogFrame.tagTickList[i] then
      table.insert(tagList, self.data.scriptLogFrame.tagList[i])
    end
  end
  return tagList
end

function NewDeveloperRuntimeInfoModel:GetLogString()
  local tagList = self:GetEnabledTagList()
  local tickState = self.data.scriptLogFrame.tickState
  local datastring = {}
  local line = 0
  print("NewDeveloperRuntimeInfoModel:GetLogString:")
  print(tagList)
  if tickState and tagList then
    datastring, line = scriptprintDataMgr:GetLogList(tagList)
  else
    datastring = {}
    line = 0
  end
  return datastring, line
end

function NewDeveloperRuntimeInfoModel:GetBlockInfo()
  return self.data.blockgroupDataList
end

function NewDeveloperRuntimeInfoModel:GetBlockTriggerInfo()
  return self.data.blockgroupData
end

function NewDeveloperRuntimeInfoModel:GetAllBlockDataInfo()
  return ScriptSupportDebug:getBlockLog()
end

function NewDeveloperRuntimeInfoModel:GetBlockDataInfo()
  return self.data.blockRunData
end

function NewDeveloperRuntimeInfoModel:GetBlockList()
  self.data.blockgroupDataList = {}
  self.data.blockgroupData = {}
  local groups = {}
  local infos = ScriptSupportDebug:getBlockInfo()
  for i = 1, #infos do
    local info = infos[i]
    local group = {
      groupname = info.name,
      id = info.id
    }
    local index = 1
    local sstype
    if info.actorid then
      sstype = ScriptSupportSetting:nameToType(info.actorid)
      local keyname = sstype.name
      if keyname == "game" then
        index = 1
      elseif keyname == "actor" then
        index = 2
      elseif keyname == "block" then
        index = 3
      elseif keyname == "coustomui" then
        index = 4
      elseif keyname == "actorlocal" then
        index = 5
      else
        index = 6
      end
    end
    for j = 1, #info do
      local trigger = info[j]
      table.insert(group, trigger)
      if not self.data.blockgroupData[info.id] then
        self.data.blockgroupData[info.id] = {}
      end
      self.data.blockgroupData[info.id][trigger.triggerid] = trigger
    end
    if not groups[index] then
      groups[index] = {sstype = sstype}
    end
    table.insert(groups[index], group)
  end
  for i = 1, 6 do
    if groups[i] and next(groups[i]) then
      table.insert(self.data.blockgroupDataList, groups[i])
    end
  end
end

function NewDeveloperRuntimeInfoModel:OrganizeBlockDataList()
  self.data.blockRunData = {}
  self.data.blockRunData = ScriptSupportDebug:getBlockLog()
end
