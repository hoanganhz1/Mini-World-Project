local ModsLibVarSelectModel = ClassEx("ModsLibVarSelectModel", ClassList.UIBaseModel)

function ModsLibVarSelectModel:Create(param)
  return ClassList.ModsLibVarSelectModel.new(param)
end

function ModsLibVarSelectModel:Init()
  self.data.tabIndex = 1
  self.data.dataList = {}
  self.data.dataTypeList = {}
end

function ModsLibVarSelectModel:OrganizeDataList()
  local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns()
  local dataList = SSLibVar and SSLibVar:GetCategory()
  self.data.dataList = dataList
  self.data.dataTypeList = SSLibVar and SSLibVar._vartype_2_cfg_
end

function ModsLibVarSelectModel:SetDataList(dataList)
  self.data.dataList = dataList
end

function ModsLibVarSelectModel:SetDataTypeList(dataTypeList)
  self.data.dataTypeList = dataTypeList
end

function ModsLibVarSelectModel:GetCurDataList()
  local Type = self:GetCurGroupType()
  local dataList = self.data.dataList[Type]
  return dataList
end

function ModsLibVarSelectModel:GetDataTypeList()
  return self.data.dataTypeList
end

function ModsLibVarSelectModel:GetCurGroupType()
  local Type = self.data.tabIndex == 2 and self.define.TypeDef.LOCAL or self.define.TypeDef.GLOBAL
  return Type
end

function ModsLibVarSelectModel:Index2VarType(index)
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

function ModsLibVarSelectModel:SetCurTabIndex(tabIndex)
  self.data.tabIndex = tabIndex
end

function ModsLibVarSelectModel:GetCurTabIndex()
  return self.data.tabIndex
end

function ModsLibVarSelectModel:OrganizeResult()
  local resultDataList = {}
  local TypeIndex = 1
  if self.data.dataList then
    for nGroup, dataList in pairs(self.data.dataList) do
      resultDataList[nGroup] = {}
    end
  end
end
