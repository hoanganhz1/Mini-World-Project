local MapCommentMainPageNewModel = Class("MapCommentMainPageNewModel", ClassList.UIBaseModel)

function MapCommentMainPageNewModel:Create(param)
  return ClassList.MapCommentMainPageNewModel.new(param)
end

function MapCommentMainPageNewModel:Init(param)
  self.super:Init(param)
  self.select = 0
end

function MapCommentMainPageNewModel:GetArchiveMapDesc()
  return self.data.incomingParam.ArchiveWorldDesc
end

function MapCommentMainPageNewModel:GetMapService()
  return self.data.incomingParam.CurArchiveMap
end

function MapCommentMainPageNewModel:GetCommentParam()
  return self.data.incomingParam.param
end

function MapCommentMainPageNewModel:ClearParam()
  self.data.incomingParam = {}
end

function MapCommentMainPageNewModel:GetCurrWorldId()
  local worldDesc = self.data.incomingParam.ArchiveWorldDesc
  local worldId = worldDesc and worldDesc.fromowid or 0
  return worldId
end

function MapCommentMainPageNewModel:GetCurSelect()
  return self.select
end

function MapCommentMainPageNewModel:SetCurSelect(index)
  self.select = index
end

function MapCommentMainPageNewModel:GetAligmentType()
  return self.data.incomingParam.aligment or 0
end

function MapCommentMainPageNewModel:SetWorkSpaceInfo(info)
  self.data.WorkSpaceInfo = info
end

function MapCommentMainPageNewModel:GetWorkSpaceInfo()
  return self.data.WorkSpaceInfo
end
