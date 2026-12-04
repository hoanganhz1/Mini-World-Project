local RookieGuideModel = Class("RookieGuideModel", ClassList.UIBaseModel)

function RookieGuideModel:Create(param)
  return ClassList.RookieGuideModel.new(param)
end

function RookieGuideModel:Init(param)
end

function RookieGuideModel:SetIncomingParam(param)
  self.data = param
end
