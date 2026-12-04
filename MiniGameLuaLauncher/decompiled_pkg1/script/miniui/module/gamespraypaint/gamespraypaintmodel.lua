local GameSprayPaintModel = Class("GameSprayPaintModel", ClassList.UIBaseModel)

function GameSprayPaintModel:Create(param)
  return ClassList.GameSprayPaintModel.new(param)
end

function GameSprayPaintModel:Init(param)
end

function GameSprayPaintModel:SetPaintData(data)
  self.data.paintData = {}
  table.insert(data, 1, {})
  self.data.paintData = data
end

function GameSprayPaintModel:GetPaintData()
  return self.data.paintData
end

return GameSprayPaintModel
