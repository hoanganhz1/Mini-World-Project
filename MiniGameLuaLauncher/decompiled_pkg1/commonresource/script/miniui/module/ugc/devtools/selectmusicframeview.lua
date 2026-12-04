local SelectMusicFrameView = Class("SelectMusicFrameView", ClassList.UIBaseView)

function SelectMusicFrameView:Create(param)
  return ClassList.SelectMusicFrameView.new(param)
end

function SelectMusicFrameView:Init()
  if self.root then
    self.root:makeFullScreen()
    self.root:SetFrameStrata(FS_MEDIUM)
    self.root:SetFrameLevel(1001)
  end
end

function SelectMusicFrameView:InitView()
  self.widgets = {}
  self.widgets.selectMusicTitle = self.root:getChild("title")
  self.widgets.selectMusicList = self.root:getChild("musicList")
  self.widgets.selectMusicCloseBtn = self.root:getChild("closeBtn")
end
