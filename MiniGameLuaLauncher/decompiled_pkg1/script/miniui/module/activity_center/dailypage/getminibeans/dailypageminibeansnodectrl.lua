local dailyPageMiniBeansNodeCtrl = Class("dailyPageMiniBeansNodeCtrl", ClassList.activityMainPageNodeCtrl)
local instance

function dailyPageMiniBeansNodeCtrl:GetInst()
  if instance == nil then
    instance = ClassList.dailyPageMiniBeansNodeCtrl.instance()
  end
  return instance
end

function dailyPageMiniBeansNodeCtrl:CreateObj()
  local dailyObject = UIPackage:createObject("activity_center_daily", "contentGetBeans")
  dailyObject:setName("contentGetBeans")
  local viewClass = ClassList.dailyPageMiniBeansNodeView:GetInst()
  local modelClass = ClassList.dailyPageMiniBeansNodeModel:GetInst()
  return dailyObject, viewClass, modelClass
end

function dailyPageMiniBeansNodeCtrl:AddClickEvent()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  MiniUIEventDispatcher:addEventListener(self.view.widgets.HelpBtn, UIEventType_Click, cc.handler(self, self.HelpBtn_OnClick))
  MiniUIEventDispatcher:addEventListener(self.view.widgets.GetBtn, UIEventType_Click, cc.handler(self, self.GetBtn_OnClick))
  MiniUIEventDispatcher:addEventListener(self.view.widgets.BtnShare, UIEventType_Click, cc.handler(self, self.BtnShare_OnClick))
  MiniUIEventDispatcher:addEventListener(self.view.widgets.BtnAd, UIEventType_Click, cc.handler(self, self.BtnAd_OnClick))
  MiniUIEventDispatcher:addEventListener(self.view.widgets.BtnBox1, UIEventType_Click, cc.handler(self, self.BtnBox1_OnClick))
  MiniUIEventDispatcher:addEventListener(self.view.widgets.BtnBox2, UIEventType_Click, cc.handler(self, self.BtnBox2_OnClick))
  MiniUIEventDispatcher:addEventListener(self.view.widgets.BtnBox3, UIEventType_Click, cc.handler(self, self.BtnBox3_OnClick))
  MiniUIEventDispatcher:addEventListener(self.view.widgets.BtnBox4, UIEventType_Click, cc.handler(self, self.BtnBox4_OnClick))
end

function dailyPageMiniBeansNodeCtrl:Refresh()
  self:UpdateReward(0, self.define)
  self:RefreshBanner()
  self:RefreshBoxText()
  self:ReqOpenGetMiniBeanReward()
  self.view.widgets.TimeDesc:setText(GenerateUBBStr(GetS(71002)))
  self.view.widgets.FirstShareTipIcon:setURL("items/minibean.png")
  self.view.widgets.GetBtn:getChild("icon"):setURL("items/minibean_big.png")
end

function dailyPageMiniBeansNodeCtrl:RefreshBanner()
  local ind = 1
  local activityPicList = {}
  while true do
    local picKey = "picture" .. ind
    if not ns_shop_config2.share_cfg[picKey] then
      break
    end
    local filekey = ns_advert.func.trimUrlFile(ns_shop_config2.share_cfg[picKey])
    activityPicList[filekey] = ns_shop_config2.share_cfg[picKey]
    ind = ind + 1
  end
  activityPicList[ns_advert.func.trimUrlFile(ns_shop_config2.share_cfg.Title_picture)] = ns_shop_config2.share_cfg.Title_picture
  local loadingCache = getkv("ActivityBannerCache") or {}
  if loadingCache then
    for key, value in pairs(loadingCache) do
      local isExist = -1
      local keyPath = g_download_root .. "activityPic_" .. key
      if activityPicList[key] then
        if gFunc_isStdioFileExist(keyPath) then
          loadingCache[key] = true
        else
          loadingCache[key] = false
        end
      else
        if gFunc_isStdioFileExist(keyPath) then
          gFunc_deleteStdioFile(keyPath)
        end
        loadingCache[key] = false
      end
    end
  end
  for key, value in pairs(activityPicList) do
    local keyPath = g_download_root .. "activityPic_" .. key
    
    local function downloadFinish()
      if gFunc_isStdioFileExist(keyPath) then
        local loadingCache2 = getkv("ActivityBannerCache") or {}
        loadingCache2[key] = true
        setkv("ActivityBannerCache", loadingCache2)
      end
    end
    
    if not gFunc_isStdioFileExist(keyPath) then
      ns_http.func.downloadPng(value, keyPath, nil, nil, downloadFinish)
    else
      local loadingCache2 = getkv("ActivityBannerCache") or {}
      loadingCache2[key] = true
      setkv("ActivityBannerCache", loadingCache2)
    end
  end
  local picCache = getkv("ActivityBannerCache") or {}
  local titlePic = "ui/mobile/texture0/bigtex/shengli1.png"
  print("ns_shop_config2.share_cfg.Title_picture is ", ns_shop_config2.share_cfg.Title_picture)
  if picCache[ns_advert.func.trimUrlFile(ns_shop_config2.share_cfg.Title_picture)] then
    local keyPath = g_download_root .. "activityPic_" .. ns_advert.func.trimUrlFile(ns_shop_config2.share_cfg.Title_picture)
    if gFunc_isStdioFileExist(keyPath) then
      titlePic = keyPath
    end
  end
  print("titlePic is", titlePic)
  self.view.widgets.Pic:setURL(titlePic)
end

function dailyPageMiniBeansNodeCtrl:RefreshBoxText()
  if ns_shop_config2 and ns_shop_config2.share_cfg then
    for i = 1, 4 do
      local tips = self.view.widgets["BarTips" .. i]
      local keyname = "sum" .. i .. "_string"
      if ns_shop_config2.share_cfg[keyname] then
        tips:setText(GetS(ns_shop_config2.share_cfg[keyname]))
      end
    end
    self.view.widgets.BtnBox4TagLabel:setText(GetS(ns_shop_config2.share_cfg.tag_string))
  end
end

function dailyPageMiniBeansNodeCtrl:ReqOpenGetMiniBeanReward()
  local function get_share_win_bean_info_CallBack(ret)
    if type(ret) == "string" then
      ret = safe_string2table(ret)
    end
    if ret and ret.ret and tonumber(ret.ret) == 0 then
      print("get ret data is ", ret)
      self:UpdateReward(0, ret.data)
    elseif ret then
      print("ReqOpenGetMiniBeanReward error ret:", ret.ret)
    end
  end
  
  local reqParam = {
    act = "get_share_win_bean_info",
    timeZone = tonumber(GameZoneCsv:getTimeZone(gFunc_getCountry())),
    servertime = activity_home_help_server_time
  }
  httpServer:SendMsg(reqParam, g_http_root .. "miniw/php_cmd?", httpServer.sendType.normalMsg, get_share_win_bean_info_CallBack)
end

function dailyPageMiniBeansNodeCtrl:UpdateReward(result, data)
  local t_data = self.define
  for key, value in pairs(data) do
    if t_data[key] then
      t_data[key] = value
    end
  end
  print("kekeke dailyPageMiniBeansNodeCtrl:UpdateReward", t_data)
  if not self.view or tolua.isnull(self.view.root) then
    return
  end
  local isPc = GetClientInfo():isPC()
  self.view.widgets.GetBtn:setVisible(isPc)
  self.view.widgets.GetBtDesc:setVisible(isPc)
  self.view.widgets.GetBtNum:setVisible(isPc)
  local toal_days = t_data.total_data
  self.view.widgets.Name:setText(GenerateUBBStr(GetS(71003, toal_days)))
  local dayState = t_data.share_times
  local pcFirstShareStatus = t_data.first_share_status
  self.define.reward = data.reward
  self.view.widgets.GetBtNum:setText(ns_shop_config2.share_cfg.reward.share_first_reward[2])
  self.view.widgets.FirstShareTipNum:setText(ns_shop_config2.share_cfg.reward.share_first_reward[2])
  self.view.widgets.FirstShareTipDesc:setText(GetS(ns_shop_config2.share_cfg.reward.share_firest_word1))
  if result == 0 then
    if toal_days <= 0 then
      self.view.widgets.BarIcon:setWidth(15)
    elseif 7 <= toal_days then
      self.view.widgets.BarIcon:setWidth(475)
    else
      self.view.widgets.BarIcon:setWidth(45 + (toal_days - 1) * 64)
    end
    self.view.widgets.FirstShareTips:setVisible(dayState == 0)
    if pcFirstShareStatus == 0 then
      self.view.widgets.GetBtn:setTouchable(false)
      self.view.widgets.GetBtn:setGrayed(true)
      self.view.widgets.GetBtDesc:setText(GetS(3158))
      self.view.widgets.GetBtDesc:setColor({
        r = 142,
        g = 153,
        b = 155
      })
    elseif pcFirstShareStatus == 1 then
      self.view.widgets.GetBtn:setTouchable(true)
      self.view.widgets.GetBtn:setGrayed(false)
      self.view.widgets.GetBtDesc:setText(GetS(3702))
      self.view.widgets.GetBtDesc:setColor({
        r = 10,
        g = 170,
        b = 26
      })
    elseif pcFirstShareStatus == 2 then
      self.view.widgets.GetBtn:setTouchable(false)
      self.view.widgets.GetBtn:setGrayed(true)
      self.view.widgets.GetBtDesc:setText(GetS(3720))
      self.view.widgets.GetBtDesc:setColor({
        r = 142,
        g = 153,
        b = 155
      })
    end
  else
    ShowGameTips(GetS(761), 3)
    self.view.widgets.GetBtn:setTouchable(true)
    self.view.widgets.GetBtn:setGrayed(false)
    self.view.widgets.GetBtDesc:setText(GetS(3720))
    self.view.widgets.GetBtDesc:setColor({
      r = 142,
      g = 153,
      b = 155
    })
    self.view.widgets.BarIcon:setWidth(15)
  end
  local t_accumulation = ns_shop_config2.share_cfg.reward.accumulation
  for k, v in pairs(t_accumulation) do
    local GiftBtn = self.view.widgets["BtnBox" .. k]
    local Icon = GiftBtn:getChild("icon")
    if v[1] == 7 then
      Icon:setURL("items/icon_box_2.png")
    else
      Icon:setURL("items/icon_box_1.png")
    end
    if not data.reward or data.reward and data.reward[v[1]] and data.reward[v[1]] == 0 then
      GiftBtn:setGrayed(false)
      GiftBtn:setSize(92, 92)
    elseif data.reward and data.reward[v[1]] and data.reward[v[1]] == 1 then
      GiftBtn:setGrayed(false)
      GiftBtn:setSize(100, 100)
    elseif data.reward and data.reward[v[1]] and data.reward[v[1]] == 2 then
      if v[1] == 7 then
        Icon:setURL("items/icon_box_4.png")
      else
        Icon:setURL("items/icon_box_3.png")
      end
      GiftBtn:setGrayed(true)
      GiftBtn:setSize(92, 92)
    else
      GiftBtn:setGrayed(false)
      GiftBtn:setSize(92, 92)
    end
  end
  self:UpdateADBtn(t_data.ad_times, dayState)
end

function dailyPageMiniBeansNodeCtrl:UpdateADBtn(ad_times, dayState)
  print("dailyPageMiniBeansNodeCtrl:UpdateADBtn(ad_times, dayState)", ad_times)
  local configShow = false
  local adMax = 3
  if ns_shop_config2 and ns_shop_config2.share_cfg and ns_shop_config2.share_cfg.reward then
    if ns_shop_config2.share_cfg.reward.ad_apiids then
      local finder_ = "," .. GetClientInfo():getApiId() .. ","
      configShow = string.find("," .. ns_shop_config2.share_cfg.reward.ad_apiids .. ",", finder_)
    end
    if ns_shop_config2.share_cfg.reward and ns_shop_config2.share_cfg.reward.ad_max then
      adMax = ns_shop_config2.share_cfg.reward.ad_max
    end
  end
  print("canshow: before", ns_shop_config2.share_cfg.apiids, configShow)
  if GetClientInfo():isPC() then
    configShow = false
  end
  local t = {adTimes = ad_times}
  print("canshow:", ns_shop_config2.share_cfg.apiids, configShow, t)
  local position_id = 7
  print("IsAdUseNewLogic(position_id)", IsAdUseNewLogic(position_id))
  if configShow then
    self.view.widgets.BtnAd:setVisible(true)
    StatisticsADNew("show", position_id, ad_info)
    standReportEvent("21", "SHAERWINMINIBEAN", "WatchButton1", "view")
    AD_StandReportEventShow("0", position_id)
    if AccountManager.ad_show then
      AccountManager:ad_show(position_id)
    end
    GetInst("AdService"):Ad_Show(position_id)
    if dayState == 0 then
      self.view.widgets.BtnAd:setTitle(GetS(4936))
    else
      self.view.widgets.BtnAd:setTitle(GetS(30122))
    end
    if ad_times >= adMax then
      self.view.widgets.BtnAd:setTouchable(false)
      self.view.widgets.BtnAd:setGrayed(true)
    else
      self.view.widgets.BtnAd:setTouchable(true)
      self.view.widgets.BtnAd:setGrayed(false)
    end
  else
    self.view.widgets.BtnAd:setVisible(false)
  end
end

function dailyPageMiniBeansNodeCtrl:HelpBtn_OnClick()
  GetInst("UIManager"):Open("CommonHelp", {
    textTitle = GetS(71004),
    textContent = GetS(71005, ns_shop_config2.share_cfg.reward.share_first_reward[2])
  })
end

function dailyPageMiniBeansNodeCtrl:GetBtn_OnClick()
  local function RewardGetBtn_CallBack(ret)
    print("RewardGetBtn_CallBack ret", ret)
    
    if type(ret) == "string" then
      ret = safe_string2table(ret)
    end
    if ret and ret.ret == 0 then
      self:UpdateReward(0, ret.data)
      local t_GetItems = {}
      if ret.num and 0 < ret.num and ns_shop_config2 and ns_shop_config2.share_cfg.reward.share_first_reward then
        local t_shareReward = ns_shop_config2.share_cfg.reward.share_first_reward
        if t_shareReward[1] and type(t_shareReward[1]) == "number" then
          table.insert(t_GetItems, {
            id = t_shareReward[1],
            num = ret.num
          })
        end
      end
      SetGameRewardFrameInfo(GetS(3403), t_GetItems, GetS(4891))
    elseif ret then
      print("\229\136\134\228\186\171\232\142\183\229\190\151\232\191\183\228\189\160\232\177\134\230\143\144\231\164\186 error:", ret.ret)
    end
  end
  
  local itemIds = ""
  if ns_shop_config2 and ns_shop_config2.share_cfg.reward.share_first_reward then
    local t_shareReward = ns_shop_config2.share_cfg.reward.share_first_reward
    itemIds = "" .. t_shareReward[1]
  end
  standReportEvent("21", "SHAERWINMINIBEAN", "PCShareReward", "click", {standby1 = itemIds})
  local reqParam = {
    act = "get_first_share_reward",
    timeZone = tonumber(GameZoneCsv:getTimeZone(gFunc_getCountry())),
    servertime = activity_home_help_server_time
  }
  httpServer:SendMsg(reqParam, g_http_root .. "miniw/php_cmd?", httpServer.sendType.normalMsg, RewardGetBtn_CallBack)
end

function dailyPageMiniBeansNodeCtrl:BtnShare_OnClick()
  local isPc = GetClientInfo():isPC() and 1 or 0
  standReportEvent("21", "SHAERWINMINIBEAN", "ShareButton", "click", {standby1 = isPc})
  if not GetInst("UIManager"):CheckUINeedPkg("BeanReward") then
    return
  end
  if SdkManager:isShareEnabled() then
    Log("isShareEnabled")
    if GetClientInfo():isPC() then
      local url = ClientUrl:GetUrlString("HttpShareView", "win-minibean")
      local infoParam = {
        title = GetS(1000268),
        lang = get_game_lang(),
        uin = AccountManager:getUin() or get_default_uin(),
        country = get_game_country_format(),
        servertime = activity_home_help_server_time
      }
      url = url .. "?" .. httpServer:GetParamStrEncode(infoParam)
      http_openBrowserUrl(url)
      local temp_url = g_http_root .. "miniw/php_cmd?act=set_share_win_bean_data&" .. http_getS1() .. "&flag=0" .. "&timeZone=" .. tonumber(GameZoneCsv:getTimeZone(gFunc_getCountry()))
      if activity_home_help_server_time then
        temp_url = temp_url .. "&servertime=" .. activity_home_help_server_time
      end
      local long_url_ = url_addParams(temp_url)
      long_url_ = ns_http_sec.encodeS7Url(long_url_)
      ns_http.func.rpc_string_raw(long_url_, function()
        self:ReqOpenGetMiniBeanReward()
      end)
    else
      standReportEvent("2103", "SHAREBOX_MINIBEAN", "Minibeanshare", "click")
      SetShareScene("RewardBean")
      local para = {}
      para.shareType = MapShareType.MiniBeans
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common",
        "miniui/miniworld/c_miniwork",
        "miniui/miniworld/c_minilobby"
      })
      GetInst("MiniUIManager"):OpenUI("MapAndMiniBeansShare", "miniui/miniworld/share", "MapAndMiniBeansShareAutoGen", para)
    end
  else
    Log("not isShareEnabled")
    local temp_url = g_http_root .. "miniw/php_cmd?act=set_share_win_bean_data&" .. http_getS1() .. "&flag=0" .. "&timeZone=" .. tonumber(GameZoneCsv:getTimeZone(gFunc_getCountry()))
    local long_url_ = url_addParams(temp_url)
    print("before encode:", long_url_)
    long_url_ = ns_http_sec.encodeS7Url(long_url_)
    print("after encode:", long_url_)
    GetClientInfo():clickCopy(long_url_)
    ShowGameTips(GetS(739), 3)
  end
  SetShareScene("RewardBean")
  NewBattlePassEventOnTrigger("share")
  WWW_ma_press_share("share get miniBean")
  if get_game_env() == 11 then
    local para = {}
    para.shareType = MapShareType.MiniBeans
    para.imgPath = "ui/mobile/texture0/bigtex/fx_dtzgn.png"
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common",
      "miniui/miniworld/c_miniwork",
      "miniui/miniworld/c_minilobby"
    })
    GetInst("MiniUIManager"):OpenUI("MapAndMiniBeansShare", "miniui/miniworld/share", "MapAndMiniBeansShareAutoGen", para)
  end
  self:StandbyClickShare()
end

function dailyPageMiniBeansNodeCtrl:BtnAd_OnClick()
  if IsAdUseNewLogic(7) then
    StatisticsADNew("onclick", 7)
  else
    StatisticsAD("onclick", 7)
  end
  AD_StandReportEventShow("0", 7, true)
  isMiniBeanShare = true
  MiniLog("set position id 7", t_ad_data.positionId)
  OnReqWatchADGetMiniBean()
  standReportEvent("21", "SHAERWINMINIBEAN", "WatchButton1", "ad_play")
end

function dailyPageMiniBeansNodeCtrl:BtnBox1_OnClick()
  self:BtnBox_OnClick(1)
end

function dailyPageMiniBeansNodeCtrl:BtnBox2_OnClick()
  self:BtnBox_OnClick(2)
end

function dailyPageMiniBeansNodeCtrl:BtnBox3_OnClick()
  self:BtnBox_OnClick(3)
end

function dailyPageMiniBeansNodeCtrl:BtnBox4_OnClick()
  self:BtnBox_OnClick(4)
end

function dailyPageMiniBeansNodeCtrl:BtnBox_OnClick(giftIndex)
  local giftInfo = ns_shop_config2.share_cfg.reward.accumulation[giftIndex]
  local rewards = self.define.reward
  if giftInfo then
    local itemIds = "" .. giftInfo[2]
    print("get reward is ", rewards)
    if rewards and rewards[giftInfo[1]] and rewards[giftInfo[1]] == 1 then
      print("get reward is rewards[giftInfo[1]]", rewards[giftInfo[1]])
      
      local function TotalRewardGetBtn_CallBack(ret)
        print("GetMiniBeanRewardGiftBtn_OnClick ret", ret)
        if type(ret) == "string" then
          ret = safe_string2table(ret)
        end
        if ret and ret.ret == 0 then
          self:UpdateReward(0, ret.data)
          if ret.data and type(ret.data.reward) == "table" and type(giftInfo[2]) == "number" and type(giftInfo[3]) == "number" then
            SetGameRewardFrameInfo(GetS(3403), {
              {
                id = giftInfo[2],
                num = giftInfo[3]
              }
            }, GetS(4891), function()
              self:StandbyReportReceiveSure(giftIndex)
            end)
          end
        elseif ret then
          print("\229\136\134\228\186\171\232\142\183\229\190\151\232\191\183\228\189\160\232\177\134\230\143\144\231\164\186 error:", ret.ret)
        end
      end
      
      standReportEvent("21", "SHAERWINMINIBEAN", "ActivityButton" .. giftIndex, "click", {standby1 = itemIds, standby2 = 1})
      local reqParam = {
        act = "get_share_win_bean_reward",
        timeZone = tonumber(GameZoneCsv:getTimeZone(gFunc_getCountry())),
        idx = giftInfo[1],
        servertime = activity_home_help_server_time
      }
      httpServer:SendMsg(reqParam, g_http_root .. "miniw/php_cmd?", httpServer.sendType.normalMsg, TotalRewardGetBtn_CallBack)
    else
      local itemId = giftInfo[2]
      local num = giftInfo[3]
      OpenItemInfoFrameNoUse(itemId, num)
      standReportEvent("21", "SHAERWINMINIBEAN", "ActivityButton" .. giftIndex, "click", {standby1 = itemIds, standby2 = 0})
    end
  else
    ShowGameTipsWithoutFilter("no Gift")
  end
  self:StandReportBoxClick(giftIndex)
end

function dailyPageMiniBeansNodeCtrl:StandReportBoxClick(giftIndex)
  local giftInfo = ns_shop_config2.share_cfg.reward.accumulation[giftIndex]
  local rewards = self.define.reward
  if giftInfo then
    if rewards and rewards[giftInfo[1]] and rewards[giftInfo[1]] == 1 then
      self:StandbyReportReceive(giftIndex)
    else
      self:StandbyReportWatch(giftIndex)
    end
  end
end

function dailyPageMiniBeansNodeCtrl:StandbyReportWatch(giftIndex)
  local giftInfo = ns_shop_config2.share_cfg.reward.accumulation[giftIndex]
  local reportInfo = {
    act_id = 2,
    slot = giftIndex,
    standby1 = giftInfo[2],
    standby2 = giftInfo[3]
  }
  standReportEvent("21", "NEW_ACTIVITY_CENTER_DAILY_ACT", "RewardView", "click", reportInfo)
end

function dailyPageMiniBeansNodeCtrl:StandbyReportReceive(giftIndex)
  local giftInfo = ns_shop_config2.share_cfg.reward.accumulation[giftIndex]
  local reportInfo = {
    act_id = 2,
    slot = giftIndex,
    standby1 = giftInfo[2],
    standby2 = giftInfo[3]
  }
  standReportEvent("21", "NEW_ACTIVITY_CENTER_DAILY_ACT", "Reward", "click", reportInfo)
end

function dailyPageMiniBeansNodeCtrl:StandbyReportReceiveSure(giftIndex)
  local giftInfo = ns_shop_config2.share_cfg.reward.accumulation[giftIndex]
  local reportInfo = {
    act_id = 2,
    slot = giftIndex,
    standby1 = giftInfo[2],
    standby2 = giftInfo[3],
    standby3 = 2
  }
  standReportEvent("21", "NEW_ACTIVITY_CENTER_DAILY_ACT", "RewardConfirm", "click", reportInfo)
end

function dailyPageMiniBeansNodeCtrl:StandbyClickShare()
  local modelClass = ClassList.DailyPageNodeModel.GetInst()
  local reportInfo = {
    act_id = 2,
    slot = modelClass:GetPageIndex("GetMiniBeanReward")
  }
  standReportEvent("21", "NEW_ACTIVITY_CENTER_DAILY_ACT", "ShareButton", "click", reportInfo)
end
