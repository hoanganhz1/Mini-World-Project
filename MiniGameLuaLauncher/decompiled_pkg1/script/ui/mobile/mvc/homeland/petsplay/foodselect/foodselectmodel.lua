local FoodSelectModel = Class("FoodSelectModel", ClassList.UIBaseModel)

function FoodSelectModel:Create(param)
  return ClassList.FoodSelectModel.new(param)
end

function FoodSelectModel:Init(param)
end

function FoodSelectModel:Reset()
  self.data.Fooddata = nil
  self.data.curFooddata = nil
  self.data.petMaxLoad = 0
end

function FoodSelectModel:SetPetMaxLoad(Maxbear_load)
  self.data.petMaxLoad = Maxbear_load
end

function FoodSelectModel:GetPetMaxLoad()
  return self.data.petMaxLoad
end

function FoodSelectModel:SetFoodDataInfo(data)
  self.data.Fooddata = data
end

function FoodSelectModel:GetFoodDataInfo(data)
  return self.data.Fooddata
end

function FoodSelectModel:GetFoodDataInfoByIndex(index)
  local data = self.data.Fooddata
  if data and 0 < index and index <= #data then
    return data[index]
  end
  return nil
end

function FoodSelectModel:SetCurFoodData(curFoodData)
  self.data.curFooddata = curFoodData
end

function FoodSelectModel:GetCurFoodData()
  return self.data.curFooddata
end
