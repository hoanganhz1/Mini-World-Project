local FCMSelectModel = Class("FCMSelectModel", ClassList.UIBaseModel)

function FCMSelectModel:Create(param)
  return ClassList.FCMSelectModel.new(param)
end

function FCMSelectModel:Init(param)
  self.super:Init(param)
  self.data.import = {}
  self.data.import.t_actorModel = {}
  self:Refresh()
end

function FCMSelectModel:Refresh()
  self.data.selectType = 1
  self.data.exampleTabIndex = 1
  self.data.exampleName = ""
end
