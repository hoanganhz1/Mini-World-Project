local HouseFromCommentCtrl = Class("HouseFromCommentCtrl", ClassList.UIBaseCtrl)

function HouseFromCommentCtrl:Create(param)
  return ClassList.HouseFromCommentCtrl.new(param)
end

function HouseFromCommentCtrl:Init(param)
  self.super:Init(param)
end

function HouseFromCommentCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function HouseFromCommentCtrl:Refresh()
  self.super:Refresh()
end

function HouseFromCommentCtrl:Reset()
  self.super:Reset()
end

function HouseFromCommentCtrl:Remove()
  self.super:Reset()
end

function HouseFromCommentCtrl:FGUIHandleEvent(eventName)
end
