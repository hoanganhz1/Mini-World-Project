local OriginalChooseModel = ClassEx("OriginalChooseModel", ClassList.UIBaseModel)

function OriginalChooseModel:Create(param)
  return ClassList.OriginalChooseModel.new(param)
end

function OriginalChooseModel:Init()
  self.curTabIndex = 0
  self.classIndex = 0
  self.classData = {}
  self.t_ResModelClass = {}
  self.originalData = {}
  self.index2Tab = {}
  self.frameData = {}
  self.selTab = {}
  self.okId = 0
  self.okStr = ""
  LoadOriginalDef()
end

function OriginalChooseModel:SetCurTabIndex(index)
  self.curTabIndex = index
end

function OriginalChooseModel:GetCurTabIndex(index)
  return self.curTabIndex
end

function OriginalChooseModel:SetCurClassIndex(index)
  self.classIndex = index
end

function OriginalChooseModel:GetCurClassIndex(index)
  return self.classIndex
end

function OriginalChooseModel:ClearClassData(model_class)
  self.classData = {}
  self.t_ResModelClass = {}
  self.model_class = model_class
end

function OriginalChooseModel:GetModelClass()
  return self.model_class
end

function OriginalChooseModel:GetResModelClass()
  return self.t_ResModelClass
end

function OriginalChooseModel:SetType(t)
  self.t = t
end

function OriginalChooseModel:GetType()
  return self.t
end

function OriginalChooseModel:AddClassData(data)
  table.insert(self.classData, data)
end

function OriginalChooseModel:GetClassData(index)
  return self.classData[index]
end

function OriginalChooseModel:SetOriginalData(data)
  self.originalData = data
end

function OriginalChooseModel:GetOriginalData(index)
  if index > #self.originalData then
    return "addicon"
  end
  return self.originalData[index]
end

function OriginalChooseModel:SetOkId(id)
  self.okId = id
end

function OriginalChooseModel:GetOkId()
  return self.okId
end

function OriginalChooseModel:SetOkStr(str)
  self.okStr = str
end

function OriginalChooseModel:GetOkStr()
  return self.okStr
end

function OriginalChooseModel:ClearOk()
  self.okStr = ""
  self.okId = 0
end

function OriginalChooseModel:ClearIndex2Tab()
  self.index2Tab = {}
end

function OriginalChooseModel:SetIndex2Data(id, data)
  self.index2Tab[id] = data
end

function OriginalChooseModel:GetDataById(id)
  return self.index2Tab[id]
end

function OriginalChooseModel:SetFrameData(data)
  self.frameData = data
end

function OriginalChooseModel:GetFrameData(idx)
  return self.frameData.info[idx]
end

function OriginalChooseModel:ClearSelTab()
  self.selTab = {}
  local avatarInfoTable = GetTable2EditType(4)
  for i = 1, #avatarInfoTable do
    self.selTab[i] = false
  end
end

function OriginalChooseModel:Select(idx)
  self.selTab[idx] = true
end

function OriginalChooseModel:UnSelect(idx)
  self.selTab[idx] = false
end

function OriginalChooseModel:IsSelected()
  for key, value in pairs(self.selTab) do
    if value == true then
      return true
    end
  end
  return false
end
