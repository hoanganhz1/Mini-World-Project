local MusicOpCompModel = Class("MusicOpCompModel", ClassList.UIBaseModel)

function MusicOpCompModel:Create(param)
  return ClassList.MusicOpCompModel.new(param)
end

function MusicOpCompModel:Init(param)
  self.super:Init(param)
end

return MusicOpCompModel
