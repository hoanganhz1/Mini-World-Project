local Comp_room02Ctrl = Class("Comp_room02Ctrl", ClassList.UIBaseCtrl)

function Comp_room02Ctrl:Create(param)
  return ClassList.Comp_room02Ctrl.new(param)
end

function Comp_room02Ctrl:Init(param)
  self.super:Init(param)
end

function Comp_room02Ctrl:Start()
  self.super:Start()
  self.view:InitView()
  standReportEvent("1003", "NON_MEMBER_VOTE_SHOW", "", "view")
end

function Comp_room02Ctrl:Refresh()
  self.super:Refresh()
  self.view.root:SetFrameStrata(FS_HIGH)
  self.view.widgets.btn_vip:getChild("loader_banner_vip"):setURL("ui/mobile/texture0/bigtex/img_banner_vip.png")
end

function Comp_room02Ctrl:Reset()
  self.super:Reset()
end

function Comp_room02Ctrl:FGUIHandleEvent(eventName)
end

function Comp_room02Ctrl:FrameCloseButtonClick()
  GetInst("MiniUIManager"):CloseUI("Comp_room02AutoGen")
end

function Comp_room02Ctrl:Btn_vipClick()
  GetInst("MembersSysMgr"):ToMembersPayView()
  GetInst("MiniUIManager"):CloseUI("Comp_room02AutoGen")
  standReportEvent("1003", "NON_MEMBER_VOTE_SHOW", "GoToButton", "click")
end
