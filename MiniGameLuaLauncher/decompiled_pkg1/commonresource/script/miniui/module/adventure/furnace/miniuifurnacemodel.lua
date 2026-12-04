local MiniUIFurnaceModel = Class("MiniUIFurnaceModel")

function MiniUIFurnaceModel:Create(param)
  return ClassList.MiniUIFurnaceModel.new(param)
end

function MiniUIFurnaceModel:init(param)
  self.data = {}
  self:setIncomingParam(param)
end

function MiniUIFurnaceModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function MiniUIFurnaceModel:getIncomingParam()
  return self.data.incomingParam
end
