local VideoplayerModel = Class("VideoplayerModel", ClassList.UIBaseModel)

function VideoplayerModel:Create(param)
  return ClassList.VideoplayerModel.new(param)
end

function VideoplayerModel:Init(param)
  self.super:Init(param)
  self:InitData()
end

function VideoplayerModel:InitData()
end

function VideoplayerModel:ResetData()
end
