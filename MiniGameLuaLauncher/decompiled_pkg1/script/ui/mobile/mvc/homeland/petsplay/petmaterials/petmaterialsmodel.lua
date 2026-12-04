local PetMaterialsModel = Class("PetMaterialsModel", ClassList.UIBaseModel)

function PetMaterialsModel:Create(param)
  return ClassList.PetMaterialsModel.new(param)
end

function PetMaterialsModel:Init(param)
  self.data.allMaterialsData = {}
  self.data.curMaterialsData = {}
end

function PetMaterialsModel:Reset()
  self.data.allMaterialsData = {}
  self.data.curMaterialsData = {}
end

function PetMaterialsModel:SetAllMaterialsData(data)
  if data and next(data) then
    self.data.allMaterialsData = data
  end
end

function PetMaterialsModel:GetAllMaterialsCount()
  return #self.data.allMaterialsData
end

function PetMaterialsModel:GetAllMaterialsData()
  if self.data.allMaterialsData and next(self.data.allMaterialsData) then
    return self.data.allMaterialsData
  else
    return {}
  end
end

function PetMaterialsModel:SetCurMaterialsData(index)
  if #self.data.allMaterialsData > 0 then
    self.data.curMaterialsData = self.data.allMaterialsData[index]
  end
end

function PetMaterialsModel:GetCurMaterialsData()
  if self.data.curMaterialsData and next(self.data.curMaterialsData) then
    return self.data.curMaterialsData
  else
    return {}
  end
end
