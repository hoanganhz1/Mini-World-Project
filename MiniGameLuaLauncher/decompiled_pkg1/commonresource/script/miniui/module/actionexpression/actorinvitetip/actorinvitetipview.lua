local actorInviteTipView = Class("actorInviteTipView", ClassList.UIBaseView)

function actorInviteTipView:Create(param)
  return ClassList.actorInviteTipView.new(param)
end

function actorInviteTipView:Init(param)
  self.super:Init(param)
  self.root:SetFrameStrata(FS_BACKGROUND)
  self.root:SetFrameLevel(1019)
end

function actorInviteTipView:InitView(param)
  local movieclip = UIPackage:createObject("actorInviteTip", "mc_ui_zbhz_" .. param.actId)
  self.root:getChild("btn_actorInviteTip"):addChild(movieclip)
  movieclip:setPosition(15, 15)
  local control = self.root:getController("c1")
  if GetInst("actionExpressionManager"):isPC() then
    control:setSelectedIndex(0)
  else
    control:setSelectedIndex(1)
  end
end

return actorInviteTipView
