local MusicOpCompCtrl = Class("MusicOpCompCtrl", ClassList.UIBaseCtrl)

function MusicOpCompCtrl:Create(param)
  return ClassList.MusicOpCompCtrl.new(param)
end

function MusicOpCompCtrl:Init(param)
  self.super:Init(param)
end

function MusicOpCompCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function MusicOpCompCtrl:Refresh()
  self.super:Refresh()
end

function MusicOpCompCtrl:Reset()
  self.super:Reset()
end

function MusicOpCompCtrl:Remove()
  self.super:Reset()
end

function MusicOpCompCtrl:FGUIHandleEvent(eventName)
end

function MusicOpCompCtrl:MusicPlayModeBtnClick(obj, context)
  MusicPlayModeBtn_OnClick()
end

function MusicOpCompCtrl:MusicPreinstallBtnClick(obj, context)
  MusicPreinstallBtn_OnClick()
end

function MusicOpCompCtrl:UpdateMusicPreintallBtnTips(txt)
  self.view.widgets.musicPreinstallBtnTips:setText(txt)
end

function MusicOpCompCtrl:VisibleMusicPlayModeBtn(show)
  self.view.widgets.musicPlayModeBtn:setVisible(show)
end

function MusicOpCompCtrl:VisibleMusicPreinstallBtn(show)
  self.view.widgets.musicPreinstallBtn:setVisible(show)
end

function MusicOpCompCtrl:IsMusicPlayModeBtnVisible()
  return self.view.widgets.musicPlayModeBtn:isVisible()
end

function MusicOpCompCtrl:IsMusicPreinstallBtnVisible()
  return self.view.widgets.musicPreinstallBtn:isVisible()
end

return MusicOpCompCtrl
