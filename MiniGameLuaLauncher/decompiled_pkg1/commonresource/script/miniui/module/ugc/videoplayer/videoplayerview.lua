local VideoplayerView = Class("VideoplayerView", ClassList.UIBaseView)

function VideoplayerView:Create(param)
  return ClassList.VideoplayerView.new(param)
end

function VideoplayerView:Init(param)
  self.super:Init(param)
  if self.root then
    self.root:makeFullScreen()
    self.root:SetFrameStrata(FS_MEDIUM)
    self.root:SetFrameLevel(5)
    self.widgets = {}
    self.widgets.smallFrame = self.root:getChild("smallWindow")
    self.widgets.fullScreenFrame = self.root:getChild("fullScreenFrame")
    self:ShowSmallFrame()
    self:HideFullScreenFrame()
  end
end

function VideoplayerView:ShowSmallFrame()
  if self.widgets.smallFrame then
    self.widgets.smallFrame:setVisible(true)
  end
end

function VideoplayerView:HideSmallFrame()
  if self.widgets.smallFrame then
    self.widgets.smallFrame:setVisible(false)
  end
end

function VideoplayerView:ShowFullScreenFrame()
  if self.widgets.fullScreenFrame then
    self.widgets.fullScreenFrame:setVisible(true)
  end
end

function VideoplayerView:HideFullScreenFrame()
  if self.widgets.fullScreenFrame then
    self.widgets.fullScreenFrame:setVisible(false)
  end
end
