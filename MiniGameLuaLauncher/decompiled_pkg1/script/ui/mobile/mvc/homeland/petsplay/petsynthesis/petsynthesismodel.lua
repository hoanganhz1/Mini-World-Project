local PetSynthesisModel = Class("PetSynthesisModel", ClassList.UIBaseModel)

function PetSynthesisModel:Create(param)
  return ClassList.PetSynthesisModel.new(param)
end

function PetSynthesisModel:Init(param)
  self.data.allPetFragmentsdata = {}
  self.data.curPetdata = {}
end

function PetSynthesisModel:Reset()
  self.data.allPetFragmentsdata = {}
  self.data.curPetdata = {}
end

function PetSynthesisModel:GetAllPetFragmentsCount()
  return #self.data.allPetFragmentsdata
end

function PetSynthesisModel:GetAllPetFragmentsData()
  if self.data.allPetFragmentsdata and next(self.data.allPetFragmentsdata) then
    return self.data.allPetFragmentsdata
  else
    return {}
  end
end

function PetSynthesisModel:SetAllPetFragmentsData(data)
  if data and next(data) then
    self.data.allPetFragmentsdata = data
  end
end

function PetSynthesisModel:SetCurPetFragmentsData(index)
  if #self.data.allPetFragmentsdata > 0 then
    self.data.curPetdata = self.data.allPetFragmentsdata[index]
  end
end

function PetSynthesisModel:GetCurPetFragmentsData()
  if self.data.curPetdata and next(self.data.curPetdata) then
    return self.data.curPetdata
  else
    return {}
  end
end
