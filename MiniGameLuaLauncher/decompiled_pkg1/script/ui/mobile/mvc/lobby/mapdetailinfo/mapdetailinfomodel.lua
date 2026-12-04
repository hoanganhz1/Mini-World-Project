local MapDetailInfoModel = Class("MapDetailInfoModel", ClassList.UIBaseModel)

function MapDetailInfoModel:Create(param)
  return ClassList.MapDetailInfoModel.new(param)
end

function MapDetailInfoModel:Init()
  self.data.CurTapType = self.define.TAB_CLASSIFY.TAB_INVALID
  self.like = false
  self.dislike = false
  self.commentCount = 0
  self.mapData = {}
end

function MapDetailInfoModel:SetCurTapType(type)
  self.data.CurTapType = type
end

function MapDetailInfoModel:GetCurTapType()
  return self.data.CurTapType
end

function MapDetailInfoModel:SetCurMapId(mid)
  self.data.CurMapId = mid
end

function MapDetailInfoModel:GetCurMapId()
  return self.data.CurMapId or 0
end

function MapDetailInfoModel:SetLike(like)
  self.like = like
end

function MapDetailInfoModel:GetLike()
  return self.like
end

function MapDetailInfoModel:SetDislike(dislike)
  self.dislike = dislike
end

function MapDetailInfoModel:GetDislike()
  return self.dislike
end

function MapDetailInfoModel:SetCommentCount(count)
  self.commentCount = count
end

function MapDetailInfoModel:GetCommentCount()
  return self.commentCount
end

function MapDetailInfoModel:SetCurArchiveMap(curArchiveMap)
  self.mapData = curArchiveMap
end

function MapDetailInfoModel:GetCurArchiveMap()
  return self.mapData
end
