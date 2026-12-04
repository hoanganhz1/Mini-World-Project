local ShareChannelModel = Class("ShareChannelModel", ClassList.UIBaseModel)

function ShareChannelModel:Create(param)
  return ClassList.ShareChannelModel.new(param)
end

function ShareChannelModel:Init(param)
  self.super:Init(param)
end
