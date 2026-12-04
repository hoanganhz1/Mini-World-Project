local mainView = Class("mainView", ClassList.UIBaseView)

function mainView:Create(param)
  return ClassList.mainView.new(param)
end

function mainView:Init(param)
  self.super:Init(param)
  self.root = param.root
  if self.root then
    self.root:makeFullScreen()
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.root:SetFrameStrata(FS_BACKGROUND)
    self.root:SetFrameLevel(2)
  end
  GetInst("ActivityAnniversaryManager"):ReqConfig(function()
    local startTime = GetInst("ActivityAnniversaryManager"):getTimeStamp(GetInst("ActivityAnniversaryManager").startTime)
    local endTime = GetInst("ActivityAnniversaryManager"):getTimeStamp(GetInst("ActivityAnniversaryManager").endTime)
    local curTimestamp = getServerTime()
    if startTime <= curTimestamp and endTime >= curTimestamp then
      local CltVersion = LuaInterface and LuaInterface.getCltVersion and LuaInterface:getCltVersion() or 0
      if CltVersion and 68352 <= CltVersion and not getkv("anniversary_invite_letter") then
        GetInst("MiniUIManager"):AddPackage({
          "miniui/miniworld/activity_anniversary_letter"
        })
        GetInst("MiniUIManager"):OpenUI("main_letter", "miniui/miniworld/activity_anniversary_letter", "main_letterAutoGen")
      end
    end
  end)
end

local function handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function mainView:InitView()
  self.widgets.bg = self.root:getChild("img_home_background")
  self.widgets.btn_startgameBg = self.root:getChildByPath("btn_home_startthegame.btn_home_startthegame")
  self.widgets.btn_startgameModelView = self.root:getChildByPath("btn_home_startthegame.modelview")
  self.widgets.btn_gameslobbyBg = self.root:getChildByPath("btn_home_gameslobby.btn_home_gameslobby")
  self.widgets.btn_gameslobbyModelView = self.root:getChildByPath("btn_home_gameslobby.modelview")
  self.widgets.icon_minimallBg = self.root:getChildByPath("icon_home_minimall.icon_home_minimall")
  self.widgets.btn_creationcenterBg = self.root:getChildByPath("btn_home_creationcenter.btn_home_creationcenter")
  self.widgets.uin = self.root:getChildByPath("personal_avatar_name_id.uin")
  self.widgets.name = self.root:getChildByPath("personal_avatar_name_id.name")
  self.widgets.haedIcon = self.root:getChildByPath("personal_avatar_name_id.icon")
  self.widgets.haedBoard = self.root:getChildByPath("personal_avatar_name_id.board")
  self.widgets.beansText = self.root:getChildByPath("icon_minibeans.text")
  self.widgets.coinText = self.root:getChildByPath("icon_minicoin.text")
  self.widgets.main_guide = self.root:getChild("main_guide")
  self.widgets.tips_guide = self.root:getChild("tips_guide")
  self.widgets.text_guide = self.root:getChild("text_guide")
  self.widgets.board_tips = self.root:getChild("board_tips")
  self.widgets.frame_guide = self.root:getChild("frame_guide")
  self.widgets.board_tips = self.root:getChild("board_tips")
  self.widgets.text_guide = self.root:getChild("text_guide")
  self.widgets.img_guide_hxl_right = self.root:getChild("img_guide_hxl")
  self.widgets.img_guide_hxl_left = self.root:getChild("img_guide_hxl_right")
  self.widgets.main_guide:setVisible(false)
  self.widgets.btnSkip_Text = self.root:getChildByPath("btn_skip.text_skip")
  self.widgets.btnSkip_Text:setText(GetS(1110010))
  self.widgets.tips_activity = self.root:getChild("tips_activity")
  self.widgets.txt_guideWonderful = self.root:getChild("txt_guideWonderful")
  self.widgets.txt_guideWonderful:setText(GetS(1100020))
  self.widgets.btn_giftbox:setVisible(false)
  self.widgets.btn_comeback:setVisible(false)
  self.widgets.btn_task:setVisible(false)
  self.widgets.btn_downloading:setVisible(false)
  self:OpenPopusGuide()
  self:InitFeedBanner()
  self:SetUseSkin()
  self.frame_bubble_bg_srcW = self.widgets.frame_bubble_bg:getWidth()
  self.frame_bubble_srcPosX = self.widgets.frame_bubble:getX()
end

function mainView:SetUseSkin()
  if SkinConfigCtrl and SkinConfigCtrl.useSkinId then
    SkinConfigCtrl.useSkinId(2)
  end
end

function mainView:InitFeedBanner()
  if not GetInst("FeedBannerMgr"):GetFeedOpenStatus() then
    local widgets = {
      self.widgets.btn_home_startthegame,
      self.widgets.btn_home_gameslobby,
      self.widgets.btn_home_minimall,
      self.widgets.btn_home_creationcenter,
      self.widgets.btn_resource_shop
    }
    GetInst("FeedBannerMgr"):MainUiAligCenter(widgets)
    return
  end
  if self.widgets.feedBannder then
    return
  end
  self.widgets.feedBannder = UIPackage:createObject("homepage", "FeedBanner")
  self.widgets.FeedParent:addChild(self.widgets.feedBannder)
  local param = {
    view = self.widgets.feedBannder
  }
  self.widgets.feedBannder:SetFrameStrata(FS_BACKGROUND)
  self.widgets.feedBannder:SetFrameLevel(2)
  GetInst("FeedBannerMgr"):InitMgr(param)
end

function mainView:OpenPopusGuide()
  if GetInst("mainDataMgr"):GetNewUser() then
    setkv("guide_new_user", 1)
    PushTips(handler(self, self.OpenGuideView), handler(self, self.HideGuideView), "p0", "UserGudieBubble")
  elseif GetInst("mainDataMgr"):ifOldUserOnce() then
    PushTips(handler(self, self.OpenGuideView), handler(self, self.HideGuideView), "p0", "UserGudieBubble")
  end
end

function mainView:OpenGuideView()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/hpm_guide",
    "miniui/miniworld/c_hpm_guide"
  })
  GetInst("MiniUIManager"):OpenUI("popups_guide", "miniui/miniworld/hpm_guide", "popups_guideAutoGen")
end

function mainView:RefreshBg()
  if self.widgets.bg then
    self.widgets.bg:setIcon("ui/mobile/texture0/bigtex/img_home_background.png")
  end
  if self.widgets.btn_startgameBg then
    self.widgets.btn_startgameBg:setIcon("ui/mobile/texture0/bigtex/icon_home_startthegame.png")
  end
  if self.widgets.btn_startgameModelView then
    local comp = self.widgets.btn_startgameModelView
    if not comp.getOrInitModelView then
      return
    end
    local view = comp:getOrInitModelView()
    if view then
      view:setBackground("ui/models/selrole1_1.omod")
      view:setCameraWidthFov(30)
      view:setCameraLookAt(0, 0, -1800, 0, 200, 0)
      view:setActorPosition(-220, 0, 0)
    end
  end
  local startgame_font = self.root:getChildByPath("btn_home_startthegame.loader_font_start")
  if startgame_font then
    startgame_font:setIcon("ui/mobile/texture0/bigtex/img_home_font_start.png")
  end
  if self.widgets.btn_gameslobbyBg then
    self.widgets.btn_gameslobbyBg:setIcon("ui/mobile/texture0/bigtex/icon_home_gameslobby.png")
  end
  if self.widgets.btn_gameslobbyModelView then
    local comp = self.widgets.btn_gameslobbyModelView
    if not comp.getOrInitModelView then
      return
    end
    local view = comp:getOrInitModelView()
    if view then
      view:setBackground("ui/models/selrole2_1.omod")
      view:setCameraWidthFov(30)
      view:setCameraLookAt(0, 0, -1800, 0, 200, 0)
      view:setActorPosition(-220, 0, 0)
    end
  end
  local gameslobby_font = self.root:getChildByPath("btn_home_gameslobby.loader_font_online")
  if gameslobby_font then
    gameslobby_font:setIcon("ui/mobile/texture0/bigtex/img_home_font_online.png")
  end
  if self.widgets.icon_minimallBg then
    self.widgets.icon_minimallBg:setIcon("ui/mobile/texture0/bigtex/icon_home_minimall.png")
  end
  if self.widgets.btn_creationcenterBg then
    self.widgets.btn_creationcenterBg:setIcon("ui/mobile/texture0/bigtex/icon_home_creationcenter.png")
  end
end

function mainView:RefreshName()
  if not self.widgets.name then
    return
  end
  local nickName = AccountManager:getNickName()
  if not IsIgnoreReplace(nickName, {CheckMiniAccountNick = true}) then
    nickName = ReplaceFilterString(nickName)
  end
  self.widgets.name:setText(AccountManager:getBlueVipIconStr(AccountManager:getUin()) .. nickName)
  G_VipNamePreFixEntrency(self.widgets.name, AccountManager:getUin(), nickName, self.widgets.name:getColor())
end

function mainView:RefreshUin()
  if self.widgets.uin then
    self.widgets.uin:setText(tostring(GetMyUin()))
  end
end

function mainView:RefreshHead()
  HeadCtrl:LoadAvatarBody()
  HeadCtrl:MiniwMainHead()
end

function mainView:RefreshMeans()
  local mini_coin = 0
  local mini_bean = 0
  if not IsStandAloneMode("") then
    mini_bean = AccountManager:getAccountData():getMiniBean()
    mini_coin = AccountManager:getAccountData():getMiniCoin()
  end
  if self.widgets.beansText then
    self.widgets.beansText:setText(mini_bean)
  end
  if self.widgets.coinText then
    self.widgets.coinText:setText(mini_coin)
  end
end

function mainView:RefreshCertification()
  local realNameFrameFont = self.root:getChild("title_realname")
  if not AccountManager.get_channel_realname_info then
    realNameFrameFont:setVisible(false)
    return
  end
  local retTab = AccountManager:get_channel_realname_info() or {}
  if not retTab.isrealname then
    realNameFrameFont:setVisible(false)
    return
  end
  realNameFrameFont:setVisible(true)
  if retTab.use_channel_realname then
    realNameFrameFont:setText(GetS(1000935))
  else
    realNameFrameFont:setText(GetS(1000934))
  end
end

function mainView:RefreshVersion()
  local version = self.root:getChild("title_versionnumber")
  UpdateUI_WaterMark(version)
end

function mainView:RefreshView()
  self:RefreshHead()
  self:RefreshName()
  self:RefreshUin()
  self:RefreshMeans()
  self:RefreshCertification()
  self:HideFriendBubble()
  self:RefreshBg()
end

function mainView:GetHeadIcon()
  return self.widgets.haedIcon
end

function mainView:GetHeadBoard()
  return self.widgets.haedBoard
end

function mainView:GetFirstRechargeBtn()
  return self.widgets.btn_luckybag
end

function mainView:ShowFriendBubble(txt)
  self.widgets.frame_bubble:setVisible(true)
  self.widgets.frame_bubble_text:setText(txt)
  local bgW = self.widgets.frame_bubble_text:getWidth() + 54
  self.widgets.frame_bubble_bg:setWidth(bgW)
  local destPosX = self.frame_bubble_srcPosX
  if bgW > self.frame_bubble_bg_srcW then
    destPosX = destPosX - (bgW - self.frame_bubble_bg_srcW)
  end
  self.widgets.frame_bubble:setX(destPosX)
  self.widgets.frame_bubble_text:setX(27)
  self.widgets.frame_bubble_arrow:setX(bgW - 54)
end

function mainView:GetActivityTriggerBtn()
  return self.widgets.btn_giftbox
end

function mainView:StartGuide()
  self.widgets.main_guide:setVisible(true)
  self.widgets.tips_activity:setVisible(false)
  if GetInst("mainDataMgr"):GetNewUser() then
    standReportEvent("3902", "NEWPLAYER_GUIDE_GAMESTART", "Next", "view")
    GetInst("mainDataMgr"):SetNewStep(GetInst("mainDataMgr"):GetNewStep() + 1)
    if GetInst("mainDataMgr"):GetNewStep() == 1 then
      self.widgets.text_guide:setText(GetS(1110004))
      self:UpdateFrameGuide(self.widgets.btn_home_startthegame:getWidth() + 8, self.widgets.btn_home_startthegame:getHeight() + 8, self.widgets.btn_home_startthegame:getX() - 4, self.widgets.btn_home_startthegame:getY() - 4)
      self:UpdateTipsGuide(self.widgets.frame_guide:getX() + self.widgets.frame_guide:getWidth() - 60, self.widgets.frame_guide:getY() - 5)
      self:ShowGuideGirlView(false)
      self.widgets.btn_home_startthegame:SetFrameLevel(2)
    end
  else
    standReportEvent("3902", "OLDPLAYER_GUIDE_CREATE", "Next", "view")
    GetInst("mainDataMgr"):SetOldStep(GetInst("mainDataMgr"):GetOldStep() + 1)
    if GetInst("mainDataMgr"):GetOldStep() == 1 then
      self.widgets.text_guide:setText(GetS(1110006))
      self:UpdateFrameGuide(self.widgets.btn_creationcenterBg:getWidth(), self.widgets.btn_creationcenterBg:getHeight() + 8, self.widgets.btn_home_creationcenter:getX(), self.widgets.btn_home_creationcenter:getY() - 4)
      self:UpdateTipsGuide(self.widgets.frame_guide:getX() - self.widgets.frame_guide:getWidth() - 75, self.widgets.frame_guide:getY() - 5)
      self:ShowGuideGirlView(true)
      self.widgets.btn_home_creationcenter:SetFrameLevel(2)
    end
  end
end

function mainView:UpdateGuide(clkType)
  if GetInst("mainDataMgr"):GetNewUser() then
    GetInst("mainDataMgr"):SetNewStep(GetInst("mainDataMgr"):GetNewStep() + 1)
    if GetInst("mainDataMgr"):GetNewStep() == 2 then
      self.widgets.btn_home_startthegame:SetFrameLevel(2)
      if clkType == 1 then
        standReportEvent("3902", "NEWPLAYER_GUIDE_GAMESTART", "Next", "click")
      else
        standReportEvent("3902", "NEWPLAYER_GUIDE_GAMESTART", "Skip", "click")
        self:RemoveNewGuide()
        return
      end
      standReportEvent("3902", "NEWPLAYER_GUIDE_GAMECENTER", "Next", "view")
      self.widgets.text_guide:setText(GetS(1110005))
      self:UpdateFrameGuide(self.widgets.btn_home_gameslobby:getWidth() + 8, self.widgets.btn_home_gameslobby:getHeight() + 8, self.widgets.btn_home_gameslobby:getX() - 4, self.widgets.btn_home_gameslobby:getY() - 4)
      self:UpdateTipsGuide(self.widgets.frame_guide:getX() - self.widgets.frame_guide:getWidth() - 100, self.widgets.frame_guide:getY() - 5)
      self:ShowGuideGirlView(true)
      self.widgets.btn_home_gameslobby:SetFrameLevel(2)
    elseif GetInst("mainDataMgr"):GetNewStep() == 3 then
      self.widgets.btn_home_gameslobby:SetFrameLevel(2)
      if clkType == 1 then
        standReportEvent("3902", "NEWPLAYER_GUIDE_GAMECENTER", "Next", "click")
      else
        standReportEvent("3902", "NEWPLAYER_GUIDE_GAMECENTER", "Skip", "click")
        self:RemoveNewGuide()
        return
      end
      standReportEvent("3902", "NEWPLAYER_GUIDE_CREATE", "Next", "view")
      self.widgets.text_guide:setText(GetS(1110006))
      self:UpdateFrameGuide(self.widgets.btn_creationcenterBg:getWidth(), self.widgets.btn_creationcenterBg:getHeight() + 8, self.widgets.btn_home_creationcenter:getX(), self.widgets.btn_home_creationcenter:getY() - 4)
      self:UpdateTipsGuide(self.widgets.frame_guide:getX() - self.widgets.frame_guide:getWidth() - 75, self.widgets.frame_guide:getY() - 5)
      self:ShowGuideGirlView(true)
      self.widgets.btn_home_creationcenter:SetFrameLevel(2)
    elseif GetInst("mainDataMgr"):GetNewStep() == 4 then
      self.widgets.btn_resource_shop:SetFrameLevel(2)
      self.widgets.btn_home_creationcenter:SetFrameLevel(2)
      if clkType == 1 then
        standReportEvent("3902", "NEWPLAYER_GUIDE_CREATE", "Next", "click")
      else
        standReportEvent("3902", "NEWPLAYER_GUIDE_CREATE", "Skip", "click")
        self:RemoveNewGuide()
        return
      end
      standReportEvent("3902", "NEWPLAYER_GUIDE_STORE", "Next", "view")
      self.widgets.text_guide:setText(GetS(1110007))
      self:UpdateFrameGuide(self.widgets.btn_home_minimall:getWidth(), self.widgets.btn_home_minimall:getHeight(), self.widgets.btn_home_minimall:getX(), self.widgets.btn_home_minimall:getY())
      self:UpdateTipsGuide(self.widgets.frame_guide:getX() - self.widgets.frame_guide:getWidth() - 70, self.widgets.frame_guide:getY() - 5)
      self:ShowGuideGirlView(true)
      self.widgets.btn_home_minimall:SetFrameLevel(2)
    elseif GetInst("mainDataMgr"):GetNewStep() == 5 then
      self.widgets.btn_home_minimall:SetFrameLevel(2)
      if clkType == 1 then
        standReportEvent("3902", "NEWPLAYER_GUIDE_STORE", "Next", "click")
      else
        standReportEvent("3902", "NEWPLAYER_GUIDE_STORE", "Skip", "click")
        self:RemoveNewGuide()
        return
      end
      standReportEvent("3902", "NEWPLAYER_GUIDE_FEED", "Next", "view")
      self.widgets.text_guide:setText(GetS(1110008))
      self:UpdateFrameGuide(self.widgets.feedBannder:getWidth(), self.widgets.feedBannder:getHeight() - 60, self.widgets.feedBannder:getX(), self.widgets.feedBannder:getY() + 80)
      self:UpdateTipsGuide(self.widgets.frame_guide:getX() + self.widgets.frame_guide:getWidth() - 40, self.widgets.frame_guide:getY() - 5)
      self:ShowGuideGirlView(false)
    else
      if clkType == 1 then
        standReportEvent("3902", "NEWPLAYER_GUIDE_FEED", "Next", "click")
      else
        standReportEvent("3902", "NEWPLAYER_GUIDE_FEED", "Skip", "click")
      end
      self.widgets.feedBannder:SetFrameLevel(2)
      self:RemoveNewGuide()
    end
  else
    GetInst("mainDataMgr"):SetOldStep(GetInst("mainDataMgr"):GetOldStep() + 1)
    if GetInst("mainDataMgr"):GetOldStep() == 2 then
      self.widgets.btn_resource_shop:SetFrameLevel(2)
      self.widgets.btn_home_creationcenter:SetFrameLevel(2)
      if clkType == 1 then
        standReportEvent("3902", "OLDPLAYER_GUIDE_CREATE", "Next", "click")
      else
        standReportEvent("3902", "OLDPLAYER_GUIDE_CREATE", "Skip", "click")
        self:RemoveOldGuide()
        return
      end
      standReportEvent("3902", "OLDPLAYER_GUIDE_HOME", "Next", "view")
      self.widgets.text_guide:setText(GetS(1110009))
      self:UpdateFrameGuide(self.widgets.btn_home:getWidth() + 8, self.widgets.btn_home:getHeight() + 8, self.widgets.btn_home:getX() - 8, self.widgets.btn_home:getY() - 8)
      self:UpdateTipsGuide(self.widgets.frame_guide:getX() + self.widgets.frame_guide:getWidth() - 400, self.widgets.frame_guide:getY() - 170)
      self:ShowGuideGirlView(true)
      self.widgets.btn_home:SetFrameLevel(2)
    elseif GetInst("mainDataMgr"):GetOldStep() == 3 then
      self.widgets.btn_home:SetFrameLevel(2)
      if clkType == 1 then
        standReportEvent("3902", "OLDPLAYER_GUIDE_HOME", "Next", "click")
      else
        standReportEvent("3902", "OLDPLAYER_GUIDE_HOME", "Skip", "click")
        self:RemoveOldGuide()
        return
      end
      standReportEvent("3902", "OLDPLAYER_GUIDE_FEED", "Next", "view")
      self.widgets.text_guide:setText(GetS(1110008))
      self:UpdateFrameGuide(self.widgets.feedBannder:getWidth(), self.widgets.feedBannder:getHeight() - 60, self.widgets.feedBannder:getX(), self.widgets.feedBannder:getY() + 80)
      self:UpdateTipsGuide(self.widgets.frame_guide:getX() + self.widgets.frame_guide:getWidth() - 40, self.widgets.frame_guide:getY() - 5)
      self:ShowGuideGirlView(false)
      self.widgets.feedBannder:SetFrameLevel(2)
    else
      if clkType == 1 then
        standReportEvent("3902", "OLDPLAYER_GUIDE_FEED", "Next", "click")
      else
        standReportEvent("3902", "OLDPLAYER_GUIDE_FEED", "Skip", "click")
      end
      self:RemoveOldGuide()
    end
  end
end

function mainView:RemoveNewGuide()
  RemoveTips("p0", "UserGudieBubble")
  threadpool:delay(1, function()
    GetInst("mainDataMgr"):SetNewUser(false)
    GetInst("UserTaskInterface"):UserTaskReFresh()
  end)
end

function mainView:RemoveOldGuide()
  RemoveTips("p0", "UserGudieBubble")
  threadpool:delay(1, function()
    GetInst("mainDataMgr"):SetOldUser(false)
  end)
end

function mainView:UpdateFrameGuide(w, h, x, y)
  self.widgets.frame_guide:setWidth(w)
  self.widgets.frame_guide:setHeight(h)
  self.widgets.frame_guide:setX(x)
  self.widgets.frame_guide:setY(y)
end

function mainView:UpdateTipsGuide(x, y)
  self.widgets.tips_guide:setX(x)
  self.widgets.tips_guide:setY(y)
end

function mainView:HideGuideView()
  self.widgets.main_guide:setVisible(false)
end

function mainView:ShowGuideGirlView(bol)
  if bol == true then
    self.widgets.img_guide_hxl_right:setVisible(false)
    self.widgets.img_guide_hxl_left:setVisible(true)
  else
    self.widgets.img_guide_hxl_right:setVisible(true)
    self.widgets.img_guide_hxl_left:setVisible(false)
  end
end

function mainView:HideFriendBubble()
  self.widgets.frame_bubble:setVisible(false)
end

function mainView:HideWelfareNotice()
  self.widgets.btn_welfare_notice:setVisible(false)
end

function mainView:ShowWelfareNotice(str)
  self.widgets.btn_welfare_notice:setVisible(true)
  self.widgets.btn_welfare_notice_text:setText(str)
  local width = self.widgets.btn_welfare_notice_text:getWidth()
  self.widgets.btn_welfare_notice_bg:setWidth(width + 28)
end

function mainView:SetWelfareRedDot(count)
  if count and 0 < count then
    self.widgets.btn_welfare_tips_reddot:setVisible(true)
    if 1 < count then
      if 99 < count then
        count = 99
      end
      self.widgets.btn_welfare_reddot_text:setVisible(true)
      self.widgets.btn_welfare_reddot_text:setText(count)
      self.widgets.btn_welfare_reddot_text:setText("")
    else
      self.widgets.btn_welfare_reddot_text:setVisible(false)
    end
  else
    self.widgets.btn_welfare_tips_reddot:setVisible(false)
  end
end

function mainView:ReportRedTipsIsVisible(name)
  return self.root:getChildByPath(name):isVisible()
end

function mainView:DetachModelFromMV(comp)
  if not comp then
    print("UI ERROR: mainView:DetachModelFromMV comp is nil")
    return
  end
  if comp and not comp.getOrInitModelView then
    return print("UI ERROR: mainView:DetachModelFromMV comp.getOrInitModelView is nil")
  end
  local view = comp:getOrInitModelView()
  if view then
    view:setBackground(nil)
    comp:clearContent()
  end
end

function mainView:DetachAllUIModel()
  self:DetachModelFromMV(self.widgets.btn_startgameModelView)
  self:DetachModelFromMV(self.widgets.btn_gameslobbyModelView)
end

return mainView
