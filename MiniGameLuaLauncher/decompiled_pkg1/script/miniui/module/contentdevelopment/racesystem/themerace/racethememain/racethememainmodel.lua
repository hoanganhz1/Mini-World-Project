local raceThemeMainModel = Class("raceThemeMainModel", ClassList.UIBaseModel)

function raceThemeMainModel:Create(param)
  return ClassList.raceThemeMainModel.new(param)
end

function raceThemeMainModel:Init(param)
  self.super:Init(param)
end

function raceThemeMainModel:SetIncomingParam(param)
  self.IncomingData = nil
  if param and type(param) == "table" then
    self.IncomingData = param
  end
end

function raceThemeMainModel:getIncomingData()
  return self.IncomingData
end
