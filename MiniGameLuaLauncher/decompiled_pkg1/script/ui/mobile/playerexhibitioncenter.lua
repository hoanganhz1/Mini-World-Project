local PEC_MaxMaps = 20
local PEC_CollectMaxMaps = 100
local PEC_ConnoisseurMaxMaps = 100
PEC_FromJumpFrameName = ""
local PEC_JumpToFrameName = ""
local PEC_DynamicJumpOut = false
local statisticsType = 1
local IsAchieveNeedInit = true
local IsFirstShowSkinModel = false
local VIP_ICON_WIDTH = 22
local redDotListenerKeys = {}
local isPlayingSkinModelMusic = false
t_exhibition = {
  returnFlag = 0,
  is_three_version = false,
  uin = nil,
  isHost = true,
  retPool = {},
  net_ok = false,
  self_data_dirty = false,
  close_upload = 1,
  black = 0,
  playerinfo = {},
  closeCallBackFunc = nil,
  mood_icon = "",
  mood_icon_select = "",
  mood_icon_last = "",
  mood_text = "",
  mood_text_select = "",
  head_frame_read_cache = 0,
  head_max = 102,
  head_select = {},
  headIndexFile = "",
  head_select_type = 1,
  upload_photo_index = 0,
  add_photo_index = 0,
  head_unlock = 0,
  gender_select = 0,
  first_ui = 1,
  first_ui_select = 1,
  open_comment = 1,
  open_comment_select = 1,
  auth_rep = 2,
  auth_see = 0,
  auth_skin = 0,
  curBodyInfo = {bodyType = 0, bodyId = 0},
  has_requested = {},
  uin_to_profile_black_stat = {},
  isThreeVerOpen = function(self)
    return self.is_three_version
  end,
  parseSwitch = function(self)
    local realSwitch = false
    print("parseSwitch start!")
    print("parseSwitch config!")
    realSwitch = self:parseVersionSwitch()
    self.is_three_version = realSwitch
    print("ParseSwitch realSwitch", realSwitch)
  end,
  parseVersionSwitch = function(self)
    print("ns_version.profile_revision ", ns_version.profile_revision)
    if not ns_version.profile_revision then
      return false
    end
    return check_apiid_ver_conditions(ns_version.profile_revision.switch)
  end,
  getUiName = function(self)
    local uiName = "PlayerExhibitionCenter"
    return uiName
  end,
  getMoodUiName = function(self)
    local uiName = "MoodPublishFrame"
    return uiName
  end,
  getModelViewUiName = function(self)
    local uiName = "PlayerExhibitionCenterModeViewRoleView"
    return uiName
  end,
  NewStandReport = function(self, cID, oID, evCode, evTb)
    if self:isThreeVerOpen() then
      standReportEvent("7", cID, oID, evCode, evTb)
    end
  end,
  init = function(uin)
    if uin < 1000 or uin >= ns_const.__INT32__ then
      return
    end
    t_ExhibitionCenter:initTab()
    t_exhibition.uin = uin
    t_exhibition.net_ok = false
    local achieveCanShow = UIAchievementMgr:AchieveModuleCanShow()
    if achieveCanShow then
      UIAchievementMgr:GetRedTagState(t_exhibition.uin)
    else
      getglobal("ExhibitionInfoPage4"):Hide()
    end
    local cardTb = {
      {
        "PERSONAL_INFO_TOP",
        "PERSONAL_INFO_CONTAINER"
      },
      {
        "PLAYER_INFO_TOP",
        "PLAYER_INFO_CONTAINER"
      }
    }
    local compTb = {
      {
        "page",
        "Help",
        "Close"
      },
      {
        "-",
        "HomePageContent",
        "MapContent",
        "UpdatesContent",
        "MedalContent"
      }
    }
    local isMy = 1
    if uin ~= AccountManager:getUin() then
      isMy = 2
    end
    for index, cardid in ipairs(cardTb[isMy]) do
      for _, compid in ipairs(compTb[index]) do
        local tempTb
        if isMy == 2 and index == 1 and compid == "page" then
          tempTb = {
            standby3 = tostring(uin)
          }
        end
        standReportEvent(isMy == 1 and "7" or "43", cardid, compid, "view", tempTb)
      end
    end
    if uin == AccountManager:getUin() then
      t_exhibition.isHost = true
      statisticsType = 0
      standReportEvent("7", "PERSONAL_INFO_CONTAINER", "Settings", "view")
      ZoneGetRepandSeeAuthState()
      ZoneGetPlayerProfile()
      ArchievementGetInstance().func:checkStoreInfo()
      ArchievementGetInstance().func:checkHandbookCount()
      ArchievementGetInstance().func:checkTotalAdd_OnlyReport()
      ArchievementGetInstance().func:checkLoginCount()
    else
      t_exhibition.isHost = false
      statisticsGameEvent(701, "%s", "OnClick", "%lls", "PlayerCenterEnterBtn")
      statisticsType = 1
      standReportEvent("43", "PLAYER_INFO_TOP", "Report", "view")
    end
    statisticsGameEvent(705, "%d", statisticsType)
    ZoneDynamicInit(uin)
    PEC_GetPlayerProfileByUin(t_exhibition.uin)
    if CanAddUinAsFriend(t_exhibition.uin) and CanFollowPlayer(t_exhibition.uin) then
      statisticsGameEvent(709, "%%lls", "EnterPlayerCenterNotAttention")
    elseif CanAddUinAsFriend(t_exhibition.uin) then
      statisticsGameEvent(708, "%%lls", "EnterPlayerCenterNotFriends")
    end
    if t_exhibition.isHost then
      MapDownloadReportMgr:SetPlayerCenterType(ReportDefine.PlayerCenterDefine.Oneself)
    else
      MapDownloadReportMgr:SetPlayerCenterType(ReportDefine.PlayerCenterDefine.Others)
    end
    t_exhibition:ShowOrHideUI(t_exhibition.isHost)
    t_exhibition:ShowHideVersionUIBefore(t_exhibition.isHost)
  end,
  ShowOrHideUI = function(self, isHost)
    print("ShowOrHideUI:", isHost)
    local uiName = t_exhibition:getUiName()
    local mapBtn1Name = getglobal("ExhibitionMapFrameTabsTab1Name")
    local mapBtn2Name = getglobal("ExhibitionMapFrameTabsTab2Name")
    local mapBtn3Name = getglobal("ExhibitionMapFrameTabsTab3Name")
    local dynamicBtn1Name = getglobal("DynamicHandleFrameTabBtn1Name")
    local dynamicBtn2 = getglobal("DynamicHandleFrameTabBtn2")
    local dynamicBtn3 = getglobal("DynamicHandleFrameTabBtn3")
    local publishDynamic = getglobal("DynamicHandleFramePublishBtn")
    local myServer = getglobal("PlayerExhibitionCenterLeftTabMyServer")
    local network = getglobal(uiName .. "work")
    local reportBtn = getglobal(uiName .. "ReportBtn")
    local setBtn = getglobal(uiName .. "SetBtn")
    local moodBtn = getglobal(uiName .. "MoodBtn")
    if isHost then
      print("\230\159\165\231\156\139\232\135\170\229\183\177\231\154\132\228\184\170\228\186\186\228\184\173\229\191\131:")
      mapBtn1Name:SetText(GetS(20654))
      mapBtn2Name:SetText(GetS(20655))
      mapBtn3Name:SetText(GetS(1262))
      dynamicBtn1Name:SetText(GetS(20525))
      dynamicBtn2:Show()
      dynamicBtn3:Show()
      publishDynamic:Show()
      reportBtn:Hide()
      setBtn:Show()
      moodBtn:Show()
      if myServer then
        if GetInst("GameHallDataManager") and GetInst("GameHallDataManager").CheckSupport and GetInst("GameHallDataManager"):CheckSupport() then
          myServer:Show()
        else
          myServer:Hide()
        end
        if GetInst("MainV2Config"):isUseMainV2() then
          myServer:Hide()
        end
      end
    else
      print("\230\159\165\231\156\139\229\136\171\228\186\186\231\154\132\228\184\170\228\186\186\228\184\173\229\191\131:")
      mapBtn1Name:SetText(GetS(20656))
      mapBtn2Name:SetText(GetS(20657))
      mapBtn3Name:SetText(GetS(1262))
      dynamicBtn1Name:SetText(GetS(20653))
      dynamicBtn2:Hide()
      dynamicBtn3:Hide()
      publishDynamic:Hide()
      reportBtn:Show()
      setBtn:Hide()
      moodBtn:Hide()
      network:SetPoint("left", uiName, "topleft", 1100, 30)
      myServer:Hide()
    end
  end,
  ShowHideVersionUIBefore = function(self, isHost)
    print("ShowHideVersionUIBefore:", isHost)
    local uiName = t_exhibition:getUiName()
    local ui_friendNum = getglobal(uiName .. "FriendNum")
    local ui_rewardNum = getglobal(uiName .. "RewardNum")
    local ui_focusNum = getglobal(uiName .. "FocusNum")
    local ui_hotNum = getglobal(uiName .. "HotNum")
    local moodFrame = getglobal(uiName .. "MoodFrame")
    local rotateView = getglobal(uiName .. "RotateView")
    local lockBtn = getglobal(uiName .. "LockBtn")
    local divider = getglobal(uiName .. "Divider")
    local network = getglobal(uiName .. "work")
    local setBtn = getglobal(uiName .. "SetBtn")
    local moodBtn = getglobal(uiName .. "MoodBtn")
    local modeView = getglobal(uiName .. "ModeView")
    local newSetBtn = getglobal(uiName .. "NewSetting")
    local ExhibitionInfo = getglobal("ExhibitionInfo")
    lockBtn:Hide()
    if t_exhibition:isThreeVerOpen() then
      ExhibitionInfo:Hide()
      network:Hide()
      setBtn:Hide()
      ui_rewardNum:Hide()
      ui_friendNum:Show()
      ui_focusNum:Show()
      ui_hotNum:Show()
      moodFrame:Hide()
      divider:Hide()
      moodBtn:Hide()
      modeView:SetPoint("bottomleft", uiName, "bottomleft", 235, 60)
      rotateView:SetPoint("bottom", modeView:GetName(), "bottom", 0, -130)
      moodBtn:SetPoint("topright", rotateView:GetName(), "bottom", -45, 6)
      if isHost then
        newSetBtn:Show()
      else
        newSetBtn:Hide()
      end
    end
  end,
  ShowHideVersionUIEnd = function(self, isHost)
    print("ShowHideVersionUIEnd:", isHost)
    local uiName = t_exhibition:getUiName()
    local ui_lock = getglobal(uiName .. "LockBtn")
    local ui_mood = getglobal(uiName .. "MoodBtn")
    if isHost then
      ui_lock:Show()
      ui_mood:Show()
      local apiid = GetClientInfo():GetAppId()
      local env = GetIWorldConfig():getGameData("game_env")
      repeat
        break -- pseudo-goto
      until true
      if 999 == apiid and 1 == env then
        ui_lock:Show()
      else
        ui_lock:Hide()
      end
      ZoneSetLockIconState()
    else
      ui_lock:Hide()
      ui_mood:Hide()
    end
  end,
  isLookSelf = function(self)
    return self.uin == AccountManager:getUin()
  end,
  setRetToPool = function(ret)
    if ret and t_exhibition.uin then
      t_exhibition.retPool[t_exhibition.uin] = ret
    end
  end,
  setRetToPoolByUin = function(ret, uin)
    if ret and uin then
      t_exhibition.retPool[uin] = ret
    end
  end,
  getRetFromPool = function(uin)
    if uin and t_exhibition.retPool and t_exhibition.retPool[uin] then
      return t_exhibition.retPool[uin]
    else
      Log("get ret by uin is fail :getRetFromPool()")
      return nil
    end
  end,
  getPlayerInfo = function()
    if t_exhibition.playerinfo then
      return t_exhibition.playerinfo
    else
      Log("get player info fail :getPlayerInfo()")
      return nil
    end
  end,
  clearMapInfo = function()
  end
}

function gPCE_IsNeedReturn()
  return t_exhibition.returnFlag ~= 0
end

function gPCE_SetReturnFlag(flag)
  print("[\228\184\170\228\186\186\228\184\173\229\191\131]\232\174\190\231\189\174\232\191\148\229\155\158\230\160\135\232\174\176\228\189\141 flag=", flag)
  t_exhibition.returnFlag = flag
end

t_ExhibitionCenter = {
  selectMap = 1,
  uploadPhotoId = -1,
  photoPraiseIndex = 1,
  photoMax = 30,
  offsetY = 0,
  define = {
    tabHome = 1,
    tabMap = 2,
    tabDynamic = 3,
    tabWardrobe = 4,
    tabWareHouse = 5,
    tabMiniShow = 6,
    tabPhoto = 7,
    tabStudio = 8,
    tabAchievement = 9
  },
  init = function(self)
    self.photoFileList = {}
    self.Photoinfo = {}
    self.photoServerIndex = {}
    self.defaultSelect = self.define.tabHome
    self.curSelectTabID = self.define.tabHome
    self.tab = {
      {
        title = "20524",
        pageName = "ExhibitionInfoPage1",
        moreBtn_OnClick = ExhibitionInfoPage1MoreBtn_OnClick
      },
      {
        title = "20525",
        pageName = "ExhibitionInfoPage2",
        moreBtn_OnClick = ExhibitionInfoPage2MoreBtn_OnClick
      },
      {
        title = "20526",
        pageName = "ExhibitionInfoPage3",
        moreBtn_OnClick = nil
      },
      {
        title = "20593",
        pageName = "ExhibitionInfoPage4",
        moreBtn_OnClick = nil
      }
    }
    self:initTab()
  end,
  initTab = function(self)
    if t_exhibition:isThreeVerOpen() then
      self.leftTabs = {
        ID = {
          self.define.tabHome,
          self.define.tabMap,
          self.define.tabDynamic,
          self.define.tabWardrobe,
          self.define.tabWareHouse,
          self.define.tabMiniShow,
          self.define.tabPhoto,
          self.define.tabStudio
        },
        nameID = {
          "3859",
          "20524",
          "20525",
          "110084",
          "3056",
          "110085",
          "20526",
          "60015"
        },
        pageName = {
          "",
          "ExhibitionMapFrame",
          "DynamicHandleFrame",
          "",
          "",
          "",
          "ExhibitionInfoPage3",
          ""
        },
        mvcCtrl = {
          "",
          "",
          "",
          "NewPlayerCenterWardrobe",
          "ShopWarehouse",
          "NewPlayerCenterMiniShow",
          "",
          ""
        },
        iconRes = {
          "ui/mobile/texture0/miniwork.xml",
          "ui/mobile/texture0/miniwork.xml",
          "ui/mobile/texture0/playercenter.xml",
          "ui/mobile/texture0/miniwork.xml",
          "ui/mobile/texture0/miniwork.xml",
          "ui/mobile/texture0/miniwork.xml",
          "ui/mobile/texture0/playercenter.xml",
          "ui/mobile/texture0/playercenter.xml"
        },
        iconUv = {
          "icon_home_tab",
          "icon_map_tab",
          "icon_track_tab",
          "icon_wardrobe_tab",
          "icon_warehouse_tab",
          "icon_show_tab",
          "icon_album_tab",
          "icon_album_tab"
        }
      }
    else
      self.leftTabs = {
        ID = {
          self.define.tabHome,
          self.define.tabMap,
          self.define.tabDynamic,
          self.define.tabAchievement,
          self.define.tabPhoto,
          self.define.tabStudio
        },
        nameID = {
          "3859",
          "20524",
          "20525",
          "20593",
          "20526",
          "60015"
        },
        pageName = {
          "",
          "ExhibitionMapFrame",
          "DynamicHandleFrame",
          "ExhibitionInfoPage4",
          "ExhibitionInfoPage3",
          ""
        },
        mvcCtrl = {
          "",
          "",
          "",
          "",
          "",
          ""
        },
        iconRes = {
          "ui/mobile/texture0/miniwork.xml",
          "ui/mobile/texture0/miniwork.xml",
          "ui/mobile/texture0/playercenter.xml",
          "ui/mobile/texture0/playercenter.xml",
          "ui/mobile/texture0/playercenter.xml",
          "ui/mobile/texture0/miniwork.xml"
        },
        iconUv = {
          "icon_home_tab",
          "icon_map_tab",
          "icon_track_tab",
          "icon_album_tab",
          "icon_album_tab",
          "icon_studio_tab"
        }
      }
    end
  end,
  getLeftShowCfgs = function(self, host, bThreeVersion)
    local showCfgs = {}
    showCfgs[self.define.tabHome] = true
    showCfgs[self.define.tabMap] = true
    showCfgs[self.define.tabDynamic] = true
    if host then
      if bThreeVersion then
        showCfgs[self.define.tabWareHouse] = true
        showCfgs[self.define.tabMiniShow] = true
      else
        showCfgs[self.define.tabAchievement] = true
      end
      local b_develop = ScriptSupportFunc:checkIsDeveloper()
      if host and GetInst("WorkSpaceDataManager"):isOpen() and b_develop then
        showCfgs[self.define.tabStudio] = true
      end
    elseif bThreeVersion then
      showCfgs[self.define.tabMiniShow] = true
    else
      showCfgs[self.define.tabAchievement] = true
    end
    return showCfgs
  end,
  getPhotoInfo = function()
    if t_ExhibitionCenter.Photoinfo then
      return t_ExhibitionCenter.Photoinfo
    else
      Log("get Photoinfo is fail :getPhotoInfo()")
      return
    end
  end,
  getPhotoFileList = function()
    if t_ExhibitionCenter.photoFileList then
      return t_ExhibitionCenter.photoFileList
    else
      Log("get photoFileList is fail :getPhotoFileList()")
      return
    end
  end,
  reset = function()
    t_ExhibitionCenter.selectMap = 1
    t_ExhibitionCenter.curSelectTabID = t_ExhibitionCenter.define.tabHome
    t_ExhibitionCenter.photoPraiseIndex = 1
    t_ExhibitionCenter.photoFileList = {}
  end
}
t_exhibitionMap = {
  defaultSelect = 1,
  curSelectTab = 1,
  curSelectMapIndex = 1,
  isExpert = false,
  tab = {
    {
      title = "1263",
      maplist = {}
    },
    {
      title = "897",
      maplist = {}
    },
    {
      title = "1262",
      maplist = {}
    }
  },
  recommendList = {},
  collectList = {},
  evaluateList = {},
  thumbMapList = {},
  mapTop = {maptype = -1},
  getTabInfo = function(index)
    if type(index) ~= "number" and index <= 0 then
      Log("index is not expected :getTabInfo()")
      return
    end
    if t_exhibitionMap and t_exhibitionMap.tab[index] then
      return t_exhibitionMap.tab[index]
    end
  end,
  cancelCollect = function(owid)
    owid = CurArchiveMap.owid or owid
    local mapList = t_exhibitionMap.tab[2].maplist
    if mapList then
      for k, v in pairs(mapList) do
        if v.owid == owid then
          table.remove(mapList, k)
          break
        end
      end
    end
    local thumbMapList = t_exhibitionMap.thumbMapList
    if thumbMapList then
      for k, v in pairs(thumbMapList) do
        if v.owid == owid then
          table.remove(thumbMapList, k)
          break
        end
      end
    end
    PEC_MapTabState(t_exhibitionMap.curSelectTab)
    PEC_ExhibitionMapArchiveSwitch(t_exhibitionMap.curSelectTab)
    local btn_edit = getglobal("ExhibitionMapFrameEditFrame")
    if btn_edit and btn_edit:IsShown() then
      btn_edit:Hide()
    end
    PEC_GetMapRospond()
  end,
  clearMap = function()
    t_exhibitionMap.isExpert = false
    for i = 1, #t_exhibitionMap.tab do
      t_exhibitionMap.tab[i].maplist = {}
    end
    t_exhibitionMap.recommendList = {}
    t_exhibitionMap.collectList = {}
    t_exhibitionMap.evaluateList = {}
    t_exhibitionMap.thumbMapList = {}
    t_exhibitionMap.mapTop = {maptype = -1}
  end,
  getCurSelectMap = function()
    local id = t_exhibitionMap.curSelectMapIndex
    local map = t_exhibitionMap.tab[t_exhibitionMap.curSelectTab].maplist[id]
    if map then
      return map
    else
      Log("get map is false:getCurSelectMap()")
      return nil
    end
  end
}
local t_frameInfo = {
  uin = "",
  tab = -1,
  isMapFrameShow = false,
  mapTab = -1,
  mapIndex = -1,
  isMapTipsFrame = flase,
  reset = function(self)
    self.uin = ""
    self.tab = -1
    self.isMapFrameShow = false
    self.mapTab = -1
    self.mapIndex = -1
    self.isMapTispFrame = flase
  end
}

function t_exhibition:CheckProfileBlackStat(uin)
  uin = uin or self.uin
  uin = uin and tonumber(uin)
  if not uin then
    return false
  end
  local black_stat
  if self.uin_to_profile_black_stat and self.uin_to_profile_black_stat[uin] then
    black_stat = self.uin_to_profile_black_stat[uin]
  elseif not self.has_requested[uin] then
    self.has_requested[uin] = true
    threadpool:work(function()
      function onResponseGetProfile(ret, user_data)
        if IsMyFriend(uin) and ret and ret.profile and ret.profile._t_ and ret.profile.uin and ret.profile.RoleInfo then
          if ret._from_local_ then
            print("friend_profile from_local")
          else
            print("friend_profile save_cache")
            ret._t_save_ = getServerNow()
            setkv("data", ret, "friend_profile_" .. ret.profile.uin, 101)
          end
        end
        local t_exhibition = t_exhibition
        t_exhibition.has_requested = t_exhibition.has_requested or {}
        t_exhibition.has_requested[uin] = false
        t_exhibition.uin_to_profile_black_stat = t_exhibition.uin_to_profile_black_stat or {}
        t_exhibition.uin_to_profile_black_stat[uin] = ret and ret.profile and ret.profile.black_stat or 0
        t_exhibition.retPool[uin] = ret
      end
      
      t_exhibition:GetPlayerProfileByUin(uin, onResponseGetProfile)
    end)
  end
  return black_stat and (black_stat == 1 or black_stat == 2)
end

function t_exhibition:CheckOtherProfileBlackStat(uin)
  uin = uin or self.uin
  uin = uin and tonumber(uin)
  return uin and AccountManager:getUin() ~= uin and self:CheckProfileBlackStat(uin)
end

function t_exhibition:GetPlayerProfileByUin(uin, callback, ext_callback)
  print("GetPlayerProfileByUin:" .. uin)
  if (uin < 1000 or uin >= ns_const.__INT32__) and ext_callback then
    ext_callback({ret = 1})
    return
  end
  local t_exhibition = self
  if t_exhibition.net_ok and t_exhibition.retPool and t_exhibition.retPool[uin] then
    Log("find cache for " .. uin)
    if t_exhibition.isHost and t_exhibition.self_data_dirty then
      Log("111:")
      t_exhibition.self_data_dirty = false
    elseif callback then
      Log("222:")
      callback(t_exhibition.retPool[uin], {callback = ext_callback})
      return
    end
  elseif IsMyFriend(uin) then
    local data_ = getkv("data", "friend_profile_" .. uin, 101)
    print("friend_profile getkv" .. uin)
    if data_ and data_.profile and data_.profile._t_ then
      local now_ = getServerNow()
      if math.abs(now_ - data_.profile._t_) < 1728000 then
        print("friend_profile active player")
      else
        print("friend_profile no-active player")
        if data_._t_save_ and math.abs(now_ - data_._t_save_) < 604800 then
          print("friend_profile no-active player, cache less 7 day ")
          data_._from_local_ = 1
          callback(data_, {callback = ext_callback})
          return
        else
          print("friend_profile no-active player, cache exceed 7 day ")
        end
      end
    else
      print("friend_profile no cache file or data")
    end
  end
  Log("333:")
  local url_ = g_http_root_map .. "miniw/profile?act=getProfile&op_uin=" .. uin .. "&pop=1" .. "&" .. http_getS1Map()
  Log(url_)
  ns_http.func.rpc(url_, callback, {callback = ext_callback}, nil, true)
end

function PEC_GetPlayerProfileByUin(uin, ext_callback)
  t_exhibition.head_unlock = 0
  t_exhibition:GetPlayerProfileByUin(uin, PEC_GetPlayerProfileByUin_cb, ext_callback)
end

function PEC_GetPlayerProfileByUin_cb(ret, user_data)
  print("PEC_GetPlayerProfileByUin_cb:")
  if user_data and user_data.callback then
    user_data.callback(ret)
  end
  local t_exhibition = t_exhibition
  if ret and ret.ret then
    print("ret ok:")
    if ret.ret == 1 then
      ShowGameTips(GetS(3272), 3)
      return
    elseif ret.ret == 404 then
    end
    t_exhibition.close_upload = ret.close_upload or 1
    t_exhibition.setRetToPool(ret)
    t_exhibition.net_ok = true
    local profile = ret.profile
    if profile then
      print("profile", profile)
      local playerInfo = {}
      playerInfo.gender = profile.gender or 0
      playerInfo.head_frame_id = profile.head_frame_id or 1
      playerInfo.head_unlock = profile.head_unlock or 0
      t_exhibition.head_unlock = profile.head_unlock or 0
      playerInfo.head_frames = profile.head_frames or {}
      playerInfo.head_frames_temp = profile.head_frames_temp or {}
      t_exhibition.first_ui = profile.first_ui or 1
      t_exhibition.open_comment = profile.open_comment or 1
      if profile.is_zhubo == 1 and not playerInfo.head_frames[20210] then
        playerInfo.head_frames[20210] = {
          t = os.time()
        }
      end
      if profile.RoleInfo then
        playerInfo.NickName = profile.RoleInfo.NickName or ""
        playerInfo.SkinID = profile.RoleInfo.SkinID or 0
        playerInfo.Model = profile.RoleInfo.Model or 0
        playerInfo.HasAvatar = profile.RoleInfo.HasAvatar or 0
        if 0 >= playerInfo.Model then
          playerInfo.Model = 2
        end
      end
      playerInfo.expert = profile.expert or nil
      playerInfo.friend_count = 0
      playerInfo.attention_count = 0
      playerInfo.popularity_count = 0
      if profile.relation then
        playerInfo.friend_count = (profile.relation.friend_eachother or 0) + (profile.relation.friend_oneway or 0)
        playerInfo.attention_count = profile.relation.friend_beattention or 0
      end
      playerInfo.popularity_count = ret.popularity or 0
      if profile.header and profile.header.url then
        if profile.uin and AccountManager:getUin() ~= profile.uin and profile.black_stat and (profile.black_stat == 1 or profile.black_stat == 2) then
          playerInfo.headIndexFile = "ui/snap_jubao.png"
          playerInfo.head_url = nil
        else
          playerInfo.head_checked = profile.header.checked or 0
          if playerInfo.head_checked == 2 then
            playerInfo.head_url = "f"
          else
            playerInfo.head_url = profile.header.url
          end
        end
        PEC_SetPlayerHeadFile(playerInfo)
      elseif playerInfo.Model and playerInfo.SkinID then
        playerInfo.head_url = ""
        if profile.uin and AccountManager:getUin() ~= profile.uin and profile.black_stat and (profile.black_stat == 1 or profile.black_stat == 2) then
          playerInfo.headIndexFile = "ui/snap_jubao.png"
        elseif t_exhibition.isHost then
          playerInfo.headIndexFile = "ui/roleicons/" .. GetHeadIconIndex() .. ".png"
        else
          playerInfo.headIndexFile = "ui/roleicons/" .. GetHeadIconIndex(playerInfo.Model, playerInfo.SkinID) .. ".png"
        end
        PEC_SetPlayerHeadFile(playerInfo)
      end
      if profile.tips and profile.tips.total then
        playerInfo.tips = profile.tips or {}
      end
      print("PlayerCenter_SetMood:")
      t_exhibition.mood_icon = profile.mood_icon
      t_exhibition.mood_icon_select = t_exhibition.mood_icon or "A100"
      t_exhibition.mood_text = unescape(profile.mood_text)
      PlayerCenter_SetMood(profile.mood_icon, t_exhibition.mood_text)
      t_exhibition.playerinfo = playerInfo
      threadpool:work(function()
        if getglobal("PlayerExhibitionCenter"):IsShown() then
          PEC_ShowPlayerInfo()
        end
      end)
      local PhotoInfo = {}
      PhotoInfo.photo_unlock = profile.photo_unlock or 3
      t_ExhibitionCenter.photoServerIndex = {}
      local photo_index = 0
      if profile.photo then
        for k, v in pairs(profile.photo) do
          if v then
            photo_index = photo_index + 1
            table.insert(t_ExhibitionCenter.photoServerIndex, k)
            table.insert(t_ExhibitionCenter.photoFileList, photo_index, v)
          end
        end
      end
      for i = 1, t_ExhibitionCenter.photoMax do
        if t_ExhibitionCenter.photoFileList[i] then
          t_ExhibitionCenter.photoFileList[i].filename = g_photo_root .. getHttpUrlLastPart(t_ExhibitionCenter.photoFileList[i].url)
        end
      end
      t_ExhibitionCenter.Photoinfo = PhotoInfo
      t_ExhibitionCenter.defaultSelect = profile.first_ui or t_ExhibitionCenter.define.tabHome
      t_exhibition.black = profile.black or 0
      if not PEC_SetBlackShow(t_exhibition.black) then
        PEC_GetPlayerMapByUin(t_exhibition.uin, 1, 1, true)
      end
      local uin = t_exhibition.uin
      local myUin = AccountManager:getUin()
      print("***Archievement report:profile_cb: uin = ", uin, ", myUin = ", myUin)
      if profile and ret.profile.uin == myUin then
        print("Archievement report:profile_cb: uin = ", uin)
        ArchievementGetInstance().func:checkFriendInfo(playerInfo.friend_count, playerInfo.attention_count, playerInfo.expert)
        ArchievementGetInstance().func:checkRealname()
      else
        NewBattlePassEventOnTrigger("visitplayerCenter")
      end
    end
  else
    Log("ret is nil:PEC_GetPlayerProfileByUin_cb()")
  end
end

function PEC_GetPlayerMapByUin(target_uin, mome2, map_top, notuse_cache)
  if not CheckUin() then
    return
  end
  local uu_ = tonumber(target_uin) or 0
  if uu_ < 1000 or uu_ >= ns_const.__INT32__ then
    ShowGameTips(GetS(6351), 3)
    return
  end
  target_uin = getLongUin(target_uin)
  t_exhibitionMap.clearMap()
  ShowLoadLoopFrame(true, "file:PlayerExhibitionCenter -- func:PEC_GetPlayerMapByUin")
  if g_HttpMergeData.search_user_maps and g_HttpMergeData.search_user_maps[target_uin] and g_HttpMergeData.search_user_maps[target_uin].data and not notuse_cache then
    if type(g_HttpMergeData.search_user_maps[target_uin].data) == "string" then
      g_HttpMergeData.search_user_maps[target_uin].data = safe_string2table(g_HttpMergeData.search_user_maps[target_uin].data)
    end
    PEC_RespGetPlayerMapByUin(g_HttpMergeData.search_user_maps[target_uin].data, target_uin, true)
  else
    local url = mapservice.getserver() .. "/miniw/map/?act=search_user_maps&get_memo2=" .. mome2 .. "&map_top=" .. map_top .. "&op_uin=" .. target_uin
    url = UrlAddAuth(url)
    ns_http.func.rpc(url, PEC_RespGetPlayerMapByUin, target_uin, nil, true)
  end
  return true
end

function PEC_RespGetPlayerMapByUin(ret, uin, usecache)
  ShowLoadLoopFrame(false)
  if CheckHttpRpcRet(ret) == false then
    return
  end
  if not usecache then
    if not g_HttpMergeData.search_user_maps then
      g_HttpMergeData.search_user_maps = {}
    end
    if not g_HttpMergeData.search_user_maps[uin] then
      g_HttpMergeData.search_user_maps[uin] = {}
    end
    g_HttpMergeData.search_user_maps[uin].data = ret
    g_HttpMergeData.search_user_maps[uin].time = os.time()
  end
  if ret.urls then
    SetMapServers(ret.urls)
  end
  if ret.map_info_list then
    for owid, src in pairs(ret.map_info_list) do
      if BreakLawMapControl:VerifyMapID(owid) ~= 2 then
        local map = CreateMapInfoFromHttpResp(src, src.push_comments, src.push_up3, owid)
        map.owid = owid
        UpdateMapInfoFromHttpRespComment(map, src.comment)
        if ret.map_top and map.author_uin ~= t_exhibition.uin and ret.map_top == owid then
        elseif ret.map_top == owid then
          table.insert(t_exhibitionMap.tab[1].maplist, 1, map)
        else
          table.insert(t_exhibitionMap.tab[1].maplist, map)
        end
      end
    end
  end
  if ret.map_top then
    t_exhibitionMap.mapTop.owid = ret.map_top
  end
  if ret.memo2_list then
    t_exhibitionMap.recommendList = ret.memo2_list
  end
  if ret.collect_list then
    for k, v in pairs(ret.collect_list) do
      table.insert(t_exhibitionMap.collectList, v.fn)
    end
  end
  if ret.expert and ret.expert.stat == 2 then
    t_exhibitionMap.isExpert = true
    if ret.expert.push_list then
      t_exhibitionMap.evaluateList = ret.expert.push_list
    end
  end
  t_exhibitionMap.thumbMapList = {}
  for i = 1, #t_exhibitionMap.tab[1].maplist do
    t_exhibitionMap.thumbMapList[i] = t_exhibitionMap.tab[1].maplist[i]
  end
  if t_exhibitionMap.collectList and #t_exhibitionMap.collectList > 0 then
    PEC_GetMapsInfoByList(t_exhibitionMap.collectList, PEC_RespGetMapsInfoByList)
  else
    PEC_GetMapRospond()
  end
  if getglobal("ExhibitionMapFrame"):IsShown() then
    PEC_ExhibitionMapArchiveSwitch(t_exhibitionMap.curSelectTab)
  end
end

function PEC_GetMapsInfoByList(list, funcName)
  if list == nil then
    return
  end
  local owidStr = ""
  for i = 1, #list do
    if i ~= #list then
      owidStr = owidStr .. list[i] .. "-"
    else
      owidStr = owidStr .. list[i]
    end
  end
  ShowLoadLoopFrame(true, "file:PlayerExhibitionCenter -- func:PEC_GetMapsInfoByList")
  local url = mapservice.getserver() .. "/miniw/map/?act=search_maps_list&fn_list=" .. owidStr .. "&get_memo2=1" .. "&op_uin=" .. t_exhibition.uin
  url = UrlAddAuth(url)
  ns_http.func.rpc(url, funcName, nil, nil, true)
end

function PEC_RespGetMapsInfoByList(ret)
  ShowLoadLoopFrame(false)
  if CheckHttpRpcRet(ret) == false then
    return
  end
  if ret.urls then
    SetMapServers(ret.urls)
  end
  if ret.map_info_list then
    for owid, src in pairs(ret.map_info_list) do
      if BreakLawMapControl:VerifyMapID(owid) ~= 2 then
        local map = CreateMapInfoFromHttpResp(src, src.push_comments, src.push_up3, owid)
        map.owid = owid
        UpdateMapInfoFromHttpRespComment(map, src.comment)
        if t_exhibitionMap.mapTop and t_exhibitionMap.mapTop.owid == owid then
          table.insert(t_exhibitionMap.tab[2].maplist, 1, map)
        else
          table.insert(t_exhibitionMap.tab[2].maplist, map)
        end
      end
    end
  end
  if ret.memo2_list then
    for k, v in pairs(ret.memo2_list) do
      t_exhibitionMap.recommendList[k] = v
    end
  end
  local mapNum = #t_exhibitionMap.tab[1].maplist + #t_exhibitionMap.tab[2].maplist
  if 20 < mapNum then
    mapNum = 20
  end
  local archiveNum = #t_exhibitionMap.tab[1].maplist
  if mapNum > archiveNum then
    for i = archiveNum + 1, mapNum do
      local map_temp = t_exhibitionMap.tab[2].maplist[i - archiveNum]
      local maptop = t_exhibitionMap.mapTop.owid
      if maptop and t_exhibitionMap.tab[2].maplist[i - archiveNum].author_uin == t_exhibition.uin then
      elseif maptop and maptop == t_exhibitionMap.tab[2].maplist[i - archiveNum].owid then
        table.insert(t_exhibitionMap.thumbMapList, 1, map_temp)
      elseif t_exhibitionMap.tab[2].maplist[i - archiveNum].author_uin ~= t_exhibition.uin then
        table.insert(t_exhibitionMap.thumbMapList, map_temp)
      end
    end
  end
  PEC_ReqGetRecommend(1104011156135)
  if getglobal("ExhibitionMapFrame"):IsShown() then
    PEC_ExhibitionMapArchiveSwitch(t_exhibitionMap.curSelectTab)
  end
  PEC_GetMapRospond()
end

function PEC_ResGetEvaluateMapsByList(ret)
  ShowLoadLoopFrame(false)
  if CheckHttpRpcRet(ret) == false then
    return
  end
  if ret.urls then
    SetMapServers(ret.urls)
  end
  if ret.map_info_list then
    for owid, src in pairs(ret.map_info_list) do
      if BreakLawMapControl:VerifyMapID(owid) ~= 2 then
        local map = CreateMapInfoFromHttpResp(src, src.push_comments, src.push_up3, owid)
        map.owid = owid
        UpdateMapInfoFromHttpRespComment(map, src.comment)
        table.insert(t_exhibitionMap.tab[3].maplist, map)
      end
    end
  end
end

function PEC_RespEvaluatemap(maps)
  if next(maps) ~= nil then
    t_exhibitionMap.tab[3].maplist = {}
    for owid, map in pairs(maps) do
      table.insert(t_exhibitionMap.tab[3].maplist, map)
    end
  end
end

function PEC_ReqMapVisibility(open, owid)
  ShowLoadLoopFrame(true, "file:PlayerExhibitionCenter -- func:PEC_RespEvaluatemap")
  local url = mapservice.getserver() .. "/miniw/map/?act=set_map_open&fn=" .. owid .. "&open=" .. open
  url = UrlAddAuth(url)
  ns_http.func.rpc(url, PEC_RespMapVisibility, nil, nil, true)
end

function PEC_RespMapVisibility(ret)
  ShowLoadLoopFrame(false)
  if ret and ret.ret == 0 then
    getglobal("ExhibitionMapFrameEditFrame"):Hide()
    PlayerExhibitionCenter_OnShow()
    t_exhibition.init(t_exhibition.uin)
    ShowGameTips(GetS(20527))
  elseif ret and ret.ret == 5 then
    ShowGameTips(GetS(344), 5)
  else
    ShowGameTips(GetS(3272), 3)
  end
end

function PEC_ReqSetRecommend(memo2, owid)
  if string.len(memo2) > 150 then
    memo2 = string.sub(memo2, 1, 150)
  end
  if CheckFilterString(memo2) then
    return
  end
  ShowLoadLoopFrame(true, "file:PlayerExhibitionCenter -- func:PEC_ReqSetRecommend")
  memo2 = escape(memo2)
  local url = mapservice.getserver() .. "/miniw/map/?act=set_map_memo2&fn=" .. owid .. "&memo2=" .. memo2
  url = url .. "&" .. http_getRealNameMobileSum()
  url = UrlAddAuth(url)
  ns_http.func.rpc(url, PEC_RespSetRecommend, nil, nil, true)
end

function PEC_RespSetRecommend(ret)
  ShowLoadLoopFrame(false)
  if ret then
    if ret.ret == 0 then
      PlayerExhibitionCenter_OnShow()
      t_exhibition.init(t_exhibition.uin)
      getglobal("ExhibitionRecomendFrameTextEdit"):Clear()
      getglobal("ExhibitionRecomendFrame"):Hide()
      getglobal("ExhibitionRecomendFrameEditDefaultTxt"):Show()
      getglobal("ExhibitionMapFrameEditFrame"):Hide()
      if IsOverseasVer() or isAbroadEvn() then
        ShowGameTips(GetS(20667), 3)
      else
        ShowGameTips(GetS(20666), 3)
      end
    elseif ret.ret == 11 then
      if ret_.flag == "00" then
        ShowGameTipsWithoutFilter(GetS(22037), 3)
      elseif ret_.flag == "01" then
        ShowGameTipsWithoutFilter(GetS(10643), 3)
      elseif ret_.flag == "10" then
        ShowGameTipsWithoutFilter(GetS(100218), 3)
      end
    elseif ret.ret == 12 then
      ShowGameTips(GetS(121), 3)
    end
  else
    ShowGameTips(GetS(3272), 3)
  end
end

function PEC_ReqGetRecommend(owid)
  ShowLoadLoopFrame(true, "file:PlayerExhibitionCenter -- func:PEC_ReqGetRecommend")
  local url = mapservice.getserver() .. "/miniw/map/?act=get_map_memo2&fn=" .. owid
  url = UrlAddAuth(url)
  ns_http.func.rpc(url, PEC_RespGetRecommend, nil, nil, true)
end

function PEC_RespGetRecommend(ret)
  ShowLoadLoopFrame(false)
end

function PEC_ReqSetMapTop(owid)
  ShowLoadLoopFrame(true, "file:PlayerExhibitionCenter -- func:PEC_ReqSetMapTop")
  local url = mapservice.getserver() .. "/miniw/map/?act=set_map_top&fn=" .. owid
  url = UrlAddAuth(url)
  ns_http.func.rpc(url, PEC_RespSetMapTop, nil, nil, true)
end

function PEC_RespSetMapTop(ret)
  ShowLoadLoopFrame(false)
  if ret and ret.ret == 0 then
    getglobal("ExhibitionMapFrameEditFrame"):Hide()
    t_exhibition.init(t_exhibition.uin)
    PlayerExhibitionCenter_OnShow()
    ShowGameTips(GetS(20530))
  else
    ShowGameTips(GetS(3272), 3)
  end
end

function PEC_ReqAlbumPraise(op_uin, photo_index)
  ShowLoadLoopFrame(true, "file:PlayerExhibitionCenter -- func:PEC_ReqAlbumPraise")
  local url = mapservice.getserver() .. "/miniw/profile/?act=prize_photo&op_uin=" .. op_uin .. "&seq=" .. photo_index
  url = UrlAddAuth(url)
  ns_http.func.rpc(url, PEC_ResqAlbumPraise, nil, nil, true)
end

function PEC_ResqAlbumPraise(ret)
  ShowLoadLoopFrame(false)
  if ret.ret == 0 then
    PEC_PhotoPraiseNumAdd(1)
  else
    local index = t_ExhibitionCenter.photoPraiseIndex
    local cellName = "ExhibitionInfoPage3CommentSliderCell"
    local ui_praiseIcon = getglobal(cellName .. index .. "PraiseBtnIcon")
    local ui_praiseFont = getglobal(cellName .. index .. "PraiseBtnFont")
    ui_praiseFont:SetTextColor(180, 242, 128)
    ShowGameTips(GetS(20545))
  end
end

local downloadMapSign = false

function PEC_CheckLeftTabBtIDInvalid(IDCfgs, ID)
  if not ID or not IDCfgs then
    return t_ExhibitionCenter.define.tabHome
  end
  for index = 1, #IDCfgs do
    local tab = getglobal(t_exhibition:getUiName() .. "LeftTabBtn" .. index)
    if IDCfgs[index] == ID and tab and tab:IsShown() then
      return ID
    end
  end
  return t_ExhibitionCenter.define.tabHome
end

local curClickID, curTabParas

function ExhibitionLeftTabBtnTemplate_OnClick(ID, inParas, bForceRefresh)
  print("ExhibitionLeftTabBtnTemplate_OnClick: pre ID = ", ID)
  ID = ID or this:GetClientID()
  if not bForceRefresh and curClickID == ID then
    return
  end
  local t_Tab = t_ExhibitionCenter.leftTabs
  ID = PEC_CheckLeftTabBtIDInvalid(t_Tab.ID, ID)
  local uiName = t_exhibition:getUiName()
  local bThreeVersionSwitch = t_exhibition:isThreeVerOpen()
  local defineTabIDs = t_ExhibitionCenter.define
  curClickID = ID
  curTabParas = inParas
  print("ExhibitionLeftTabBtnTemplate_OnClick: end ID = ", ID)
  if PassFirstInitPlayerExhibitionCenter then
    local sceneTb = {"7", "43"}
    local cardTb = {
      "PERSONAL_INFO_CONTAINER",
      "PLAYER_INFO_CONTAINER"
    }
    local tb = {
      [defineTabIDs.tabHome] = "HomePageContent",
      [defineTabIDs.tabMap] = "MapContent",
      [defineTabIDs.tabDynamic] = "UpdatesContent",
      [defineTabIDs.tabAchievement] = "MedalContent",
      [defineTabIDs.tabWardrobe] = "WardrobeContent",
      [defineTabIDs.tabWareHouse] = "StorageContent",
      [defineTabIDs.tabMiniShow] = "MiniShowContent"
    }
    if tb[ID] then
      local isMy = IsLookSelf() and 1 or 2
      standReportEvent(sceneTb[isMy], cardTb[isMy], tb[ID], "click")
      local compTb = {}
      if ID == defineTabIDs.tabHome then
        if IsLookSelf() then
          local tb1 = {
            PERSONAL_INFO_HOMEPAGE = {
              "-",
              "IDCertification",
              "UinCopy",
              "MoodSendButton",
              "AvatarLock"
            }
          }
          for key, value in pairs(tb1) do
            for _, val in ipairs(value) do
              standReportEvent("7", key, val, "view")
            end
          end
          if #t_exhibitionMap.thumbMapList > 0 and t_ExhibitionCenter.selectMap <= #t_exhibitionMap.thumbMapList then
            for index = 1, #t_exhibitionMap.thumbMapList do
              local cid = t_exhibitionMap.thumbMapList[index].owid
              standReportEvent("7", "PERSONAL_INFO_HOMEPAGE", "MyMapCard", "view", {
                cid = cid,
                slot = tostring(index),
                ctype = "1"
              })
            end
          end
        else
          local tb1 = {
            PLAYER_INFO_HOMEPAGE = {"-", "UinCopy"}
          }
          for key, value in pairs(tb1) do
            for _, val in ipairs(value) do
              standReportEvent("43", key, val, "view")
            end
          end
        end
      elseif ID == defineTabIDs.tabMap then
        local cardTb = {
          "PERSONAL_INFO_MAP",
          "PLAYER_INFO_MAP"
        }
        compTb = {
          {
            "-",
            "MyWorksContent",
            "MyFavoritesContent"
          },
          {
            "-",
            "PlayerWorksContent",
            "PlayerFavoritesContent"
          }
        }
        for index = 1, 3 do
          standReportEvent(sceneTb[isMy], cardTb[isMy], compTb[isMy][index], "view")
        end
        if t_exhibitionMap.isExpert then
          standReportEvent(sceneTb[isMy], cardTb[isMy], "AppraisalContent", "view")
        end
      elseif ID == defineTabIDs.tabDynamic then
      elseif ID == defineTabIDs.tabAchievement then
        local cardTb = {
          "PERSONAL_INFO_MEDAL",
          "PLAYER_INFO_MEDAL"
        }
        compTb = {
          {
            "-",
            "CollectRewards"
          },
          {"-"}
        }
        for _, value in ipairs(compTb[isMy]) do
          standReportEvent(sceneTb[isMy], cardTb[isMy], value, "view")
        end
      end
    end
  end
  PassFirstInitPlayerExhibitionCenter = true
  if getglobal("PlayerCenterDataEdit"):IsShown() then
    getglobal("PlayerCenterDataEdit"):Hide()
  end
  if ID == defineTabIDs.tabHome then
    getglobal(uiName .. "LeftTabBkgWhite"):Hide()
    getglobal(uiName .. "LeftTabBkgHuaWen"):Hide()
  else
    getglobal(uiName .. "LeftTabBkgWhite"):Show()
    getglobal(uiName .. "LeftTabBkgHuaWen"):Show()
  end
  for i = 1, #t_Tab.ID do
    local checked = getglobal(uiName .. "LeftTabBtn" .. i .. "Checked")
    local name = getglobal(uiName .. "LeftTabBtn" .. i .. "Name")
    local pageName = t_Tab.pageName[i]
    local mvcCtrl = t_Tab.mvcCtrl[i]
    local idTemp = t_Tab.ID[i]
    if idTemp == ID then
      checked:Show()
      name:SetTextColor(255, 153, 63)
      if pageName and pageName ~= "" then
        getglobal(pageName):Show()
      elseif mvcCtrl and mvcCtrl ~= "" then
        GetInst("UIManager"):Open(mvcCtrl, {
          uin = t_exhibition.uin,
          paras = inParas
        })
        if idTemp == defineTabIDs.tabWareHouse and GetInst("UIManager"):GetCtrl(mvcCtrl) then
          GetInst("UIManager"):GetCtrl(mvcCtrl).view.root:SetFrameLevel(2505)
        end
      end
    else
      checked:Hide()
      name:SetTextColor(158, 225, 231)
      if pageName and pageName ~= "" then
        getglobal(pageName):Hide()
      elseif mvcCtrl and mvcCtrl ~= "" then
        if idTemp == defineTabIDs.tabWareHouse and GetInst("UIManager"):GetCtrl(mvcCtrl) then
          GetInst("UIManager"):GetCtrl(mvcCtrl).view.root:SetFrameLevel(1011)
        end
        GetInst("UIManager"):Close(mvcCtrl)
      end
    end
    if idTemp == defineTabIDs.tabStudio then
      if idTemp == ID then
        GetInst("WorkSpaceInterface"):ShowWorkSpaceLobby()
      else
        GetInst("WorkSpaceInterface"):CloseWorkSpace()
      end
    end
  end
  if ID == defineTabIDs.tabHome then
    if getglobal(t_exhibition:getUiName()):IsShown() and IsFirstShowSkinModel then
      PEC_ShowSkinModel(true)
    end
  elseif ID == defineTabIDs.tabMap then
  elseif ID == defineTabIDs.tabDynamic then
  elseif ID == defineTabIDs.tabAchievement then
    PEC_ExhibitionAchievement(ID)
  elseif ID == defineTabIDs.tabPhoto then
    PEC_ExhibitionAlbum(ID)
    statisticsGameEvent(701, "%s", "OnClick", "%lls", "PlayerCenterAlbumBtn")
  end
end

function PlayerExhibitionCenter_OnLoad()
  t_ExhibitionCenter:init()
  this:setUpdateTime(0.1)
  PlayerExhibitionCenter_AddGameEvent()
  local uiName = t_exhibition:getUiName()
  getglobal(uiName .. "TitleName"):SetText(GetS(3447))
  UITemplateBaseFuncMgr:registerFunc(uiName .. "CloseBtn", PlayerExhibitionCenterClose_OnClick, "\228\184\170\228\186\186\228\184\173\229\191\131\229\133\179\233\151\173\230\140\137\233\146\174")
  UITemplateBaseFuncMgr:registerFunc(uiName .. "HelpBtn", PEC_ExhitionInfoHelpBtn_OnClick, "\228\184\170\228\186\186\228\184\173\229\191\131\229\184\174\229\138\169\230\140\137\233\146\174")
  ExhibitionLeftTabBtnTemplate_OnClick(t_ExhibitionCenter.define.tabHome)
  getglobal("ExhibitionMapFrameEmptyFrameTip"):SetText(GetS(9085))
  local FocusNumIcon = getglobal(uiName .. "FocusNumIcon")
  local HotNumIcon = getglobal(uiName .. "HotNumIcon")
  local RewardNumIcon = getglobal(uiName .. "RewardNumIcon")
  getglobal(uiName .. "SetBtnName"):SetText(GetS(9008))
  getglobal(uiName .. "SetBtnIcon"):SetSize(33, 31)
  getglobal(uiName .. "SetBtnIcon"):SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
  getglobal(uiName .. "SetBtnIcon"):SetTexUV("icon_set.png")
  FocusNumIcon:SetTexUV("icon_fans")
  FocusNumIcon:SetSize(34, 31)
  HotNumIcon:SetTexUV("icon_map_hot_black")
  HotNumIcon:SetSize(24, 33)
  RewardNumIcon:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
  RewardNumIcon:SetTexUV("icon_reward_black")
  RewardNumIcon:SetSize(26, 29)
end

function PlayerExhibitionCenter_AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.EnterWorld, function(context)
    NewEventBridgeOldEvent(GameEventType.EnterWorld, context)
    arg1 = GameEventType.EnterWorld
    PlayerExhibitionCenter_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.UpdateChestTree, function(context)
    NewEventBridgeOldEvent(GameEventType.UpdateChestTree, context)
    arg1 = GameEventType.UpdateChestTree
    PlayerExhibitionCenter_OnEvent()
  end)
end

function PlayerExhibitionCenter_OnEvent()
  if arg1 == "GIE_ENTER_WORLD" then
    mComeBackInlineState = 0
    PEC_DynamicJumpOut = false
    PEC_JumpToFrameName = ""
    t_frameInfo:reset()
    t_ExhibitionCenter.reset()
    local uiName = t_exhibition:getUiName()
    if getglobal(uiName):IsShown() then
      getglobal(uiName):Hide()
    end
    gPCE_SetReturnFlag(0)
  elseif arg1 == "GE_UPDATE_CHEST_TREE" then
    local uiName = t_exhibition:getUiName()
    if getglobal(uiName):IsShown() then
      getglobal(uiName):Hide()
    end
  end
end

function PlayerExhibitionCenter_OnShow()
  if ClientCurGame and ClientCurGame:isInGame() and ClientCurGame.setClickEffectEnabled then
    ClientCurGame:setClickEffectEnabled(true)
  end
  local uiName = t_exhibition:getUiName()
  getglobal(uiName .. "RoleInfoWorkSapce"):Hide()
  local isThreeVersion = t_exhibition:isThreeVerOpen()
  local posY = 122
  local t_Tab = t_ExhibitionCenter.leftTabs
  local showTabCfgs = t_ExhibitionCenter:getLeftShowCfgs(t_exhibition.isHost, isThreeVersion)
  local defineTabIDs = t_ExhibitionCenter.define
  for i = 1, #t_Tab.ID do
    local tabBtn = getglobal(uiName .. "LeftTabBtn" .. i)
    local name = getglobal(uiName .. "LeftTabBtn" .. i .. "Name")
    local icon = getglobal(uiName .. "LeftTabBtn" .. i .. "Icon")
    icon:SetTextureHuiresXml(t_Tab.iconRes[i])
    icon:SetTexUV(t_Tab.iconUv[i])
    tabBtn:SetClientID(t_Tab.ID[i])
    tabBtn:SetPoint("topleft", uiName .. "LeftTab", "topleft", 0, posY)
    name:SetText(GetS(t_Tab.nameID[i]))
    if showTabCfgs[t_Tab.ID[i]] then
      tabBtn:Show()
      posY = posY + 79
    else
      tabBtn:Hide()
    end
  end
  PEC_DynamicJumpOut = false
  PEC_JumpToFrameName = ""
  PEC_SetCloseCallBack(nil)
  local playArchivs = getglobal("PlayerArchiveSlots")
  if playArchivs and playArchivs:IsShown() then
    GetInst("UIManager"):Close("PlayerArchiveSlots")
  end
  if IsLookSelf() and check_creator_link_open() then
    getglobal(uiName .. "FramerCenterLink"):Show()
    t_exhibition:NewStandReport("PERSONAL_INFO_TOP", "AuthorCenter", "view")
  else
    getglobal(uiName .. "FramerCenterLink"):Hide()
  end
  PEC_RefreshNewHomePage(uiName)
  if isThreeVersion and t_exhibition.uin then
    PEC_ExhibitionAchievement()
  end
  SetEnterMainMenuBy("PlayerCenter")
  local frame_name = t_exhibition:getUiName()
  local ui_attention = getglobal(frame_name .. "Focus")
  ui_attention:Enable()
  UIDisplayStatisticsUpdateParamForPlayerCenter(AccountManager:getUin() == t_exhibition.uin)
  getglobal("PlayerCenterDataEditPage3"):Hide()
  ShowAreaFlagView()
  redDotListenerKeys[NewRedDotConst.E_MergeDataType.PCEPagePost] = NewRedDotMgr:RegMergeRedDotRefresh(NewRedDotConst.E_MergeDataType.PCEPagePost, function(redDotType, redDotType, redDotNum)
    if 0 < redDotNum then
      getglobal("PlayerExhibitionCenterLeftTabBtn3RedTag"):Show()
      getglobal("DynamicHandleFrameTabBtn1RedTag"):Show()
    else
      getglobal("PlayerExhibitionCenterLeftTabBtn3RedTag"):Hide()
      getglobal("DynamicHandleFrameTabBtn1RedTag"):Hide()
    end
  end)
  NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.Reply)
end

function ShowAreaFlagView()
  local countryView = getglobal("PlayerExhibitionCenterRoleInfoCountry")
  AreaFlagMgr:RefreshCountryFlag(AccountManager:getUin(), countryView)
end

function round_float(f)
  local i, f = math.modf(f)
  if 0.5 <= f then
    return i + 1
  else
    return i
  end
end

function PEC_RefreshNewHomePage(uiName)
  local uiName = uiName or t_exhibition:getUiName()
  local RoleInfoName = uiName .. "RoleInfo"
  local RoleInfo = getglobal(RoleInfoName)
  local Name = getglobal(RoleInfoName .. "Name")
  local NameCheck = getglobal(RoleInfoName .. "NameCheck")
  local Uin = getglobal(RoleInfoName .. "Uin")
  local CreditScore = getglobal(RoleInfoName .. "CreditScore")
  local CopyUin = getglobal(RoleInfoName .. "CopyUin")
  local CreditscoreBtn = getglobal(RoleInfoName .. "CreditscoreBtn")
  local Head = getglobal(RoleInfoName .. "Head")
  local ui_homeland = getglobal(uiName .. "HomeLandBtn")
  local ui_MoodFrame = getglobal(uiName .. "MoodFrame")
  local ui_Friend = getglobal(uiName .. "Friend")
  local ui_attention = getglobal(uiName .. "Focus")
  local ConnoisseurBbtn = getglobal(uiName .. "ConnoisseurBtn")
  local workSpaceBtn = getglobal(uiName .. "RoleInfoWorkSapce")
  local moodBtn = getglobal(uiName .. "MoodBtn")
  local lockBtn = getglobal(uiName .. "LockBtn")
  local ui_friendNum = getglobal(uiName .. "FriendNum")
  local ui_rewardNum = getglobal(uiName .. "RewardNum")
  local ui_focusNum = getglobal(uiName .. "FocusNum")
  local ui_hotNum = getglobal(uiName .. "HotNum")
  
  local function newVersionAdjust(item, pos, realUiName)
    if item then
      local itemName = item:GetName()
      getglobal(itemName .. "Line1"):Hide()
      getglobal(itemName .. "Line2"):Hide()
      getglobal(itemName .. "Font"):Hide()
      item:SetWidth(106)
      item:SetHeight(24)
      local Icon = getglobal(itemName .. "Icon")
      local Font2 = getglobal(itemName .. "Font2")
      Font2:Show()
      Icon:SetPoint("left", itemName, "left", 0, 0)
      Font2:SetPoint("left", Icon:GetName(), "right", 10, 0)
      item:SetPoint("bottomleft", realUiName, "bottomleft", pos, 20)
    end
  end
  
  CreditscoreBtn:Hide()
  if t_exhibition:isThreeVerOpen() then
    RoleInfo:SetWidth(578)
    RoleInfo:SetPoint("topright", uiName, "topright", 0, 72)
    local headName = Head:GetName()
    local posX = 110
    Name:SetPoint("topleft", headName, "topleft", posX, 10)
    Uin:SetPoint("left", headName, "left", posX, 0)
    CreditScore:SetPoint("left", headName, "left", posX, 30)
    local UinWidth = Uin:GetTextExtentWidth(Uin:GetText())
    local UinHeight = Uin:GetTextExtentHeight(Uin:GetText())
    UinWidth = round_float(UinWidth * (14 / UinHeight))
    CopyUin:SetPoint("left", Uin:GetName(), "left", 45 + UinWidth, -3)
    if workSpaceBtn:IsShown() then
      workSpaceBtn:SetPoint("left", CopyUin:GetName(), "right", 24, 0)
    end
    newVersionAdjust(ui_friendNum, posX, headName)
    posX = posX + 106
    newVersionAdjust(ui_focusNum, posX, headName)
    posX = posX + 106
    newVersionAdjust(ui_hotNum, posX, headName)
    local nickName = PEC_GetShowPlayerNickName(t_exhibition.isHost)
    local nameWidth = Name:GetTextExtentWidth(nickName)
    local nameHeight = Name:GetTextExtentHeight(nickName)
    nameWidth = round_float(nameWidth * (16 / nameHeight))
    local bVip = GetInst("MembersSysMgr") and GetInst("MembersSysMgr"):IsMemberByUin(tonumber(AccountManager:getUin()))
    local vipIconWidth = bVip and VIP_ICON_WIDTH or 0
    local startPosX = nameWidth + vipIconWidth
    if 190 < startPosX then
      startPosX = 190
    end
    if NameCheck:IsShown() then
      NameCheck:SetPoint("left", Name:GetName(), "left", startPosX, -4)
      startPosX = startPosX + NameCheck:GetTextExtentWidth(GetS(20669))
    else
      startPosX = startPosX + 40
    end
    local listItem
    local list = UIAchievementMgr.RoleInfoIcon
    for index = 1, #list do
      listItem = getglobal(list[index].name)
      if listItem and listItem:IsShown() then
        listItem:SetPoint("left", Name:GetName(), "left", startPosX, -5)
        startPosX = startPosX + listItem:GetWidth() + 10
      end
    end
    ui_homeland:SetPoint("topleft", uiName, "topleft", 210, 72)
    ui_MoodFrame:SetPoint("topleft", uiName, "topleft", 293, 118)
    if ConnoisseurBbtn:IsShown() then
      ConnoisseurBbtn:SetPoint("top", ui_homeland:GetName(), "bottom", 0, 20)
    end
  else
    if ui_Friend:IsShown() then
      getglobal(ui_Friend:GetName() .. "Title"):Hide()
      ui_Friend:SetPoint("center", moodBtn:GetName(), "center", 0, 0)
    end
    if ui_attention:IsShown() then
      getglobal(ui_attention:GetName() .. "Title"):Hide()
      ui_attention:SetPoint("center", lockBtn:GetName(), "center", 0, 0)
    end
  end
end

function PlayerExhibitionCenter_OnUpdate()
  if downloadMapSign then
    local changes = {}
    if getglobal("ExhibitionMapFramePage1"):IsShown() then
      local id = t_exhibitionMap.curSelectTab
      local maplist = t_exhibitionMap.tab[id].maplist
      for i = 1, #maplist do
        local m = maplist[i]
        if t_exhibition.isHost and id == 3 then
          table.insert(changes, {
            "ExhibitionMapFramePage1Cell" .. i,
            m
          })
        else
          table.insert(changes, {
            "ExhibitionMapFramePage1Cell" .. i,
            m
          })
        end
      end
    end
    if getglobal("ExhibitionMapFrameEditFrame"):IsShown() then
      local editMap = t_exhibitionMap.getCurSelectMap()
      if editMap then
        table.insert(changes, {
          "ExhibitionMapFrameEditFrame",
          editMap
        })
      end
    end
    for i = 1, #changes do
      local archui = getglobal(changes[i][1])
      local map = changes[i][2]
      if map then
        UpdateSingleArchiveDownloadState(archui, map)
      end
    end
    for i = 1, #changes do
      local map = changes[i][2]
      if map then
        state = GetMapDownloadBtnState(map)
        if state.buttontype == DOWNBTN_PAUSE_DOWNLOAD then
          downloadMapSign = true
          break
        else
          downloadMapSign = false
        end
      end
    end
  end
  PlayerExhibitionCenterMood_UpdateTime()
  UpdateUI_WaterMark("PlayerExhibitionCenterWaterMarkFrameFont")
end

function PlayerExhibitionCenter_OnHide()
  gPlayerCenter_PlaySkinModelMusic(false)
  GetInst("eventMgr"):dispatch(GameEnum.eEvent.ePageClose, {
    pageName = "PlayerCenter"
  })
  if ClientCurGame and ClientCurGame:isInGame() and ClientCurGame.setClickEffectEnabled then
    ClientCurGame:setClickEffectEnabled(false)
  end
  IsFirstShowSkinModel = false
  ZoneDetachPlayerCenterUIModel()
  CloudServerRoomAuthorityMgr:MgrPanelJump(2020)
  getglobal("ExhibitionMapFrameEditFrame"):Hide()
  if PEC_JumpToFrameName == "" then
    t_ExhibitionCenter.reset()
  end
  PEC_SetCloseCallBack(nil)
  local t_Tab = t_ExhibitionCenter.leftTabs
  for i = 1, #t_Tab.ID do
    local mvcCtrl = t_Tab.mvcCtrl[i]
    if mvcCtrl and mvcCtrl ~= "" then
      if t_Tab.ID[i] == t_ExhibitionCenter.define.tabWareHouse and GetInst("UIManager"):GetCtrl(mvcCtrl) then
        GetInst("UIManager"):GetCtrl(mvcCtrl).view.root:SetFrameLevel(1011)
      end
      GetInst("UIManager"):Close(mvcCtrl)
    end
  end
  if ZoneReStore2Root() then
    return
  end
  if IsLobbyShown() then
    print("PlayerExhibitionCenter_OnHide:go back LobbyFrame:")
    local roleview = getglobal("LobbyFrameRoleView")
    SetLobbyFrameModelView()
  end
  print("PEC_FromJumpFrameName = ", PEC_FromJumpFrameName)
  if PEC_FromJumpFrameName ~= "" and getglobal(PEC_FromJumpFrameName) then
    if "ResourceShopSearch" == PEC_FromJumpFrameName then
      GetInst("UIManager"):Show("ResourceShopSearch")
      GetInst("UIManager"):Show("ResourceShop")
    else
      getglobal(PEC_FromJumpFrameName):Show()
    end
    PEC_FromJumpFrameName = ""
  end
  local isShown = getglobal("RoomUIFrame"):IsShown()
  if ClientCurGame and ClientCurGame:isInGame() and not isShown then
    ClientCurGame:setOperateUI(false)
  end
  if not ClientCurGame:isInGame() then
  end
  if redDotListenerKeys then
    for mergeType, key in pairs(redDotListenerKeys) do
      NewRedDotMgr:UnRegMergeRedDotRefresh(mergeType, key)
    end
    redDotListenerKeys = {}
  end
end

function addFriendLogic(paramUin, reqcallback, rptData)
  if t_exhibition:CheckOtherProfileBlackStat(paramUin) then
    ShowGameTips(string.format(GetS(10593), GetS(4094)))
    return false
  end
  local uin = ns_playercenter.op_uin
  local uin = paramUin or t_exhibition.uin
  if getglobal("MiniWorksFrame"):IsShown() then
    SetStatisticIdAndSrc(6000, "MiniWorksAddFriend")
  end
  if not isShouQPlatform() and GetFriendDataByUin(uin) ~= nil then
    ShowGameTips(GetS(38), 3)
    return false
  end
  if #friendservice.myfriends >= MaxFriends then
    ShowGameTips(GetS(39), 3)
    return false
  end
  if rptData then
    standReportEvent(rptData.sID, rptData.cID, rptData.oID, rptData.event, rptData.eventTb)
  end
  if isShouQPlatform() then
    local fridData = GetFriendDataByUin(uin)
    if fridData and fridData.relation and fridData.relation.is_qq then
      ReqAddQQFriend(uin, reqcallback)
    else
      AddUinAsFriend(uin, reqcallback)
    end
  else
    AddUinAsFriend(uin, reqcallback)
  end
  t_exhibition.self_data_dirty = true
  return true
end

function PEC_AddFriendBtn_OnClcik(paramUin)
  standReportEvent("43", "PLAYER_INFO_HOMEPAGE", "FriendRequestButton", "click", {
    standby3 = t_exhibition.uin
  })
  statisticsGameEvent(710, "%%lls", "PlayerCenterAddFriend")
  local result = addFriendLogic(paramUin, function()
    standReportEvent("43", "PLAYER_INFO_HOMEPAGE", "FriendRequestButton", "friend_add", {
      object_uin = t_exhibition.uin,
      cid = G_GetFromMapid(),
      game_session_id = get_game_session_id() or "nil",
      standby1 = 1
    })
  end)
  return result
end

function PEC_ConnoisseurBtn_OnClick()
  local cardid = IsLookSelf() and "PERSONAL_INFO_HOMEPAGE" or "PLAYER_INFO_HOMEPAGE"
  standReportEvent(IsLookSelf() and "7" or "43", cardid, "ConnoisseurIcon", "click")
  if t_exhibition.isHost then
    getglobal("ConnoisseurInfoFrame"):Show()
    if not getkv("connoisseur_guide") then
      setkv("connoisseur_guide", true)
      getglobal("PlayerExhibitionCenterConnoisseurBtnEffect"):Hide()
    end
  else
    getglobal("ConnoisseurHelpFrame"):Show()
  end
end

function PEC_ExhitionInfoHelpBtn_OnClick()
  standReportEvent("7", "PERSONAL_INFO_TOP", "Help", "click")
  getglobal("FriendHelpFrame"):Show()
  getglobal("FriendHelpFrameBoxContent"):SetText(GetS(20537), 98, 65, 48)
  getglobal("FriendHelpFrameTitleName"):SetText(GetS(3447))
end

function PEC_AddAttentionBtn_OnClick()
  standReportEvent("43", "PLAYER_INFO_HOMEPAGE", "FollowButton", "click", {
    standby3 = t_exhibition.uin
  })
  if t_exhibition:CheckOtherProfileBlackStat() then
    ShowGameTips(string.format(GetS(10593), GetS(4738)))
    return
  end
  local uin = t_exhibition.uin
  local bCanFollow = CanFollowPlayer(uin)
  local bHaveFollowed = false
  if bCanFollow then
    bHaveFollowed = true
  else
    bHaveFollowed = false
  end
  
  local function afterReq()
    t_exhibition.self_data_dirty = true
    PEC_UpdateFollowBtnState_Ext(uin, bHaveFollowed)
    local playerInfo = t_exhibition.getPlayerInfo()
    if playerInfo then
      if bHaveFollowed then
        playerInfo.attention_count = playerInfo.attention_count + 1
      else
        playerInfo.attention_count = playerInfo.attention_count - 1
        if playerInfo.attention_count < 0 then
          playerInfo.attention_count = 0
        end
      end
      getglobal("PlayerExhibitionCenterFocusNumFont"):SetText(playerInfo.attention_count)
    end
  end
  
  ReqFollowPlayer(uin, bCanFollow, {
    callback = function(ret)
      if ret then
        afterReq()
      end
    end
  })
  if bHaveFollowed then
    statisticsGameEvent(711, "%%lls", "PlayerCenterAddAttention")
    if getglobal("MiniWorksFrameSearch1"):IsShown() then
      statisticsGameEventNew(41110, "follow", AccountManager:getUin(), t_exhibition.uin)
    end
  end
end

function PEC_UpdateFollowBtnState_Ext(uin, bHaveFollowed)
  if uin == AccountManager:getUin() then
    bCanFollow = false
  end
  if nil == bHaveFollowed then
    local playerData = GetFlowingPlayerData(uin)
    if playerData then
      bHaveFollowed = true
    else
      bHaveFollowed = false
    end
  end
  local frame_name = t_exhibition:getUiName()
  local btn = getglobal(frame_name .. "Focus")
  local icon = getglobal(frame_name .. "FocusIcon")
  btn:Disable()
  if bHaveFollowed then
    icon:SetTexUV("icon_like_h")
  else
    icon:SetTexUV("icon_like_n")
  end
end

function PEC_MapFrameCell_OnClick(index)
  local id
  if index == nil then
    id = this:GetClientID()
  else
    id = index
  end
  t_exhibitionMap.curSelectMapIndex = id
  local map = t_exhibitionMap.tab[t_exhibitionMap.curSelectTab].maplist[id]
  if map then
    if IsLookSelf() then
      if t_exhibitionMap.curSelectTab == 1 then
        standReportEvent("7", "MY_WORKS", "MapCard", "click", {
          slot = tostring(id),
          cid = tostring(map.owid),
          ctype = "1"
        })
        if setReportParamsCache then
          setReportParamsCache("7", "MY_WORKS", "MapCard", g_stat_game_src.pec_mine_map)
        end
      elseif t_exhibitionMap.curSelectTab == 2 then
        standReportEvent("7", "MY_FAVORITES", "MapCard", "click", {
          slot = tostring(id),
          cid = tostring(map.owid),
          ctype = "1"
        })
        if setReportParamsCache then
          setReportParamsCache("7", "MY_FAVORITES", "MapCard", g_stat_game_src.pec_mine_collect)
        end
      elseif t_exhibitionMap.curSelectTab == 3 then
        standReportEvent("7", "APPRAISAL", "MapCard", "click", {
          slot = tostring(id),
          cid = tostring(map.owid),
          ctype = "1"
        })
        if setReportParamsCache then
          setReportParamsCache("7", "APPRAISAL", "MapCard", g_stat_game_src.pec_mine_evaluate)
        end
      end
    elseif t_exhibitionMap.curSelectTab == 1 then
      standReportEvent("43", "PLAYER_WORKS", "MapCard", "click", {
        slot = tostring(id),
        cid = tostring(map.owid),
        ctype = "1"
      })
      if setReportParamsCache then
        setReportParamsCache("43", "PLAYER_WORKS", "MapCard", g_stat_game_src.pec_other_map)
      end
    elseif t_exhibitionMap.curSelectTab == 2 then
      standReportEvent("43", "PLAYER_FAVORITES", "MapCard", "click", {
        slot = tostring(id),
        cid = tostring(map.owid),
        ctype = "1"
      })
      if setReportParamsCache then
        setReportParamsCache("43", "PLAYER_FAVORITES", "MapCard", g_stat_game_src.pec_other_collect)
      end
    elseif t_exhibitionMap.curSelectTab == 3 then
      standReportEvent("43", "APPRAISAL", "MapCard", "click", {
        slot = tostring(id),
        cid = tostring(map.owid),
        ctype = "1"
      })
      if setReportParamsCache then
        setReportParamsCache("43", "APPRAISAL", "MapCard", g_stat_game_src.pec_other_evaluate)
      end
    end
    local frame_name = "ArchiveInfoFrameIntroduce"
    local btn_start = getglobal(frame_name .. "StarGameBtn")
    local btn_online = getglobal(frame_name .. "StarOnlineBtn")
    local btn_edit = getglobal(frame_name .. "RecordEditBtn")
    local btn_play = getglobal(frame_name .. "RecordPlayBtn")
    local btn_collect = getglobal(frame_name .. "CollectBtn")
    local btn_func = getglobal(frame_name .. "MiniworksFuncBtn")
    ShowMiniWorksMapDetailByMapID(map.owid)
    btn_start:Hide()
    btn_online:Hide()
    btn_edit:Hide()
    btn_play:Hide()
    btn_func:Hide()
    if t_exhibition.isHost then
      btn_collect:Hide()
    end
    local index, btnName = GetCreateRoomUI2WorldId(map.owid)
    if index then
      if ArchiveWorldDesc and ArchiveWorldDesc.worldtype == 9 then
      else
        btn_start:Show()
        btn_online:Show()
        btn_collect:Hide()
      end
    else
      if t_exhibitionMap.curSelectTab == 2 and t_exhibition.isHost then
        getglobal("ArchiveInfoFrameIntroduceCollectBtnCancel"):Show()
        getglobal("ArchiveInfoFrameIntroduceCollectBtnCollect"):Hide()
        getglobal("ArchiveInfoFrameIntroduceCollectBtnNormal"):SetTexUV("mngf_btn04")
        getglobal("ArchiveInfoFrameIntroduceCollectBtnPushedBG"):SetTexUV("mngf_btn04")
        btn_collect:Show()
      end
      btn_func:Show()
    end
    GetMapThumbnail(map, "ArchiveInfoFrameIntroducePic")
  end
end

function PEC_FriendNumBtn_OnClcik(index)
  if index == 1 then
    ShowGameTips(GetS(209))
  elseif index == 2 then
    ShowGameTips(GetS(210))
  elseif index == 3 then
    ShowGameTips(GetS(20535))
  end
end

function PEC_HomeLand_OnClick()
  StatisticsTools:reportFirebaseAnalytic("homepage_click", nil)
  if IsEnableHomeLand and IsEnableHomeLand() then
    standReportEvent("7", "PERSONAL_INFO_HOMEPAGE", "HomelandButton", "click")
    standReportEvent("43", "PLAYER_INFO_HOMEPAGE", "HomelandButton", "click", {
      standby1 = (UinGetMyFriendsBrief(t_exhibition.uin or 0) and {"1"} or {"0"})[1]
    })
    if ClientCurGame and ClientCurGame:isInGame() and not IsInHomeLandMap() then
      ShowGameTips(GetS(1204), 3)
      return
    end
    local uin = t_exhibition.uin or AccountManager:getUin()
    OpenHomeLandByUin(uin)
    local uiName = t_exhibition:getUiName()
    if IsUIFrameShown(uiName) then
      getglobal(uiName):Hide()
    end
    if IsUIFrameShown("FriendFrame") then
      getglobal("FriendFrame"):Hide()
    end
    if IsUIFrameShown("SearchFriendFrame") then
      getglobal("SearchFriendFrame"):Hide()
    end
    if IsLobbyShown() then
      HideLobby()
    end
    GetInst("UIManager"):Close("ArchiveInfoFrameEx")
    local ResourceShopCtrl = GetInst("UIManager"):GetCtrl("ResourceShop", "uiCtrlOpenList")
    if ResourceShopCtrl then
      ResourceShopCtrl:CloseBtnClicked()
    end
    if IsUIFrameShown("GroupFriendFrame") then
      getglobal("GroupFriendFrame"):Hide()
    end
    if setReportParamsCache then
      if uin == AccountManager:getUin() then
        setReportParamsCache("7", "PERSONAL_INFO_HOMEPAGE", "HomelandButton", g_stat_game_src.pec_mine_to_home)
      else
        setReportParamsCache("7", "PERSONAL_INFO_HOMEPAGE", "HomelandButton", g_stat_game_src.pec_other_to_home)
      end
    end
  end
  StatisticsTools:reportFirebaseAnalytic("homepage_click_success", nil)
end

function PEC_HomeFruit_OnClick()
  standReportEvent("7", "PERSONAL_INFO_HOMEPAGE", "HomeLandFruit", "click")
  local uin = t_exhibition.uin or AccountManager:getUin()
  gPCE_SetReturnFlag(1)
  JumpToHomeChest(uin)
end

function PEC_RewardNumBtn_OnClcik()
  ShowGameTips(GetS(21788))
end

function PEC_PhotoCell_OnClick()
  if t_exhibition.close_upload == 1 or t_exhibition.isHost ~= true then
    return
  end
  local id = this:GetClientID()
  t_ExhibitionCenter.selectPhotoId = id
  getglobal("ExhibitionPhotoEdit"):Show()
end

function PEC_ExhibitionPhotoEdit_OnClick(act)
  if act == 0 then
    getglobal("ExhibitionPhotoEdit"):Hide()
  elseif act == 1 then
    if ns_data.IsGameFunctionProhibited("u", 10579, 10580) then
      return
    end
    PEC_BeginUploadPhoto(t_ExhibitionCenter.selectPhotoId)
    getglobal("ExhibitionPhotoEdit"):Hide()
  elseif act == 2 then
    seq_ = t_ExhibitionCenter.photoServerIndex[t_ExhibitionCenter.selectPhotoId]
    ns_http.func.del_user_profile_photo(seq_, PEC_PhotoEditDel_cb)
    t_exhibition.self_data_dirty = true
    getglobal("ExhibitionPhotoEdit"):Hide()
  end
end

function PlayerExhibitionCenterClose_OnClick()
  DebugV2LobbyLog("\228\184\170\228\186\186\228\184\173\229\191\131\229\133\179\233\151\173")
  if IsLookSelf() then
    standReportEvent("7", "PERSONAL_INFO_TOP", "close", "click")
  else
    standReportEvent("43", "PLAYER_INFO_TOP", "close", "click")
  end
  ZoneCloseBtnClick_SetReStoreState()
  getglobal("PlayerExhibitionCenter"):Hide()
  if GetIsMiniWorksGotoCenter() then
    SetIsMiniWorksGotoCenter(false)
    JumpToMiniWorks()
    local param = {}
    param.ArchiveWorldDesc = ArchiveWorldDesc
    param.CurArchiveMap = CurArchiveMap
    param.CurArchiveConnoisseurUin = CurArchiveConnoisseurUin
    GetInst("UIManager"):Open("ArchiveInfoFrameEx", param)
    return
  end
  RefreshMiniLobbyExRoleView()
  local commentSvrInt = GetInst("CommentSystemInterface")
  if GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MultiPlayer) then
    commentSvrInt = GetInst("CommentSystemInterfaceNew")
  end
  if commentSvrInt:GetNeedShowArchview() then
    commentSvrInt:ShowArchview(true)
  end
end

function PEC_RotateView_OnMouseDown()
  InitModelViewAngle = getglobal(t_exhibition:getModelViewUiName()):getRotateAngle()
end

function PEC_UnlockPhotoFrameClose_OnClick()
  getglobal("UnlockPhotoFrame"):Hide()
end

function PEC_UnlockPhotoSure_OnClick()
  PEC_UnlockPhoto()
end

function PEC_View_OnMouseMove()
  local posX = getglobal(t_exhibition:getModelViewUiName()):getActorPosX()
  local posY = getglobal(t_exhibition:getModelViewUiName()):getActorPosY()
  if arg1 > posX - 170 and arg1 < posX + 170 and arg2 > posY - 410 and arg2 < posY + 30 then
    local angle = (arg1 - arg3) * 1
    if 360 < angle then
      angle = angle - 360
    end
    if angle < -360 then
      angle = angle + 360
    end
    angle = angle + InitModelViewAngle
    getglobal(t_exhibition:getModelViewUiName()):setRotateAngle(angle)
  end
end

function PECTab_OnClick()
  local id = this:GetClientID()
end

function PECAuthIcon_OnClick()
  standReportEvent("7", "PERSONAL_INFO_HOMEPAGE", "IDCertification", "click")
  if AccountManager.idcard_info then
    local idCardInfo = AccountManager:idcard_info()
    if AccountSafetyCheck:MiniAutonymCheckState() then
      IdentityNameAuthClass:CheckIsCanOptionType()
      local idcardtype = AccountSafetyCheck:GetIdCardType()
      if idcardtype ~= 0 and idcardtype ~= 1 and IdentityNameAuthClass:GetCanResetAuth() then
        local function callback2(btn2)
          if btn2 and btn2 == "left" and AccountManager:hasBindedPhone() ~= 1 then
            ShowPhtoneBindingAwardFrame(false)
          else
          end
        end
        
        local function callback1(btn1)
          if btn1 and btn1 == "left" then
            if IdentityNameAuthClass:GetShowResetTips() then
              if AccountManager:hasBindedPhone() == 1 then
                MessageBox(4, GetS(22021) .. "#r#n" .. GetS(22022) .. "#r#n" .. GetS(22023), callback2)
              else
                MessageBox(39, GetS(22021) .. "#r#n" .. GetS(22022) .. "#r#n" .. GetS(22023), callback2)
              end
            else
              MessageBox(5, GetS(22024), function(btn)
                if btn and btn == "left" then
                  IdentityNameAuthClass:SetCanOptionType(false)
                  local adsType = RealNameFunc and RealNameFunc.isShowIdentityNameAuth and RealNameFunc:isShowIdentityNameAuth(8)
                  if adsType then
                    ShowIdentityNameAuthFrame(true, true, false, nil, nil, adsType, true)
                  else
                    ShowIdentityNameAuthFrame(true, true, false)
                  end
                end
              end)
            end
          end
        end
        
        MessageBox(38, GetS(5994), callback1)
        return
      end
    end
    if AccountManager:realname_state() ~= 1 then
      IdentityNameAuthClass:SetStatisticsPopupScene(IdentityNameAuthClass.StatisticsPopupScene.pECAuthIconClick)
      local adsType = RealNameFunc and RealNameFunc.isShowIdentityNameAuth and RealNameFunc:isShowIdentityNameAuth(8)
      if adsType then
        ShowIdentityNameAuthFrame(nil, nil, nil, nil, nil, adsType, true)
      else
        ShowIdentityNameAuthFrame()
      end
    elseif idCardInfo.age and idCardInfo.age < 18 then
      MessageBox(4, GetS(5995))
    else
      standReportEvent("7", "ID_CERTIFICATION_POPUP", "-", "view")
      standReportEvent("7", "ID_CERTIFICATION_POPUP", "ConfirmButton", "view")
      MessageBox(4, GetS(5994), function()
        standReportEvent("7", "ID_CERTIFICATION_POPUP", "ConfirmButton", "click")
      end)
    end
  end
end

function PECRealnameInfoFrame_OnClick()
  if not AccountManager.get_channel_realname_info then
    return
  end
  local retTab = AccountManager:get_channel_realname_info() or {}
  if not retTab.isrealname then
    return
  end
  if retTab.use_channel_realname then
    MessageBox(4, GetS(1000933, retTab.channel_name or ""), function()
    end)
  else
    MessageBox(4, GetS(1000932), function()
    end)
  end
end

function PECPhoneBindingIcon_OnClick()
  statisticsGameEvent(56025)
  local hasBindedPhone = AccountManager:hasBindedPhone()
  if hasBindedPhone == 1 then
    MessageBox(4, GetS(22018))
    return
  end
  ShowPhtoneBindingAwardFrame()
end

function PECCopyUin_OnClick()
  if IsLookSelf() then
    standReportEvent("7", "PERSONAL_INFO_HOMEPAGE", "UinCopy", "click")
  else
    standReportEvent("43", "PLAYER_INFO_HOMEPAGE", "UinCopy", "click")
  end
  local txt_ = "" .. getShortUin(t_exhibition.uin)
  GetClientInfo():clickCopy(txt_)
  ShowGameTipsWithoutFilter(txt_ .. " " .. GetS(739), 3)
  statisticsGameEvent(701, "%s", "OnClick", "%lls", "PlayerCenterCopyUinBtn")
end

function Creditscore_OnClick()
  if GetInst("CreditScoreModel"):GetCreditScoreUrl() then
    local creditScoreUrl = GetInst("CreditScoreModel"):GetCreditScoreUrl()
    local url = GetInst("CreditScoreService"):GetReqWebUrl(creditScoreUrl)
    global_jump_ui(99, url)
  else
    GetInst("CreditScoreService"):ReqPersonalCenter(function(data)
      if data then
        local creditScoreUrl = data.index
        GetInst("CreditScoreModel"):SetCreditScoreUrl(creditScoreUrl)
        local url = GetInst("CreditScoreService"):GetReqWebUrl(creditScoreUrl)
        global_jump_ui(99, url)
      end
    end)
  end
  standReportEvent("7", "PERSONAL_INFO_HOMEPAGE", "CreditSscore", "click")
end

local curplayer_workspaceInfo

function PlayerCenterQueryPlayerWorkSpaceInfo(uin)
  local ui_name = t_exhibition:getUiName()
  curplayer_workspaceInfo = nil
  local workSpaceBtn = getglobal(ui_name .. "RoleInfoWorkSapce")
  local name = getglobal(ui_name .. "RoleInfoWorkSapceName")
  local bg = getglobal(ui_name .. "RoleInfoWorkSapceBg")
  local id = getglobal(ui_name .. "RoleInfoUin")
  workSpaceBtn:Hide()
  if uin then
    local uins = {uin}
    GetInst("WorkSpaceDataManager"):ReqWorkSpacesInfoByUins(uins, function(ret, data)
      if ret and ret[1] then
        curplayer_workspaceInfo = ret[1]
        workSpaceBtn:Show()
        name:SetText(string.format("%s", curplayer_workspaceInfo.workName))
        local namewidth = name:GetTextExtentWidth(string.format("%s", curplayer_workspaceInfo.workName)) or 100
        bg:SetSize(namewidth + 45, 26)
        workSpaceBtn:SetSize(namewidth + 45 + 15, 35)
        id:SetPoint("topleft", ui_name .. "RoleInfo", "topleft", 116, 55)
        PEC_RefreshNewHomePage(ui_name)
      end
    end, uins)
  end
end

function PlayerCenterWorkSapceDetailOnClick()
  if curplayer_workspaceInfo and curplayer_workspaceInfo.workSpaceId then
    GetInst("WorkSpaceInterface"):ShowWorkSpace_ex(1, curplayer_workspaceInfo.workSpaceId)
  else
    ShowGameTips(GetS(60117))
  end
end

function PECReportBtn_OnClick()
  local playerInfo = t_exhibition.getPlayerInfo()
  if playerInfo then
    local uin = t_exhibition.uin
    local nickname = playerInfo.NickName
    if nil == uin then
      uin = 0
    end
    if nil == nickname then
      if uin == 0 then
        nickname = ""
      elseif tostring(uin) == "1000" then
        nickname = "\232\191\183\228\189\160\233\152\159\233\149\191"
      else
        nickname = ""
      end
    end
    InformControl:AddInformInfo(102, uin, nickname, 0, GetS(10517) .. "#c1ec832" .. nickname .. "(" .. uin .. ")"):Enqueue()
    standReportEvent("43", "PLAYER_INFO_TOP", "Report", "click", {
      standby1 = tostring(uin)
    })
  end
end

function PEC_PhotoAddBtn_OnClick()
  if ns_data.IsGameFunctionProhibited("u", 10579, 10580) then
    return
  end
  local id = this:GetParentFrame():GetClientID()
  if t_exhibition.isHost then
    if t_exhibition.close_upload == 1 then
      ShowGameTips(GetS(3479), 3)
      return
    end
    if IsProtectMode() then
      ShowGameTips(GetS(4842), 3)
      return
    end
    t_ExhibitionCenter.selectPhotoId = id
    PEC_BeginUploadPhoto(id)
  end
end

function PEC_PhotoPraiseBtn_OnClick()
  local id = this:GetParentFrame():GetClientID()
  if not t_exhibition.isHost then
    t_ExhibitionCenter.photoPraiseIndex = id
    PEC_ReqAlbumPraise(t_exhibition.uin, id)
  else
    ShowGameTips(GetS(20546))
  end
end

function PEC_PhotoUnlockBtn_OnClick()
  local id = this:GetParentFrame():GetClientID()
  local frame_name = "UnlockPhotoFrame"
  getglobal(frame_name):Show()
  getglobal(frame_name .. "ContentNeedCostText"):SetText(GetS(3475))
  getglobal(frame_name .. "ContentNeedCost"):SetText("5")
end

function PEC_ThumbMapBtn_OnClick()
  local id = this:GetClientID()
  if id == t_ExhibitionCenter.selectMap then
    return
  end
  t_ExhibitionCenter.selectMap = id
  if t_exhibitionMap and #t_exhibitionMap.thumbMapList > 0 and t_ExhibitionCenter.selectMap <= #t_exhibitionMap.thumbMapList then
    local map = t_exhibitionMap.thumbMapList[id]
    if IsLookSelf() then
      standReportEvent("7", "PERSONAL_INFO_HOMEPAGE", "MyMapCard", "click", {
        cid = tostring(map.owid),
        slot = tostring(id),
        ctype = "1"
      })
    else
      standReportEvent("43", "PLAYER_INFO_HOMEPAGE", "PlayerMapCard", "click", {
        cid = tostring(map.owid),
        slot = tostring(id),
        ctype = "1"
      })
    end
  end
  PEC_SetCoverMap(t_ExhibitionCenter.selectMap)
  PEC_ShowMapComment(t_ExhibitionCenter.selectMap)
  PEC_ThumbMapState(t_ExhibitionCenter.selectMap)
end

function PEC_MapFrameCloseBtn_OnClick()
  local btn_edit = getglobal("ExhibitionMapFrameEditFrame")
  if btn_edit and btn_edit:IsShown() then
    btn_edit:Hide()
  end
  getglobal("ExhibitionMapFrame"):Hide()
end

function PEC_MapTopBtn_OnClick()
  local map = t_exhibitionMap.getCurSelectMap()
  if map then
    PEC_ReqSetMapTop(map.owid)
    statisticsGameEvent(702, "%lld", map.owid)
    standReportEvent("7", "MAP_CARD_MORE_POPUP", "StickPost", "click")
  end
  if getglobal("ExhibitionMapFrameEditFrame"):IsShown() then
    getglobal("ExhibitionMapFrameEditFrame"):Hide()
  end
end

function PEC_MapHideBtn_OnClick()
  local map = t_exhibitionMap.getCurSelectMap()
  local canShare = ShareArchiveInfoFrameCanShare(true)
  if canShare then
    if map and map.open ~= 2 then
      PEC_ReqMapVisibility(2, map.owid)
      statisticsGameEvent(703, "%lld", map.owid)
    elseif map then
      PEC_ReqMapVisibility(1, map.owid)
    end
  end
  if getglobal("ExhibitionMapFrameEditFrame"):IsShown() then
    getglobal("ExhibitionMapFrameEditFrame"):Hide()
  end
end

function PEC_SubmitRecommendBtn_OnClick()
  local map = t_exhibitionMap.getCurSelectMap()
  local memo2
  if false == AccountSafetyCheck:FunCheck(AccountSafetyCheck.FunType.MAP_COMMENT, ArchiveGradeFrameConfirmBtn_OnClick) then
    return
  end
  if map then
    local owid = map.owid
    memo2 = getglobal("ExhibitionRecomendFrameTextEdit"):GetText()
    PEC_ReqSetRecommend(memo2, owid)
    statisticsGameEvent(704, "%lld", map.owid)
  end
end

function PEC_SubmitRecommendBtn_OnFocusLost()
end

function PEC_SubmitRecommendBtn_OnFocusGained()
  getglobal("ExhibitionRecomendFrameEditDefaultTxt"):Hide()
end

function PEC_MapRecommendBtn_OnClick()
  if false == AccountSafetyCheck:FunCheck(AccountSafetyCheck.FunType.MAP_RECOMMEND, PEC_MapRecommendBtn_OnClick) then
    getglobal("ExhibitionMapFrameEditFrame"):Hide()
    return
  end
  standReportEvent("7", "MAP_CARD_MORE_POPUP", "Recommendation", "click")
  local t_exhibitionMap = t_exhibitionMap
  t_exhibitionMap.curSelectTab = t_exhibitionMap.curSelectTab or 0
  local map
  if t_exhibitionMap.curSelectTab ~= 3 then
    map = t_exhibitionMap.getCurSelectMap()
  else
    if not (t_exhibitionMap and t_exhibitionMap.tab and t_exhibitionMap.tab[t_exhibitionMap.curSelectTab]) or not t_exhibitionMap.tab[t_exhibitionMap.curSelectTab].maplist then
      return
    end
    map = t_exhibitionMap.tab[t_exhibitionMap.curSelectTab].maplist[this:GetParentFrame():GetClientID()]
  end
  if not map or not map.owid then
    print("PEC_MapRecommendBtn_OnClick(): map nil")
    return
  end
  local black_stat = BreakLawMapControl:VerifyMapID(map.owid)
  if black_stat == 1 or black_stat == 2 then
    ShowGameTipsWithoutFilter(GetS(10570))
    return
  end
  getglobal("ExhibitionRecomendFrame"):Show()
  if GetInst("MiniUIManager") then
    GetInst("MiniUIManager"):PushUIViewToHistory("ExhibitionRecomendFrame", {enableEscapeClose = true, onAccelKey_Escape = PEC_ExhibitionRecomendFrameClose_OnClcik}, true, true)
  end
  if getglobal("ExhibitionMapFrameEditFrame"):IsShown() then
    getglobal("ExhibitionMapFrameEditFrame"):Hide()
  end
end

function PEC_ExhibitionRecomendFrameClose_OnClcik()
  getglobal("ExhibitionRecomendFrame"):Hide()
end

function ExhibitionRecomendFrame_OnShow()
  getglobal("ExhibitionMapFramePage1"):setDealMsg(false)
  getglobal("ExhibitionRecomendFrameTitleFrameName"):SetText(GetS(20531))
end

function ExhibitionRecomendFrame_OnHide()
  getglobal("ExhibitionMapFramePage1"):setDealMsg(true)
end

function PEC_ExhibitionMapFrame_OnShow()
  if t_exhibitionMap.isExpert then
    getglobal("ExhibitionMapFrameTabsTab3"):Show()
  else
    getglobal("ExhibitionMapFrameTabsTab3"):Hide()
  end
  PEC_MapTabState(t_exhibitionMap.defaultSelect)
  PEC_ExhibitionMapArchiveSwitch(t_exhibitionMap.defaultSelect)
  PEC_DownLoadEvaluateMap()
  local mask_btn = getglobal("ExhibitionMapFrameEditFrameMask")
  local height = getglobal("ExhibitionMapFrame"):GetRealHeight()
  local width = getglobal("ExhibitionMapFrame"):GetRealWidth()
  mask_btn:SetHeight(height)
  mask_btn:SetWidth(width)
  GetInst("CloudArchiveService"):GetMyCloudArchiveList(function()
    if getglobal("ExhibitionMapFrameTabs"):IsShown() then
      PEC_ExhibitionMapArchiveSwitch(t_exhibitionMap.curSelectTab)
    end
  end)
end

function PEC_ExhibitionMapFrame_OnHide()
  t_exhibitionMap.curSelectMapIndex = 1
  t_exhibitionMap.curSelectTab = 1
  if IsMapDetailInfoShown() and not g_fromDetailInfoPanelHeadIcon then
    HideMapDetailInfo()
  end
end

function PEC_ExhibitionInfoPage1_OnShow()
end

function PEC_ExhibitionInfoPage1_OnHide()
end

function PEC_MapTabBtn_OnClick(index)
  local id
  if index then
    id = index
  else
    id = this:GetClientID()
  end
  if IsLookSelf() then
    local tb = {
      "MyWorksContent",
      "MyFavoritesContent",
      "AppraisalContent"
    }
    if 1 <= id and id <= 3 then
      standReportEvent("7", "PERSONAL_INFO_MAP", tb[id], "click")
    end
  else
    local tb = {
      "PLAYER_WORKS",
      "PLAYER_FAVORITES",
      "APPRAISAL"
    }
    local clickComp = {
      "PlayerWorksContent",
      "PlayerFavoritesContent",
      "AppraisalContent"
    }
    if 1 <= id and id <= 3 then
      standReportEvent("43", "PLAYER_INFO_MAP", clickComp[id], "click")
      standReportEvent("43", tb[id], "-", "view")
    end
  end
  t_exhibitionMap.curSelectTab = id
  PEC_MapTabState(id)
  PEC_ExhibitionMapArchiveSwitch(id)
  local btn_edit = getglobal("ExhibitionMapFrameEditFrame")
  if btn_edit and btn_edit:IsShown() then
    btn_edit:Hide()
  end
end

function PEC_MapEditFrameMask_OnClick()
  if getglobal("ExhibitionMapFrameEditFrame"):IsShown() then
    getglobal("ExhibitionMapFrameEditFrame"):Hide()
  end
end

function PEC_MapArchiveEditBtn_OnClick()
  local btn_edit = getglobal("ExhibitionMapFrameEditFrame")
  local id = this:GetParentFrame():GetClientID()
  if btn_edit then
    if btn_edit:IsShown() and t_exhibitionMap.curSelectMapIndex == id then
      btn_edit:Hide()
    else
      local frame_name = "ExhibitionMapFrameEditFrame"
      local ui_hideBtn = getglobal(frame_name .. "HideBtn")
      local ui_recommendBtn = getglobal(frame_name .. "RecommendBtn")
      local ui_frame = getglobal(frame_name)
      local ui_bkg = getglobal(frame_name .. "Bkg")
      if t_exhibitionMap.curSelectTab == 1 then
        ui_hideBtn:Show()
        ui_recommendBtn:SetPoint("top", frame_name, "top", 0, 131)
        ui_frame:SetHeight(200)
        ui_bkg:SetHeight(200)
      elseif t_exhibitionMap.curSelectTab == 2 then
        ui_hideBtn:Hide()
        ui_recommendBtn:SetPoint("top", frame_name, "top", 0, 72)
        ui_frame:SetHeight(140)
        ui_bkg:SetHeight(140)
      end
      t_exhibitionMap.curSelectMapIndex = id
      local hideBtn = getglobal("ExhibitionMapFrameEditFrameHideBtn")
      local map = t_exhibitionMap.getCurSelectMap()
      if map then
        if t_exhibitionMap.curSelectTab == 1 then
          standReportEvent("7", "MY_WORKS", "MapCardMore", "click", {
            slot = tostring(id),
            ctype = "1",
            cid = tostring(map.owid)
          })
        elseif t_exhibitionMap.curSelectTab == 2 then
          standReportEvent("7", "MY_FAVORITES", "MapCardMore", "click", {
            slot = tostring(id),
            ctype = "1",
            cid = tostring(map.owid)
          })
        elseif t_exhibitionMap.curSelectTab == 3 then
          standReportEvent("7", "APPRAISAL", "MapCardMore", "click", {
            slot = tostring(id),
            ctype = "1",
            cid = tostring(map.owid)
          })
        end
        UpdateSingleArchiveDownloadState(btn_edit, map)
        local hideBtnNormal = getglobal("ExhibitionMapFrameEditFrameHideBtnNormal")
        local hideBtnPushed = getglobal("ExhibitionMapFrameEditFrameHideBtnPushedBG")
        local topBtn = getglobal("ExhibitionMapFrameEditFrameTopBtn")
        local topBtnNormal = getglobal("ExhibitionMapFrameEditFrameTopBtnNormal")
        local topBtnPushed = getglobal("ExhibitionMapFrameEditFrameTopBtnPushedBG")
        if map.open == 2 then
          getglobal("ExhibitionMapFrameEditFrameHideBtnText"):SetText(GetS(20529))
          topBtn:Disable()
          topBtnNormal:SetGray(true)
          topBtnPushed:SetGray(true)
        else
          getglobal("ExhibitionMapFrameEditFrameHideBtnText"):SetText(GetS(20528))
          topBtn:Enable()
          topBtnNormal:SetGray(false)
          topBtnPushed:SetGray(false)
        end
        if t_exhibitionMap.mapTop.owid and map.owid == t_exhibitionMap.mapTop.owid then
          getglobal("ExhibitionMapFrameEditFrameTopBtnText"):SetText(GetS(20530))
          hideBtn:Disable()
          hideBtnNormal:SetGray(true)
          hideBtnPushed:SetGray(true)
        else
          getglobal("ExhibitionMapFrameEditFrameTopBtnText"):SetText(GetS(1054))
          hideBtn:Enable()
          hideBtnNormal:SetGray(false)
          hideBtnPushed:SetGray(false)
        end
        standReportEvent("7", "MAP_CARD_MORE_POPUP", "-", "view")
        standReportEvent("7", "MAP_CARD_MORE_POPUP", "StickPost", "view")
        standReportEvent("7", "MAP_CARD_MORE_POPUP", "Recommendation", "view")
      end
      local btnName = "ExhibitionMapFramePage1Cell" .. id
      local top1 = getglobal(btnName):GetRealTop()
      local top2 = getglobal("ExhibitionMapFramePage1"):GetRealTop()
      btn_edit:SetPoint("topright", btnName, "topright", 0, 43)
      btn_edit:Show()
    end
  end
end

function PEC_MapArchiveFuncBtn_OnClick()
  local id = this:GetParentFrame():GetClientID()
  local map = {}
  local funcBtnUi
  if t_exhibition.isHost and t_exhibitionMap.curSelectTab ~= 3 then
    map = t_exhibitionMap.getCurSelectMap()
    funcBtnUi = getglobal("ExhibitionMapFrameEditFrameFuncBtn")
  else
    map = t_exhibitionMap.tab[t_exhibitionMap.curSelectTab].maplist[id]
    funcBtnUi = getglobal(this:GetParentFrame():GetName() .. "FuncBtn")
  end
  if map then
    if HandleGmMapCommands(map) then
      return
    end
    PEC_MapFuncBtn(funcBtnUi, map, {fromUiLabel = CurLabel, fromUiPart = nil})
  end
end

function jumpMapDetails_OnClick()
  local selectMap = t_exhibitionMap.thumbMapList[t_ExhibitionCenter.selectMap]
  if selectMap then
    if setReportParamsCache then
      setReportParamsCache("7", "PERSONAL_INFO_HOMEPAGE", "MyMapCard")
    end
    ShowMiniWorksMapDetailByMapID(selectMap.owid)
    if getglobal("MiniWorksFrameSearch1"):IsShown() then
      statisticsGameEventNew(41111, "more", AccountManager:getUin(), selectMap.owid)
    end
  end
end

function ExhibitionInfoMore_OnClick()
  if t_ExhibitionCenter.curSelectTabID == t_ExhibitionCenter.define.tabMap and ns_data.IsGameFunctionProhibited("p", 10585, 10586) then
    return
  end
  if t_exhibition:CheckOtherProfileBlackStat() then
    ShowGameTips(string.format(GetS(10593), GetS(3034)))
    return
  end
  for i = 1, #t_ExhibitionCenter.tab do
    if t_ExhibitionCenter.curSelectTabID == i and t_ExhibitionCenter.tab[i].moreBtn_OnClick then
      t_ExhibitionCenter.tab[i].moreBtn_OnClick()
    end
  end
  if t_ExhibitionCenter.curSelectTabID == t_ExhibitionCenter.define.tabHome then
    getglobal("ExhibitionMapFrame"):Show()
    statisticsGameEvent(701, "%s", "OnClick", "%lls", "PlayerCenterMapBtn")
  end
end

function ExhibitionInfoPage1MoreBtn_OnClick()
  getglobal("ExhibitionMapFrame"):Show()
end

function ExhibitionAchieveSuccessFrame_OnShow()
  if GetInst("MiniUIManager") then
    GetInst("MiniUIManager"):PushUIViewToHistory("ExhibitionAchieveSuccessFrame", {enableEscapeClose = true, onAccelKey_Escape = ExhibitionAchieveSuccessFrameCloseBtn_OnClick}, true, true)
  end
end

function ExhibitionAchieveSuccessFrameCloseBtn_OnClick()
  standReportEvent("7", "MEDAL_REWARD_POPUP", "Close", "click")
  getglobal("ExhibitionAchieveSuccessFrame"):Hide()
  getglobal("ExhibitionInfoPage4AchievementSlider"):setDealMsg(true)
end

function ExhibitionRewardFrame_OnShow()
  print("ExhibitionRewardFrame_OnShow:")
  getglobal("ExhibitionInfoPage4AchievementSlider"):setDealMsg(false)
  getglobal("ExhibitionRewardFrameTitleFrameName"):SetText(GetS(20604))
end

function ExhibitionRewardFrame_Hide()
  getglobal("ExhibitionInfoPage4AchievementSlider"):setDealMsg(true)
end

function PEC_ShowPlayerInfo()
  local playerInfo = t_exhibition.getPlayerInfo()
  if playerInfo == nil then
    Log("get playerinfo is fail :PEC_ShowPlayerInfo()")
    return
  end
  local frame_name = t_exhibition:getUiName()
  local isSelf = t_exhibition.isHost
  local ui_name = getglobal(frame_name .. "RoleInfoName")
  local ui_uin = getglobal(frame_name .. "RoleInfoUin")
  local ui_friendNum = getglobal(frame_name .. "FriendNumFont")
  local ui_friendNum2 = getglobal(frame_name .. "FriendNumFont2")
  local ui_rewardNum = getglobal(frame_name .. "RewardNumFont")
  local ui_rewardNum2 = getglobal(frame_name .. "RewardNumFont2")
  local ui_focusNum = getglobal(frame_name .. "FocusNumFont")
  local ui_focusNum2 = getglobal(frame_name .. "FocusNumFont2")
  local ui_hotNum = getglobal(frame_name .. "HotNumFont")
  local ui_hotNum2 = getglobal(frame_name .. "HotNumFont2")
  local ui_gender = getglobal(frame_name .. "RoleInfoGender")
  local ui_title = getglobal("ExhibitionInfoTitle")
  local ui_commentName = getglobal("ExhibitionInfoPage1AhutorCommentName")
  local ui_homeland = getglobal(frame_name .. "HomeLandBtn")
  local ui_homefruit = getglobal(frame_name .. "HomeFruitBtn")
  if ui_homeland then
    repeat
      break -- pseudo-goto
    until true
    if IsEnableHomeLand and IsEnableHomeLand() then
      standReportEvent("7", "PERSONAL_INFO_HOMEPAGE", "HomelandButton", "view")
      standReportEvent("43", "PLAYER_INFO_HOMEPAGE", "HomelandButton", "view", {
        standby1 = (UinGetMyFriendsBrief(t_exhibition.uin or 0) and {"1"} or {"0"})[1]
      })
      ui_homeland:Show()
    else
      ui_homeland:Hide()
    end
  end
  gPCE_SetReturnFlag(0)
  if ui_homefruit then
    local uin = t_exhibition.uin
    local isEnableHomeLand = true or IsEnableHomeLand and IsEnableHomeLand()
    local isMyHomeFruit = uin and uin == AccountManager:getUin()
    if isMyHomeFruit and isEnableHomeLand then
      local _redDotData = NewRedDotMgr:GetRedDotData(NewRedDotConst.E_DataType.HomeFruit)
      NewRedDotMgr:UpdateOldUI(getglobal("PlayerExhibitionCenterHomeFruitBtn"), _redDotData.redDotType, _redDotData.redDotNum)
      ui_homefruit:Show()
    else
      ui_homefruit:Hide()
    end
  end
  PEC_Tools.SetUiTextSelfAdaptionScale(ui_title, GetS(20536))
  if AccountManager.data_update then
    AccountManager:data_update()
  end
  local nickName = PEC_GetShowPlayerNickName(isSelf)
  local _, bVip = G_VipNamePreFixEntrency(ui_name, t_exhibition.uin, nickName, {
    r = 61,
    g = 69,
    b = 70
  })
  local vipIconWidth = bVip and VIP_ICON_WIDTH or 0
  ui_gender:SetPoint("left", "PlayerExhibitionCenterRoleInfoName", "left", 10 + ui_name:GetTextExtentWidth(nickName) + vipIconWidth, -5)
  if isAbroadEvn() == false and IsOverseasVer() == false then
    local renameState = AccountManager.get_rename_review and AccountManager.get_rename_review() or 0
    local isReview = tonumber(renameState) == 3
    PEC_ShowRenameReviewUI(isReview)
  else
    PEC_ShowRenameReviewUI(false)
  end
  ui_uin:SetText(GetS(3070) .. ":" .. tostring(getShortUin(t_exhibition.uin)))
  ui_friendNum:SetText(playerInfo.friend_count)
  ui_friendNum2:SetText(playerInfo.friend_count)
  ui_focusNum:SetText(playerInfo.attention_count)
  ui_focusNum2:SetText(playerInfo.attention_count)
  ui_hotNum:SetText(playerInfo.popularity_count)
  ui_hotNum2:SetText(playerInfo.popularity_count)
  if playerInfo.tips and playerInfo.tips.total then
    ui_rewardNum:SetText(playerInfo.tips.total)
    ui_rewardNum2:SetText(playerInfo.tips.total)
  else
    ui_rewardNum:SetText(0)
    ui_rewardNum2:SetText(0)
  end
  PEC_ShowConnoisseur(playerInfo.expert, getShortUin(t_exhibition.uin))
  PEC_SetGenderPic(ui_gender, playerInfo.gender)
  PEC_ShowQQVIPIcon(t_exhibition.uin)
  PEC_SetPlayerHead(playerInfo.headIndexFile, playerInfo.head_frame_id)
  PEC_ShowSkinModel()
  IsFirstShowSkinModel = true
  t_exhibition:ShowHideVersionUIEnd(t_exhibition.isHost)
  PEC_PlayerCenterStateShow(t_exhibition.isHost)
  PlayerCenterQueryPlayerWorkSpaceInfo(getShortUin(t_exhibition.uin))
  PEC_RefreshNewHomePage(frame_name)
end

function PEC_GetShowPlayerNickName(isSelf)
  local nickName = ""
  if isSelf then
    nickName = AccountManager:getBlueVipIconStr(AccountManager:getUin()) .. ReplaceFilterString(AccountManager:getNickName())
  else
    local playerInfo = t_exhibition.getPlayerInfo()
    nickName = ReplaceFilterString(playerInfo.NickName or "")
  end
  return nickName
end

function PEC_ShowRenameReviewUI(isReview)
  local uiName = t_exhibition:getUiName()
  local roleInfoName = uiName .. "RoleInfo"
  local isAbroadEvn = isAbroadEvn() or IsOverseasVer()
  if not isAbroadEvn and isReview and t_exhibition.isHost then
    getglobal(roleInfoName .. "NameCheck"):Show()
    getglobal(roleInfoName .. "NameCheck"):SetText(GetS(20669), 1, 170, 16)
    if t_exhibition:isThreeVerOpen() then
      getglobal(roleInfoName .. "Name"):SetPoint("topleft", roleInfoName, "topleft", 116, 7)
    else
      getglobal(roleInfoName .. "Name"):SetPoint("topleft", roleInfoName, "topleft", 116, 29)
    end
  else
    getglobal(roleInfoName .. "NameCheck"):Hide()
    getglobal(roleInfoName .. "Name"):SetPoint("topleft", roleInfoName, "topleft", 110, 7)
  end
  getglobal(roleInfoName .. "RealnameInfoFrame"):SetPoint("left", roleInfoName .. "Gender", "right", 10, 0)
  getglobal(roleInfoName .. "PhoneBindingIcon"):SetPoint("left", roleInfoName .. "RealnameInfoFrame", "right", 10, -2)
  getglobal(roleInfoName .. "QQVipIcon"):SetPoint("left", roleInfoName .. "PhoneBindingIcon", "right", 12, -2)
end

function PEC_RefleshNick(data)
  if data and data.result and tonumber(data.result) == 1 and data.new_name then
    local nickName = ReplaceFilterString(data.new_name)
    getglobal("LobbyFrameHeadInfoRoleName"):SetText(nickName)
    local nameFrame = GetMiniLobbyRoleInfoNameRichTextFrame()
    if nameFrame then
      nameFrame:SetText(AccountManager:getBlueVipIconStr(AccountManager:getUin()) .. nickName, 53, 84, 84)
    end
    local uiName = getglobal("PlayerExhibitionCenterRoleInfoName")
    local namStr, bVip = G_VipNamePreFixEntrency(uiName, AccountManager:getUin(), AccountManager:getBlueVipIconStr(AccountManager:getUin()) .. nickName, {
      r = 61,
      g = 69,
      b = 70
    })
    local vipIconWidth = bVip and 22 or 0
    local width = uiName:GetTextExtentWidth(namStr) + vipIconWidth
    getglobal("PlayerExhibitionCenterRoleInfoGender"):SetPoint("left", "PlayerExhibitionCenterRoleInfoName", "left", width + 10, -5)
    getglobal("GameSetFrameBaseLayersScrollName"):SetText(nickName)
    getglobal("PlayerCenterDataEditPage1NickNameName"):SetText(nickName)
  end
end

function PEC_GetMapRospond()
  print("PEC_GetMapRospond:")
  local mapNum = #t_exhibitionMap.thumbMapList
  if mapNum and mapNum < 0 then
    Log("map num is error : PEC_GetMapRospond()")
    mapNum = 0
  end
  if mapNum <= 0 then
    PEC_NoneMapShowExhibition()
  else
    PEC_SetCoverMap(t_ExhibitionCenter.selectMap)
    PEC_ShowMapComment(t_ExhibitionCenter.selectMap)
    PEC_MapThumbSliderLayout(mapNum)
    if t_exhibition:isLookSelf() and t_exhibitionMap.tab[1] and t_exhibitionMap.tab[1].maplist and 0 < #t_exhibitionMap.tab[1].maplist then
      local maplist = t_exhibitionMap.tab[1].maplist
      local chosenMapCount = 0
      print("checkChosenMap111:")
      local myUin = AccountManager:getUin()
      for i = 1, #maplist do
        if maplist[i] and maplist[i].author_uin and maplist[i].author_uin == myUin then
          print("i = ", i)
          print("mapname = ", maplist[i].name)
          print("author_uin = ", maplist[i].author_uin)
          if maplist[i].display_rank and (maplist[i].display_rank == 2 or maplist[i].display_rank == 1) then
            print("is chosenmap:")
            chosenMapCount = chosenMapCount + 1
          end
        end
      end
      ArchievementGetInstance().func:checkChosenMapCount(chosenMapCount)
    end
  end
end

function PEC_NoneMapShowExhibition()
  local frameName = "ExhibitionInfoPage1"
  local ui_pic = getglobal(frameName .. "CoverPic")
  local ui_tagBkg = getglobal(frameName .. "CoverTagBkg")
  local ui_tagName = getglobal(frameName .. "CoverTagName")
  local ui_labelBkg = getglobal(frameName .. "CoverLabelBkg")
  local ui_labelName = getglobal(frameName .. "CoverLabelName")
  local ui_name = getglobal(frameName .. "CoverName")
  local ui_down = getglobal(frameName .. "CoverDown")
  local ui_downIcon = getglobal(frameName .. "CoverDownIcon")
  local ui_comment = getglobal(frameName .. "CoverComment")
  local ui_commentIcon = getglobal(frameName .. "CoverCommentIcon")
  local ui_mapType = getglobal(frameName .. "CoverTypeName")
  local ui_mapPic = getglobal(frameName .. "CoverTypePic")
  ui_tagName:Hide()
  ui_tagBkg:Hide()
  ui_labelBkg:Hide()
  ui_labelName:Hide()
  ui_tagName:Hide()
  ui_down:Hide()
  ui_downIcon:Hide()
  ui_commentIcon:Hide()
  ui_comment:Hide()
  ui_mapPic:Hide()
  ui_mapType:Hide()
  ui_pic:SetTexture(mapservice.thumbnailDefaultTexture)
  if t_exhibition.isHost then
    ui_name:SetText(GetS(20540))
  else
    ui_name:SetText(GetS(20540))
  end
  for i = 2, PEC_MaxMaps do
    local cell = getglobal(frameName .. "ThumbSliderCell" .. i)
    cell:Hide()
  end
  local ui_cellCheck = getglobal(frameName .. "ThumbSliderCell1Checked")
  local ui_cellNormal = getglobal(frameName .. "ThumbSliderCell1Normal")
  ui_cellCheck:Show()
  ui_cellNormal:SetTexture(mapservice.thumbnailDefaultTexture)
  getglobal(frameName .. "AhutorCommentContent"):SetText(GetS(20533))
end

function PEC_ShowMapComment(index)
  local map = t_exhibitionMap.thumbMapList[index]
  if map == nil then
    return
  end
  local ui_comment = getglobal("ExhibitionInfoPage1AhutorCommentContent")
  local mapComment
  if t_exhibitionMap.recommendList and t_exhibitionMap.recommendList[map.owid] then
    mapComment = t_exhibitionMap.recommendList[map.owid].txt
  else
    mapComment = GetS(178)
  end
  if string.len(mapComment) > 150 then
    mapComment = string.sub(mapComment, 1, 150)
  end
  mapComment = DefMgr:filterString(mapComment)
  ui_comment:SetText(mapComment)
end

function PEC_MapThumbSliderLayout(num)
  if type(num) ~= "number" or num < 0 then
    Log("num is error :PEC_MapThumbSliderLayout(num)")
    return
  end
  local maplist = t_exhibitionMap.thumbMapList
  local sliderName = "ExhibitionInfoPage1ThumbSlider"
  local ui_plane = getglobal(sliderName .. "Plane")
  local hight = 0
  for i = 1, PEC_MaxMaps do
    local ui_cell = getglobal(sliderName .. "Cell" .. i)
    if i <= num then
      if i == t_ExhibitionCenter.selectMap then
        getglobal(sliderName .. "Cell" .. t_ExhibitionCenter.selectMap .. "Checked"):Show()
      else
        getglobal(sliderName .. "Cell" .. i .. "Checked"):Hide()
      end
      ui_cell:Show()
      GetMapThumbnail(maplist[i], sliderName .. "Cell" .. i .. "Normal")
      ui_cell:SetClientID(i)
      ui_cell:SetPoint("top", sliderName .. "Plane", "top", 0, hight)
      hight = hight + 77
    else
      ui_cell:Hide()
    end
  end
  ui_plane:SetHeight(math.max(470, hight))
end

function PEC_ThumbMapState(index)
  if index <= 0 or index > PEC_MaxMaps then
    return
  end
  local sliderName = "ExhibitionInfoPage1ThumbSlider"
  for i = 1, PEC_MaxMaps do
    if i <= #t_exhibitionMap.thumbMapList then
      if i == t_ExhibitionCenter.selectMap then
        getglobal(sliderName .. "Cell" .. t_ExhibitionCenter.selectMap .. "Checked"):Show()
      else
        getglobal(sliderName .. "Cell" .. i .. "Checked"):Hide()
      end
    end
  end
end

function PEC_SetCoverMap(index)
  local map = t_exhibitionMap.thumbMapList[index]
  if map == nil then
    return
  end
  local plane_name = "ExhibitionInfoPage1Cover"
  GetMapThumbnail(map, plane_name .. "Pic")
  local ui_typeName = getglobal(plane_name .. "LabelName")
  local ui_mapName = getglobal(plane_name .. "Name")
  local ui_tagBkg = getglobal(plane_name .. "TagBkg")
  local ui_tagName = getglobal(plane_name .. "TagName")
  local ui_cover = getglobal(plane_name)
  local ui_mapType = getglobal(plane_name .. "TypeName")
  local ui_mapPic = getglobal(plane_name .. "TypePic")
  if map.author_uin == t_exhibition.uin then
    ui_mapType:Hide()
    ui_mapPic:Hide()
    ui_mapType:SetText(GetS(20548))
  else
    ui_mapType:Show()
    ui_mapPic:Show()
    ui_mapType:SetText(GetS(897))
  end
  local gameLabel = tonumber(map.label) or 0
  if gameLabel == 0 then
    gameLabel = GetLabel2Owtype(map.worldtype or 0)
  end
  SetRoomTag(nil, ui_typeName, gameLabel)
  local mapname = map.name or ""
  if string.len(mapname) > 30 then
    mapname = string.sub(mapname, 1, 30) .. "..."
  end
  ui_mapName:SetText(mapname)
  local display_rank = map.display_rank or 0
  if display_rank == 0 then
    ui_tagBkg:Hide()
    ui_tagName:Hide()
  elseif display_rank == 1 then
    ui_tagBkg:Show()
    ui_tagBkg:SetTexUV("label_map_hot")
    ui_tagName:Show()
    ui_tagName:SetText(GetS(3842))
    ui_tagName:SetTextColor(55, 54, 49)
  elseif display_rank == 2 then
    ui_tagBkg:Show()
    ui_tagBkg:SetTexUV("label_map_selection")
    ui_tagName:Show()
    ui_tagName:SetText(GetS(3843))
    ui_tagName:SetTextColor(55, 54, 49)
  elseif display_rank == 3 then
    ui_tagBkg:Hide()
    ui_tagName:Hide()
  end
  local download_num = map.download_count or 0
  if lang_show_as_K() and 1000 < download_num then
    getglobal(plane_name .. "Down"):SetText(string.format("%0.1f", download_num / 1000) .. "K")
  elseif 10000 < download_num then
    getglobal(plane_name .. "Down"):SetText(string.format("%0.1f", download_num / 10000) .. GetS(3841))
  else
    getglobal(plane_name .. "Down"):SetText(tostring(download_num))
  end
  local comment_num = map.comment_num or 0
  getglobal(plane_name .. "Comment"):SetText(tostring(comment_num) .. GetS(6027))
end

function PEC_SetGenderPic(ui_pic, gender)
  if ui_pic then
    if gender == 1 then
      ui_pic:SetTexUV("icon_male.png")
      ui_pic:SetWidth(25)
      ui_pic:SetHeight(25)
    elseif gender == 2 then
      ui_pic:SetTexUV("icon_female.png")
      ui_pic:SetWidth(25)
      ui_pic:SetHeight(25)
    else
      ui_pic:SetTexUV("icon_sex.png")
      ui_pic:SetWidth(28)
      ui_pic:SetHeight(10)
    end
  end
  if if_show_gender and not if_show_gender() then
    ui_pic:Hide()
  end
end

function PEC_SetPlayerHeadFile(playerInfo)
  print("PEC_SetPlayerHeadFile:")
  local url_ = playerInfo.head_url
  local checked_ = playerInfo.head_checked
  if url_ and 3 < #url_ then
    print("111:")
    local file_name_ = g_photo_root .. getHttpUrlLastPart(url_) .. "_"
    
    local function downloadPng_head_cb()
      Log("call downloadPng_head_cb, file=" .. file_name_)
      if t_exhibition:isLookSelf() then
        print("setkv:head_pic_cache:file_name_ = " .. file_name_)
        setkv("head_pic_cache", file_name_)
      end
      playerInfo.headIndexFile = file_name_
      PEC_SetPlayerHead(playerInfo.headIndexFile, playerInfo.head_frame_id)
    end
    
    ns_http.func.downloadPng(url_, file_name_, nil, nil, downloadPng_head_cb)
  elseif url_ == "d" then
    print("222:")
    playerInfo.headIndexFile = "ui/roleicons/" .. GetHeadIconIndex() .. ".png"
    if t_exhibition:isLookSelf() then
      setkv("head_pic_cache", nil)
      PEC_SetPlayerHead(playerInfo.headIndexFile, playerInfo.head_frame_id)
    end
  elseif url_ == "f" then
    print("333:")
    if t_exhibition:isLookSelf() then
      setkv("head_pic_cache", nil)
    end
  else
    print("444:")
  end
end

function PEC_SetHeadCheckState(ui_pic, ui_str)
end

function PEC_SetPlayerHead(file_name, frame_id)
  local getglobal = _G.getglobal
  local ui_name = t_exhibition:getUiName()
  if not t_exhibition.isHost and t_exhibition:CheckProfileBlackStat() then
    getglobal(ui_name .. "RoleInfoHeadIcon"):SetTexture("ui/snap_jubao.png")
    showPicNoStretch(ui_name .. "RoleInfoHeadIcon")
  elseif t_exhibition.isHost then
    showPicNoStretch(ui_name .. "RoleInfoHeadIcon")
    HeadCtrl:CurrentHeadIcon(GetMiniLobbyRoleInfoIconFrameName())
    HeadCtrl:CurrentHeadIcon(ui_name .. "RoleInfoHeadIcon")
  elseif file_name and string.find(file_name, "data/http/") then
    getglobal(ui_name .. "RoleInfoHeadIcon"):SetTexture(file_name)
    showPicNoStretch(ui_name .. "RoleInfoHeadIcon")
  else
    HeadCtrl:SetPlayerHeadByUin(ui_name .. "RoleInfoHeadIcon", t_exhibition.uin, t_exhibition.playerinfo.Model, t_exhibition.playerinfo.SkinID)
  end
  local frameFile = PEC_GetHeadFrameName(frame_id)
  getglobal(ui_name .. "RoleInfoHeadNormal"):SetTexture(frameFile)
  getglobal(ui_name .. "RoleInfoHeadPushedBG"):SetTexture(frameFile)
  getglobal("ExhibitionInfoPage1AhutorCommentHeadIcon"):SetTexture(file_name)
  getglobal("ExhibitionInfoPage1AhutorCommentHeadNormal"):SetTexture(frameFile)
  getglobal("ExhibitionInfoPage1AhutorCommentHeadPushedBG"):SetTexture(frameFile)
  getglobal("PlayerCenterDataEditPage1HeadBtnHead"):SetTexture(file_name)
  getglobal("PlayerCenterDataEditPage1HeadBtnFrame"):SetTexture(frameFile)
  resetAllHead()
end

function PEC_GetHeadFrameName(head_id_)
  if head_id_ == nil then
    head_id_ = 1
  end
  if not g_heads_frame_config_map then
    g_heads_frame_config_map = loadwwwcache("res.HeadFrameDef")
    g_heads_frame_config_map[1] = {
      FrameID = 1,
      ItemID = 1,
      StringID = 5300,
      Group = 1
    }
  end
  if g_heads_frame_config_map[head_id_] and g_heads_frame_config_map[head_id_].IsActive and g_heads_frame_config_map[head_id_].IsActive == 1 then
    local path_ = "ui/headframes/" .. head_id_ .. ".gif"
    if gFunc_isFileExist then
      if gFunc_isFileExist(path_) then
        return path_
      else
        local path_png_ = "ui/headframes/" .. head_id_ .. ".png"
        if gFunc_isFileExist(path_png_) then
          return path_png_
        else
          return "ui/headframes/1.png"
        end
      end
    else
      return "ui/headframes/" .. head_id_ .. ".png"
    end
  else
    local suffix
    if GetClientInfo():isAndroid() then
      suffix = ".ktx"
    elseif GetClientInfo():isApple() then
      suffix = ".pvr"
    else
      suffix = ".png"
    end
    local path_ = "ui/headframes/" .. head_id_ .. suffix
    if gFunc_isFileExist then
      if gFunc_isFileExist(path_) then
        return "ui/headframes/" .. head_id_ .. ".png"
      else
        local path_png_ = "ui/headframes/" .. head_id_ .. ".png"
        if gFunc_isFileExist(path_png_) then
          return path_png_
        else
          return "ui/headframes/1.png"
        end
      end
    else
      return "ui/headframes/" .. head_id_ .. ".png"
    end
  end
end

function PEC_ShowSkinModel(bNotAni)
  ZoneDetachPlayerCenterUIModel()
  local roleview = getglobal(t_exhibition:getModelViewUiName())
  roleview:setCameraWidthFov(30)
  roleview:setCameraLookAt(0, 220, -1200, 0, 128, 0)
  roleview:setActorPosition(0, 30, -320)
  local player = ZoneGetPlayer2Model()
  if player then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      roleview:attachActorBody(player, 0, false)
    else
      player:attachUIModelView(roleview, 0, false)
    end
    player:setScale(1)
    if not bNotAni then
      roleview:playActorAnim(100100, 0)
      ZonePlayAnim(player, false, 1)
    end
  else
    return
  end
end

function PEC_ExhibitionTab(index)
  print("PEC_ExhibitionTab:")
  print(gDebugTraceback())
end

function PEC_ExhibitionMap()
  getglobal("ExhibitionInfoMore"):Show()
end

function PEC_ExhibitionDynamic()
  ZoneDynamicTabOnClick()
end

function PEC_ExhibitionAlbum(index)
  local getglobal = _G.getglobal
  local photoList = t_ExhibitionCenter.getPhotoFileList()
  local PhotoInfo = t_ExhibitionCenter.getPhotoInfo()
  local cellName = "ExhibitionInfoPage3CommentSliderCell"
  local ui_plane = getglobal("ExhibitionInfoPage3CommentSliderPlane")
  local showNum = 6
  if PhotoInfo and PhotoInfo.photo_unlock and PhotoInfo.photo_unlock == t_ExhibitionCenter.photoMax then
    showNum = t_ExhibitionCenter.photoMax
  elseif PhotoInfo and PhotoInfo.photo_unlock and showNum <= PhotoInfo.photo_unlock then
    local tempNum = PhotoInfo.photo_unlock % 2
    if tempNum == 1 then
      showNum = PhotoInfo.photo_unlock + 1
    else
      showNum = PhotoInfo.photo_unlock + 2
    end
  end
  LayoutManagerFactory:newRelativeOffsetGridLayoutManager():setRelativeTo("ExhibitionInfoPage3CommentSliderPlane"):addRegularUICount(cellName, t_ExhibitionCenter.photoMax):setHorizontal():setBoxItemWidth(345):setBoxItemHeight(279):setMarginX(24):setMarginY(38):setOffsetX(46):setOffsetY(0):setMaxColumn(3):layoutAll(showNum):hideRestUI():resetPlaneWithMinimalSize(1104, 535):recycle()
  for i = 1, showNum do
    local ui_cell = getglobal(cellName .. i)
    local ui_pic = getglobal(cellName .. i .. "Pic")
    local ui_picNone = getglobal(cellName .. i .. "PicNone")
    local ui_lockBtn = getglobal(cellName .. i .. "Lock")
    local ui_addBtn = getglobal(cellName .. i .. "Add")
    local ui_examinePic = getglobal(cellName .. i .. "Label")
    local ui_examineText = getglobal(cellName .. i .. "LabelText")
    local ui_praiseBtn = getglobal(cellName .. i .. "PraiseBtn")
    local ui_praiseIcon = getglobal(cellName .. i .. "PraiseBtnIcon")
    local ui_praiseFont = getglobal(cellName .. i .. "PraiseBtnFont")
    local pic_name = cellName .. i .. "Pic"
    ui_picNone:Hide()
    ui_praiseBtn:Hide()
    if PhotoInfo and PhotoInfo.photo_unlock and i <= PhotoInfo.photo_unlock then
      ui_pic:Hide()
      local photoFile = photoList[i]
      if photoFile then
        if t_exhibition.isHost then
          ui_cell:Enable()
          local code = photoFile.checked
          if code == 1 then
            ui_examineText:Hide()
            ui_examinePic:Hide()
            ui_praiseBtn:Show()
          elseif code == 2 then
            ui_examineText:Show()
            ui_examinePic:Show()
            ui_examineText:SetText(GetS(3468))
          else
            ui_examineText:Show()
            ui_examinePic:Show()
            ui_examineText:SetText(GetS(3469))
          end
        else
          ui_examineText:Hide()
          ui_examinePic:Hide()
          ui_praiseBtn:Show()
        end
        ui_praiseFont:SetTextColor(255, 255, 255)
        if photoFile.ppc then
          ui_praiseFont:SetText("\239\188\136" .. photoFile.ppc .. "\239\188\137")
        else
          ui_praiseFont:SetText("\239\188\1360\239\188\137")
        end
        ui_lockBtn:Hide()
        ui_addBtn:Hide()
        if not IsLookSelf() and t_exhibition:CheckProfileBlackStat(ns_playercenter.op_uin) then
          ui_pic:SetTextureCentrally("ui/snap_jubao.png")
          ui_pic:Show()
        else
          local function no_stretch()
            showPicNoStretch(pic_name)
            
            ui_pic:Show()
          end
          
          ns_http.func.downloadPng(photoFile.url, photoFile.filename .. "_", nil, pic_name, no_stretch)
        end
      else
        ui_lockBtn:Hide()
        ui_examineText:Hide()
        ui_examinePic:Hide()
        if t_exhibition.isHost then
          ui_addBtn:Show()
        else
          ui_picNone:Show()
          ui_addBtn:Hide()
        end
      end
    else
      ui_pic:Hide()
      ui_lockBtn:Show()
      if t_exhibition.isHost then
        ui_lockBtn:Enable()
      else
        ui_lockBtn:Disable()
      end
      ui_addBtn:Hide()
      ui_examineText:Hide()
      ui_examinePic:Hide()
    end
  end
end

function PEC_ExhibitionAchievement(index)
  print("PEC_ExhibitionAchievement:")
  UIAchievementMgr:Init()
end

function PEC_MapTabState(index)
  local tabName = "ExhibitionMapFrameTabsTab"
  for i = 1, 3 do
    local ui_selected = getglobal(tabName .. i .. "Checked")
    local ui_text = getglobal(tabName .. i .. "Name")
    local tabInfo = t_exhibitionMap.getTabInfo(i)
    if index == i then
      ui_selected:Show()
      ui_text:SetTextColor(76, 76, 76)
    else
      ui_selected:Hide()
      ui_text:SetTextColor(191, 228, 227)
    end
  end
end

function PEC_ShowOneArchiveMap(archui, map)
  if not archui then
    return
  end
  local options = {hideRankTag = false}
  local archname = archui:GetName()
  if map then
    local mapname = map.name or ""
    getglobal(archname .. "Name"):SetText(ReplaceFilterString(mapname))
    GetMapThumbnail(map, archname .. "Pic")
    local download_num = map.download_count or 0
    if lang_show_as_K() and 1000 < download_num then
      getglobal(archname .. "Down"):SetText(string.format("%0.1f", download_num / 1000) .. "K")
    elseif 10000 < download_num then
      getglobal(archname .. "Down"):SetText(string.format("%0.1f", download_num / 10000) .. GetS(3841))
    else
      getglobal(archname .. "Down"):SetText(tostring(download_num))
    end
    local comment_num = map.comment_num
    getglobal(archname .. "Comment"):SetText(tostring(comment_num) .. GetS(6027))
    local gameLabel = tonumber(map.label) or 0
    if gameLabel == 0 then
      gameLabel = GetLabel2Owtype(map.worldtype or 0)
    end
    SetRoomTag(getglobal(archname .. "LabelIcon"), getglobal(archname .. "LabelName"), gameLabel)
    local display_rank = map.display_rank or 0
    if display_rank == 0 or options.hideRankTag then
      getglobal(archname .. "TagBkg"):Hide()
      getglobal(archname .. "TagName"):Hide()
    elseif display_rank == 1 then
      getglobal(archname .. "TagBkg"):Show()
      getglobal(archname .. "TagBkg"):SetTexUV("label_map_hot")
      getglobal(archname .. "TagName"):Show()
      getglobal(archname .. "TagName"):SetText(GetS(3842))
      getglobal(archname .. "TagName"):SetTextColor(55, 54, 49)
    elseif display_rank == 2 then
      getglobal(archname .. "TagBkg"):Show()
      getglobal(archname .. "TagBkg"):SetTexUV("label_map_selection")
      getglobal(archname .. "TagName"):Show()
      getglobal(archname .. "TagName"):SetText(GetS(3843))
      getglobal(archname .. "TagName"):SetTextColor(55, 54, 49)
    elseif display_rank == 3 then
      getglobal(archname .. "TagBkg"):Hide()
      getglobal(archname .. "TagName"):Hide()
    end
    local labelFrame = getglobal(archname .. "EditLabel")
    local labelFramePic = getglobal(archname .. "EditLabelPic")
    local labelFrameIcon = getglobal(archname .. "EditLabelIcon")
    labelFrame:Hide()
    if t_exhibitionMap.curSelectTab == 3 then
    else
      if map.open == 2 then
        labelFrame:Show()
        labelFramePic:SetTexUV("label_map_hide")
        labelFrameIcon:SetTexUV("icon_hide_white")
        labelFrameIcon:SetSize(17, 11)
      else
      end
      if t_exhibitionMap.mapTop.owid and map.owid == t_exhibitionMap.mapTop.owid then
        labelFrame:Show()
        labelFramePic:SetTexUV("label_map_top")
        labelFrameIcon:SetTexUV("icon_top")
        labelFrameIcon:SetSize(17, 8)
      elseif map.open ~= 2 then
      end
    end
    local ui_recommend = getglobal(archname .. "Recommend")
    local ui_EditBtn = getglobal(archname .. "EditBtn")
    local mapComment
    if t_exhibitionMap.curSelectTab ~= 3 then
      if t_exhibitionMap.recommendList and t_exhibitionMap.recommendList[map.owid] then
        mapComment = GetS(15500) .. "\r\n" .. t_exhibitionMap.recommendList[map.owid].txt
      elseif map.memo ~= nil and map.memo ~= "" then
        mapComment = GetS(15501) .. "\r\n" .. map.memo
      else
        mapComment = GetS(178)
        if t_exhibition.isHost then
          mapComment = GetS(20532)
        else
          mapComment = GetS(20533)
        end
      end
    elseif t_exhibitionMap.curSelectTab == 3 then
      if map.push_comments[1] and map.push_comments[1].msg then
        mapComment = unescape(map.push_comments[1].msg)
      else
        mapComment = ""
      end
    end
    mapComment = DefMgr:filterString(mapComment)
    ui_recommend:SetText(mapComment)
    UpdateSingleArchiveDownloadState(archui, map)
    if t_exhibition.isHost and t_exhibitionMap.curSelectTab ~= 3 then
      ui_EditBtn:Show()
    else
      ui_EditBtn:Hide()
    end
  else
    getglobal(archname .. "Pic"):SetTexture("")
  end
end

function PEC_ExhibitionMapArchiveSwitch(index)
  local maplist = t_exhibitionMap.tab[index].maplist
  local panelName = "ExhibitionMapFramePage1"
  local ui_panel = getglobal(panelName)
  local emptyFrame = getglobal("ExhibitionMapFrameEmptyFrame")
  if maplist and 0 < #maplist then
    ui_panel:Show()
    emptyFrame:Hide()
    local num = #maplist
    for i = num, 1, -1 do
      if GetInst("CloudArchiveService"):IsMyCloudArchive(maplist[i].owid) then
        table.remove(maplist, i)
      end
    end
    num = #maplist
    PEC_MapArchiveCellsLayout(num)
    if num <= 0 then
      return
    end
    for i = 1, num do
      local ui_cell = getglobal(panelName .. "Cell" .. i)
      PEC_ShowOneArchiveMap(ui_cell, maplist[i])
    end
  else
    ui_panel:Hide()
    emptyFrame:Show()
  end
end

function PEC_MapArchiveCellsLayout(num)
  print("\230\181\139\232\175\149\228\184\170\228\186\186\228\184\173\229\191\131 num=", num)
  LayoutManagerFactory:newRelativeOffsetGridLayoutManager():setRelativeTo("ExhibitionMapFramePage1Plane"):addRegularUICount("ExhibitionMapFramePage1Cell", 100):setHorizontal():setBoxItemWidth(256):setBoxItemHeight(329):setMarginX(8):setMarginY(8):setOffsetX(2):setOffsetY(12):setMaxColumn(4):layoutAll(num):hideRestUI():resetPlaneWithMinimalSize(1050, 570):recycle()
  local planeHeight = getglobal("ExhibitionMapFramePage1Plane"):GetRealHeight2()
  local listHeight = getglobal("ExhibitionMapFramePage1"):GetRealHeight2()
  print("\230\181\139\232\175\149\228\184\170\228\186\186\228\184\173\229\191\131 planeHeight=", planeHeight, ",listHeight=", listHeight)
  if planeHeight < listHeight then
    getglobal("ExhibitionMapFramePage1Plane"):SetHeight(listHeight)
  end
end

function PEC_MapFuncBtn(funcBtnUi, map, options)
  Log("MapFuncBtn_OnClick btn=" .. funcBtnUi:GetName())
  options = options or {}
  if funcBtnUi and map then
    if getglobal(funcBtnUi:GetName() .. "Name1"):IsShown() then
      local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(map.owid)
      if mapIsBreakLaw == 1 then
        ShowGameTips(GetS(10559), 3)
        return
      elseif mapIsBreakLaw == 2 then
        ShowGameTips(GetS(3636), 3)
        return
      end
      local supportlang = map.translate_supportlang or 0
      local sourcelang = map.translate_sourcelang or 0
      if 0 >= supportlang - math.pow(2, sourcelang) then
        supportlang = -1
      end
      MapDownloadReportMgr:TryReportMapDownload(map.owid, supportlang)
      downloadMapSign = true
      if getglobal("MiniWorksFrame"):IsShown() then
        options.statisticsDownload = true
        DownloadMap(map, options)
      else
        DownloadMap(map, options)
      end
    elseif getglobal(funcBtnUi:GetName() .. "Name2"):IsShown() then
      local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(map.owid)
      if mapIsBreakLaw == 1 then
        ShowGameTips(GetS(10561), 3)
        return
      elseif mapIsBreakLaw == 2 then
        ShowGameTips(GetS(3636), 3)
        return
      end
      if EnterDownloadedMap(map) then
        statisticsGameEvent(707, "%d", statisticsType, "%lld", map.owid)
        UIFrameMgr:hideAllFrame()
        ShowLoadingFrame()
      end
    elseif getglobal(funcBtnUi:GetName() .. "Name3"):IsShown() then
      StopDownloadMap(map)
    end
  end
end

function PEC_DownLoadEvaluateMap()
  local mapIdList = {}
  if t_exhibitionMap.isExpert and #t_exhibitionMap.evaluateList > 0 then
    for i = 1, #t_exhibitionMap.evaluateList do
      table.insert(mapIdList, t_exhibitionMap.evaluateList[i].fn)
    end
  end
  if 0 < #mapIdList then
    ReqExpertMapInfo(mapIdList, PEC_RespEvaluatemap, nil, {"normal", "select"}, t_exhibition.uin)
  end
end

function PEC_UpdatePlayerCenterState()
  local frame_name = t_exhibition:getUiName()
  local ui_Friend = getglobal(frame_name .. "Friend")
  local ui_attention = getglobal(frame_name .. "Focus")
  local ui_FriendIcon = getglobal(frame_name .. "FriendIcon")
  local ui_attentionIcon = getglobal(frame_name .. "FocusIcon")
  if ui_attention:IsShown() then
    local uin = t_exhibition.uin
    if GetFlowingPlayerData(uin) then
      ui_attentionIcon:SetTexUV("icon_like_h")
    else
      ui_attentionIcon:SetTexUV("icon_like_n")
    end
  end
  if ui_Friend:IsShown() then
    if CanAddUinAsFriend(t_exhibition.uin) then
      ui_Friend:Enable()
      ui_FriendIcon:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
      ui_FriendIcon:SetTexUV("icon_addFriend")
      ui_FriendIcon:SetWidth(34)
      ui_FriendIcon:SetHeight(34)
    else
      ui_Friend:Disable()
      ui_FriendIcon:SetTextureHuiresXml("ui/mobile/texture2/friend.xml")
      ui_FriendIcon:SetTexUV("icon_isFriend")
      ui_FriendIcon:SetWidth(34)
      ui_FriendIcon:SetHeight(34)
    end
  end
end

function PEC_PlayerCenterStateShow(isSelf)
  local frame_name = t_exhibition:getUiName()
  local ui_Friend = getglobal(frame_name .. "Friend")
  local ui_attention = getglobal(frame_name .. "Focus")
  if isSelf then
    ui_Friend:Hide()
    ui_attention:Hide()
  else
    ui_Friend:Show()
    ui_attention:Show()
    standReportEvent("43", "PLAYER_INFO_HOMEPAGE", "", "view", {
      standby3 = t_exhibition.uin
    })
    standReportEvent("43", "PLAYER_INFO_HOMEPAGE", "FriendRequestButton", "view", {
      standby3 = t_exhibition.uin
    })
    standReportEvent("43", "PLAYER_INFO_HOMEPAGE", "FollowButton", "view", {
      standby3 = t_exhibition.uin
    })
    threadpool:delay(0.15, function()
      PEC_UpdatePlayerCenterState()
    end)
  end
end

function PEC_BeginUploadPhoto(index)
  local photoInfo = t_ExhibitionCenter.getPhotoInfo()
  if photoInfo and index <= photoInfo.photo_unlock then
    function t_ExhibitionCenter.upload_pic_callback()
      if gFunc_isStdioFileExist(g_photo_root .. "photo_upload_tmp.png") then
        ns_http.func.upload_md5_file_pre(PEC_BeginUploadPhotoPre_cb)
        
        getglobal("ExhibitionInfoPage3CommentSliderCell" .. index .. "Add"):Hide()
        getglobal("ExhibitionInfoPage3CommentSliderCell" .. index .. "BarBkg"):Show()
        getglobal("ExhibitionInfoPage3CommentSliderCell" .. index .. "Bar"):Show()
      else
        Log("cancel upload")
      end
    end
    
    if GetClientInfo():showImagePicker(g_photo_root .. "photo_upload_tmp.png", 1) then
    else
      t_ExhibitionCenter.upload_pic_callback = nil
      Log("showImagePicker = false")
    end
  end
end

function PEC_BeginUploadPhotoPre_cb(ret_)
  if string.sub(ret_, 1, 3) == "ok:" then
    local upload_url_ = string.sub(ret_, 4)
    upload_url_ = string_trim(upload_url_)
    Log("[" .. upload_url_ .. "]")
    ns_http.func.upload_md5_file(g_photo_root .. "photo_upload_tmp.png", upload_url_, PEC_BeginUploadPhoto_cb)
  else
    Log("PlayerCenterFrame_uploadPhotoPre_cb = false")
  end
end

function PEC_BeginUploadPhoto_cb(ret, token_)
  if ret == 200 then
    print("PEC_BeginUploadPhoto_cb:111:")
    getglobal("ExhibitionInfoPage3CommentSliderCell" .. t_ExhibitionCenter.selectPhotoId .. "BarBkg"):Hide()
    getglobal("ExhibitionInfoPage3CommentSliderCell" .. t_ExhibitionCenter.selectPhotoId .. "Bar"):Hide()
    if token_ and string.sub(token_, 1, 3) == "ok:" then
      print("PEC_BeginUploadPhoto_cb:222:")
      local sub_token_ = string.sub(token_, 4)
      sub_token_ = string_trim(sub_token_)
      Log("[" .. sub_token_ .. "]")
      local file_path_ = g_photo_root .. "photo_upload_tmp.png"
      local seq_ = PEC_GetPhotoUploadIndex()
      t_ExhibitionCenter.uploadPhotoId = seq_
      if seq_ ~= -1 then
        print("PEC_BeginUploadPhoto_cb:333:")
        ns_http.func.set_user_profile_photo(file_path_, seq_, sub_token_, PEC_SetPlayerProfilePhoto_cb)
        t_exhibition.self_data_dirty = true
      end
    end
  else
    if token_ and token_ == "progress" then
      ret = ret or 0
      local width = tonumber(ret) or 0
      width = width / 200 * 316
      print("PEC_BeginUploadPhoto_cb: width = ", width)
      getglobal("ExhibitionInfoPage3CommentSliderCell" .. t_ExhibitionCenter.selectPhotoId .. "Bar"):SetWidth(width or 0)
    else
    end
  end
end

function PEC_SetPlayerProfilePhoto_cb(ret_)
  if string.sub(ret_, 1, 3) == "ok:" then
    local upload_url_ = string.sub(ret_, 4)
    upload_url_ = string_trim(upload_url_)
    Log("[" .. upload_url_ .. "]")
    PEC_Rename_photo_pic_to_md5("photo_upload_tmp.png")
    PEC_SetPlayerPhotoByUrl(upload_url_)
    ExhibitionLeftTabBtnTemplate_OnClick(t_ExhibitionCenter.define.tabPhoto)
  else
    operate_fail()
  end
end

function PEC_Rename_photo_pic_to_md5(file_name)
  Log("call rename_photo_pic_to_md5")
  local f1_ = g_photo_root .. file_name
  local md5_ = gFunc_getBigFileMd5(f1_)
  local f2_ = g_photo_root .. md5_ .. ".png"
  gFunc_renameStdioPath(f1_, f2_)
end

function PEC_SetPlayerPhotoByUrl(url_)
  if url_ and 3 < #url_ then
    local file_name_ = g_photo_root .. getHttpUrlLastPart(url_)
    local i = t_ExhibitionCenter.selectPhotoId
    t_ExhibitionCenter.photoFileList[i] = t_ExhibitionCenter.photoFileList[i] or {}
    t_ExhibitionCenter.photoFileList[i].url = url_
    t_ExhibitionCenter.photoFileList[i].filename = file_name_
    if t_ExhibitionCenter.uploadPhotoId ~= -1 then
      table.insert(t_ExhibitionCenter.photoServerIndex, t_ExhibitionCenter.uploadPhotoId)
      t_ExhibitionCenter.uploadPhotoId = -1
    end
    if t_ExhibitionCenter.photoFileList[i] then
      t_ExhibitionCenter.photoFileList[i].checked = 0
    end
    PEC_RefreshUI()
  end
end

function PEC_UnlockPhoto()
  ns_http.func.unlockCost("unlock_photo", PEC_UnlockPhoto_cb)
end

function PEC_UnlockPhoto_cb(ret_)
  Log("call beginUnlockPhoto_cb=" .. ret_)
  if AccountManager.data_update then
    AccountManager:data_update()
  end
  if string.sub(ret_, 1, 3) == "ok:" then
    local ret_code_ = string.sub(ret_, 4)
    ret_code_ = string_trim(ret_code_)
    Log("ret_code=" .. (ret_code_ or "0"))
    ret_code_ = tonumber(ret_code_)
    if 3 < ret_code_ then
      local photoInfo = t_ExhibitionCenter.getPhotoInfo()
      if photoInfo then
        photoInfo.photo_unlock = ret_code_
      end
      ShowGameTips(GetS(3476), 3)
    else
      ShowGameTips(GetS(3474), 3)
    end
  else
    ShowGameTips(GetS(3474), 3)
  end
  t_exhibition.self_data_dirty = true
  PEC_RefreshUI()
  getglobal("UnlockPhotoFrame"):Hide()
end

function PEC_PhotoEditDel_cb(ret)
  if string.sub(ret, 1, 3) == "ok:" then
    table.remove(t_ExhibitionCenter.photoFileList, t_ExhibitionCenter.selectPhotoId)
    table.remove(t_ExhibitionCenter.photoServerIndex, t_ExhibitionCenter.selectPhotoId)
    PEC_RefreshUI()
    ExhibitionLeftTabBtnTemplate_OnClick(t_ExhibitionCenter.define.tabPhoto)
  else
    Log("delete photo is fail :PEC_PhotoEditDel_cb()")
  end
end

function PEC_RefreshUI()
  PEC_ShowPlayerInfo()
  ExhibitionLeftTabBtnTemplate_OnClick(t_ExhibitionCenter.define.tabPhoto)
  if getglobal("ExhibitionMapFrame"):IsShown() then
    PEC_ExhibitionMapArchiveSwitch(t_exhibitionMap.curSelectTab)
  end
end

function PEC_ShowConnoisseur(expert, uin)
  local uiName = t_exhibition:getUiName()
  local btn_name = uiName .. "ConnoisseurBtn"
  local phone_bindingN = uiName .. "RoleInfoPhoneBindingIconNormal"
  local phone_bindingR = uiName .. "RoleInfoPhoneBindingIconRedTag"
  local stat = expert and expert.stat or 0
  local level = expert and expert.level or 0
  if stat == 2 then
    getglobal(btn_name):Show()
    if not getkv("connoisseur_guide") and t_exhibition.isHost then
      getglobal(btn_name .. "Effect"):Show()
      local cardid = IsLookSelf() and "PERSONAL_INFO_HOMEPAGE" or "PLAYER_INFO_HOMEPAGE"
      standReportEvent(IsLookSelf() and "7" or "43", cardid, "ConnoisseurIcon", "view")
      getglobal(btn_name .. "Effect"):SetUVAnimation(100, true)
    end
    local index = level + 1
    local uvName = "cwjsj_huizhang0" .. index
    getglobal(btn_name .. "Normal"):SetTexUV(uvName)
    getglobal(btn_name .. "PushedBG"):SetTexUV(uvName)
  else
    getglobal(btn_name):Hide()
  end
  print("PEC_ShowConnoisseur", RealNameAuthSwitch, expert)
  local realNameFrame = getglobal("PlayerExhibitionCenterRoleInfoRealnameInfoFrame")
  local realNameFrameBg = getglobal("PlayerExhibitionCenterRoleInfoRealnameInfoFrameBg")
  local realNameFrameFont = getglobal("PlayerExhibitionCenterRoleInfoRealnameInfoFrameFont")
  if t_exhibition.isHost and AccountManager.get_channel_realname_info then
    local retTab = AccountManager:get_channel_realname_info() or {}
    if retTab.isrealname then
      realNameFrame:Show()
      if retTab.use_channel_realname then
        realNameFrameFont:SetText(GetS(1000935))
        realNameFrameBg:SetSize(107, 20)
      else
        realNameFrameFont:SetText(GetS(1000934))
        realNameFrameBg:SetSize(92, 20)
      end
    else
      realNameFrame:Hide()
    end
  else
    realNameFrame:Hide()
  end
  local hasBindedPhone = AccountManager:hasBindedPhone()
  local phoneBinding = getglobal(phone_bindingN)
  if hasBindedPhone == 1 then
    getglobal(phone_bindingR):Hide()
    phoneBinding:SetGray(false)
  elseif uin and tonumber(uin) and AccountManager:getUin() == tonumber(uin) then
    getglobal(phone_bindingR):Show()
    phoneBinding:SetGray(true)
  else
    getglobal(phone_bindingR):Hide()
  end
end

function PEC_SetBlackShow(isBlack)
  local pageName = "ExhibitionInfoPage"
  local tabName = "ExhibitionInfoTab"
  if isBlack == 1 then
    getglobal("ExhibitionInfoNull"):Show()
    getglobal("ExhibitionInfoNullTitle"):Show()
    getglobal("ExhibitionInfoNullTitle"):SetText(GetS(20543))
    getglobal("PlayerExhibitionCenterFriend"):Hide()
    getglobal("PlayerExhibitionCenterFocus"):Hide()
  else
    getglobal("ExhibitionInfoNull"):Hide()
    getglobal("ExhibitionInfoNullTitle"):Hide()
  end
  if isBlack == 1 then
    for i = 1, #t_ExhibitionCenter.tab do
      getglobal(pageName .. i):Hide()
      getglobal(tabName .. i):Disable()
    end
    return true
  else
    for i = 1, #t_ExhibitionCenter.tab do
      getglobal(tabName .. i):Enable()
    end
    return false
  end
end

function PEC_PhotoPraiseNumAdd(num)
  local index = t_ExhibitionCenter.photoPraiseIndex
  local cellName = "ExhibitionInfoPage3CommentSliderCell"
  local ui_praiseBtn = getglobal(cellName .. index .. "PraiseBtn")
  local ui_praiseIcon = getglobal(cellName .. index .. "PraiseBtnIcon")
  local ui_praiseFont = getglobal(cellName .. index .. "PraiseBtnFont")
  ui_praiseBtn:Show()
  local photoList = t_ExhibitionCenter.getPhotoFileList()
  if photoList and photoList[index] then
    local photoFile = photoList[index]
    ui_praiseFont:SetTextColor(180, 242, 128)
    if photoFile.ppc then
      ui_praiseFont:SetText("\239\188\136" .. photoFile.ppc + num .. "\239\188\137")
    else
      ui_praiseFont:SetText("\239\188\136" .. num .. "\239\188\137")
    end
  end
end

function PEC_GetPhotoUploadIndex()
  local t_index = t_ExhibitionCenter.photoServerIndex
  local isHas = true
  if #t_index == 0 then
    return 1
  end
  if t_index then
    for i = 1, t_ExhibitionCenter.photoMax do
      for k, v in pairs(t_index) do
        if v == i then
          isHas = true
          break
        else
          isHas = false
        end
      end
      if isHas == false then
        return i
      end
    end
    return -1
  end
end

function PEC_SetFromJumpFrameName(name)
  if name ~= nil then
    PEC_FromJumpFrameName = name
  end
end

function PEC_BackFormOtherFrame()
  JumpToPlayerCenter()
end

ShareToDynamic = {
  filename = "",
  md5 = "",
  isShareDynamic = false,
  t_actionParameter = {
    action = "",
    action_url = "",
    action_title = ""
  },
  SetPicName = function(self, pic_name)
    if pic_name and pic_name ~= "" then
      self.filename = pic_name
      self.md5 = gFunc_getBigFileMd5(pic_name)
    end
  end,
  GetPicName = function(self, uncheck_md5)
    if not gFunc_isStdioFileExist(self.filename) then
      return ""
    end
    if not uncheck_md5 then
      local md5 = gFunc_getBigFileMd5(self.filename)
      if md5 ~= self.md5 then
        return ""
      end
    end
    return self.filename
  end,
  SetActionParameter = function(self, action, action_url, action_title)
    if action then
      self.t_actionParameter.action = escape(action)
    end
    if action_url then
      self.t_actionParameter.action_url = escape(action_url)
    end
    if action_title then
      self.t_actionParameter.action_title = action_title or ""
    end
  end,
  Init = function(self)
    print("ShareToDynamic:Init()")
    self.isShareDynamic = true
    if ns_version and check_apiid_ver_conditions(ns_version.posting_pic, false) then
      getglobal("DynamicPublishFrameInsertPicBtn"):Enable()
    else
      getglobal("DynamicPublishFrameInsertPicBtn"):Disable()
    end
    if ns_version and check_apiid_ver_conditions(ns_version.posting_link, false) then
      getglobal("DynamicPublishFrameInsertLinkBtn"):Enable()
    else
      getglobal("DynamicPublishFrameInsertLinkBtn"):Disable()
    end
  end,
  Reset = function(self)
    print("ShareToDynamic:Reset()")
    self.isShareDynamic = false
    self.t_actionParameter.action = ""
    self.t_actionParameter.action_url = ""
    getglobal("DynamicPublishFrameInsertPicBtn"):Enable()
    getglobal("DynamicPublishFrameInsertLinkBtn"):Enable()
  end,
  AddPicture = function(self)
    print("ShareToDynamic:AddPicture()")
    local index = GetZoneDynamicMgrParam().curPicCount + 1
    local file = self:GetPicName()
    if file ~= "" then
      print("file ok:")
      print(file)
      GetZoneDynamicMgrParam().curPicCount = GetZoneDynamicMgrParam().curPicCount + 1
      local picUI = "DynamicPublishFrameDynamicPic" .. index
      local delUI = "DynamicPublishFrameDynamicPic" .. index .. "Del"
      getglobal(picUI):Show()
      getglobal(delUI):Show()
      getglobal(picUI):ReleaseTexture(file)
      if string.find(file, "thumb") then
        if Snapshot:isModifyThumbLocalFile(file) then
          getglobal(picUI):SetTexture(file)
        else
          getglobal(picUI):SetTexture("ui/snap_empty.png")
        end
      else
        getglobal(picUI):SetTexture(file)
      end
      GetZoneDynamicMgrParam().curPicSeatUsed[1] = true
      showPicNoStretch(picUI)
    else
      print("file error:")
    end
  end,
  UploadPicture = function(self, picIndex)
    print("ShareToDynamic:UploadPicture()")
    
    local function callback_pos(ret_)
      print("callback_pos:", ret_)
      if ret_ and string.sub(ret_, 1, 3) == "ok:" then
        local upload_url_ = string.sub(ret_, 4)
        upload_url_ = string_trim(upload_url_)
        print("[" .. upload_url_ .. "]")
        
        local function callback_up(ret, token_)
          print("callback_up:")
          print(ret)
          print(token_)
          if ret == 200 then
            print("successful:200:")
            if token_ and (string.sub(token_, 1, 3) == "ok:" or string.sub(token_, 1, 3) == "ok,") then
              print("ok:")
              local sub_token_ = string.sub(token_, 4)
              sub_token_ = string_trim(sub_token_)
              Log("[" .. sub_token_ .. "]")
              local file_path_ = self:GetPicName()
              if file_path_ ~= "" then
                local function callback_add(ret_)
                  print("callback_add:", ret_)
                  
                  if ret_ and ret_.ret == 0 then
                    GetZoneDynamicMgrParam().UploadedPicCount = GetZoneDynamicMgrParam().UploadedPicCount + 1
                    print("self.UploadedPicCount = " .. GetZoneDynamicMgrParam().UploadedPicCount)
                    if GetZoneDynamicMgrParam().UploadedPicCount >= GetZoneDynamicMgrParam().curPicCount then
                      print("all picture Upload Successful:")
                      GetZoneDynamicMgrParam():PushDynamic()
                      ShareToDynamic:Reset()
                    end
                  elseif ret_ == nil or ret_ < 0 then
                    ShowGameTips(GetS(146))
                    ShowLoadLoopFrame(false)
                  end
                end
                
                local md5 = self.md5
                print("md5 = " .. md5)
                local url = ns_version.proxy_url .. "/miniw/posting?act=add_posting_pic" .. "&seq=" .. picIndex .. "&md5=" .. md5 .. "&ext=png" .. "&" .. sub_token_ .. "&" .. http_getS2Act("posting")
                ShowLoadLoopFrame(true, "file:PlayerExhibitionCenter -- func:UploadPicture 1")
                ns_http.func.rpc(url, callback_add, nil, nil, true)
                getglobal("DynamicPublishFrameCommitBtn"):Disable()
                threadpool:work(function()
                  threadpool:wait(3)
                  getglobal("DynamicPublishFrameCommitBtn"):Enable()
                end)
              else
                print("file error: UploadPicture")
              end
            end
          else
            print(ret .. "..." .. token_)
            if ret == nil or ret < 0 then
              ShowGameTips(GetS(146))
              ShowLoadLoopFrame(false)
            end
          end
        end
        
        local filename = self.filename
        print("filename = " .. filename)
        ShowLoadLoopFrame(true, "file:PlayerExhibitionCenter -- func:UploadPicture 2")
        ns_http.func.upload_md5_file(filename, upload_url_, callback_up)
      else
        Log("PlayerCenterFrame_uploadHeadPre_cb = false")
        if ret_ == nil or ret_ < 0 then
          ShowGameTips(GetS(146))
          ShowLoadLoopFrame(false)
        end
      end
    end
    
    ns_http.func.upload_md5_file_pre(callback_pos)
  end
}

function PEC_SetJumpToFrameName(framename)
  print(" PEC_SetJumpToFrameName(framename)", ",framename:", framename)
  if framename ~= "" then
    PEC_JumpToFrameName = framename
    PEC_StoreFrameInfo()
  end
end

function PEC_GetJumpToFrameName()
  print("PEC_GetJumpToFrameName()", ",PEC_JumpToFrameName:", PEC_JumpToFrameName)
  if PEC_JumpToFrameName ~= "" then
    return PEC_JumpToFrameName
  end
  return nil
end

function PEC_StoreFrameInfo()
  t_frameInfo:reset()
  t_frameInfo.uin = t_exhibition.uin
  t_frameInfo.tab = t_ExhibitionCenter.curSelectTabID
  if getglobal("ExhibitionMapFrame"):IsShown() then
    t_frameInfo.isMapFrameShow = true
    getglobal("ExhibitionMapFrame"):Hide()
  end
  t_frameInfo.mapTab = t_exhibitionMap.curSelectTab
  t_frameInfo.mapIndex = t_exhibitionMap.curSelectMapIndex
  if IsMapDetailInfoShown() then
    t_frameInfo.isMapTipsFrame = true
  end
end

function PEC_ShowHistoricalFrame()
  if t_frameInfo.uin ~= nil and t_exhibition.uin == t_frameInfo.uin then
    if t_frameInfo.isMapFrameShow then
      getglobal("ExhibitionMapFrame"):Show()
    end
    getglobal(t_exhibition:getUiName()):Show()
    t_ExhibitionCenter.curSelectTabID = t_frameInfo.tab
    t_exhibitionMap.curSelectTab = t_frameInfo.mapTab
    t_exhibitionMap.curSelectMapIndex = t_frameInfo.mapIndex
    if t_frameInfo.isMapTipsFrame then
      PEC_MapFrameCell_OnClick(t_frameInfo.mapIndex)
    end
    PEC_MapTabBtn_OnClick(t_frameInfo.mapIndex)
    PEC_RefreshUI()
    t_frameInfo:reset()
  end
end

function PEC_SetCloseCallBack(callBack)
  t_exhibition.closeCallBackFunc = callBack
end

UIAchievementMgr = {}
AchievementDefine = {}
PEC_Tools = {}
local AchievementData = {}
local PEC_AchievementPanel = {}
local PEC_AchievementNewPanel = {}
local PEC_ExhibitionRewardPanel = {}
local PEC_AchieveSuccessPanel = {}
local PEC_ObtainAchieveRewardPanel = {}
local PEC_ShareAchievePanel = {}
local PECAchieveShare = true
local PECFpsShow = true
AchievementDefine = {
  ShowAchievementPanel = "ShowAchievementPanel",
  ShowAchieveSuccessPanel = "ShowAchieveSuccessPanel",
  ShowAchieveRewardPanel = "ShowAchieveRewardPanel",
  SelectAchievelevelCell = "SelectAchievelevelCell",
  SetUseAchieveSuccess = "SetUseAchieveSuccess",
  CancelUseAchieve = "CancelUseAchieve",
  ObtainAchieveIncrementData = "ObtainAchieveIncrementData",
  ObtainAchieveRewardSuccess = "ObtainAchieveRewardSuccess",
  ShowObtainAchieveRewardPanel = "ShowObtainAchieveRewardPanel",
  SetNeedExhibitAchieveData = "SetNeedExhibitAchieveData",
  ExhibitPanelUseAchieve = "ExhibitPanelUseAchieve",
  UpdateAchieveMainPanelRedTag = "UpdateAchieveMainPanelRedTag",
  StartSnapshotForAchieveShare = "StartSnapshotForAchieveShare",
  EndSnapshotForAchieveShare = "EndSnapshotForAchieveShare",
  ShowAchievementPopPanel = "ShowAchievementPopPanel"
}
PEC_AchievementPanel = {
  achieveMgr = nil,
  panelName = nil,
  maxCell = 40,
  OnLoad = function(self)
    self.panelName = PEC_AchievementPanel
    self.achieveMgr = UIAchievementMgr
    self:OnRegisterEvent()
  end,
  OnRegisterEvent = function(self)
    self.achieveMgr:RegisterEvent(AchievementDefine.ShowAchievementPanel, self.panelName)
    self.achieveMgr:RegisterEvent(AchievementDefine.SetUseAchieveSuccess, self.panelName)
    self.achieveMgr:RegisterEvent(AchievementDefine.CancelUseAchieve, self.panelName)
    self.achieveMgr:RegisterEvent(AchievementDefine.ObtainAchieveIncrementData, self.panelName)
    self.achieveMgr:RegisterEvent(AchievementDefine.UpdateAchieveMainPanelRedTag, self.panelName)
  end,
  OnEvent = function(self, eventName, data)
    if eventName == AchievementDefine.ShowAchievementPanel then
      self:ShowAchievementMainPanel()
      self:UpdateRedTag()
    elseif eventName == AchievementDefine.SetUseAchieveSuccess then
      self:ShowUseAchieveLabel()
    elseif eventName == AchievementDefine.CancelUseAchieve then
      self:HideUseAchieveLabel()
    elseif eventName == AchievementDefine.ObtainAchieveIncrementData then
      self:UpdateRedTag()
    elseif eventName == AchievementDefine.UpdateAchieveMainPanelRedTag then
      self:UpdateRedTag()
    end
  end,
  ShowOneAchievementCell = function(self, uiName, achieveData, isUse)
    local cellName = uiName
    local ui_cell = getglobal(cellName)
    local ui_name = getglobal(cellName .. "Text")
    local ui_getTime = getglobal(cellName .. "TimeText")
    local ui_useLabel = getglobal(cellName .. "Label")
    local ui_redTag = getglobal(cellName .. "RedTag")
    local ui_iconBtn = getglobal(cellName .. "AchievementBtn" .. "Icon")
    local ui_frameBtn = getglobal(cellName .. "AchievementBtn" .. "Frame")
    local ui_noneBtn = getglobal(cellName .. "AchievementBtn" .. "None")
    local ui_TextBtn = getglobal(cellName .. "AchievementBtn" .. "Text")
    local ui_effect = getglobal(cellName .. "AchievementBtn" .. "Mask")
    if isUse and t_exhibition.isHost then
      ui_useLabel:Show()
    else
      ui_useLabel:Hide()
    end
    ui_effect:Hide()
    if achieveData and next(achieveData) ~= nil then
      ui_name:SetText(GetS(achieveData.title))
      ui_cell:SetClientID(achieveData.id)
      local icon_Res = self.achieveMgr:GetIconResources(achieveData.id)
      local frame_Res = self.achieveMgr:GetFrameResources(achieveData.achieve_level)
      ui_iconBtn:Show()
      ui_frameBtn:Show()
      if icon_Res and icon_Res.icon_name then
        ui_iconBtn:SetTextureHuiresXml("ui/mobile/texture2/achievement.xml")
        ui_iconBtn:SetTexUV(icon_Res.icon_name .. ".png")
      end
      if achieveData.achieve_time then
        local time = GetS(20600, self.achieveMgr:GetTimeStamp(achieveData.achieve_time))
        ui_getTime:Show()
        ui_getTime:SetText(time)
        ui_frameBtn:SetGray(false)
        ui_iconBtn:SetGray(false)
        ui_noneBtn:Hide()
        ui_TextBtn:Hide()
        if achieveData.achieve_level == 4 then
          ui_effect:Show()
          ui_effect:SetTexture("ui/mobile/effect/ico_medalf_4.png")
          ui_effect:SetUVAnimation(100, true)
        elseif achieveData.achieve_level == 5 then
          ui_effect:Show()
          ui_effect:SetTexture("ui/mobile/effect/ico_medalf_5.png")
          ui_effect:SetUVAnimation(100, true)
        end
        if frame_Res ~= nil then
          ui_frameBtn:SetTextureHuiresXml("ui/mobile/texture2/achievement.xml")
          ui_frameBtn:SetTexUV(frame_Res .. ".png")
        end
      else
        ui_frameBtn:SetTextureHuiresXml("ui/mobile/texture2/achievement.xml")
        ui_frameBtn:SetTexUV("cj_wood.png")
        ui_frameBtn:SetGray(true)
        ui_iconBtn:SetGray(true)
        ui_getTime:Hide()
        ui_noneBtn:Hide()
        ui_TextBtn:Show()
      end
      ui_redTag:Hide()
      if achieveData.achieve_to_get and achieveData.achieve_to_get == 1 and t_exhibition.isHost and getglobal(t_exhibition:getUiName()):IsShown() then
        ui_redTag:Show()
        ui_getTime:SetText(GetS(3702))
        ui_getTime:Show()
        ui_TextBtn:Hide()
      end
    end
  end,
  SetAllAchievementLayerout = function(self, num)
    local sliderName = "ExhibitionInfoPage4AchievementSlider"
    if not getglobal(t_exhibition:getUiName()):IsShown() then
      sliderName = "BlockSetHonorFrameAchievementSlider"
    end
    local planeName = sliderName .. "Plane"
    if num <= 0 then
      getglobal(sliderName):Hide()
    else
      getglobal(sliderName):Show()
    end
    local x = 0
    local y = 0
    for i = 1, self.maxCell do
      local ui_Cell = getglobal(sliderName .. "Cell" .. i)
      if num >= i then
        local row = math.ceil(i / 4)
        local cel = (i - 1) % 4 + 1
        x = 18 + (cel - 1) * 254
        y = (row - 1) * 325
        ui_Cell:Show()
        ui_Cell:SetClientID(i)
        ui_Cell:SetPoint("topleft", planeName, "topleft", x, y)
      else
        ui_Cell:Hide()
      end
    end
    local ui_plane = getglobal(planeName)
    y = y + 325
    ui_plane:SetHeight(503 < y and y or 503)
  end,
  ShowAchievementState = function(self, data)
    local ui_name = "ExhibitionInfoPage4AchievementState"
    local ui_panel = getglobal(ui_name)
    local ui_achieveObtain = getglobal(ui_name .. "Num")
    local ui_achieveAllNum = getglobal(ui_name .. "AllNum")
    local ui_achieveBar = getglobal(ui_name .. "Bar")
    local ui_rewardPic = getglobal(ui_name .. "RewardBtnPic")
    local ui_redTag = getglobal(ui_name .. "RewardBtnRedTag")
    local ui_text = getglobal(ui_name .. "Text")
    local bodyBkg = getglobal("ExhibitionInfoPage4BodyBkg")
    if t_exhibition.isHost then
      ui_panel:Show()
      bodyBkg:SetAnchorOffset(0, 125)
    else
      ui_panel:Hide()
      bodyBkg:SetAnchorOffset(0, 50)
      return
    end
    PEC_Tools.SetUiTextSelfAdaptionWidth(ui_text, GetS(20594))
    if data then
      PEC_Tools.SetUiTextSelfAdaptionWidth(ui_achieveObtain, data.Num)
      PEC_Tools.SetUiTextSelfAdaptionWidth(ui_achieveAllNum, "/" .. data.AllNum)
      local value = (data.Num - data.LastNum) / (data.AllNum - data.LastNum)
      if data.Num == data.AllNum then
        value = 1
      end
      if 1 < value then
        value = 1
      end
      ui_achieveBar:SetWidth(value * 820)
      SetItemIcon(ui_rewardPic, data.RewardId)
      if data.NeedGetGift == 1 then
        ui_redTag:Show()
      else
        ui_redTag:Hide()
      end
      local uiFrame = "ExhibitionRewardFrameRewardPage"
      PEC_Tools.SetUiTextSelfAdaptionWidth(getglobal(uiFrame .. "Num"), data.Num)
      PEC_Tools.SetUiTextSelfAdaptionWidth(getglobal(uiFrame .. "AllNum"), "/" .. data.AllNum)
      getglobal(uiFrame .. "Bar"):SetWidth(value * 820)
    end
  end,
  ShowAchievementMainPanel = function(self)
    local data = self.achieveMgr:GetAchievementPanelData()
    if data and next(data) ~= nil then
      self:ShowAchievePanelBeforeGetData()
      self:ShowAchievementState(data.achieveValue)
      local panelName = "ExhibitionInfoPage4AchievementSliderCell"
      local ui_none = getglobal("ExhibitionInfoPage4EmptyFrame")
      local ui_noneTip = getglobal("ExhibitionInfoPage4EmptyFrameTip")
      local honorFrame = "BlockSetHonorFrameAchievementSliderCell"
      ui_none:Hide()
      local allAchieveData = self:SortAchieveData(data)
      if #allAchieveData <= 0 and t_exhibition.isHost == false then
        ui_none:Show()
        ui_noneTip:SetText(GetS(20596))
      end
      local achieveNum = #allAchieveData
      self:SetAllAchievementLayerout(achieveNum)
      local uiIndex = 0
      for i = 1, data.AllNum do
        if allAchieveData[i] and allAchieveData[i] ~= nil then
          uiIndex = uiIndex + 1
          local cellName = panelName .. uiIndex
          local cellName2 = honorFrame .. uiIndex
          local curUseAchieve = self.achieveMgr:GetCurUseAchieve()
          local isUse = false
          if curUseAchieve and next(curUseAchieve) ~= nil and curUseAchieve.id == allAchieveData[i].id then
            isUse = true
          end
          if getglobal(t_exhibition:getUiName()):IsShown() then
            self:ShowOneAchievementCell(cellName, allAchieveData[i], isUse)
          else
            self:ShowOneAchievementCell(cellName2, allAchieveData[i], false)
          end
        end
      end
    end
  end,
  SortAchieveData = function(self, data)
    local allAchieveData = {}
    local t_hasAchieve = {}
    local t_otherAchieve = {}
    if data.AllAchieve then
      for k, v in pairs(data.AllAchieve) do
        if v.achieve_time then
          table.insert(t_hasAchieve, v)
        else
          table.insert(t_otherAchieve, v)
        end
      end
    end
    if t_exhibition.isHost then
      for k, v in pairs(data.AllAchieve) do
        table.insert(allAchieveData, v)
      end
      for i = 1, #allAchieveData do
        for j = 1, #allAchieveData - i do
          if allAchieveData[j].id > allAchieveData[j + 1].id then
            local temp = allAchieveData[j]
            allAchieveData[j] = allAchieveData[j + 1]
            allAchieveData[j + 1] = temp
          end
        end
      end
      table.sort(allAchieveData, function(a, b)
        local vote_list = {
          [1025] = true,
          [1026] = true,
          [1027] = true,
          [1028] = true
        }
        local is_a_vote = vote_list[a.id] or false
        local is_b_vote = vote_list[b.id] or false
        if is_a_vote == is_b_vote then
          return a.id < b.id
        else
          return is_a_vote
        end
        return false
      end)
      return allAchieveData
    else
      for i = 1, #t_hasAchieve do
        for j = 1, #t_hasAchieve - i do
          if t_hasAchieve[j].id > t_hasAchieve[j + 1].id then
            local temp = t_hasAchieve[j]
            t_hasAchieve[j] = t_hasAchieve[j + 1]
            t_hasAchieve[j + 1] = temp
          end
        end
      end
      table.sort(t_hasAchieve, function(a, b)
        local vote_list = {
          [1025] = true,
          [1026] = true,
          [1027] = true,
          [1028] = true
        }
        local is_a_vote = vote_list[a.id] or false
        local is_b_vote = vote_list[b.id] or false
        if is_a_vote == is_b_vote then
          return a.id < b.id
        else
          return is_a_vote
        end
        return false
      end)
      return t_hasAchieve
    end
  end,
  ShowUseAchieveLabel = function(self)
    local data = self.achieveMgr:GetAchievementPanelData()
    local panelName = "ExhibitionInfoPage4AchievementSliderCell"
    local curUseAchieve = self.achieveMgr:GetCurUseAchieve()
    for i = 1, data.AllNum do
      local ui_cell = getglobal(panelName .. i)
      local ui_label = getglobal(panelName .. i .. "Label")
      local id = ui_cell:GetClientID()
      if id == curUseAchieve.id then
        ui_label:Show()
      else
        ui_label:Hide()
      end
    end
  end,
  HideUseAchieveLabel = function(self)
    local data = self.achieveMgr:GetAchievementPanelData()
    local panelName = "ExhibitionInfoPage4AchievementSliderCell"
    for i = 1, data.AllNum do
      local ui_label = getglobal(panelName .. i .. "Label")
      ui_label:Hide()
    end
  end,
  UpdateRedTag = function(self)
    prin("\230\150\176\231\186\162\231\130\185\231\179\187\231\187\159-\228\184\170\228\186\186\228\184\173\229\191\131-\230\136\144\229\176\177-\230\155\180\230\150\176\231\186\162\231\130\185", gDebugTraceback())
    local data = self.achieveMgr:GetAchievementPanelData()
    if data == nil or next(data) == nil then
      return
    end
    local hasReceive = false
    local cellName = "ExhibitionInfoPage4AchievementSliderCell"
    for i = 1, data.AllNum do
      local id = getglobal(cellName .. i):GetClientID()
      getglobal(cellName .. i .. "RedTag"):Hide()
      if 1000 < id then
        local achieve_to_get = data.AllAchieve[id].achieve_to_get
        if achieve_to_get == 1 and t_exhibition.isHost then
          getglobal(cellName .. i .. "RedTag"):Show()
          hasReceive = true
        end
      end
    end
    local reward_data = self.achieveMgr:GetAchieveRewardData()
    local rewardList
    if reward_data then
      rewardList = reward_data.rewardList
    end
    local reward_redTag = "ExhibitionInfoPage4AchievementStateRewardBtnRedTag"
    local ui_rewardRedTag = getglobal(reward_redTag)
    ui_rewardRedTag:Hide()
    if rewardList then
      for k, v in pairs(rewardList) do
        if v.stat == 1 and t_exhibition.isHost then
          ui_rewardRedTag:Show()
          return
        end
      end
    end
    if not ui_rewardRedTag:IsShown() then
      self.achieveMgr.t_data.achieve_gifts_to_get = 0
    end
    local ui_tabRedTag = getglobal("PlayerExhibitionCenterLeftTabBtn4RedTag")
    if ui_rewardRedTag:IsShown() or hasReceive then
      self.achieveMgr:SetRedTagState(true)
      if t_exhibition.isHost then
        if ui_tabRedTag then
          ui_tabRedTag:Show()
        end
      elseif ui_tabRedTag then
        ui_tabRedTag:Hide()
      end
      RefreshMiniLobbyProfileArchiveRedTag(true)
      RefreshFguiMainHeadReadTag(true)
    else
      if ui_tabRedTag then
        ui_tabRedTag:Hide()
      end
      RefreshMiniLobbyProfileArchiveRedTag(false)
      RefreshFguiMainHeadReadTag(false)
      self.achieveMgr:SetRedTagState(false)
    end
  end,
  HideAchievePanelBeforeGetData = function(self)
    getglobal("ExhibitionInfoPage4"):Hide()
    getglobal("ExhibitionInfoPage4AchievementSlider"):Hide()
  end,
  ShowAchievePanelBeforeGetData = function(self)
    if t_ExhibitionCenter.curSelectTabID ~= t_ExhibitionCenter.define.tabAchievement then
      return
    end
    getglobal("ExhibitionInfoPage4"):Show()
  end
}
PEC_AchievementNewPanel = {
  achieveMgr = nil,
  panelName = nil,
  define = {},
  maxCell = 40,
  OnLoad = function(self)
    self.panelName = PEC_AchievementNewPanel
    self.achieveMgr = UIAchievementMgr
    self.smallMedalFrameName = t_exhibition:getUiName() .. "MedalFrame"
    self.smallMedalFrame = getglobal(self.smallMedalFrameName)
    self.smallMedalFrame:Show()
    self.smallMedalFrameList = getglobal(self.smallMedalFrameName .. "ListView")
    self.emptyFrame = getglobal(self.smallMedalFrameName .. "EmptyFrame")
    self.moreBt = getglobal(self.smallMedalFrameName .. "MoreMetalBt")
    local emptyTips = getglobal(self.emptyFrame:GetName() .. "Tip")
    local emptyBkg = getglobal(self.emptyFrame:GetName() .. "Bkg")
    emptyBkg:SetWidth(261)
    emptyBkg:SetHeight(148.2)
    emptyTips:SetFontType("BlackFont24")
    emptyTips:SetText(GetS(20596))
    self.popMedalFrameName = "NewPlayerCenterMedalView"
    self.popMedalFrame = getglobal(self.popMedalFrameName)
    self.popMedalFrameList = getglobal(self.popMedalFrame:GetName() .. "ListView")
    self.homeMedalFrameName = "BlockSetHonorFrame"
    self.define.maxRightMetalNum = 6
    self.define.maxRightNoMetalNum = 3
    self.define.maxRightRowMetalNum = 3
    self.define.maxRightRowNum = 2
    self.define.maxPopDlgRowMetalNum = 4
    self.allMedalDats = {}
    self.smallMedalDats = {}
    self.popMedalItems = {}
    self.smallMedalItems = {}
    self:OnRegisterEvent()
  end,
  OnRegisterEvent = function(self)
    self.achieveMgr:RegisterEvent(AchievementDefine.ShowAchievementPanel, self.panelName)
    self.achieveMgr:RegisterEvent(AchievementDefine.ShowAchievementPopPanel, self.panelName)
    self.achieveMgr:RegisterEvent(AchievementDefine.SetUseAchieveSuccess, self.panelName)
    self.achieveMgr:RegisterEvent(AchievementDefine.CancelUseAchieve, self.panelName)
    self.achieveMgr:RegisterEvent(AchievementDefine.ObtainAchieveIncrementData, self.panelName)
    self.achieveMgr:RegisterEvent(AchievementDefine.UpdateAchieveMainPanelRedTag, self.panelName)
    self.achieveMgr:RegisterEvent(AchievementDefine.ObtainAchieveRewardSuccess, self.panelName)
  end,
  OnEvent = function(self, eventName, data)
    print("PEC_AchievementNewPanel eventName", eventName)
    if eventName == AchievementDefine.ShowAchievementPanel then
      self:ShowAchievementHomePanel()
      self:ShowAchievementSmallPanel()
      self:RefreshAchievementPopPanel()
      self:UpdateRedTag()
    elseif eventName == AchievementDefine.ShowAchievementPopPanel then
      self:ShowAchievementPopPanel()
      self:UpdateRedTag()
    elseif eventName == AchievementDefine.SetUseAchieveSuccess then
      self:ShowUseAchieveLabel()
    elseif eventName == AchievementDefine.CancelUseAchieve then
      self:HideUseAchieveLabel()
    elseif eventName == AchievementDefine.ObtainAchieveIncrementData then
      self:UpdateRedTag()
    elseif eventName == AchievementDefine.UpdateAchieveMainPanelRedTag then
      self:UpdateRedTag()
    elseif eventName == AchievementDefine.ObtainAchieveRewardSuccess then
      self:UpdateRedTag()
    end
  end,
  ShowOneAchievementCell = function(self, uiName, achieveData, isUse)
    local cellName = uiName
    local ui_cell = getglobal(cellName)
    local ui_name = getglobal(cellName .. "Text")
    local ui_getTime = getglobal(cellName .. "TimeText")
    local ui_useLabel = getglobal(cellName .. "Label")
    local ui_redTag = getglobal(cellName .. "RedTag")
    local ui_iconBtn = getglobal(cellName .. "AchievementBtn" .. "Icon")
    local ui_frameBtn = getglobal(cellName .. "AchievementBtn" .. "Frame")
    local ui_noneBtn = getglobal(cellName .. "AchievementBtn" .. "None")
    local ui_TextBtn = getglobal(cellName .. "AchievementBtn" .. "Text")
    local ui_effect = getglobal(cellName .. "AchievementBtn" .. "Mask")
    if isUse and t_exhibition.isHost then
      ui_useLabel:Show()
    else
      ui_useLabel:Hide()
    end
    ui_effect:Hide()
    if achieveData and next(achieveData) ~= nil then
      ui_name:SetText(GetS(achieveData.title))
      ui_cell:SetClientID(achieveData.id)
      local icon_Res = self.achieveMgr:GetIconResources(achieveData.id)
      local frame_Res = self.achieveMgr:GetFrameResources(achieveData.achieve_level)
      ui_iconBtn:Show()
      ui_frameBtn:Show()
      if icon_Res and icon_Res.icon_name then
        ui_iconBtn:SetTextureHuiresXml("ui/mobile/texture2/achievement.xml")
        ui_iconBtn:SetTexUV(icon_Res.icon_name .. ".png")
      end
      if achieveData.achieve_time then
        local time = GetS(20600, self.achieveMgr:GetTimeStamp(achieveData.achieve_time))
        ui_getTime:Show()
        ui_getTime:SetText(time)
        ui_frameBtn:SetGray(false)
        ui_iconBtn:SetGray(false)
        ui_noneBtn:Hide()
        ui_TextBtn:Hide()
        if achieveData.achieve_level == 4 then
          ui_effect:Show()
          ui_effect:SetTexture("ui/mobile/effect/ico_medalf_4.png")
          ui_effect:SetUVAnimation(100, true)
        elseif achieveData.achieve_level == 5 then
          ui_effect:Show()
          ui_effect:SetTexture("ui/mobile/effect/ico_medalf_5.png")
          ui_effect:SetUVAnimation(100, true)
        end
        if frame_Res ~= nil then
          ui_frameBtn:SetTextureHuiresXml("ui/mobile/texture2/achievement.xml")
          ui_frameBtn:SetTexUV(frame_Res .. ".png")
        end
      else
        ui_frameBtn:SetTextureHuiresXml("ui/mobile/texture2/achievement.xml")
        ui_frameBtn:SetTexUV("cj_wood.png")
        ui_frameBtn:SetGray(true)
        ui_iconBtn:SetGray(true)
        ui_getTime:Hide()
        ui_noneBtn:Hide()
        ui_TextBtn:Show()
      end
      ui_redTag:Hide()
      if achieveData.achieve_to_get and achieveData.achieve_to_get == 1 and t_exhibition.isHost and getglobal(t_exhibition:getUiName()):IsShown() then
        ui_redTag:Show()
        ui_getTime:SetText(GetS(3702))
        ui_getTime:Show()
        ui_TextBtn:Hide()
      end
    end
  end,
  ShowAchievementState = function(self, data)
    local ui_name = self.popMedalFrameName
    local ui_achieveState = ui_name .. "AchievementState"
    local ui_panel = getglobal(ui_achieveState)
    local ui_achieveObtain = getglobal(ui_achieveState .. "Num")
    local ui_achieveAllNum = getglobal(ui_achieveState .. "AllNum")
    local ui_achieveBar = getglobal(ui_achieveState .. "Bar")
    local ui_rewardPic = getglobal(ui_achieveState .. "RewardBtnPic")
    local ui_redTag = getglobal(ui_achieveState .. "RewardBtnRedTag")
    local ui_text = getglobal(ui_achieveState .. "Text")
    if t_exhibition.isHost then
      ui_panel:Show()
    else
      ui_panel:Hide()
      return
    end
    PEC_Tools.SetUiTextSelfAdaptionWidth(ui_text, GetS(20594))
    if data then
      PEC_Tools.SetUiTextSelfAdaptionWidth(ui_achieveObtain, data.Num)
      PEC_Tools.SetUiTextSelfAdaptionWidth(ui_achieveAllNum, "/" .. data.AllNum)
      local value = (data.Num - data.LastNum) / (data.AllNum - data.LastNum)
      if data.Num == data.AllNum then
        value = 1
      end
      if 1 < value then
        value = 1
      end
      ui_achieveBar:SetWidth(value * 820)
      SetItemIcon(ui_rewardPic, data.RewardId)
      if data.NeedGetGift == 1 then
        ui_redTag:Show()
      else
        ui_redTag:Hide()
      end
      local uiFrame = "ExhibitionRewardFrameRewardPage"
      PEC_Tools.SetUiTextSelfAdaptionWidth(getglobal(uiFrame .. "Num"), data.Num)
      PEC_Tools.SetUiTextSelfAdaptionWidth(getglobal(uiFrame .. "AllNum"), "/" .. data.AllNum)
      getglobal(uiFrame .. "Bar"):SetWidth(value * 820)
    end
  end,
  RefreshMetalItems = function(self, tableView, cell, cfgs, col, isHost, idx)
    local metal
    local isUse = false
    local curUseAchieve = self.achieveMgr:GetCurUseAchieve()
    for index = 1, col do
      metal = getglobal(cell:GetName() .. "Metal" .. tostring(index))
      isUse = false
      if cfgs[index] then
        if curUseAchieve and next(curUseAchieve) ~= nil and curUseAchieve.id == cfgs[index].id then
          isUse = true
        end
        self:ShowOneAchievementCell(metal:GetName(), cfgs[index], isUse)
        metal:SetClientID(cfgs[index].id)
        if self:IsPopViewListView(tableView) then
          self.popMedalItems[metal:GetClientID()] = metal
        else
          self.smallMedalItems[metal:GetClientID()] = metal
        end
        metal:Show()
      else
        metal:Hide()
        if self:IsPopViewListView(tableView) then
          self.popMedalItems[metal:GetClientID()] = nil
        else
          self.smallMedalItems[metal:GetClientID()] = nil
        end
      end
    end
  end,
  GetSmallAchievementRowNum = function(self, all)
    local num = 0
    if all then
      num = math.ceil(#self.allMedalDats / self.define.maxPopDlgRowMetalNum)
    else
      num = math.ceil(#self.smallMedalDats / self.define.maxRightRowMetalNum)
    end
    print("GetSmallAchievementRowNum num", num)
    return num
  end,
  IsPopViewListView = function(self, tableView)
    if not tableView then
      return false
    end
    return self.popMedalFrameList == tableView
  end,
  RefreshMetals = function(self, listView, row, width, height)
    if not listView then
      return
    end
    local listWidth = width or listView:GetRealWidth2()
    local listHeight = height or listView:GetRealHeight2()
    listView:initData(listWidth, listHeight, row, 1)
    listView:setCurOffsetY(0)
  end,
  GetAchievementRowData = function(self, datas, col, idx)
    local cfgs = {}
    if datas and col and idx then
      local startIndex = idx * col + 1
      local endIndex = startIndex + col - 1
      for index = startIndex, endIndex do
        cfgs[#cfgs + 1] = datas[index]
      end
    end
    return cfgs
  end,
  TableCellAtIndex = function(self, tableView, idx)
    local isPopViewList = self:IsPopViewListView(tableView)
    local listData = self.smallMedalDats
    local col = self.define.maxRightRowMetalNum
    local templateName = "NewPlayerCenterMetalRowTemplate"
    if isPopViewList then
      listData = self.allMedalDats
      col = self.define.maxPopDlgRowMetalNum
      templateName = "NewPlayerCenterMetalRowTemplate2"
    end
    if #listData == 0 then
      return nil
    end
    local cell, index = tableView:dequeueCell(0)
    if not cell then
      local parentName = tableView:GetName()
      local cell_name = parentName .. "Cell" .. tostring(index)
      cell = UIFrameMgr:CreateFrameByTemplate("Frame", cell_name, templateName, parentName)
    else
      cell:Show()
    end
    local datas = self:GetAchievementRowData(listData, col, idx)
    self:RefreshMetalItems(tableView, cell, datas, col, t_exhibition.isHost, self.achieveMgr)
    return cell
  end,
  NumberOfCellsInTableView = function(self, tableView)
    local isPopViewList = self:IsPopViewListView(tableView)
    return self:GetSmallAchievementRowNum(isPopViewList)
  end,
  TableCellSizeForIndex = function(self, tableView, idx)
    local isPopViewList = self:IsPopViewListView(tableView)
    if isPopViewList then
      return 0, 24, 992, 304
    end
    return 0, 16, 500, 185
  end,
  TableCellWillRecycle = function(self, tableview, cell)
    if cell then
      cell:Hide()
      local metal
      if self:IsPopViewListView(tableview) then
        for index = 1, self.define.maxPopDlgRowMetalNum do
          metal = getglobal(cell:GetName() .. "Metal" .. tostring(index))
          self.popMedalItems[metal:GetClientID()] = nil
        end
      else
        for index = 1, self.define.maxRightRowMetalNum do
          metal = getglobal(cell:GetName() .. "Metal" .. tostring(index))
          self.smallMedalItems[metal:GetClientID()] = nil
        end
      end
    end
  end,
  ShowAchievementSmallPanel = function(self)
    self.smallMedalItems = {}
    local data = self.achieveMgr:GetAchievementPanelData()
    self.emptyFrame:Show()
    self.moreBt:Hide()
    if data and next(data) ~= nil then
      local hasAchieveData, allAchieveData = self:SortAchieveData(data)
      self:ShowAchievePanelBeforeGetData()
      self:SetSmallData(hasAchieveData, allAchieveData)
      self:SetAllData(hasAchieveData, allAchieveData)
      if #self.smallMedalDats <= 0 then
        self.emptyFrame:Show()
      else
        self.emptyFrame:Hide()
      end
      if #self.allMedalDats > self.define.maxRightMetalNum and t_exhibition.isHost then
        self.moreBt:Show()
      end
      local rowNum = self:GetSmallAchievementRowNum(false)
      self:RefreshMetals(self.smallMedalFrameList, rowNum)
    end
  end,
  ShowAchievementHomePanel = function(self)
    local data = self.achieveMgr:GetAchievementPanelData()
    if data and next(data) ~= nil then
      local honorFrame = self.homeMedalFrameName .. "AchievementSliderCell"
      local hasAchieveData, allAchieveData = self:SortAchieveData(data)
      print("ShowAchievementHomePanel allAchieveData", allAchieveData)
      local achieveNum = #allAchieveData
      self:SetHomeAllAchievementLayerout(achieveNum)
      local cellName2 = ""
      for i = 1, achieveNum do
        cellName2 = honorFrame .. i
        self:ShowOneAchievementCell(cellName2, allAchieveData[i], false)
      end
    end
  end,
  SetHomeAllAchievementLayerout = function(self, num)
    getglobal(self.homeMedalFrameName)
    local sliderName = self.homeMedalFrameName .. "AchievementSlider"
    local planeName = sliderName .. "Plane"
    if num <= 0 then
      getglobal(sliderName):Hide()
    else
      getglobal(sliderName):Show()
    end
    local x = 0
    local y = 0
    for i = 1, self.maxCell do
      local ui_Cell = getglobal(sliderName .. "Cell" .. i)
      if i <= num then
        local row = math.ceil(i / 4)
        local cel = (i - 1) % 4 + 1
        x = 18 + (cel - 1) * 254
        y = (row - 1) * 325
        ui_Cell:Show()
        ui_Cell:SetClientID(i)
        ui_Cell:SetPoint("topleft", planeName, "topleft", x, y)
      else
        ui_Cell:Hide()
      end
    end
    local ui_plane = getglobal(planeName)
    y = y + 325
    ui_plane:SetHeight(503 < y and y or 503)
  end,
  RefreshAchievementPopPanel = function(self)
    if self:IsPopMedalFrameShow() then
      self:ShowAchievementPopPanel()
    end
  end,
  ShowAchievementPopPanel = function(self)
    self.popMedalItems = {}
    local isMy = t_exhibition.isHost
    local rowNum = self:GetSmallAchievementRowNum(true)
    local listViewH = 370
    local listBgH = 398
    if not isMy then
      listViewH = listViewH + 120
      listBgH = listBgH + 120
    end
    self:RefreshMetals(self.popMedalFrameList, rowNum, nil, listViewH)
    getglobal(self.popMedalFrameName .. "MetalBg"):SetHeight(listBgH)
    getglobal(self.popMedalFrameName .. "MetalBg"):SetWidth(1050)
    local data = self.achieveMgr:GetAchievementPanelData()
    if data and next(data) ~= nil then
      self:ShowAchievePanelBeforeGetData()
      self:ShowAchievementState(data.achieveValue)
    end
    local titleName = getglobal(self.popMedalFrameName .. "TitleName")
    titleName:SetPoint("left", titleName:GetParentFrame():GetName(), "left", 33, 0)
    titleName:SetText(GetS(20593))
    getglobal(self.popMedalFrameName .. "TitleIcon"):Hide()
  end,
  SetSmallData = function(self, hasAchieveData, allAchieveData)
    self.smallMedalDats = {}
    if t_exhibition.isHost then
      for index = 1, #allAchieveData do
        self.smallMedalDats[#self.smallMedalDats + 1] = allAchieveData[index]
        if index == self.define.maxRightMetalNum then
          break
        end
      end
    else
      self.smallMedalDats = hasAchieveData
    end
    print("smallMedalDats", self.smallMedalDats)
  end,
  SetAllData = function(self, hasAchieveData, allAchieveData)
    self.allMedalDats = {}
    if t_exhibition.isHost then
      self.allMedalDats = allAchieveData
    end
    print("allMedalDats", self.allMedalDats)
  end,
  SortAchieveData = function(self, data)
    local allAchieveData = {}
    local t_hasAchieve = {}
    local t_otherAchieve = {}
    if data.AllAchieve then
      for k, v in pairs(data.AllAchieve) do
        if v.achieve_time then
          table.insert(t_hasAchieve, v)
        else
          table.insert(t_otherAchieve, v)
        end
      end
    end
    table.sort(t_hasAchieve, function(a, b)
      local vote_list = {
        [1025] = true,
        [1026] = true,
        [1027] = true,
        [1028] = true
      }
      local is_a_vote = vote_list[a.id] or false
      local is_b_vote = vote_list[b.id] or false
      if is_a_vote and is_b_vote then
        return a.id < b.id
      elseif not is_a_vote and not is_b_vote then
        return a.achieve_time > b.achieve_time
      else
        return is_a_vote
      end
    end)
    for k, v in pairs(t_hasAchieve) do
      table.insert(allAchieveData, v)
    end
    for k, v in pairs(t_otherAchieve) do
      table.insert(allAchieveData, v)
    end
    return t_hasAchieve, allAchieveData
  end,
  ShowUseAchieveLabel = function(self)
    local curUseAchieve = self.achieveMgr:GetCurUseAchieve()
    
    local function showUseLabel(metalItems)
      for key, value in pairs(metalItems) do
        if value and value:IsShown() then
          if key == curUseAchieve.id then
            getglobal(value:GetName() .. "Label"):Show()
          else
            getglobal(value:GetName() .. "Label"):Hide()
          end
        end
      end
    end
    
    showUseLabel(self.smallMedalItems)
    if self:IsPopMedalFrameShow() then
      showUseLabel(self.popMedalItems)
    end
  end,
  HideUseAchieveLabel = function(self)
    local function hideUseLabel(metalItems)
      for key, value in pairs(metalItems) do
        if value and value:IsShown() then
          getglobal(value:GetName() .. "Label"):Hide()
        end
      end
    end
    
    hideUseLabel(self.smallMedalItems)
    if self:IsPopMedalFrameShow() then
      hideUseLabel(self.popMedalItems)
    end
  end,
  IsPopMedalFrameShow = function(self)
    if not self.popMedalFrame then
      return false
    end
    return self.popMedalFrame:IsShown()
  end,
  UpdateRedTag = function(self)
    local ui_tabRedTag = self.achieveMgr:GetLeftTabTag(1)
    if ui_tabRedTag then
      ui_tabRedTag:Hide()
    end
    if not t_exhibition.isHost then
      return
    end
    local data = self.achieveMgr:GetAchievementPanelData()
    if data == nil or next(data) == nil then
      return
    end
    local hasMetalReceive = false
    local allMetalItemRedDots = {}
    local smallMetalItemRedDots = {}
    for key, value in pairs(data.AllAchieve) do
      if value.achieve_to_get and value.achieve_to_get == 1 then
        allMetalItemRedDots[key] = true
        hasMetalReceive = true
        NewRedDotMgr:UpdateRedDotItem(NewRedDotConst.E_DataType.Achieve, key)
      end
    end
    local hasPanelReceive = false
    if data.achieveValue and next(data.achieveValue) ~= nil and data.achieveValue.NeedGetGift then
      if getglobal("ExhibitionRewardFrame"):IsShown() and self.achieveMgr.getAwardCellNum == 0 then
        data.achieveValue.NeedGetGift = 0
        self.achieveMgr.t_data.achieve_gifts_to_get = 0
      end
      hasPanelReceive = data.achieveValue.NeedGetGift == 1
    end
    
    local function showRedTag(metalItems, bSmall)
      for key, value in pairs(metalItems) do
        if value and value:IsShown() then
          if allMetalItemRedDots[key] then
            getglobal(value:GetName() .. "RedTag"):Show()
            if bSmall then
              smallMetalItemRedDots[key] = true
            end
          else
            getglobal(value:GetName() .. "RedTag"):Hide()
          end
        end
      end
      NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.Achieve)
    end
    
    showRedTag(self.smallMedalItems, true)
    if self:IsPopMedalFrameShow() then
      showRedTag(self.popMedalItems, false)
    end
    if hasMetalReceive or hasPanelReceive then
      self.achieveMgr:SetRedTagState(true)
    else
      self.achieveMgr:SetRedTagState(false)
    end
    local hasMoreRedDot = false
    for key, value in pairs(allMetalItemRedDots) do
      if not smallMetalItemRedDots[key] then
        hasMoreRedDot = true
        break
      end
    end
    if self.moreBt and self.moreBt:IsShown() then
      if hasMoreRedDot or hasPanelReceive then
        getglobal(self.moreBt:GetName() .. "RedTag"):Show()
      else
        getglobal(self.moreBt:GetName() .. "RedTag"):Hide()
      end
    end
    print("allMetalItemRedDots", allMetalItemRedDots)
    print("smallMetalItemRedDots", smallMetalItemRedDots)
  end,
  HideAchievePanelBeforeGetData = function(self)
  end,
  ShowAchievePanelBeforeGetData = function(self)
    if t_ExhibitionCenter.curSelectTabID ~= t_ExhibitionCenter.define.tabHome then
      return
    end
  end
}
PEC_ExhibitionRewardPanel = {
  achieveMgr = nil,
  panelName = nil,
  maxCellNum = 20,
  OnLoad = function(self)
    self.panelName = PEC_ExhibitionRewardPanel
    self.achieveMgr = UIAchievementMgr
    self:OnRegisterEvent()
  end,
  OnRegisterEvent = function(self)
    self.achieveMgr:RegisterEvent(AchievementDefine.ShowAchieveRewardPanel, self.panelName)
    self.achieveMgr:RegisterEvent(AchievementDefine.ObtainAchieveRewardSuccess, self.panelName)
  end,
  OnEvent = function(self, eventName, data)
    if eventName == AchievementDefine.ShowAchieveRewardPanel then
      self:ShowAchieveRewardPanel()
    elseif eventName == AchievementDefine.ObtainAchieveRewardSuccess then
      self:ObtainAchieveSuccess(data)
    end
  end,
  ShowOneRewardCell = function(self, uiIndex, data)
    local cellName = "ExhibitionReward"
    local ui_cell = getglobal(cellName .. uiIndex)
    local ui_achieveNum = getglobal(cellName .. uiIndex .. "Title")
    local ui_RewardName = getglobal(cellName .. uiIndex .. "IconBtnName")
    local ui_icon = getglobal(cellName .. uiIndex .. "IconBtnIcon")
    local ui_btn = getglobal(cellName .. uiIndex .. "GetBtn")
    local ui_btnName = getglobal(cellName .. uiIndex .. "GetBtnName")
    local ui_btnNormal = getglobal(cellName .. uiIndex .. "GetBtnNormal")
    local ui_btnPushed = getglobal(cellName .. uiIndex .. "GetBtnPushedBG")
    local ui_bg = getglobal(cellName .. uiIndex .. "Bkg")
    if data and next(data) ~= nil then
      ui_achieveNum:SetText(data.achieve)
      local itemDef = ItemDefCsv:get(data.id)
      if itemDef then
        ui_RewardName:SetText(" x " .. data.num)
      end
      ui_btn:SetClientUserData(0, uiIndex)
      ui_btn:SetClientUserData(1, data.code)
      ui_btn:SetClientUserData(2, data.id)
      ui_btn:SetClientUserData(3, data.num)
      SetItemIcon(ui_icon, data.id)
    end
    ui_btn:Disable()
    if data.stat == 0 then
      ui_btnNormal:SetGray(true)
      ui_btnName:SetText(GetS(20605))
    elseif data.stat == 1 then
      ui_btnNormal:SetGray(false)
      ui_btnName:SetText(GetS(3028))
      ui_btn:Enable()
    elseif data.stat == 2 then
      ui_btnName:SetText(GetS(3029))
      ui_btnNormal:SetGray(true)
    end
  end,
  SetAchieveRewardLayerout = function(self, num)
    if num > self.maxCellNum then
      num = self.maxCellNum
    end
    local cellName = "ExhibitionReward"
    local ui_plane = getglobal("ExhibitionRewardBoxPlane")
    for i = 1, self.maxCellNum do
      local ui_cell = getglobal(cellName .. i)
      if i <= num then
        ui_cell:Show()
        ui_cell:SetPoint("left", "ExhibitionRewardBoxPlane", "left", (i - 1) * 182, 0)
      else
        ui_cell:Hide()
      end
    end
    if 4 < num then
      ui_plane:SetWidth(182 * num)
    else
      ui_plane:SetWidth(970)
    end
  end,
  ShowAchieveRewardPanel = function(self)
    local data = self.achieveMgr:GetAchieveRewardData()
    local rewardList = data.rewardList
    local uiName = "ExhibitionRewardFrameRewardPage"
    if next(data) ~= nil and next(rewardList) ~= nil then
      getglobal("ExhibitionRewardFrameRewardPage"):Show()
      local num = #rewardList
      self:SetAchieveRewardLayerout(num)
      self.achieveMgr.getAwardCellNum = 0
      for i = 1, num do
        self:ShowOneRewardCell(i, rewardList[i])
        if rewardList[i].stat and rewardList[i].stat == 1 then
          self.achieveMgr.getAwardCellNum = self.achieveMgr.getAwardCellNum + 1
        end
      end
    else
      getglobal("ExhibitionRewardFrameRewardPage"):Hide()
    end
    getglobal("ExhibitionRewardFrame"):Show()
  end,
  ObtainAchieveSuccess = function(self, data)
    local reward_data = self.achieveMgr:GetAchieveRewardData()
    local rewardList = reward_data.rewardList
    for k, v in pairs(rewardList) do
      if v.code == data.code then
        v.stat = 2
      end
    end
    local t_reward = {}
    table.insert(t_reward, data)
    SetGameRewardFrameInfo(GetS(20604), t_reward, "")
    local cellName = "ExhibitionReward"
    local uiIndex = data.uiIndex
    local ui_btn = getglobal(cellName .. uiIndex .. "GetBtn")
    local ui_btnName = getglobal(cellName .. uiIndex .. "GetBtnName")
    local ui_btnNormal = getglobal(cellName .. uiIndex .. "GetBtnNormal")
    ui_btn:Disable()
    ui_btnNormal:SetGray(true)
    ui_btnName:SetText(GetS(3029))
    self.achieveMgr.getAwardCellNum = self.achieveMgr.getAwardCellNum - 1
  end
}
PEC_AchieveSuccessPanel = {
  achieveMgr = nil,
  panelName = nil,
  curSelectLevel = 0,
  curAchievedLevel = 0,
  curUIName = "",
  achieveData = {},
  achieveName = "",
  achieveId = 1,
  achieveFinished = 0,
  curSelectIndex = 1,
  OnLoad = function(self)
    self.panelName = PEC_AchieveSuccessPanel
    self.achieveMgr = UIAchievementMgr
    self:OnRegisterEvent()
  end,
  OnRegisterEvent = function(self)
    self.achieveMgr:RegisterEvent(AchievementDefine.ShowAchieveSuccessPanel, self.panelName)
    self.achieveMgr:RegisterEvent(AchievementDefine.SelectAchievelevelCell, self.panelName)
    self.achieveMgr:RegisterEvent(AchievementDefine.SetUseAchieveSuccess, self.panelName)
    self.achieveMgr:RegisterEvent(AchievementDefine.CancelUseAchieve, self.panelName)
  end,
  OnEvent = function(self, eventName, data)
    if eventName == AchievementDefine.ShowAchieveSuccessPanel then
      self:ShowSuccessPanel(data)
      getglobal("ExhibitionAchieveSuccessFrame"):Show()
      standReportEvent("7", "MEDAL_REWARD_POPUP", "-", "view")
    elseif eventName == AchievementDefine.SelectAchievelevelCell then
      self:SetSelectLevelCellState(data)
    elseif eventName == AchievementDefine.SetUseAchieveSuccess then
      self:SetAchieveLevelLabel(data)
    elseif eventName == AchievementDefine.CancelUseAchieve then
      self:CancelUseAchieveLabel()
    end
  end,
  OnReset = function(self)
    self.curSelectLevel = 0
    self.curSelectIndex = 1
    self.curAchievedLevel = 0
    self.achieveData = {}
    self.achieveName = ""
    self.achieveId = 1
    self.curUIName = ""
    self.achieveFinished = 0
  end,
  ShowSuccessPanel = function(self, id)
    local planeName = "ExhibitionAchieveSuccessFrame"
    local ui_Text = getglobal(planeName .. "TitleText")
    if id ~= self.achieveId then
      self:OnReset()
    end
    local t_data = self.achieveMgr:GetAchieveDetailById(id)
    if t_data == nil or t_data and next(t_data) == nil then
      return
    end
    self.achieveId = id
    self.achieveData = t_data.data
    self.achieveName = t_data.achieveName
    self.achieveFinished = t_data.finished
    ui_Text:SetText(GetS(self.achieveName))
    local maxUnlockIndex = self:GetAchieveMaxUnlockIndex()
    local levelNum = #self.achieveData
    if maxUnlockIndex <= 0 then
      maxUnlockIndex = 1
    end
    self.curAchievedLevel = self.achieveData[maxUnlockIndex].level
    local data = {
      level = self.curAchievedLevel
    }
    self.curSelectIndex = maxUnlockIndex
    self:SetSelectLevelCellState(data)
    self:ShowObtainAchieveProgress(levelNum, maxUnlockIndex)
    self:ShowAllAchieveCell()
  end,
  GetAchieveMaxUnlockIndex = function(self)
    local maxUnlockIndex = -1
    local levelNum = #self.achieveData
    for i = 1, levelNum do
      if self.achieveData[i].time and self.achieveData[i].stat == 2 then
        maxUnlockIndex = i
      end
    end
    return maxUnlockIndex
  end,
  ShowObtainAchieveProgress = function(self, levelNum, unlockIndex)
    local planeName = "ExhibitionAchieveSuccessFrame"
    print("level num ", levelNum)
    local ui_Progress = getglobal(planeName .. "Progress")
    local ui_AchievedProgress = getglobal(planeName .. "AchievedProgress")
    local unitProgress = getglobal("ExhibitionAchievements1"):GetWidth()
    local maxProgress = unitProgress * (levelNum - 1)
    local curProgress = 0.1
    if 0 < unlockIndex then
      local curLevelNum = self.achieveData[unlockIndex].target or 0
      local nextLevelNum = self.achieveData[unlockIndex + 1] and self.achieveData[unlockIndex + 1].target or 99999
      local finishLevelNum = self.achieveData[unlockIndex].level - self.achieveData[1].level
      maxProgress = unitProgress * (levelNum - 1.35)
      curProgress = finishLevelNum * unitProgress - unitProgress * 0.35 + (self.achieveFinished - curLevelNum) / (nextLevelNum - curLevelNum) * unitProgress
    end
    if curProgress <= 0 then
      curProgress = 1
    end
    if maxProgress <= 0 then
      maxProgress = 1
    end
    ui_Progress:SetWidth(maxProgress)
    ui_AchievedProgress:SetWidth(curProgress)
  end,
  OnChangeShowAchieveCell = function(self, data)
    print("OnChangeShowAchieveCell(): ")
    if not data or not next(data) then
      return
    end
    local level = data.level
    if not level then
      return
    end
    self:SetSelectLevelCellState(data)
  end,
  GetAchieveLevelIndexByLevel = function(self, level)
    local achieveData = self.achieveData
    if not achieveData or not next(achieveData) then
      return
    end
    for i = 1, #achieveData do
      if achieveData[i].level == level then
        return i
      end
    end
  end,
  ShowAllAchieveCell = function(self)
    if self.achieveData == nil or self.achieveData == {} then
      return
    end
    local levelNum = #self.achieveData
    for i = 1, levelNum do
      self:ShowOneDetailCellInfo(i, self.achieveData[i])
    end
    LayoutManagerFactory:newHorizontalSplitLayoutManager():setPoint("top"):setRelativeTo("ExhibitionAchieveSuccessFrameTitleText"):setRelativePoint("bottom"):setBoxItemNamePrefix("ExhibitionAchievements"):setOffsetY(29):layoutAll(levelNum, 5):recycle()
    local tempNum = levelNum
    if tempNum % 2 ~= 0 then
      tempNum = tempNum + 1
    end
    tempNum = tempNum / 2
    local centerInfo = getglobal("ExhibitionAchieveSuccessFrameCenterInfo")
    if centerInfo then
      centerInfo:SetPoint("top", "ExhibitionAchievements" .. tempNum, "bottom", 0, 6)
    end
  end,
  ShowOneDetailCellInfo = function(self, uiIndex, data)
    local detailPanelName = "ExhibitionAchievements"
    local ui_detailPanel = getglobal(detailPanelName .. uiIndex)
    local ui_achieveBtn = getglobal(detailPanelName .. uiIndex .. "AchievementBtn")
    local ui_iconBtn = getglobal(detailPanelName .. uiIndex .. "AchievementBtn" .. "Icon")
    local ui_frameBtn = getglobal(detailPanelName .. uiIndex .. "AchievementBtn" .. "Frame")
    local ui_noneBtn = getglobal(detailPanelName .. uiIndex .. "AchievementBtn" .. "None")
    local ui_EffectBtn = getglobal(detailPanelName .. uiIndex .. "AchievementBtn" .. "Mask")
    local icon_Res = self.achieveMgr:GetIconResources(self.achieveId)
    local frame_Res = self.achieveMgr:GetFrameResources(data.level)
    ui_detailPanel:SetClientID(data.level)
    ui_iconBtn:Show()
    ui_frameBtn:Show()
    if icon_Res and icon_Res.icon_name then
      ui_iconBtn:SetTextureHuiresXml("ui/mobile/texture/uitachieve.xml")
      ui_iconBtn:SetTexUV(icon_Res.icon_name .. ".png")
    end
    ui_frameBtn:SetTextureHuiresXml("ui/mobile/texture/uitachieve.xml")
    ui_frameBtn:SetTexUV(frame_Res .. ".png")
    if self.curSelectIndex == uiIndex then
      ui_achieveBtn:SetSize(220, 220)
    else
      ui_achieveBtn:SetSize(106, 107)
    end
    ui_EffectBtn:Hide()
    if data.time and data.stat == 2 then
      ui_noneBtn:Hide()
      ui_frameBtn:SetGray(false)
      ui_iconBtn:SetGray(false)
      if data.level == 4 then
        ui_EffectBtn:Show()
        ui_EffectBtn:SetTexture("ui/mobile/effect/ico_medalf_4.png")
        ui_EffectBtn:SetUVAnimation(100, true)
      elseif data.level == 5 then
        ui_EffectBtn:Show()
        ui_EffectBtn:SetTexture("ui/mobile/effect/ico_medalf_5.png")
        ui_EffectBtn:SetUVAnimation(100, true)
      end
    else
      ui_frameBtn:SetGray(true)
      ui_iconBtn:SetGray(true)
      ui_noneBtn:Hide()
    end
  end,
  SetSelectLevelCellState = function(self, data)
    print("SetSelectLevelCellState:")
    if data and next(data) == nil then
      return
    end
    local planeName = "ExhibitionAchieveSuccessFrameCenterInfo"
    local ui_CenterInfo = getglobal(planeName)
    local ui_FinishedTime = getglobal(planeName .. "FinishedTime")
    local ui_NeedNum = getglobal(planeName .. "NeedNum")
    local ui_AddNum = getglobal(planeName .. "AddNum")
    local ui_UseBtn = getglobal(planeName .. "SetBtn")
    local ui_UseBtnText = getglobal(planeName .. "SetBtn" .. "Name")
    local ui_UpgradeNum = getglobal(planeName .. "UpgradeNum")
    local ui_HomelandHFSetBtn = getglobal(planeName .. "HomelandHonorframeSet")
    local ui_HomelandHFSetBtnText = getglobal(planeName .. "HomelandHonorframeSetName")
    local level = data.level
    self.curSelectLevel = level
    local index = self:GetAchieveLevelIndexByLevel(level)
    if not index then
      return
    end
    self.curSelectIndex = index
    local curAchieve = {}
    for k, v in pairs(self.achieveData) do
      if v.level == level then
        curAchieve = v
      end
    end
    local finishedNum = self.achieveFinished
    ui_CenterInfo:SetClientID(curAchieve.level)
    ui_FinishedTime:Hide()
    if curAchieve.time and curAchieve.stat == 2 then
      local TimeText = GetS(20600, self.achieveMgr:GetTimeStamp(curAchieve.time))
      ui_FinishedTime:Show()
      ui_FinishedTime:SetText(TimeText)
    end
    local icon_Res = self.achieveMgr:GetIconResources(self.achieveId)
    if icon_Res and icon_Res.describe then
      ui_NeedNum:SetText(GetS(icon_Res.describe, "#cff8920" .. curAchieve.target))
    end
    ui_AddNum:SetText(GetS(20594) .. " " .. "#cff8920" .. curAchieve.add_achieve .. "#n")
    local unlockLevel = 0
    local mostLevel = 0
    local nextLevel = self.curSelectLevel + 1
    local nextLevelNum = 0
    for i = 1, #self.achieveData do
      local node = self.achieveData[i]
      if node.time and node.stat == 2 and unlockLevel < node.level then
        unlockLevel = node.level
      end
      if mostLevel < node.level then
        mostLevel = node.level
      end
      if nextLevel == node.level then
        nextLevelNum = node.target
      end
    end
    if self.curSelectLevel == unlockLevel then
      ui_UpgradeNum:Show()
      if unlockLevel < mostLevel then
        ui_UpgradeNum:SetText(GetS(20649, "#cff8920" .. nextLevelNum - finishedNum))
      else
        ui_UpgradeNum:SetText(GetS(20650))
      end
    else
      ui_UpgradeNum:Hide()
    end
    ui_HomelandHFSetBtn:Hide()
    local useAchieve = self.achieveMgr:GetCurUseAchieve()
    if not getglobal(t_exhibition:getUiName()):IsShown() then
      ui_UseBtn:Hide()
      if getglobal("BlockSetHonorFrame"):IsShown() then
        if useAchieve and next(useAchieve) == nil then
          ui_HomelandHFSetBtn:Hide()
        elseif curAchieve.stat ~= 2 then
          ui_HomelandHFSetBtn:Hide()
        else
          ui_HomelandHFSetBtn:Show()
          local achieveData = GetInst("UIManager"):GetCtrl("BlockSetHonorFrame"):GetCurSelectAchieve()
          if achieveData.id == self.achieveId and achieveData.level == curAchieve.level then
            ui_HomelandHFSetBtnText:SetText(GetS(20134))
          else
            ui_HomelandHFSetBtnText:SetText(GetS(41372))
          end
        end
      end
    elseif useAchieve and next(useAchieve) == nil then
      ui_UseBtn:Hide()
    elseif useAchieve and next(useAchieve) ~= nil and useAchieve.level == level and self.achieveId == useAchieve.id then
      ui_UseBtn:Show()
      ui_UseBtnText:SetText(GetS(7302))
    elseif curAchieve.time and curAchieve.stat == 2 then
      ui_UseBtn:Show()
      ui_UseBtnText:SetText(GetS(20595))
    elseif finishedNum < curAchieve.target then
      ui_UseBtn:Hide()
    end
    for i = 1, 5 do
      local ui_CellBtn = getglobal("ExhibitionAchievements" .. i .. "AchievementBtn")
      if i == self.curSelectIndex then
        ui_CellBtn:SetSize(220, 220)
      else
        ui_CellBtn:SetSize(107, 106)
      end
    end
  end,
  SetAchieveLevelLabel = function(self, data)
    self:SetSelectLevelCellState(data)
  end,
  CancelUseAchieveLabel = function(self)
    local data = {
      level = self.curSelectLevel
    }
    self:SetSelectLevelCellState(data)
  end
}
PEC_ObtainAchieveRewardPanel = {
  achieveMgr = nil,
  panelName = nil,
  needShowList = {},
  currExhibitData = {},
  OnLoad = function(self)
    self.panelName = PEC_ObtainAchieveRewardPanel
    self.achieveMgr = UIAchievementMgr
    self:OnRegisterEvent()
  end,
  OnRegisterEvent = function(self)
    self.achieveMgr:RegisterEvent(AchievementDefine.ShowObtainAchieveRewardPanel, self.panelName)
    self.achieveMgr:RegisterEvent(AchievementDefine.SetNeedExhibitAchieveData, self.panelName)
    self.achieveMgr:RegisterEvent(AchievementDefine.ExhibitPanelUseAchieve, self.panelName)
  end,
  OnEvent = function(self, eventName, data)
    if eventName == AchievementDefine.ShowObtainAchieveRewardPanel then
      self:JudgeAndShowExhibitAchieve()
    elseif eventName == AchievementDefine.SetNeedExhibitAchieveData then
      self:SetNeedExhibitData(data)
    elseif eventName == AchievementDefine.ExhibitPanelUseAchieve then
      self:UseCurrAchieve()
    end
  end,
  ShowObtainAchieveRewardPanel = function(self, data)
    self.currExhibitData = data
    local uiName = "ObtainAchieveRewardFrame"
    local ui_view = getglobal(uiName .. "View")
    local ui_Title = getglobal(uiName .. "Title")
    local ui_name = getglobal(uiName .. "Name")
    local ui_icon = getglobal(uiName .. "Icon")
    local ui_frame = getglobal(uiName .. "Frame")
    local ui_effect = getglobal(uiName .. "Effect1")
    local ui_effect1 = getglobal(uiName .. "Mask")
    local ui_shareBtn = getglobal(uiName .. "ShareBtn")
    local ui_titleBkg = getglobal(uiName .. "TitleBkg")
    local ui_RewardPanel = getglobal(uiName)
    local icon_Res = self.achieveMgr:GetIconResources(data.id)
    local frame_Res = self.achieveMgr:GetFrameResources(data.level)
    ui_shareBtn:SetClientUserData(0, data.id)
    ui_shareBtn:SetClientUserData(1, data.level)
    ui_shareBtn:SetClientUserData(2, data.title)
    ui_shareBtn:SetClientUserData(3, data.target)
    ui_effect1:Hide()
    if data.level == 4 then
      ui_effect1:Show()
      ui_effect1:SetTexture("ui/mobile/effect/ico_medalf_4.png")
      ui_effect1:SetUVAnimation(100, true)
    elseif data.level == 5 then
      ui_effect1:Show()
      ui_effect1:SetTexture("ui/mobile/effect/ico_medalf_5.png")
      ui_effect1:SetUVAnimation(100, true)
    end
    local width = PEC_Tools.SetUiTextSelfAdaptionWidth(ui_Title, GetS(20597))
    if 450 < width then
      ui_titleBkg:SetWidth(width + 10)
    end
    PEC_Tools.SetUiTextSelfAdaptionWidth(ui_name, GetS(data.title))
    if icon_Res and icon_Res.icon_name then
      ui_icon:SetTextureHuiresXml("ui/mobile/texture/uitachieve.xml")
      ui_icon:SetTexUV(icon_Res.icon_name .. ".png")
    end
    ui_frame:SetTextureHuiresXml("ui/mobile/texture/uitachieve.xml")
    ui_frame:SetTexUV(frame_Res .. ".png")
    ui_view:playActorAnim(100108, 0)
    ui_view:stopEffect(1038, 0)
    ui_view:addBackgroundEffect("particles/shop_unlock.ent", 0, 80, 150)
    GetMusicManager():PlaySound2D("sounds/ui/info/shop_unlock.ogg", 1)
    ui_effect:SetUVAnimation(100, false)
    ui_RewardPanel:Show()
  end,
  SetNeedExhibitData = function(self, data)
    if data == nil or next(data) == nil then
      return
    end
    for k, v in pairs(data) do
      table.insert(self.needShowList, 1, v)
    end
    local num = #self.needShowList
    for i = 1, num do
      for j = 1, num - i do
        if self.needShowList[j].level > self.needShowList[j + 1].level then
          local temp = self.needShowList[j]
          self.needShowList[j] = self.needShowList[j + 1]
          self.needShowList[j + 1] = temp
        end
      end
    end
  end,
  JudgeAndShowExhibitAchieve = function(self)
    if self.needShowList and next(self.needShowList) ~= nil then
      local data = self.needShowList[1]
      self:ShowObtainAchieveRewardPanel(data)
      table.remove(self.needShowList, 1)
    end
  end,
  GetNeedExhibitDataNum = function(self)
    if self.needShowList and next(self.needShowList) ~= nil then
      return #self.needShowList
    else
      self.currExhibitData = {}
      return 0
    end
  end,
  UseCurrAchieve = function(self)
    local data = self.currExhibitData
    if data and next(data) ~= nil then
      self.achieveMgr:ReqUseAchieve(data.level, data.id)
    else
      ShowGameTips("\228\189\191\231\148\168\230\136\144\229\176\177\229\139\139\231\171\160\229\164\177\232\180\165", 3)
    end
  end
}
PEC_ShareAchievePanel = {
  achieveMgr = nil,
  panelName = nil,
  OnLoad = function(self)
    self.panelName = PEC_ShareAchievePanel
    self.achieveMgr = UIAchievementMgr
    self:OnRegisterEvent()
  end,
  OnRegisterEvent = function(self)
    self.achieveMgr:RegisterEvent(AchievementDefine.StartSnapshotForAchieveShare, self.panelName)
    self.achieveMgr:RegisterEvent(AchievementDefine.EndSnapshotForAchieveShare, self.panelName)
  end,
  OnEvent = function(self, eventName, data)
    if eventName == AchievementDefine.StartSnapshotForAchieveShare then
      self:SetShareParameter(data)
      self:OnShowShareInfo(data)
    elseif eventName == AchievementDefine.EndSnapshotForAchieveShare then
      self:SetSnapshotSuccessState()
    end
  end,
  OnShowShareInfo = function(self, data)
    local uiName = "ExhibitionAchieveShareFrame"
    local ui_Icon = getglobal(uiName .. "Icon")
    local ui_Frame = getglobal(uiName .. "Frame")
    local ui_AchieveName = getglobal(uiName .. "AchieveName")
    local ui_AchieveDescribe = getglobal(uiName .. "AchieveDescribe")
    local ui_AuthorName = getglobal(uiName .. "RoleInfoAuthorName")
    local ui_panel = getglobal(uiName)
    if GetIWorldConfig():getGameData("fpsbuttom") == 1 then
      DebugMgr:setRenderInfoFPS(true)
      PECFpsShow = true
    end
    local icon_Res = self.achieveMgr:GetIconResources(data.id)
    local frame_Res = self.achieveMgr:GetFrameResources(data.level)
    if icon_Res and icon_Res.icon_name then
      ui_Icon:SetTextureHuiresXml("ui/mobile/texture/uitachieve.xml")
      ui_Icon:SetTexUV(icon_Res.icon_name .. ".png")
    end
    local desc = ""
    if icon_Res and icon_Res.icon_name then
      desc = GetS(20607) .. GetS(icon_Res.describe, data.target)
    end
    ui_AchieveDescribe:SetText(desc)
    ui_AchieveName:SetText(GetS(data.title))
    ui_Frame:SetTextureHuiresXml("ui/mobile/texture/uitachieve.xml")
    ui_Frame:SetTexUV(frame_Res .. ".png")
    ui_AuthorName:SetText("@" .. GetS(1254, AccountManager:getNickName(), GetMyUin()))
    ui_panel:Show()
    self:SetQRCodeState()
    SnapshotForShare:requestSaveSnapshot(1)
    threadpool:wait(0.5)
  end,
  SetShareParameter = function(self, data)
    SetShareScene("Achieve")
    local url = GetBaseShareUrl() .. "&type=Achieve"
    local content = GetS(55747)
    SetShareData("", url, "", content)
    local tShareParams = {}
    tShareParams.shareType = t_share_data.ShareType.ACHIEVE
    tShareParams.id = data.id
    tShareParams.level = data.level
    tShareParams.title = data.title
    t_share_data:SetMiniShareParameters(tShareParams)
    ShareToDynamic:SetActionParameter()
  end,
  SetQRCodeState = function(self)
    local uiName = "ExhibitionAchieveShareFrame"
    if not check_apiid_ver_conditions(ns_version.qq_share.show_QR_code) then
      getglobal(uiName .. "RoleInfoQRCode"):Hide()
    end
    if getglobal(uiName .. "RoleInfoQRCode"):IsShown() then
      getglobal(uiName .. "RoleInfoLogo"):SetPoint("right", "ExhibitionAchieveShareFrameRoleInfoQRCode", "right", -130, -17)
    else
      getglobal(uiName .. "RoleInfoLogo"):SetPoint("topright", uiName, "topright", -5, 0)
    end
  end,
  SetSnapshotSuccessState = function(self)
    if PECFpsShow then
      DebugMgr:setRenderInfoFPS(false)
      PECFpsShow = false
    end
    local svrtime = ""
    if IsAndroidBlockark() then
      svrtime = AccountManager:getSvrTime()
    end
    local filepath = "SnapshotForShare" .. svrtime .. ".png"
    MiniwShareEx(filepath)
  end
}
AchievementData = {
  achieveMgr = nil,
  total_achieve = 0,
  task_size = 0,
  prize = {},
  used_achieve = {},
  next_achieve_target = 0,
  achieve_gifts_to_get = 0,
  allAchieveData = {},
  curMaxAchieveValue = 0,
  achieveDetail = {},
  rewardList = {},
  incrementList = {},
  icon_Resources = {},
  frame_Resources = {},
  temp = nil,
  Init = function(self)
    self.achieveMgr = UIAchievementMgr
    self:ReqAllAchieveInfo()
    self:InitAchieveResources()
  end,
  Reset = function(self)
    self.achieveMgr = nil
    self.task_size = 0
    self.prize = {}
    self.used_achieve = {}
    self.allAchieveData = {}
    self.curMaxAchieveValue = 0
    self.achieveDetail = {}
    self.rewardList = {}
    self.incrementList = {}
    self.temp = nil
  end,
  ReqAllAchieveInfo = function(self)
    if self.achieveMgr.AchievementShow then
      local uin = t_exhibition.uin
      local url_ = g_http_common .. "/miniw/achieve?act=query_all_achieve_task&op_uin=" .. uin .. "&" .. http_getS1()
      Log(url_)
      ShowLoadLoopFrame(true, "file:PlayerExhibitionCenter -- func:ReqAllAchieveInfo")
      local seq = gen_gid()
      ns_http.func.rpc(url_, function(ret)
        threadpool:notify(seq, ErrorCode.OK, ret)
        self.RespAllAchieveInfo(ret)
      end, {callback = ext_callback}, nil, true)
      local timeout = 10
      local code, http_result = threadpool:wait(seq, timeout, tick)
    end
  end,
  RespAllAchieveInfo = function(ret)
    print("AchievementData.RespAllAchieveInfo()", ret)
    ShowLoadLoopFrame(false)
    if ret then
      if ret.ret == 0 then
        AchievementData.total_achieve = ret.total_achieve or 0
        AchievementData.task_size = ret.task_size or 0
        AchievementData.prize = ret.prize or {}
        AchievementData.used_achieve = ret.used_achieve or {}
        AchievementData.allAchieveData = ret.data or {}
        AchievementData.next_achieve_target = ret.next_achieve_target or 0
        AchievementData.achieve_gifts_to_get = ret.achieve_gifts_to_get or 0
        if AchievementData.prize then
          AchievementData:SetCurAchieveLevel()
        end
        AchievementData.achieveMgr:NotifyEvent(AchievementDefine.ShowAchievementPanel)
        IsAchieveNeedInit = false
        return
      else
        ShowGameTips(GetS(60119), 3)
      end
    end
    IsAchieveNeedInit = true
  end,
  ReqAchieveRewardList = function(self)
    if self.achieveMgr.AchievementShow then
      local now_ = os.time()
      local uin_ = AccountManager:getUin() or get_default_uin()
      local spliceStr = http_getS1()
      local uin = t_exhibition.uin
      local url_ = g_http_common .. "/miniw/achieve?act=get_achieve_task_reward&op_uin=" .. uin .. "&" .. spliceStr
      Log(url_)
      ShowLoadLoopFrame(true, "file:PlayerExhibitionCenter -- func:ReqAchieveRewardList")
      ns_http.func.rpc(url_, self.RespAchieveRewardList, {callback = ext_callback}, nil, true)
    end
  end,
  RespAchieveRewardList = function(ret)
    print("AchievementData.ResqAchieveRewardList()", ret)
    ShowLoadLoopFrame(false)
    if ret and ret.ret == 0 then
      AchievementData.rewardList = ret.data or {}
      UIAchievementMgr:NotifyEvent(AchievementDefine.ShowAchieveRewardPanel)
    else
      ShowGameTips(GetS(60120), 3)
    end
  end,
  ReqCurAchieveLevelList = function(self, temp)
    if self.achieveMgr.AchievementShow then
      local uin = t_exhibition.uin
      local url_ = g_http_common .. "/miniw/achieve?act=query_achieve_task&op_uin=" .. uin .. "&" .. http_getS1()
      Log(url_)
      self.temp = temp
      ShowLoadLoopFrame(true, "file:PlayerExhibitionCenter -- func:ReqCurAchieveLevelList")
      ns_http.func.rpc(url_, self.RespCurAchieveLevelList, {callback = ext_callback}, nil, true)
    end
  end,
  RespCurAchieveLevelList = function(ret)
    print("AchievementData.RespCurAchieveLevelList()", ret)
    ShowLoadLoopFrame(false)
    if ret and ret.ret == 0 then
      AchievementData.achieveDetail = ret.data or {}
      if AchievementData.temp ~= nil then
        UIAchievementMgr:ObtainedAchieveDetailCallBack(AchievementData.temp)
      end
      AchievementData.temp = nil
    end
  end,
  GetTotalAchieve = function(self)
    return self.total_achieve
  end,
  SetCurAchieveLevel = function(self)
    local isInit = false
    local curMaxValue = self:GetTotalAchieve()
    for k, v in pairs(self.prize) do
      if v > self:GetTotalAchieve() and v < curMaxValue then
        curMaxValue = v
      elseif v > self:GetTotalAchieve() and isInit == false then
        curMaxValue = v
        isInit = true
      end
    end
    self.curMaxAchieveValue = curMaxValue
    return curMaxValue
  end,
  InitAchieveResources = function(self)
    self.icon_Resources = {
      [1001] = {
        icon_name = "cj_bosskiller",
        describe = 9340
      },
      [1002] = {
        icon_name = "cj_baozangnum",
        describe = 9341
      },
      [1003] = {
        icon_name = "cj_shengcuntianshu",
        describe = 9342
      },
      [1004] = {
        icon_name = "cj_jixianbosskiller",
        describe = 9343
      },
      [1005] = {
        icon_name = "cj_shenmiliwu",
        describe = 9344
      },
      [1006] = {
        icon_name = "cj_hotmapnum",
        describe = 9345
      },
      [1007] = {
        icon_name = "cj_jianshangjia",
        describe = 9346
      },
      [1008] = {
        icon_name = "cj_haoyounum",
        describe = 9347
      },
      [1009] = {
        icon_name = "cj_fensinum",
        describe = 9348
      },
      [1010] = {icon_name = "cj_dianzan", describe = 9349},
      [1011] = {icon_name = "cj_jiaohua", describe = 9350},
      [1012] = {
        icon_name = "cj_chuchong",
        describe = 9351
      },
      [1013] = {
        icon_name = "cj_tujiannum",
        describe = 9352
      },
      [1014] = {
        icon_name = "cj_shouhuonum",
        describe = 9353
      },
      [1015] = {
        icon_name = "cj_guoshilv",
        describe = 9354
      },
      [1016] = {
        icon_name = "cj_juesenum",
        describe = 9355
      },
      [1017] = {icon_name = "cj_jueselv", describe = 9356},
      [1018] = {icon_name = "cj_pifunum", describe = 9357},
      [1019] = {
        icon_name = "cj_zuojinum",
        describe = 9358
      },
      [1020] = {icon_name = "cj_avtnum", describe = 9359},
      [1021] = {
        icon_name = "cj_shimingzhi",
        describe = 9360
      },
      [1022] = {
        icon_name = "cj_chixudenglu",
        describe = 9361
      },
      [1024] = {
        icon_name = "cj_fangzhapian",
        describe = 9385
      },
      [1025] = {
        icon_name = "cj_mapcreator",
        describe = 9391
      },
      [1026] = {
        icon_name = "cj_videocreator",
        describe = 9392
      },
      [1027] = {
        icon_name = "cj_communitystar",
        describe = 9393
      },
      [1028] = {
        icon_name = "cj_finalists",
        describe = 9394
      },
      [1029] = {icon_name = "cj_gunskin", describe = 9395},
      [1030] = {
        icon_name = "cj_yinxiang",
        describe = 9397
      }
    }
    self.frame_Resources = {
      [1] = "cj_wood",
      [2] = "cj_stone",
      [3] = "cj_iron",
      [4] = "cj_gold",
      [5] = "cj_diamond"
    }
  end,
  SetIncrementAchieveData = function(self, data)
    if self.allAchieveData then
      for k, v in pairs(data) do
        local t_achieveEpitome = self.allAchieveData[k]
        if t_achieveEpitome then
          t_achieveEpitome.achieve_to_get = 1
        end
        local achieveDetailList = self.achieveDetail
        if achieveDetailList == nil or next(achieveDetailList) == nil then
          self.incrementList = data
          return
        end
        self.incrementList = {}
        local t_achieveDetail = self.achieveDetail[k]
        if t_achieveDetail and t_achieveDetail.achieve_levels then
          for k1, v1 in pairs(t_achieveDetail.achieve_levels) do
            for k2, v2 in pairs(v.achieve_levels) do
              if v2.level == v1.level then
                v1.stat = v2.stat
                break
              end
            end
          end
        end
      end
    end
  end,
  SetObtainAchieveData = function(self, id)
    if id < 1000 then
      return
    end
    local t_changeData = self.allAchieveData[id]
    local t_achieveDetail = self.achieveDetail[id]
    if t_changeData and next(t_changeData) ~= nil then
      t_changeData.achieve_to_get = 2
    end
    if t_achieveDetail and t_achieveDetail.achieve_levels then
      for k, v in pairs(t_achieveDetail.achieve_levels) do
        v.stat = 2
        if t_changeData and next(t_changeData) ~= nil and (t_changeData.achieve_level == nil or t_changeData.achieve_level < v.level) then
          t_changeData.achieve_level = v.level
          t_changeData.achieve_time = v.time
        end
      end
    end
  end,
  GetLastAchieveLevelValue = function(self, number)
    if number < 0 then
      return
    end
    local lastValue = 0
    for k, v in pairs(self.prize) do
      if v <= number and v > lastValue then
        lastValue = v
      end
    end
    return lastValue
  end
}
UIAchievementMgr = {
  IsInit = false,
  IsHFInit = false,
  t_data = AchievementData,
  uin = AccountManager:getUin(),
  AchievementShow = true,
  getAwardCellNum = 0,
  EventList = {},
  PanelList = {},
  RoleInfoIcon = {
    {
      name = t_exhibition:getUiName() .. "RoleInfoGender"
    },
    {
      name = t_exhibition:getUiName() .. "RealnameInfoFrame"
    },
    {
      name = t_exhibition:getUiName() .. "RoleInfoPhoneBindingIcon"
    },
    {
      name = t_exhibition:getUiName() .. "RoleInfoQQVipIcon"
    }
  },
  SetRequestAllFlag = function()
    IsAchieveNeedInit = true
  end,
  Init = function(self)
    if next(self.PanelList) == nil then
      print("t_exhibition:isThreeVerOpen()", t_exhibition:isThreeVerOpen())
      if t_exhibition:isThreeVerOpen() then
        self.PanelList[#self.PanelList + 1] = PEC_AchievementNewPanel
      else
        self.PanelList[#self.PanelList + 1] = PEC_AchievementPanel
      end
      self.PanelList[#self.PanelList + 1] = PEC_ExhibitionRewardPanel
      self.PanelList[#self.PanelList + 1] = PEC_AchieveSuccessPanel
      self.PanelList[#self.PanelList + 1] = PEC_ObtainAchieveRewardPanel
      self.PanelList[#self.PanelList + 1] = PEC_ShareAchievePanel
    end
    if check_apiid_ver_conditions(ns_version.achieve) and ns_version.achieve.url then
      self.AchievementShow = true
    else
      self.AchievementShow = false
    end
    if t_exhibition.isHost == false or self.uin ~= t_exhibition.uin then
      self.IsInit = false
      self.IsHFInit = false
      self.uin = t_exhibition.uin
      AchievementData:Reset()
      self.PanelList[1]:HideAchievePanelBeforeGetData()
    end
    if self.AchievementShow then
      if not IsAchieveNeedInit and (self.IsInit and getglobal(t_exhibition:getUiName()):IsShown() or self.IsHFInit and getglobal("BlockSetHonorFrame"):IsShown()) then
        self:ReqIncrementAchieveData()
      else
        for k, v in pairs(self.PanelList) do
          v:OnLoad()
        end
        self.t_data = AchievementData
        self.t_data:Init()
        if getglobal(t_exhibition:getUiName()):IsShown() then
          self.IsInit = true
        elseif getglobal("BlockSetHonorFrame"):IsShown() then
          self.IsHFInit = true
        end
      end
      UIAchievementMgr.t_data:ReqCurAchieveLevelList()
    end
  end,
  RegisterEvent = function(self, eventName, panelName)
    if self.EventList[eventName] == nil then
      self.EventList[eventName] = {}
    end
    for k, v in pairs(self.EventList[eventName]) do
      if v == panelName then
        return
      end
    end
    table.insert(self.EventList[eventName], panelName)
  end,
  UnRegisterEvent = function(self, eventName, panelName)
    if self.EventList[eventName] == nil then
      return
    end
    for k, v in pairs(self.EventList[eventName]) do
      if v == panelName then
        table.remove(self.EventList[eventName], panelName)
      end
    end
  end,
  NotifyEvent = function(self, eventName, data)
    if self.EventList[eventName] then
      for k, v in pairs(self.EventList[eventName]) do
        v:OnEvent(eventName, data)
      end
    end
  end,
  GetAchievementPanelData = function(self)
    local data = {}
    data.AllNum = self.t_data.task_size
    data.AllAchieve = self.t_data.allAchieveData
    data.achieveValue = {
      Num = self.t_data:GetTotalAchieve(),
      AllNum = self.t_data:SetCurAchieveLevel(),
      LastNum = self.t_data:GetLastAchieveLevelValue(self.t_data:GetTotalAchieve()),
      RewardId = self.t_data.next_achieve_target,
      NeedGetGift = self.t_data.achieve_gifts_to_get
    }
    return data
  end,
  GetAchieveDetailById = function(self, id)
    local t_detail = {}
    local t_data = {}
    t_detail = self.t_data.achieveDetail[id]
    if t_detail == nil or next(t_detail) == nil then
      return nil
    end
    if t_detail.achieve_levels then
      for k, v in pairs(t_detail.achieve_levels) do
        local t_temp = {}
        for k1, v1 in pairs(t_detail.levels) do
          if v.level == v1.level then
            t_temp = v1
            t_temp.time = v.time
            t_temp.stat = v.stat or 2
            break
          end
        end
      end
    end
    t_data.data = t_detail.levels
    t_data.achieveName = self.t_data.allAchieveData[id].title
    t_data.finished = t_detail.finished
    return t_data
  end,
  GetAchieveRewardData = function(self)
    if next(self.t_data.rewardList) ~= nil then
      local data = {}
      data.rewardList = self.t_data.rewardList
      data.totalAchieve = self.t_data:GetTotalAchieve()
      return data
    else
      Log("\232\142\183\229\143\150\230\136\144\229\176\177\229\165\150\229\138\177\228\191\161\230\129\175\229\164\177\232\180\165")
      return nil
    end
  end,
  ObtainedAchieveDetail = function(self, temp)
    if self.t_data.achieveDetail == nil or next(self.t_data.achieveDetail) == nil then
      self.t_data:ReqCurAchieveLevelList(temp)
      return false
    else
      return true
    end
  end,
  LoadAchieveRewardList = function(self)
    self.t_data:ReqAchieveRewardList()
  end,
  GetTimeStamp = function(self, t)
    return os.date("%Y.%m.%d", t)
  end,
  GetCurUseAchieve = function(self)
    local used_achieve = self.t_data.used_achieve
    if next(used_achieve) ~= nil then
      return used_achieve
    end
  end,
  ReqUseAchieve = function(self, level, id)
    print("ReqUseAchieve: level = ", level, ", id = ", id)
    if self.AchievementShow then
      local achieveId = id
      if achieveId == nil or achieveId < 0 then
        achieveId = PEC_AchieveSuccessPanel.achieveId
      end
      local data = self.t_data.allAchieveData[achieveId]
      if next(data) ~= nil then
        data.level = level
        local uin = t_exhibition.uin
        local url_ = g_http_common .. "/miniw/achieve?act=use_achieve_medal&op_uin=" .. uin .. "&aid=" .. achieveId .. "&level=" .. level .. "&" .. http_getS1()
        Log(url_)
        ShowLoadLoopFrame(true, "file:PlayerExhibitionCenter -- func:ReqUseAchieve")
        ns_http.func.rpc(url_, self.RespUseAchieve, data, nil, true)
      end
    end
  end,
  RespUseAchieve = function(ret, data)
    print("UIAchievementMgr:RespUseAchieve()", ret)
    ShowLoadLoopFrame(false)
    if ret and ret.ret == 0 then
      ShowGameTips(GetS(20601, GetS(data.title)))
      if next(data) ~= nil then
        UIAchievementMgr.t_data.used_achieve.id = data.id
        UIAchievementMgr.t_data.used_achieve.level = data.level
        UIAchievementMgr.t_data.used_achieve.title = data.title
        UIAchievementMgr:NotifyEvent(AchievementDefine.SetUseAchieveSuccess, data)
      end
    else
      ShowGameTips(GetS(20626), 3)
    end
  end,
  GetIconResources = function(self, id)
    local t_icon = self.t_data.icon_Resources
    if t_icon and next(t_icon) == nil then
      self.t_data:InitAchieveResources()
    end
    if t_icon and next(t_icon) ~= nil and t_icon[id] and next(t_icon[id]) then
      return t_icon[id]
    end
  end,
  GetFrameResources = function(self, level)
    local t_frame = self.t_data.frame_Resources
    if t_frame and next(t_frame) == nil then
      self.t_data:InitAchieveResources()
    end
    if next(t_frame) ~= nil and t_frame[level] then
      return t_frame[level]
    end
  end,
  ReqCancelUseAchieve = function(self)
    if self.AchievementShow then
      local uin = t_exhibition.uin
      local url_ = g_http_common .. "/miniw/achieve?act=cancel_achieve_medal&op_uin=" .. uin .. "&" .. http_getS1()
      Log(url_)
      ShowLoadLoopFrame(true, "file:PlayerExhibitionCenter -- func:ReqCancelUseAchieve")
      ns_http.func.rpc(url_, self.RespCancelUseAchieve, data, nil, true)
    end
  end,
  RespCancelUseAchieve = function(ret)
    print("UIAchievementMgr:RespCancelUseAchieve()", ret)
    ShowLoadLoopFrame(false)
    if next(ret) ~= nil and ret.ret == 0 then
      local title = UIAchievementMgr.t_data.used_achieve.title
      ShowGameTips(GetS(20602, GetS(title)), 3)
      UIAchievementMgr.t_data.used_achieve = {}
      UIAchievementMgr:NotifyEvent(AchievementDefine.CancelUseAchieve)
    else
    end
  end,
  ReqIncrementAchieveData = function(self, uin)
    if self.AchievementShow then
      local uin_ = t_exhibition and t_exhibition.uin or uin
      local url_ = g_http_common .. "/miniw/achieve?act=query_achieve_increment_task&op_uin=" .. uin_ .. "&" .. http_getS1()
      Log(url_)
      ShowLoadLoopFrame(true, "file:PlayerExhibitionCenter -- func:ReqIncrementAchieveData")
      ns_http.func.rpc(url_, self.RespIncrementAchieveData, nil, nil, true)
    end
  end,
  RespIncrementAchieveData = function(ret)
    print("UIAchievementMgr:RespIncrementAchieveData()", ret)
    ShowLoadLoopFrame(false)
    if ret and ret.ret == 0 then
      UIAchievementMgr.PanelList[1]:ShowAchievePanelBeforeGetData()
      if ret.data and next(ret.data) ~= nil then
        UIAchievementMgr.t_data:SetIncrementAchieveData(ret.data)
      end
      UIAchievementMgr:NotifyEvent(AchievementDefine.ObtainAchieveIncrementData)
    else
      ShowGameTips(GetS(20644), 3)
    end
  end,
  ReqGetAchieve = function(self, id)
    if self.AchievementShow then
      local uin = t_exhibition.uin
      local url_ = g_http_common .. "/miniw/achieve?act=set_achieve_medal&op_uin=" .. uin .. "&task_id=" .. id .. "&" .. http_getS1()
      Log(url_)
      ShowLoadLoopFrame(true, "file:PlayerExhibitionCenter -- func:ReqGetAchieve")
      ns_http.func.rpc(url_, self.RespGetAchieve, id, nil, true)
    end
  end,
  RespGetAchieve = function(ret, id)
    print("UIAchievementMgr:RespGetAchieve()", id, ",ret=", ret)
    ShowLoadLoopFrame(false)
    if ret and ret.ret == 0 then
      NewRedDotMgr:CancelRedDotItem(NewRedDotConst.E_DataType.Achieve, id)
      NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.Achieve)
      UIAchievementMgr.t_data.total_achieve = ret.total_achieve
      UIAchievementMgr.t_data.next_achieve_target = ret.next_achieve_target or UIAchievementMgr.t_data.next_achieve_target
      local dataList = UIAchievementMgr:GetNeedShowAchieveToExhibition(id)
      UIAchievementMgr:NotifyEvent(AchievementDefine.SetNeedExhibitAchieveData, dataList)
      UIAchievementMgr:QueryAndExhibitObtainAchieve()
      UIAchievementMgr.t_data:SetObtainAchieveData(id)
      UIAchievementMgr:NotifyEvent(AchievementDefine.ShowAchieveSuccessPanel, id)
      UIAchievementMgr:NotifyEvent(AchievementDefine.ShowAchievementPanel, id)
      UIAchievementMgr:NotifyEvent(AchievementDefine.UpdateAchieveMainPanelRedTag)
    else
      ShowGameTips(GetS(20644), 3)
    end
  end,
  GetNeedShowAchieveToExhibition = function(self, id)
    local t_changeData = self.t_data.allAchieveData[id]
    local t_achieveDetail = self.t_data.achieveDetail[id]
    local t_retData = {}
    if t_achieveDetail and t_achieveDetail.achieve_levels and next(t_achieveDetail.achieve_levels) ~= nil then
      for k, v in pairs(t_achieveDetail.achieve_levels) do
        if v.stat == 1 then
          local temp = {}
          temp.id = id
          temp.level = v.level
          temp.time = v.time
          temp.title = t_changeData.title
          temp.target = ""
          for k1, v1 in pairs(t_achieveDetail.levels) do
            if v1.level == v.level then
              temp.target = v1.target
            end
          end
          table.insert(t_retData, temp)
        end
      end
    end
    return t_retData
  end,
  ObtainedAchieveDetailCallBack = function(self, id)
    if self.t_data.incrementList and next(self.t_data.incrementList) ~= nil then
      self.t_data:SetIncrementAchieveData(self.t_data.incrementList)
    end
    local t_achieveEpitome = self.t_data.allAchieveData[id]
    if t_achieveEpitome and t_achieveEpitome.achieve_to_get and t_achieveEpitome.achieve_to_get == 1 then
      self:ReqGetAchieve(id)
    else
      self:NotifyEvent(AchievementDefine.ShowAchieveSuccessPanel, id)
    end
  end,
  AchieveModuleCanShow = function(self)
    if check_apiid_ver_conditions(ns_version.achieve) and ns_version.achieve.url then
      return true
    else
      return false
    end
  end,
  ReqAchieveRewardByCode = function(self, data)
    if self.AchievementShow then
      local now_ = os.time()
      local uin_ = AccountManager:getUin() or get_default_uin()
      local spliceStr = http_getS1()
      local uin = t_exhibition.uin
      local url_ = g_http_common .. "/miniw/achieve?act=send_achieve_task_reward_result&op_uin=" .. uin .. "&code=" .. data.code .. "&" .. spliceStr
      Log(url_)
      ShowLoadLoopFrame(true, "file:PlayerExhibitionCenter -- func:ReqAchieveRewardByCode")
      ns_http.func.rpc(url_, self.RespAchieveRewardByCode, data, nil, true)
    end
  end,
  RespAchieveRewardByCode = function(ret, data)
    print("UIAchievementMgr:RespAchieveRewardByCode()", ret)
    ShowLoadLoopFrame(false)
    if ret then
      if ret.ret == 0 then
        if AccountManager.notify_data_update then
          AccountManager:notify_data_update()
        end
        UIAchievementMgr:NotifyEvent(AchievementDefine.ObtainAchieveRewardSuccess, data)
        UIAchievementMgr:NotifyEvent(AchievementDefine.UpdateAchieveMainPanelRedTag, data)
      elseif ret.ret == 2 then
        ShowGameTips(GetS(20626), 3)
      elseif ret.ret == 3 then
        ShowGameTips(GetS(20626), 3)
      elseif ret.ret == 4 then
        ShowGameTips(GetS(4911), 3)
      else
        ShowGameTips(GetS(4089), 3)
      end
    end
  end,
  QueryAndExhibitObtainAchieve = function(self)
    local num = PEC_ObtainAchieveRewardPanel:GetNeedExhibitDataNum()
    if 0 < num then
      self:NotifyEvent(AchievementDefine.ShowObtainAchieveRewardPanel)
    end
  end,
  GetLeftTabTag = function(self, idx)
    if t_exhibition:isThreeVerOpen() then
      local t_Tab = t_ExhibitionCenter.leftTabs
      for index = 1, #t_Tab.ID do
        if t_ExhibitionCenter.define.tabHome == t_Tab.ID[index] or idx and idx == t_Tab.ID[index] then
          ui_tabRedTag = getglobal(t_exhibition:getUiName() .. "LeftTabBtn" .. t_Tab.ID[index] .. "RedTag")
          break
        end
      end
    end
    return ui_tabRedTag
  end,
  GetLeftTab = function(self, idx)
    if t_exhibition:isThreeVerOpen() then
      local t_Tab = t_ExhibitionCenter.leftTabs
      for index = 1, #t_Tab.ID do
        if t_ExhibitionCenter.define.tabHome == t_Tab.ID[index] or idx and idx == t_Tab.ID[index] then
          ui_tabRedTag = getglobal(t_exhibition:getUiName() .. "LeftTabBtn" .. t_Tab.ID[index])
          break
        end
      end
    end
    return ui_tabRedTag
  end,
  GetRewardRedTag = function(self)
    local ui_rewardRedTag = getglobal("ExhibitionInfoPage4AchievementStateRewardBtnRedTag")
    if t_exhibition:isThreeVerOpen() then
      ui_rewardRedTag = getglobal("NewPlayerCenterMedalViewAchievementStateRewardBtnRedTag")
    end
    return ui_rewardRedTag
  end,
  SetRedTagState = function(self, isShow, id)
    local keyName = "AchieveRedTag"
    local ui_tabRedTag = self:GetLeftTabTag(1)
    local ui_rewardRedTag = self:GetRewardRedTag()
    if t_exhibition.isHost then
      local mergeData = NewRedDotMgr:GetMergeRedDotData(NewRedDotConst.E_MergeDataType.PCEPageMain)
      NewRedDotMgr:UpdateOldUI(self:GetLeftTab(1), mergeData.redDotType, mergeData.redDotNum)
    else
      ui_tabRedTag:Hide()
    end
    if isShow then
      RefreshMiniLobbyProfileArchiveRedTag(true)
      RefreshFguiMainHeadReadTag(true)
      if tonumber(id) == 1 then
        ui_rewardRedTag:Show()
        self:SetToGetGiftRewardSign(true)
      end
    else
      ui_rewardRedTag:Hide()
      RefreshMiniLobbyProfileArchiveRedTag(false)
      RefreshFguiMainHeadReadTag(false)
    end
    setkv(keyName, isShow)
  end,
  GetRedTagState = function(self, op_uin)
    local ui_tabRedTag = getglobal("PlayerExhibitionCenterLeftTabBtn4RedTag")
    local keyName = "AchieveRedTag"
    local isShow = getkv(keyName, nil, op_uin)
    if isShow then
      ui_tabRedTag:Show()
      RefreshMiniLobbyProfileArchiveRedTag(true)
      RefreshFguiMainHeadReadTag(true)
    else
      ui_tabRedTag:Hide()
      RefreshMiniLobbyProfileArchiveRedTag(false)
      RefreshFguiMainHeadReadTag(false)
    end
  end,
  SetToGetGiftRewardSign = function(self, isHas)
    if isHas then
      self.t_data.achieve_gifts_to_get = 1
    else
      self.t_data.achieve_gifts_to_get = 0
    end
  end
}
PEC_Tools = {
  SetUiTextSelfAdaptionWidth = function(UiText, text)
    UiText:SetText(text)
    local width = UiText:GetTextExtentWidth(text)
    UiText:SetWidth(width)
    return width
  end,
  SetUiTextSelfAdaptionScale = function(UiText, text)
    UiText:SetText(text)
    local width1 = UiText:GetTextExtentWidth(text)
    local realWidth = UiText:GetWidth()
    local scale = 1
    if width1 >= realWidth then
      scale = realWidth / width1
    end
    UiText:SetScale(scale)
  end
}
playerAchieveUsed = {
  AllUsedAchieve = {},
  SetUsedAchieve = function(uin, achieveData)
    print("playerAchieveUsed.SetUsedAchieve()", uin, achieveData)
    local this = playerAchieveUsed
    if achieveData and uin then
      this.AllUsedAchieve[uin] = achieveData
    end
  end,
  ClearUsedAchieve = function(uin)
    if uin == nil then
      return
    end
    local this = playerAchieveUsed
    local achieveData = this.AllUsedAchieve[uin]
    if achieveData ~= nil then
      this.AllUsedAchieve[uin] = {}
    end
  end,
  GetUsedAchieve = function(uin)
    if uin == nil then
      return
    end
    local this = playerAchieveUsed
    local achieveData = this.AllUsedAchieve[uin]
    if achieveData then
      return achieveData
    else
      return nil
    end
  end
}

function ReqCurUseAchieveByUin(uin)
  print("ReqCurUseAchieveByUin()", uin)
  local canShow = UIAchievementMgr:AchieveModuleCanShow()
  if canShow == false then
    return
  end
  local url_ = g_http_common .. "/miniw/achieve?act=query_others_achieve_task&op_uin=" .. uin .. "&" .. http_getS1()
  Log(url_)
  ns_http.func.rpc(url_, RespCurUseAchieveByUin, uin, nil, true)
end

function RespCurUseAchieveByUin(ret, uin)
  print("RespCurUseAchieveByUin()", ret)
  if ret and ret.ret == 0 then
    local achieveData = ret.data[1].used_achieve
    local canShow = false
    if achieveData and next(achieveData) ~= nil then
      playerAchieveUsed.SetUsedAchieve(uin, achieveData)
      ShowGameScenePlayerAchieve(uin)
      OnPlayerEnter(uin)
    else
      canShow = false
      playerAchieveUsed.ClearUsedAchieve(uin)
    end
  end
end

function ShowGameScenePlayerAchieve(uin)
  local canShow = false
  local achieveData
  achieveData = playerAchieveUsed.GetUsedAchieve(uin)
  if achieveData and next(achieveData) ~= nil then
    canShow = true
  else
    canShow = false
  end
  if not CurWorld then
    return
  end
  local num = CurWorld:getActorMgr():getNumPlayer()
  if num <= 0 then
    return
  end
  local player
  for i = 0, num - 1 do
    local t_player = CurWorld:getActorMgr():getIthPlayer(i)
    if t_player and t_player:getUin() == uin then
      player = t_player
      break
    end
  end
  if player == nil then
    return
  end
  if canShow then
    UIAchievementMgr.t_data:InitAchieveResources()
    local icon_Res = UIAchievementMgr:GetIconResources(achieveData.id)
    local frame_Res = UIAchievementMgr:GetFrameResources(achieveData.level)
    if icon_Res and icon_Res.icon_name then
      player:setAchieveInfo(true, icon_Res.icon_name, frame_Res)
    end
  else
    player:setAchieveInfo(true, "", "")
  end
end

function OnAchievePostingMsg(msg)
  print("OnAchievePostingMsg(msg)", msg)
  if msg then
    UIAchievementMgr:SetRedTagState(true, msg.id)
  end
end

function AchievementSlider_OnMouseWheel()
end

function PEC_AchievementBtn_OnClick()
  if t_exhibition.isHost == false then
    return
  end
  getglobal("ExhibitionInfoPage4AchievementSlider"):setDealMsg(false)
  local id = this:GetParentFrame():GetClientID()
  local isShowRedTag = false
  if getglobal(this:GetParentFrame():GetName() .. "RedTag"):IsShown() then
    isShowRedTag = true
  end
  if isShowRedTag then
    standReportEvent("7", "PERSONAL_INFO_MEDAL", "Medal", "click", {
      slot = tostring(id)
    })
    UIAchievementMgr.t_data:ReqCurAchieveLevelList(id)
  elseif UIAchievementMgr:ObtainedAchieveDetail(id) then
    standReportEvent("7", "PERSONAL_INFO_MEDAL", "CollectRewards", "click", {
      slot = tostring(id)
    })
    UIAchievementMgr:NotifyEvent(AchievementDefine.ShowAchieveSuccessPanel, id)
    if getglobal("BlockSetHonorFrame"):IsShown() then
      GetInst("UIManager"):GetCtrl("BlockSetHonorFrame"):SetCurOpenAchieveId(id)
    end
  end
end

function PEC_AchieveSuccessArrowBtn_OnClick(id)
  if id == 1 then
    UIAchievementMgr:NotifyEvent(AchievementDefine.SuccessPanelArrowBtnClick, false)
  elseif id == 2 then
    UIAchievementMgr:NotifyEvent(AchievementDefine.SuccessPanelArrowBtnClick, true)
  end
end

function ExhibitionAchieveSuccessFrameCenterInfoSetBtn_OnClick()
  if t_exhibition.isHost == false then
    return
  end
  if getglobal(t_exhibition:getUiName()):IsShown() then
    local id = this:GetParentFrame():GetClientID()
    local ui_text = getglobal(this:GetName() .. "Name")
    local content = ui_text:GetText()
    if string.find(content, GetS(7302)) ~= nil then
      UIAchievementMgr:ReqCancelUseAchieve()
    elseif string.find(content, GetS(20595)) ~= nil then
      UIAchievementMgr:ReqUseAchieve(id)
    end
  elseif getglobal("BlockSetHonorFrame"):IsShown() then
    local ui_HomelandHFSetBtnText = getglobal(this:GetName() .. "Name")
    local content = ui_HomelandHFSetBtnText:GetText()
    if string.find(content, GetS(20134)) ~= nil then
      ui_HomelandHFSetBtnText:SetText(GetS(41372))
      GetInst("UIManager"):GetCtrl("BlockSetHonorFrame"):HonorFrameShowBtn_OnClick(false)
    elseif string.find(content, GetS(41372)) ~= nil then
      ui_HomelandHFSetBtnText:SetText(GetS(20134))
      local level = this:GetParentFrame():GetClientID()
      GetInst("UIManager"):GetCtrl("BlockSetHonorFrame"):HonorFrameShowBtn_OnClick(true, level)
    end
  end
end

function PEC_RewardBtn_OnClick()
  if t_exhibition.isHost == false then
    return
  end
  standReportEvent("7", "PERSONAL_INFO_MEDAL", "CollectRewards", "view")
  UIAchievementMgr:LoadAchieveRewardList()
end

function PEC_AchieveLevelCellBtn_OnClick()
  if t_exhibition.isHost == false then
    return
  end
  local level = this:GetClientID()
  local uiName = this:GetName()
  local data = {}
  data.level = level
  data.uiName = uiName
  UIAchievementMgr:NotifyEvent(AchievementDefine.SelectAchievelevelCell, data)
end

function PEC_AchieveLevelCellIconBtn_OnClick()
  if t_exhibition.isHost == false then
    return
  end
  local level = this:GetParentFrame():GetClientID()
  local uiName = this:GetParentFrame():GetName()
  local data = {}
  data.level = level
  data.uiName = uiName
  UIAchievementMgr:NotifyEvent(AchievementDefine.SelectAchievelevelCell, data)
end

function PEC_AchieveLevelCellGetBtn_OnClick()
  if t_exhibition.isHost == false then
    return
  end
  local id = this:GetParentFrame():GetClientID()
  local ui_text = getglobal(this:GetName() .. "Name")
  local content = ui_text:GetText()
  if string.find(content, GetS(7302)) ~= nil then
    UIAchievementMgr:ReqCancelUseAchieve()
  elseif string.find(content, GetS(20595)) ~= nil then
    UIAchievementMgr:ReqUseAchieve(id)
  end
end

function PEC_GetAchieveRewardBtn_OnClick()
  local m_uiIndex = this:GetClientUserData(0)
  local m_code = this:GetClientUserData(1)
  local m_id = this:GetClientUserData(2)
  local m_num = this:GetClientUserData(3)
  local data = {
    uiIndex = m_uiIndex,
    code = m_code,
    id = m_id,
    num = m_num
  }
  UIAchievementMgr:ReqAchieveRewardByCode(data)
end

function PEC_ObtainAchieveRewardFrame_OnLoad()
  this:setUpdateTime(0.05)
end

local t_viewScale = 0.2

function PEC_ObtainAchieveRewardFrame_OnUpdate()
  local ui_view = getglobal("ObtainAchieveRewardFrameView")
  if t_viewScale < 1 then
    t_viewScale = t_viewScale + 0.1
  end
  if 1 < t_viewScale then
    t_viewScale = 1
  end
  ui_view:setActorScale(0.95 * t_viewScale, 0.95 * t_viewScale, 0.95 * t_viewScale)
end

function PEC_ObtainAchieveRewardFrame_OnShow()
end

function PEC_ObtainAchieveRewardFrame_OnClick()
  getglobal("ObtainAchieveRewardFrame"):Hide()
  UIAchievementMgr:QueryAndExhibitObtainAchieve()
end

function PEC_UseAchieveBtn_OnClick()
  UIAchievementMgr:NotifyEvent(AchievementDefine.ExhibitPanelUseAchieve)
end

function PEC_ExhibitAchievePanelShareBtn_OnClick()
  local id = this:GetClientUserData(0)
  local level = this:GetClientUserData(1)
  local title = this:GetClientUserData(2)
  local target = this:GetClientUserData(3)
  local data = {}
  data.id = id
  data.level = level
  data.title = title
  data.target = target
  statisticsGameEvent(61035, "%d", id, "%d", level)
  UIAchievementMgr:NotifyEvent(AchievementDefine.StartSnapshotForAchieveShare, data)
end

function ExhibitionInfoPage4_OnShow()
end

function ExhibitionAchieveShareFrame_OnLoad()
  this:setUpdateTime(0)
end

function ExhibitionAchieveShareFrame_OnShow()
end

function ExhibitionAchieveShareFrame_OnHide()
  PECAchieveShare = true
end

function ExhibitionAchieveShareFrame_OnUpdate()
  if SnapshotForShare:isSnapshotFinished() and PECAchieveShare then
    PECAchieveShare = false
    UIAchievementMgr:NotifyEvent(AchievementDefine.EndSnapshotForAchieveShare)
  end
end

function ExhibitionAchieveSuccessFrame_OnClick()
end

function PEC_ShowQQVIPIcon(uin)
  if isShouQPlatform() and iOSShouQConfig(9, true) then
    local list = UIAchievementMgr.RoleInfoIcon
    local qqVip = getglobal(list[4].name)
    if isShouQTencentVip(uin, PEC_ShowQQVIPIcon) then
      local result = ReqShouQvip()
      if result and tonumber(result) > 0 then
        result = tonumber(result) or 0
        for i = #list, 1, -1 do
          local curFrame = getglobal(list[i].name)
          if i < 4 and curFrame:IsShown() then
            if LuaInterface:band(result, LuaInterface:lshift(1, 1)) ~= 0 then
              qqVip:SetTexUV("icon_qqvip")
            elseif LuaInterface:band(result, 1) ~= 0 then
              qqVip:SetTexUV("logo_qqvip")
            end
            qqVip:SetPoint("LEFT", list[i].name, "RIGHT", 10, 0)
            qqVip:Show()
            return
          end
        end
      else
        qqVip:Hide()
      end
    else
      qqVip:Hide()
    end
  end
end

ReportDefine = {
  friendDefine = {
    Friend = 1,
    Playmate = 2,
    Attention = 3,
    AddFriend = 4,
    BlackList = 5,
    QQFriend = 6
  },
  frameDefine = {
    FriendFrame = 1,
    RoomFrame = 2,
    MiniWorkFrame = 3
  },
  roomDefine = {
    DownLoad = 1,
    Collection = 2,
    Search = 3,
    Popular = 4
  },
  roomSubDefine = {
    All = 1,
    Adventure = 2,
    Create = 3,
    Battle = 4,
    Parkour = 5,
    Decrypt = 6,
    Circuit = 7,
    Other = 8
  },
  PlayerCenterDefine = {Oneself = 1, Others = 2},
  MiniWorkDefine = {
    HomePage = 1,
    Map = 2,
    Special = 3,
    Collection = 4,
    Search = 5,
    MyType = 6
  },
  MiniWorkHomepageSubDefine = {
    Selected = 1,
    Recommend = 2,
    Popular = 3,
    Selectiveplay = 4,
    Select = 5,
    Creator = 6,
    Expect = 7,
    Select_Second = 8,
    Creator_Second = 9,
    Expect_Second = 10
  },
  MiniWorkMapSubDefine = {
    Selected = 1,
    Recommend = 2,
    Gameplayer = 3
  },
  MiniWorkMytypeSubDefine = {
    MyMap = 1,
    Subscribe = 2,
    Attention = 3
  }
}
MapDownloadReportMgr = {
  mainFrameName = -1,
  friendTabId = -1,
  roomType = -1,
  roomSubType = -1,
  playerCenterType = -1,
  miniworkType = -1,
  miniworkHomepageSubType = -1,
  miniworkMapSubType = -1,
  miniworkMyTypeSubType = -1,
  SetFrameName = function(self, frameID)
    if frameID <= 0 then
      return
    end
    self.mainFrameName = frameID
  end,
  ClearFrameName = function(self)
    self.mainFrameName = -1
  end,
  SetFriendDownloadType = function(self, friendId)
    if friendId <= 0 then
      return
    end
    self.friendTabId = friendId
  end,
  SetRoomDownloadType = function(self, typeId)
    if typeId <= 0 then
      return
    end
    self.roomType = typeId
  end,
  SetRoomDownloadSubType = function(self, typeId)
    if typeId <= 0 then
      return
    end
    self.roomSubType = typeId
  end,
  SetPlayerCenterType = function(self, typeId)
    if typeId <= 0 then
      return
    end
    self.playerCenterType = typeId
  end,
  SetMiniWorkType = function(self, typeId)
    print("SetMiniWorkType()", typeId)
    if typeId <= 0 then
      return
    end
    if typeId == 7 then
      self.miniworkType = ReportDefine.MiniWorkDefine.HomePage
    elseif typeId == 1 then
      self.miniworkType = ReportDefine.MiniWorkDefine.Map
    elseif typeId == 4 then
      self.miniworkType = ReportDefine.MiniWorkDefine.Special
    elseif typeId == 5 then
      self.miniworkType = ReportDefine.MiniWorkDefine.Collection
    elseif typeId == 6 then
      self.miniworkType = ReportDefine.MiniWorkDefine.Search
    elseif typeId == 3 then
      self.miniworkType = ReportDefine.MiniWorkDefine.MyType
    end
  end,
  SetMiniWorkHomepageSubType = function(self, uiName)
    print("SetMiniWorkHomepageSubType()", uiName)
    if uiName then
      if string.find(uiName, "SectionWeeklyMaps") then
        self.miniworkHomepageSubType = ReportDefine.MiniWorkHomepageSubDefine.Selected
      elseif string.find(uiName, "SectionHotMaps") then
        self.miniworkHomepageSubType = ReportDefine.MiniWorkHomepageSubDefine.Popular
      elseif string.find(uiName, "FeaturedGameplay") then
        self.miniworkHomepageSubType = ReportDefine.MiniWorkHomepageSubDefine.Selectiveplay
      elseif string.find(uiName, "SectionConnoisseurMapsArchive") then
        self.miniworkHomepageSubType = ReportDefine.MiniWorkHomepageSubDefine.Recommend
      end
    end
  end,
  SetMiniWorkMainSubType = function(self, commendtype)
    print("SetMiniWorkMainSubType() commendtype = ", commendtype)
    if commendtype == 1 then
      self.miniworkHomepageSubType = ReportDefine.MiniWorkHomepageSubDefine.Select
    elseif commendtype == 2 then
      self.miniworkHomepageSubType = ReportDefine.MiniWorkHomepageSubDefine.Creator
    elseif commendtype == 3 then
      self.miniworkHomepageSubType = ReportDefine.MiniWorkHomepageSubDefine.Expect
    elseif commendtype == 4 then
      self.miniworkHomepageSubType = ReportDefine.MiniWorkHomepageSubDefine.Select_Second
    elseif commendtype == 5 then
      self.miniworkHomepageSubType = ReportDefine.MiniWorkHomepageSubDefine.Creator_Second
    elseif commendtype == 6 then
      self.miniworkHomepageSubType = ReportDefine.MiniWorkHomepageSubDefine.Expect_Second
    end
  end,
  SetMiniWorkMapSubType = function(self, typeId)
    print("SetMiniWorkMapSubType()", typeId)
    if typeId <= 0 then
      return
    end
    if typeId == 1 then
      self.miniworkMapSubType = ReportDefine.MiniWorkMapSubDefine.Recommend
    elseif typeId == 2 then
      self.miniworkMapSubType = ReportDefine.MiniWorkMapSubDefine.Selected
    elseif typeId == 3 then
      self.miniworkMapSubType = ReportDefine.MiniWorkMapSubDefine.Gameplayer
    end
  end,
  SetMiniWorkMyTypeSubType = function(self, typeId)
    print("SetMiniWorkMyTypeSubType()", typeId)
    if typeId <= 0 then
      return
    end
    self.miniworkMyTypeSubType = typeId
  end,
  TryReportMapDownload = function(self, owid, supportlang)
    if self.mainFrameName == ReportDefine.frameDefine.FriendFrame then
      self:ReportFriendMapDownload(owid, tostring(supportlang))
    elseif self.mainFrameName == ReportDefine.frameDefine.MiniWorkFrame then
      self:ReportMiniworkMapDownload(owid, tostring(supportlang))
    elseif self.mainFrameName == ReportDefine.frameDefine.RoomFrame then
      self:ReportRoomMapDownload(owid, tostring(supportlang))
    else
      self:ReportPlayerCenterMapDownload(owid, tostring(supportlang))
    end
  end,
  ReportPlayerCenterMapDownload = function(self, owid, supportlang)
    if self.playerCenterType == ReportDefine.PlayerCenterDefine.Oneself then
      statisticsGameEvent(62001, "%%lls", "MapDownload", "%d", 1, "%lld", owid, "%s", supportlang)
      setDownloadWhere(owid, 1)
    elseif self.playerCenterType == ReportDefine.PlayerCenterDefine.Others then
      statisticsGameEvent(62001, "%%lls", "MapDownload", "%d", 2, "%lld", owid, "%s", supportlang)
      setDownloadWhere(owid, 2)
    end
  end,
  ReportFriendMapDownload = function(self, owid, supportlang)
    if self.friendTabId == ReportDefine.friendDefine.AddFriend then
      statisticsGameEvent(62001, "%%lls", "MapDownload", "%d", 3, "%lld", owid, "%s", supportlang)
      setDownloadWhere(owid, 3)
    elseif self.friendTabId == ReportDefine.friendDefine.Attention then
      statisticsGameEvent(62001, "%%lls", "MapDownload", "%d", 4, "%lld", owid, "%s", supportlang)
      setDownloadWhere(owid, 4)
    elseif self.friendTabId == ReportDefine.friendDefine.BlackList then
      statisticsGameEvent(62001, "%%lls", "MapDownload", "%d", 5, "%lld", owid, "%s", supportlang)
      setDownloadWhere(owid, 5)
    elseif self.friendTabId == ReportDefine.friendDefine.Friend then
      statisticsGameEvent(62001, "%%lls", "MapDownload", "%d", 6, "%lld", owid, "%s", supportlang)
      setDownloadWhere(owid, 6)
    elseif self.friendTabId == ReportDefine.friendDefine.Playmate then
      statisticsGameEvent(62001, "%%lls", "MapDownload", "%d", 7, "%lld", owid, "%s", supportlang)
      setDownloadWhere(owid, 7)
    end
  end,
  ReportRoomMapDownload = function(self, owid, supportlang)
    if self.roomType == ReportDefine.roomDefine.Collection then
      statisticsGameEvent(62001, "%%lls", "MapDownload", "%d", 8, "%lld", owid, "%s", supportlang)
      setDownloadWhere(owid, 8)
    elseif self.roomType == ReportDefine.roomDefine.DownLoad then
      self:ReportRoomMapSubTypeDownload(owid, supportlang)
    elseif self.roomType == ReportDefine.roomDefine.Popular then
      statisticsGameEvent(62001, "%%lls", "MapDownload", "%d", 10, "%lld", owid, "%s", supportlang)
      setDownloadWhere(owid, 10)
    elseif self.roomType == ReportDefine.roomDefine.Search then
      statisticsGameEvent(62001, "%%lls", "MapDownload", "%d", 11, "%lld", owid, "%s", supportlang)
      setDownloadWhere(owid, 11)
    end
  end,
  ReportRoomMapSubTypeDownload = function(self, owid, supportlang)
    if self.roomSubType == ReportDefine.roomSubDefine.All then
      statisticsGameEvent(62001, "%%lls", "MapDownload", "%d", 9, "%lld", owid, "%s", supportlang)
      setDownloadWhere(owid, 9)
    elseif self.roomSubType == ReportDefine.roomSubDefine.Adventure then
      statisticsGameEvent(62001, "%%lls", "MapDownload", "%d", 25, "%lld", owid, "%s", supportlang)
      setDownloadWhere(owid, 25)
    elseif self.roomSubType == ReportDefine.roomSubDefine.Battle then
      statisticsGameEvent(62001, "%%lls", "MapDownload", "%d", 26, "%lld", owid, "%s", supportlang)
      setDownloadWhere(owid, 26)
    elseif self.roomSubType == ReportDefine.roomSubDefine.Circuit then
      statisticsGameEvent(62001, "%%lls", "MapDownload", "%d", 27, "%lld", owid, "%s", supportlang)
      setDownloadWhere(owid, 27)
    elseif self.roomSubType == ReportDefine.roomSubDefine.Create then
      statisticsGameEvent(62001, "%%lls", "MapDownload", "%d", 28, "%lld", owid, "%s", supportlang)
      setDownloadWhere(owid, 28)
    elseif self.roomSubType == ReportDefine.roomSubDefine.Decrypt then
      statisticsGameEvent(62001, "%%lls", "MapDownload", "%d", 29, "%lld", owid, "%s", supportlang)
      setDownloadWhere(owid, 29)
    elseif self.roomSubType == ReportDefine.roomSubDefine.Parkour then
      statisticsGameEvent(62001, "%%lls", "MapDownload", "%d", 30, "%lld", owid, "%s", supportlang)
      setDownloadWhere(owid, 30)
    elseif self.roomSubType == ReportDefine.roomSubDefine.Other then
      statisticsGameEvent(62001, "%%lls", "MapDownload", "%d", 31, "%lld", owid, "%s", supportlang)
      setDownloadWhere(owid, 31)
    end
  end,
  ReportMiniworkMapDownload = function(self, owid, supportlang)
    if self.miniworkType == ReportDefine.MiniWorkDefine.HomePage then
      if self.miniworkHomepageSubType == ReportDefine.MiniWorkHomepageSubDefine.Popular then
        statisticsGameEvent(62001, "%%lls", "MapDownload", "%d", 12, "%lld", owid, "%s", supportlang)
        setDownloadWhere(owid, 12)
      elseif self.miniworkHomepageSubType == ReportDefine.MiniWorkHomepageSubDefine.Recommend then
        statisticsGameEvent(62001, "%%lls", "MapDownload", "%d", 13, "%lld", owid, "%s", supportlang)
        setDownloadWhere(owid, 13)
      elseif self.miniworkHomepageSubType == ReportDefine.MiniWorkHomepageSubDefine.Selected then
        statisticsGameEvent(62001, "%%lls", "MapDownload", "%d", 14, "%lld", owid, "%s", supportlang)
        setDownloadWhere(owid, 14)
      elseif self.miniworkHomepageSubType == ReportDefine.MiniWorkHomepageSubDefine.Selectiveplay then
        statisticsGameEvent(62001, "%%lls", "MapDownload", "%d", 15, "%lld", owid, "%s", supportlang)
        setDownloadWhere(owid, 15)
      elseif self.miniworkHomepageSubType == ReportDefine.MiniWorkHomepageSubDefine.Select then
        statisticsGameEvent(62001, "%%lls", "MapDownload", "%d", 32, "%lld", owid, "%s", supportlang)
        setDownloadWhere(owid, 32)
      elseif self.miniworkHomepageSubType == ReportDefine.MiniWorkHomepageSubDefine.Creator then
        statisticsGameEvent(62001, "%%lls", "MapDownload", "%d", 33, "%lld", owid, "%s", supportlang)
        setDownloadWhere(owid, 33)
      elseif self.miniworkHomepageSubType == ReportDefine.MiniWorkHomepageSubDefine.Expect then
        statisticsGameEvent(62001, "%%lls", "MapDownload", "%d", 34, "%lld", owid, "%s", supportlang)
        setDownloadWhere(owid, 34)
      elseif self.miniworkHomepageSubType == ReportDefine.MiniWorkHomepageSubDefine.Select_Second then
        statisticsGameEvent(62001, "%%lls", "MapDownload", "%d", 35, "%lld", owid, "%s", supportlang)
        setDownloadWhere(owid, 35)
      elseif self.miniworkHomepageSubType == ReportDefine.MiniWorkHomepageSubDefine.Creator_Second then
        statisticsGameEvent(62001, "%%lls", "MapDownload", "%d", 36, "%lld", owid, "%s", supportlang)
        setDownloadWhere(owid, 36)
      elseif self.miniworkHomepageSubType == ReportDefine.MiniWorkHomepageSubDefine.Expect_Second then
        statisticsGameEvent(62001, "%%lls", "MapDownload", "%d", 37, "%lld", owid, "%s", supportlang)
        setDownloadWhere(owid, 37)
      end
    elseif self.miniworkType == ReportDefine.MiniWorkDefine.Map then
      if self.miniworkMapSubType == ReportDefine.MiniWorkMapSubDefine.Selected then
        statisticsGameEvent(62001, "%%lls", "MapDownload", "%d", 16, "%lld", owid, "%s", supportlang)
        setDownloadWhere(owid, 16)
      elseif self.miniworkMapSubType == ReportDefine.MiniWorkMapSubDefine.Recommend then
        statisticsGameEvent(62001, "%%lls", "MapDownload", "%d", 17, "%lld", owid, "%s", supportlang)
        setDownloadWhere(owid, 17)
      elseif self.miniworkMapSubType == ReportDefine.MiniWorkMapSubDefine.Gameplayer then
        statisticsGameEvent(62001, "%%lls", "MapDownload", "%d", 18, "%lld", owid, "%s", supportlang)
        setDownloadWhere(owid, 18)
      end
    elseif self.miniworkType == ReportDefine.MiniWorkDefine.Special then
      statisticsGameEvent(62001, "%%lls", "MapDownload", "%d", 19, "%lld", owid, "%s", supportlang)
      setDownloadWhere(owid, 19)
    elseif self.miniworkType == ReportDefine.MiniWorkDefine.Collection then
      statisticsGameEvent(62001, "%%lls", "MapDownload", "%d", 20, "%lld", owid, "%s", supportlang)
      setDownloadWhere(owid, 20)
    elseif self.miniworkType == ReportDefine.MiniWorkDefine.Search then
      statisticsGameEvent(62001, "%%lls", "MapDownload", "%d", 21, "%lld", owid, "%s", supportlang)
      setDownloadWhere(owid, 21)
    elseif self.miniworkType == ReportDefine.MiniWorkDefine.MyType then
      if self.miniworkMyTypeSubType == ReportDefine.MiniWorkMytypeSubDefine.Attention then
        statisticsGameEvent(62001, "%%lls", "MapDownload", "%d", 22, "%lld", owid, "%s", supportlang)
        setDownloadWhere(owid, 22)
      elseif self.miniworkMyTypeSubType == ReportDefine.MiniWorkMytypeSubDefine.MyMap then
        statisticsGameEvent(62001, "%%lls", "MapDownload", "%d", 23, "%lld", owid, "%s", supportlang)
        setDownloadWhere(owid, 23)
      elseif self.miniworkMyTypeSubType == ReportDefine.MiniWorkMytypeSubDefine.Subscribe then
        statisticsGameEvent(62001, "%%lls", "MapDownload", "%d", 24, "%lld", owid, "%s", supportlang)
        setDownloadWhere(owid, 24)
      end
    end
  end
}

function PlayerExhibitionCenterFramerCenterLinkBtnClicked()
  local url
  local env_ = get_game_env()
  if 10 <= env_ then
    url = ClientUrl:GetUrlString("HttpDeveloperCenter", "")
    if url and url ~= "" then
      if GetClientInfo():isPC() then
        url = "s4_" .. url .. "/pc/#/home"
        g_openBrowserUrlAuth(url, 1)
      else
        url = "s4_" .. url .. "/m/#/home"
        g_openBrowserUrlAuth(url, 2)
      end
    end
  else
    local is_developer = g_DeveloperInfo
    local uin = AccountManager:getUin()
    local developer_number = 0
    if is_developer == nil then
      is_developer = AccountManager:dev_developer_info(uin) == ErrorCode.OK
    end
    if is_developer then
      developer_number = 1
    end
    standReportEvent("7", "PERSONAL_INFO_TOP", "DeveloperCenter", "click", {standby1 = developer_number})
    t_exhibition:NewStandReport("PERSONAL_INFO_TOP", "AuthorCenter", "click")
    local tmpUrl = ClientUrl:GetUrlString("HttpsKFZ", "#/home")
    url = "s4_" .. tmpUrl
    url = url_addParams(url)
    url = string_trim(url)
    local platform = ""
    platform = GetClientInfo():getPlatformStr()
    url = url .. "&platform=" .. platform
    local conn = _G.container.conn
    if conn and conn.token and conn.token ~= "" then
      url = url .. "&tk=" .. conn.token
    end
    if GetClientInfo():isPC() then
      url = url .. "&" .. "openBrowser=1"
      g_openBrowserUrlAuth(url, 1)
    else
      url = url .. "&" .. "openBrowser=2"
      g_openBrowserUrlAuth(url, 2)
    end
  end
end

function HandlePlayerCenterGoShop()
  getglobal("PlayerExhibitionCenter"):Hide()
end

function HandleShopComebackPlayerCenter()
  getglobal("PlayerExhibitionCenter"):Show()
  if t_exhibition:isThreeVerOpen() then
    if curClickID then
      ExhibitionLeftTabBtnTemplate_OnClick(curClickID, curTabParas, true)
    else
      ExhibitionLeftTabBtnTemplate_OnClick(t_ExhibitionCenter.define.tabHome, nil, true)
    end
  else
    ExhibitionLeftTabBtnTemplate_OnClick(t_ExhibitionCenter.define.tabDynamic)
  end
end

function MyServer_OnClick()
  NewRoomBtn_OnClick(true)
  getglobal("WorkSpaceDetail"):Hide()
  getglobal("PlayerExhibitionCenter"):Hide()
  GetInst("WorkSpaceInterface"):CloseWorkSpace()
end

function PlayerExhibitionCenterMedalFrame_MoreMetalBt_OnClick()
  getglobal("NewPlayerCenterMedalView"):Show()
end

function NewPlayerCenterMedalView_OnShow()
  AchievementData.achieveMgr:NotifyEvent(AchievementDefine.ShowAchievementPopPanel)
end

function PlayerExhibitionCenterMedalFrameListView_tableCellAtIndex(tableview, idx)
  return PEC_AchievementNewPanel:TableCellAtIndex(tableview, idx)
end

function PlayerExhibitionCenterMedalFrameListView_numberOfCellsInTableView(tableview)
  return PEC_AchievementNewPanel:NumberOfCellsInTableView(tableview)
end

function PlayerExhibitionCenterMedalFrameListView_tableCellSizeForIndex(tableview, idx)
  return PEC_AchievementNewPanel:TableCellSizeForIndex(tableview, idx)
end

function PlayerExhibitionCenterMedalFrameListView_tableCellWillRecycle(tableview, cell)
  PEC_AchievementNewPanel:TableCellWillRecycle(tableview, cell)
end

function NewPlayerCenterMedalViewListView_tableCellAtIndex(tableview, idx)
  return PEC_AchievementNewPanel:TableCellAtIndex(tableview, idx)
end

function NewPlayerCenterMedalViewListView_numberOfCellsInTableView(tableview)
  return PEC_AchievementNewPanel:NumberOfCellsInTableView(tableview)
end

function NewPlayerCenterMedalViewListView_tableCellSizeForIndex(tableview, idx)
  return PEC_AchievementNewPanel:TableCellSizeForIndex(tableview, idx)
end

function NewPlayerCenterMedalViewListView_tableCellWillRecycle(tableview, cell)
  PEC_AchievementNewPanel:TableCellWillRecycle(tableview, cell)
end

function gPlayerCenter_GetSkinModelId()
  local skinModel
  if IsLookSelf() then
    skinModel = AccountManager:getRoleSkinModel()
  else
    skinModel = ns_playercenter.SkinID
  end
  return skinModel
end

local isPlayingSkinModelMusic = false

function gPlayerCenter_PlaySkinModelMusic(enable, skinModel)
  if not enable and not isPlayingSkinModelMusic then
    return
  end
  isPlayingSkinModelMusic = enable
  if not enable then
    GetMusicManager():PlayStoreSound2D("")
    return
  end
  if not skinModel or skinModel < 0 then
    skinModel = gPlayerCenter_GetSkinModelId()
  end
  if 0 < skinModel then
    local _skinDef = RoleSkinCsv:get(skinModel)
    if _skinDef and _skinDef.Sound then
      GetMusicManager():PlayStoreSound2D("sounds/skin/" .. _skinDef.Sound .. ".ogg")
    end
  end
end
