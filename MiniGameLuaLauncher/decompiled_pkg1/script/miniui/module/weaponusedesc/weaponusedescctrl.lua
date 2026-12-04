local weaponUseDescCtrl = Class("weaponUseDescCtrl", ClassList.UIBaseCtrl)

function weaponUseDescCtrl:Create(param)
  return ClassList.weaponUseDescCtrl.new(param)
end

function weaponUseDescCtrl:Init(param)
  self.super:Init(param)
end

function weaponUseDescCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function weaponUseDescCtrl:Refresh()
  self.view.root:SetFrameStrata(FS_HIGH)
  self.view.root:SetFrameLevel(5001)
  self.super:Refresh()
  self.curIdx = 1
  self.view:UpdateView(self.curIdx)
end

function weaponUseDescCtrl:Reset()
  self.super:Reset()
end

function weaponUseDescCtrl:FGUIHandleEvent(eventName)
end

function weaponUseDescCtrl:Btn_nextClick()
  if self.curIdx < 3 then
    self.curIdx = self.curIdx + 1
    self.view:UpdateView(self.curIdx)
  else
    GetInst("MiniUIManager"):CloseUI("weaponUseDescAutoGen")
  end
end

return weaponUseDescCtrl
