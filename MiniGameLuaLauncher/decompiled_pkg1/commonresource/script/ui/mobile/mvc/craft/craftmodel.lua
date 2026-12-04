local CraftModel = Class("CraftModel", ClassList.UIBaseModel)

function CraftModel:Create(param)
  return ClassList.CraftModel.new(param)
end

function CraftModel:Init()
  self.makeNum = 1
  self.cnt = 0
end

function CraftModel:SetShowCnt(count)
  self.cnt = count
end

function CraftModel:GetShowCnt()
  return self.cnt
end
