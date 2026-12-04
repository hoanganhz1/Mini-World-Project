local InGameCastView = Class("InGameCastView", ClassList.UIBaseView)

function InGameCastView:Create(param)
  return ClassList.InGameCastView.new(param)
end

function InGameCastView:Init(param)
  self.super:Init(param)
end

function InGameCastView:InitView()
end

function InGameCastView:PlayAnimation(data, userinfo, castinfo)
  G_VipNamePreFixEntrency(self.widgets.casterSubNodes.name, userinfo.uin, userinfo.name, self.widgets.casterSubNodes.name:getColor())
  HeadCtrl:SetPlayerHeadIcoByUin(self.widgets.casterSubNodes.loaderHead, userinfo.uin, userinfo.model, userinfo.skin, userinfo.hasAvatar)
  HeadFrameCtrl:SetPlayerheadFrame_FGUI(self.widgets.casterSubNodes.loaderHeadBox, userinfo.frameid)
  self.widgets.casterSubNodes.loaderBack:setURL("ui://t_shop/entryRes/" .. data.id .. "/back")
  self.widgets.casterSubNodes.loaderAni:setURL("ui://t_shop/entryRes/" .. data.id .. "/frameAni")
  self.widgets.casterSubNodes.content:setText(GetS(castinfo.Items[1].WelcomeID))
  local loadAni = self.widgets.casterSubNodes.loaderAni
  if loadAni.getPlayAction then
    local ani = loadAni:getPlayAction()
    if ani then
      ani:setFrame(0)
      ani:setPlaySettings(0, -1, 1, -1)
      if loadAni.getContent and loadAni:getContent().setPlaying then
        loadAni:getContent():setPlaying(true)
      end
    end
  end
  self:SetCasterSelectIdx(1)
end

function InGameCastView:SetVisible(bVisible)
  self.root:setVisible(bVisible)
end

function InGameCastView:SetCasterSelectIdx(idx)
  self.widgets.casterCtl:setSelectedIndex(idx)
end
