local MiniLobbyExView = Class("MiniLobbyExView", ClassList.UIBaseView)

function MiniLobbyExView:Create(param)
  return ClassList.MiniLobbyExView.new(param)
end

function MiniLobbyExView:Init()
  self.MiniLobbyEx = getglobal("MiniLobbyEx")
  self.roleView = getglobal("MiniLobbyExRoleView")
  self.Top = self:GetChild("Top", self.MiniLobbyEx)
  self.Center = self:GetChild("Center", self.MiniLobbyEx)
  self.Right = self:GetChild("Right", self.MiniLobbyEx)
  self.Bottom = self:GetChild("Bottom", self.MiniLobbyEx)
  self.ActivityBox = self:GetChild("ActivityBox", self.MiniLobbyEx)
  self.BirthSelect = self:GetChild("BirthSelect", self.MiniLobbyEx)
  self.RoleInfo = {
    Name = self:GetChild("RoleInfoName", self.Top),
    Uin = self:GetChild("RoleInfoUin", self.Top),
    HeadBtn = self:GetChild("RoleInfoHead", self.Top),
    HeadBkg = self:GetChild("RoleInfoHeadBkg", self.Top),
    HeadIcon = self:GetChild("RoleInfoHeadIcon", self.Top)
  }
  self.MiniBean = self:GetChild("MiniBean", self.Top)
  self.MiniCoin = self:GetChild("MiniCoin", self.Top)
  self.MiniBeanNum = self:GetChild("MiniBeanNum", self.Top)
  self.MiniCoinNum = self:GetChild("MiniCoinNum", self.Top)
  self.MiniBeanUvA = self:GetChild("MiniBeanUvA", self.Top)
  self.MiniCoinUvA = self:GetChild("MiniCoinUvA", self.Top)
  self.Notice = getglobal("MiniLobbyExNoticeFrame")
  self.NoticeText = self:GetChild("NoticeText", self.Notice)
  self.NoticeBg = self:GetChild("NoticeBkg", self.Notice)
  self:InitAPISelfBtn()
  self:InitCommonBtn()
  self:InitGuideUI()
end

function MiniLobbyExView:Start()
  self:UpdateNetworkSignal()
  self:InitRoleView()
end

function MiniLobbyExView:Refresh()
  self:SetRoleInfo()
  self:SetMiniMoneyInfo()
  self:UpdateUI()
  if GameUIGuideStep == self.define.NewGuideStep.CLICKMULTIPLAYER then
    self.Guide:Show()
    self:UpdateGameGuideUI()
  else
    self.Guide:Hide()
    self.Finger:Hide()
  end
  if GameUIGuideStep == self.define.NewGuideStep.CLICKMULTIPLAYER and self.Guide:IsShown() then
    statisticsGameEventNew(964, GetClientInfo():getDeviceID(), not (not IsFirstEnterNoviceGuide or enterGuideAgain) and 1 or 2, IsSkipFromGuideOrFirstMap and 1 or 2, GetClientInfo():isFirstEnterGame() and 1 or 2, tostring(get_game_lang()))
    StatisticsTools:send(true, true)
  end
end

function MiniLobbyExView:UpdateNetworkSignal()
  local LobbyNetwork = getglobal("MiniLobbyExBottomNetwork")
  local LobbyNetworkBkg = getglobal("MiniLobbyExBottomNetworkBkg")
  local LobbyNetworkText = getglobal("MiniLobbyExBottomNetworkText")
  local MiniWorksNetworkBkg = getglobal("MiniWorksFrameTopNetworkNetworkWifi")
  local MiniWorksNetworkStateText = getglobal("MiniWorksFrameStateText")
  local MiniWorksNoNetworkHintTx = getglobal("MiniWorksFrameNoNetworkHintText")
  local ShopWorkNetworkBkg = getglobal("ShopworkNetworkWifi")
  local FriendWorkNetworkBkg = getglobal("FriendFrameworkNetworkWifi")
  local RoomWorkNetworkBkg = getglobal("RoomFrameworkNetworkWifi")
  local PlayerWorkNetworkBkg = getglobal("PlayerExhibitionCenterworkNetworkWifi")
  
  local function network_refresh_func()
    local net_work_power = GetClientInfo():getNetworkSignal() or 0
    local isNoNetwork = GetNetworkState()
    if (isNoNetwork == 1 or isNoNetwork == 2) and net_work_power ~= 0 then
      if net_work_power == 3 then
        LobbyNetwork:SetTexUV("icon_wifi_green")
        MiniWorksNetworkBkg:SetTexUV("icon_wifi_green")
        ShopWorkNetworkBkg:SetTexUV("icon_wifi_green")
        FriendWorkNetworkBkg:SetTexUV("icon_wifi_green")
        RoomWorkNetworkBkg:SetTexUV("icon_wifi_green")
        PlayerWorkNetworkBkg:SetTexUV("icon_wifi_green")
        MiniWorksNoNetworkHintTx:Hide()
        UpdateMiniWorksStateFrame()
      elseif net_work_power == 2 then
        LobbyNetwork:SetTexUV("icon_wifi_orange")
        MiniWorksNetworkBkg:SetTexUV("icon_wifi_orange")
        ShopWorkNetworkBkg:SetTexUV("icon_wifi_orange")
        FriendWorkNetworkBkg:SetTexUV("icon_wifi_orange")
        RoomWorkNetworkBkg:SetTexUV("icon_wifi_orange")
        PlayerWorkNetworkBkg:SetTexUV("icon_wifi_orange")
        MiniWorksNoNetworkHintTx:Hide()
        UpdateMiniWorksStateFrame()
      elseif net_work_power == 1 then
        LobbyNetwork:SetTexUV("icon_wifi_red")
        MiniWorksNetworkBkg:SetTexUV("icon_wifi_red")
        ShopWorkNetworkBkg:SetTexUV("icon_wifi_red")
        FriendWorkNetworkBkg:SetTexUV("icon_wifi_red")
        RoomWorkNetworkBkg:SetTexUV("icon_wifi_red")
        PlayerWorkNetworkBkg:SetTexUV("icon_wifi_red")
        MiniWorksNoNetworkHintTx:Hide()
        UpdateMiniWorksStateFrame()
      end
    else
      LobbyNetwork:SetTexUV("aaa_icon_wifi_1")
      MiniWorksNetworkBkg:SetTexUV("aaa_icon_wifi_1")
      ShopWorkNetworkBkg:SetTexUV("aaa_icon_wifi_1")
      FriendWorkNetworkBkg:SetTexUV("aaa_icon_wifi_1")
      RoomWorkNetworkBkg:SetTexUV("aaa_icon_wifi_1")
      PlayerWorkNetworkBkg:SetTexUV("aaa_icon_wifi_1")
      MiniWorksNetworkStateText:SetText(GetS(7323))
      if IsStandAloneMode("") then
        LobbyNetworkText:Show()
        LobbyNetworkBkg:Hide()
        LobbyNetwork:Hide()
      else
        LobbyNetworkText:Hide()
        LobbyNetworkBkg:Show()
        LobbyNetwork:Show()
      end
    end
  end
  
  threadpool:timer(2592000, 10, network_refresh_func)
end

function MiniLobbyExView:InitAPISelfBtn()
  self.GuanBanFuliBtn = self:GetChild("GuanBanFuliBtn", self.Top)
  self.QQBlueVipBtn = self:GetChild("QQBlueVipBtn", self.Top)
  self.BlueVip7k7kBtn = self:GetChild("7k7kBlueVipBtn", self.Top)
  self.ShouQBtn = self:GetChild("ShouQBtn", self.Top)
  self.BindQQBtn = self:GetChild("BindQQBtn", self.Top)
  self.Activity4399Btn = self:GetChild("Activity4399Btn", self.Top)
  self.Login4399Btn = self:GetChild("Login4399Btn", self.Top)
  self.ChannelRewardBtn = self:GetChild("ChannelRewardBtn", self.Top)
  self.YYBForumBtn = self:GetChild("YYBForumBtn", self.Top)
  self.OppoForumBtn = self:GetChild("OppoForumBtn", self.Top)
  self.VivoForumBtn = self:GetChild("VivoForumBtn", self.Top)
end

function MiniLobbyExView:InitCommonBtn()
  self.Line = self:GetChild("Line", self.Top)
  self.Mail = self:GetChild("Mail", self.Top)
  self.Buddy = self:GetChild("Buddy", self.Top)
  self.BuddyNormal = self:GetChild("Normal", self.Buddy)
  self.BuddyPushedBG = self:GetChild("PushedBG", self.Buddy)
  self.Gift = self:GetChild("Gift", self.Top)
  self.FacebookThumbUp = self:GetChild("FacebookThumbUp", self.Top)
  self.Community = self:GetChild("Community", self.Top)
  self.VideoLive = self:GetChild("VideoLive", self.Top)
  self.Subscribe = self:GetChild("Subscribe", self.Top)
  self.Match = self:GetChild("Match", self.Top)
  self.LocalMapBtn = self:GetChild("LocalMap", self.Center)
  self.MiniWorksBtn = self:GetChild("MiniWorks", self.Center)
  self.ResourceShopBtn = self:GetChild("ResourceShop", self.Center)
  self.MultiplayerBtn = self:GetChild("Multiplayer", self.Center)
  self.HomeChestBtn = self:GetChild("HomeChest", self.Center)
  self.ComeBackBtn = self:GetChild("ComeBackBtn", self.Right)
  self.ActivityBtn = self:GetChild("Activity", self.Right)
  self.ARFactory = self:GetChild("ARFactory", self.Right)
  self.Shop = self:GetChild("Shop", self.Right)
  self.BattlePass = self:GetChild("BattlePass", self.Right)
  self.Shrink = self:GetChild("Shrink", self.Bottom)
  self.Finger = self:GetChild("Finger", self.MultiplayerBtn)
  self.RedTagUI = {}
  for key, value in pairs(self.define.RedTagDef) do
    for i = 1, #value do
      self.RedTagUI[value[i]] = self:GetChild(key .. value[i] .. "RedTag", self.MiniLobbyEx)
    end
  end
  self.AllBtnGroup = {
    Mail = self.Mail,
    Buddy = self.Mail,
    Gift = self.Gift,
    FacebookThumbUp = self.FacebookThumbUp,
    Community = self.Community,
    Subscribe = self.Subscribe,
    VideoLive = self.Match,
    Match = self.Match,
    ShouQBtn = self.ShouQBtn,
    ["7k7kBlueVipBtn"] = self.BlueVip7k7kBtn,
    BindQQBtn = self.BindQQBtn
  }
end

function MiniLobbyExView:InitGuideUI()
  self.Guide = self:GetChild("Guide", self.MiniLobbyEx)
  self.Guide:Hide()
  self.LocalMapFinger = self:GetChild("Finger", self.LocalMapBtn)
  self.Guide = self:GetChild("Guide", self.MiniLobbyEx)
  self.GuideContent = self:GetChild("Content", self.Guide)
  self.GuideContentText = self:GetChild("Text", self.GuideContent)
  self.GuideContentLine = self:GetChild("Line", self.GuideContent)
  self.GuideContentSquare = self:GetChild("Square", self.GuideContent)
  self.GuideContentDecorate = self:GetChild("Decorate", self.GuideContent)
  self.GuideContentContinueIcon = self:GetChild("ContinueIcon", self.GuideContent)
  self.GuideContentContinueText = self:GetChild("ContinueText", self.GuideContent)
  local name = self.GuideContent:GetName()
  if GetClientInfo():isPC() then
    self.GuideContentContinueIcon:Show()
    self.GuideContentContinueText:Show()
    self.GuideContentText:SetPoint("left", name, "left", 165, 25)
    self.GuideContentDecorate:SetPoint("bottomleft", name, "bottomleft", 0, -40)
  end
  self.NewGuide = self:GetChild("NewGuide", self.MiniLobbyEx)
  self.NewGuide:Hide()
end

function MiniLobbyExView:UpdateUI()
  self:UpdateApiIDSelfBtnState()
  self.MiniBean:Show()
  self.MiniCoin:Show()
  self:UpdateTopAreaBtnState()
end

function MiniLobbyExView:UpdateApiIDSelfBtnState()
  if ShowQQVipBtn() then
    self.QQBlueVipBtn:Show()
  else
    self.QQBlueVipBtn:Hide()
  end
  if IsShouQChannel(self.define.ApiId) then
    if self.define.ApiId == 47 then
      self.ShouQBtn:Hide()
    else
      self.ShouQBtn:Show()
    end
    self.QQBlueVipBtn:Show()
  else
    self.ShouQBtn:Hide()
    self.QQBlueVipBtn:Hide()
  end
  if self.define.ApiId == 2 then
    if GetChannelConfig():hasVersionParamsLoaded() and GetChannelConfig():getVersionParamInt("Account4399OpBtn", 1) == 1 then
      self.Login4399Btn:Show()
      self:Update4399BindState()
    end
    if ns_a4399 and ns_a4399.server_config and ns_a4399.server_config.gift then
      self.Activity4399Btn:Show()
    else
      self.Activity4399Btn:Hide()
    end
  else
    self.Login4399Btn:Hide()
  end
  if self.define.ApiId == 21 then
    self.YYBForumBtn:Show()
  else
    self.YYBForumBtn:Hide()
  end
  if self.define.ApiId == 13 then
    self.OppoForumBtn:Show()
  else
    self.OppoForumBtn:Hide()
  end
  if self.define.ApiId == 36 then
    self.VivoForumBtn:Show()
  else
    self.VivoForumBtn:Hide()
  end
end

function MiniLobbyExView:Update4399BindState()
  local normal = self:GetChild("Normal", self.Login4399Btn)
  local push = self:GetChild("PushedBG", self.Login4399Btn)
  if AccountManager:isBindTPAccount() then
    normal:SetTexUV("icon_4399id_h")
    push:SetTexUV("icon_4399id_h")
  else
    normal:SetTexUV("icon_4399id_n")
    push:SetTexUV("icon_4399id_n")
  end
end

function MiniLobbyExView:IsShowGiftAndRedTag()
  local isGiftShow = false
  local isShowRedTag = false
  local giftConfig = GetInst("ShopConfig"):GetCfgByKey("giftConfig")
  if giftConfig and giftConfig.totalSwitch == 1 and giftConfig.iconSwitch == 1 then
    isGiftShow = true
    if giftConfig.redPointSwitch > 0 then
      local redPointTime = getkv("shop_gift_redpoint_time")
      local redPointCount = getkv("shop_gift_redpoint_count") or 0
      redPointCount = tonumber(redPointCount)
      if redPointTime then
        local today = os.date("*t")
        local secondOfToday = os.time({
          day = today.day,
          month = today.month,
          year = today.year,
          hour = 0,
          minute = 0,
          second = 0
        })
        if redPointTime >= secondOfToday and redPointTime < secondOfToday + 86400 then
          if redPointCount < giftConfig.redPointSwitch then
            redPointCount = redPointCount + 1
            isShowRedTag = true
          end
        else
          redPointCount = 1
          isShowRedTag = true
        end
      else
        redPointCount = redPointCount + 1
        isShowRedTag = true
      end
      if isShowRedTag then
        GetInst("ShopConfig"):SetCfgByKey("redPointCount", redPointCount)
      end
    end
  end
  return isGiftShow, isShowRedTag
end

function MiniLobbyExView:IsShowCommunity()
  if ns_version and ns_version.btn and ns_version.btn.community == 1 then
    local apiId = self.define.ApiId
    if apiId == 999 or 100 < apiId and apiId < 200 or 300 < apiId and apiId < 400 then
      if ns_version.shequ and ns_version.shequ.url_pc2 then
        ns_version.shequ.url = ns_version.shequ.url_pc2
      else
        Log("pc not open")
        return
      end
    elseif ns_version.shequ and ns_version.shequ.url_mb2 then
      ns_version.shequ.url = ns_version.shequ.url_mb2
    else
      Log("mb not open")
      return
    end
    if not check_apiid_ver_conditions(ns_version.shequ) then
      Log("check_apiid_ver_conditions shequ not open")
      return
    end
    local s2, s2t = get_login_sign()
    if s2t and 10 < #s2t then
      return true
    else
      Log("not login s2")
      return
    end
  else
    Log("no community btn")
    return
  end
end

function MiniLobbyExView:IsShowSubscribe()
  ns_version.qq_share = ns_version.qq_share or {}
  local ns_wx_wb = check_apiid_ver_conditions(ns_version.qq_share.wx_wb_pub)
  local apiId = self.define.ApiId
  if (apiId == 999 or apiId < 300) and ns_wx_wb then
    if ns_version.subscribe and ns_version.subscribe.option1 and ns_version.subscribe.option2 then
      local pic1_url = ns_version.subscribe.option1.pic1_url
      local pic2_url = ns_version.subscribe.option2.pic2_url
      
      local function download_subscribe_pic_cb(picPath, frameName)
        local btnNormal = getglobal(frameName .. "Normal")
        local btnNormal = getglobal(frameName .. "Normal")
      end
      
      local function SubscribePictureReq(url, frameName)
        local filePath = g_photo_root .. getHttpUrlLastPart(url) .. "_"
        
        local function finishCb()
          local fsize = gFunc_getStdioFileSize(filePath) / 1000
          if 0 < fsize then
            setkv(url, filePath)
            getglobal(frameName .. "Normal"):SetTexture(filePath)
            getglobal(frameName .. "PushedBG"):SetTexture(filePath)
          end
        end
        
        ns_http.func.downloadPng(url, filePath, nil, nil, finishCb())
      end
      
      if pic1_url then
        SubscribePictureReq(pic1_url, "SubscribeFrameExWeChatBtn")
      end
      if pic2_url then
        SubscribePictureReq(pic2_url, "SubscribeFrameExWeiboBtn")
      end
    end
    return true
  else
    return false
  end
end

function MiniLobbyExView:IsShowMatch()
  if check_apiid_ver_conditions(ns_version.match) then
    local apiId = self.define.ApiId
    if apiId == 999 or 100 < apiId and apiId < 200 or 400 < apiId and apiId < 500 then
      if ns_version.match and ns_version.match.url_pc then
        ns_version.match.url = ns_version.match.url_pc
      else
        Log("pc not open")
        return
      end
    elseif ns_version.match and ns_version.match.url_mb then
      ns_version.match.url = ns_version.match.url_mb
    else
      Log("mb not open")
      return
    end
    return true
  else
    Log("no Match btn")
    return
  end
end

function MiniLobbyExView:UpdateTopAreaBtnState()
  if IsStandAloneMode("") then
    self.Community:Hide()
    self.VideoLive:Hide()
    self.Subscribe:Hide()
    self.Match:Hide()
    return
  end
  self.Mail:Show()
  self.Shop:Show()
  self.Buddy:Show()
  self.HomeChestBtn:Show()
  if Show_MiniLobby_ActivityBtn() then
    self.ActivityBtn:Show()
  else
    self.ActivityBtn:Hide()
  end
  self:CheckComeBackShow()
  if isShouQPlatform() then
    self.BuddyNormal:SetTexUV("icon_halltop_qqfriend")
    self.BuddyPushedBG:SetTexUV("icon_halltop_qqfriend")
  else
    self.BuddyNormal:SetTexUV("icon_halltop_friend")
    self.BuddyPushedBG:SetTexUV("icon_halltop_friend")
  end
  local isGiftShow, isShowRedTag = self:IsShowGiftAndRedTag()
  if isGiftShow then
    self.Gift:Show()
    if isShowRedTag then
      self:GetRedTagByBtnName("Gift"):Show()
    end
  end
  local isCommunityShow = self:IsShowCommunity()
  if isCommunityShow then
    self.Community:Show()
  end
  if if_open_facebook_prize() then
    if IsProtectMode() then
      self.FacebookThumbUp:Hide()
    elseif not isCommunityShow then
      self.FacebookThumbUp:Show()
    end
  else
    Log("facebook_thumbup is not open")
  end
  if check_apiid_ver_conditions(ns_version.zhibo_btn) then
    self.VideoLive:Show()
  end
  if self:IsShowSubscribe() then
    self.Subscribe:Show()
  end
  if self:IsShowMatch() then
    self.Match:Show()
  end
  self:UpdateTopAreaBtnPosX()
end

function MiniLobbyExView:UpdateTopAreaBtnPosX()
  local width = 203
  local relativeTo = self.Buddy:GetName()
  local isGiftShow = self.Gift:IsShown()
  if isGiftShow then
    width = width + 66
    relativeTo = self.Gift:GetName()
  end
  self.Line:SetPoint("right", relativeTo, "left", -10, -3)
  width = width + 20
  local count = 0
  relativeTo = self.Line:GetName()
  if self.Community:IsShown() then
    self.Community:SetPoint("right", relativeTo, "left", -10, 2)
  end
  if self.FacebookThumbUp:IsShown() then
    self.Community:SetPoint("right", relativeTo, "left", -10, 2)
  end
  if self.VideoLive:IsShown() then
    count = count + 1
    self.VideoLive:SetPoint("right", relativeTo, "left", count * 56 * -1 - 10, 2)
  end
  if self.Subscribe:IsShown() then
    count = count + 1
    self.Subscribe:SetPoint("right", relativeTo, "left", count * 56 * -1 - 10, 2)
  end
  if self.Match:IsShown() then
    count = count + 1
    self.Match:SetPoint("right", relativeTo, "left", count * 56 * -1 - 10, 2)
  end
  if 0 < count then
    self.Line:Show()
  else
    self.Line:Hide()
  end
end

function MiniLobbyExView:CheckComeBackShow()
  if GetInst("ComeBackSysConfig"):GetCfgByKey("comeback_status") then
    self.ComeBackBtn:Show()
    if IsOverseasVer() or isAbroadEvn() then
      self:GetChild("NameBkg", self.ComeBackBtn):Hide()
      self:GetChild("Name", self.ComeBackBtn):Hide()
    end
    if GetInst("ComeBackSysConfig"):GetCfgByKey("comeback_active") then
      GetInst("UIManager"):Open("ComeBackFrame")
      GetInst("ComeBackSysConfig"):SetCfgByKey("comeback_active", false)
    end
  end
end

function MiniLobbyExView:InitRoleView()
  self.roleView:setCameraWidthFov(30)
  self.roleView:setCameraLookAt(0, 220, -1200, 0, 128, 0)
  self.roleView:setActorPosition(5, 35, -250)
end

function MiniLobbyExView:GetRoleView()
  return self.roleView
end

function MiniLobbyExView:GetNoticeText()
  return self.NoticeText
end

function MiniLobbyExView:SetNoticeText(text)
  self.NoticeBg:Show()
  self.NoticeBg:SetBlendAlpha(1)
  self.NoticeText:resizeRect(self.NoticeText:GetTextExtentWidth(text), 26)
  self.NoticeText:SetText(text, 77, 132, 131)
  self.NoticeText:ScrollFirst()
  self.NoticeText:SetDispPosX(-750)
  self.NoticeText:SetWidth(540)
end

function MiniLobbyExView:UpdateNoticeBoardAlpha(alpha)
  alpha = self.NoticeBg:GetBlendAlpha() - alpha
  if alpha < 0 then
    alpha = 0
    self.NoticeBg:Hide()
    return false
  end
  self.NoticeBg:SetBlendAlpha(alpha)
  return true
end

function MiniLobbyExView:SetRoleInfo()
  HeadCtrl:LoadAvatarBody()
  HeadCtrl:MiniwMainHead()
  local uin = GetMyUin()
  local nickname = ReplaceFilterString(AccountManager:getNickName())
  local roleInfo = self.RoleInfo
  roleInfo.Uin:SetText(GetS(359) .. " " .. uin)
  roleInfo.Name:SetText(AccountManager:getBlueVipIconStr(uin) .. nickname, 45, 98, 98)
  Set7k7kVipIconBeforName(roleInfo.Name, nickname, 45, 98, 98)
end

function MiniLobbyExView:GetRoleInfoUI()
  return self.RoleInfo
end

function MiniLobbyExView:SetMiniMoneyInfo(showType, isPlay)
  if self.MiniLobbyEx:IsShown() then
    local showType = showType or ""
    local isShowMiniBean = string.find(showType, "MiniBean") or true
    local isShowMiniCoin = string.find(showType, "MiniCoin") or true
    local mini_bean, mini_coin = 0, 0
    local old_bean = tonumber(self.MiniBeanNum:GetText()) or 0
    local old_coin = tonumber(self.MiniCoinNum:GetText()) or 0
    if not IsStandAloneMode("") then
      mini_bean = AccountManager:getAccountData():getMiniBean()
      mini_coin = AccountManager:getAccountData():getMiniCoin()
    end
    if isShowMiniBean then
      self.MiniBeanNum:SetText(mini_bean)
      if isPlay and 0 < old_bean and old_bean < mini_bean and self.MiniBeanUvA then
        self.MiniBeanUvA:SetUVAnimation(60, false)
      end
    end
    if isShowMiniCoin then
      self.MiniCoinNum:SetText(mini_coin)
      if isPlay and 0 < old_coin and old_coin < mini_coin and self.MiniCoinUvA then
        self.MiniCoinUvA:SetUVAnimation(60, false)
      end
    end
  end
end

function MiniLobbyExView:GetMiniMoneyInfoUI()
  return self.MiniBean, self.MiniCoin
end

function MiniLobbyExView:GetRedTagByBtnName(btnName)
  print("\233\166\150\233\161\181\229\164\180\229\131\143\231\186\162\231\130\185-\232\142\183\229\143\150 btnName=", btnName)
  if self.RedTagUI and self.RedTagUI[btnName] then
    return self.RedTagUI[btnName]
  end
  return nil
end

function MiniLobbyExView:GetBtnByBtnName(btnName)
  if self.AllBtnGroup and self.AllBtnGroup[btnName] then
    return self.AllBtnGroup[btnName]
  end
  return nil
end

function MiniLobbyExView:Set4399LoginBtnShown(isShow)
  if isShow then
    self.Login4399Btn:Show()
  else
    self.Login4399Btn:Hide()
  end
end

function MiniLobbyExView:GetLocalMapFinger()
  return self.LocalMapFinger
end

function MiniLobbyExView:HideGuidePanel()
  self.Guide:Hide()
  self.NewGuide:Hide()
  self.LocalMapBtn:SetFrameLevel(1000)
  self.MiniWorksBtn:SetFrameLevel(1000)
  self.ResourceShopBtn:SetFrameLevel(1000)
  self.MultiplayerBtn:SetFrameLevel(1000)
  self.HomeChestBtn:SetFrameLevel(1000)
end

function MiniLobbyExView:ShowNewGuidePanel()
  self.NewGuide:Show()
  self.MultiplayerBtn:SetFrameLevel(2200)
  standReportEvent("3901", "NEWPLAYER_GUIDE_TAP", "Tap", "view")
end

function MiniLobbyExView:UpdateGameGuideUI()
  local name = ""
  local squarename = self.GuideContentSquare:GetName()
  name = self.MultiplayerBtn:GetName()
  self.Finger:Show()
  self.GuideContent:Hide()
  self.MultiplayerBtn:SetFrameLevel(2200)
  threadpool:work(UpdateFinger, self.Finger, GameUIGuideStep)
end

function MiniLobbyExView:SetBirthSelectShow(isShow)
  if isShow then
    self.BirthSelect:Show()
  else
    self.BirthSelect:Hide()
  end
end

function MiniLobbyExView:InitBirthSelectUI()
  local name1 = "MiniLobbyExBirthSelectMonthListM"
  local name2 = "MiniLobbyExBirthSelectYearListY"
  local base = -11
  local months_btn = self.define.monthsDef
  for i = 1, 12 do
    getglobal(name1 .. i):SetPoint("bottom", "MiniLobbyExBirthSelectMonthListPlane", "bottom", 0, base - 51 * (i - 1))
    getglobal(name1 .. i .. "Num"):SetText(months_btn[i])
  end
  self:GetChild("Title2", self.BirthSelect):SetText(GetS(4845))
  local base_year = os.date("%Y") - 38
  for i = 1, 40 do
    getglobal(name2 .. i):SetPoint("bottom", "MiniLobbyExBirthSelectYearListPlane", "bottom", 0, base - 51 * (i - 1))
    if i == 1 then
      getglobal(name2 .. i .. "Num"):SetText(GetS(4862) .. tostring(base_year))
    else
      getglobal(name2 .. i .. "Num"):SetText(tostring(base_year + i - 2))
    end
  end
end

function MiniLobbyExView:GetSelectBirth()
  local index = 0
  local month_number = self.define.monthsDef
  local user_birth = {year = 0, month = 0}
  local user_month = self:GetChild("MonthTitleName", self.BirthSelect):GetText()
  local user_year = self:GetChild("YearTitleName", self.BirthSelect):GetText()
  if user_year == GetS(4843) or user_month == GetS(4844) then
    local duration = 0.5
    local interval = 0.25
    if not AnimMgr.playing or next(AnimMgr.playing) == nil then
      AnimMgr:playBlink("MiniLobbyExBirthSelectYearTitle", duration, interval)
      AnimMgr:playBlink("MiniLobbyExBirthSelectMonthTitle", duration, interval)
    end
    return
  else
    for i = 1, 12 do
      if month_number[i] == user_month then
        index = i
        break
      end
    end
    local u_year = tonumber(user_year)
    if u_year == nil then
      user_birth.year = tonumber(os.date("%Y") - 39)
    else
      user_birth.year = u_year
    end
    user_birth.month = tonumber(index)
    return user_birth
  end
end

function MiniLobbyExView:MonthSelectUpdateUI(name, parentName)
  local name = this:GetName()
  if name == "MiniLobbyExBirthSelectMonthTitle" then
    getglobal("MiniLobbyExBirthSelectMonthList"):setCurOffsetY(-151)
    getglobal("MiniLobbyExBirthSelectMonthBar"):SetValue(151)
  elseif name == "MiniLobbyExBirthSelectYearTitle" then
    getglobal("MiniLobbyExBirthSelectYearList"):setCurOffsetY(-865)
    getglobal("MiniLobbyExBirthSelectYearBar"):SetValue(865)
  end
  if getglobal(name .. "Down"):IsShown() then
    getglobal(name .. "Down"):Hide()
    getglobal(name .. "Up"):Show()
    getglobal(parentName .. "List"):Show()
    getglobal(parentName .. "ListBkg"):Show()
    getglobal(parentName .. "Bar"):Show()
  else
    getglobal(name .. "Up"):Hide()
    getglobal(name .. "Down"):Show()
    getglobal(parentName .. "List"):Hide()
    getglobal(parentName .. "ListBkg"):Hide()
    getglobal(parentName .. "Bar"):Hide()
  end
end

function MiniLobbyExView:UpdateMonthBar()
  local sliderFrame = getglobal("MiniLobbyExBirthSelectMonthList")
  local bar = getglobal("MiniLobbyExBirthSelectMonthBar")
  local offsetY = sliderFrame:getCurOffsetY()
  bar:SetValue(-offsetY)
end

function MiniLobbyExView:UpdateMonthSliderFrame(value)
  local bar = getglobal("MiniLobbyExBirthSelectMonthBar")
  if 299 <= value then
    value = 303
    bar:SetValue(value)
  elseif value <= 4 then
    value = 0
    bar:SetValue(value)
  end
  getglobal("MiniLobbyExBirthSelectMonthList"):setCurOffsetY(-value)
end

function MiniLobbyExView:UpdateYearBar()
  local sliderFrame = getglobal("MiniLobbyExBirthSelectYearList")
  local bar = getglobal("MiniLobbyExBirthSelectYearBar")
  local offsetY = sliderFrame:getCurOffsetY()
  bar:SetValue(-offsetY)
end

function MiniLobbyExView:UpdateYearSliderFrame(value)
  local bar = getglobal("MiniLobbyExBirthSelectYearBar")
  if 1729 <= value then
    value = 1731
    bar:SetValue(value)
  elseif value <= 4 then
    value = 0
    bar:SetValue(value)
  end
  getglobal("MiniLobbyExBirthSelectYearList"):setCurOffsetY(-value)
end

function MiniLobbyExView:ChangeSelectMonthOrYear(name, parentName)
  local time = getglobal(name .. "Num"):GetText()
  if parentName == "MiniLobbyExBirthSelectMonthList" then
    getglobal("MiniLobbyExBirthSelectMonthTitleName"):SetText(time)
    getglobal(parentName):Hide()
    getglobal(parentName .. "Bkg"):Hide()
    getglobal("MiniLobbyExBirthSelectMonthBar"):Hide()
    getglobal("MiniLobbyExBirthSelectMonthTitleDown"):Show()
    getglobal("MiniLobbyExBirthSelectMonthTitleUp"):Hide()
  else
    getglobal("MiniLobbyExBirthSelectYearTitleName"):SetText(time)
    getglobal(parentName):Hide()
    getglobal("MiniLobbyExBirthSelectYearBar"):Hide()
    getglobal(parentName .. "Bkg"):Hide()
    getglobal("MiniLobbyExBirthSelectYearTitleDown"):Show()
    getglobal("MiniLobbyExBirthSelectYearTitleUp"):Hide()
  end
end
