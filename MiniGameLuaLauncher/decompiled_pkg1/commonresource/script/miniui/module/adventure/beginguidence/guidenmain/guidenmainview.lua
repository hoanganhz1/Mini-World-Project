local GuidenMainView = Class("GuidenMainView", ClassList.UIBaseView)

function GuidenMainView:Create(param)
  return ClassList.GuidenMainView.new(param)
end

function GuidenMainView:Init(param)
  self.super:Init(param)
  self.video = self.root:getChild("video")
end

function GuidenMainView:LoadVideo()
end

function GuidenMainView:PlayVideo()
  local url = "data/video/begin.mp4"
  local temploader = tolua.cast(self.video, "fairygui::GLoader")
  local viewObjId = SMediaPlayerMgr:PlayInGLoader(url, temploader, 1)
end
