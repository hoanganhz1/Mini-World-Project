ns_playercenter = {
  func = {},
  head_max = 32,
  head_select = {},
  net_ok = false,
  server_ret_pool = {},
  server_ret = {},
  self_data_dirty = false,
  uin = 0,
  op_uin = 0,
  NickName = "",
  SkinId = 0,
  Model = 2,
  friend_count = 0,
  attention_count = 0,
  posting_num = 0,
  head_frame_read_cache = 0,
  head_frame_id = 1,
  head_frame_id_select = 1,
  head_frames = {},
  head_frames_temp = {},
  gender = 0,
  gender_select = 0,
  headIndexFile = "",
  head_url = "",
  head_checked = 0,
  photoFileList = {},
  head_select_type = 1,
  upload_photo_index = 0,
  add_photo_index = 0,
  head_unlock = 0,
  photo_unlock = 3,
  expert = {}
}
local PlayerCenter_MNGFFrameState = false
local PlayerCentr_Maps_MaxNum = 60
local CollectMaps_Max = 120
local ConnoisseurMaps_Max = 100
local Connoisseur_CurLabel = 1
local Connoisseur_CurOrder = 1
local PalyerCenter_ArchiveType = 1

function PlayerCenterFrame_SetFilter(label, order)
  if Connoisseur_CurLabel ~= label or Connoisseur_CurOrder ~= order then
    Connoisseur_CurLabel = label
    Connoisseur_CurOrder = order
    UpdateCenterFilterUI()
    CenterConnoisseurArchiveLayout(false)
    getglobal("CenterConnoisseurArchiveBox"):resetOffsetPos()
    mapservice.searchExpertMapPullingIndex = 1
    mapservice.searchExpertMaps = {}
    SetCurExpertLabelOwids(label)
    ReqSearchExpertMapDetail(ns_playercenter.op_uin)
  end
end

function UpdateCenterFilterUI()
  local t_OrdelId = {3852}
  getglobal("PlayerCenterFrameSubPage4FilterType"):SetText(GetS(t_LabelId[Connoisseur_CurLabel]))
  getglobal("PlayerCenterFrameSubPage4FilterRank"):SetText(GetS(t_OrdelId[Connoisseur_CurOrder]))
end

function IsLookSelf()
  return ns_playercenter.uin == ns_playercenter.op_uin
end

function ns_playercenter:CheckProfileBlackStat(uin)
  uin = uin or self.uin
  if not uin then
    return true
  end
  local profile = self.server_ret_pool and self.server_ret_pool[uin] and self.server_ret_pool[uin].profile
  print("CheckProfileBlackStat(): profile = ", profile)
  profile = profile or self.func.WWW_get_player_profile and self.func.WWW_get_player_profile(uin)
  local black_stat = profile and profile.black_stat
  return black_stat and (black_stat == 1 or black_stat == 2)
end

function PlayerCenterFrame_setTarget(op_uin_)
  if op_uin_ and op_uin_ < 1000 then
    Log("op_uin_ error.")
    return
  end
  ns_playercenter.uin = AccountManager:getUin()
  if 1000 <= ns_playercenter.uin then
    ns_playercenter.op_uin = op_uin_ or ns_playercenter.uin
    if IsLookSelf() then
      resetAllHead()
      if #ns_playercenter.headIndexFile <= 0 then
        ns_playercenter.headIndexFile = "ui/roleicons/" .. GetHeadIconIndex() .. ".png"
      end
    elseif ns_playercenter.black_stat == 1 or ns_playercenter.black_stat == 2 then
      ns_playercenter.headIndexFile = "ui/snap_jubao.png"
    end
  else
    Log("call PlayerCenterFrame_setTarget, op_uin error.")
  end
end

function getShowModel()
  if IsLookSelf() then
    return GetPlayer2Model()
  else
    local mode_ = ns_playercenter.Model
    local skin_ = ns_playercenter.SkinID
    if mode_ and skin_ then
      Log("mode=" .. mode_ .. ", skin=" .. skin_)
      return GetPlayer2ModelByNum(mode_, skin_)
    else
      return GetPlayer2Model()
    end
  end
end

function PlayerCenterFrame_OnHide()
  if IsMapDetailInfoShown() then
    HideMapDetailInfo()
  end
  DetachPlayerCenterUIModel()
  local MNGFFrame = getglobal("ArchiveInfoFrameEx")
  local FriendFrame = getglobal("FriendFrame")
  if MNGFFrame:IsShown() and PlayerCenter_MNGFFrameState then
    PlayerCenter_MNGFFrameState = false
    Log("(LLTODO:)Sliding Frame DisEnable: ArchiveInfoFrameEx")
    getglobal("MiniWorksMapCommentBox"):setDealMsg(true)
    SetMiniWorksBoxsDealMsg(true)
    ReLoadMiniWorksMapDetail()
  else
    if FriendFrame:IsShown() and PlayerCenter_MNGFFrameState then
      PlayerCenter_MNGFFrameState = false
      Log("(LLTODO:)Sliding Frame DisEnable: FriendFrame")
      getglobal(FriendMgr:GetListViewName(FriendMgr.DlgType_MyFriends)):setDealMsg(true)
      getglobal(FriendMgr:GetListViewName(FriendMgr.DlgType_NearbyFriends)):setDealMsg(true)
      getglobal(FriendMgr:GetListViewName(FriendMgr.DlgType_FollowingPlayers)):setDealMsg(true)
      getglobal("ChatMessages"):setDealMsg(true)
    else
    end
  end
end

function DetachPlayerCenterUIModel()
  local player = getglobal("PlayerCenterFrameModelView"):getActorBody()
  player = tolua.cast(player, "ActorBody")
  if player then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      getglobal("PlayerCenterFrameModelView"):detachActorBody(player)
    else
      player:detachUIModelView(getglobal("PlayerCenterFrameModelView"))
    end
    local seatID = AccountManager:avatar_seat_current()
    if not (seatID and 0 < seatID) or seatID <= 20 then
    end
  end
end

function PlayerCenterFrame_OnShow()
  if IsMapDetailInfoShown() then
    HideMapDetailInfo()
  end
  if getglobal("ArchiveInfoFrameEx"):IsShown() then
    getglobal("ArchiveInfoFrameEx"):SetFrameLevel(3000)
    MiniWorksTopicDetailSetLevel()
  end
  getglobal("PlayerCenterFrameRightBtn4"):Hide()
  getglobal("PlayerCenterFrameSubPage1ConnoisseurBtn"):Hide()
  getglobal("PlayerCenterFrameSubPage1ConnoisseurBtnEffect"):Hide()
  if not g_heads_frame_config then
    g_heads_frame_config = {}
    g_heads_frame_config_map = loadwwwcache("res.HeadFrameDef")
    g_heads_frame_config_map[1] = {
      FrameID = 1,
      ItemID = 1,
      StringID = 5300,
      Group = 1
    }
    for k, v in pairs(g_heads_frame_config_map) do
      if v.ItemID == v.FrameID then
        table.insert(g_heads_frame_config, v)
      end
    end
    
    local function comps_(a, b)
      return a.FrameID < b.FrameID
    end
    
    table.sort(g_heads_frame_config, comps_)
  end
  getglobal("PlayerCenterFrameSubPage1AddQQFriendBtn"):Hide()
  if IsLookSelf() then
    getglobal("PlayerCenterFrameSubPage1EditBtn"):Show()
    getglobal("PlayerCenterFrameSubPage1AddFriendBtn"):Hide()
    getglobal("PlayerCenterFrameSubPage1FollowBtn"):Hide()
    getglobal("PlayerCenterFrameSubPage1ReportBtn"):Hide()
  else
    getglobal("PlayerCenterFrameSubPage1EditBtn"):Hide()
    if CanAddUinAsFriend(ns_playercenter.op_uin) then
      getglobal("PlayerCenterFrameSubPage1AddFriendBtn"):Show()
    else
      getglobal("PlayerCenterFrameSubPage1AddFriendBtn"):Hide()
    end
    if CanFollowPlayer(ns_playercenter.op_uin) then
      getglobal("PlayerCenterFrameSubPage1FollowBtn"):Show()
    else
      getglobal("PlayerCenterFrameSubPage1FollowBtn"):Hide()
    end
    getglobal("PlayerCenterFrameSubPage1ReportBtn"):Show()
    getglobal("PlayerCenterFrameSubPage1AddQQFriendBtn"):SetClientString("")
    threadpool:work(function()
      if CanShowAddQQFriendBtn() then
        getglobal("PlayerCenterFrameSubPage1AddQQFriendBtn"):Show()
      end
    end)
  end
  if ns_playercenter.uin < 1000 then
    getglobal("PlayerCenterFrameSubPage0"):Show()
    getglobal("PlayerCenterFrameRightBtn1"):Disable()
    getglobal("PlayerCenterFrameRightBtn2"):Disable()
    return
  end
  if ns_playercenter.net_ok then
    Log("net_ok=true")
    checkPage1_3Photo()
  else
    Log("net_ok=false")
    getglobal("PlayerCenterFrameSubPage0"):Show()
    getglobal("PlayerCenterFrameRightBtn1"):Disable()
    getglobal("PlayerCenterFrameRightBtn2"):Disable()
  end
  if IsLookSelf() then
    ns_playercenter.func.WWW_get_player_profile(ns_playercenter.op_uin)
  end
  mapservice.searchedMaps = {}
  mapservice.searchCollectMaps = {}
  mapservice.searchCollectMapAllOwids = {}
  getglobal("CenterCollectArchiveBox"):resetOffsetPos()
  Connoisseur_CurLabel = 1
  Connoisseur_CurOrder = 1
  mapservice.searchExpertMaps = {}
  mapservice.searchExpertAllMaps = {}
  mapservice.searchExpertAllOwInfo = {}
  mapservice.curExpertLabelOwids = {}
  getglobal("CenterConnoisseurArchiveBox"):resetOffsetPos()
  if IsProtectMode() then
    getglobal("PlayerCenterFrameRightBtn2Normal"):SetGray(true)
    getglobal("PlayerCenterFrameRightBtn2Checked"):SetGray(true)
  else
    getglobal("PlayerCenterFrameRightBtn2Normal"):SetGray(false)
    getglobal("PlayerCenterFrameRightBtn2Checked"):SetGray(false)
  end
end

function CanShowAddQQFriendBtn()
  local apiId = GetClientInfo():GetAppId()
  if not IsShouQChannel(apiId) then
    return false
  end
  if AccountManager.other_baseinfo == nil then
    return false
  end
  local ret, mlookBaseInfo = AccountManager:other_baseinfo(ns_playercenter.op_uin)
  if ret ~= ErrorCode.OK or not IsShouQChannel(apiId) then
    return false
  end
  local openId = ""
  if mlookBaseInfo.extra.openid then
    openId = mlookBaseInfo.extra.openid
  end
  getglobal("PlayerCenterFrameSubPage1AddQQFriendBtn"):SetClientString(openId)
  return true
end

local SelfInfoUpdateBtnTime = 10

function PlayerCenterFrame_OnLoad()
  SelfInfoUpdateBtnTime = 10
end

function PlayerCenterFrame_OnUpdate()
  if SelfInfoUpdateBtnTime < 10 then
    SelfInfoUpdateBtnTime = SelfInfoUpdateBtnTime + arg1
    local changes = {}
    if getglobal("SelfInfoArchiveBox"):IsShown() then
      for i = 1, #mapservice.searchedMaps do
        local m = mapservice.searchedMaps[i]
        table.insert(changes, {
          "SelfInfoArchive" .. i,
          m
        })
      end
    end
    for i = 1, #changes do
      local archui = getglobal(changes[i][1])
      local map = changes[i][2]
      UpdateSingleArchiveDownloadState(archui, map)
    end
  end
end

function PlayerCenterReqSelfInfo()
  ReqSearchMapsByUin(ns_playercenter.op_uin)
end

local SelfInfoArchiveBtnWidth = 121
local SelfInfoArchiveBtnOffset = 15

function PlayerCenterReqSelfInfo_OnResults()
  if getglobal("PlayerCenterFrame"):IsShown() then
    if #mapservice.searchedMaps == 0 then
      getglobal("PlayerCenterFrameSubPage0Txt"):SetText(GetS(6026))
      getglobal("PlayerCenterFrameSubPage0"):Show()
      SelfInfoArchiveLayout(false)
    else
      getglobal("PlayerCenterFrameSubPage0"):Hide()
      SelfInfoArchiveLayout(true)
      UpdateSelfInfoArchive()
    end
  end
end

function UpdateSelfInfoArchive()
  for i = 1, PlayerCentr_Maps_MaxNum do
    local archui = getglobal("SelfInfoArchive" .. i)
    local archuiName = archui:GetName()
    if i <= #mapservice.searchedMaps then
      local map = mapservice.searchedMaps[i]
      archui:Show()
      UpdateSelfInfoArchiveUI(archui, map)
    else
      archui:Hide()
      UpdateSingleArchive(archui, nil)
    end
  end
  local plane = getglobal("SelfInfoArchiveBoxPlane")
  local totalHeight = math.ceil(#mapservice.searchedMaps) * (SelfInfoArchiveBtnWidth + SelfInfoArchiveBtnOffset)
  if totalHeight < getglobal("SelfInfoArchiveBox"):GetRealHeight() then
    totalHeight = getglobal("SelfInfoArchiveBox"):GetRealHeight()
  end
  plane:SetSize(1248, totalHeight)
end

function onResetLanguage_Callback(ret_)
  print("hanwo>>[onResetLanguage_Callback]", ret_)
  if ret_ and ret_.ret then
    if ret_.ret == 0 then
    else
    end
  else
    Log("ERROR: ret=nil")
  end
end

function lang_show_as_K()
  local lang_ = get_game_lang()
  return lang_ ~= gb_enumLang.LANGUAGE_ZHTW and lang_ ~= gb_enumLang.LANGUAGE_JPN
end

function UpdateSelfInfoArchiveUI(archui, map)
  local options = {hideRankTag = false}
  local archname = archui:GetName()
  if map then
    local mapname = map.name or ""
    getglobal(archname .. "Name"):SetText(mapname)
    GetMapThumbnail(map, archname .. "Pic")
    local author_name = map.author_name or ""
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
      getglobal(archname .. "TagBkg"):SetTexUV("mngfg_rqdb")
      getglobal(archname .. "TagName"):Show()
      getglobal(archname .. "TagName"):SetText(GetS(3842))
      getglobal(archname .. "TagName"):SetTextColor(6, 121, 146)
    elseif display_rank == 2 then
      getglobal(archname .. "TagBkg"):Show()
      getglobal(archname .. "TagBkg"):SetTexUV("grzx_jiaobiao")
      getglobal(archname .. "TagName"):Show()
      getglobal(archname .. "TagName"):SetText(GetS(3843))
      getglobal(archname .. "TagName"):SetTextColor(123, 82, 3)
    elseif display_rank == 3 then
      getglobal(archname .. "TagBkg"):Hide()
      getglobal(archname .. "TagName"):Hide()
    end
    SetArchiveGradeUI(getglobal(archname .. "Grade"), map.star or 3)
    UpdateSingleArchiveDownloadState(archui, map)
  else
    getglobal(archname .. "Pic"):SetTexture("")
  end
end

function SelfInfoArchive_OnClick()
  local archindex = this:GetClientID()
  Log("SelfInfoArchive_OnClick")
  if string.find(this:GetName(), "CenterCollectArchive") then
    map = mapservice.searchCollectMaps[archindex]
  else
    map = mapservice.searchedMaps[archindex]
  end
  if map then
    ShowMapDetail(map, {fromUiLabel = CurLabel, fromUiPart = nil})
  end
end

function SelfInfoArchiveTemplateFuncBtn_OnClick()
  local archui = this:GetParentFrame()
  if archui then
    local archindex = archui:GetClientID()
    local map
    if string.find(archui:GetName(), "SelfInfoArchive") then
      map = mapservice.searchedMaps[archindex]
    elseif string.find(archui:GetName(), "CenterCollectArchive") then
      map = mapservice.searchCollectMaps[archindex]
    end
    if map then
      if HandleGmMapCommands(map) then
        return
      end
      local funcBtnUi = getglobal(archui:GetName() .. "FuncBtn")
      InfoMapFuncBtn_OnClick(funcBtnUi, map, {fromUiLabel = CurLabel, fromUiPart = nil})
    end
  end
end

function InfoMapFuncBtn_OnClick(funcBtnUi, map, options)
  Log("MapFuncBtn_OnClick btn=" .. funcBtnUi:GetName())
  options = options or {}
  if funcBtnUi and map then
    if getglobal(funcBtnUi:GetName() .. "Name1"):IsShown() then
      SelfInfoUpdateBtnTime = 0
      if getglobal("MiniWorksFrame"):IsShown() then
        options.statisticsDownload = true
        DownloadMap(map, options)
      else
        DownloadMap(map, options)
      end
    elseif getglobal(funcBtnUi:GetName() .. "Name2"):IsShown() then
      if EnterDownloadedMap(map) then
        UIFrameMgr:hideAllFrame()
        ShowLoadingFrame()
      end
    elseif getglobal(funcBtnUi:GetName() .. "Name3"):IsShown() then
      StopDownloadMap(map)
    end
  end
end

function SelfInfoArchiveLayout(bIsShow)
  for i = 1, PlayerCentr_Maps_MaxNum do
    local archive = getglobal("SelfInfoArchive" .. i)
    if bIsShow then
      archive:SetPoint("top", "SelfInfoArchiveBoxPlane", "top", 4, (i - 1) * (SelfInfoArchiveBtnWidth + SelfInfoArchiveBtnOffset))
    else
      archive:Hide()
    end
  end
end

function SelfInfoLoadArchive()
  PlayerCenterReqSelfInfo()
end

function SelfInfoArchiveBox_OnShow()
  if next(mapservice.searchedMaps) == nil then
    SelfInfoArchiveLayout(false)
    SelfInfoLoadArchive()
  end
end

function UpdateCenterCollectArchive()
  if next(mapservice.searchCollectMapAllOwids) == nil then
    getglobal("PlayerCenterFrameSubPage0Txt"):SetText(GetS(1264))
    getglobal("PlayerCenterFrameSubPage0"):Show()
    return
  else
    getglobal("PlayerCenterFrameSubPage0"):Hide()
  end
  for i = 1, CollectMaps_Max do
    local archui = getglobal("CenterCollectArchive" .. i)
    local archuiName = archui:GetName()
    if i <= #mapservice.searchCollectMaps then
      local map = mapservice.searchCollectMaps[i]
      archui:Show()
      UpdateSelfInfoArchiveUI(archui, map)
    else
      archui:Hide()
    end
  end
  local plane = getglobal("CenterCollectArchiveBoxPlane")
  local totalHeight = math.ceil(#mapservice.searchCollectMaps) * (SelfInfoArchiveBtnWidth + SelfInfoArchiveBtnOffset)
  if mapservice.searchCollectMapPullingIndex > #mapservice.searchCollectMapAllOwids then
    getglobal("CenterCollectArchiveBoxMoreBtn"):Hide()
  else
    getglobal("CenterCollectArchiveBoxMoreBtn"):Show()
    totalHeight = totalHeight + 40
  end
  if totalHeight < getglobal("CenterCollectArchiveBox"):GetRealHeight() then
    totalHeight = getglobal("CenterCollectArchiveBox"):GetRealHeight()
  end
  plane:SetSize(1248, totalHeight)
end

function CenterCollectArchiveLayout(bIsShow)
  for i = 1, CollectMaps_Max do
    local archive = getglobal("CenterCollectArchive" .. i)
    if bIsShow then
      archive:SetPoint("top", "CenterCollectArchiveBoxPlane", "top", 4, (i - 1) * (SelfInfoArchiveBtnWidth + SelfInfoArchiveBtnOffset))
    else
      archive:Hide()
    end
  end
end

function CenterCollectLoadArchive()
  if next(mapservice.searchCollectMaps) == nil then
    ReqSearchCollectMaps(ns_playercenter.op_uin)
  else
    UpdateCenterCollectArchive()
  end
end

function CenterCollectArchiveBox_OnMoveFinished()
  if mapservice.searchCollectMapPullingIndex <= #mapservice.searchCollectMapAllOwids then
    ReqSearchCollectMapDetail()
  end
end

function CenterCollectArchiveBox_OnShow()
  if next(mapservice.searchCollectMaps) == nil then
    CenterCollectArchiveLayout(false)
    CenterCollectLoadArchive()
  end
end

function SubPage3SwitchBtn_OnClick(page)
  getglobal("PlayerCenterFrameSubPage0"):Hide()
  local t_page = {
    "SelfInfoArchiveBox",
    "CenterCollectArchiveBox"
  }
  for i = 1, 2 do
    local switchBtnBkg = getglobal("PlayerCenterFrameSubPage3SwitchBtn" .. i .. "Bkg")
    if page == i then
      switchBtnBkg:SetTexUV("mngfg_btn02")
      getglobal(t_page[i]):Show()
      PalyerCenter_ArchiveType = page
    else
      switchBtnBkg:SetTexUV("mngfg_btn03")
      getglobal(t_page[i]):Hide()
    end
  end
end

function PlayerCenterFrameSubPage3_OnLoad()
  CenterCollectArchiveLayout(true)
end

function PlayerCenterFrameSubPage3_OnShow()
  local MNGFFrame = getglobal("ArchiveInfoFrameEx")
  local FriendFrame = getglobal("FriendFrame")
  if MNGFFrame then
    if MNGFFrame:IsShown() then
      PlayerCenter_MNGFFrameState = true
      Log("(LLTODO:)Sliding Frame DisEnable: ArchiveInfoFrameEx")
      getglobal("MiniWorksMapCommentBox"):setDealMsg(false)
      SetMiniWorksBoxsDealMsg(false)
    elseif FriendFrame:IsShown() then
      PlayerCenter_MNGFFrameState = true
      Log("(LLTODO:)Sliding Frame DisEnable: FriendFrame")
      getglobal(FriendMgr:GetListViewName(FriendMgr.DlgType_MyFriends)):setDealMsg(false)
      getglobal(FriendMgr:GetListViewName(FriendMgr.DlgType_NearbyFriends)):setDealMsg(false)
      getglobal(FriendMgr:GetListViewName(FriendMgr.DlgType_FollowingPlayers)):setDealMsg(false)
    else
      PlayerCenter_MNGFFrameState = false
    end
  end
  SubPage3SwitchBtn_OnClick(1)
end

function PlayerCenterFrameSubPage3_OnHide()
end

function CenterConnoisseurArchiveLayout(bIsShow)
  local row = math.ceil(ConnoisseurMaps_Max / 3)
  for i = 1, row do
    for j = 1, 3 do
      local index = j + (i - 1) * 3
      if HasUIFrame("CenterConnoisseurArchive" .. index) then
        local archive = getglobal("CenterConnoisseurArchive" .. index)
        if bIsShow then
          archive:SetPoint("topleft", "CenterConnoisseurArchiveBoxPlane", "topleft", 20 + (j - 1) * 262, (i - 1) * 295)
          archive:SetHeight(280)
          getglobal(archive:GetName() .. "ConnoisseurInfo"):Hide()
        else
          archive:Hide()
        end
      end
    end
  end
end

function PlayerCenterFrameSubPage4Filter_OnClick()
  ShowArchiveFilterFrame(Connoisseur_CurLabel, Connoisseur_CurOrder, {
    GetS(3852)
  }, 0)
end

function PlayerCenterFrameSubPage4Refresh_OnClick()
end

function PlayerCenterFrameSubPage4_OnLoad()
  CenterConnoisseurArchiveLayout(true)
end

function PlayerCenterFrameSubPage4_OnShow()
  local MNGFFrame = getglobal("ArchiveInfoFrameEx")
  local FriendFrame = getglobal("FriendFrame")
  if MNGFFrame then
    if MNGFFrame:IsShown() then
      PlayerCenter_MNGFFrameState = true
      Log("(LLTODO:)Sliding Frame DisEnable: ArchiveInfoFrameEx")
      getglobal("MiniWorksMapCommentBox"):setDealMsg(false)
      SetMiniWorksBoxsDealMsg(false)
    elseif FriendFrame:IsShown() then
      PlayerCenter_MNGFFrameState = true
      Log("(LLTODO:)Sliding Frame DisEnable: FriendFrame")
      getglobal(FriendMgr:GetListViewName(FriendMgr.DlgType_MyFriends)):setDealMsg(false)
      getglobal("PhonePlayers"):setDealMsg(false)
      getglobal(FriendMgr:GetListViewName(FriendMgr.DlgType_NearbyFriends)):setDealMsg(false)
      getglobal(FriendMgr:GetListViewName(FriendMgr.DlgType_FollowingPlayers)):setDealMsg(false)
      getglobal("ChatMessages"):setDealMsg(false)
    else
      PlayerCenter_MNGFFrameState = false
    end
  end
  UpdateCenterFilterUI()
  if next(mapservice.searchExpertAllOwInfo) == nil then
    CenterConnoisseurArchiveLayout(false)
    CenterConnoisseurLoadArchive()
  else
  end
end

function CenterConnoisseurLoadArchive()
  if next(mapservice.searchExpertAllOwInfo) == nil then
    ReqSearchExpertMaps(ns_playercenter.op_uin, Connoisseur_CurLabel)
  else
    UpdateCenterConnoisseurArchive()
  end
end

function CenterConnoisseurArchiveBoxMoreBtn_OnClick()
  ReqSearchExpertMapDetail(ns_playercenter.op_uin)
end

function UpdateCenterConnoisseurArchive()
  for i = 1, ConnoisseurMaps_Max do
    local archui = getglobal("CenterConnoisseurArchive" .. i)
    local archuiName = archui:GetName()
    if i <= #mapservice.searchExpertMaps then
      local map = mapservice.searchExpertMaps[i]
      archui:Show()
      UpdateSingleConnoisseurArchive(archui, map, false)
    else
      archui:Hide()
      UpdateSingleConnoisseurArchive(archui, nil)
    end
  end
  local plane = getglobal("CenterConnoisseurArchiveBoxPlane")
  local totalHeight = math.ceil(#mapservice.searchExpertMaps / 3) * 295
  if mapservice.searchExpertMapPullingIndex > #mapservice.curExpertLabelOwids then
    getglobal("CenterConnoisseurArchiveBoxMoreBtn"):Hide()
  else
    getglobal("CenterConnoisseurArchiveBoxMoreBtn"):Show()
    totalHeight = totalHeight + 40
  end
  if totalHeight < getglobal("CenterConnoisseurArchiveBox"):GetRealHeight() then
    totalHeight = getglobal("CenterConnoisseurArchiveBox"):GetRealHeight()
  end
  plane:SetSize(1248, totalHeight)
end

function PlayerCenterRotateView_OnMouseDown()
  InitModelViewAngle = getglobal("PlayerCenterFrameModelView"):getRotateAngle()
end

function PlayerCentertateView_OnMouseMove()
  local posX = getglobal("PlayerCenterFrameModelView"):getActorPosX()
  local posY = getglobal("PlayerCenterFrameModelView"):getActorPosY()
  if arg1 > posX - 170 and arg1 < posX + 170 and arg2 > posY - 410 and arg2 < posY + 30 then
    local angle = (arg1 - arg3) * 1
    if 360 < angle then
      angle = angle - 360
    end
    if angle < -360 then
      angle = angle + 360
    end
    angle = angle + InitModelViewAngle
    getglobal("PlayerCenterFrameModelView"):setRotateAngle(angle)
  end
end

function PlayerCenterFrameViewJumpStore_OnClick()
  getglobal("PlayerCenterFrame"):Hide()
  local shoptabDta = GetInst("ShopDataManager"):getTabData()
  ShopJumpTabView(shoptabDta.skinLib)
end

function PlayCenterFrameBackBtn_OnClick()
  getglobal("PlayerCenterFrame"):Hide()
  if IsLobbyShown() then
    SetLobbyFrameModelView()
  end
end

function PlayerCenterFrameConnoisseurBtn_OnClick()
  if IsLookSelf() then
    getglobal("ConnoisseurInfoFrame"):Show()
    if not getkv("connoisseur_guide") then
      setkv("connoisseur_guide", true)
      getglobal("PlayerCenterFrameSubPage1ConnoisseurBtnEffect"):Hide()
    end
  else
    getglobal("ConnoisseurHelpFrame"):Show()
  end
end

function PlayerCenterFrameAuthIcon_OnClick()
  if AccountManager.idcard_info then
    local idCardInfo = AccountManager:idcard_info()
    local state = AccountManager:realname_state()
    if state ~= 1 then
      local adsType = RealNameFunc and RealNameFunc.isShowIdentityNameAuth and RealNameFunc:isShowIdentityNameAuth(8)
      if adsType then
        ShowIdentityNameAuthFrame(nil, nil, nil, nil, nil, adsType, true)
      else
        ShowIdentityNameAuthFrame()
      end
    elseif idCardInfo.age < 18 then
      MessageBox(4, GetS(5995))
    else
      MessageBox(4, GetS(5994))
    end
  end
end

function PlayerCenterFrameCopyUin_OnClick()
  local txt_ = "" .. getShortUin(ns_playercenter.op_uin)
  GetClientInfo():clickCopy(txt_)
  ShowGameTipsWithoutFilter(txt_ .. " " .. GetS(739), 3)
  statisticsGameEvent(701, "%s", "OnClick", "%lls", "PlayerCenterCopyUinBtn")
end

function PlayerCenterFrameHelpBtn_OnClick()
  getglobal("PlayerCenterFrameHelpFrame"):Show()
end

function PlayerCenterFrameHelpFrame_OnLoad()
  getglobal("PlayerCenterFrameHelpBoxContent"):SetText(GetS(3464), 140, 103, 84)
end

function PlayerCenterFrameHelpFrame_OnShow()
  local lines = getglobal("PlayerCenterFrameHelpBoxContent"):GetTextLines()
  if lines <= 14 then
    getglobal("PlayerCenterFrameHelpBoxPlane"):SetSize(890, 370)
    getglobal("PlayerCenterFrameHelpBoxContent"):SetSize(890, 370)
  else
    getglobal("PlayerCenterFrameHelpBoxPlane"):SetSize(890, 370 + (lines - 14) * 30)
    getglobal("PlayerCenterFrameHelpBoxContent"):SetSize(890, 370 + (lines - 14) * 30)
  end
end

function PlayerCenterFrameHelpClose_OnClick()
  getglobal("PlayerCenterFrameHelpFrame"):Hide()
end

function PlayCenterFrameRightBtn_OnClick(num_)
  Log("call PlayCenterFrameRightBtn_OnClick=" .. num_)
  if num_ == 1 then
    statisticsGameEvent(701, "%s", "OnClick", "%lls", "PlayerCenterDataBtn")
  elseif num_ == 2 then
    if IsProtectMode() then
      ShowGameTips(GetS(20211), 3)
      getglobal("PlayerCenterFrameRightBtn2"):SetChecked(true)
      return
    end
    statisticsGameEvent(701, "%s", "OnClick", "%lls", "PlayerCenterAlbumBtn")
  elseif num_ == 3 then
  end
  if not ns_playercenter.net_ok then
    ns_playercenter.func.net_not_ready()
    return
  end
  for i = 1, 4 do
    if num_ == i then
      getglobal("PlayerCenterFrameSubPage" .. i):Show()
      getglobal("PlayerCenterFrameRightBtn" .. i):Disable()
      getglobal("PlayerCenterFrameRightBtn" .. i .. "Txt"):SetTextColor(108, 75, 59)
    else
      getglobal("PlayerCenterFrameSubPage" .. i):Hide()
      getglobal("PlayerCenterFrameRightBtn" .. i):Enable()
      getglobal("PlayerCenterFrameRightBtn" .. i .. "Txt"):SetTextColor(179, 147, 105)
      getglobal("PlayerCenterFrameRightBtn" .. i):DisChecked()
      getglobal("PlayerCenterFrameSubPage0"):Hide()
    end
  end
end

function checkPage1_3Photo()
  Log("call checkPage1_3Photo, index=" .. ns_playercenter.upload_photo_index)
  if ns_playercenter.photoFileList[1] or ns_playercenter.photoFileList[2] or ns_playercenter.photoFileList[3] then
    getglobal("PlayerCenterFrameSubPage1CreatePhotoBtn"):Hide()
    getglobal("PlayerCenterFrameSubPage1Photo0un"):Hide()
    getglobal("PlayerCenterFrameSubPage1Photo0txt"):Hide()
    for i = 1, 3 do
      getglobal("PlayerCenterFrameSubPage1Photo" .. i):Show()
      getglobal("PlayerCenterFrameSubPage1Photo" .. i .. "bkg"):Show()
      if ns_playercenter.photoFileList[i] then
        getglobal("PlayerCenterFrameSubPage1Photo" .. i):Show()
        getglobal("PlayerCenterFrameSubPage1Photo" .. i):SetTexUV(0, 0, 0, 0)
        local tmp_file_ = "PlayerCenterFrameSubPage1Photo" .. i
        
        local function no_stretch()
          showPicNoStretch(tmp_file_)
        end
        
        ns_http.func.downloadPng(ns_playercenter.photoFileList[i].url, ns_playercenter.photoFileList[i].filename .. "_", nil, "PlayerCenterFrameSubPage1Photo" .. i, no_stretch)
        getglobal("PlayerCenterFrameSubPage1Photo" .. i .. "un"):Hide()
        private_PlayerCenter_set_checked_pic("PlayerCenterFrameSubPage1PendingPic" .. i, "PlayerCenterFrameSubPage1PendingTxt" .. i, ns_playercenter.photoFileList[i].checked, "PlayerCenterFrameSubPage1Photo" .. i)
      else
        getglobal("PlayerCenterFrameSubPage1Photo" .. i .. "un"):Show()
        getglobal("PlayerCenterFrameSubPage1Photo" .. i):Hide()
        private_PlayerCenter_set_checked_pic("PlayerCenterFrameSubPage1PendingPic" .. i, "PlayerCenterFrameSubPage1PendingTxt" .. i, 1)
      end
    end
  else
    Log("Hide map")
    if IsLookSelf() then
      getglobal("PlayerCenterFrameSubPage1CreatePhotoBtn"):Show()
      getglobal("PlayerCenterFrameSubPage1Photo0un"):Show()
      getglobal("PlayerCenterFrameSubPage1Photo0txt"):Show()
      for i = 1, 3 do
        getglobal("PlayerCenterFrameSubPage1Photo" .. i):Hide()
        getglobal("PlayerCenterFrameSubPage1Photo" .. i .. "un"):Hide()
        getglobal("PlayerCenterFrameSubPage1Photo" .. i .. "bkg"):Hide()
        private_PlayerCenter_set_checked_pic("PlayerCenterFrameSubPage1PendingPic" .. i, "PlayerCenterFrameSubPage1PendingTxt" .. i, 1)
      end
    else
      getglobal("PlayerCenterFrameSubPage1CreatePhotoBtn"):Hide()
      getglobal("PlayerCenterFrameSubPage1Photo0un"):Hide()
      getglobal("PlayerCenterFrameSubPage1Photo0txt"):Hide()
      for i = 1, 3 do
        getglobal("PlayerCenterFrameSubPage1Photo" .. i):Hide()
        getglobal("PlayerCenterFrameSubPage1Photo" .. i .. "un"):Show()
        getglobal("PlayerCenterFrameSubPage1Photo" .. i .. "bkg"):Show()
        private_PlayerCenter_set_checked_pic("PlayerCenterFrameSubPage1PendingPic" .. i, "PlayerCenterFrameSubPage1PendingTxt" .. i, 1)
      end
    end
  end
end

function showPicNoStretch(obj_name)
  local obj_ = getglobal(obj_name)
  if not obj_ then
    return
  end
  local w1_, h1_ = obj_:getRelWidth(), obj_:getRelHeight()
  local w2_, h2_ = obj_:GetWidth(), obj_:GetHeight()
  if 0 < w1_ and 0 < w2_ and 0 < h1_ and 0 < h2_ then
    local r1 = w1_ / h1_
    local r2 = w2_ / h2_
    local u_, v_ = w1_, h1_
    if r1 > r2 then
      u_ = h1_ * (w2_ / h2_)
      local u_begin = (w1_ - u_) * 0.5
      obj_:SetTexUV(u_begin, 0, u_, v_)
    else
      v_ = w1_ * (h2_ / w2_)
      local v_begin = (h1_ - v_) * 0.5
      obj_:SetTexUV(0, v_begin, u_, v_)
    end
  end
end

function PlayerCenterFrameSubPage1_OnShow()
  Log("call PlayerCenterFrameSubPage1_OnShow")
  if ns_playercenter.net_ok then
  else
    getglobal("PlayerCenterFrameSubPage1CreatePhotoBtn"):Hide()
    getglobal("PlayerCenterFrameSubPage1Photo0un"):Hide()
    getglobal("PlayerCenterFrameSubPage1Photo0txt"):Hide()
    for i = 1, 3 do
      getglobal("PlayerCenterFrameSubPage1Photo" .. i):Hide()
      getglobal("PlayerCenterFrameSubPage1Photo" .. i .. "un"):Hide()
    end
  end
  for i = 1, 3 do
    showPicNoStretch("PlayerCenterFrameSubPage1Photo" .. i)
  end
end

function resetConnoisseurIcon()
  local scale = UIFrameMgr:GetScreenScaleY()
  local offsetX = getglobal("PlayerCenterFrameSubPage1Txt1"):GetTextExtentWidth(ns_playercenter.NickName) / scale + 41
  local stat = ns_playercenter.expert and ns_playercenter.expert.stat or 0
  local level = ns_playercenter.expert and ns_playercenter.expert.level or 0
  if stat == 2 and (IsLookSelf() or if_show_experter_push_map()) then
    getglobal("PlayerCenterFrameRightBtn4"):Show()
  else
    getglobal("PlayerCenterFrameRightBtn4"):Hide()
  end
  if stat == 2 then
    getglobal("PlayerCenterFrameSubPage1ConnoisseurBtn"):Show()
    getglobal("PlayerCenterFrameSubPage1ConnoisseurBtn"):SetPoint("left", "PlayerCenterFrameSubPage1Txt1", "left", offsetX + 7, -4)
    if not getkv("connoisseur_guide") and IsLookSelf() then
      getglobal("PlayerCenterFrameSubPage1ConnoisseurBtnEffect"):Show()
      getglobal("PlayerCenterFrameSubPage1ConnoisseurBtnEffect"):SetUVAnimation(100, true)
    end
    local index = level + 1
    local uvName = "cwjsj_huizhang0" .. index
    getglobal("PlayerCenterFrameSubPage1ConnoisseurBtnNormal"):SetTexUV(uvName)
    getglobal("PlayerCenterFrameSubPage1ConnoisseurBtnPushedBG"):SetTexUV(uvName)
  else
    getglobal("PlayerCenterFrameSubPage1ConnoisseurBtn"):Hide()
  end
  if getglobal("PlayerCenterFrameSubPage1ConnoisseurBtn"):IsShown() then
    getglobal("PlayerCenterFrameSubPage1AuthIcon"):SetPoint("left", "PlayerCenterFrameSubPage1Txt1", "left", offsetX + 42, -2)
  else
    getglobal("PlayerCenterFrameSubPage1AuthIcon"):SetPoint("left", "PlayerCenterFrameSubPage1Txt1", "left", offsetX + 7, -2)
  end
  if IsLookSelf() and AccountManager.idcard_info and not UseTpRealNameAuth() then
    getglobal("PlayerCenterFrameSubPage1AuthIcon"):Show()
    local idCardInfo = AccountManager:idcard_info()
    local state = AccountManager:realname_state()
    if state ~= 1 then
      if RealNameAuthSwitch then
        getglobal("PlayerCenterFrameSubPage1AuthIconNormal"):SetTexUV("ljdt_renzheng01")
        getglobal("PlayerCenterFrameSubPage1AuthIconPushedBG"):SetTexUV("ljdt_renzheng01")
      else
        getglobal("PlayerCenterFrameSubPage1AuthIcon"):Hide()
      end
    elseif idCardInfo.age < 18 then
      getglobal("PlayerCenterFrameSubPage1AuthIconNormal"):SetTexUV("ljdt_renzheng02")
      getglobal("PlayerCenterFrameSubPage1AuthIconPushedBG"):SetTexUV("ljdt_renzheng02")
    else
      getglobal("PlayerCenterFrameSubPage1AuthIconNormal"):SetTexUV("ljdt_renzheng03")
      getglobal("PlayerCenterFrameSubPage1AuthIconPushedBG"):SetTexUV("ljdt_renzheng03")
    end
  else
    getglobal("PlayerCenterFrameSubPage1AuthIcon"):Hide()
  end
end

function resetNameAndMode()
  Log("call resetNameAndMode, nickname=" .. ns_playercenter.NickName)
  getglobal("PlayerCenterFrameSubPage1Txt1"):SetText(ns_playercenter.NickName)
  getglobal("PlayerCenterFrameSubPage1Txt2"):SetText(GetS(359) .. getShortUin(ns_playercenter.op_uin))
  local scale = UIFrameMgr:GetScreenScaleY()
  local offsetX = getglobal("PlayerCenterFrameSubPage1Txt1"):GetTextExtentWidth(ns_playercenter.NickName) / scale + 10
  getglobal("PlayerCenterFrameSubPage1Gender"):SetPoint("left", "PlayerCenterFrameSubPage1Txt1", "left", offsetX, -5)
  offsetX = getglobal("PlayerCenterFrameSubPage1Txt2"):GetTextExtentWidth(GetS(359) .. getShortUin(ns_playercenter.op_uin)) / scale + 10
  getglobal("PlayerCenterFrameSubPage1CopyUin"):SetPoint("left", "PlayerCenterFrameSubPage1Txt2", "left", offsetX, -5)
  if getglobal("PlayerCenterFrame"):IsShown() then
    local roleview = getglobal("PlayerCenterFrameModelView")
    local player = getShowModel()
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      roleview:attachActorBody(player, 0, false)
    else
      player:attachUIModelView(roleview, 0, false)
    end
    player:setScale(0.75)
    roleview:playActorAnim(100108, 0)
    roleview:playEffect(1038, 0)
    local skinModel
    if IsLookSelf() then
      skinModel = AccountManager:getRoleSkinModel()
    else
      skinModel = ns_playercenter.SkinID
    end
    if 0 < skinModel then
      local skinDef = RoleSkinCsv:get(skinModel)
      if skinDef ~= nil then
        GetMusicManager():PlayStoreSound2D("sounds/skin/" .. skinDef.Sound .. ".ogg")
        if skinDef.ShowTimeEffect ~= nil then
          roleview:playEffect(skinDef.ShowTimeEffect, 0)
        end
      end
    end
  end
  for i = 1, 4 do
    local icon_ = getglobal("PlayerCenterFrameSubPage1Info" .. i .. "Icon")
    icon_:SetTextureHuiresXml("ui/mobile/texture2/outgame.xml")
    icon_:SetTexUV("grzx_icon0" .. i .. ".png")
    if i == 4 then
      icon_:SetSize(31, 27)
      icon_:SetTextureHuiresXml("ui/mobile/texture2/outgame.xml")
      icon_:SetTexUV("grzx_icon_credit")
    end
    local txt_ = getglobal("PlayerCenterFrameSubPage1Info" .. i .. "Txt")
    if i == 1 then
      local text_ = GetS(209) .. ":" .. ns_playercenter.friend_count
      txt_:SetText(text_)
    elseif i == 2 then
      local text_ = GetS(210) .. ":" .. ns_playercenter.attention_count
      txt_:SetText(text_)
    elseif i == 3 then
      local text_ = GetS(3457) .. ns_playercenter.posting_num
      txt_:SetText(text_)
    elseif i == 4 then
      txt_:SetText(GetS(10510) .. g_CreditDesc:GetColor() .. g_CreditDesc:GetRank())
    end
  end
end

function PlayerCenterFrameInfoEdit_OnShow()
  ns_playercenter.NickName = AccountManager:getNickName()
  getglobal("PlayerCenterFrameInfoEditNickName"):SetText(ns_playercenter.NickName)
end

function refresh_ui()
  changeGenderTxtPic(ns_playercenter.gender, "PlayerCenterFrameInfoEditGenderPic", "PlayerCenterFrameInfoEditGenderName")
  changeGenderTxtPic(ns_playercenter.gender, "PlayerCenterFrameSubPage1Gender")
  changeHeadFrameTxtPic(ns_playercenter.head_frame_id, "PlayerCenterFrameSubPage1HeadFrame")
  changeHeadFrameTxtPic(ns_playercenter.head_frame_id, "PlayerCenterFrameInfoEditHeadBtnFrame")
  if IsLookSelf() then
    changeHeadFrameTxtPic(ns_playercenter.head_frame_id, GetMiniLobbyRoleInfoIconNormalFrameName())
    changeHeadFrameTxtPic(ns_playercenter.head_frame_id, GetMiniLobbyRoleInfoIconPushedBGFrameName())
  end
  resetNameAndMode()
  if ns_playercenter.op_uin == AccountManager:getUin() then
    setPlayerHeadByUrl(ns_playercenter.head_url)
  end
  if IsLookSelf() then
    resetUploadHead()
  end
  checkPage1_3Photo()
  resetPage2AllPhoto()
  resetConnoisseurIcon()
end

function PlayerCenterFrameSubPage1EditBtn_OnClick()
  if IsLookSelf() then
    getglobal("PlayerCenterFrameInfoEdit"):Show()
    statisticsGameEvent(701, "%s", "OnClick", "%lls", "PlayerCenterEditBtn")
  end
end

function PlayerCenterFrameSubPage1CreatePhotoBtn_OnClick()
  if IsLookSelf() then
    PlayCenterFrameRightBtn_OnClick(2)
    if IsProtectMode() then
      getglobal("PlayerCenterFrameRightBtn2"):DisChecked()
    else
      getglobal("PlayerCenterFrameRightBtn2"):SetChecked(true)
    end
  end
end

function PlayerCenterFrameInfoEditCloseBtn_OnClick()
  getglobal("PlayerCenterFrameInfoEdit"):Hide()
  PlayerCenterFrameSubPage1_OnShow()
end

function PlayerCenterFrameInfoEditBtn_OnClick(num_)
  if IsLookSelf() then
    if num_ == 1 then
      getglobal("PlayerCenterFrameHeadEdit"):Show()
      statisticsGameEvent(701, "%s", "OnClick", "%lls", "PlayerCenterHeadEditBtn")
    elseif num_ == 2 then
      if checkModifyHeadNameSignatureOpened() then
        getglobal("NickModifyFrame"):Show()
      end
      statisticsGameEvent(701, "%s", "OnClick", "%lls", "PlayerCenterNicknameEditBtn")
    elseif num_ == 3 then
      getglobal("PlayerCenterFrameEditGender"):Show()
      statisticsGameEvent(701, "%s", "OnClick", "%lls", "PlayerCenterGenderEditBtn")
    end
  end
end

function PlayerCenterFrameHeadEditCloseBtn_OnClick()
  getglobal("PlayerCenterFrameHeadEdit"):Hide()
end

function PlayerCenterFrameHeadEdit_OnShow()
  PlayerCenterFrameInfoEditChannel_OnClick(1)
  getglobal("PlayerCenterFrameHeadEditChannel1"):Checked()
  local x_, y_ = 0, 0
  for i = 1, ns_playercenter.head_max do
    x_ = x_ + 1
    if 7 < x_ then
      x_ = 1
      y_ = y_ + 1
    end
    getglobal("PlayerCenterFrameHeadEditHeadFrame" .. i):SetPoint("topleft", "PlayerCenterFrameHeadEditBkg1", "topleft", x_ * 90 + 105, y_ * 81 + 20)
  end
end

function PlayerCenterFrameInfoEditChannel_OnClick(num_)
  Log("call PlayerCenterFrameInfoEditChannel_OnClick=" .. num_)
  ns_playercenter.head_frame_id_select = ns_playercenter.head_frame_id
  getglobal("PlayerCenterFrameHeadEditTips1"):Hide()
  getglobal("PlayerCenterFrameHeadEditTips2"):Hide()
  for i = 1, 3 do
    if i == num_ then
      getglobal("PlayerCenterFrameHeadEditChannel" .. i):Disable()
      getglobal("PlayerCenterFrameHeadEditChannel" .. i .. "Txt"):SetTextColor(99, 72, 42)
      ShowAllHeadByType(i)
    else
      getglobal("PlayerCenterFrameHeadEditChannel" .. i):Enable()
      getglobal("PlayerCenterFrameHeadEditChannel" .. i .. "Txt"):SetTextColor(213, 176, 125)
      getglobal("PlayerCenterFrameHeadEditChannel" .. i):DisChecked()
    end
  end
end

function ShowAllHeadByType(type_)
  ns_playercenter.head_select_type = type_
  ns_playercenter.head_select = {}
  
  local function is_no_hide_(v)
    if v.HideType and v.HideType == 1 then
      if func_has_opened_head_frames(v.FrameID) > 0 then
        return true
      else
        return false
      end
    end
    return true
  end
  
  for k, v in ipairs(g_heads_frame_config) do
    if type_ == 1 then
      if is_no_hide_(v) then
        table.insert(ns_playercenter.head_select, v)
      end
    elseif type_ == v.Group and is_no_hide_(v) then
      table.insert(ns_playercenter.head_select, v)
    end
  end
  for i = 1, ns_playercenter.head_max do
    if ns_playercenter.head_select[i] then
      getglobal("PlayerCenterFrameHeadEditHeadFrame" .. i):Show()
      local icon_ = getglobal("PlayerCenterFrameHeadEditHeadFrame" .. i .. "Frame")
      icon_:SetTexture(HeadFrameCtrl:getTexPath(ns_playercenter.head_select[i].FrameID))
      icon_:Show()
      local locker_ = getglobal("PlayerCenterFrameHeadEditHeadFrame" .. i .. "Lock")
      local temp_ = getglobal("PlayerCenterFrameHeadEditHeadFrame" .. i .. "Temp")
      temp_:Hide()
      local open_, left_ = func_has_opened_head_frames(ns_playercenter.head_select[i].FrameID)
      Log("head_frame open=" .. open_ .. ", left=" .. left_ .. ", for " .. ns_playercenter.head_select[i].FrameID)
      if 0 < open_ then
        locker_:Hide()
        if 0 < left_ then
          temp_:Show()
        end
      else
        locker_:Show()
      end
    else
      getglobal("PlayerCenterFrameHeadEditHeadFrame" .. i):Hide()
    end
    if ns_playercenter.head_select[i] and ns_playercenter.head_select[i].FrameID == ns_playercenter.head_frame_id_select then
      getglobal("PlayerCenterFrameHeadEditHeadFrame" .. i .. "Head"):Show()
    else
      getglobal("PlayerCenterFrameHeadEditHeadFrame" .. i .. "Head"):Hide()
    end
  end
end

function PlayerCenterHeadFrameBtn_OnClick()
  local id = this:GetClientID()
  if id == 0 then
    Log("call PlayerCenterHeadFrameBtn_OnClick=0, normal ignore.")
  elseif ns_playercenter.head_select and ns_playercenter.head_select[id] then
    if ns_playercenter.head_frame_id_select ~= ns_playercenter.head_select[id].FrameID then
      Log("call PlayerCenterHeadFrameBtn_OnClick=" .. id .. ", head=" .. ns_playercenter.head_select[id].FrameID)
      ns_playercenter.head_frame_id_select = ns_playercenter.head_select[id].FrameID
      ShowAllHeadByType(ns_playercenter.head_select_type)
    end
    local info_ = g_heads_frame_config_map[ns_playercenter.head_frame_id_select]
    if info_ and info_.StringID then
      local tips1_ = getglobal("PlayerCenterFrameHeadEditTips1")
      tips1_:SetText(GetS(info_.StringID))
      tips1_:Show()
      local tips2_ = getglobal("PlayerCenterFrameHeadEditTips2")
      local open_, left_ = func_has_opened_head_frames(ns_playercenter.head_frame_id_select)
      if 0 < left_ then
        local day = math.floor(left_ / 86400)
        local hour = math.floor(left_ % 86400 / 3600)
        local left_text_ = GetS(3179) .. ":" .. day .. GetS(3118) .. hour .. GetS(4088)
        tips2_:Show()
        tips2_:SetText(left_text_)
      else
        tips2_:Hide()
      end
    end
  end
end

function PlayerCenterFrameUploadHeadBtn_OnClick()
  Log("call PlayerCenterFrameUploadHeadBtn_OnClick")
  if IsLookSelf() then
  else
    return
  end
  if t_exhibition.close_upload == 1 then
    ShowGameTips(GetS(3479), 3)
    return
  end
  if ns_playercenter.head_unlock == 0 then
    beginUnlockHead(1)
    return
  end
  local head_path_ = getkv("head_pic_cache")
  Log("head_path_=" .. (head_path_ or "nil"))
  if head_path_ and 0 < #head_path_ and gFunc_isStdioFileExist(head_path_) then
    PlayerCenterFrameHeadChange_OnClick(0)
  else
    private_upload_head()
  end
end

function private_upload_head()
  function ns_playercenter.upload_pic_callback()
    if gFunc_isStdioFileExist(g_photo_root .. "head_upload_tmp.png") then
      ns_http.func.upload_md5_file_pre(PlayerCenterFrame_uploadHeadPre_cb)
    else
      Log("cancel upload")
    end
  end
  
  if GetClientInfo():showImagePicker(g_photo_root .. "head_upload_tmp.png", 1) then
  else
    Log("showImagePicker = false")
    ns_playercenter.upload_pic_callback = nil
  end
end

function private_remove_head()
  ns_http.func.reset_user_profile_head(PlayerCenterFrame_resetHead_cb)
  t_exhibition.self_data_dirty = true
end

function onImagePicked(ret)
  Log("call onImagePicked=" .. (ret or "nil"))
  if ns_playercenter.upload_pic_callback then
    Log("call upload_pic_callback")
    ns_playercenter.upload_pic_callback()
    ns_playercenter.upload_pic_callback = nil
  else
    Log("call upload_pic_callback nil...")
  end
  if t_ExhibitionCenter.upload_pic_callback then
    t_ExhibitionCenter.upload_pic_callback()
    t_ExhibitionCenter.upload_pic_callback = nil
  end
  if sa_ImagePackerManager.upload_pic_callback then
    sa_ImagePackerManager.upload_pic_callback(ret)
    sa_ImagePackerManager.upload_pic_callback = nil
  end
  if sa_ImagePackerManager.upload_pic_callback2 then
    sa_ImagePackerManager.upload_pic_callback2(ret)
    sa_ImagePackerManager.upload_pic_callback2 = nil
  end
  if gTools_WorkSpaceHead.upload_pic_callback then
    gTools_WorkSpaceHead.upload_pic_callback(ret)
    gTools_WorkSpaceHead.upload_pic_callback = nil
  end
  if GetInst("ResourceDataManager") then
    GetInst("ResourceDataManager"):pickPicOk(ret)
  end
  if gRaceSystemInterface and gRaceSystemInterface.upload_pic_callback then
    gRaceSystemInterface.upload_pic_callback(ret)
  end
end

function PlayerCenterFrameUploadHeadBtnCancel_OnClick()
  Log("call PlayerCenterFrameUploadHeadBtn_OnClick")
  beginUnlockHead(99)
end

function PlayerCenterFrame_uploadHeadPre_cb(ret_)
  Log("PlayerCenterFrame_uploadHeadPre_cb ret=" .. ret_)
  if string.sub(ret_, 1, 3) == "ok:" then
    local upload_url_ = string.sub(ret_, 4)
    upload_url_ = string_trim(upload_url_)
    Log("[" .. upload_url_ .. "]")
    ns_http.func.upload_md5_file(g_photo_root .. "head_upload_tmp.png", upload_url_, PlayerCenterFrame_uploadHead_cb)
    getglobal("ZoneHeadEditBarBkg"):Show()
    getglobal("ZoneHeadEditBar"):Show()
    getglobal("ZoneHeadEditBar"):SetWidth(0)
  else
    Log("PlayerCenterFrame_uploadHeadPre_cb = false")
  end
end

function PlayerCenterFrame_resetHead_cb(ret_)
  print("[\230\129\162\229\164\141\229\164\180\229\131\143]PlayerCenterFrame_resetHead_cb ret=" .. ret_)
  if string.sub(ret_, 1, 2) == "ok" then
    t_exhibition.playerinfo.head_checked = 1
    private_PlayerCenter_set_checked_pic("ZoneHeadEditPendingPic", "ZoneHeadEditPendingTxt", t_exhibition.playerinfo.head_checked)
    HeadCtrl.headInfoResetFlag = 1
    t_exhibition.playerinfo.head_url = "d"
    PEC_SetPlayerHeadFile(t_exhibition.playerinfo)
    ns_playercenter.self_data_dirty = true
    WWW_update_self_profile()
  else
    Log("PlayerCenterFrame_uploadHeadPre_cb = false")
  end
end

function PlayerCenterFrame_uploadHead_cb(ret, token_)
  Log("call PlayerCenterFrame_uploadHead_cb")
  if ret == 200 then
    getglobal("ZoneHeadEditBarBkg"):Hide()
    getglobal("ZoneHeadEditBar"):Hide()
    if token_ and string.sub(token_, 1, 3) == "ok:" then
      local sub_token_ = string.sub(token_, 4)
      sub_token_ = string_trim(sub_token_)
      Log("[" .. sub_token_ .. "]")
      local file_path_ = g_photo_root .. "head_upload_tmp.png"
      ns_http.func.set_user_profile_head(file_path_, sub_token_, PlayerCenterFrame_setPlayerProfileHead_cb)
      t_exhibition.self_data_dirty = true
    end
    t_exhibition.playerinfo.head_checked = 0
    private_PlayerCenter_set_checked_pic("ZoneHeadEditPendingPic", "ZoneHeadEditPendingTxt", t_exhibition.playerinfo.head_checked)
  else
    if token_ and token_ == "progress" then
      if 0 < ret then
        getglobal("ZoneHeadEditBar"):SetWidth(ret)
      else
        getglobal("ZoneHeadEditBar"):SetWidth(0)
      end
    else
    end
  end
end

function PlayerCenterFrame_setPlayerProfileHead_cb(ret_)
  Log("call PlayerCenterFrame_setPlayerProfileHead_cb=" .. (ret_ or "nil"))
  if string.sub(ret_, 1, 3) == "ok:" then
    local upload_url_ = string.sub(ret_, 4)
    upload_url_ = string_trim(upload_url_)
    Log("[" .. upload_url_ .. "]")
    rename_photo_pic_to_md5("head_upload_tmp.png")
    t_exhibition.playerinfo.head_url = upload_url_
    PEC_SetPlayerHeadFile(t_exhibition.playerinfo)
  else
    operate_fail()
  end
end

function private_PlayerCenter_set_checked_pic(bkg_, txt_, stat_, photo_)
  local bkg_o_ = getglobal(bkg_)
  local txt_o_ = getglobal(txt_)
  if stat_ == 1 then
    bkg_o_:Hide()
    txt_o_:Hide()
  elseif stat_ == 2 then
    bkg_o_:Show()
    txt_o_:Show()
    txt_o_:SetText(GetS(3468))
    if photo_ then
      local photo_obj_ = getglobal(photo_)
      if photo_obj_ then
        photo_obj_:Hide()
      end
    end
  else
    bkg_o_:Show()
    txt_o_:Show()
    txt_o_:SetText(GetS(3469))
  end
end

local cache_headUrl = ""

function resetHeadUrl()
  cache_headUrl = ""
end

function setPlayerHeadByUrl(url_, checked_)
  if cache_headUrl and cache_headUrl == ns_playercenter.headIndexFile then
    print("[\232\174\190\231\189\174\229\164\180\229\131\143]setPlayerHeadByUrl same headIndexFile, skip")
    return
  end
  cache_headUrl = ns_playercenter.headIndexFile
  print("[\232\174\190\231\189\174\229\164\180\229\131\143]setPlayerHeadByUrl headIndexFile=", cache_headUrl)
  if url_ and 3 < #url_ then
    print("111:")
    local file_name_ = g_photo_root .. getHttpUrlLastPart(url_) .. "_"
    private_PlayerCenter_set_checked_pic("PlayerCenterFrameHeadEditPendingPic", "PlayerCenterFrameHeadEditPendingTxt", ns_playercenter.head_checked)
    
    local function downloadPng_head_cb()
      Log("call downloadPng_head_cb, file=" .. file_name_)
      if IsLookSelf() then
        setkv("head_pic_cache", file_name_)
      end
      ns_playercenter.headIndexFile = file_name_
      t_exhibition.playerinfo.headIndexFile = file_name_
      resetAllHead()
    end
    
    ns_http.func.downloadPng(url_, file_name_, nil, nil, downloadPng_head_cb)
  elseif url_ == "d" then
    ns_playercenter.headIndexFile = "ui/roleicons/" .. GetHeadIconIndex() .. ".png"
    t_exhibition.playerinfo.headIndexFile = "ui/roleicons/" .. GetHeadIconIndex() .. ".png"
    if IsLookSelf() then
      setkv("head_pic_cache", nil)
    end
    resetAllHead()
  elseif url_ == "f" then
    if IsLookSelf() then
      setkv("head_pic_cache", nil)
    end
    resetAllHead()
    private_PlayerCenter_set_checked_pic("PlayerCenterFrameHeadEditPendingPic", "PlayerCenterFrameHeadEditPendingTxt", 2)
  else
    print("222:")
    if IsLookSelf() then
      setkv("head_pic_cache", nil)
    end
    resetAllHead()
    private_PlayerCenter_set_checked_pic("PlayerCenterFrameHeadEditPendingPic", "PlayerCenterFrameHeadEditPendingTxt", 1)
  end
end

function resetUploadHead()
  Log("ns_playercenter.head_unlock=" .. ns_playercenter.head_unlock)
  if ns_playercenter.head_unlock == 1 then
    getglobal("PlayerCenterFrameHeadEditUploadBtnText"):SetText(GetS(3470))
    getglobal("PlayerCenterFrameHeadEditUploadBtnIcon1"):SetTexUV("txbj_icon05.png")
  else
    getglobal("PlayerCenterFrameHeadEditUploadBtnText"):SetText(GetS(4771))
    getglobal("PlayerCenterFrameHeadEditUploadBtnIcon1"):SetTexUV("bjjm_suo01.png")
  end
end

function PlayerCenterFrameEditGender_OnShow()
  PlayerCenterFrameEditGenderSelect_OnClick(ns_playercenter.gender)
  getglobal("PlayerCenterFrameEditGenderSelect" .. ns_playercenter.gender):Checked()
  ns_playercenter.gender_select = ns_playercenter.gender
end

function PlayerCenterFrameEditGenderCloseBtn_OnClick()
  getglobal("PlayerCenterFrameEditGender"):Hide()
end

function PlayerCenterFrameEditGenderSelect_OnClick(num_)
  for i = 0, 2 do
    if i == num_ then
      getglobal("PlayerCenterFrameEditGenderSelect" .. i):Disable()
      ns_playercenter.gender_select = num_
      getglobal("PlayerCenterFrameEditGenderSelect" .. i .. "Tips"):SetTextColor(251, 253, 246)
    else
      getglobal("PlayerCenterFrameEditGenderSelect" .. i):Enable()
      getglobal("PlayerCenterFrameEditGenderSelect" .. i):DisChecked()
      getglobal("PlayerCenterFrameEditGenderSelect" .. i .. "Tips"):SetTextColor(149, 131, 95)
    end
  end
end

function PlayerCenterFrameEditGenderConfirm_OnClick(num_)
  if num_ == 1 then
    if ns_playercenter.gender_select == ns_playercenter.gender then
      getglobal("PlayerCenterFrameEditGender"):Hide()
    else
      ns_playercenter.func.WWW_setPlayerGender(ns_playercenter.gender_select)
      getglobal("PlayerCenterFrameEditGender"):Hide()
    end
  else
    getglobal("PlayerCenterFrameEditGender"):Hide()
  end
end

function PlayerCenterFrameSubPage2_OnShow()
  for i = 1, 6 do
    if ns_playercenter.photoFileList[i] then
      showPicNoStretch("PCenterPhoto" .. i .. "Photo")
    end
  end
end

function PlayerCenterFrameUploadPhotoBtn_OnClick()
  ns_playercenter.upload_photo_index = ns_playercenter.add_photo_index
  Log("call PlayerCenterFrameUploadPhotoBtn_OnClick ... id=" .. ns_playercenter.upload_photo_index)
  if t_exhibition.close_upload == 1 then
    ShowGameTips(GetS(3479), 3)
    return
  end
  private_begin_upload_file()
end

function private_begin_upload_file()
  if ns_playercenter.upload_photo_index <= ns_playercenter.photo_unlock then
    function ns_playercenter.upload_pic_callback()
      Log("call upload_pic_callback_photo")
      
      if gFunc_isStdioFileExist(g_photo_root .. "photo_upload_tmp.png") then
        ns_http.func.upload_md5_file_pre(PlayerCenterFrame_uploadPhotoPre_cb)
        getglobal("PlayerCenterFrameSubPage2UploadBtn"):Hide()
        getglobal("PCenterPhoto" .. ns_playercenter.upload_photo_index .. "BarBkg"):Show()
        getglobal("PCenterPhoto" .. ns_playercenter.upload_photo_index .. "Bar"):Show()
        getglobal("PCenterPhoto" .. ns_playercenter.upload_photo_index .. "Bar"):SetWidth(0)
      else
        Log("cancel upload")
      end
    end
    
    if GetClientInfo():showImagePicker(g_photo_root .. "photo_upload_tmp.png", 1) then
    else
      ns_playercenter.upload_pic_callback = nil
      Log("showImagePicker = false")
    end
  end
end

function PlayerCenterFrame_uploadPhotoPre_cb(ret_)
  Log("PlayerCenterFrame_uploadPhotoPre_cb ret=" .. ret_)
  if string.sub(ret_, 1, 3) == "ok:" then
    local upload_url_ = string.sub(ret_, 4)
    upload_url_ = string_trim(upload_url_)
    Log("[" .. upload_url_ .. "]")
    ns_http.func.upload_md5_file(g_photo_root .. "photo_upload_tmp.png", upload_url_, PlayerCenterFrame_uploadPhoto_cb)
  else
    Log("PlayerCenterFrame_uploadPhotoPre_cb = false")
  end
end

function PlayerCenterFrame_uploadPhoto_cb(ret, token_)
  Log("call PlayerCenterFrame_uploadPhoto_cb")
  if ret == 200 then
    getglobal("PCenterPhoto" .. ns_playercenter.upload_photo_index .. "BarBkg"):Hide()
    getglobal("PCenterPhoto" .. ns_playercenter.upload_photo_index .. "Bar"):Hide()
    if token_ and string.sub(token_, 1, 3) == "ok:" then
      local sub_token_ = string.sub(token_, 4)
      sub_token_ = string_trim(sub_token_)
      Log("[" .. sub_token_ .. "]")
      local file_path_ = g_photo_root .. "photo_upload_tmp.png"
      local seq_ = ns_playercenter.upload_photo_index
      ns_http.func.set_user_profile_photo(file_path_, seq_, sub_token_, PlayerCenterFrame_setPlayerProfilePhoto_cb)
      ns_playercenter.self_data_dirty = true
    end
  else
    if token_ and token_ == "progress" then
      getglobal("PCenterPhoto" .. ns_playercenter.upload_photo_index .. "Bar"):SetWidth(tonumber(ret) or 0)
    else
    end
  end
end

function PlayerCenterFrame_setPlayerProfilePhoto_cb(ret_)
  Log("call PlayerCenterFrame_setPlayerProfilePhoto_cb=" .. (ret_ or "nil"))
  if string.sub(ret_, 1, 3) == "ok:" then
    local upload_url_ = string.sub(ret_, 4)
    upload_url_ = string_trim(upload_url_)
    Log("[" .. upload_url_ .. "]")
    rename_photo_pic_to_md5("photo_upload_tmp.png")
    setPlayerPhotoByUrl(upload_url_)
  else
    operate_fail()
  end
end

function rename_photo_pic_to_md5(file_name)
  Log("call rename_photo_pic_to_md5")
  local f1_ = g_photo_root .. file_name
  local md5_ = gFunc_getBigFileMd5(f1_)
  local f2_ = g_photo_root .. md5_ .. ".png"
  gFunc_renameStdioPath(f1_, f2_)
end

function setPlayerPhotoByUrl(url_)
  if url_ and 3 < #url_ then
    local file_name_ = g_photo_root .. getHttpUrlLastPart(url_)
    ns_playercenter.photoFileList[ns_playercenter.upload_photo_index] = ns_playercenter.photoFileList[ns_playercenter.upload_photo_index] or {}
    ns_playercenter.photoFileList[ns_playercenter.upload_photo_index].url = url_
    ns_playercenter.photoFileList[ns_playercenter.upload_photo_index].filename = file_name_
    local i = ns_playercenter.upload_photo_index
    if ns_playercenter.photoFileList[i] then
      ns_playercenter.photoFileList[i].checked = 0
    end
    if i < 4 then
      private_PlayerCenter_set_checked_pic("PlayerCenterFrameSubPage1PendingPic" .. i, "PlayerCenterFrameSubPage1PendingTxt" .. i, 0)
    end
    private_PlayerCenter_set_checked_pic("PCenterPhoto" .. i .. "PendingPic", "PCenterPhoto" .. i .. "PendingTxt", 0)
    refresh_ui()
  end
end

function resetPage2AllPhoto()
  Log("resetPage2AllPhoto")
  local empty_ = 100
  for i = 1, 6 do
    if ns_playercenter.photoFileList[i] then
      local tmp_file_ = "PCenterPhoto" .. i .. "Photo"
      getglobal(tmp_file_):Show()
      private_PlayerCenter_set_checked_pic("PCenterPhoto" .. i .. "PendingPic", "PCenterPhoto" .. i .. "PendingTxt", ns_playercenter.photoFileList[i].checked, tmp_file_)
      
      local function no_stretch()
        showPicNoStretch(tmp_file_)
      end
      
      ns_http.func.downloadPng(ns_playercenter.photoFileList[i].url, ns_playercenter.photoFileList[i].filename .. "_", nil, tmp_file_, no_stretch)
    else
      private_PlayerCenter_set_checked_pic("PCenterPhoto" .. i .. "PendingPic", "PCenterPhoto" .. i .. "PendingTxt", 1)
      empty_ = math.min(i, empty_)
      getglobal("PCenterPhoto" .. i .. "Photo"):Hide()
    end
    if i <= ns_playercenter.photo_unlock then
      getglobal("PCenterPhoto" .. i .. "PhotoLock"):SetTexUV("txbj_xzicon01.png")
    else
      getglobal("PCenterPhoto" .. i .. "PhotoLock"):SetTexUV("bjjm_suo02.png")
    end
  end
  Log("empty_=" .. empty_)
  local btn_add_ = getglobal("PlayerCenterFrameSubPage2UploadBtn")
  if IsLookSelf() then
    if empty_ <= ns_playercenter.photo_unlock then
      btn_add_:Show()
      local x, y = 15, 85
      if empty_ == 2 then
        x, y = 280, 85
      elseif empty_ == 3 then
        x, y = 545, 85
      elseif empty_ == 4 then
        x, y = 15, 320
      elseif empty_ == 5 then
        x, y = 285, 320
      else
        if empty_ == 6 then
          x, y = 545, 320
        else
        end
      end
      btn_add_:SetPoint("topleft", "PlayerCenterFrameSubPage2", "topleft", x, y)
      ns_playercenter.add_photo_index = empty_
    else
      btn_add_:Hide()
      ns_playercenter.add_photo_index = 0
    end
  else
    btn_add_:Hide()
  end
end

function PlayerCenterPhotoTemplate_OnClick()
  local id = this:GetClientID()
  if IsLookSelf() then
    Log("call PlayerCenterPhotoTemplate_OnClick = " .. (id or 0))
    if t_exhibition.close_upload == 1 then
      ShowGameTips(GetS(3479), 3)
      return
    end
    if id <= ns_playercenter.photo_unlock then
      ns_playercenter.upload_photo_index = id
      getglobal("PlayerCenterFramePhotoEdit"):Show()
    else
      ns_playercenter.upload_photo_index = 0
      beginUnlockPhoto()
    end
  else
  end
end

function PlayerCenterFramePhotoEditCloseBtn_OnClick()
  getglobal("PlayerCenterFramePhotoEdit"):Hide()
end

function PlayerCenterFramePhotoEditChange_OnClick(act_)
  if act_ == 1 then
    private_begin_upload_file()
    getglobal("PlayerCenterFramePhotoEdit"):Hide()
  elseif act_ == 2 then
    ns_http.func.del_user_profile_photo(ns_playercenter.upload_photo_index, PlayerCenterFramePhotoEditDel_cb)
    ns_playercenter.self_data_dirty = true
    getglobal("PlayerCenterFramePhotoEdit"):Hide()
  end
end

function PlayerCenterFramePhotoEditDel_cb(ret_)
  Log("call PlayerCenterFramePhotoEditDel_cb, ret=" .. ret_)
  if string.sub(ret_, 1, 3) == "ok:" then
    ns_playercenter.photoFileList[ns_playercenter.upload_photo_index] = nil
    refresh_ui()
  else
    Log("PlayerCenterFramePhotoEditDel_cb = false")
  end
end

g_UnlockCostCommFrame_type = ""

function UnlockCostCommFrameBtn_OnClick(act_)
  if t_exhibition:isLookSelf() then
  else
    return
  end
  Log("call UnlockCostCommFrameBtn_OnClick, act=" .. act_)
  if act_ == 0 then
    getglobal("UnlockCostCommFrame"):Hide()
  else
    local num_ = AccountManager:getAccountData():getMiniCoin()
    if num_ < 5 then
      ShowGameTips(GetS(3281), 3)
      return
    end
    if g_UnlockCostCommFrame_type == "unlock_head" then
      ns_http.func.unlockCost("unlock_head", beginUnlockHead_cb)
      t_exhibition.self_data_dirty = true
    elseif g_UnlockCostCommFrame_type == "unlock_photo" then
      ns_http.func.unlockCost("unlock_photo", beginUnlockPhoto_cb)
      t_exhibition.self_data_dirty = true
    else
      getglobal("UnlockCostCommFrame"):Hide()
    end
  end
end

function beginUnlockHead(act_)
  if act_ == 1 then
    g_UnlockCostCommFrame_type = "unlock_head"
    getglobal("UnlockCostCommFrame"):Show()
    getglobal("UnlockCostCommFrameContentNeedCostText"):SetText(GetS(3472))
    getglobal("UnlockCostCommFrameContentNeedCost"):SetText("5")
    if GetInst("MiniUIManager") then
      GetInst("MiniUIManager"):PushUIViewToHistory("UnlockCostCommFrame", {
        enableEscapeClose = true,
        onAccelKey_Escape = UnlockCostCommFrameBtn_OnClick,
        onAccelKey_Escape_Param = 0
      }, true, true)
    end
  else
    if act_ == 99 then
      local function unlockCost_cb(ret_)
        ns_playercenter.net_ok = false
        
        ns_playercenter.func.WWW_get_player_profile(ns_playercenter.op_uin)
      end
      
      ns_http.func.unlockCost("unlock_head_cancel", unlockCost_cb)
      ns_playercenter.self_data_dirty = true
    else
    end
  end
end

function beginUnlockHead_cb(ret_)
  if AccountManager.data_update then
    AccountManager:data_update()
  end
  Log("call beginUnlockHead_cb=" .. ret_)
  if string.sub(ret_, 1, 3) == "ok:" then
    local ret_code_ = string.sub(ret_, 4)
    ret_code_ = string_trim(ret_code_)
    Log("ret_code=" .. (ret_code_ or "0"))
    if ret_code_ == "1" then
      t_exhibition.head_unlock = 1
      ShowGameTips(GetS(3473), 3)
    else
      t_exhibition.head_unlock = 0
      ShowGameTips(GetS(3474), 3)
    end
  else
    ShowGameTips(GetS(3474), 3)
  end
  Zone_resetUploadHead()
  getglobal("UnlockCostCommFrame"):Hide()
end

function beginUnlockPhoto()
  g_UnlockCostCommFrame_type = "unlock_photo"
  getglobal("UnlockCostCommFrame"):Show()
  getglobal("UnlockCostCommFrameContentNeedCostText"):SetText(GetS(3475))
  getglobal("UnlockCostCommFrameContentNeedCost"):SetText("5")
end

function beginUnlockPhoto_cb(ret_)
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
      ns_playercenter.photo_unlock = ret_code_
      ShowGameTips(GetS(3476), 3)
    else
      ShowGameTips(GetS(3474), 3)
    end
  else
    ShowGameTips(GetS(3474), 3)
  end
  refresh_ui()
  getglobal("UnlockCostCommFrame"):Hide()
end

ns_playercenter.func = {
  WWW_get_player_profile = function(player_uin, ext_callback)
    print("call WWW_get_player_profile, uin=" .. player_uin)
    player_uin = tonumber(player_uin)
    if player_uin < 1000 or player_uin >= ns_const.__INT32__ then
      ext_callback({ret = 1})
      return
    end
    if ns_playercenter.self_data_dirty then
      ns_playercenter.self_data_dirty = false
      local uin_ = AccountManager:getUin()
      if ns_playercenter.server_ret_pool and ns_playercenter.server_ret_pool[uin_] then
        ns_playercenter.server_ret_pool[uin_] = nil
      end
    end
    if ns_playercenter.net_ok and ns_playercenter.server_ret_pool and ns_playercenter.server_ret_pool[player_uin] then
      print("find cache for " .. player_uin)
      ns_playercenter.func.WWW_get_player_profile_cb(ns_playercenter.server_ret_pool[player_uin], {callback = ext_callback})
      return
    end
    local url_ = g_http_root_map .. "miniw/profile?act=getProfile&op_uin=" .. player_uin .. "&" .. http_getS1Map()
    print("getProfile=", url_)
    ns_http.func.rpc(url_, ns_playercenter.func.WWW_get_player_profile_cb, {callback = ext_callback}, nil, true)
  end,
  WWW_get_player_profile_cb = function(ret_, user_data_)
    Log("call WWW_get_player_profile_cb")
    if isEducationalVersion then
      return
    end
    if user_data_ and user_data_.callback then
      user_data_.callback(ret_)
    end
    if ret_ and ret_.ret then
      if ret_.ret == 1 then
        ns_playercenter.func.net_not_ready()
        return
      elseif ret_.ret == 404 then
      end
      ns_playercenter.server_ret = ret_
      ns_playercenter.net_ok = true
      ns_playercenter.rent_sup = ret_.rent_sup or false
      if check_use_new_server() then
        t_exhibition.close_upload = ret_.close_upload or 1
      else
        Log("check_use_new_server return false.")
      end
      if HasUIFrame("PlayerCenterFrameSubPage0") then
        getglobal("PlayerCenterFrameSubPage0"):Hide()
      end
      getglobal("PlayerCenterFrame")
      getglobal("PlayerCenterFrameRightBtn1"):SetChecked(true)
      PlayCenterFrameRightBtn_OnClick(1)
      ns_playercenter.server_ret.profile = ns_playercenter.server_ret.profile or {}
      local profile_ = ns_playercenter.server_ret.profile
      if profile_ then
        ns_playercenter.gender = profile_.gender or 0
        ns_playercenter.head_frame_id = profile_.head_frame_id or 1
        ns_playercenter.head_unlock = profile_.head_unlock or 0
        ns_playercenter.photo_unlock = profile_.photo_unlock or 3
        ns_playercenter.head_frames = profile_.head_frames or {}
        ns_playercenter.head_frames_temp = profile_.head_frames_temp or {}
        if profile_.is_zhubo == 1 and not ns_playercenter.head_frames[20210] then
          ns_playercenter.head_frames[20210] = {
            t = os.time()
          }
        end
        if profile_.RoleInfo then
          DetachPlayerCenterUIModel()
          ns_playercenter.NickName = profile_.RoleInfo.NickName or ""
          ns_playercenter.SkinID = profile_.RoleInfo.SkinID or 0
          ns_playercenter.Model = profile_.RoleInfo.Model or 0
          if 0 >= ns_playercenter.Model then
            ns_playercenter.Model = 2
          end
          Log("set mode=" .. ns_playercenter.Model .. ", skin=" .. ns_playercenter.SkinID)
        end
        ns_playercenter.friend_count = 0
        ns_playercenter.attention_count = 0
        if profile_.relation then
          ns_playercenter.friend_count = (profile_.relation.friend_eachother or 0) + (profile_.relation.friend_oneway or 0)
          ns_playercenter.attention_count = profile_.relation.friend_beattention or 0
        end
        ns_playercenter.posting_num = profile_.posting_num or 0
        ns_playercenter.op_uin = profile_.uin or 0
        if profile_.header and profile_.header.url then
          ns_playercenter.head_checked = profile_.header.checked or 0
          if ns_playercenter.head_checked == 2 then
            ns_playercenter.head_url = "f"
          else
            ns_playercenter.head_url = profile_.header.url
          end
          if profile_.uin == AccountManager:getUin() then
            setPlayerHeadByUrl(ns_playercenter.head_url)
          end
        elseif ns_playercenter.Model and ns_playercenter.SkinID then
          ns_playercenter.head_url = ""
          if IsLookSelf() then
            ns_playercenter.headIndexFile = "ui/roleicons/" .. GetHeadIconIndex() .. ".png"
          else
            ns_playercenter.headIndexFile = "ui/roleicons/" .. GetHeadIconIndex(ns_playercenter.Model, ns_playercenter.SkinID) .. ".png"
          end
          if profile_.uin == AccountManager:getUin() then
            setPlayerHeadByUrl(ns_playercenter.head_url)
          end
        end
        Log("head_url=" .. ns_playercenter.head_url)
        ns_playercenter.photoFileList = profile_.photo or {}
        for i = 1, 6 do
          if ns_playercenter.photoFileList[i] then
            ns_playercenter.photoFileList[i].filename = g_photo_root .. getHttpUrlLastPart(ns_playercenter.photoFileList[i].url)
          end
        end
        if ns_playercenter.op_uin ~= nil then
          ns_playercenter.server_ret_pool[ns_playercenter.op_uin] = ns_playercenter.server_ret
        end
        if IsLookSelf() then
          refresh_WWW_get_self_profile(ns_playercenter.server_ret)
        end
        if profile_.expert then
          ns_playercenter.expert = profile_.expert
        else
          ns_playercenter.expert = nil
        end
        if profile_.report2 and profile_.report2.score then
          ns_playercenter.selfScore = profile_.report2.score
          Log("ns_playercenter.selfScore = " .. ns_playercenter.selfScore)
        else
          ns_playercenter.selfScore = 100
        end
        refresh_ui()
      end
    else
      Log("ERROR: ret=nil")
    end
  end,
  WWW_setPlayerGender = function(gender_)
    if ns_playercenter.net_ok then
      local url_ = g_http_root_map .. "miniw/profile?act=setProfile&gender=" .. gender_ .. "&" .. http_getS1Map()
      Log(url_)
      ns_http.func.rpc(url_, ns_playercenter.func.WWW_setPlayerGender_cb, nil, nil, true)
      ns_playercenter.self_data_dirty = true
    else
      ns_playercenter.func.net_not_ready()
    end
  end,
  WWW_setPlayerGender_cb = function(ret_)
    Log("call WWW_setPlayerGender_cb")
    if ret_ and ret_.ret then
      if ret_.ret == 0 then
        ns_playercenter.gender = ns_playercenter.gender_select
        refresh_ui()
      else
        ns_playercenter.func.operate_fail()
      end
    else
      Log("ERROR: ret=nil")
    end
  end,
  WWW_setPlayerFrameId = function(head_frame_id_)
    if ns_playercenter.net_ok then
      local url_ = g_http_root_map .. "miniw/profile?act=setProfile&head_frame_id=" .. head_frame_id_ .. "&" .. http_getS1Map()
      print("WWW_setPlayerFrameId req=", url_)
      ns_http.func.rpc(url_, ns_playercenter.func.WWW_setPlayerFrameId_cb, nil, nil, true)
      ns_playercenter.self_data_dirty = true
    else
      ns_playercenter.func.net_not_ready()
    end
  end,
  WWW_setPlayerFrameId_cb = function(ret_)
    print("call WWW_setPlayerFrameId_cb ret_=", ret_)
    if ret_ and ret_.ret then
      if ret_.ret == 0 then
        ns_playercenter.head_frame_id = ns_playercenter.head_frame_id_select
        if IsLookSelf() then
          setkv("head_frame_id_cache", ns_playercenter.head_frame_id)
        end
        refresh_ui()
        ShowGameTips(GetS(5297))
      else
        ns_playercenter.func.operate_fail()
      end
    else
      Log("ERROR: ret=nil")
    end
  end,
  WWW_try_open_head_frames = function(itemDef, cb_, use_all_)
    Log("call WWW_try_open_head_frames, id=" .. itemDef.ID)
    local num_ = 1
    if use_all_ then
      num_ = AccountManager:getAccountData():getAccountItemNum(itemDef.ID)
    end
    Log("num_ = " .. (num_ or 0))
    ns_playercenter.uin = AccountManager:getUin()
    if ns_playercenter.uin >= 1000 then
      local url_ = g_http_root_map .. "miniw/profile?act=openHeadFrame&frame_id=" .. itemDef.ID
      if 1 < num_ then
        url_ = url_ .. "&num=" .. num_
      end
      url_ = url_ .. "&" .. http_getS1Map()
      Log(url_)
      ns_http.func.rpc(url_, cb_, nil, nil, true)
      ns_playercenter.self_data_dirty = true
    else
      ns_playercenter.func.net_not_ready()
    end
  end,
  net_not_ready = function()
    ShowGameTips(GetS(3272), 3)
  end,
  operate_fail = function()
    ShowGameTips(GetS(5297), 3)
  end,
  IsPlayerRentSup = function()
    return ns_playercenter.rent_sup
  end
}

function JumpEnvFrameClose_OnClick()
  getglobal("JumpEnvFrame"):Hide()
end

function JumpEnvFrame_OnShow()
  local env_ = get_game_env()
  local apiId = GetClientInfo():GetAppId()
  if env_ == 0 then
    getglobal("JumpEnvFrameTitle"):SetText("\229\189\147\229\137\141\231\142\175\229\162\131\230\152\175\239\188\154\231\142\176\231\189\1450 \230\184\160\233\129\147" .. apiId)
  elseif env_ == 2 then
    getglobal("JumpEnvFrameTitle"):SetText("\229\189\147\229\137\141\231\142\175\229\162\131\230\152\175\239\188\154\229\133\136\233\129\163\230\156\1412 \230\184\160\233\129\147" .. apiId)
  elseif env_ == 1 then
    getglobal("JumpEnvFrameTitle"):SetText("\229\189\147\229\137\141\231\142\175\229\162\131\230\152\175\239\188\154\229\188\128\229\143\145\230\156\1411 \230\184\160\233\129\147" .. apiId)
  else
    getglobal("JumpEnvFrameTitle"):SetText("\229\189\147\229\137\141\231\142\175\229\162\131\230\152\175\239\188\154" .. env_ .. " \230\184\160\233\129\147" .. apiId)
  end
end

function JumpEnvFrame_OnClick(env)
  getglobal("JumpEnvFrame"):Hide()
  JumpEnvFrame_OnShow()
  MessageBox(5, "\230\130\168\229\176\134\229\136\135\230\141\162\229\136\176\231\142\175\229\162\131" .. env .. "\239\188\140\233\135\141\229\144\175\230\184\184\230\136\143\229\144\142\231\148\159\230\149\136.", function(btn)
    if btn == "left" then
      set_game_env(env)
      ns_hotfix.clearErrorProtectCountPatch()
      if GetClientInfo():isAndroid() then
        InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("changeGameEnv"):setSignature("(I)V"):addInt(env):build():invokeStatic()
      end
      GetClientApp():GameExit(true)
    end
  end)
end

function JumpEnvFrameCleanHF_OnClick(env)
  getglobal("JumpEnvFrame"):Hide()
  JumpEnvFrame_OnShow()
  MessageBox(5, "\230\184\133\231\144\134\231\131\173\230\155\180\230\150\176\230\150\135\228\187\182?  \n\233\156\128\232\166\129\233\135\141\229\144\175\230\184\184\230\136\143\229\144\142\231\148\159\230\149\136.", function(btn)
    if btn == "left" then
      ns_hotfix.clearPatchFile()
      ns_hotfix.clearErrorProtectCountPatch()
      GetClientApp():GameExit(true)
    end
  end)
end

function PlayerCenterFrameSubPage1AddFriendBtn_OnClick()
  local uin = ns_playercenter.op_uin
  if getglobal("MiniWorksFrame"):IsShown() then
    SetStatisticIdAndSrc(6000, "MiniWorksAddFriend")
  end
  if GetFriendDataByUin(uin) ~= nil then
    ShowGameTips(GetS(38), 3)
    return
  end
  if #friendservice.myfriends >= MaxFriends then
    ShowGameTips(GetS(39), 3)
    return
  end
  AddUinAsFriend(uin)
end

function PlayerCenterFrameSubPage1FollowBtn_OnClick()
  ReqFollowPlayer(ns_playercenter.op_uin, true)
  local txt_ = getglobal("PlayerCenterFrameSubPage1Info2Txt")
  local text_ = GetS(210) .. ":" .. ns_playercenter.attention_count + 1
  txt_:SetText(text_)
  if ns_playercenter.server_ret.profile and ns_playercenter.server_ret.profile.relation then
    ns_playercenter.server_ret.profile.relation.friend_beattention = ns_playercenter.attention_count + 1
  end
end

local ReportTypes
local CurReportType = 1

function PlayerCenterFrameSubPage1ReportBtn_OnClick()
  SetReportOptionFrame("selfcenter", ns_playercenter.op_uin, ns_playercenter.NickName)
end

function PlayerCenterPicBtn_OnClick(id)
  Log("PlayerCenterPicBtn_OnClick: id = " .. id)
  if not IsLookSelf() and ns_playercenter.photoFileList[id] then
    local btn = getglobal("PlayerCenterFrameSubPage1Photo" .. id .. "BtnReportBtn")
    if btn:IsShown() then
      btn:Hide()
    else
      btn:Show()
    end
  end
end

function PlayerCenterPicReportBtn_OnClick(id)
  if id then
  else
    id = this:GetParentFrame():GetClientID()
  end
  this:Hide()
  PlayerCenterFrameSubPage1ReportBtn_OnClick()
end

local CanNotifyQQAuthorize = true

function PlayerCenterFrameSubPage1AddQQFriendBtn_OnClick()
  local otherOpenid = getglobal("PlayerCenterFrameSubPage1AddQQFriendBtn"):GetClientString()
  if otherOpenid ~= "" then
    ShowLoadLoopFrame3(true, "file:playercenter -- func:PlayerCenterFrameSubPage1AddQQFriendBtn_OnClick")
    local index = 0
    WaitQQLoginResult = 0
    if not SdkManager:checkQQLogin() then
      for i = 1, 10 do
        index = i
        if 0 < WaitQQLoginResult then
          if WaitQQLoginResult == 1 then
            Log("kekeke QQLogin is fail")
            ShowGameTips(GetS(1170), 3)
            ShowLoadLoopFrame3(false)
            return
          else
            break
          end
        end
        threadpool:wait(0.5)
      end
    end
    Log("kekeke QQLogin success:" .. index)
    WWW_ma_qq_member_action("nil", "qq_member_add_friend", 1, ns_ma.func.download_callback_empty)
    local label = GetS(4767) .. "-" .. ns_playercenter.NickName
    local msg = GetS(4767) .. "-" .. AccountManager:getNickName()
    SdkManager:addQQFriend(otherOpenid, label, msg)
    ShowLoadLoopFrame3(false)
  elseif AccountManager.mobileqq_notify and CanNotifyQQAuthorize then
    local t_data = {
      uin = AccountManager:getUin(),
      nickName = AccountManager:getNickName(),
      type = "QQAuthorize",
      key = "QQAuthorize" .. AccountManager:getUin()
    }
    AccountManager:mobileqq_notify(ns_playercenter.op_uin, t_data)
    ShowGameTips(GetS(1147), 3)
    CanNotifyQQAuthorize = false
    threadpool:work(function()
      threadpool:wait(3)
      CanNotifyQQAuthorize = true
    end)
  end
end

function ReportFrameCloseBtn_OnClick()
  getglobal("ReportFrame"):Hide()
  getglobal("ReportFrame"):SetClientID(0)
end

function ReportFrameTypeBtn_OnClick()
  local index = this:GetClientID()
  CurReportType = index
  ReportFrameUpdateTypeBtns()
end

function ReportFrameUpdateTypeBtns()
  for i = 1, 2 do
    if i == CurReportType then
      getglobal("ReportFrameType" .. i .. "Normal"):SetTextureTemplate("TexTemplate_hyxt_diban04")
      getglobal("ReportFrameType" .. i .. "PushedBG"):SetTextureTemplate("TexTemplate_hyxt_diban04")
      getglobal("ReportFrameType" .. i .. "Txt"):SetTextColor(254, 249, 209)
    else
      getglobal("ReportFrameType" .. i .. "Normal"):SetTextureTemplate("TexTemplate_hyxt_diban05")
      getglobal("ReportFrameType" .. i .. "PushedBG"):SetTextureTemplate("TexTemplate_hyxt_diban05")
      getglobal("ReportFrameType" .. i .. "Txt"):SetTextColor(149, 131, 95)
    end
  end
end

function ReportFrameSubmitBtn_OnClick()
  local uin = getglobal("ReportFrame"):GetClientID()
  local e = ReportTypes[CurReportType].serverparam
  Log("req player_report " .. uin .. ", " .. e)
  local url = g_http_root_map .. "miniw/profile?act=player_report" .. "&op_uin=" .. uin .. "&e=" .. e .. "&" .. http_getS1Map()
  url = url_addParams(url)
  Log("url = " .. url)
  ShowLoadLoopFrame(true, "file:playercenter -- func:ReportFrameSubmitBtn_OnClick")
  ns_http.func.rpc_string_raw(url, function(retstr)
    ShowLoadLoopFrame(false)
    if string.find(retstr, "ok") then
      ShowGameTips(GetS(4745), 3)
      getglobal("ReportFrame"):Hide()
      getglobal("ReportFrame"):SetClientID(0)
    else
      ShowGameTipsWithoutFilter(GetS(4729), 3)
    end
  end)
end

function IsPlayerAgeMoreThen13()
  Log("IsPlayerAgeMoreThen13:")
  local test_uin = {204507528}
  if test_uin and next(test_uin) then
    for i = 1, #test_uin do
      if test_uin[i] == GetMyUin() then
        print("is test uin:")
        return true
      end
    end
  end
  if AccountManager.check_older_than_13 then
    Log("Have Func!!!")
    return AccountManager:check_older_than_13()
  else
    Log("Not Have Func!!!")
    return false
  end
end

function IsProtectMode()
  if not isAbroadEvn() and GetClientInfo():GetAppId() ~= 999 and not IsAndroidBlockark() and not IsPlayerAgeMoreThen13() then
    Log("IsProtectMode: In Protected Mode!!!")
    return true
  else
    Log("IsProtectMode: Not In Protected Mode!!!")
    return false
  end
end

function ProtectModeFBBtnSetGray()
  if IsProtectMode() then
    getglobal("AccountLoginFrameFaceBookLoginBtnNormal"):SetGray(true)
    getglobal("AccountLoginFrameFaceBookLoginBtnPushedBG"):SetGray(true)
    getglobal("SecuritySettingContentBindingFaceBookBtnNormal"):SetGray(true)
    getglobal("SecuritySettingContentBindingFaceBookBtnPushedBG"):SetGray(true)
  else
    getglobal("AccountLoginFrameFaceBookLoginBtnNormal"):SetGray(false)
    getglobal("AccountLoginFrameFaceBookLoginBtnPushedBG"):SetGray(false)
    getglobal("SecuritySettingContentBindingFaceBookBtnNormal"):SetGray(false)
    getglobal("SecuritySettingContentBindingFaceBookBtnPushedBG"):SetGray(false)
  end
end

function ProtectModeChatFrameTip()
  if IsProtectMode() then
    getglobal("ChatInputBox"):SetDefaultText(GetS(20210))
  else
    getglobal("ChatInputBox"):SetDefaultText("")
  end
end

function FriendDynamicFrame_OnLoad()
  CreateDynamicItemsByTemplate()
  LayoutFriendDynamic()
  LayoutZoneMyDynamic()
  LayoutZoneLatestDynamic()
end

function LayoutFriendDynamic()
  print("LayoutFriendDynamic:")
  local num = 10
  local y = 36
  local singleH = 100
  local planeUI = "FriendDynamicFrameReplyBoxPlane"
  local plane = getglobal(planeUI)
  for i = 1, 200 do
    local itemUI = "FriendDynamicFrameReplyBoxItem" .. i
    if not HasUIFrame(itemUI) then
      break
    end
    local item = getglobal(itemUI)
    item:Hide()
    item:SetPoint("top", planeUI, "top", 0, y)
    y = y + singleH
  end
  y = math.max(y, 350)
  plane:SetHeight(y)
end

function LayoutZoneMyDynamic(id)
  print("LayoutZoneMyDynamic:")
  local num = 10
  local y = 0
  local singleH = 176
  local planeUI = "MyDynamicBoxPlane"
  local plane = getglobal(planeUI)
  for i = 1, 200 do
    local itemUI = "MyDynamicBoxItem" .. i
    if not HasUIFrame(itemUI) then
      break
    end
    local item = getglobal(itemUI)
    item:Hide()
    item:SetPoint("top", planeUI, "top", 0, y)
    y = y + singleH
  end
  y = math.max(y, 530)
  plane:SetHeight(y)
end

function LayoutZoneLatestDynamic()
  print("LayoutZoneLatestDynamic:")
  local num = 10
  local y = 0
  local singleH = 90
  local boxUI = "LatestDynamicBox"
  local planeUI = boxUI .. "Plane"
  local plane = getglobal(planeUI)
  for i = 1, 200 do
    local itemUI = boxUI .. "Item" .. i
    if not HasUIFrame(itemUI) then
      break
    end
    local item = getglobal(itemUI)
    Hide:Hide()
    item:SetPoint("top", planeUI, "top", 0, y)
    y = y + singleH
  end
  y = math.max(y, 530)
  plane:SetHeight(y)
end

function ns_playercenter.func.WWW_get_player_profile(player_uin, ext_callback, isAsnyc)
  local seq = gen_gid()
  
  local function temp_get_player_profile_cb(ret_, user_data_)
    ns_playercenter.func.WWW_get_player_profile_cb(ret_, user_data_)
    if isAsnyc then
      threadpool.notify(seq, ret_, user_data_)
    end
  end
  
  MiniLog("call WWW_get_player_profile, uin=" .. player_uin)
  player_uin = tonumber(player_uin)
  if player_uin < 1000 or player_uin >= ns_const.__INT32__ then
    ext_callback({ret = 1})
    return
  end
  if ns_playercenter.self_data_dirty then
    ns_playercenter.self_data_dirty = false
    local uin_ = AccountManager:getUin()
    if ns_playercenter.server_ret_pool and ns_playercenter.server_ret_pool[uin_] then
      ns_playercenter.server_ret_pool[uin_] = nil
    end
  end
  if ns_playercenter.net_ok and ns_playercenter.server_ret_pool and ns_playercenter.server_ret_pool[player_uin] then
    MiniLog("getProfile find cache for " .. player_uin)
    temp_get_player_profile_cb(ns_playercenter.server_ret_pool[player_uin], {callback = ext_callback})
    return
  end
  local url_ = g_http_root_map .. "miniw/profile?act=getProfile&op_uin=" .. player_uin .. "&" .. "&pop=1" .. "&" .. http_getS1Map()
  MiniLog("getProfile=", url_)
  ns_http.func.rpc(url_, temp_get_player_profile_cb, {callback = ext_callback}, nil, true)
  if isAsnyc then
    threadpool:wait(seq, 3)
  end
  ResetLanguage()
end

function ResetLanguage()
  if nil ~= getkv("ResetLanguage") then
    print("hanwo>>[ResetLanguage]\230\151\160\233\156\128\229\134\141\232\174\190\231\189\1741 ", getkv("ResetLanguage"))
    return
  end
  local lang = GetIWorldConfig():getGameData("lang") or 2
  if getkv("ResetLanguage") == lang then
    print("hanwo>>[ResetLanguage]\230\151\160\233\156\128\229\134\141\232\174\190\231\189\1742 ", lang)
    return
  end
  setkv("ResetLanguage", lang)
  local url_ = g_http_root_map .. "miniw/profile?act=setProfile" .. "&" .. http_getS1Map()
  print("hanwo>>[ResetLanguage]url:", url_, lang)
  ns_http.func.rpc(url_, onResetLanguage_Callback, nil, nil, true)
end
