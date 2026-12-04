local PotModel = Class("PotModel", ClassList.UIBaseModel)

function PotModel:Create(param)
  return ClassList.PotModel.new(param)
end

function PotModel:Init()
  self.makeNum = 1
end

function PotModel:Refresh()
  self.selectCraftIndex = nil
  self.makeNum = 1
end
