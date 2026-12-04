local MapCommentMainPageModel = Class("MapCommentMainPageModel", ClassList.UIBaseModel)

function MapCommentMainPageModel:Create(param)
  return ClassList.MapCommentMainPageModel.new(param)
end

function MapCommentMainPageModel:Init(param)
  self.super:Init(param)
end

function MapCommentMainPageModel:GetArchiveMapDesc()
  return self.data.incomingParam.ArchiveWorldDesc
end
