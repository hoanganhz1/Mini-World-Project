local CreateMonsterFramePageCtrl = Class("CreateMonsterFramePageCtrl", ClassList.UIBaseCtrl)

function CreateMonsterFramePageCtrl:Create(param)
  return ClassList.CreateMonsterFramePageCtrl.new(param)
end

function CreateMonsterFramePageCtrl:Init(param)
  self.super:Init(param)
end

function CreateMonsterFramePageCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function CreateMonsterFramePageCtrl:Refresh()
  self.super:Refresh()
end

function CreateMonsterFramePageCtrl:Reset()
  self.super:Reset()
end

function CreateMonsterFramePageCtrl:Remove()
  self.super:Reset()
end

function CreateMonsterFramePageCtrl:FGUIHandleEvent(eventName)
end
