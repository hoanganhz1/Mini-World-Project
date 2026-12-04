local raceContributionMainModel = Class("raceContributionMainModel", ClassList.UIBaseModel)

function raceContributionMainModel:Create(param)
  return ClassList.raceContributionMainModel.new(param)
end

function raceContributionMainModel:Init(param)
  self.super:Init(param)
end

function raceContributionMainModel:SetIncomingParam(param)
  self.IncomingData = nil
  if param and type(param) == "table" then
    self.IncomingData = param
  end
end

function raceContributionMainModel:getIncomingData()
  return self.IncomingData
end
