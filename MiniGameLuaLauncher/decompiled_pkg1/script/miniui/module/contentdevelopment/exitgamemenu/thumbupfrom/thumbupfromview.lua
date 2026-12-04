local thumbupFromView = Class("thumbupFromView", ClassList.UIBaseView)

function thumbupFromView:Create(param)
  return ClassList.thumbupFromView.new(param)
end

function thumbupFromView:Init(param)
  self.super:Init(param)
end

function thumbupFromView:InitView()
  self.widgets.nliketext = self.widgets.nlike:getChild("m1_text")
  self.widgets.nlikeControl = self.widgets.nlike:getController("m2_nLike")
  self.widgets.nliketext:setText("")
  self.widgets.liketext = self.widgets.like:getChild("m1_text")
  self.widgets.likeControl = self.widgets.like:getController("m2_like")
  self.widgets.liketext:setText("")
  self.widgets.text = self.root:getChildByPath("n0.n2")
end

function thumbupFromView:SetValue(CurArchiveMap, mapname, like_count, dislike_count, ispc, isLocal)
  local likecount = 0
  local dislikecount = 0
  if CurArchiveMap then
    if isLocal then
      self.widgets.nlike:setTouchable(false)
      self.widgets.nlike:setGrayed(true)
      self.widgets.like:setTouchable(false)
      self.widgets.like:setGrayed(true)
    end
    if like_count then
      likecount = like_count
    elseif CurArchiveMap.like then
      likecount = CurArchiveMap.like
    end
    if dislike_count then
      dislikecount = dislike_count
    elseif CurArchiveMap.dislike then
      dislikecount = CurArchiveMap.dislike
    end
    self:UpdatePercentage(likecount, dislikecount)
    ReqMapLikeState(CurArchiveMap)
  else
    self.widgets.nlike:setTouchable(false)
    self.widgets.nlike:setGrayed(true)
    self.widgets.like:setTouchable(false)
    self.widgets.like:setGrayed(true)
  end
  local mapnamestr = "[color=#FA7A0F]" .. mapname .. "[/color]"
  mapnamestr = GetS(25271, mapnamestr)
  self.widgets.text:setText(mapnamestr)
  if ispc then
    self.widgets.type:setSelectedIndex(0)
  else
    self.widgets.type:setSelectedIndex(1)
  end
end

function thumbupFromView:InitArchiveInfoLikeBtnIconState(like, dislike)
  if like then
    self.widgets.likeControl:setSelectedIndex(1)
    if self.likeState then
    end
  else
    self.widgets.likeControl:setSelectedIndex(0)
  end
  if dislike then
    self.widgets.nlikeControl:setSelectedIndex(1)
  else
    self.widgets.nlikeControl:setSelectedIndex(0)
  end
end

function thumbupFromView:AddLikeMap(like_count, dislike_count)
  self.widgets.likeControl:setSelectedIndex(1)
  self:UpdatePercentage(like_count, dislike_count)
end

function thumbupFromView:CancelLikeMap(like_count, dislike_count)
  self.widgets.likeControl:setSelectedIndex(0)
  self:UpdatePercentage(like_count, dislike_count)
end

function thumbupFromView:AddDislikeMap(like_count, dislike_count)
  self.widgets.nlikeControl:setSelectedIndex(1)
  self:UpdatePercentage(like_count, dislike_count)
end

function thumbupFromView:CancelDislikeMap(like_count, dislike_count)
  self.widgets.nlikeControl:setSelectedIndex(0)
  self:UpdatePercentage(like_count, dislike_count)
end

function thumbupFromView:UpdatePercentage(like_count, dislike_count)
  self.widgets.thumbupCount:setText(GetS(25269, like_count))
  local Percent = 0
  local allzero = false
  if like_count == 0 and dislike_count == 0 then
    allzero = true
  else
    Percent = like_count * 1 / (like_count * 1 + dislike_count * 1)
  end
  if 0 < Percent then
    Percent = string.format("%.3f", Percent)
    Percent = Percent * 100
  else
  end
  self.widgets.percent:setSelectedIndex(self:GetPercentageType(allzero, Percent))
  if allzero then
    Percent = "--"
  end
  self.widgets.greentext:setText(Percent .. "%")
  self.widgets.redtext:setText(Percent .. "%")
  self.widgets.orangetext:setText(Percent .. "%")
  self.widgets.yellowtext:setText(Percent .. "%")
end

function thumbupFromView:GetPercentageType(allzero, Percent)
  local type = 3
  if 95 <= Percent then
    type = 3
  elseif 60 <= Percent and Percent < 95 then
    type = 2
  elseif 20 <= Percent and Percent < 60 then
    type = 1
  elseif allzero then
    type = 3
  else
    type = 0
  end
  return type
end

function thumbupFromView:KeyTouch(obj, isDown)
  local btnControll = obj:getController("button")
  if isDown then
    btnControll:setSelectedIndex(1)
  else
    btnControll:setSelectedIndex(0)
  end
end
