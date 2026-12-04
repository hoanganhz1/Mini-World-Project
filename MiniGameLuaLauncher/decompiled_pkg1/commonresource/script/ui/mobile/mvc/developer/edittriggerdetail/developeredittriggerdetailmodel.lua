local DeveloperEditTriggerDetailModel = Class("DeveloperEditTriggerDetailModel", ClassList.UIBaseModel)

function DeveloperEditTriggerDetailModel:Create(param)
  return ClassList.DeveloperEditTriggerDetailModel.new(param)
end

function DeveloperEditTriggerDetailModel:Init()
  self.data.curOptionIndex = 0
  self.data.curTextIndex = 0
  self.data.curOpenStateList = {}
  self.data.curSelectOptionID = 0
  self.data.lastOptionIndex = 0
  self.data.curUIinheritors = {}
  self.data.optionLevelBase = 1000000
  self.data.posAndParamIndexMap = {}
end

function DeveloperEditTriggerDetailModel:SavePosAndParamIndex(factor, posIndex, paramIndex)
  local map = self.data.posAndParamIndexMap[factor]
  if not map then
    map = {
      pos2param = {},
      param2pos = {}
    }
    self.data.posAndParamIndexMap[factor] = map
  else
    if map.pos2param == nil then
      map.pos2param = {}
    end
    if map.param2pos == nil then
      map.param2pos = {}
    end
  end
  map.pos2param[posIndex] = paramIndex
  map.param2pos[paramIndex] = posIndex
end

function DeveloperEditTriggerDetailModel:GetPosIndexByParamIndex(factor, paramIndex)
  local map = self.data.posAndParamIndexMap[factor]
  if not map then
    return
  end
  if not map.param2pos then
    return
  end
  return map.param2pos[paramIndex]
end

function DeveloperEditTriggerDetailModel:GetParamIndexByPosIndex(factor, posIndex, level)
  local map = self.data.posAndParamIndexMap[factor]
  if map and map.pos2param and map.pos2param[posIndex] then
    return map.pos2param[posIndex]
  end
  local config
  if level == 1 then
    config = ScriptSupportFunc:GetCsvConfig(factor, "TriggerItem")
  else
    config = ScriptSupportFunc:GetCsvConfig(factor, "TriggerFunction")
  end
  local desc = config and config.Desc or ""
  local stringTable = StringSplit(desc, "|")
  if not stringTable then
    return
  end
  local paramTable = {}
  local tmpIdx = 0
  local retIdx = 0
  for i = 1, #stringTable do
    local aString = stringTable[i]
    local flag = string.sub(aString, 1, 1)
    if flag == "@" then
      local paramIndex = string.sub(aString, 2, #aString)
      table.insert(paramTable, tonumber(paramIndex))
      tmpIdx = tmpIdx + 1
      if tmpIdx == posIndex then
        retIdx = tonumber(paramIndex)
      end
      self:SavePosAndParamIndex(factor, tmpIdx, tonumber(paramIndex))
    end
  end
  return retIdx
end

function DeveloperEditTriggerDetailModel:OrganizeData()
  self.data.curOptionIndex = 0
  self.data.curTextIndex = 0
  self.data.curOpenStateList = {}
  self.data.curSelectOptionID = 0
  self.data.lastOptionIndex = 0
  self.data.curUIinheritors = {}
  self.data.langDescMap = {}
end

function DeveloperEditTriggerDetailModel:SetUIinheritor(sid, pid)
  self.data.curUIinheritors[sid] = pid
end

function DeveloperEditTriggerDetailModel:DelChildOptionData(optionId)
  local newInheritors = {}
  for key, value in pairs(self.data.curUIinheritors) do
    if value ~= optionId then
      newInheritors[key] = value
    end
  end
  self.data.curUIinheritors = newInheritors
  
  local function isStillExist(frameId)
    for key, val in pairs(self.data.curUIinheritors) do
      if frameId == key then
        return frameId
      end
    end
  end
  
  local newOpenStates = {}
  for key, value in pairs(self.data.curOpenStateList) do
    local newKeyId = isStillExist(key)
    if newKeyId then
      newOpenStates[newKeyId] = value
    end
  end
  self.data.curOpenStateList = newOpenStates
end

function DeveloperEditTriggerDetailModel:SetLangDesc(key, lang)
  self.data.langDescMap[key] = lang
  return self.data.langDescMap[key]
end

function DeveloperEditTriggerDetailModel:GetLangDescById(id)
  local dataIndex = self:GetIncomingParam().dataIndex
  local langkey = DeveloperGetLangKey(dataIndex, id)
  return self.data.langDescMap[langkey], langkey
end

function DeveloperEditTriggerDetailModel:GetCurOptionIndex()
  return self.data.curOptionIndex
end

function DeveloperEditTriggerDetailModel:SetCurOptionIndex(curOptionIndex)
  self.data.curOptionIndex = curOptionIndex
end

function DeveloperEditTriggerDetailModel:GetCurTextIndex()
  return self.data.curTextIndex
end

function DeveloperEditTriggerDetailModel:SetCurTextIndex(curTextIndex)
  self.data.curTextIndex = curTextIndex
end

function DeveloperEditTriggerDetailModel:GetCurOpenStateList()
  for k, v in pairs(self.data.curOpenStateList) do
    self:SetCurOpenState(k, v)
  end
  return self.data.curOpenStateList
end

function DeveloperEditTriggerDetailModel:SetCurOpenStateList(curOpenStateList)
  self.data.curOpenStateList = curOpenStateList
end

function DeveloperEditTriggerDetailModel:SetCurOpenState(optionId, state)
  self.data.curOpenStateList[optionId] = state
end

function DeveloperEditTriggerDetailModel:GetCurOpenState(optionId)
  return self.data.curOpenStateList[optionId]
end

function DeveloperEditTriggerDetailModel:GetCurLevelOption(kLevel, posIndex)
  local baseOptions = self.data.optionLevelBase
  local curOptionId = self.data.curSelectOptionID
  local minKeys = kLevel * baseOptions
  local maxKeys = (kLevel + 1) * baseOptions - 1
  local AllLevelList = {}
  for key, value in pairs(self.data.curUIinheritors) do
    if key >= minKeys and key < maxKeys then
      AllLevelList[#AllLevelList + 1] = key
    end
  end
  local optionId = 0
  local parentId = curOptionId
  repeat
    for key, val in pairs(AllLevelList) do
      if parentId == val then
        optionId = val
        break
      end
    end
    if 0 < optionId then
      break
    end
    parentId = self.data.curUIinheritors[parentId]
  until parentId == 0 or not parentId
  if 0 < optionId then
    optionId = self.data.curUIinheritors[optionId]
  end
  local CurLevelList = {}
  for key, val in pairs(self.data.curUIinheritors) do
    if val == optionId then
      CurLevelList[#CurLevelList + 1] = key
    end
  end
  local result = 0
  for key, val in pairs(CurLevelList) do
    local lastNum = math.fmod(val, 100)
    if lastNum == posIndex then
      result = val
      break
    end
  end
  return result
end

function DeveloperEditTriggerDetailModel:IsRealOpen(optionId)
  local isRealOpen = false
  repeat
    isRealOpen = self.data.curOpenStateList[optionId]
    if not isRealOpen then
      return false
    end
    optionId = self.data.curUIinheritors[optionId]
  until optionId == 0 or not optionId
  return true
end

function DeveloperEditTriggerDetailModel:IsOpenState(level, paramIndex, factor)
  local posIndex = self:GetPosIndexByParamIndex(factor, paramIndex)
  local curLevelOption = self:GetCurLevelOption(level, posIndex)
  local isRealOpen = self:IsRealOpen(curLevelOption)
  return isRealOpen
end

function DeveloperEditTriggerDetailModel:GetOptionLevelAndIndex(id)
  local temp = id
  local level = math.floor(id / self.define.optionLevelBase)
  temp = temp - level * self.define.optionLevelBase
  local widgetIndex = math.floor(temp / self.define.optionIndexBase)
  temp = temp - widgetIndex * self.define.optionIndexBase
  local paramIndex = temp
  return level, widgetIndex, paramIndex
end

function DeveloperEditTriggerDetailModel:GetCurSelectOptionID()
  return self.data.curSelectOptionID
end

function DeveloperEditTriggerDetailModel:SetCurSelectOptionID(curSelectOptionID)
  self.data.curSelectOptionID = curSelectOptionID
end

function DeveloperEditTriggerDetailModel:GetIsComplete()
  local result = true
  local triggerCtrl = self:GetIncomingParam().triggerCtrl
  if triggerCtrl and triggerCtrl.model then
    local data = self:GetIncomingParam().data
    result = triggerCtrl.model:IsDataComplete(data)
  end
  return result
end

function DeveloperEditTriggerDetailModel:GetIsPaUseful()
  local result = true
  local triggerCtrl = self:GetIncomingParam().triggerCtrl
  if triggerCtrl and triggerCtrl.model then
    local data = self:GetIncomingParam().data
    local params = self:GetIncomingParam().itemParams
    result = triggerCtrl.model:IsParamCanUse(data, params)
  end
  return result
end

function DeveloperEditTriggerDetailModel:IsParamCanUse(param)
  local exits = false
  local allParams = TriggerEventAllParams
  for idx = 1, #allParams do
    if param == allParams[idx] then
      exits = true
      break
    end
  end
  if not exits then
    return true
  end
  local itemParams = self:GetIncomingParam().itemParams
  for idx = 1, #itemParams do
    if param == itemParams[idx] then
      return true
    end
  end
  return false
end

function DeveloperEditTriggerDetailModel:FindParamByIdAndLevel(id, level)
  local id = id
  local level = level
  local curLevel = 0
  local firstLevelParam = self:GetIncomingParam().data
  
  local function find(param)
    curLevel = curLevel + 1
    if curLevel < level then
      local factor = param.factor
      for i = 1, #param.param do
        if self:IsOpenState(curLevel, i, factor) then
          local childParam = param.param[i]
          return find(childParam)
        end
      end
    else
      return param
    end
  end
  
  local param = find(firstLevelParam)
  return param
end

function DeveloperEditTriggerDetailModel:ConvertParamPosToIndex(id, level, posIndex, param)
  local param = param or self:FindParamByIdAndLevel(id, level)
  local factor = param.factor
  return self:GetParamIndexByPosIndex(factor, posIndex, level)
end

function DeveloperEditTriggerDetailModel:FindCurParam()
  local id = self:GetCurSelectOptionID()
  local level, widgetIndex, paramIndex = self:GetOptionLevelAndIndex(id)
  local curLevel = 0
  local firstLevelParam = self:GetIncomingParam().data
  
  local function find(param)
    curLevel = curLevel + 1
    if curLevel < level then
      local factor = param.factor
      for i = 1, #param.param do
        if self:IsOpenState(curLevel, i, factor) then
          local childParam = param.param[i]
          return find(childParam)
        end
      end
    else
      return param
    end
  end
  
  local param = find(firstLevelParam)
  paramIndex = self:ConvertParamPosToIndex(id, level, paramIndex, param)
  return param, paramIndex
end

function DeveloperEditTriggerDetailModel:GetParamType(factor, idx)
  if not factor then
    return
  end
  local config = ScriptSupportFunc:GetCsvConfig(factor, "TriggerItem")
  config = config or ScriptSupportFunc:GetCsvConfig(factor, "TriggerFunction")
  if not config then
    return
  end
  local aParam = config["Param" .. tostring(idx)]
  aParam = aParam and StringSplit(aParam, ",")
  local aParamType = aParam and tonumber(aParam[1])
  return aParamType
end

function DeveloperEditTriggerDetailModel:AddValueParam(value)
  local param, index = self:FindCurParam()
  for i = 1, index - 1 do
    if not param.param[i] then
      param.param[i] = {}
    end
  end
  if value ~= nil then
    param.param[index] = self:ValueWithLangFlag(param.factor, value)
  else
    local pType = self:GetParamType(param.factor, index)
    if pType == self.define.stringTypeId or pType == self.define.UrlTypeId and pType ~= self.define.rankTypeId then
      param.param[index] = ""
    else
      param.param[index] = 0
    end
  end
  local triggerCtrl = self:GetIncomingParam().triggerCtrl
  if triggerCtrl then
    triggerCtrl.model:SetItemData()
  end
end

local ActionFactors = {
  [3110009] = true,
  [3060005] = true,
  [3060006] = true,
  [3050025] = true,
  [3050027] = true
}

function DeveloperEditTriggerDetailModel:ValueWithLangFlag(factor, value)
  if not factor then
    return value
  end
  if ActionFactors[factor] then
  end
  return value
end

function DeveloperEditTriggerDetailModel:IsShowTranslate()
  local id = self:GetIncomingParam().data.factor
  return ActionFactors[id] ~= nil and true or false
end

function DeveloperEditTriggerDetailModel:AddFucParam(paramID)
  local param, index = self:FindCurParam()
  for i = 1, index - 1 do
    if not param.param[i] then
      param.param[i] = {}
    end
  end
  param.param[index] = self:GetIncomingParam().triggerCtrl.model:AddData(paramID, "TriggerFunction")
  param.param[index].paramtype = param.param[index] and self:GetParamType(param.factor, index)
  local ix, paramID = self:AddGroupParam(param, index, paramID)
  local triggerCtrl = self:GetIncomingParam().triggerCtrl
  if triggerCtrl then
    triggerCtrl.model:SetItemData()
  end
  return ix, paramID
end

function DeveloperEditTriggerDetailModel:AddEnumParam(paramID)
  local param, index = self:FindCurParam()
  for i = 1, index - 1 do
    if not param.param[i] then
      param.param[i] = {}
    end
  end
  param.param[index] = {}
  param.param[index].factor = DeveloperEnumTypeID
  param.param[index].param = paramID
  param.param[index].paramtype = self:GetParamType(param.factor, index)
  local triggerCtrl = self:GetIncomingParam().triggerCtrl
  if triggerCtrl then
    triggerCtrl.model:SetItemData()
  end
end

function DeveloperEditTriggerDetailModel:AddLibraryParam(libraryParam)
  local param, index = self:FindCurParam()
  for i = 1, index - 1 do
    if not param.param[i] then
      param.param[i] = {}
    end
  end
  param.param[index] = libraryParam
  param.param[index].paramtype = self:GetParamType(param.factor, index)
  local triggerCtrl = self:GetIncomingParam().triggerCtrl
  if triggerCtrl then
    triggerCtrl.model:SetItemData()
  end
end

function DeveloperEditTriggerDetailModel:AddVariableParam(value)
  local param, index = self:FindCurParam()
  for i = 1, index - 1 do
    if not param.param[i] then
      param.param[i] = {}
    end
  end
  param.param[index] = {}
  param.param[index].factor = DeveloperVariableTypeID
  param.param[index].param = value or 0
  param.param[index].paramtype = self:GetParamType(param.factor, index)
  local triggerCtrl = self:GetIncomingParam().triggerCtrl
  if triggerCtrl then
    triggerCtrl.model:SetItemData()
  end
end

function DeveloperEditTriggerDetailModel:AddObjParam(value)
  local param, index = self:FindCurParam()
  for i = 1, index - 1 do
    if not param.param[i] then
      param.param[i] = {}
    end
  end
  param.param[index] = {}
  param.param[index].factor = DeveloperObjTypeID
  param.param[index].param = value or 0
  param.param[index].paramtype = self:GetParamType(param.factor, index)
  local triggerCtrl = self:GetIncomingParam().triggerCtrl
  if triggerCtrl then
    triggerCtrl.model:SetItemData()
  end
end

function DeveloperEditTriggerDetailModel:AddTriggerParam(triggerParam)
  local param, index = self:FindCurParam()
  for i = 1, index - 1 do
    if not param.param[i] then
      param.param[i] = {}
    end
  end
  param.param[index] = triggerParam
  local triggerCtrl = self:GetIncomingParam().triggerCtrl
  if triggerCtrl then
    triggerCtrl.model:SetItemData()
  end
end

function DeveloperEditTriggerDetailModel:AddScriptParam(scriptParam)
  local param, index = self:FindCurParam()
  for i = 1, index - 1 do
    if not param.param[i] then
      param.param[i] = {}
    end
  end
  param.param[index] = scriptParam
  local triggerCtrl = self:GetIncomingParam().triggerCtrl
  if triggerCtrl then
    triggerCtrl.model:SetItemData()
  end
end

function DeveloperEditTriggerDetailModel:AddDevGoodsBuyParam(scriptParam)
  local param, index = self:FindCurParam()
  for i = 1, index - 1 do
    if not param.param[i] then
      param.param[i] = {}
    end
  end
  param.param[index] = scriptParam
  local triggerCtrl = self:GetIncomingParam().triggerCtrl
  if triggerCtrl then
    triggerCtrl.model:SetItemData()
  end
end

function DeveloperEditTriggerDetailModel:AddPasterParam(pParam)
  local param, index = self:FindCurParam()
  for i = 1, index - 1 do
    if not param.param[i] then
      param.param[i] = {}
    end
  end
  param.param[index] = pParam
  local ix, paramID
  if type(pParam) == "table" and pParam.factor ~= nil then
    ix, paramID = self:AddGroupParam(param, index, pParam.factor)
  end
  local triggerCtrl = self:GetIncomingParam().triggerCtrl
  if triggerCtrl then
    triggerCtrl.model:SetItemData()
  end
  GetInst("UIManager"):GetCtrl("DeveloperEditTriggerDetail"):RefreshOptionState(self.data.curSelectOptionID, false)
  return ix, paramID
end

function DeveloperEditTriggerDetailModel:GetLastOptionIndex()
  return self.data.lastOptionIndex
end

function DeveloperEditTriggerDetailModel:SetLastOptionIndex(lastOptionIndex)
  self.data.lastOptionIndex = lastOptionIndex
end

function DeveloperEditTriggerDetailModel:AddGroupParam(param, index, paramID)
  local autoValueParam = {
    [10029] = {
      factor = 10025,
      paramtype = 1053,
      param = {}
    },
    [10030] = {
      factor = 10026,
      paramtype = 1053,
      param = {}
    },
    [10031] = {
      factor = 10027,
      paramtype = 1053,
      param = {}
    },
    [50038] = {
      factor = 50035,
      paramtype = 1053,
      param = {}
    },
    [70018] = {
      factor = 70020,
      paramtype = 1053,
      param = {}
    },
    [70019] = {
      factor = 70015,
      paramtype = 1053,
      param = {}
    },
    [90012] = {
      factor = 90009,
      paramtype = 1053,
      param = {}
    },
    [100014] = {
      factor = 100011,
      paramtype = 1053,
      param = {}
    },
    [100015] = {
      factor = 100012,
      paramtype = 1053,
      param = {}
    },
    [100016] = {
      factor = 100013,
      paramtype = 1053,
      param = {}
    },
    [120003] = {
      factor = 120002,
      paramtype = 1053,
      param = {}
    },
    [140002] = {
      factor = 140001,
      paramtype = 1053,
      param = {}
    }
  }
  if not autoValueParam[paramID] then
    return
  end
  local factor = param and param.factor
  local config
  config = ScriptSupportFunc:GetCsvConfig(factor, "TriggerItem")
  if config == nil then
    config = ScriptSupportFunc:GetCsvConfig(factor, "TriggerFunction")
  end
  if config == nil then
    return nil
  end
  local groupix, valueix, valueix2, groupix2
  for i = 1, 10 do
    local aParam1 = config["Param" .. i]
    local partype = aParam1 ~= "" and StringSplit(aParam1, ",")[1] or nil
    if partype == nil then
      break
    end
    if partype == "1061" and groupix == nil then
      groupix = i
    elseif partype == "1061" and groupix then
      groupix2 = i
    elseif partype == "1053" and valueix == nil then
      valueix = i
    elseif partype == "1053" and valueix then
      valueix2 = i
    end
  end
  if groupix and valueix then
    param.param[valueix] = copy_table(autoValueParam[paramID])
    if valueix2 then
      param.param[valueix2] = copy_table(autoValueParam[paramID])
    end
    return valueix, param.param[valueix].factor
  elseif groupix and groupix2 then
    param.param[groupix2] = copy_table(param.param[groupix])
    return groupix2, param.param[groupix2].factor
  end
end

function DeveloperEditTriggerDetailModel:optimialValue(factor, value, index)
  local config
  config = ScriptSupportFunc:GetCsvConfig(factor, "TriggerItem")
  if config == nil then
    config = ScriptSupportFunc:GetCsvConfig(factor, "TriggerFunction")
  end
  if config == nil then
    return value
  end
  local groupix, noix
  for i = 1, 10 do
    local aParam1 = config["Param" .. i]
    local partype = aParam1 ~= "" and StringSplit(aParam1, ",")[1] or nil
    if partype == nil or groupix ~= nil and noix ~= nil then
      break
    end
    if partype == "1061" and groupix == nil then
      groupix = i
    elseif partype == "1005" and noix == nil then
      noix = i
    end
  end
  if groupix and noix and index and noix == index then
    local val = value
    if val and type(val) == "number" then
      val = math.floor(val)
      val = val <= 0 and 1 or val
      return val
    end
  end
  return value
end
