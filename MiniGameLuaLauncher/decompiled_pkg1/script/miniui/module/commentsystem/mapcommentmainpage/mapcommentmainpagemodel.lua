local MapCommentMainPageModel = Class("MapCommentMainPageModel", ClassList.UIBaseModel)

function MapCommentMainPageModel:Create(param)
  return ClassList.MapCommentMainPageModel.new(param)
end

function MapCommentMainPageModel:Init(param)
  self.super:Init(param)
  self.select = 0
end

function MapCommentMainPageModel:GetArchiveMapDesc()
  return self.data.incomingParam.ArchiveWorldDesc
end

function MapCommentMainPageModel:GetMapService()
  return self.data.incomingParam.CurArchiveMap
end

function MapCommentMainPageModel:GetCommentParam()
  return self.data.incomingParam.param
end

function MapCommentMainPageModel:ClearParam()
  self.data.incomingParam = {}
end

function MapCommentMainPageModel:GetCurrWorldId()
  local worldDesc = self.data.incomingParam.ArchiveWorldDesc
  local worldId = worldDesc and worldDesc.fromowid or 0
  return worldId
end

function MapCommentMainPageModel:GetCurSelect()
  return self.select
end

function MapCommentMainPageModel:SetCurSelect(index)
  self.select = index
end
