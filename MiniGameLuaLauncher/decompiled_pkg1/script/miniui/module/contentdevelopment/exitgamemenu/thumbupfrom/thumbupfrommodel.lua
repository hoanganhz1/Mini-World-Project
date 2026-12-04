local thumbupFromModel = Class("thumbupFromModel", ClassList.UIBaseModel)

function thumbupFromModel:Create(param)
  return ClassList.thumbupFromModel.new(param)
end

function thumbupFromModel:Init(param)
  self.super:Init(param)
end

function thumbupFromModel:GetMapInfo()
  return self.data.incomingParam.mapinfo
end

function thumbupFromModel:GetMapName()
  return self.data.incomingParam.mapname
end

function thumbupFromModel:GetIsLocal()
  return self.data.incomingParam.localDate
end

function thumbupFromModel:GetIsPc()
  return self.data.incomingParam.ispc
end

function thumbupFromModel:GetLikeCount()
  return self.data.incomingParam.like_count
end

function thumbupFromModel:GetDisLikeCount()
  return self.data.incomingParam.dislikecount
end

function thumbupFromModel:SetLike(isLike)
  self.like = isLike
end

function thumbupFromModel:GetLike()
  return self.like
end

function thumbupFromModel:SetDislike(isLike)
  self.dislike = isLike
end

function thumbupFromModel:GetDislike()
  return self.dislike
end
