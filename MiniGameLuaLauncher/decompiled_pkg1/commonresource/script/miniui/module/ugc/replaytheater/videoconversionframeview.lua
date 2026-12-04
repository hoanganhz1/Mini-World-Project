local VideoConversionFrameView = Class("VideoConversionFrameView", ClassList.UIBaseView)

function VideoConversionFrameView:Create(param)
  return ClassList.VideoConversionFrameView.new(param)
end

function VideoConversionFrameView:Init(param)
  self.super:Init(param)
  if self.root then
    self.root:makeFullScreen()
    self.root:SetFrameStrata(FS_MEDIUM)
    self.root:SetFrameLevel(11)
  end
end

function VideoConversionFrameView:Refresh()
  self.root:setVisible(true)
end

function VideoConversionFrameView:Reset()
  self.root:setVisible(false)
end

function VideoConversionFrameView:InitView()
  self.widgets = {}
  self.widgets.contentText = self.root:getChildByPath("contentText")
  self.widgets.contentTips = self.root:getChildByPath("contentTips")
  self.widgets.closeBtn = self.root:getChildByPath("closeBtn")
  self.widgets.confirmBtn = self.root:getChildByPath("confirmBtn")
  self.widgets.cancelBtn = self.root:getChildByPath("cancelBtn")
end

function VideoConversionFrameView:SetVisible(flag)
  self.root:setVisible(flag)
end
