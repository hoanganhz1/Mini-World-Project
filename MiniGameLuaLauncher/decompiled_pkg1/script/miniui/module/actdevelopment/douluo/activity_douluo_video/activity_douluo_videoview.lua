local activity_douluo_videoView = Class("activity_douluo_videoView", ClassList.UIBaseView)

function activity_douluo_videoView:Create(param)
  return ClassList.activity_douluo_videoView.new(param)
end

function activity_douluo_videoView:Init(param)
  self.super:Init(param)
end

function activity_douluo_videoView:InitView()
  self.root:SetFrameLevel(6)
end
