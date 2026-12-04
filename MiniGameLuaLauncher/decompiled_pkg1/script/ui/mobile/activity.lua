LoginRewardListMaxNum = 7
ActivityRewardListMaxNum = 30
ShareGetMiniBeanType = 0
_G.HasShareReward = false
t_ActivityTypeBtnList = nil
openYybUrlToGetgift = false
MiniBaoKuID = 1
MaxBaokuNum = 6
ns_activity = {}
ns_activity.func = {
  cleanData = function()
    Log("ns_activity func cleanData in")
    if ns_advert.server_config and ns_advert.server_config.login_reward_ads then
      local pics_ = ns_advert.server_config.login_reward_ads
      if pics_ and 0 < #pics_ then
        for i = 1, #pics_ do
          if ns_advert.func.check_can_show(pics_[i], "pics") == true then
            local pic_url, file_name
            if pics_[i].pic_local then
              pic_url = nil
            elseif pics_[i].pic2 then
              pic_url = pics_[i].pic2
              file_name = g_download_root .. ns_advert.func.trimUrlFile(pics_[i].pic2) .. "_"
            else
              if pics_[i].pic then
                pic_url = g_http_root .. "miniw/ma/" .. pics_[i].pic
                file_name = g_download_root .. pics_[i].pic .. "_"
              else
              end
            end
            if 3 < #file_name then
              local url_ = pics_[i].action_url or ""
              local pic = {
                pic_url = pic_url,
                file_name = file_name,
                check_size = pics_[i].check_size,
                action = pics_[i].action,
                action_url = url_
              }
              ns_activity.content = {}
              ns_activity.content.pic = pic
              ns_activity.content.text = pics_[i].title
              if pics_[i]["title_" .. get_game_lang()] then
                ns_activity.content.text = pics_[i]["title_" .. get_game_lang()]
              end
              return
            end
          end
        end
      end
    end
  end,
  resetMAUI = function()
    Log("ns_activity func resetMAUI in")
    if not ns_activity.content then
      ns_activity.func.cleanData()
    end
    if ns_activity.content then
      local function downloadPng_cb()
        local content = ns_activity.content
        
        if content.pic then
          print("xxxx:content.pic.file_name = ", content.pic.file_name)
          local new_name_ = check_http_image_jpg(content.pic.file_name)
          local pic = getglobal("ActivityFrameLoginRewardBigPic")
          local picFrame = getglobal("ActivityFrameLoginRewardPicFrame")
          local picBtn = getglobal("ActivityFrameLoginRewardPicBtn")
          pic:ReleaseTexture(new_name_)
          pic:SetTexture(new_name_)
          pic:Show()
          picFrame:Show()
          picBtn:Show()
          local pic_y = pic:getRelHeight()
          if pic_y <= 4 then
            print("pic_y <= 4")
            pic:Hide()
            picFrame:Hide()
            picBtn:Hide()
          end
        end
      end
      
      local picinfo = ns_activity.content.pic
      local text = ns_activity.content.text or ""
      getglobal("ActivityFrameLoginRewardTitle"):SetText(text)
      if picinfo and picinfo.pic_url and picinfo.task_id ~= "ok" then
        ns_http.func.downloadPng(picinfo.pic_url, picinfo.file_name, picinfo.check_size, nil, downloadPng_cb)
        ns_activity.content.pic.task_id = "ok"
      end
    end
  end
}

function ActivityFrame_OnLoad()
  ActivityFrame_AddGameEvent()
end

function ActivityFrame_AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.ShareGiftInfo, function(context)
    NewEventBridgeOldEvent(GameEventType.ShareGiftInfo, context)
    arg1 = GameEventType.ShareGiftInfo
    ActivityFrame_OnEvent()
  end)
end

function ActivityFrame_OnEvent()
  if arg1 == "GIE_SHARE_GIFT_INFO" then
    if getglobal("LoadLoopFrame"):IsShown() then
      ShowLoadLoopFrame(false)
    end
    local ge = GameEventQue:getCurEvent()
    local multiple = ge.body.sharegiftinfo.multiple
    if not getglobal("ActivityFrame"):IsShown() then
      ShareGetMiniBeanType = multiple
    elseif getglobal("GetMiniBeanRewardBtn"):IsChecked() then
      local result = ge.body.sharegiftinfo.result
      local dayTimes = ge.body.sharegiftinfo.dayTimes
      local dayGetTimes = ge.body.sharegiftinfo.dayGetTimes
      local weekGetTimes = ge.body.sharegiftinfo.weekGetTimes
      local miniBean = ge.body.sharegiftinfo.miniBean
      local dayGetMax = ge.body.sharegiftinfo.dayGetMax
    end
  end
end

local t_SlidingFrame = {
  "EnchantRandomBox",
  "EnchantTopBox",
  "EnchantBottomBox",
  "AchievementIconInfo",
  "MiniProductBox",
  "CreateBox",
  "NormalProductBox",
  "FurnaceStuffBox",
  "FurnaceFuelBox",
  "WaitRepairBox",
  "RepairStuffBox",
  "RoomRoomBox",
  "CreateRoomArchiveBox",
  "StorageLeftBox",
  "StorageRightBox",
  "ArchiveBox"
}

function SetSlidingFrameState(state)
  for i = 1, #t_SlidingFrame do
    local slidingFrame = getglobal(t_SlidingFrame[i])
    if slidingFrame and slidingFrame.setDealMsg then
      slidingFrame:setDealMsg(state)
    else
      Log("ERROR: can not find " .. t_SlidingFrame[i])
    end
  end
end

function getLuaFlagForShare()
  if ns_shop_config2 and ns_shop_config2.share_cfg then
    return check_apiid_ver_conditions(ns_shop_config2.share_cfg)
  end
  return false
end

function getTimeByString(timestr)
  local _, _, y, m, d, h, min, s = string.find(timestr, "(%d+)-(%d+)-(%d+)%s*(%d+):(%d+):(%d+)")
  return os.time({
    year = y,
    month = m,
    day = d,
    hour = h,
    min = min,
    sec = s
  })
end

function ActivityFrame_OnShow()
  if getglobal("ActivityFrame"):IsReshow() then
    ActivityTypeButtonAligment()
    return
  end
  local btnList = t_ActivityTypeBtnList
  for i = 1, #btnList do
    local btnName = btnList[i].Name .. "Btn"
    local btn = getglobal(btnName)
    local name = getglobal(btnName .. "Name")
    btn:Enable()
    if string.find(btnList[i].Name, "MiniTreasury") then
    else
      name:SetText(GetS(btnList[i].StringId))
    end
  end
  SetArchiveDealMsg(false)
  SetSlidingFrameState(false)
  if getLuaFlagForShare() then
    getglobal("GetMiniBeanReward"):Show()
  else
    repeat
      do
        if true then
          getglobal("GetMiniBeanReward"):Hide()
          do break end -- pseudo-goto
          if ns_advert and ns_advert.server_config and ns_advert.server_config.web and ns_advert.server_config.web.SR_invite_no_apiids then
            repeat
              local finder_ = GetClientInfo():getApiId()
              local ret = string.find("," .. ns_advert.server_config.web.SR_invite_no_apiids .. ",", "," .. finder_ .. ",")
              if ret then
                getglobal("ShareReservation"):Hide()
              end
              else
                getglobal("ShareReservation"):Show()
                local tagBkg = getglobal("ShareReservationBtnTagBkg")
                local tag = getglobal("ShareReservationBtnTag")
                tag:SetText(GetS(893))
                tagBkg:Show()
                tag:Show()
                do break end -- pseudo-goto
                getglobal("ShareReservation"):Hide()
              end
            until true
          end
      end
    until true
  end
  if ns_advert and ns_advert.server_config and ns_advert.server_config.web and ns_advert.server_config.web.friend_recall_no_apiids then
    local finder_ = GetClientInfo():getApiId()
    local ret = string.find("," .. ns_advert.server_config.web.friend_recall_no_apiids .. ",", "," .. finder_ .. ",")
    if ret then
      getglobal("FriendRecall"):Hide()
    else
      getglobal("FriendRecall"):Show()
    end
  else
    getglobal("FriendRecall"):Hide()
  end
  if ns_ma.ext_gift then
    local giftIndex = ns_ma.ext_gift.index
    giftIndex = giftIndex and tostring(giftIndex) or ""
    if 0 < #giftIndex and ns_ma.ext_gift[giftIndex] then
      local starttime = getTimeByString(ns_ma.ext_gift.start_time)
      local endtime = getTimeByString(ns_ma.ext_gift.end_time)
      local closetime = getTimeByString(ns_ma.ext_gift.close_time)
      local nowtime = AccountManager:getSvrTime()
      if closetime > nowtime and starttime <= nowtime and endtime > nowtime then
        getglobal("MiniTreasury1BtnName"):SetText(tostring(ns_ma.ext_gift[giftIndex].title))
        getglobal("MiniTreasury1"):Show()
      else
        getglobal("MiniTreasury1"):Hide()
      end
    else
      getglobal("MiniTreasury1"):Hide()
    end
  else
    getglobal("MiniTreasury1"):Hide()
  end
  for i = 1, MaxBaokuNum do
    local frame_name = "MiniTreasury" .. i
    if ns_ma.baoku and ns_ma.baoku[i] then
      local starttime = getTimeByString(ns_ma.baoku[i].start_time)
      local endtime = getTimeByString(ns_ma.baoku[i].end_time)
      local closetime = getTimeByString(ns_ma.baoku[i].close_time)
      local nowtime = AccountManager:getSvrTime()
      local name = frame_name .. "BtnName"
      if closetime > nowtime and starttime <= nowtime and endtime > nowtime then
        local title = ns_ma.baoku[i].title
        getglobal(name):SetText(title)
        getglobal(frame_name):Show()
      else
        getglobal(frame_name):Hide()
      end
    else
      getglobal(frame_name):Hide()
    end
  end
  if AccountManager:getAccountData():isActivity() then
    if GetClientInfo():getApiId() == 1 or IsMiniCps(GetClientInfo():getApiId()) then
      getglobal("ActivityReward"):Show()
    else
      getglobal("ActivityReward"):Hide()
    end
  else
    getglobal("ActivityReward"):Hide()
  end
  if if_open_sociallyuseful201903_btn() then
    getglobal("SociallyUseful201903"):Show()
    ActivitBtnFunc("SociallyUseful201903")
    press_btn("SociallyUseful201903Btn")
  else
    getglobal("SociallyUseful201903"):Hide()
  end
  if not GetChannelConfig():isActivationCodeRewardEnabled() then
    getglobal("ActivationCodeReward"):Hide()
  end
  LuckSquare_CheckOpen()
  Sign_CheckOpen()
  if ClientCurGame:isInGame() and not getglobal("ActivityFrame"):IsReshow() then
    ClientCurGame:setOperateUI(true)
  end
  WeekendGift_CheckOpen()
  if check_apiid_ver_conditions(ns_version.zhishu201803_btn, false) then
    getglobal("Zhishu201803"):Show()
    local tagBkg = getglobal("Zhishu201803BtnTagBkg")
    local tag = getglobal("Zhishu201803BtnTag")
    tag:SetText(GetS(966))
    tagBkg:Show()
    tag:Show()
    ActivitBtnFunc("Zhishu201803")
  else
    getglobal("Zhishu201803"):Hide()
    if not getglobal("GetMiniBeanRewardBtn"):IsChecked() then
      ActivitBtnFunc(marketActivityMgr:GetDefaultShowActivity())
    end
  end
  ActivityTypeButtonAligment()
end

function ActivityTypeButtonAligment()
  local btnList = t_ActivityTypeBtnList
  local hacActivityNum = 0
  local start_pos = 16
  local cell_height = 100
  for i = 1, #btnList do
    local frame_name = btnList[i].Name
    if getglobal(frame_name):IsShown() then
      print("ActivityFrame_OnShow frame_name2", frame_name)
      getglobal(frame_name):SetPoint("topleft", "RewardTypeBoxPlane", "topleft", 9, start_pos + hacActivityNum * cell_height)
      hacActivityNum = hacActivityNum + 1
    end
  end
  local box_height = 491
  if hacActivityNum < 6 then
    getglobal("RewardTypeBoxPlane"):SetSize(246, box_height)
  else
    local height = (hacActivityNum - 5) * cell_height + box_height + start_pos
    getglobal("RewardTypeBoxPlane"):SetSize(246, height)
  end
end

function LuckSquare_CheckOpen()
  local bShow = false
  if ns_luck_square_config.activity_switch == 1 and ns_luck_square_config.version_min then
    local clientVersion = GetClientInfo():GetClientVersion()
    local ver_min = GetClientInfo():clientVersionFromStr(ns_luck_square_config.version_min)
    if clientVersion >= ver_min then
      bShow = true
    else
      bShow = false
    end
    if bShow and ns_luck_square_config.version_max then
      local ver_max = GetClientInfo():clientVersionFromStr(ns_luck_square_config.version_max)
      if clientVersion <= ver_max then
        bShow = true
      else
        bShow = false
      end
    end
  end
  if HasUIFrame("LuckSquare") then
    if bShow then
      getglobal("LuckSquare"):Show()
    else
      getglobal("LuckSquare"):Hide()
    end
  end
  return bShow
end

function ActivationCodeParseFail(cdkey, errcode)
  if isClickActivationCode then
    standReportEvent("21", "AVTIVITY__CONTENT", "gift_code_active", "failed", {
      standby1 = {cide_id = cdkey},
      fail_msg = errcode
    })
    isClickActivationCode = false
  end
end

function ActivationCodeParseSucc(cdkey, gitId)
  if isClickActivationCode then
    standReportEvent("21", "AVTIVITY__CONTENT", "gift_code_active", "success", {
      standby1 = {cide_id = cdkey},
      gift_id = gitId
    })
    isClickActivationCode = false
  end
end

function WeekendGift_CheckOpen()
  if not ns_ma or not ns_ma.weekend_packagev2 then
    DebugWeekendGiftPrint("WeekendGift_CheckOpen ns_ma.weekend_packagev2 is null")
    if HasUIFrame("WeekendGift") then
      getglobal("WeekendGift"):Hide()
    end
    return false
  end
  if not check_apiid_ver_conditions(ns_ma.weekend_packagev2) then
    if HasUIFrame("WeekendGift") then
      getglobal("WeekendGift"):Hide()
    end
    return false
  end
  if HasUIFrame("WeekendGift") then
    getglobal("WeekendGift"):Show()
  end
  standReportEvent("21", "ACTIVITIES_PAGE", "Weekendgift", "view")
  return true
end

function Sign_CheckOpen()
  local patService = activity_home_patService:GetInst()
  if not patService:getMsgComplete() then
    getglobal("LoginReward"):Hide()
  else
    getglobal("LoginReward"):Show()
  end
end

function ActivityFrame_OnHide()
  if SetArchiveDealMsg then
    SetArchiveDealMsg(true)
    SetSlidingFrameState(true)
    HideAllActivitBtnCheck()
  end
  if ns_ma.ext_gift and ns_ma.ext_gift.refresh and #ns_ma.ext_gift.refresh > 0 then
    GetInst("ShopDataManager"):UpdateSkinPartOwnedFlag(ns_ma.ext_gift.refresh)
  end
  if ClientCurGame:isInGame() and not getglobal("ActivityFrame"):IsRehide() then
    ClientCurGame:setOperateUI(false)
  end
end

local indexToBtnName = {
  [1] = {
    btnName = "LoginRewardBtn",
    btnParentName = "LoginReward"
  },
  [2] = {
    btnName = "GetMiniBeanRewardBtn",
    btnParentName = "GetMiniBeanReward"
  },
  [3] = {
    btnName = "ActivationCodeRewardBtn",
    btnParentName = "ActivationCodeReward"
  }
}
local RecordActivityBtnDict = {
  LoginRewardBtn = {
    comp_id = "SignInActivity"
  },
  GetMiniBeanRewardBtn = {
    comp_id = "ShareMiniBean"
  },
  ActivationCodeRewardBtn = {
    comp_id = "GiftCodeActive"
  },
  LuckSquareBtn = {comp_id = "LuckyBox"},
  WeekendGift = {
    comp_id = "Weekendgift"
  }
}

function ActivitBtnFUI(btnName, needshowload, param)
  if string.find(btnName, "WeekendGift") then
    param = param or {showInActivityFrame = true}
    ReqGetWeekendGiftStatus(needshowload, param)
    standReportEvent("21", "ACTIVITIES_PAGE", "Weekendgift", "click")
  elseif string.find(btnName, "LoginReward") then
    param = param or {showInActivityFrame = true}
    activity_home_patService:TryOpenView(param)
  end
end

function ActivityBtnTemplate_OnClick(secondLable)
  local btnName, frame_name
  if secondLable and indexToBtnName[secondLable] then
    btnName = indexToBtnName[secondLable].btnName
    frame_name = indexToBtnName[secondLable].btnParentName
  else
    btnName = this:GetName()
    frame_name = this:GetParent()
  end
  getglobal("MItemTipsFrame"):Hide()
  if not getglobal(btnName):IsChecked() then
    threadpool:work(function()
      ActivitBtnFunc(frame_name, true)
    end)
    getglobal(btnName .. "Name"):SetTextColor(55, 54, 49)
  end
  local btnList = t_ActivityTypeBtnList
  for i = 1, #btnList do
    local itemBtnName = btnList[i].Name .. "Btn"
    if itemBtnName ~= btnName then
      getglobal(itemBtnName):Enable(false)
      if HasUIFrame(itemBtnName .. "Name") then
        getglobal(itemBtnName .. "Name"):SetTextColor(55, 54, 48)
      end
    end
  end
  if not btnName then
    return
  end
  local recordInfo = RecordActivityBtnDict[btnName]
  if recordInfo then
    print("\229\159\139\231\130\185-\233\128\137\228\184\173\230\180\187\229\138\168\230\140\137\233\146\174 btnName=", btnName, ",recordInfo=", recordInfo)
    standReportEvent("21", "ACTIVITY_CONTENT", recordInfo.comp_id, "click")
  end
end

function ActivitBtnFunc(btnName, needshowload, param)
  HideAllActivitBtnCheck()
  local checked = getglobal(btnName .. "BtnCheckedBG")
  checked:Show()
  getglobal(btnName .. "Btn"):SetChecked(true)
  local td_id_ = 0
  if string.find(btnName, "GetMiniBeanReward") then
    td_id_ = 2
    ReqOpenGetMiniBeanReward(needshowload)
    getglobal("GetMiniBeanRewardBtnRedTag"):Hide()
    AccountManager:setNoviceGuideState("sharelink", true)
    ActivityMainCtrl:CheckRedTag()
  elseif string.find(btnName, "Zhishu201803") then
    td_id_ = 3
    getglobal("ActivityFrameZhishu201803"):Show()
  elseif string.find(btnName, "ActivityReward") then
    td_id_ = 4
    getglobal("ActivityFrameActivityReward"):Show()
  elseif string.find(btnName, "ShareReservation") then
    td_id_ = 5
    getglobal("ActivityFrameShareReservation"):Show()
  elseif string.find(btnName, "FriendRecall") then
    td_id_ = 6
    getglobal("ActivityFrameFriendRecall"):Show()
  elseif string.find(btnName, "ActivationCodeReward") then
    td_id_ = 7
    getglobal("ActivityFrameActivationCode"):Show()
  elseif string.find(btnName, "MiniTreasury") then
    MiniBaoKuID = getglobal(btnName):GetClientID()
    td_id_ = 8 + (MiniBaoKuID - 1)
    getglobal("ActivityFrameTreasury"):Show()
  elseif string.find(btnName, "SociallyUseful201903") then
    LoadDonateInfo()
    getglobal("ActivityFrameSociallyUseful201903"):Show()
  elseif string.find(btnName, "LuckSquare") then
    LuckSquare_RequestInfo(needshowload)
  else
    ActivitBtnFUI(btnName, needshowload, param)
  end
  if 0 < td_id_ then
    ns_td_exposure_click.add(1501, td_id_)
  end
end

function HideAllFGUIActivitBtnCheck(frame)
  if frame.Name == "WeekendGift" then
    GetInst("MiniUIManager"):CloseUI("WeekendGiftAutoGen")
    GetInst("MiniUIManager"):CloseUI("Time_limited_giftAutoGen")
  elseif frame.Name == "LoginReward" then
    GetInst("MiniUIManager"):CloseUI("activity_home_patAutoGen")
  end
end

function HideAllActivitBtnCheck()
  local btnList = t_ActivityTypeBtnList
  print("HideAllActivitBtnCheck", t_ActivityTypeBtnList)
  if not btnList then
    return
  end
  for i = 1, #btnList do
    getglobal(btnList[i].Name .. "Btn"):SetChecked(false)
    local checked = getglobal(btnList[i].Name .. "BtnCheckedBG")
    checked:Hide()
    local frameName = btnList[i].FrameName
    if frameName ~= "" then
      local frame = getglobal(frameName)
      if frame then
        frame:Hide()
      end
    end
    HideAllFGUIActivitBtnCheck(btnList[i])
  end
end

function LoginReward_OnLoad()
  local location = {
    27,
    137,
    238,
    347,
    454,
    559,
    665
  }
  for i = 1, LoginRewardListMaxNum do
    getglobal("LoginReward" .. i):SetPoint("left", "ActivityFrameLoginRewardProcessBar", "left", location[i], -2)
  end
  this:setUpdateTime(0.1)
  LoginReward_AddGameEvent()
end

function LoginReward_AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.SigninChange, function(context)
    NewEventBridgeOldEvent(GameEventType.SigninChange, context)
    arg1 = GameEventType.SigninChange
    LoginReward_OnEvent()
  end)
end

function LoginReward_OnEvent()
  if arg1 == "GE_SIGNIN_CHANGE" then
    ActivityMainCtrl:CheckRedTag()
    if getglobal("ActivityFrameLoginReward"):IsShown() then
      UpdateLoginRewardList()
    end
  end
end

function LoginReward_OnUpdate()
end

function LoginReward_OnShow()
  standReportEvent("21", "AVTIVITY__CONTENT", "login_bonus_page", "view")
  getglobal("ActivityFrameLoginRewardAdTips"):SetText(GetS(3159), 75, 75, 75)
  UpdateLoginRewardList()
end

function ProcessBar_ValueChanged(i)
  local location = {
    0,
    37,
    147,
    248,
    357,
    464,
    569,
    675
  }
  if location[i + 1] then
    getglobal("ActivityFrameLoginRewardProcessBarProcess"):ChangeTexUVWidth(location[i + 1])
    if i == 0 then
      getglobal("ActivityFrameLoginRewardProcessBarProcess"):Hide()
    else
      getglobal("ActivityFrameLoginRewardProcessBarProcess"):Show()
      getglobal("ActivityFrameLoginRewardProcessBarProcess"):SetWidth(location[i + 1])
    end
  end
end

local t_DayStringId = {
  [1] = {
    3146,
    3147,
    3148,
    3149,
    3150,
    3151,
    3152
  },
  [2] = {
    3166,
    3167,
    3168,
    3169,
    3170,
    3171,
    3172
  },
  [3] = {
    796,
    797,
    798,
    799,
    800,
    801,
    802,
    803,
    804,
    805,
    911,
    912,
    913,
    914,
    915,
    916,
    917,
    918,
    919,
    920,
    921,
    922,
    923,
    924,
    925,
    926,
    927,
    928,
    929,
    930
  }
}
local t_DayStringStatistics = {
  [1] = {
    "\231\172\172\228\184\128\229\164\169",
    "\231\172\172\228\186\140\229\164\169",
    "\231\172\172\228\184\137\229\164\169",
    "\231\172\172\229\155\155\229\164\169",
    "\231\172\172\228\186\148\229\164\169",
    "\231\172\172\229\133\173\229\164\169",
    "\231\172\172\228\184\131\229\164\169"
  },
  [2] = {
    "\230\152\159\230\156\159\228\184\128",
    "\230\152\159\230\156\159\228\186\140",
    "\230\152\159\230\156\159\228\184\137",
    "\230\152\159\230\156\159\229\155\155",
    "\230\152\159\230\156\159\228\186\148",
    "\230\152\159\230\156\159\229\133\173",
    "\230\152\159\230\156\159\230\151\165"
  },
  [3] = {
    "\228\184\128\229\164\169",
    "\228\186\140\229\164\169",
    "\228\184\137\229\164\169",
    "\229\155\155\229\164\169",
    "\228\186\148\229\164\169",
    "\229\133\173\229\164\169",
    "\228\184\131\229\164\169",
    "\229\133\171\229\164\169",
    "\228\185\157\229\164\169",
    "\229\141\129\229\164\169",
    "\229\141\129\228\184\128\229\164\169",
    "\229\141\129\228\186\140\229\164\169",
    "\229\141\129\228\184\137\229\164\169",
    "\229\141\129\229\155\155\229\164\169",
    "\229\141\129\228\186\148\229\164\169",
    "\229\141\129\229\133\173\229\164\169",
    "\229\141\129\228\184\131\229\164\169",
    "\229\141\129\229\133\171\229\164\169",
    "\229\141\129\228\185\157\229\164\169",
    "\228\186\140\229\141\129\229\164\169",
    "\228\186\140\229\141\129\228\184\128",
    "\228\186\140\229\141\129\228\186\140",
    "\228\186\140\229\141\129\228\184\137",
    "\228\186\140\229\141\129\229\155\155",
    "\228\186\140\229\141\129\228\186\148",
    "\228\186\140\229\141\129\229\133\173",
    "\228\186\140\229\141\129\228\184\131",
    "\228\186\140\229\141\129\229\133\171",
    "\228\186\140\229\141\129\228\185\157",
    "\228\184\137\229\141\129\229\164\169"
  }
}

function UpdateLoginRewardList()
  if AccountManager.get_time_since_create == nil then
    return
  end
  local signInType = 1
  local firstSevenDayGift = AccountManager:getAccountData():getFirstSeventDayGift()
  local firstSevenDayTimeGift = AccountManager:getAccountData():getFirstSeventDayTimeGift()
  local seventDayGiftFlag = AccountManager:getAccountData():getSevenDayGiftFlag()
  if not AccountManager:isSameWeek(firstSevenDayTimeGift, AccountManager:get_time_since_create()) then
    seventDayGiftFlag = 0
  end
  if 7 <= firstSevenDayGift then
    signInType = 2
    if AccountManager:isSameDay(firstSevenDayTimeGift, AccountManager:get_time_since_create()) and seventDayGiftFlag == 0 then
      signInType = 1
    end
  end
  if getglobal("ActivityFrameLoginReward"):IsShown() then
    if signInType == 1 then
      getglobal("ActivityFrameLoginRewardAdBkg"):Show()
      getglobal("ActivityFrameLoginRewardAdTips"):Show()
    else
      getglobal("ActivityFrameLoginRewardAdBkg"):Hide()
      getglobal("ActivityFrameLoginRewardAdTips"):Hide()
    end
  end
  Log("UpdateLoginRewardList signInType=" .. signInType .. ", firstSevenDayGift=" .. firstSevenDayGift .. ", firstSevenDayTimeGift=" .. firstSevenDayTimeGift)
  if not AccountManager:check_login_reward() then
  end
  local curDay = 0
  local btn_state = 0
  local getBtn = getglobal("ActivityFrameLoginRewardCheckBtn")
  local getBtnNormal = getglobal("ActivityFrameLoginRewardCheckBtnNormal")
  if signInType == 1 then
    curDay = firstSevenDayGift + 1
  elseif signInType == 2 then
    curDay = (math.floor(AccountManager:get_time_since_create() / 86400) + 1) % 7
    if curDay == 0 then
      curDay = 7
    end
  end
  for i = 1, LoginRewardListMaxNum do
    local signInDef = DefMgr:getSignInDef(signInType, i)
    if signInDef then
      local icon_state = 0
      local ui_name = "LoginReward" .. i
      local square = getglobal(ui_name .. "Square")
      local receivedSquare = getglobal(ui_name .. "ReceivedSquare")
      local activeSquare = getglobal(ui_name .. "ActiveSquare")
      local dayText = getglobal(ui_name .. "Day")
      local iconBkg = getglobal(ui_name .. "IconBkg")
      local iconActiveBkg = getglobal(ui_name .. "IconActiveBkg")
      local iconActiveArrow = getglobal(ui_name .. "IconActiveArrow")
      local iconBtn = getglobal(ui_name .. "IconBtn")
      local icon = getglobal(ui_name .. "IconBtnIcon")
      local num = getglobal(ui_name .. "IconBtnNum")
      dayText:SetText(GetS(t_DayStringId[signInType][i]))
      dayText:SetTextColor(55, 54, 49)
      num:SetText(signInDef.RewardNum)
      SetItemIcon(icon, signInDef.RewardID)
      iconBtn:SetClientUserData(0, signInDef.RewardID)
      if curDay == i then
        if AccountManager:check_login_reward() then
          icon_state = 1
          btn_state = i
          getBtn:SetClientUserData(0, signInDef.RewardID)
          getBtn:SetClientUserData(1, signInDef.RewardNum)
          getBtn:SetClientString(signInDef.RewardTips)
          getBtn:Enable()
          getBtnNormal:SetGray(false)
        else
          if AccountManager:isSameDay(firstSevenDayTimeGift, AccountManager:getSvrTime()) then
            if signInType == 1 then
              icon_state = 0
            else
              icon_state = 2
            end
          else
            icon_state = 0
          end
          btn_state = 0
          getBtn:SetClientUserData(0, signInDef.RewardID)
          getBtn:SetClientUserData(1, signInDef.RewardNum)
          getBtn:SetClientString(signInDef.RewardTips)
          getBtnNormal:SetGray(true)
          getBtn:Disable()
        end
      elseif i < curDay then
        icon_state = 2
      else
        icon_state = 0
      end
      if icon_state == 0 then
        square:Show()
        receivedSquare:Hide()
        activeSquare:Hide()
        iconBkg:Show()
        iconActiveBkg:Hide()
        iconActiveArrow:Hide()
        iconBtn:SetPoint("center", iconBkg:GetName(), "center", 0, 0)
        num:SetPoint("bottomright", iconBkg:GetName(), "bottomright", -5, -5)
      elseif icon_state == 1 then
        square:Hide()
        receivedSquare:Hide()
        activeSquare:Show()
        iconBkg:Hide()
        iconActiveBkg:Show()
        iconActiveArrow:Show()
        iconBtn:SetPoint("center", iconActiveBkg:GetName(), "center", 0, 0)
        num:SetPoint("bottomright", iconActiveBkg:GetName(), "bottomright", -5, -5)
      elseif icon_state == 2 then
        square:Hide()
        receivedSquare:Show()
        activeSquare:Hide()
        iconBkg:Show()
        iconActiveBkg:Hide()
        iconActiveArrow:Hide()
        iconBtn:SetPoint("center", iconBkg:GetName(), "center", 0, 0)
        num:SetPoint("bottomright", iconBkg:GetName(), "bottomright", -5, -5)
      end
    end
  end
  if curDay then
    if signInType == 1 then
      curDay = curDay - 1
    elseif not AccountManager:isSameDay(firstSevenDayTimeGift, AccountManager:getSvrTime()) then
      curDay = curDay - 1
    end
    getglobal("ActivityFrameLoginRewardCheckBtnName"):SetText(GetS(3561) .. " " .. tostring(curDay % 7) .. "/7")
    ProcessBar_ValueChanged(curDay % 7)
  end
end

function GetDayStringStatistics()
  return t_DayStringStatistics
end

local t_DayStringStatistics = GetDayStringStatistics()

function LoginRewardBtnGetBtn_OnClick()
  local this = this
  if AccountManager:isFreeze() then
    ShowGameTips(GetS(762), 3)
    return
  end
  if string.find(this:GetName(), "LoginReward") then
    local rewardText = getglobal("ActivityFrameLoginRewardCheckBtnName"):GetText()
    local curDay = string.sub(rewardText, string.len(rewardText) - 2, string.len(rewardText) - 2)
    local newDay = tonumber(curDay) + 1
    standReportEvent("21", "AVTIVITY__CONTENT", "login_bonus_sign", "click", {slot = newDay})
    local itemId = this:GetClientUserData(0)
    local t_loginRewardId = {}
    table.insert(t_loginRewardId, itemId)
    if AccountManager.itemlist_can_add and not AccountManager:itemlist_can_add(t_loginRewardId) and itemId ~= 10000 then
      StashIsFullTips()
      return
    end
    if AccountManager:getAccountData():notifyServerSignReward() ~= 0 then
    else
      local itemNum = this:GetClientUserData(1)
      local itemDesc = this:GetClientString()
      local itemDef = ItemDefCsv:get(itemId)
      if itemDef ~= nil then
        local t_Items = {}
        table.insert(t_Items, {id = itemId, num = itemNum})
        SetGameRewardFrameInfo(GetS(3141), t_Items, itemDesc)
        local signInType = 1
        local firstSevenDayGift = AccountManager:getAccountData():getFirstSeventDayGift()
        local firstSevenDayTimeGift = AccountManager:getAccountData():getFirstSeventDayTimeGift()
        local seventDayGiftFlag = AccountManager:getAccountData():getSevenDayGiftFlag()
        if not AccountManager:isSameWeek(firstSevenDayTimeGift, AccountManager:get_time_since_create()) then
          seventDayGiftFlag = 0
        end
        if 7 <= firstSevenDayGift then
          signInType = 2
          if AccountManager:isSameDay(firstSevenDayTimeGift, AccountManager:getSvrTime()) and seventDayGiftFlag == 0 then
            signInType = 1
          end
        end
        local idx = this:GetParentFrame():GetClientID()
        local content1 = t_DayStringStatistics[signInType][idx]
        local newDay = tonumber(curDay) + 1
        standReportEvent("21", "AVTIVITY__CONTENT", "login_bonus_sign", "success", {
          slot = newDay,
          standby1 = {gift_id = itemId}
        })
        StatisticsTools:gameEvent("LoginSignEvent", "\231\153\187\229\189\149\231\173\190\229\136\176", content1, "\231\173\190\229\136\176\232\142\183\229\190\151", itemDef.Name)
      end
      if getglobal("LoginRewardBtnRedTag"):IsShown() then
        getglobal("LoginRewardBtnRedTag"):Hide()
      end
      ActivityMainCtrl:CheckRedTag()
    end
  elseif not string.find(this:GetName(), "ActivityReward") or AccountManager:getAccountData():notifyServerActivityReward() ~= 0 then
  else
    local itemId = this:GetClientUserData(0)
    local itemNum = this:GetClientUserData(1)
    local itemDesc = this:GetClientString()
    local itemDef = ItemDefCsv:get(itemId)
    if itemDef ~= nil then
      local t_Items = {}
      table.insert(t_Items, {id = itemId, num = itemNum})
      SetGameRewardFrameInfo(GetS(806), t_Items, itemDesc)
    end
    if getglobal("ActivityRewardBtnRedTag"):IsShown() then
      getglobal("ActivityRewardBtnRedTag"):Hide()
    end
    UpdateActivityReward()
    ActivityMainCtrl:CheckRedTag()
  end
end

function LoginRewardBtnIconBtn_OnClick()
  if arg1 < 0.6 then
    return
  end
  local itemId = this:GetClientUserData(0)
  if 0 < itemId then
    SetMTipsInfo(-1, this:GetName(), true, itemId)
  end
end

function LoginRewardBtnIconBtn_OnMouseUp()
  local MItemTipsFrame = getglobal("MItemTipsFrame")
  if MItemTipsFrame:IsShown() and IsLongPressTips then
    MItemTipsFrame:Hide()
  end
end

function LoginRewardBarItemTemplate_OnMouseEnter_PC()
  if getglobal("MItemTipsFrame"):IsShown() then
    return
  end
  local itemId = this:GetClientUserData(0)
  if 0 < itemId then
    SetMTipsInfo(-1, this:GetName(), true, itemId)
  end
end

function LoginRewardBarItemTemplate_OnMouseLeave_PC()
  HideMTipsInfo()
end

function LoginRewardPicBtn_OnClick()
  local content = ns_activity.content
  if content and content.pic and content.pic.action then
    global_jump_ui(content.pic.action, content.pic.action_url, content.pic.string_code)
    ActivityMainFrame:BackBtnOnClick()
  end
end

function ReqGetWeekendGiftStatus(needshowload, param)
  if needshowload then
    ShowLoadLoopFrame(true, "file:activity -- func:ReqGetWeekendGiftStatus")
  end
  
  local function getWeekendStatusCallBack(retstr)
    ShowLoadLoopFrame(false)
    print("ReqGetWeekendGiftStatus", retstr)
    local ret = safe_string2table(retstr)
    print("ReqGetWeekendGiftStatus ret", ret)
    if ret.ret == 0 then
      GetInst("WeekendGiftDataMgr"):OnDataCallback(ret.msg)
    else
      return
    end
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/weekend_package",
      "miniui/miniworld/c_weekend_package"
    })
    GetInst("MiniUIManager"):OpenUI("WeekendGift", "miniui/miniworld/weekend_package", "WeekendGiftAutoGen", param)
  end
  
  if GetInst("WeekendPackagev2DataManager"):CanShow() then
    GetInst("WeekendPackagev2DataManager"):WeekendGiftReqGiftStatusV2(function(ret, isOK)
      if not isOK then
        return
      end
      local activityMainFrame = getglobal("ActivityMainFrame")
      if not activityMainFrame or not activityMainFrame:IsShown() then
        return
      end
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common_universe"
      })
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/activityPopup_weekend"
      })
      GetInst("MiniUIManager"):OpenUI("Time_limited_gift", "miniui/miniworld/activityPopup_weekend", "Time_limited_giftAutoGen")
    end)
  else
    WeekendGiftReqGiftStatus(getWeekendStatusCallBack)
  end
end

function ReqOpenGetMiniBeanReward(needshowload)
  local function get_share_win_bean_info_CallBack(ret)
    if getglobal("GetMiniBeanRewardBtn"):IsChecked() then
      ShowLoadLoopFrame(false)
    end
    if type(ret) == "string" then
      ret = safe_string2table(ret)
    end
    if ret and ret.ret and tonumber(ret.ret) == 0 then
      if getglobal("GetMiniBeanRewardBtn"):IsChecked() then
        g_ASLog("get ret data is ", ret)
        UpdateGetMiniBeanReward(0, ret.data)
      elseif ret.data.first_share_status == 1 then
        getglobal("GetMiniBeanRewardBtnRedTag"):Show()
        _G.HasShareReward = true
      else
        getglobal("GetMiniBeanRewardBtnRedTag"):Hide()
        _G.HasShareReward = false
      end
    elseif ret then
      print("ReqOpenGetMiniBeanReward error ret:", ret.ret)
    end
  end
  
  if needshowload then
    ShowLoadLoopFrame(true, "file:activity -- func:ReqOpenGetMiniBeanReward")
  end
  local reqParam = {
    act = "get_share_win_bean_info",
    timeZone = tonumber(GameZoneCsv:getTimeZone(gFunc_getCountry())),
    servertime = activity_home_help_server_time
  }
  httpServer:SendMsg(reqParam, g_http_root .. "miniw/php_cmd?", httpServer.sendType.normalMsg, get_share_win_bean_info_CallBack)
end

local weekFont, ShareBeanRewards

function UpdateGetMiniBeanReward(result, data)
  local t_data = {
    total_data = 0,
    first_share_status = 0,
    share_times = 0,
    ad_times = 0,
    reward = nil
  }
  for key, value in pairs(data) do
    if t_data[key] then
      t_data[key] = value
    end
  end
  g_ASLog("kekeke UpdateGetMiniBeanReward", t_data)
  g_ASLog("kekeke UpdateGetMiniBeanReward", gDebugTraceback())
  local totalTips = getglobal("ActivityFrameGetMiniBeanRewardName")
  local getBtn = getglobal("ActivityFrameGetMiniBeanRewardGetBtn")
  local getBtnDesc = getglobal("ActivityFrameGetMiniBeanRewardGetBtDesc")
  local getBtnNum = getglobal("ActivityFrameGetMiniBeanRewardGetBtNum")
  local BarIcon = getglobal("ActivityFrameGetMiniBeanRewardBarIcon")
  local FirstShareTipsDesc = getglobal("ActivityFrameGetMiniBeanRewardFirstShareTipsDesc")
  local FirstShareTipsNum = getglobal("ActivityFrameGetMiniBeanRewardFirstShareTipsNum")
  if GetClientInfo():isPC() then
    getBtn:Show()
    getBtnDesc:Show()
    getBtnNum:Show()
  else
    getBtn:Hide()
    getBtnDesc:Hide()
    getBtnNum:Hide()
  end
  local toal_days = t_data.total_data
  totalTips:SetText(GetS(71003, toal_days))
  local dayState = t_data.share_times
  local pcFirstShareStatus = t_data.first_share_status
  SetShareBeanRewards(data.reward)
  getBtnNum:SetText(ns_shop_config2.share_cfg.reward.share_first_reward[2])
  FirstShareTipsNum:SetText(ns_shop_config2.share_cfg.reward.share_first_reward[2])
  FirstShareTipsDesc:SetText(GetS(ns_shop_config2.share_cfg.reward.share_firest_word1))
  if result == 0 then
    local scale = UIFrameMgr:GetScreenScale()
    local width
    if toal_days <= 0 then
      BarIcon:SetWidth(15)
    elseif 7 <= toal_days then
      BarIcon:SetWidth(475)
    else
      BarIcon:SetWidth(45 + (toal_days - 1) * 64)
    end
    if dayState == 0 then
      getglobal("ActivityFrameGetMiniBeanRewardFirstShareTips"):Show()
    else
      getglobal("ActivityFrameGetMiniBeanRewardFirstShareTips"):Hide()
    end
    if pcFirstShareStatus == 0 then
      getBtn:Disable()
      getBtnDesc:SetText(GetS(3158))
      getBtnDesc:SetTextColor(142, 153, 155)
    elseif pcFirstShareStatus == 1 then
      getBtn:Enable()
      getBtnDesc:SetText(GetS(3702))
      getBtnDesc:SetTextColor(10, 170, 26)
    elseif pcFirstShareStatus == 2 then
      getBtn:Disable()
      getBtnDesc:SetText(GetS(3720))
      getBtnDesc:SetTextColor(142, 153, 155)
    end
  else
    ShowGameTips(GetS(761), 3)
    getBtn:Disable()
    getBtnDesc:SetText(GetS(3720))
    getBtnDesc:SetTextColor(142, 153, 155)
    BarIcon:SetWidth(15)
  end
  local t_accumulation = ns_shop_config2.share_cfg.reward.accumulation
  for k, v in pairs(t_accumulation) do
    local GetMiniBeanRewardGiftBtn = getglobal("ActivityFrameGetMiniBeanRewardGiftBtn" .. k)
    local Icon = getglobal("ActivityFrameGetMiniBeanRewardGiftBtn" .. k .. "Icon")
    if not data.reward or data.reward and data.reward[v[1]] and data.reward[v[1]] == 0 then
      GetMiniBeanRewardGiftBtn:SetGray(false)
      GetMiniBeanRewardGiftBtn:SetSize(92, 92)
      if v[1] == 7 then
        Icon:SetTexture("items/icon_box_2.png")
      else
        Icon:SetTexture("items/icon_box_1.png")
      end
    elseif data.reward and data.reward[v[1]] and data.reward[v[1]] == 1 then
      GetMiniBeanRewardGiftBtn:SetGray(false)
      GetMiniBeanRewardGiftBtn:SetSize(100, 100)
      if v[1] == 7 then
        Icon:SetTexture("items/icon_box_2.png")
      else
        Icon:SetTexture("items/icon_box_1.png")
      end
    elseif data.reward and data.reward[v[1]] and data.reward[v[1]] == 2 then
      GetMiniBeanRewardGiftBtn:SetGray(true)
      GetMiniBeanRewardGiftBtn:SetSize(92, 92)
      if v[1] == 7 then
        Icon:SetTexture("items/icon_box_4.png")
      else
        Icon:SetTexture("items/icon_box_3.png")
      end
    else
      GetMiniBeanRewardGiftBtn:SetGray(false)
      GetMiniBeanRewardGiftBtn:SetSize(92, 92)
      if v[1] == 7 then
        Icon:SetTexture("items/icon_box_2.png")
      else
        Icon:SetTexture("items/icon_box_1.png")
      end
    end
  end
  if not getglobal("ActivityFrameGetMiniBeanReward"):IsShown() then
    getglobal("ActivityFrameGetMiniBeanReward"):Show()
    MiniBeanRewardViewStandReportEvent(t_data)
    if getglobal("ActivityFrameLoginReward"):IsShown() then
      getglobal("ActivityFrameGetMiniBeanReward"):Hide()
    end
  end
  UpdateGetMiniBeanRewardADBtn(t_data.ad_times, dayState)
end

function MiniBeanRewardViewStandReportEvent(t_data)
  standReportEvent("21", "SHAERWINMINIBEAN", "-", "view", {
    standby1 = t_data.total_data
  })
  for i = 1, 4 do
    standReportEvent("21", "SHAERWINMINIBEAN", "ActivityButton" .. i, "view")
  end
  local isPc = GetClientInfo():isPC() and 1 or 0
  standReportEvent("21", "SHAERWINMINIBEAN", "ShareButton", "view", {standby1 = isPc})
  if isPc == 1 then
    standReportEvent("21", "SHAERWINMINIBEAN", "PCShareReward", "view")
  end
end

local ActivityFrameGetMiniBeanRewardPic

function GetMiniBeanReward_OnShow()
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
  if not ActivityFrameGetMiniBeanRewardPic then
    ActivityFrameGetMiniBeanRewardPic = getglobal("ActivityFrameGetMiniBeanRewardPic")
  end
  ActivityFrameGetMiniBeanRewardPic:SetTexture(titlePic)
  local uin = AccountManager:getUin()
  local text = ""
  if uin == 1 then
    text = GetS(760)
  else
    text = GetClientInfo():getShareLink() .. "?uin=" .. uin
  end
  UpdateBeanRewardTime()
  if ns_shop_config2 and ns_shop_config2.share_cfg then
    for i = 1, 4 do
      local tips = getglobal("ActivityFrameGetMiniBeanRewardDayTips" .. i)
      local keyname = "sum" .. i .. "_string"
      if ns_shop_config2.share_cfg[keyname] then
        tips:SetText(GetS(ns_shop_config2.share_cfg[keyname]))
      end
    end
    getglobal("ActivityFrameGetMiniBeanRewardGiftBtn4TagName"):SetText(GetS(ns_shop_config2.share_cfg.tag_string))
  end
  if get_game_env() ~= 11 then
    getglobal("ActivityFrameGetMiniBeanRewardTestBtn"):Hide()
  end
  getglobal("ActivityFrameGetMiniBeanRewardTestBtn"):Hide()
end

function UpdateGetMiniBeanRewardADBtn(ad_times, dayState)
  print("UpdateGetMiniBeanRewardADBtn(ad_times, dayState)", ad_times)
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
    getglobal("ActivityFrameGetMiniBeanRewardADBtn"):Show()
    StatisticsADNew("show", position_id, ad_info)
    standReportEvent("21", "SHAERWINMINIBEAN", "WatchButton1", "view")
    AD_StandReportEventShow("0", position_id)
    if AccountManager.ad_show then
      AccountManager:ad_show(position_id)
    end
    GetInst("AdService"):Ad_Show(position_id)
    if dayState == 0 then
      getglobal("ActivityFrameGetMiniBeanRewardADBtnName"):SetText(GetS(4936))
    else
      getglobal("ActivityFrameGetMiniBeanRewardADBtnName"):SetText(GetS(30122))
    end
    if ad_times >= adMax then
      getglobal("ActivityFrameGetMiniBeanRewardADBtn"):Disable()
    else
      getglobal("ActivityFrameGetMiniBeanRewardADBtn"):Enable()
    end
  else
    getglobal("ActivityFrameGetMiniBeanRewardADBtn"):Hide()
  end
end

function UpdateBeanRewardTime()
  repeat
    local nTimestamp = getServerNow() % 86400 + 28800
    if nTimestamp / 3600 >= 24 then
      nTimestamp = nTimestamp - 86400
    end
    if 14400 <= nTimestamp then
      nTimestamp = 86400 - (nTimestamp - 14400)
    else
      nTimestamp = 14400 - nTimestamp
    end
    do
      local nShowTime = 1
      local TimeTipText = ""
      if nTimestamp / 3600 >= 1 then
        TimeTipText = "\239\188\136" .. math.floor(nTimestamp / 3600) .. GetS(931) .. "\239\188\137"
      elseif 1 <= nTimestamp / 60 then
        TimeTipText = "\239\188\136" .. math.floor(nTimestamp / 60) .. GetS(932) .. "\239\188\137"
      else
        TimeTipText = "\239\188\1361" .. GetS(932) .. "\239\188\137"
        break -- pseudo-goto
      end
    end
  until true
end

function GetMiniBeanReward_OnHide()
  if getglobal("LoadLoopFrame"):IsShown() then
    ShowLoadLoopFrame(false)
  end
end

function GetMiniBeanRewardGetBtn_OnClick()
  local function RewardGetBtn_CallBack(ret)
    print("RewardGetBtn_CallBack ret", ret)
    
    if type(ret) == "string" then
      ret = safe_string2table(ret)
    end
    if ret and ret.ret == 0 then
      UpdateGetMiniBeanReward(0, ret.data)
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
      _G.HasShareReward = false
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

function GetMiniBeanRewardTestBtn_OnClick()
  local miniUIManager = GetInst("MiniUIManager")
  miniUIManager:OpenUI("activity_help", "miniui/miniworld/daily_check_in", "activity_home_helpAutoGen", {
    helpType = "GetMiniBeanReward"
  })
  print("\231\130\185\229\135\187\228\186\134\230\181\139\232\175\149\230\140\137\233\146\174")
end

function NotifyShareOrWatchAD(shareType)
  local function NotifyShareOrWatchAD_CallBack(ret)
    g_ASLog("NotifyShareOrWatchAD_CallBack ret", ret)
    
    if ret and ret.ret == 0 then
      UpdateGetMiniBeanReward(0, ret.data)
      local t_GetItems = {}
      g_ASLog("ns_shop_config2.share_cfg = ", ns_shop_config2.share_cfg)
      if ret.data and ret.data.first_share_status ~= 1 and ret.share_num and 0 < ret.share_num and ns_shop_config2 and ns_shop_config2.share_cfg.reward.share_first_reward then
        local t_shareReward = ns_shop_config2.share_cfg.reward.share_first_reward
        if t_shareReward[1] and type(t_shareReward[1]) == "number" then
          table.insert(t_GetItems, {
            id = t_shareReward[1],
            num = ret.share_num
          })
        end
      end
      if ret.ad_num and 0 < ret.ad_num and ns_shop_config2 and ns_shop_config2.share_cfg.reward.ad_reward then
        local t_adReward = ns_shop_config2.share_cfg.reward.ad_reward
        if t_adReward[1] and type(t_adReward[1]) == "number" then
          table.insert(t_GetItems, {
            id = t_adReward[1],
            num = ret.ad_num
          })
        end
      end
      SetGameRewardFrameInfo(GetS(3403), t_GetItems, GetS(4891))
      GetInst("MiniUIManager"):CloseUI("MapAndMiniBeansShareAutoGen")
    elseif ret then
      print("\229\136\134\228\186\171\232\142\183\229\190\151\232\191\183\228\189\160\232\177\134\230\143\144\231\164\186 error:", ret.ret)
    end
  end
  
  local itemIds = ""
  if ns_shop_config2 and ns_shop_config2.share_cfg.reward.share_first_reward then
    local t_shareReward = ns_shop_config2.share_cfg.reward.share_first_reward
    if t_shareReward[1] and type(t_shareReward[1]) == "number" then
      if itemIds ~= "" then
        itemIds = itemIds .. ","
      end
      itemIds = itemIds .. t_shareReward[1]
    end
  end
  if ns_shop_config2 and ns_shop_config2.share_cfg.reward.ad_reward then
    local t_adReward = ns_shop_config2.share_cfg.reward.ad_reward
    if t_adReward[1] and type(t_adReward[1]) == "number" then
      if itemIds ~= "" then
        itemIds = itemIds .. ","
      end
      itemIds = itemIds .. t_adReward[1]
    end
  end
  if shareType == 2 then
    standReportEvent("21", "SHAERWINMINIBEAN", "WatchButton2", "ad_complete", {standby1 = itemIds})
  elseif shareType == 1 then
    standReportEvent("21", "SHAERWINMINIBEAN", "MobileShareSuccessful", "-", {standby1 = itemIds})
  end
  local temp_url = g_http_root .. "miniw/php_cmd?act=set_share_win_bean_data&" .. http_getS1(true) .. "&flag=" .. shareType .. "&timeZone=" .. tonumber(GameZoneCsv:getTimeZone(gFunc_getCountry()))
  if activity_home_help_server_time then
    temp_url = temp_url .. "&servertime=" .. activity_home_help_server_time
  end
  ns_http.func.rpc(temp_url, NotifyShareOrWatchAD_CallBack, nil, nil, true)
end

function UpdateGetMiniBeanRewardDay()
  localWeekTimes = num
end

function GetMiniBeanRewardCopyBtn_OnClick()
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
        ReqOpenGetMiniBeanReward(true)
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
end

function GetMiniBeanRewardADBtn_OnClick()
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

function GetMiniBeanRewardHelpBtn_OnClick()
  GetInst("UIManager"):Open("CommonHelp", {
    textTitle = GetS(71004),
    textContent = GetS(71005, ns_shop_config2.share_cfg.reward.share_first_reward[2])
  })
end

function GetMiniBeanRewardGiftBtn_OnClick(giftIndex)
  local giftInfo = ns_shop_config2.share_cfg.reward.accumulation[giftIndex]
  local rewards = GetShareBeanRewards()
  if giftInfo then
    local itemIds = "" .. giftInfo[2]
    g_ASLog("get reward is ", rewards)
    if rewards and rewards[giftInfo[1]] and rewards[giftInfo[1]] == 1 then
      g_ASLog("get reward is rewards[giftInfo[1]]", rewards[giftInfo[1]])
      
      local function TotalRewardGetBtn_CallBack(ret)
        g_ASLog("GetMiniBeanRewardGiftBtn_OnClick ret", ret)
        if type(ret) == "string" then
          ret = safe_string2table(ret)
        end
        if ret and ret.ret == 0 then
          UpdateGetMiniBeanReward(0, ret.data)
          if ret.data and type(ret.data.reward) == "table" and type(giftInfo[2]) == "number" and type(giftInfo[3]) == "number" then
            SetGameRewardFrameInfo(GetS(3403), {
              {
                id = giftInfo[2],
                num = giftInfo[3]
              }
            }, GetS(4891))
          end
        elseif ret then
          g_ASLog("\229\136\134\228\186\171\232\142\183\229\190\151\232\191\183\228\189\160\232\177\134\230\143\144\231\164\186 error:", ret.ret)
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
end

function ActivityFrameActivityReward_OnLoad()
  for i = 1, ActivityRewardListMaxNum do
    local activityReward = getglobal("ActivityReward" .. i)
    activityReward:SetPoint("left", "ActivityRewardBoxPlane", "left", (i - 1) * 188, 0)
  end
  this:setUpdateTime(0.1)
end

function ActivityFrameActivityReward_OnUpdate()
end

function ActivityFrameActivityReward_OnShow()
  getglobal("ActivityFrameActivityRewardTitle"):SetText(GetS(793), 255, 255, 255)
  UpdateActivityReward()
end

function UpdateActivityReward()
  local hasNum = 0
  local activityGiftTime = AccountManager:getAccountData():getActivityGiftTime()
  local activityGift = AccountManager:getAccountData():getActivityGift()
  for i = 1, ActivityRewardListMaxNum do
    local signInDef = DefMgr:getSignInDef(3, i)
    local activityReward = getglobal("ActivityReward" .. i)
    if signInDef ~= nil then
      hasNum = hasNum + 1
      activityReward:Show()
      local dayFont = getglobal(activityReward:GetName() .. "Day")
      local name = getglobal(activityReward:GetName() .. "Name")
      local iconBtn = getglobal(activityReward:GetName() .. "IconBtn")
      local icon = getglobal(activityReward:GetName() .. "IconBtnIcon")
      local iconBkg1 = getglobal(activityReward:GetName() .. "IconBtnIconBkg1")
      local iconBkg2 = getglobal(activityReward:GetName() .. "IconBtnIconBkg2")
      local getBtn = getglobal(activityReward:GetName() .. "GetBtn")
      local getBtnNormal = getglobal(activityReward:GetName() .. "GetBtnNormal")
      local getBtnName = getglobal(activityReward:GetName() .. "GetBtnName")
      local getBtnBkg = getglobal(activityReward:GetName() .. "Bkg")
      dayFont:SetText(GetS(t_DayStringId[3][i]))
      local itemDef = ItemDefCsv:get(signInDef.RewardID)
      if itemDef ~= nil then
        name:SetText(itemDef.Name .. "\195\151" .. signInDef.RewardNum)
      end
      SetItemIcon(icon, signInDef.RewardID)
      iconBtn:SetClientUserData(0, signInDef.RewardID)
      getBtn:SetClientUserData(0, signInDef.RewardID)
      getBtn:SetClientUserData(1, signInDef.RewardNum)
      getBtn:SetClientString(signInDef.RewardTips)
      if i < activityGift then
        iconBkg1:Hide()
        iconBkg2:Hide()
        getBtn:Disable()
        getBtnName:SetTextColor(118, 96, 64)
        getBtnName:SetText(StringDefCsv:get(3411))
        getBtnNormal:SetTextureHuiresXml("ui/mobile/texture2/outgame.xml")
        getBtnNormal:SetTexUV("dljl_ylq01.png")
      elseif AccountManager:isSameDay(activityGiftTime, AccountManager:getSvrTime()) then
        iconBkg1:Show()
        iconBkg2:Hide()
        getBtn:Disable()
        getBtnName:SetText(GetS(3153))
        getBtnName:SetTextColor(118, 96, 64)
        getBtnNormal:SetTextureHuiresXml("ui/mobile/texture2/outgame.xml")
        getBtnNormal:SetTexUV("dljl_ylq01.png")
      elseif i == activityGift then
        iconBkg1:Hide()
        iconBkg2:Show()
        getBtn:Enable()
        getBtnNormal:SetGray(false)
        getBtnName:SetText(GetS(3154))
      else
        iconBkg1:Show()
        iconBkg2:Hide()
        getBtn:Disable()
        getBtnName:SetText(GetS(3153))
        getBtnName:SetTextColor(118, 96, 64)
        getBtnNormal:SetTextureHuiresXml("ui/mobile/texture2/outgame.xml")
        getBtnNormal:SetTexUV("dljl_ylq01.png")
      end
    else
      activityReward:Hide()
    end
  end
  if 4 <= activityGift then
    getglobal("ActivityRewardBoxPlane"):SetPoint("left", "ActivityRewardBox", "left", -534, 0)
    getglobal("ActivityRewardBox"):setCurOffsetX(-534)
  end
end

function ShareReservation_OnLoad()
  local scale = UIFrameMgr:GetScreenScale()
  local apiId = GetClientInfo():getApiId()
  local bindBtnName = getglobal("ActivityFrameShareReservationGotoBindBtnName")
  if apiId == 345 or apiId == 346 then
    bindBtnName:SetText(GetS(3425))
    getglobal("ActivityFrameShareReservationDesc"):SetText(GetS(6332), 98, 65, 48)
  else
    bindBtnName:SetText(GetS(3424))
    getglobal("ActivityFrameShareReservationDesc"):SetText(GetS(866), 98, 65, 48)
  end
end

function ShareReservation_OnShow()
  repeat
    local apiId = GetClientInfo():getApiId()
    if apiId == 45 or apiId == 345 or apiId == 346 or apiId == 999 then
      getglobal("ActivityFrameShareReservationGotoBindBtn"):Show()
    end
    g_invite_ret_code = false
    do break end -- pseudo-goto
    local uin = AccountManager:getUin()
    local text = ""
    if uin == 1 then
      text = GetS(760)
    else
      text = g_http_root .. "oa/appoint.php?uin=" .. uin
    end
    getglobal("ActivityFrameShareReservationLink"):SetText(text)
    if SdkManager:isShareEnabled() then
      getglobal("ActivityFrameShareReservationCopyBtnName"):SetText(GetS(3510))
    end
  until true
end

function ShareReservation_OnHide()
end

function ShareReservationBindBtn_OnClick()
  ActivityMainCtrl:AntiActive()
  LobbyFrameAccountBtn_OnClick()
  AccountSecuritySettingsBtn_OnClick()
end

function ShareReservationEdit_OnEnterPressed()
  ShareReservationCopyBtn_OnClick()
end

g_invite_ret_code = false

function ShareReservationCopyBtn_OnClick()
  Log("call ShareReservationCopyBtn_OnClick")
  repeat
    local apiId = GetClientInfo():getApiId()
    if apiId == 45 or apiId == 345 or apiId == 346 or apiId == 999 then
    else
      ShowGameTips(GetS(6350), 3)
      return
    end
    if g_invite_ret_code then
      cb_invite_ios_user(g_invite_ret_code)
      return
    end
    local text = getglobal("ActivityFrameShareReservationEdit"):GetText()
    local op_uin_ = tonumber(text or 0) or 0
    if op_uin_ < 1000 then
      ShowGameTips(GetS(6351), 3)
    else
      do
        local uin_ = AccountManager:getUin()
        if uin_ == getLongUin(op_uin_) then
          ShowGameTips(GetS(6352), 3)
          return
        end
        MessageBox(5, GetS(6353, op_uin_), function(btn)
          if btn == "left" then
            if uin_ and 1000 <= uin_ then
              local reward_list_url_ = g_http_root .. "miniw/php_cmd?act=invite_ios_user&op_uin=" .. getLongUin(op_uin_) .. "&" .. http_getS1()
              Log(reward_list_url_)
              ns_http.func.rpc_string(reward_list_url_, cb_invite_ios_user, nil, nil, true)
            else
              ShowGameTips(GetS(1073), 3)
            end
          end
        end)
      end
      do break end -- pseudo-goto
      local text = getglobal("ActivityFrameShareReservationLink"):GetText()
      if text == "" or text == nil then
        return
      end
      if SdkManager:isShareEnabled() then
        StartShareUrl(text)
      else
        GetClientInfo():clickCopy(text)
        ShowGameTips(GetS(739), 3)
      end
    end
  until true
end

function cb_invite_ios_user(ret)
  Log("call cb_invite_ios_user")
  Log("ret=" .. ret)
  if ret and 2 < #ret then
    local code_ = tonumber(string.sub(ret, 1, 1)) or -1
    Log("code=[" .. code_ .. "]")
    if not g_invite_ret_code then
      g_invite_ret_code = ret
    end
    if code_ == 0 then
      ShowGameTips(GetS(6354), 3)
      ActivityMainCtrl:RequestWelfareRewardData()
      g_invite_ret_code = "6:has_get"
    elseif code_ == 1 then
      ShowGameTips(GetS(1073), 3)
    elseif code_ == 2 then
      ShowGameTips(GetS(6355), 3)
    elseif code_ == 3 then
      ShowGameTips(GetS(6356), 3)
    elseif code_ == 4 then
      ShowGameTips(GetS(6352), 3)
      g_invite_ret_code = false
    elseif code_ == 5 then
      ShowGameTips(GetS(6358), 3)
      g_invite_ret_code = false
    elseif code_ == 6 then
      ShowGameTips(GetS(6357), 3)
    elseif code_ == 7 then
      ShowGameTips(GetS(6359), 3)
    elseif code_ == 8 then
      ShowGameTips(GetS(6360), 3)
    else
      ShowGameTips(GetS(6359), 3)
    end
    return
  else
    ShowGameTips(GetS(6359), 3)
  end
end

function get_zhishu201803_energy()
  local energy = 0
  if ns_ma.reward_list and ns_ma.reward_list.zhishu201803 and ns_ma.reward_list.zhishu201803.energy then
    energy = ns_ma.reward_list.zhishu201803.energy
    if 100 < energy then
      energy = 100
    end
  end
  return energy
end

function get_zhishu201803_txt()
  local txt = ""
  if ns_ma.reward_list and ns_ma.reward_list.zhishu201803 and ns_ma.reward_list.zhishu201803.txt then
    txt = ns_ma.reward_list.zhishu201803.txt
  end
  return txt
end

function get_zhishu201803_seq()
  local seq_ = 0
  if ns_ma.reward_list and ns_ma.reward_list.zhishu201803 and ns_ma.reward_list.zhishu201803.seq then
    seq_ = ns_ma.reward_list.zhishu201803.seq
  end
  return seq_
end

function test_set_random_energy()
  if ns_ma.reward_list and ns_ma.reward_list.zhishu201803 and ns_ma.reward_list.zhishu201803.energy then
    ns_ma.reward_list.zhishu201803.energy = math.random(0, 200)
  end
end

function NeedRemindZhishu()
  local today_ = os.date("%Y%m%d", os.time())
  local record_day_ = getkv("zhishu_redtag") or ""
  Log("NeedRemindZhishu:" .. today_ .. "/" .. record_day_)
  if today_ == record_day_ then
    return false
  else
    return true
  end
end

function SetHasRemindZhishu()
  local today_ = os.date("%Y%m%d", os.time())
  local record_day_ = getkv("zhishu_redtag") or ""
  Log("SetHasRemindZhishu:" .. today_ .. "/" .. record_day_)
  if today_ == record_day_ then
  else
    setkv("zhishu_redtag", today_)
  end
end

function Zhishu201803Frame_OnShow()
  Log("Zhishu201803Frame_OnShow")
  checkS2tAuth()
  SetHasRemindZhishu()
  getglobal("Zhishu201803BtnRedTag"):Hide()
  local energy = get_zhishu201803_energy()
  getglobal("ActivityFrameZhishu201803ProgressBar"):SetValue(energy / 100)
  getglobal("ActivityFrameZhishu201803ProgressBarCursorTex"):SetPoint("left", "ActivityFrameZhishu201803ProgressBar", "left", 2.31 * energy - 22, 0)
  getglobal("ActivityFrameZhishu201803ProgressBarInfo2"):SetText(energy .. "/100")
  local txt_ = get_zhishu201803_txt()
  if 0 < #txt_ then
    getglobal("ActivityFrameZhishu201803Tree"):Hide()
    getglobal("ActivityFrameZhishu201803BigTree"):Show()
    getglobal("ActivityFrameZhishu201803BigTree"):SetUVAnimation(120, true)
    getglobal("ActivityFrameZhishu201803JoinZhishu"):Hide()
    getglobal("ActivityFrameZhishu201803ZhishuViewMap"):Show()
    if GetClientInfo():getApiId() == 999 or SdkManager:isShareEnabled() and not GetClientInfo():isPC() then
      getglobal("ActivityFrameZhishu201803ZhishuOutShare"):Show()
      getglobal("ActivityFrameZhishu201803ZhishuViewMap"):SetPoint("center", "ActivityFrameZhishu201803", "center", -120, 180)
      getglobal("ActivityFrameZhishu201803ZhishuOutShare"):SetPoint("center", "ActivityFrameZhishu201803", "center", 120, 180)
    else
      getglobal("ActivityFrameZhishu201803ZhishuOutShare"):Hide()
      getglobal("ActivityFrameZhishu201803ZhishuViewMap"):SetPoint("center", "ActivityFrameZhishu201803", "center", 0, 180)
    end
  else
    getglobal("ActivityFrameZhishu201803JoinZhishu"):Show()
    getglobal("ActivityFrameZhishu201803ZhishuViewMap"):Hide()
    getglobal("ActivityFrameZhishu201803ZhishuOutShare"):Hide()
    if 100 <= energy then
      getglobal("ActivityFrameZhishu201803JoinZhishuName"):SetText(GetS(948))
      getglobal("ActivityFrameZhishu201803JoinZhishuTxt"):SetText(GetS(936))
      getglobal("ActivityFrameZhishu201803Tree"):Hide()
      getglobal("ActivityFrameZhishu201803BigTree"):Show()
      getglobal("ActivityFrameZhishu201803BigTree"):SetUVAnimation(120, true)
    else
      getglobal("ActivityFrameZhishu201803JoinZhishuName"):SetText(GetS(938))
      getglobal("ActivityFrameZhishu201803JoinZhishuTxt"):SetText(GetS(947))
      getglobal("ActivityFrameZhishu201803BigTree"):Hide()
      getglobal("ActivityFrameZhishu201803Tree"):Show()
      getglobal("ActivityFrameZhishu201803Tree"):SetUVAnimation(120, true)
    end
  end
end

function Zhishu201803_join_OnClick()
  Log("Zhishu201803_join_OnClick")
  local energy = get_zhishu201803_energy()
  if 100 <= energy then
    local txt_ = get_zhishu201803_txt()
    if 0 < #txt_ then
      ShowGameTips(GetS(1024), 3)
    else
      getglobal("ZhishuInputTextFrame"):Show()
      getglobal("ZhishuInputTextFrameContent"):SetText(GetS(1043), 173, 105, 72)
      local info_ = GetS(3487) .. ": " .. AccountManager:getNickName() .. "        " .. GetS(3070) .. ": " .. AccountManager:getUin()
      getglobal("ZhishuInputTextFrameNameMiniHao"):SetText(info_)
    end
  else
    global_jump_ui(101)
  end
end

function ZhishuInputTextFrameConfirm_OnClick()
  Log("call ZhishuInputTextFrameConfirm_OnClick")
  local txt_ = get_zhishu201803_txt()
  if 0 < #txt_ then
    ShowGameTips(GetS(1024), 3)
  else
    WWW_set_zhishu201803txt()
  end
end

function WWW_set_zhishu201803txt()
  local uin_ = AccountManager:getUin()
  if uin_ and 1000 <= uin_ then
  else
    return
  end
  local nick_ = AccountManager:getNickName()
  local txt_ = getglobal("ZhishuInputTextFrameEdit"):GetText()
  if 0 < #txt_ and 0 < #nick_ then
  else
    ShowGameTips(GetS(1032), 3)
    return
  end
  local zhishujieReward = {
    {id = 20216, num = 1},
    {id = 20035, num = 100},
    {id = 12851, num = 1},
    {id = 12988, num = 1}
  }
  local t_zhifhujieReward = {}
  for i = 1, #zhishujieReward do
    table.insert(t_zhifhujieReward, zhishujieReward[i].id)
  end
  if AccountManager.itemlist_can_add and not AccountManager:itemlist_can_add(t_zhifhujieReward) then
    StashIsFullTips()
    return
  end
  ns_ma.zhishu_txt_record_base64 = ns_http.func.base64_encode(txt_)
  local zhishu_txt_url_ = g_http_root .. "miniw/php_cmd?act=set_user_vars&ext_action=zhishu201803&txt=" .. ns_ma.zhishu_txt_record_base64 .. "&nickname=" .. ns_http.func.base64_encode(nick_) .. "&" .. http_getS1()
  Log(zhishu_txt_url_)
  ns_http.func.rpc(zhishu_txt_url_, cb_WWW_set_zhishu201803txt, nil, nil, true)
end

function cb_WWW_set_zhishu201803txt(ret)
  if ret.ret == 0 then
    ShowGameTips(GetS(1034), 3)
    ns_ma.reward_list.zhishu201803 = ns_ma.reward_list.zhishu201803 or {}
    ns_ma.reward_list.zhishu201803.txt = ns_ma.zhishu_txt_record_base64 or ""
    ns_ma.reward_list.zhishu201803.seq = ret.seq or 0
    Zhishu201803Frame_OnShow()
    if ret.gift then
      SetGameRewardFrameInfo(GetS(3403), ret.gift, "")
    end
  elseif ret.ret == 1 then
    ShowGameTips(GetS(947), 3)
  elseif ret.ret == 2 then
    ShowGameTips(GetS(1024), 3)
    Zhishu201803Frame_OnShow()
  else
    ShowGameTips(GetS(1033) .. (ret.ret or "nil"), 3)
  end
  ZhishuInputTextFrameClose_OnClick()
end

function Zhishu201803_showInfo_OnClick()
  getglobal("CommSlideInfoFrame"):Show()
  getglobal("CommSlideInfoFrameTitle"):SetText(GetS(939))
  
  local function resetPic_(name_)
    local pic_obj_ = getglobal("CommSlideInfoFrameContentBoxPic")
    if pic_obj_ then
      Log("resetPic_=" .. name_)
      pic_obj_:SetTexture(name_)
    end
  end
  
  local apiId = GetClientInfo():getApiId()
  if GetClientInfo():isPC() then
    if apiId == 101 or apiId == 116 then
    else
    end
  elseif apiId == 47 then
  end
end

function CommSlideInfoFrameJumpUrl_OnClick()
  g_openBrowserUrlAuth("http://gongyi.qq.com/succor/detail.htm?id=2437")
  CommSlideInfoFrameClose_OnClick()
end

function CommSlideInfoFrameClose_OnClick()
  getglobal("CommSlideInfoFrame"):Hide()
end

function ZhishuInputTextFrameClose_OnClick()
  getglobal("ZhishuInputTextFrame"):Hide()
end

function Zhishu201803_view_map_OnClick()
  Log("call Zhishu201803_view_map_OnClick")
  ActivityMainCtrl:AntiActive()
  getglobal("MiniWorksFrame"):Show()
  MiniworksGotoLabel(4)
  JumpToTopicByIndex(2)
end

function Zhishu201803_out_share_OnClick()
  local num_ = math.random(0, 100) % 10
  if num_ == 0 then
    StartShareOnScreenshot("zhishu", 0, 3)
    getglobal("ActivityFrameZhishuShare"):Show()
  else
    local file_name_ = g_photo_root .. "zs" .. num_ .. ".png_"
    
    local function downloadPng_cb_()
      Log("call downloadPng_cb_, file=" .. file_name_)
      getglobal("ActivityFrameZhishuShare"):Show()
    end
    
    ns_http.func.downloadPng("http://map1.mini1.cn/zhishu/zs" .. num_ .. ".png", file_name_, nil, "ActivityFrameZhishuSharePic", downloadPng_cb_)
  end
end

function ActivityFrameZhishuShare_OnShow()
  getglobal("ActivityFrameZhishuShareBtn"):Show()
  getglobal("ActivityFrameZhishuShareCloseBtn"):Show()
  local num = get_zhishu201803_seq()
  if 0 < num then
    getglobal("ActivityFrameZhishuShareNum"):SetText(GetS(1037, num))
    getglobal("ActivityFrameZhishuShareTitle"):SetText(GetS(1038))
  else
    getglobal("ActivityFrameZhishuShareNum"):SetText("")
    getglobal("ActivityFrameZhishuShareTitle"):SetText("")
  end
  local offsetX = getglobal("ActivityFrameZhishuShareNum"):GetTextExtentWidth(GetS(1037, num)) / UIFrameMgr:GetScreenScaleY() + 2
  getglobal("ActivityFrameZhishuShareTitle"):SetPoint("Left", "ActivityFrameZhishuShareNum", "Left", offsetX, 0)
end

function ActivityFrameZhishuShareCloseBtn_OnClick()
  getglobal("ActivityFrameZhishuShare"):Hide()
end

function ActivityFrameZhishuShareBtn_OnClick()
  ns_ma.server_task_events.share = 1
  check_ma_share("zhishu201803")
  getglobal("ActivityFrameZhishuShareBtn"):Hide()
  getglobal("ActivityFrameZhishuShareCloseBtn"):Hide()
  StartShareOnScreenshot("zhishu", 0, 3)
end

function FriendRecallEdit_OnEnterPressed()
  FriendRecallCopyBtn_OnClick()
end

g_friendrecall_ret_code = false

function FriendRecallCopyBtn_OnClick()
  Log("call FriendRecallCopyBtn_OnClick")
  if g_friendrecall_ret_code then
    cb_friend_recall_user(g_friendrecall_ret_code)
    return
  end
  local text = getglobal("ActivityFrameFriendRecallEdit"):GetText()
  local op_uin_ = tonumber(text or 0) or 0
  if op_uin_ < 1000 then
    ShowGameTips(GetS(6351), 3)
  else
    local uin_ = AccountManager:getUin()
    if uin_ == getLongUin(op_uin_) then
      ShowGameTips(GetS(6352), 3)
      return
    end
    MessageBox(5, GetS(6353, op_uin_), function(btn)
      if btn == "left" then
        if uin_ and 1000 <= uin_ then
          local reward_list_url_ = g_http_root .. "miniw/php_cmd?act=friend_recall&op_uin=" .. getLongUin(op_uin_) .. "&" .. http_getS1()
          Log(reward_list_url_)
          ns_http.func.rpc_string(reward_list_url_, cb_friend_recall_user, nil, nil, true)
        else
          ShowGameTips(GetS(1073), 3)
        end
      end
    end)
  end
end

function cb_friend_recall_user(ret)
  Log("call cb_friend_recall_user")
  Log("ret=" .. ret)
  if ret and 2 < #ret then
    local code_ = tonumber(string.sub(ret, 1, 1)) or -1
    Log("code=[" .. code_ .. "]")
    if not g_friendrecall_ret_code then
      g_friendrecall_ret_code = ret
    end
    if code_ == 0 then
      ShowGameTips(GetS(6354), 3)
      ActivityMainCtrl:RequestWelfareRewardData()
      g_friendrecall_ret_code = "6:has_get"
    elseif code_ == 1 then
      ShowGameTips(GetS(1073), 3)
    elseif code_ == 2 then
      ShowGameTips(GetS(6361), 3)
    elseif code_ == 3 then
      ShowGameTips(GetS(6362), 3)
    elseif code_ == 4 then
      ShowGameTips(GetS(6352), 3)
      g_friendrecall_ret_code = false
    elseif code_ == 5 then
      ShowGameTips(GetS(6358), 3)
      g_friendrecall_ret_code = false
    elseif code_ == 6 then
      ShowGameTips(GetS(6357), 3)
    elseif code_ == 7 then
      ShowGameTips(GetS(6363), 3)
    else
      ShowGameTips(GetS(6359), 3)
    end
    return
  else
    ShowGameTips(GetS(6359), 3)
  end
end

function FriendRecall_OnLoad()
  local scale = UIFrameMgr:GetScreenScale()
  getglobal("ActivityFrameFriendRecallDesc"):SetText(GetS(942), 98, 65, 48)
end

function FriendRecall_OnShow()
  g_friendrecall_ret_code = false
end

function FriendRecall_OnHide()
end

function ActivationCode_OnShow()
  getglobal("ActivityFrameActivationCodeEdit"):Clear()
  SetCurEditBox("ActivityFrameActivationCodeEdit")
  standReportEvent("21", "AVTIVITY__CONTENT", "gift_code_page", "view")
end

function ActivityFrameActivationCodeEdit_OnEnterPressed()
  ActivationBtn_OnClick()
end

local isClickActivationCode = false

function ActivationBtn_OnClick()
  isClickActivationCode = true
  if AccountManager.is_iteminfo_full and AccountManager:is_iteminfo_full() then
    StashIsFullTips()
    return
  end
  local cdkey = getglobal("ActivityFrameActivationCodeEdit"):GetText()
  if cdkey == "" then
    ShowGameTips(GetS(281), 3)
    return
  end
  CDKeyEditor:parseQRCode(cdkey)
  standReportEvent("21", "AVTIVITY__CONTENT", "gift_code_active", "click", {
    standby1 = {cide_id = cdkey}
  })
end

function ActivationCodeStoreGNBtn_OnClick()
  ActivityMainCtrl:AntiActive()
  local shoptabDta = GetInst("ShopDataManager"):getTabData()
  ShopJumpTabView(shoptabDta.commend)
end

function ActivationCodeStashBtn_OnClick()
  ActivityMainCtrl:AntiActive()
  local shoptabDta = GetInst("ShopDataManager"):getTabData()
  ShopJumpTabView(shoptabDta.warehouse)
end

local t_RewardItems = {}
local GameRewardFrame = {
  m_funcOnFuncBtnClick = nil,
  m_funcOnGetBtnClick = nil,
  RewardDisplay = nil
}

function GameRewardFrame_OnLoad()
  this:setUpdateTime(0.05)
  UITemplateBaseFuncMgr:registerFunc("GameRewardFrameCloseBtn", GameRewardFrameGetBtn_OnClick, "\231\153\187\229\189\149\229\165\150\229\138\177\231\149\140\233\157\162\229\133\179\233\151\173\230\140\137\233\146\174")
end

local GameRewardAngleSpeed = 5
local GameRewardAngle = 0

function GameRewardFrame_OnUpdate()
  GameRewardAngle = GameRewardAngle + GameRewardAngleSpeed
  if 360 < GameRewardAngle then
    GameRewardAngle = GameRewardAngle - 360
  end
  getglobal("GameRewardFrameEffect"):SetAngle(GameRewardAngle)
end

local PropsType

function SetGameRewardPropsType(type)
  PropsType = type
end

local MafBtnExtend = {}

function GameRewardFrameSetMafBtnExtend(extend)
  MafBtnExtend = extend
end

function GameRewardFrameGetMafBtnExtend()
  return MafBtnExtend
end

local MafBtnExtend2 = {}

function GameRewardFrameSetMafBtnExtend2(extend)
  MafBtnExtend2 = extend
end

function GameRewardFrameGetMafBtnExtend2()
  return MafBtnExtend2
end

function GameRewardFrameSetMafBtnExtendTaskId(task_id)
  if MafBtnExtend == nil then
    MafBtnExtend = {}
  end
  MafBtnExtend.task_id = task_id
end

function GameRewardFrameSetMafBtnExtendADTaskId(ADTaskId)
  if MafBtnExtend == nil then
    MafBtnExtend = {}
  end
  MafBtnExtend.ADTaskId = ADTaskId
end

GameRewardShowInfoList = {}

function SetGameRewardFrameInfo(titleText, t_Items, itemDesc, funcOnGetBtnClick)
  local GameRewardFrame = GetGameRewardFrame()
  if 0 < #t_Items then
    ShowMoreRewardExhibition(g_OverseaCusEnum.RewardExhibitionFrom.GAME_REWARD, t_Items, titleText, funcOnGetBtnClick)
    local TS_giftList = GetGiftList() or {}
    if isMiniPreciousExchange then
      isMiniPreciousExchange = false
      local giftId = TS_giftList[exchangeItemIndex] and TS_giftList[exchangeItemIndex].itemId or ""
      local amountChange = TS_giftList[exchangeItemIndex] and TS_giftList[exchangeItemIndex].price or ""
      standReportEvent("21", "AVTIVITY__CONTENT", "mini_precious_exchange", "success", {
        standby1 = {gift_id = giftId, amount_change = amountChange}
      })
    end
  end
end

function UpdateRewardFrame()
  if t_RewardItems[1] then
    local icon = getglobal("GameRewardFrameIcon")
    local iconName = getglobal("GameRewardFrameIconName")
    local getBtn = getglobal("GameRewardFrameGetBtn")
    SetItemIcon(icon, t_RewardItems[1].id)
    UpdateActivityRewardListByItemid(t_RewardItems[1].id)
    local itemDef = ItemDefCsv:get(t_RewardItems[1].id)
    local _, _, modelID = string.find(itemDef.Icon, "%p%a+%d+_(%d+)")
    print("UpdateRewardFrame1", itemDef.Type, itemDef.Icon, modelID)
    if itemDef.Type and tonumber(itemDef.Type) and tonumber(itemDef.Type) == 6 and modelID then
      print("UpdateRewardFrame2")
      threadpool:work(function()
        GetInst("ShopDataManager"):UpdateSkinPartOwnedFlag(tonumber(modelID))
      end)
    end
    print("UpdateRewardFrame3")
    if not t_RewardItems or not t_RewardItems[1] then
      print("error item data -----")
      return
    end
    local c = t_RewardItems[1].color or "#c3D4546"
    if t_RewardItems[1].num ~= nil then
      iconName:SetText(c .. itemDef.Name .. "#n" .. "\195\151" .. t_RewardItems[1].num)
    elseif t_RewardItems[1].count ~= nil then
      iconName:SetText(c .. itemDef.Name .. "#n" .. "\195\151" .. t_RewardItems[1].count)
    else
      iconName:SetText(c .. itemDef.Name)
    end
    if t_RewardItems[1].title ~= nil then
      getglobal("GameRewardFrameTitleName"):SetText(t_RewardItems[1].title)
    end
    if not getglobal("GameRewardFrame"):IsShown() then
      getglobal("GameRewardFrame"):Show()
    end
    getglobal("GameRewardFrameGetBtnEffect1"):SetUVAnimation(100, false)
    GetMusicManager():PlaySound2D("sounds/ui/info/book_seriesunlock.ogg", 1)
    table.remove(t_RewardItems, 1)
  end
end

local isCheckAdFinish = false

function GameRewardFrame_OnShow()
  Log("GameRewardFrame_OnShow_start")
  isCheckAdFinish = false
  threadpool:work(function()
    while true do
      if not getglobal("GameRewardFrame"):IsShown() then
        return
      end
      GameRewardFrameCheckAdShow()
      threadpool:wait(0.5)
    end
  end)
end

function GameRewardFrameCheckAdShow()
  if isCheckAdFinish == true then
    return
  end
  if MafBtnExtend and MafBtnExtend.task_id then
    local task_id = MafBtnExtend.task_id
    print("GameRewardFrame_OnShow taskId " .. task_id)
    local position_id = 0
    if task_id == "showad9" then
      position_id = 9
    elseif task_id == "showad26" and isAbroadEvn() then
      position_id = 26
    elseif task_id == "showad27" then
      position_id = 27
    end
    if IsAdUseNewLogic(position_id) then
      getglobal("GameRewardFrameAgainBtn"):Hide()
      getglobal("GameRewardFrameCount"):SetText("")
      getglobal("GameRewardFrameGetBtn"):SetPoint("bottom", "GameRewardFrameBkg2", "bottom", 0, -25)
      if 0 < position_id then
        print("GameRewardFrame_OnShow position_id " .. position_id)
        local curWatchADType, id = GetInst("AdService"):GetAdTypeByAdId(position_id)
        if curWatchADType then
          local function callback(result, ad_info)
            if result and ad_info and ad_info.finish and ad_info.finish.count ~= ad_info.num_total and ad_info.num_total ~= 0 then
              print(ad_info)
              
              GameRewardFrameSetMafBtnExtend2(MafBtnExtend)
              getglobal("GameRewardFrameCount"):SetText(GetS(30112, ad_info.finish.count, ad_info.num_total))
              getglobal("GameRewardFrameAgainBtn"):Show()
              getglobal("GameRewardFrameGetBtn"):SetPoint("bottom", "GameRewardFrameBkg2", "bottom", -106, -25)
              if isCheckAdFinish == false then
                StatisticsADNew("againshow", position_id, ad_info)
              end
              isCheckAdFinish = true
            end
          end
          
          local ad_info = ad_data_new.GetAdInfoByPosId(position_id)
          if ad_info then
            local result = ad_data_new.canShow(position_id, ad_info) or false
            callback(result, ad_info)
          else
            GetInst("AdService"):IsAdCanShow(position_id, callback)
          end
        end
      end
    else
      local ADTaskId = MafBtnExtend.ADTaskId
      local ad_info
      local curWatchADType27, id27 = t_ad_data.getWatchADIDAndType(27)
      local curWatchADType9, id9 = t_ad_data.getWatchADIDAndType(9)
      print("GameRewardFrame_OnShow_start__taskId=" .. task_id)
      if task_id == "showad27" and t_ad_data.canShow(27) and curWatchADType27 then
        ad_info = AccountManager:ad_position_info(27)
        print("GameRewardFrame_OnShow_task_id ========= 27")
      elseif task_id == "showad9" and t_ad_data.canShow(9) and curWatchADType9 then
        ad_info = AccountManager:ad_position_info(9)
        print("GameRewardFrame_OnShow_task_id ========= 9")
      elseif task_id == "showad26" and isAbroadEvn() and t_ad_data.canShow(26) then
        ad_info = AccountManager:ad_position_info(26)
        print("GameRewardFrame_OnShow_task_id ========= 26")
      end
      print("GameRewardFrame_OnShow_adinfo ========= ", ad_info)
      if ad_info and ad_info.finish.count ~= ad_info.num_total and ad_info.num_total ~= 0 then
        print("GameRewardFrame_OnShow_finish.count ========= " .. ad_info.finish.count .. "num_total====" .. ad_info.num_total)
        GameRewardFrameSetMafBtnExtend2(MafBtnExtend)
        getglobal("GameRewardFrameCount"):SetText(GetS(30112, ad_info.finish.count, ad_info.num_total))
        getglobal("GameRewardFrameAgainBtn"):Show()
        getglobal("GameRewardFrameGetBtn"):SetPoint("bottom", "GameRewardFrameBkg2", "bottom", -106, -25)
        if isCheckAdFinish == false then
          if task_id == "showad27" then
            StatisticsAD("againshow", 27)
          elseif task_id == "showad9" then
            StatisticsAD("againshow", 9)
          elseif task_id == "showad26" then
            StatisticsAD("againshow", 26)
          end
        end
        isCheckAdFinish = true
      else
        getglobal("GameRewardFrameAgainBtn"):Hide()
        getglobal("GameRewardFrameCount"):SetText("")
        getglobal("GameRewardFrameGetBtn"):SetPoint("bottom", "GameRewardFrameBkg2", "bottom", 0, -25)
      end
    end
  elseif GameRewardFrame.m_funcOnFuncBtnClick then
  else
    getglobal("GameRewardFrameFuncBtn"):Hide()
    getglobal("GameRewardFrameAgainBtn"):Hide()
    getglobal("GameRewardFrameCount"):SetText("")
    getglobal("GameRewardFrameGetBtn"):SetPoint("bottom", "GameRewardFrameBkg2", "bottom", 0, -25)
  end
end

function GameRewardFrame_OnHide()
  print("GameRewardFrame_OnHide")
  GameRewardFrameSetMafBtnExtend(nil)
  GameRewardFrameSetMafBtnExtend2(nil)
  getglobal("GameRewardFrameFuncBtn"):Hide()
  getglobal("GameRewardFrameAgainBtn"):Hide()
  getglobal("GameRewardFrameCount"):SetText("")
  getglobal("GameRewardFrameGetBtn"):SetPoint("bottom", "GameRewardFrameBkg2", "bottom", 0, -25)
  threadpool:work(function()
    if GameRewardShowInfoList and next(GameRewardShowInfoList) and not getglobal("GameRewardFrame"):IsShown() then
      local info = GameRewardShowInfoList[1]
      if info.titleText and info.t_Items and next(info.t_Items) then
        SetGameRewardFrameInfo(info.titleText, info.t_Items, info.itemDesc, info.funcOnGetBtnClick, info.funcBtnInfo, info.bUseOverSeasTemp)
      end
      table.remove(GameRewardShowInfoList, 1)
    end
  end)
end

function ShowGameRewardFrame(RewardDisplay)
  getglobal("GameRewardFrame"):Show()
  GameRewardFrame.RewardDisplay = RewardDisplay
end

function GameRewardFrameGetBtn_OnClick()
  if 0 < #t_RewardItems then
    UpdateRewardFrame()
  else
    if IsChestTreeLevelUp then
      IsChestTreeLevelUp = false
    end
    getglobal("GameRewardFrame"):Hide()
    if mailservice.IsOneKeyTakeMail then
      MailFrameMailOneKeyTakeContinue()
    end
    if GameRewardFrame.m_funcOnGetBtnClick then
      GameRewardFrame.m_funcOnGetBtnClick()
    end
  end
  if getglobal("HomeChestFrame"):IsShown() and PropsType ~= nil then
    if PropsType == 0 then
      HomeChestFrameStashBtn_OnClick()
    else
      getglobal("PokedexFrame"):Show()
    end
    PropsType = nil
  end
  local RewardDisplay = GameRewardFrame.RewardDisplay
  if RewardDisplay then
    if RewardDisplay:empty() then
      GameRewardFrame.RewardDisplay = nil
    end
    RewardDisplay:onConfirm()
  end
end

function GameRewardFrameFuncBtn_OnClick()
  if GameRewardFrame.m_funcOnFuncBtnClick then
    GameRewardFrame.m_funcOnFuncBtnClick()
  end
  getglobal("GameRewardFrame"):Hide()
end

function GameRewardFrameAgainBtn_OnClick()
  print("GameRewardFrameAgainBtn_OnClick")
  if MafBtnExtend2 == nil or MafBtnExtend2.task_id == nil then
    return
  end
  local table = MafBtnExtend2
  local task_id = MafBtnExtend2.task_id
  getglobal("GameRewardFrame"):Hide()
  print("GameRewardFrameAgainBtn_OnClick_tabletask_id ========= " .. task_id)
  if task_id == "showad9" then
    print("GameRewardFrameAgainBtn_OnClick_task_id ========= 27")
    MAFBtnGet_OnClick(nil, table)
  elseif task_id == "showad27" then
    print("GameRewardFrameAgainBtn_OnClick_task_id ========= 9")
    MAFBtnGet_OnClick(nil, table)
  elseif task_id == "showad26" and isAbroadEvn() then
    GetInst("UIManager"):GetCtrl("ShopAdvert"):PlayAdBtnClicked(true)
    print("GameRewardFrameAgainBtn_OnClick_task_id ========= 26")
  end
end

function cb_getZhishu201803OthersList(ret)
  Log("call cb_getZhishu201803OthersList, size=" .. #ret)
  local userlist_ = {}
  if ns_ma.reward_list and ns_ma.reward_list.zhishu201803 and ns_ma.reward_list.zhishu201803.txt then
    local user_ = {}
    user_.seq = ns_ma.reward_list.zhishu201803.seq
    user_.uin = AccountManager:getUin()
    user_.nickname = AccountManager:getNickName()
    user_.txt = ns_http.func.base64_decode(ns_ma.reward_list.zhishu201803.txt)
    user_.nickname = ReplaceFilterString(user_.nickname)
    user_.txt = ReplaceFilterString(user_.txt)
    userlist_[#userlist_ + 1] = user_
  end
  for i = 1, #ret do
    Log(i .. " " .. ret[i])
    local t_ = split(ret[i], "|")
    local user_ = {}
    user_.seq = t_[2]
    user_.uin = t_[3]
    user_.nickname = ns_http.func.base64_decode(t_[4])
    user_.txt = ns_http.func.base64_decode(t_[5])
    user_.nickname = ReplaceFilterString(user_.nickname)
    user_.txt = ReplaceFilterString(user_.txt)
    userlist_[#userlist_ + 1] = user_
  end
  InitPlantTree(userlist_)
end

function WWW_getZhishu201803OthersList(num_)
  local uin_ = AccountManager:getUin()
  if uin_ and 1000 <= uin_ then
    local http_req_url = g_http_root .. "miniw/php_cmd?act=get_zhishulist&read=" .. num_ .. "&" .. http_getS1()
    ns_http.func.rpc(http_req_url, cb_getZhishu201803OthersList, nil, nil, true)
  end
end

local exchangeItemNum = 60
local goodsItemNum = 5
local exchangeItemIndex = 0
local TS_giftList = {}
local gExchangeInfo = {}

function TreasuryFrame_OnShow()
  getglobal("ExchangeRecordPanel"):Hide()
  TreasuryFrame_dataSort()
  if isTreasuryCanExchange(MiniBaoKuID) then
    getglobal("MiniTreasury" .. MiniBaoKuID .. "BtnRedTag"):Show()
  else
    getglobal("MiniTreasury" .. MiniBaoKuID .. "BtnRedTag"):Hide()
  end
  UpdateTreasureTitle()
  getglobal("ActivityFrameTreasuryExchangeList"):initData(680, 353, 2, 4)
  standReportEvent("21", "AVTIVITY__CONTENT", "mini_precious_page", "view")
end

function TFBtnTemplate_OnMouseEnter_PC()
  TreasuryFrame_GoodsItemOnClick()
end

function TFBtnTemplate_OnMouseLeave_PC()
  HideMTipsInfo()
end

function TreasuryFrame_GoodsItemOnClick()
  if #TS_giftList <= 0 then
    return
  end
  local id = this:GetParentFrame():GetClientUserData(0)
  if id == 0 then
    id = this:GetClientID()
  end
  local itemId = 11015
  local baoku = ns_ma.baoku[MiniBaoKuID]
  if id == 0 then
    itemId = baoku.coin
  elseif 100000 < id then
    local t_score = ns_ma.baoku[MiniBaoKuID].user_data.trade_score or {}
    local recordlist = t_score.record
    if not recordlist then
      return
    end
    recorddata = recordlist[id - 100000]
    if not recorddata then
      return
    end
    if type(recorddata) == "string" then
      recorddata = decodeRecordData(recorddata)
    end
    itemId = tonumber(recorddata.id)
  elseif id <= #TS_giftList then
    itemId = TS_giftList[id].itemId
  end
  SetMTipsInfo(-1, this:GetName(), true, itemId)
end

function ExchangeBtn_OnClick()
  local TS_giftList = GetGiftList() or {}
  local gExchangeInfo = GetExchangeInfo() or {}
  exchangeItemIndex = this:GetParentFrame():GetClientUserData(0)
  SetExchangeItemIndex(exchangeItemIndex)
  local id = MiniBaoKuID
  if #TS_giftList < exchangeItemIndex then
    return
  end
  local listitemdata = TS_giftList[exchangeItemIndex]
  if not listitemdata.itemId or not gExchangeInfo.useitemid then
    return
  end
  local t_score = ns_ma.baoku[id].user_data.trade_score or {}
  local leftnum, idx = 0, ns_ma.baoku[id].id
  local ownscore = t_score[gExchangeInfo.useitemid].score or 0
  local costnum = listitemdata.price or 1
  if t_score[idx].limit == nil or t_score[idx].limit[exchangeItemIndex] == nil then
    leftnum = listitemdata.limit
  else
    leftnum = listitemdata.limit - t_score[idx].limit[listitemdata.goodId]
  end
  gExchangeInfo.maxexchangenum = math.min(leftnum, math.floor(ownscore / costnum))
  setExchangeInfo(costnum, listitemdata.itemId, listitemdata.num, 1)
  if listitemdata.limit == 1 then
    getglobal("ExchangeConfirmFrame"):Show()
  else
    getglobal("SelectCountFrame"):Show()
  end
  local giftId = TS_giftList[exchangeItemIndex] and TS_giftList[exchangeItemIndex].itemId or ""
  local amountChange = TS_giftList[exchangeItemIndex] and TS_giftList[exchangeItemIndex].price or ""
  standReportEvent("21", "AVTIVITY__CONTENT", "mini_precious_exchange", "click", {
    standby1 = {gift_id = giftId, amount_change = amountChange}
  })
  isMiniPreciousExchange = true
end

function setExchangeInfo(costnum, giftitemid, giftitemnum, selectnum)
  if costnum then
    gExchangeInfo.costnum = costnum
  end
  if giftitemid then
    gExchangeInfo.giftitemid = giftitemid
  end
  if giftitemnum then
    gExchangeInfo.giftitemnum = giftitemnum
  end
  if selectnum then
    gExchangeInfo.selectnum = selectnum
  end
end

function isTreasuryCanExchange(id)
  if not ns_ma.baoku then
    return
  end
  if getglobal("MiniTreasury" .. id):IsShown() == false then
    return false
  end
  if not ns_ma.baoku[id] then
    return
  end
  local baoku = ns_ma.baoku[id]
  local giftIndex = baoku.id
  local coin = baoku.coin
  if giftIndex == "" then
    return
  end
  if baoku.user_data == nil then
    baoku.user_data = {}
  end
  if baoku.user_data[giftIndex] == nil then
    baoku.user_data[giftIndex] = {}
  end
  local t_score = baoku.user_data.trade_score or {}
  local treasuryData = baoku.goods
  if t_score[giftIndex] == nil then
    t_score[giftIndex] = {}
  end
  if t_score[coin] == nil then
    t_score[coin] = {}
    t_score[coin].score = 0
  end
  if t_score then
    for k, v in pairs(treasuryData) do
      if t_score[giftIndex].limit == nil then
        t_score[giftIndex].limit = {}
        t_score[giftIndex].limit[k] = 0
      end
      if t_score[giftIndex].limit[k] == nil then
        t_score[giftIndex].limit[k] = 0
      end
      if v.price <= t_score[coin].score and v.limit > t_score[giftIndex].limit[k] then
        return true
      end
    end
  end
  return false
end

function TreasuryFrame_dataSort()
  if not ns_ma.baoku or not ns_ma.baoku[MiniBaoKuID] then
    return
  end
  if getglobal("MiniTreasury" .. MiniBaoKuID .. "Btn"):IsShown() == false then
    return
  end
  local baoku = ns_ma.baoku[MiniBaoKuID]
  local giftIndex, useitemid = baoku.id, baoku.coin
  if giftIndex == "" then
    return
  end
  if not baoku.user_data then
    baoku.user_data = {}
  end
  local t_score = baoku.user_data.trade_score or {}
  local treasuryData = baoku.goods
  local index, sortList = 1, {}
  if not treasuryData then
    return
  end
  if not t_score[giftIndex] then
    t_score[giftIndex] = {}
  end
  local ownscore = t_score[useitemid] and t_score[useitemid].score or 0
  local idx1, idx2, idx3, idx4, idx5 = 1, 1, 1, 1, 1
  for k, v in pairs(treasuryData) do
    if t_score[giftIndex].limit == nil then
      t_score[giftIndex].limit = {}
      t_score[giftIndex].limit[k] = 0
    elseif t_score[giftIndex].limit[k] == nil then
      t_score[giftIndex].limit[k] = 0
    end
    if not v.goodId then
      v.goodId = k
    end
    if v.limit > t_score[giftIndex].limit[k] then
      if v.focus == 1 then
        if ownscore < v.price then
          table.insert(sortList, idx2, v)
        else
          table.insert(sortList, idx1, v)
          idx1 = idx1 + 1
        end
        idx2 = idx2 + 1
        idx3 = idx3 + 1
      elseif ownscore < v.price then
        table.insert(sortList, idx4, v)
      else
        table.insert(sortList, idx3, v)
        idx3 = idx3 + 1
      end
      idx4 = idx4 + 1
      idx5 = idx5 + 1
    elseif v.focus == 1 then
      table.insert(sortList, idx5, v)
      idx5 = idx5 + 1
    else
      table.insert(sortList, v)
    end
  end
  TS_giftList = sortList
  print("mini==", TS_giftList, t_score)
end

function ActivityFrameTreasuryExchangeList_tableCellAtIndex(tableView, index)
  local cell, uiidx = tableView:dequeueCell(0)
  local idx = index + 1
  if not cell then
    local cell_name = "TreasuryExchangeItem" .. uiidx
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", cell_name, "TreasureItemTemplate", tableView:GetName())
  else
    cell:Show()
  end
  cell:SetClientUserData(0, idx)
  TreasuryFrame_ShowDetail(cell, idx)
  return cell
end

function ActivityFrameTreasuryExchangeList_numberOfCellsInTableView(tableView)
  local num = #TS_giftList
  if num > exchangeItemNum then
    num = exchangeItemNum
  end
  return num
end

function ActivityFrameTreasuryExchangeList_tableCellSizeForIndex(tableView, index)
  local colidx = math.mod(index, 4)
  local colidy = index % 4
  return 175 * colidx, 10, 155, 214
end

function ActivityFrameTreasuryExchangeList_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function UpdateTreasureTitle()
  if not ns_ma.baoku then
    return
  end
  local titleitem = getglobal("TreasureTitleItem")
  titleitem:Show()
  titleitem:SetPoint("top", "ActivityFrameTreasury", "top", 2, 0)
  local ui_frame
  local baoku = ns_ma.baoku[MiniBaoKuID]
  local giftIndex, useitemid = baoku.id, baoku.coin
  if giftIndex == "" or not useitemid then
    return
  end
  gExchangeInfo.useitemid = useitemid
  local t_score = baoku.user_data.trade_score or {}
  local useiteminfo = t_score[useitemid]
  if useiteminfo then
    ui_frame = getglobal("TreasureTitleItemUseItemIcon")
    SetItemIcon(ui_frame, useitemid)
    ui_frame = getglobal("TreasureTitleItemUseItem")
    ui_frame:SetClientID(0)
    ui_frame = getglobal("TreasureTitleItemOwn")
    ui_frame:SetText(useiteminfo.score or 0)
  end
  ui_frame = getglobal("TreasureTitleItemActiveTime")
  ui_frame:SetText(baoku.txt1)
  ui_frame = getglobal("TreasureTitleItemIntroduceTitle")
  ui_frame:SetText(baoku.txt2)
  ui_frame = getglobal("TreasureTitleItemLink")
  if baoku.url then
    ui_frame:SetText("#L#cFA7A0F" .. GetS(4879))
    ui_frame:Show()
  else
    ui_frame:Hide()
  end
end

function TreasuryFrame_ShowDetail(cell, idx)
  local baoku = ns_ma.baoku[MiniBaoKuID]
  local giftIndex, useitemid = baoku.id, baoku.coin
  if giftIndex == "" or not useitemid then
    return
  end
  gExchangeInfo.useitemid = useitemid
  local t_score = baoku.user_data.trade_score or {}
  local treasuryData = baoku.goods
  if baoku.user_data == nil then
    baoku.user_data = {}
  end
  if baoku.user_data[giftIndex] == nil then
    baoku.user_data[giftIndex] = {
      score = 0,
      limit = {}
    }
  end
  local goodsLItemName = "ExchangeBtn"
  local goodsRItemName = "GoodsItem"
  local colorred = "#cFF0000"
  local colorgreen = "#c008000"
  local colorend = "#n"
  local num, leftnum = "", 0
  local seq, focus, exchangebtn = 1, 0
  local ownscore = t_score[useitemid].score or 0
  seq = TS_giftList[idx].goodId
  focus = TS_giftList[idx].focus
  local bkg = getglobal(cell:GetName() .. "Bkg")
  if focus == 1 then
    bkg:SetTexUV("board_activity_box_blue")
    colorgreen = "#cF3F3F2"
  else
    bkg:SetTexUV("board_activity_box_white")
    colorgreen = "#c008000"
  end
  local btnIcon = getglobal(cell:GetName() .. goodsLItemName .. "Icon")
  SetItemIcon(btnIcon, useitemid)
  local text = getglobal(cell:GetName() .. goodsLItemName .. "Text")
  text:SetText(TS_giftList[idx].price)
  local goodsItem = getglobal(cell:GetName() .. goodsRItemName)
  goodsItem:SetClientID(idx)
  local goodsIcon = getglobal(cell:GetName() .. goodsRItemName .. "Icon")
  SetItemIcon(goodsIcon, TS_giftList[idx].itemId)
  local goodsNum = getglobal(cell:GetName() .. goodsRItemName .. "Num")
  goodsNum:SetText(TS_giftList[idx].num)
  local btnNum = getglobal(cell:GetName() .. "Leftnum")
  if t_score[giftIndex].limit == nil or t_score[giftIndex].limit[seq] == nil then
    leftnum = TS_giftList[idx].limit
    num = leftnum .. "/" .. leftnum
  else
    leftnum = TS_giftList[idx].limit - t_score[giftIndex].limit[seq]
    if leftnum <= 0 then
      leftnum = 0
      restNum = colorred .. leftnum .. colorend
    else
      restNum = colorgreen .. leftnum .. colorend
    end
    num = restNum .. "/" .. TS_giftList[idx].limit
  end
  btnNum:SetText(num, 67, 80, 82)
  local btn = getglobal(cell:GetName() .. "ExchangeBtn")
  if leftnum == 0 or ownscore < TS_giftList[idx].price then
    btn:Disable()
    getglobal(cell:GetName() .. "ExchangeBtnNormal"):SetGray(true)
    getglobal(cell:GetName() .. "ExchangeBtnIcon"):SetGray(true)
  else
    btn:Enable()
    getglobal(cell:GetName() .. "ExchangeBtnNormal"):SetGray(false)
    getglobal(cell:GetName() .. "ExchangeBtnIcon"):SetGray(false)
  end
end

function TreasuryItemExchange()
  local url
  local baoku = ns_ma.baoku[MiniBaoKuID]
  local giftIndex = baoku.id
  local coin = baoku.coin
  if giftIndex == "" or exchangeItemIndex == 0 then
    return
  end
  local treasuryData = baoku[giftIndex]
  local userdata = baoku.user_data[giftIndex]
  local t_score = baoku.user_data.trade_score or {}
  if t_score[giftIndex] == nil and t_score[giftIndex].limit[seq] == nil then
    return
  end
  if TS_giftList[exchangeItemIndex] == nil then
    return
  end
  if exchangeItemIndex == 0 then
    return
  end
  local seq = TS_giftList[exchangeItemIndex].goodId
  if (t_score[giftIndex].limit == nil or t_score[giftIndex].limit[seq] == nil or t_score[giftIndex].limit[seq] < TS_giftList[exchangeItemIndex].limit) and TS_giftList[exchangeItemIndex].price <= t_score[coin].score then
    local refresh = baoku.refresh or {}
    local itemId = TS_giftList[exchangeItemIndex].itemId
    if ItemUseSkinDef[itemId] then
      local modelID = ItemUseSkinDef[itemId].ModelID
      table.insert(refresh, modelID)
    end
    if not baoku.refresh then
      baoku.refresh = refresh
    end
    local goodID = TS_giftList[exchangeItemIndex].goodId
    local selectnum = gExchangeInfo.selectnum or 1
    url = g_http_root .. "miniw/mission?act=baoku_purchase&id=" .. giftIndex .. "&subId=" .. goodID .. "&num=" .. selectnum .. "&" .. http_getS1(true)
    print("sssssssss", url)
    ns_http.func.rpc(url, ExchangeItem_Cb, nil, nil, true)
  end
end

function ExchangeItem_Cb(ret)
  print("ExchangeItem_Cb", ret)
  if not ret then
    return
  end
  if ret.ret == 0 then
    if ret.msg then
      local data = ret.msg
      local baoku = {}
      for i = 1, #ns_ma.baoku do
        if data.baokuId and data.baokuId == ns_ma.baoku[i].id then
          baoku = ns_ma.baoku[i]
          break
        end
      end
      local giftIndex = baoku.id
      local coin = baoku.coin
      local trade = baoku.user_data.trade_score
      if data.coin then
        trade[coin].score = data.coin
      end
      if data.count then
        for k, v in pairs(data.count) do
          trade[giftIndex].limit[k] = v
        end
      end
      if data.record then
        table.insert(trade.record, data.record[1])
      end
      if data.bonus == nil then
        Log("trade gift is nil ")
      else
        if AccountManager.notify_data_update then
          AccountManager:notify_data_update()
        end
        local gift = {}
        gift[1] = {}
        if data.bonus.itemId and data.bonus.num then
          gift[1].id = data.bonus.itemId
          gift[1].num = data.bonus.num
        end
        SetGameRewardFrameInfo(GetS(3160), gift, "")
      end
    end
  else
    Log("trade is fail ,error:" .. ret.msg)
  end
  getglobal("ActivityFrameTreasury"):Show()
end

function ExchangeBtnState()
  local baoku = ns_ma.bauku[MiniBaoKuID]
  if exchangeItemIndex == 0 then
    return
  end
  local giftIndex = baoku.id
  local coin = baoku.coin
  if giftIndex == "" then
    return
  end
  if baoku.user_data == nil then
    baoku.user_data = {}
  end
  if baoku.user_data[giftIndex] == nil then
    baoku.user_data[giftIndex] = {
      score = 0,
      limit = {}
    }
  end
  local t_score = baoku.user_data.trade_score or {}
  local userdata = baoku.user_data[giftIndex]
  local seq = TS_giftList[exchangeItemIndex].goodId
  local ui_btn1 = getglobal("TreasuryExchangeItem" .. exchangeItemIndex .. "ExchangeBtn")
  local ui_btn1Text = getglobal("TreasuryExchangeItem" .. exchangeItemIndex .. "ExchangeBtnText")
  local ui_btn1Icon = getglobal("TreasuryExchangeItem" .. exchangeItemIndex .. "ExchangeBtnNormal")
  local ui_btn2 = getglobal("TreasuryExchangeItem" .. exchangeItemIndex .. "FinishBtn")
  if t_score[giftIndex].limit[seq] >= TS_giftList[exchangeItemIndex].limit then
    ui_btn1:Hide()
    ui_btn2:Show()
  else
    ui_btn1:Show()
    ui_btn2:Hide()
    ui_btn2:Disable()
    if TS_giftList[exchangeItemIndex].price > t_score[coin].score then
      ui_btn1Text:SetText(GetS(609))
      ui_btn1Icon:SetGray(true)
      ui_btn1:Disable()
    else
      ui_btn1Text:SetText(GetS(460))
      ui_btn1Icon:SetGray(false)
      ui_btn1:Enable()
    end
    exchangeItemIndex = 0
    return
  end
  exchangeItemIndex = 0
end

function JumpToURL()
  local baoku = ns_ma.baoku[MiniBaoKuID]
  if baoku.url then
    local action = baoku.url.action
    local url = baoku.url.url
    if action and (99 == action or 98 == action) then
    else
      ActivityMainFrame:BackBtnOnClick()
    end
    global_jump_ui(action, url)
  end
  statisticsGameEventNew(1603, get_game_lang())
end

Charity201903 = {
  UIUpTime = 1,
  MaxProgressBar = 150000,
  DonateGreadList = {
    25000,
    75000,
    100000,
    150000
  },
  AccomplishEffList = {},
  HeartProgressBarLength = 460,
  DnateHeartPlayEntID = 1,
  DnateHeartEntList = {
    "ui_love_100.ent",
    "ui_love_dianji.ent",
    "ui_love_dongtai.ent",
    "ui_love_tuo.ent"
  },
  GetDnatePlayID = function(self)
    return self.DnateHeartPlayEntID
  end,
  SetDnatePlayID = function(self, id)
    self.DnateHeartPlayEntID = id
  end,
  GetDnatePlayEntName = function(self)
    return self.DnateHeartEntList[self.DnateHeartPlayEntID]
  end,
  OwnLoveInfo = {
    LoveScore = 0,
    HaveLoveNum = 0,
    DonateLoveNum = 0
  },
  GetOwnLoveSocre = function(self)
    return self.OwnLoveInfo.LoveScore
  end,
  SetOwnLoveSocre = function(self, num)
    self.OwnLoveInfo.LoveScore = num
  end,
  GetOwnHaveLoveNum = function(self)
    return self.OwnLoveInfo.HaveLoveNum
  end,
  SetOwnHaveLoveNum = function(self, num)
    self.OwnLoveInfo.HaveLoveNum = num
  end,
  GetOwnDonateNum = function(self)
    return self.OwnLoveInfo.DonateLoveNum
  end,
  SetOwnDonateNum = function(self, num)
    self.OwnLoveInfo.DonateLoveNum = num
  end,
  DonateLovingHeart = function(self)
    print("DonateLovingHeart1")
    local haveLoveNum = self.OwnLoveInfo.HaveLoveNum
    if 0 < haveLoveNum then
      local function call_back(ret)
        print("DonateLovingHeart3", ret)
        
        if ret and ret.ret == 0 and ret.msg == "ok" then
          self:SetOwnDonateNum(ret.love_num)
          self:UpLoveHeartInfo(true)
          local uin = AccountManager:getUin()
          if self.AllServerInfo.DonateInfoList[uin] then
            self.AllServerInfo.DonateInfoList[uin].nickname = AccountManager:getNickName()
            self.AllServerInfo.DonateInfoList[uin].num = haveLoveNum
          else
            self.AllServerInfo.DonateInfoList[uin] = {}
            self.AllServerInfo.DonateInfoList[uin].nickname = AccountManager:getNickName()
            self.AllServerInfo.DonateInfoList[uin].num = haveLoveNum
          end
        else
        end
      end
      
      local http_req_url = g_http_root .. "miniw/php_cmd?act=welfare_donate&donate=" .. haveLoveNum .. "&" .. http_getS1()
      print("DonateLovingHeart2", http_req_url)
      ns_http.func.rpc(http_req_url, call_back, nil, nil, true)
    end
  end,
  UpOwnLoveScore = function(self)
    local function call_back(ret)
      print("UpOwnLoveScore2", ret)
      
      if ret and ret.ret == 0 and ret.msg == "ok" and ret.energy then
        print("UpOwnLoveScore3", ret.energy)
        self:SetOwnLoveSocre(ret.energy)
      else
      end
      UpDonateInfoUI()
    end
    
    local http_req_url = g_http_root .. "miniw/php_cmd?act=gongyi201903_query&" .. http_getS1()
    print("UpOwnLoveScore1", http_req_url)
    ns_http.func.rpc(http_req_url, call_back, nil, nil, true)
  end,
  UpLoveHeartInfoTime = 0,
  GetUpLoveHeartInfoTime = function(self)
    return self.UpLoveHeartInfoTime
  end,
  SetUpLoveHeartInfoTime = function(self, time)
    self.UpLoveHeartInfoTime = time
  end,
  UpLoveHeartInfo = function(self, isCoerceUp)
    local serverTime = AccountManager:getSvrTime()
    if not isCoerceUp and serverTime - self:GetUpLoveHeartInfoTime() < 30 then
      UpDonateInfoUI()
      return
    end
    self:SetUpLoveHeartInfoTime(serverTime)
    
    local function call_back(ret)
      print("UpOwnLoveInfo2", ret)
      if ret and ret.ret == 0 and ret.msg == "ok" and ret.data then
        self:SetOwnLoveSocre(ret.data.user_love_energy)
        self:SetOwnHaveLoveNum(ret.data.user_love_num)
        self:SetOwnDonateNum(ret.data.user_donate_num)
        self:SetAllServerDonateNum(ret.data.love_total_num)
        self:SetIsHadBlessing(ret.data.user_bless)
        print("UpOwnLoveInf3", self.OwnLoveInfo)
      else
      end
      UpDonateInfoUI()
    end
    
    local http_req_url = g_http_root .. "miniw/php_cmd?act=welfare_love_total_num&" .. http_getS1()
    print("UpOwnLoveInfo1", http_req_url)
    ns_http.func.rpc(http_req_url, call_back, nil, nil, true)
  end,
  AllServerInfo = {
    LoveNum = 0,
    ShowIndex = 1,
    DonateInfoList = {}
  },
  GetAllServerDonateNum = function(self)
    return self.AllServerInfo.LoveNum
  end,
  SetAllServerDonateNum = function(self, num)
    self.AllServerInfo.LoveNum = num
  end,
  UpAllServerDonInfoTime = 0,
  GetUpAllServerDonInfoTime = function(self)
    return self.UpAllServerDonInfoTime
  end,
  SetUpAllServerDonInfoTime = function(self, time)
    self.UpAllServerDonInfoTime = time
  end,
  GetDonateInfoList = function(self)
    return self.AllServerInfo.DonateInfoList
  end,
  GetShowIndexDInfo = function(self)
    return self.AllServerInfo.ShowIndex
  end,
  SetShowIndexDInfo = function(self, index)
    self.AllServerInfo.ShowIndex = index
  end,
  UpAllServerDonateInfo = function(self)
    local function call_back(ret)
      if ret and ret.ret == 0 and ret.msg == "ok" and ret.data then
        if self.AllServerInfo.DonateInfoList then
          local index = 1
          
          for k, v in ipairs(self.AllServerInfo.DonateInfoList) do
            index = index + 1
            if 1800 < index then
              self.AllServerInfo.DonateInfoList[k] = nil
            end
          end
        end
        for k, v in ipairs(ret.data) do
          if v.uin and v.nickname and v.donate_num then
            local uin = v.uin
            if self.AllServerInfo.DonateInfoList[uin] then
              self.AllServerInfo.DonateInfoList[uin].nickname = v.nickname
              self.AllServerInfo.DonateInfoList[uin].num = v.donate_num
            else
              self.AllServerInfo.DonateInfoList[uin] = {}
              self.AllServerInfo.DonateInfoList[uin].nickname = v.nickname
              self.AllServerInfo.DonateInfoList[uin].num = v.donate_num
            end
          end
        end
        setkv("DonateInfo", self.AllServerInfo.DonateInfoList, "Charity201903")
      end
    end
    
    local http_req_url = g_http_root .. "miniw/php_cmd?act=welfare_new_list&" .. http_getS1()
    print("UpAllDonateInfo1", http_req_url)
    ns_http.func.rpc(http_req_url, call_back, nil, nil, true)
  end,
  UpLoadBlessing = function(self, text)
    local function call_back(ret)
      print("UpLoadBlessing2", ret)
      
      if ret and ret.ret == 0 and ret.msg == "ok" then
        self:UpLoveHeartInfo(true)
        getglobal("SociallyUseful2019BlessingFrame"):Hide()
        ShowGameTips(GetS(21549))
      end
    end
    
    local http_req_url = g_http_root .. "miniw/php_cmd?act=welfare_blessing_add&blessing=" .. escape(text) .. "&" .. http_getS1()
    print("UpLoadBlessing1", http_req_url)
    ns_http.func.rpc(http_req_url, call_back, nil, 0, true)
  end,
  IsHadBlessing = true,
  GetIsHadBlessing = function(self)
    return self.IsHadBlessing
  end,
  SetIsHadBlessing = function(self, bl)
    if bl == 1 then
      self.IsHadBlessing = true
    else
      self.IsHadBlessing = false
    end
  end
}

function ActivityFrameSociallyUseful201903_OnLoad()
  this:setUpdateTime(Charity201903.UIUpTime)
end

function ActivityFrameSociallyUseful201903_OnUpdate()
  local list = Charity201903:GetDonateInfoList()
  local showIndex = Charity201903:GetShowIndexDInfo()
  local index = 0
  local scrollingTag = getglobal("ActivityFrameSociallyUseful201903BottomScrollingTag")
  if list then
    scrollingTag:Hide()
    for k, v in pairs(list) do
      index = index + 1
      if showIndex < index then
        local id = index - showIndex
        if 4 < id then
          return
        end
        local sobj = getglobal("ActivityFrameSociallyUseful201903BottomScrolling" .. 5 - id)
        sobj:Show()
        local uin = tostring(k)
        uin = uin.sub(uin, 1, 2) .. "****" .. uin.sub(uin, string.len(uin) - 1, string.len(uin))
        if id == 1 then
          sobj:SetText(GetS(21581, v.nickname, uin, v.num))
          sobj:SetBlendAlpha(0.5)
        elseif id <= 4 then
          sobj:SetText(GetS(21546, v.nickname, uin, v.num))
        end
        Charity201903:SetShowIndexDInfo(showIndex + 1)
      end
    end
  else
    scrollingTag:Show()
  end
  Charity201903:SetShowIndexDInfo(0)
end

function ActivityFrameSociallyUseful201903_OnShow()
  if Charity201903.IsFirstShow then
    Charity201903.IsFirstShow = false
  end
  if if_open_sy201903SeeActivity_btn() then
    getglobal("ActivityFrameSociallyUseful201903ContentExplanation"):Show()
  else
    getglobal("ActivityFrameSociallyUseful201903ContentExplanation"):Hide()
  end
  getglobal("ActivityFrameSociallyUseful201903TopAllNum"):SetText(GetS(21544, 0))
  getglobal("ActivityFrameSociallyUseful201903TopOwnNum"):SetText(GetS(21545, 0))
  getglobal("ActivityFrameSociallyUseful201903ContentAllScaleAccomplishTag"):Hide()
  Charity201903:SetDnatePlayID(3)
  local entPath = "particles/" .. Charity201903:GetDnatePlayEntName()
  local serverTime = AccountManager:getSvrTime()
  Charity201903:UpLoveHeartInfo()
  local list = getkv("Charity201903AE")
  if list then
    Charity201903.AccomplishEffList = list
  end
  print("ActivityFrameSociallyUseful201903_OnShow", serverTime)
  if serverTime - Charity201903:GetUpAllServerDonInfoTime() > 3600 then
    Charity201903:SetUpAllServerDonInfoTime(serverTime)
    Charity201903:UpAllServerDonateInfo()
  end
  local scrollingTag = getglobal("ActivityFrameSociallyUseful201903BottomScrollingTag")
  scrollingTag:Show()
  local list = getkv("DonateInfo", "Charity201903")
  if list then
    Charity201903.AllServerInfo.DonateInfoList = list
    scrollingTag:Hide()
    ActivityFrameSociallyUseful201903_OnUpdate()
  end
end

function SociallyUseful201903BottomBlessingBtn_OnClick()
  local uin = AccountManager:getUin()
  if uin and 1000 <= uin then
    if Charity201903:GetIsHadBlessing() then
      if ns_ma.ext_gift and ns_ma.ext_gift.gongyi201903btn and ns_ma.ext_gift.gongyi201903btn.url1 then
        open_http_link(ns_ma.ext_gift.gongyi201903btn.url1)
      end
    else
      getglobal("SociallyUseful2019BlessingFrameNickName"):SetText(GetS(21556) .. AccountManager:getNickName())
      getglobal("SociallyUseful2019BlessingFrameMiniUin"):SetText(GetS(21557) .. AccountManager:getUin())
      getglobal("SociallyUseful2019BlessingFrame"):Show()
    end
  else
    return
  end
end

function SociallyUseful201903BanBottomBlessingBtn_OnClick()
  ShowGameTips(GetS(21548))
end

function SociallyUseful201903BanBottomAwardBtn_OnClick()
  global_jump_ui(101)
end

function SociallyUseful2019BlessingFrame_OnClick()
  getglobal("SociallyUseful2019BlessingFrame"):Hide()
end

function SociallyUseful2019BlessingFrameEdit_OnFocusGained()
  print("SociallyUseful2019BlessingFrameEdit_OnEnterPressed")
  getglobal("SociallyUseful2019BlessingFrameEditHint"):Hide()
end

function SociallyUseful2019BlessingFrameEdit_OnFocusLost()
  local text = getglobal("SociallyUseful2019BlessingFrameEdit"):GetText()
  if not text or string.len(text) <= 0 then
    getglobal("SociallyUseful2019BlessingFrameEditHint"):Show()
  end
end

function SociallyUseful201903InputTextFrameConfirm_OnClick()
  local uin = AccountManager:getUin()
  local text = getglobal("SociallyUseful2019BlessingFrameEdit"):GetText()
  if text and string.len(text) > 0 then
    if CheckFilterString(text) then
      return
    end
    Charity201903:UpLoadBlessing(text)
  else
    ShowGameTips(GetS(21560))
  end
end

function SociallyUseful201903DonateBtn_OnClick()
  if Charity201903:GetOwnHaveLoveNum() < 1 then
    ShowGameTips(GetS(21547))
    return
  end
  Charity201903:DonateLovingHeart()
  ActivityMainCtrl:RequestWelfareRewardData()
end

function LoadDonateInfo()
  Charity201903:UpLoveHeartInfo()
end

function UpDonateInfoUI()
  if not getglobal("ActivityFrameSociallyUseful201903"):IsShown() then
    return
  end
  local ownDonateNum = Charity201903:GetOwnDonateNum()
  local allDNum = Charity201903:GetAllServerDonateNum()
  getglobal("ActivityFrameSociallyUseful201903TopAllNum"):SetText(GetS(21544, allDNum))
  getglobal("ActivityFrameSociallyUseful201903TopOwnNum"):SetText(GetS(21545, ownDonateNum))
  local pbLen = 526
  local redPbLen = 0
  local numList = Charity201903.DonateGreadList
  if allDNum < numList[1] then
    redPbLen = 30 * allDNum / numList[1]
  elseif allDNum >= numList[1] and allDNum < numList[2] then
    redPbLen = 30 + (allDNum - numList[1]) / (numList[2] - numList[1]) * ((pbLen - 60) / 3)
  elseif allDNum >= numList[2] and allDNum < numList[3] then
    redPbLen = 30 + ((allDNum - numList[2]) / (numList[3] - numList[2]) + 1) * ((pbLen - 60) / 3)
  elseif allDNum >= numList[3] and allDNum < numList[4] then
    redPbLen = 30 + ((allDNum - numList[3]) / (numList[4] - numList[3]) + 2) * ((pbLen - 60) / 3)
  else
    redPbLen = 496 + 30 * (allDNum - numList[4]) / numList[1]
  end
  print("UpDonateInfoUI1", pbLen, allDNum, Charity201903.MaxProgressBar, redPbLen)
  if pbLen < redPbLen then
    redPbLen = pbLen
  end
  getglobal("ActivityFrameSociallyUseful201903ContentAllScaleProgress"):SetWidth(redPbLen)
  local dontateView = getglobal("ActivityFrameSociallyUseful201903ContentAllScaleProgressView")
  dontateView:Hide()
  dontateView:deleteBackgroundEffect("particles/ui_love_jindu.ent")
  dontateView:addBackgroundEffect("particles/ui_love_jindu.ent", 100, 70, -100)
  dontateView:SetPoint("left", "ActivityFrameSociallyUseful201903ContentAllScaleProgress", "right", -40, 0)
  dontateView:Show()
  if allDNum >= Charity201903.DonateGreadList[1] then
    local heartView1 = getglobal("ActivityFrameSociallyUseful201903ContentAllScaleHeartView1")
    local redHeartView1 = getglobal("ActivityFrameSociallyUseful201903ContentAllScaleRedHeart1")
    if allDNum < Charity201903.DonateGreadList[2] then
      if not Charity201903.AccomplishEffList[Charity201903.DonateGreadList[1]] then
        Charity201903.AccomplishEffList[Charity201903.DonateGreadList[1]] = true
        setkv("Charity201903AE", Charity201903.AccomplishEffList)
        heartView1:Show()
        heartView1:deleteBackgroundEffect("particles/ui_love_dacheng.ent")
        heartView1:addBackgroundEffect("particles/ui_love_dacheng.ent", 0, 100, -300)
        threadpool:work(function()
          threadpool:wait(2)
          heartView1:deleteBackgroundEffect("particles/ui_love_dacheng.ent")
          heartView1:Hide()
        end)
      end
      redHeartView1:Show()
      redHeartView1:addBackgroundEffect("particles/ui_love_tuo.ent", 0, 100, -200)
    else
      redHeartView1:Hide()
      heartView1:deleteBackgroundEffect("particles/ui_love_dacheng.ent")
      heartView1:Hide()
      getglobal("ActivityFrameSociallyUseful201903ContentAllScaleRedHeart1Tex"):Show()
    end
  end
  if allDNum >= Charity201903.DonateGreadList[2] then
    local heartView2 = getglobal("ActivityFrameSociallyUseful201903ContentAllScaleHeartView2")
    local redHeartView2 = getglobal("ActivityFrameSociallyUseful201903ContentAllScaleRedHeart2")
    if allDNum < Charity201903.DonateGreadList[3] then
      if not Charity201903.AccomplishEffList[Charity201903.DonateGreadList[2]] then
        Charity201903.AccomplishEffList[Charity201903.DonateGreadList[2]] = true
        setkv("Charity201903AE", Charity201903.AccomplishEffList)
        heartView2:Show()
        heartView2:deleteBackgroundEffect("particles/ui_love_dacheng.ent")
        heartView2:addBackgroundEffect("particles/ui_love_dacheng.ent", 0, 100, -300)
        threadpool:work(function()
          threadpool:wait(2)
          heartView2:deleteBackgroundEffect("particles/ui_love_dacheng.ent")
          heartView2:Hide()
        end)
      end
      redHeartView2:Show()
      redHeartView2:addBackgroundEffect("particles/ui_love_tuo.ent", 0, 100, -200)
    else
      redHeartView2:Hide()
      heartView2:deleteBackgroundEffect("particles/ui_love_dacheng.ent")
      heartView2:Hide()
      getglobal("ActivityFrameSociallyUseful201903ContentAllScaleRedHeart2Tex"):Show()
    end
  end
  if allDNum >= Charity201903.DonateGreadList[3] then
    local heartView3 = getglobal("ActivityFrameSociallyUseful201903ContentAllScaleHeartView3")
    local redHeartView3 = getglobal("ActivityFrameSociallyUseful201903ContentAllScaleRedHeart3")
    if allDNum < Charity201903.DonateGreadList[4] then
      if not Charity201903.AccomplishEffList[Charity201903.DonateGreadList[3]] then
        Charity201903.AccomplishEffList[Charity201903.DonateGreadList[3]] = true
        setkv("Charity201903AE", Charity201903.AccomplishEffList)
        heartView3:Show()
        heartView3:deleteBackgroundEffect("particles/ui_love_dacheng.ent")
        heartView3:addBackgroundEffect("particles/ui_love_dacheng.ent", 0, 100, -300)
        threadpool:work(function()
          threadpool:wait(2)
          heartView3:deleteBackgroundEffect("particles/ui_love_dacheng.ent")
          heartView3:Hide()
        end)
      end
      redHeartView3:Show()
      redHeartView3:addBackgroundEffect("particles/ui_love_tuo.ent", 0, 100, -200)
    else
      redHeartView3:Hide()
      heartView3:deleteBackgroundEffect("particles/ui_love_dacheng.ent")
      heartView3:Hide()
      getglobal("ActivityFrameSociallyUseful201903ContentAllScaleRedHeart3Tex"):Show()
    end
  end
  if allDNum >= Charity201903.DonateGreadList[4] then
    getglobal("ActivityFrameSociallyUseful201903ContentAllScaleAccomplishTag"):Show()
    if not Charity201903.AccomplishEffList[Charity201903.DonateGreadList[4]] then
      Charity201903.AccomplishEffList[Charity201903.DonateGreadList[4]] = true
      setkv("Charity201903AE", Charity201903.AccomplishEffList)
      local heartView4 = getglobal("ActivityFrameSociallyUseful201903ContentAllScaleHeartView4")
      heartView4:Show()
      heartView4:deleteBackgroundEffect("particles/ui_love_dacheng.ent")
      heartView4:addBackgroundEffect("particles/ui_love_dacheng.ent", 0, 100, -300)
      threadpool:work(function()
        threadpool:wait(2)
        heartView4:deleteBackgroundEffect("particles/ui_love_dacheng.ent")
        heartView4:Hide()
      end)
    end
    local redHeartView4 = getglobal("ActivityFrameSociallyUseful201903ContentAllScaleRedHeart4")
    redHeartView4:Show()
    redHeartView4:addBackgroundEffect("particles/ui_love_tuo.ent", 0, 100, -200)
  end
  local haveLoveNum = Charity201903:GetOwnHaveLoveNum()
  local ownLoveSocre = Charity201903:GetOwnLoveSocre()
  getglobal("ActivityFrameSociallyUseful201903ContentDonateBtnNum"):SetText(haveLoveNum)
  getglobal("ActivityFrameSociallyUseful201903ContentDonateBtnScore"):SetText(ownLoveSocre .. "/100")
  getglobal("ActivityFrameSociallyUseful201903ContentDonateBtnOwnScaleProgress"):SetWidth(ownLoveSocre / 100 * 100)
  local banBlessingBtn = getglobal("ActivityFrameSociallyUseful201903BottomBanBlessingBtn")
  local blessingBtn = getglobal("ActivityFrameSociallyUseful201903BottomBlessingBtn")
  if 1 <= ownDonateNum then
    banBlessingBtn:Hide()
    blessingBtn:Show()
    if Charity201903:GetIsHadBlessing() then
      if if_open_sy201903SeeBlessing_btn() then
        getglobal("ActivityFrameSociallyUseful201903BottomBlessingBtnName"):SetText(GetS(21542))
      else
        blessingBtn:Hide()
      end
    else
      getglobal("ActivityFrameSociallyUseful201903BottomBlessingBtnName"):SetText(GetS(21541))
    end
  else
    banBlessingBtn:Show()
    blessingBtn:Hide()
  end
  Charity201903:SetDnatePlayID(3)
end

function SociallyUseful201903ContentExplanation_OnClick()
  if ns_ma.ext_gift and ns_ma.ext_gift.gongyi201903btn and ns_ma.ext_gift.gongyi201903btn.url2 then
    open_http_link(ns_ma.ext_gift.gongyi201903btn.url2)
  end
end

function UpCharity201903RadTag()
end

function ExchangeConfirmFrame_OnShow()
  getglobal("RewardTypeBox"):setDealMsg(false)
  getglobal("ActivityFrameTreasuryExchangeList"):setDealMsg(false)
  loadConfirmFrameInfo()
end

function ExchangeConfirmFrame_OnHide()
  getglobal("RewardTypeBox"):setDealMsg(true)
  getglobal("ActivityFrameTreasuryExchangeList"):setDealMsg(true)
end

function ExchangeConfirmFrame_OnClick()
  getglobal("ExchangeConfirmFrame"):Hide()
  if this:GetClientID() == 1 then
    TreasuryItemExchange()
  end
end

function ExchangeBtnRecord_OnClick()
  getglobal("ExchangeRecordPanel"):Show()
end

function loadConfirmFrameInfo()
  local useitemid = gExchangeInfo.useitemid or 10003
  local itemDef = ItemDefCsv:get(useitemid)
  if not itemDef then
    getglobal("ExchangeConfirmFrame"):Hide()
    return
  end
  local useitemname = itemDef.Name .. "x" .. gExchangeInfo.selectnum * gExchangeInfo.costnum
  itemDef = ItemDefCsv:get(gExchangeInfo.giftitemid)
  if not itemDef then
    getglobal("ExchangeConfirmFrame"):Hide()
    return
  end
  local giftitemname = itemDef.Name
  if gExchangeInfo.giftitemnum > 1 then
    giftitemname = itemDef.Name .. "*" .. gExchangeInfo.giftitemnum
  end
  local str = GetS(4866, "#c15a815" .. useitemname .. "#n", "#cff8920" .. gExchangeInfo.selectnum .. "#n", "#cff8920" .. giftitemname .. "#n")
  local tipslab = getglobal("ExchangeConfirmFrameTips")
  tipslab:setCenterLine(true)
  tipslab:SetText(str, 55, 55, 50)
  SetItemIcon(getglobal("ExchangeConfirmFrameIcon"), gExchangeInfo.giftitemid)
end

local gSelectCount = 1
local gMaxSelectCount = 1

function SelectCountFrame_OnShow()
  getglobal("RewardTypeBox"):setDealMsg(false)
  getglobal("ActivityFrameTreasuryExchangeList"):setDealMsg(false)
  gSelectCount = 1
  gMaxSelectCount = gExchangeInfo.maxexchangenum
  SetItemIcon(getglobal("SelectCountFrameIcon"), gExchangeInfo.giftitemid)
  loadSelectCountFrameInfo()
end

function SelectCountFrame_OnHide()
  getglobal("RewardTypeBox"):setDealMsg(true)
  getglobal("ActivityFrameTreasuryExchangeList"):setDealMsg(true)
end

function SelectCountFrame_OnClick()
  getglobal("SelectCountFrame"):Hide()
  if this:GetClientID() == 1 then
    setExchangeInfo(nil, nil, nil, gSelectCount)
    getglobal("ExchangeConfirmFrame"):Show()
  end
end

function SelectCountFrameMinusBtn_OnClick()
  if gSelectCount <= 1 then
    return
  end
  gSelectCount = gSelectCount - 1
  loadSelectCountFrameInfo()
end

function SelectCountFramePlusBtn_OnClick()
  if gSelectCount >= gMaxSelectCount then
    return
  end
  gSelectCount = gSelectCount + 1
  loadSelectCountFrameInfo()
end

function SelectCountFrameMaxBtn_OnClick()
  gSelectCount = gMaxSelectCount
  loadSelectCountFrameInfo()
end

function loadSelectCountFrameInfo()
  local selectLab = getglobal("SelectCountFrameSelectNumLabel")
  selectLab:SetText("" .. gSelectCount)
  local str = GetS(4876) .. "#c15a815" .. gSelectCount .. "#n/" .. gMaxSelectCount
  local selectlab = getglobal("SelectCountFrameTips")
  selectlab:SetText(str, 55, 55, 50)
end

local gCurPageIdx = 1
local gMaxPageIdx = 1

function ExchangeRecordPanel_OnLoad()
  initRecordItem()
end

function ExchangeRecordPanel_OnShow()
  getglobal("ActivityFrameTreasuryExchangeList"):setDealMsg(false)
  initPageData()
  loadRecordInfo()
end

function ExchangeRecordPanel_OnHide()
  getglobal("ActivityFrameTreasuryExchangeList"):setDealMsg(true)
end

function ExchangeBtnRecordClose_OnClick()
  getglobal("ExchangeRecordPanel"):Hide()
end

function ExchangeRecordPanelLeftBtn_OnClick()
  if gCurPageIdx <= 1 then
    return
  end
  gCurPageIdx = gCurPageIdx - 1
  loadRecordInfo()
end

function ExchangeRecordPanelRightBtn_OnClick()
  if gCurPageIdx >= gMaxPageIdx then
    return
  end
  gCurPageIdx = gCurPageIdx + 1
  loadRecordInfo()
end

function initRecordItem()
  local uiitem, alignparent = nil, "ExchangeRecordPanelBkg2"
  local offsety, h, height = 5, 10, 0
  for i = 1, 8 do
    uiitem = getglobal("ExchangeRecordPanelItem" .. i .. "UseItemIcon")
    uiitem:SetWidth(32)
    uiitem:SetHeight(32)
    uiitem = getglobal("ExchangeRecordPanelItem" .. i)
    if i == 1 then
      height = uiitem:GetHeight()
    end
    uiitem:SetPoint("top", alignparent, "top", 0, offsety + (height + h) * (i - 1))
  end
end

function initPageData()
  local baoku = ns_ma.baoku[MiniBaoKuID]
  local t_score = baoku.user_data.trade_score or {}
  local tradelist = t_score.record
  gCurPageIdx = 1
  gMaxPageIdx = 1 + math.floor((#tradelist - 1) / 8)
end

function loadRecordInfo()
  local pageLab = getglobal("ExchangeRecordPanelPageLabel")
  local maxpage = math.max(1, gMaxPageIdx)
  pageLab:SetText("" .. gCurPageIdx .. "/" .. maxpage)
  local baoku = ns_ma.baoku[MiniBaoKuID]
  local t_score = baoku.user_data.trade_score or {}
  local tradelist = t_score.record
  local idx, recorddata = 1
  for i = 1, 8 do
    idx = (gCurPageIdx - 1) * 8 + i
    recorddata = tradelist[idx]
    if type(recorddata) == "string" then
      recorddata = decodeRecordData(recorddata)
    end
    uiitem = getglobal("ExchangeRecordPanelItem" .. i)
    if recorddata then
      uiitem:Show()
      uiitem = getglobal("ExchangeRecordPanelItem" .. i .. "UseItem")
      uiitem:SetClientID(100000 + idx)
      uiitem = getglobal("ExchangeRecordPanelItem" .. i .. "UseItemIcon")
      SetItemIcon(uiitem, recorddata.id)
      uiitem = getglobal("ExchangeRecordPanelItem" .. i .. "ExchangeNum")
      uiitem:SetText("" .. recorddata.num)
      uiitem = getglobal("ExchangeRecordPanelItem" .. i .. "CostIcon")
      SetItemIcon(uiitem, gExchangeInfo.useitemid)
      uiitem = getglobal("ExchangeRecordPanelItem" .. i .. "CostNum")
      uiitem:SetText("" .. recorddata.cost)
      uiitem = getglobal("ExchangeRecordPanelItem" .. i .. "ExchangeTime")
      uiitem:SetText(os.date("%m.%d-%H:%M:%S", recorddata.time))
    else
      uiitem:Hide()
    end
  end
end

function decodeRecordData(data)
  if not data then
    return
  end
  local record = {}
  local word, value = "", 1
  for word in string.gmatch(data, "%d+") do
    if value == 1 then
      record.id = word
      value = value + 1
    elseif value == 2 then
      record.time = word
      value = value + 1
    elseif value == 3 then
      record.num = word
      value = value + 1
    elseif value == 4 then
      record.cost = word
      value = 1
    end
  end
  return record
end

function GameAllRewardFrameGetBtn_OnClick()
  getglobal("GameAllRewardFrame"):Hide()
end

function GameAllRewardFrameAgainBtn_OnClick()
  if MafBtnExtend2 == nil or MafBtnExtend2.task_id == nil then
    return
  end
  local table = MafBtnExtend2
  local task_id = MafBtnExtend2.task_id
  getglobal("GameAllRewardFrame"):Hide()
  if task_id == "showad9" then
    MAFBtnGet_OnClick(nil, table)
  elseif task_id == "showad27" then
    MAFBtnGet_OnClick(nil, table)
  end
end

function GameAllRewardFrame_OnLoad()
  this:setUpdateTime(0.05)
  UITemplateBaseFuncMgr:registerFunc("GameAllRewardFrameCloseBtn", GameAllRewardFrameGetBtn_OnClick, "\231\153\187\229\189\149\229\165\150\229\138\177\231\149\140\233\157\162\229\133\179\233\151\173\230\140\137\233\146\174")
end

local GameAllRewardAngleSpeed = 5
local GameAllRewardAngle = 0

function GameAllRewardFrame_OnUpdate()
  GameAllRewardAngle = GameAllRewardAngle + GameAllRewardAngleSpeed
  if 360 < GameAllRewardAngle then
    GameAllRewardAngle = GameAllRewardAngle - 360
  end
  getglobal("GameAllRewardFrameEffect"):SetAngle(GameAllRewardAngle)
end

function GameAllRewardFrame_OnShow()
  Log("GameRewardFrame_OnShow_start")
  isCheckAdFinish = false
  threadpool:work(function()
    while true do
      if not getglobal("GameAllRewardFrame"):IsShown() then
        return
      end
      GameRewardFrameCheckAdShow()
      threadpool:wait(0.5)
    end
  end)
end

function GameAllRewardFrame_OnHide()
  GameRewardFrameSetMafBtnExtend(nil)
  GameRewardFrameSetMafBtnExtend2(nil)
  getglobal("GameAllRewardFrameLeftCount"):SetText("")
end

function ShowGameAllRewardFrame(tItems)
  local task_id = MafBtnExtend.task_id
  local ad_id = task_id == "showad9" and 9 or 0
  if ad_id == 0 then
    ad_id = task_id == "showad27" and 27 or 0
  end
  
  local function callback(ad_info)
    if ad_info and ad_info.finish and ad_info.finish.count and ad_info.num_total then
      if ad_info.finish.count >= ad_info.num_total then
        getglobal("GameAllRewardFrameGetBtn"):SetPoint("bottom", "GameAllRewardFrameBkg2", "bottom", 0, -25)
        getglobal("GameAllRewardFrameAgainBtn"):Hide()
      else
        getglobal("GameAllRewardFrameGetBtn"):SetPoint("bottom", "GameAllRewardFrameBkg2", "bottom", -106, -25)
        getglobal("GameAllRewardFrameAgainBtn"):Show()
      end
      getglobal("GameAllRewardFrameLeftCount"):SetText(GetS(30112, ad_info.finish.count, ad_info.num_total))
    else
      print("sundy ShowGameAllRewardFrame ad_info error", ad_id)
    end
  end
  
  if IsAdUseNewLogic(ad_id) then
    local ad_info = ad_data_new.GetAdInfoByPosId(ad_id)
    if ad_info then
      callback(ad_info)
    else
      GetInst("AdService"):GetAdInfo(ad_id, function(ad_info)
        callback(ad_info)
      end)
    end
  else
    local ad_info = AccountManager:ad_position_info(ad_id)
    if AccountManager.ad_position_info2 then
      ad_info = AccountManager:ad_position_info2(ad_id)
    end
    callback(ad_info)
  end
  tItems = tItems or {}
  if #tItems == 0 then
    return
  end
  local bkg2 = getglobal("GameAllRewardFrameBkg2")
  local width = #tItems * 140 - 30
  local curWidth = bkg2:GetWidth()
  if width > curWidth then
    bkg2:SetWidth(width + 100)
  end
  local item1 = getglobal("GameAllRewardFrameItem1")
  if 1 < #tItems then
    item1:SetPoint("top", "GameAllRewardFrameBkg2", "top", 0 - (#tItems - 1) * 140 / 2, 129)
  else
    item1:SetPoint("top", "GameAllRewardFrameBkg2", "top", 0, 129)
  end
  for i = 1, 5 do
    local widget = {
      this = getglobal("GameAllRewardFrameItem" .. i),
      icon = getglobal(string.format("GameAllRewardFrameItem%d%s", i, "Icon")),
      iconName = getglobal(string.format("GameAllRewardFrameItem%d%s", i, "IconName")),
      itemDesc = getglobal(string.format("GameAllRewardFrameItem%d%s", i, "ItemDesc")),
      count = getglobal(string.format("GameAllRewardFrameItem%d%s", i, "Count"))
    }
    widget.this:Hide()
    local item = tItems[i]
    if item then
      local itemDef = ItemDefCsv:get(item.id)
      SetItemIcon(widget.icon, item.id)
      local color = item.color or "#c3D4546"
      local count = item.num or item.count or nil
      count = count and "#nx" .. count or ""
      local text = color .. itemDef.Name .. count
      widget.iconName:SetFontSize(24)
      widget.iconName:SetText(text)
      local width = widget.iconName:GetTextExtentWidth(text)
      if 120 < width then
        widget.iconName:SetFontSize(20)
        local height = widget.iconName:GetTextExtentHeight(text)
        local scale = height / 20
        local sizeHeight = math.ceil(width / 120 / scale) * 20
        widget.iconName:SetSize(120, sizeHeight)
      end
      widget.this:Show()
    end
  end
  if not getglobal("GameAllRewardFrame"):IsShown() then
    getglobal("GameAllRewardFrame"):Show()
  end
  getglobal("GameAllRewardFrameGetBtnEffect1"):SetUVAnimation(100, false)
  GetMusicManager():PlaySound2D("sounds/ui/info/book_seriesunlock.ogg", 1)
end

local LuckSquare_data
local LuckSquare_adposition = 32

function LuckSquare_OnLoad()
  this:setUpdateTime(1)
end

function LuckSquare_GetCurrentActivity()
  if ns_luck_square_config.activity and next(ns_luck_square_config.activity) then
    for key, value in pairs(ns_luck_square_config.activity) do
      local start_time = value.start_time
      local end_time = value.end_time
      if start_time and end_time and start_time <= AccountManager:getSvrTime() and end_time >= AccountManager:getSvrTime() then
        return value
      end
    end
  end
  return nil
end

function LuckSquare_GetLastActivity()
  if ns_luck_square_config.activity and next(ns_luck_square_config.activity) then
    local sortActivity = {}
    for _, value in pairs(ns_luck_square_config.activity) do
      table.insert(sortActivity, value)
    end
    table.sort(sortActivity, function(a, b)
      return a.start_time < b.start_time
    end)
    local count = #sortActivity or 0
    if 0 < count then
      for index, value in ipairs(sortActivity) do
        local end_time = value.end_time
        if end_time and end_time < AccountManager:getSvrTime() then
          if index == count then
            return value
          else
            return sortActivity[index - 1]
          end
        end
      end
    end
  end
  return nil
end

function GetLuckSquareBackgroundUrl(config)
  local lang = get_game_lang()
  local pictureUrl = ""
  if type(config.url) == "table" then
    pictureUrl = config.url[lang]
  elseif type(config.url) == "string" then
    pictureUrl = config.url
  end
  return pictureUrl
end

function LuckSquare_ShowBackgroundImage()
  local valid = LuckSquare_CheckActivityIsValid()
  local activityData
  if valid == 0 then
    activityData = LuckSquare_GetLastActivity()
  elseif valid == 1 then
    activityData = LuckSquare_GetCurrentActivity()
  elseif valid == 2 then
    activityData = LuckSquare_GetCurrentActivity()
  end
  if activityData and activityData.url and activityData.url ~= "" then
    local pictureUrl = GetLuckSquareBackgroundUrl(activityData)
    if not pictureUrl or pictureUrl == "" then
      return
    end
    local tmpPath = g_download_root .. "lucksquare_" .. ns_advert.func.trimUrlFile(pictureUrl) .. ".tmp"
    local szFilepath = g_download_root .. "lucksquare_" .. ns_advert.func.trimUrlFile(pictureUrl) .. "_"
    if gFunc_isFileExist(tmpPath) then
      gFunc_deleteStdioFile(tmpPath)
    end
    if not gFunc_isFileExist(szFilepath) then
      local function downloadPng_cb()
        gFunc_renameStdioPath(tmpPath, szFilepath)
        
        if gFunc_isFileExist(szFilepath) then
          getglobal("ActivityFrameLuckSquareBkg"):ReleaseTexture(szFilepath)
          getglobal("ActivityFrameLuckSquareBkg"):SetTexture(szFilepath)
        end
      end
      
      ns_http.func.downloadPng(pictureUrl, tmpPath, nil, nil, downloadPng_cb)
    else
      getglobal("ActivityFrameLuckSquareBkg"):ReleaseTexture(szFilepath)
      getglobal("ActivityFrameLuckSquareBkg"):SetTexture(szFilepath)
    end
  end
end

function LuckSquare_ShowActivityDate()
  if ns_luck_square_config.activity_date_switch and ns_luck_square_config.activity_date_switch == 1 then
    local valid = LuckSquare_CheckActivityIsValid()
    getglobal("ActivityFrameLuckSquareDate"):Show()
    local leftTimeText = ""
    if valid == 0 then
      leftTimeText = GetS(70791)
    elseif valid == 1 then
      local curActivity = LuckSquare_GetCurrentActivity()
      if curActivity then
        local end_time = curActivity.end_time
        local leftTime = end_time - AccountManager:getSvrTime()
        if 86400 < leftTime then
          local day = math.floor(leftTime / 86400)
          leftTimeText = GetS(70799) .. GetS(70792, day)
        elseif leftTime < 86400 and 3600 < leftTime then
          local hour = math.floor(leftTime / 3600)
          leftTimeText = GetS(70799) .. GetS(70793, hour)
        elseif leftTime < 3600 and 60 < leftTime then
          local minute = math.floor(leftTime / 60)
          leftTimeText = GetS(70799) .. GetS(70794, minute)
        else
          leftTimeText = GetS(70799) .. GetS(70795, leftTime)
        end
      end
    elseif valid == 2 then
      leftTimeText = GetS(70796)
    end
    getglobal("ActivityFrameLuckSquareDate"):SetText(leftTimeText)
  else
    getglobal("ActivityFrameLuckSquareDate"):Hide()
  end
end

function LuckSquare_OnUpdate()
  if LuckSquare_data and LuckSquare_data.last_flush_energy_time > 0 then
    local time = LuckSquare_data.last_flush_energy_time - AccountManager:getSvrTime()
    local timeFont = getglobal("ActivityFrameLuckSquareStrengthLayerRestTitle")
    if 0 < time then
      timeFont:Show()
      local hour = math.floor(time / 3600)
      local remain = time - hour * 3600
      local minute = math.floor(remain / 60)
      local seconds = remain - minute * 60
      if 0 <= minute and minute < 10 then
        minute = "0" .. minute
      end
      if 0 <= seconds and seconds < 10 then
        seconds = "0" .. seconds
      end
      local text = minute .. ":" .. seconds
      timeFont:SetText(string.format("%s" .. GetS(70660), text))
    else
      timeFont:SetText("00:00" .. GetS(70660))
      LuckSquare_data.energy = math.min(LuckSquare_data.energy + 1, LuckSquare_data.max_energy)
      if LuckSquare_data.energy == LuckSquare_data.max_energy then
        LuckSquare_data.last_flush_energy_time = 0
        timeFont:Hide()
      else
        LuckSquare_data.last_flush_energy_time = LuckSquare_data.energy_flush_time + AccountManager:getSvrTime()
      end
      LuckSquare_UpdateStrengthTitle()
    end
  end
  LuckSquare_ShowActivityDate()
end

function LuckSquarePlayDesc_OnClick()
  GetInst("UIManager"):Open("LuckSquarePlayDesc")
end

function LuckSquare_PlayAd(adposition, callBack, reportEventCallBackTbl)
  local curWatchADType, id = t_ad_data.getWatchADIDAndType(adposition)
  statisticsGameEventNew(1301, id, adposition, "", "", "", GetCurrentCSRoomId())
  if reportEventCallBackTbl.click then
    reportEventCallBackTbl.click()
  end
  
  local function adPlayFinish(data)
    threadpool:wait(0)
    local adPlatform = {platform_id = id}
    AccountManager:ad_finish(data.adPos, adPlatform)
    if reportEventCallBackTbl.ad_complete then
      reportEventCallBackTbl.ad_complete()
    end
    statisticsGameEventNew(1302, id, adposition, "", "", "", "", "", GetCurrentCSRoomId())
    if callBack then
      callBack()
    end
  end
  
  local function failed_callBack()
    t_ad_data.curADCallBack = nil
    t_ad_data.curADFailedCallBack = nil
  end
  
  t_ad_data.curADCallBack = adPlayFinish
  t_ad_data.curADFailedCallBack = failed_callBack
  t_ad_data.curAdCallData = {adPos = adposition}
  local isSuccess = Advertisement:request(curWatchADType, id, adposition)
  if reportEventCallBackTbl.ad_play then
    reportEventCallBackTbl.ad_play()
  end
end

function LuckSquareFreePlayBtn_OnClick(bAd_free_button)
  local valid = LuckSquare_CheckActivityIsValid()
  if valid == 0 then
    ShowGameTipsWithoutFilter(GetS(70797))
    return
  elseif valid == 2 then
    ShowGameTipsWithoutFilter(GetS(70798))
    return
  end
  AD_StandReportEventShow(0, LuckSquare_adposition, true)
  local programID = "LUCK_BOX_START"
  local componentID = "ad_button"
  if bAd_free_button then
    programID = "LACK_STRENGTH_SHOW"
    componentID = "ad_free_button"
  end
  if LuckSquare_data.watch_ad_times < LuckSquare_data.max_watch_ad_times then
    local isLoaded = false
    if IsAdUseNewLogic(LuckSquare_adposition) then
      isLoaded = ad_data_new.getAdLoadStatus(LuckSquare_adposition)
    else
      isLoaded = t_ad_data.getAdLoadStatus(LuckSquare_adposition)
    end
    if isLoaded then
      t_ad_data.positionId = LuckSquare_adposition
      OnReqWatchADLuckSquarePlayAd(LuckSquare_adposition, nil, {
        click = function()
          LuckSquare_ReportEvent(programID, componentID, "click", {
            standby1 = LuckSquare_data.max_watch_ad_times - LuckSquare_data.watch_ad_times
          })
        end,
        ad_play = function()
          LuckSquare_ReportEvent(programID, componentID, "ad_play", {
            standby1 = LuckSquare_data.max_watch_ad_times - LuckSquare_data.watch_ad_times
          })
        end,
        ad_complete = function()
          LuckSquare_ReportEvent(programID, componentID, "ad_complete", {
            standby1 = LuckSquare_data.max_watch_ad_times - LuckSquare_data.watch_ad_times
          })
        end
      })
    else
      ShowGameTips(GetS(4977))
    end
  else
    ShowGameTips(GetS(30120))
  end
end

function LuckSquarePlayBtn_OnClick()
  local valid = LuckSquare_CheckActivityIsValid()
  if valid == 0 then
    ShowGameTipsWithoutFilter(GetS(70797))
    return
  elseif valid == 2 then
    ShowGameTipsWithoutFilter(GetS(70798))
    return
  end
  if 0 < LuckSquare_data.energy then
    LuckSquare_ReportEvent("LUCK_BOX_START", "button", "click")
    LuckSquare_RequestEnterGame(true, 2)
  else
    local function canShowCallBack(result, ad_info)
      if result then
        local function callback(btnName)
          if btnName == "left" then
            LuckSquareFreePlayBtn_OnClick(true)
          end
        end
        
        LuckSquare_ReportEvent("LACK_STRENGTH_SHOW", "-", "view")
        StrengthNotEnoughMsgBox({
          note = GetS(70696),
          title = GetS(70697),
          btnString = GetS(70662),
          callback = callback
        })
      else
        ShowGameTips(GetS(1571))
      end
    end
    
    if IsAdUseNewLogic(LuckSquare_adposition) then
      GetInst("AdService"):IsAdCanShow(LuckSquare_adposition, canShowCallBack)
    else
      canShowCallBack(t_ad_data.canShow(LuckSquare_adposition, nil, true))
    end
  end
end

function LuckSquareContinueBtn_OnClick()
  LuckSquare_ReportEvent("LUCK_BOX_START", "continue_button", "click")
  local valid = LuckSquare_CheckActivityIsValid()
  if valid == 0 then
    ShowGameTipsWithoutFilter(GetS(70797))
    return
  elseif valid == 2 then
    ShowGameTipsWithoutFilter(GetS(70798))
    return
  end
  LuckSquare_EnterGame()
end

function LuckSquare_CheckActivityIsValid()
  local valid = 0
  if ns_luck_square_config.activity and next(ns_luck_square_config.activity) then
    local sortActivity = {}
    for _, value in pairs(ns_luck_square_config.activity) do
      table.insert(sortActivity, value)
    end
    table.sort(sortActivity, function(a, b)
      return a.start_time < b.start_time
    end)
    local count = #sortActivity or 0
    for index, value in ipairs(sortActivity) do
      local start_time = value.start_time
      local end_time = value.end_time
      if start_time and end_time and start_time <= AccountManager:getSvrTime() and end_time >= AccountManager:getSvrTime() then
        valid = 1
      elseif end_time < AccountManager:getSvrTime() and index == count then
        valid = 2
      end
    end
  end
  return valid
end

function LuckSquare_RequestInfo(needshowload)
  getglobal("ActivityFrameLuckSquare"):Hide()
  
  local function get_luck_square_info_CallBack(ret)
    if getglobal("LuckSquareBtn"):IsChecked() then
      ShowLoadLoopFrame(false)
    end
    if ret and ret.ret == 0 and ret.data then
      if getglobal("LuckSquareBtn"):IsChecked() then
        LuckSquare_ReportEvent("LUCK_BOX_START", "-", "view")
        LuckSquare_UpdateUI(ret.data)
      end
    elseif ret then
      ShowGameTips(GetS(ret.ret))
    end
  end
  
  if needshowload then
    ShowLoadLoopFrame(true, "file:activity -- func:LuckSquare_RequestInfo")
  end
  local temp_url = g_http_root .. "miniw/welfare?"
  local reqParams = {
    act = "lucky_block_data"
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  temp_url = temp_url .. paramStr .. "&md5=" .. md5
  ns_http.func.rpc(temp_url, get_luck_square_info_CallBack, nil, nil, false, true)
end

function LuckSquare_RequestEnterGameCB(ret)
  print("LuckSquare_RequestEnterGameCB ret = ", ret)
  if getglobal("LuckSquareBtn"):IsChecked() then
    ShowLoadLoopFrame(false)
  end
  if ret and ret.ret == 0 and ret.data then
    local data = ret.data
    LuckSquare_data.energy = data.energy
    LuckSquare_data.last_flush_energy_time = data.last_flush_time
    LuckSquare_data.layer = 1
    LuckSquare_updateAdEnterGameBtn()
    LuckSquare_UpdateStrengthTitle()
    LuckSquare_CheckGameStatus()
    LuckSquare_EnterGame()
  elseif ret then
    ShowGameTips(GetS(ret.ret))
  end
end

function LuckSquare_RequestEnterGame(needshowload, nType)
  print("LuckSquare_RequestEnterGame nType = ", nType)
  if needshowload then
    ShowLoadLoopFrame(true, "file:activity -- func:LuckSquare_RequestEnterGame")
  end
  local temp_url = g_http_root .. "miniw/welfare?"
  local reqParams = {
    act = "lucky_block_enter",
    type = nType
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  temp_url = temp_url .. paramStr .. "&md5=" .. md5
  ns_http.func.rpc(temp_url, LuckSquare_RequestEnterGameCB, nil, nil, false, true)
end

function LuckSquare_UpdateStrengthTitle()
  local strengthTitle = getglobal("ActivityFrameLuckSquareStrengthLayerTitle")
  strengthTitle:SetText(string.format("%d/%d", LuckSquare_data.energy, LuckSquare_data.max_energy))
end

function LuckSquare_EnterGame()
  GetInst("UIManager"):Close("LuckSquareGame")
  GetInst("UIManager"):Open("LuckSquareGame", LuckSquare_data)
  LuckSquare_ReportEvent("LUCK_BOX_GAMEING", "-", "view")
end

function LuckSquare_CheckGameStatus()
  if LuckSquare_data.layer > 0 then
    getglobal("ActivityFrameLuckSquareFreePlayBtn"):Hide()
    getglobal("ActivityFrameLuckSquarePlayBtn"):Hide()
    getglobal("ActivityFrameLuckSquareContinueBtn"):Show()
  else
    getglobal("ActivityFrameLuckSquarePlayBtn"):Show()
    getglobal("ActivityFrameLuckSquareContinueBtn"):Hide()
    getglobal("ActivityFrameLuckSquareFreePlayBtn"):Hide()
    local isLoaded = false
    if IsAdUseNewLogic(LuckSquare_adposition) then
      isLoaded = ad_data_new.getAdLoadStatus(LuckSquare_adposition)
    else
      isLoaded = t_ad_data.getAdLoadStatus(LuckSquare_adposition)
    end
    if not isLoaded or GetClientInfo():isPC() then
      return
    end
    if IsAdUseNewLogic(LuckSquare_adposition) then
      GetInst("AdService"):IsAdCanShow(LuckSquare_adposition, function(result, ad_info)
        if result then
          getglobal("ActivityFrameLuckSquareFreePlayBtn"):Show()
          AD_StandReportEventShow(0, LuckSquare_adposition)
        end
      end)
    elseif t_ad_data.canShow(LuckSquare_adposition, nil, true) then
      getglobal("ActivityFrameLuckSquareFreePlayBtn"):Show()
      AD_StandReportEventShow(0, LuckSquare_adposition)
    end
  end
end

function LuckSquare_updateAdEnterGameBtn()
  local freePlayBtnText = getglobal("ActivityFrameLuckSquareFreePlayBtnText")
  freePlayBtnText:SetText(GetS(70662))
end

function LuckSquare_UpdateUI(ret)
  getglobal("ActivityFrameLuckSquare"):Show()
  getglobal("ActivityFrameLuckSquareStrengthLayerRestTitle"):Hide()
  LuckSquare_data = ret
  LuckSquare_data.max_energy = ns_luck_square_config.max_energy
  LuckSquare_data.max_watch_ad_times = ns_luck_square_config.max_watch_ad_times
  LuckSquare_data.energy_flush_time = ns_luck_square_config.energy_flush_time
  local curWatchADType, id
  if IsAdUseNewLogic(LuckSquare_adposition) then
    curWatchADType, id = GetInst("AdService"):GetAdTypeByAdId(LuckSquare_adposition)
  else
    curWatchADType, id = t_ad_data.getWatchADIDAndType(LuckSquare_adposition)
  end
  statisticsGameEventNew(1300, id or "", LuckSquare_adposition, "", "", "", GetCurrentCSRoomId())
  LuckSquare_updateAdEnterGameBtn()
  LuckSquare_UpdateStrengthTitle()
  LuckSquare_CheckGameStatus()
  LuckSquare_ShowBackgroundImage()
end

function GetGameRewardFrame()
  return GameRewardFrame
end

function SetGameRewardFrame(value)
  GameRewardFrame = value
end

function GetGiftList()
  return TS_giftList
end

function GetExchangeInfo()
  return gExchangeInfo
end

function GetexchangeItemIndex()
  return exchangeItemIndex
end

function SetExchangeItemIndex(index)
  exchangeItemIndex = index
end

function GetShareBeanRewards()
  return ShareBeanRewards
end

function GetT_RewardItems()
  return T_RewardItems
end

function SetShareBeanRewards(data)
  ShareBeanRewards = data
end
