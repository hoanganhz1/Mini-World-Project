local VideoExportLogoFrameView = Class("VideoExportLogoFrameView", ClassList.UIBaseView)

function VideoExportLogoFrameView:Create(param)
  return ClassList.VideoExportLogoFrameView.new(param)
end

function VideoExportLogoFrameView:Init(param)
  self.super:Init(param)
  if self.root then
    self.root:makeFullScreen()
  end
end

function VideoExportLogoFrameView:Refresh()
  self.root:setVisible(true)
end

function VideoExportLogoFrameView:Reset()
  self.root:setVisible(false)
end

function VideoExportLogoFrameView:InitView()
  self.widgets = {}
  self.widgets.playerLogo = self.root:getChildByPath("playerLogo")
  self.widgets.videoAuthor = self.root:getChildByPath("videoAuthor")
  self.widgets.uin1 = self.root:getChildByPath("uin1")
  self.widgets.mapeoAuthor = self.root:getChildByPath("mapeoAuthor")
  self.widgets.uin2 = self.root:getChildByPath("uin2")
end

function VideoExportLogoFrameView:SetVisible(flag)
  self.root:setVisible(flag)
end
