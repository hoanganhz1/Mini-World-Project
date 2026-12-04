local PetSelectModel = Class("PetSelectModel", ClassList.UIBaseModel)

function PetSelectModel:Create(param)
  return ClassList.PetSelectModel.new(param)
end

function PetSelectModel:Init(param)
  self.data.allPetdata = {}
  self.data.curPetdata = {}
end

function PetSelectModel:Reset()
  self.data.allPetdata = {}
  self.data.curPetdata = {}
end

function PetSelectModel:SetAllPetData(data)
  if data and next(data) then
    self.data.allPetdata = data
  end
end

function PetSelectModel:SetCurPetData(index)
  if self.data.allPetdata and #self.data.allPetdata > 0 then
    self.data.curPetdata = self.data.allPetdata[index]
  end
end

function PetSelectModel:GetCurPetData()
  if self.data.curPetdata and next(self.data.curPetdata) then
    return self.data.curPetdata
  else
    return {}
  end
end

function PetSelectModel:GetFoodLikeStr(foodLikeId)
  local str = ""
  if not self.foodLikeData then
    self.foodLikeData = {}
    local ret = {}
    local num = DefMgr:getHomeTabDefNum()
    for i = 1, num do
      local def = DefMgr:getHomeTabDefByIndex(i - 1)
      if def and def.ID == 8 then
        local param = {}
        param.firstTabName = def.FirstTab_Name or 0
        param.sendTab1TypeId = def.SecondTab1_TypeID
        table.insert(ret, param)
      end
    end
  end
  for key, item in pairs(self.foodLikeData) do
    if item.sendTab1TypeId == foodLikeId then
      return GetS(item.firstTabName)
    end
  end
  return str
end
