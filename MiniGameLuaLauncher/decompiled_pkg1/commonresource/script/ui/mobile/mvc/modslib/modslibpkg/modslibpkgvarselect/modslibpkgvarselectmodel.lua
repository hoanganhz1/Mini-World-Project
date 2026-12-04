local ModsLibPkgVarSelectModel = Class("ModsLibPkgVarSelectModel", ClassList.UIBaseModel)

function ModsLibPkgVarSelectModel:Create(param)
  return ClassList.ModsLibPkgVarSelectModel.new(param)
end

function ModsLibPkgVarSelectModel:Init()
  self.data.tabIndex = 1
  self.data.dataList = {}
  self.data.dataTypeList = {}
  self.data.foldList = {}
  self.data.tickList = {}
end

function ModsLibPkgVarSelectModel:OrganizeDataList()
  local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns()
  local dataList = SSLibVar and SSLibVar:GetCategory()
  self.data.dataList = dataList
  self.data.dataTypeList = SSLibVar and SSLibVar._vartype_2_cfg_
end

function ModsLibPkgVarSelectModel:SetDataList(dataList)
  self.data.dataList = dataList
end

function ModsLibPkgVarSelectModel:SetDataTypeList(dataTypeList)
  self.data.dataTypeList = dataTypeList
end

function ModsLibPkgVarSelectModel:GetCurDataList()
  local Type = self:GetCurGroupType()
  local dataList = self.data.dataList[Type]
  return dataList
end

function ModsLibPkgVarSelectModel:GetDataTypeList()
  return self.data.dataTypeList
end

function ModsLibPkgVarSelectModel:GetCurGroupType()
  local Type = self.data.tabIndex == 2 and self.define.TypeDef.LOCAL or self.define.TypeDef.GLOBAL
  return Type
end

function ModsLibPkgVarSelectModel:Index2VarType(index)
  local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns()
  local count = 1
  if SSLibVar then
    for nType, v in pairs(SSLibVar.CFGTOVARTYPE) do
      if nType and v and count == index then
        return v
      end
    end
  end
  return 0
end

function ModsLibPkgVarSelectModel:SetCurTabIndex(tabIndex)
  self.data.tabIndex = tabIndex
end

function ModsLibPkgVarSelectModel:GetCurTabIndex()
  return self.data.tabIndex
end

function ModsLibPkgVarSelectModel:InitFoldState()
  for nGroup, v in pairs(self.data.dataList) do
    if self.data.foldList[nGroup] == nil then
      self.data.foldList[nGroup] = {}
    end
    local index = 1
    local dataList = self.data.dataList[nGroup]
    for nType, data in pairs(dataList) do
      if self.data.foldList[nGroup][index] == nil then
        self.data.foldList[nGroup][index] = true
      end
      index = index + 1
    end
  end
end

function ModsLibPkgVarSelectModel:ChangeFoldState(index)
  local Type = self:GetCurGroupType()
  self.data.foldList[Type][index] = not self.data.foldList[Type][index]
end

function ModsLibPkgVarSelectModel:GetFoldList()
  local Type = self:GetCurGroupType()
  return self.data.foldList[Type]
end

function ModsLibPkgVarSelectModel:InitTickList(varList)
  local dataList = self.data.dataList
  for nGroup = 1, #self.data.dataList do
    self.data.tickList[nGroup] = {}
    for i = 1, 20 do
      self.data.tickList[nGroup][i] = {}
      for j = 1, 50 do
        self.data.tickList[nGroup][i][j] = self.define.TickState.Disable
        local nType = self:Index2VarType(i)
        if 0 < nType and self.data.dataList[nGroup] and self.data.dataList[nGroup][nType] and self.data.dataList[nGroup][nType][j] and self.data.dataList[nGroup][nType][j].default then
          self.data.tickList[nGroup][i][j] = self.define.TickState.Default
        end
      end
    end
  end
end

function ModsLibPkgVarSelectModel:ChangeTickState(typeIndex, itemIndex)
  local Type = self:GetCurGroupType()
  if self.data.tickList[Type][typeIndex][itemIndex] == self.define.TickState.Disable then
    self.data.tickList[Type][typeIndex][itemIndex] = self.define.TickState.Enable
  elseif self.data.tickList[Type][typeIndex][itemIndex] == self.define.TickState.Enable then
    self.data.tickList[Type][typeIndex][itemIndex] = self.define.TickState.Disable
  end
end

function ModsLibPkgVarSelectModel:GetTickList()
  local Type = self:GetCurGroupType()
  return self.data.tickList[Type]
end

function ModsLibPkgVarSelectModel:OrganizeResult()
  local resultDataList = {}
  local TypeIndex = 1
  if self.data.dataList then
    for nGroup, dataList in pairs(self.data.dataList) do
      resultDataList[nGroup] = {}
    end
  end
end
