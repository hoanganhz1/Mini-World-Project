local main_userinfocardView = Class("main_userinfocardView", ClassList.UIBaseView)

function main_userinfocardView:Create(param)
  return ClassList.main_userinfocardView.new(param)
end

function main_userinfocardView:Init(param)
  self.super:Init(param)
end

function main_userinfocardView:InitView()
  self.root:SetFrameStrata(FS_HIGH)
  self.root:SetFrameLevel(1000)
  self.c1Controller = self.root:getController("c1")
  self.head = self.root:getChildByPath("n10.headicon")
  self.headframe = self.root:getChildByPath("n10.headframe")
  self.nickname = self.root:getChild("r_title_name")
  self.uin = self.root:getChild("r_title_number")
  self.homeText = self.widgets.btn1:getChild("title_home")
  self.addfriendText = self.widgets.btn2:getChild("title_addfriend")
  self.country = self.root:getChild("country")
  self.homeText:setText(GetS(190000))
  self.addfriendText:setText(GetS(190001))
end

function main_userinfocardView:ShowUserInfo(data)
  if data == nil then
    return
  end
  if data.uin == AccountManager:getUin() then
    self.c1Controller:setSelectedIndex(0)
  else
    self.c1Controller:setSelectedIndex(1)
  end
  G_VipNamePreFixEntrency(self.nickname, data.uin, data.name, self.nickname:getColor())
  self.uin:setText(getShortUin(data.uin))
  HeadCtrl:SetPlayerHeadIcoByUin(self.head, data.uin, data.model, data.skin, data.hasAvatar)
  HeadFrameCtrl:SetPlayerheadFrame_FGUI(self.headframe, data.frameid)
  if IsMyFriend(data.uin) then
    self.addfriendText:setText(GetS(190002))
    standReportEvent("59", "USER_INFO_CARD", "PrivateChat", "view")
  else
    self.addfriendText:setText(GetS(190001))
    standReportEvent("59", "USER_INFO_CARD", "AddFriends", "view")
  end
  AreaFlagMgr:RefreshCountryFlag(data.uin, self.country, true)
end
