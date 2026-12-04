local ModsLibPkgVarSelectInterface = Class("ModsLibPkgVarSelectInterface")
local instance

function ModsLibPkgVarSelectInterface:GetInst()
  if instance == nil then
    instance = ClassList.ModsLibPkgVarSelectInterface.instance()
  end
  return instance
end

function ModsLibPkgVarSelectInterface:Init()
  self.data = {}
  self.data.dataList = {}
  self.data.dataTypeList = {}
end

function ModsLibPkgVarSelectInterface:OrganizeDataList()
  local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns()
  local dataList = SSLibVar and SSLibVar:GetCategory()
  self.data.dataList = dataList
  self.data.dataTypeList = SSLibVar and SSLibVar._vartype_2_cfg_
  return self.data.dataList
end

function ModsLibPkgVarSelectInterface:GetDataList()
  return self.data.dataList
end

function ModsLibPkgVarSelectInterface:GetDataTypeList()
  return self.data.dataTypeList
end
