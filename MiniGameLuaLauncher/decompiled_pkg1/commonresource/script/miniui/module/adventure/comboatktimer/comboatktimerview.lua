local ComboAtkTimerView = Class("ComboAtkTimerView", ClassList.UIBaseView)

function ComboAtkTimerView:Create(param)
  return ClassList.ComboAtkTimerView.new(param)
end

function ComboAtkTimerView:Init(param)
  self.super:Init(param)
end

function ComboAtkTimerView:GetHandleNodes()
  self.img_timer1 = self.root:getChild("wait1")
  self.img_timer2 = self.root:getChild("wait2")
end

function ComboAtkTimerView:Start()
  self.root:SetFrameLevel(1)
  self.root:SetFrameStrata(FS_PARENT)
end

function ComboAtkTimerView:Refresh(data)
end

function ComboAtkTimerView:Reset()
end

return ComboAtkTimerView
