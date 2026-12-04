local raceDetailMainModel = Class("raceDetailMainModel", ClassList.UIBaseModel)

function raceDetailMainModel:Create(param)
  return ClassList.raceDetailMainModel.new(param)
end

function raceDetailMainModel:Init(param)
  self.super:Init(param)
end

function raceDetailMainModel:SetIncomingParam(param)
  self.IncomingData = nil
  if param and type(param) == "table" then
    self.IncomingData = param
  end
end

function raceDetailMainModel:getIncomingData()
  return self.IncomingData
end
