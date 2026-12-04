local ArchiveInfoFrameExCtrl = Class("ArchiveInfoFrameExCtrl", ClassList.UIBaseCtrl)
ArchiveInfo_Entrance = {
  ActivityMainFrame = "ActivityMainFrame",
  RecommendMapFrame = "RecommendMapFrame",
  PopularRecommend = "PopularRecommend"
}

function ArchiveInfoFrameExCtrl:Create(param)
  return ClassList.ArchiveInfoFrameExCtrl.new(param)
end

function ArchiveInfoFrameExCtrl:Init(param)
  self.define.rollingPicInterval = 5
  self.define.rollingPicTime = 2592000
  self.define.rollingPicSeq = 0
  self.ScrollTask = {}
  self.IsCarouselthumbnail = false
end

function ArchiveInfoFrameExCtrl:Start()
end

local function handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function ArchiveInfoFrameExCtrl:EnableEntrance(param, isShow)
  if param and param.entrance then
    self.entranceUIName = param.entrance
  end
  if self.entranceUIName then
    self:DisplayEntrance(self.entranceUIName, isShow)
    if isShow then
      self.entranceUIName = nil
    end
  end
end

function ArchiveInfoFrameExCtrl:Refresh()
  if GetInst("CommentSystemInterface"):GetNeedShowArchview() then
    return
  end
  local param = self.model:GetIncomingParam()
  self:EnableEntrance(param, false)
  self.model:SetCurArchiveConnoisseurUin(param.CurArchiveConnoisseurUin)
  self.model:SetCurArchiveMap(param.CurArchiveMap)
  self.model:SetArchiveWorldDesc(param.ArchiveWorldDesc)
  self.model:SetCurArchiveMapOptions(param.CurArchiveMapOptions)
  local ArchiveWorldDesc = self.model:GetArchiveWorldDesc()
  local CurArchiveMap = self.model:GetCurArchiveMap()
  if not ArchiveWorldDesc then
    return
  end
  ArchiveWorldDescWorldId = ArchiveWorldDesc.worldid
  GetInst("RoomService"):ReqMapSupportQuickupRent(CurArchiveMap.owid)
  self:StandReport("48", "MINI_MAP_DETAIL_1", "-", "view", {
    cid = ArchiveWorldDesc.worldid
  })
  self:StandReport("48", "MINI_MAP_DETAIL_1", "PersonInformation", "view")
  self:StandReport("48", "MINI_MAP_DETAIL_1", "Subscribe", "view")
  self:StandReport("48", "MINI_MAP_DETAIL_1", "MapCollect", "view", {
    cid = ArchiveWorldDesc.worldid
  })
  self:StandReport("48", "MINI_MAP_DETAIL_1", "MapLike", "view", {
    cid = ArchiveWorldDesc.worldid
  })
  if getglobal("PlayerCenterFrame"):IsShown() then
    getglobal("ArchiveInfoFrameEx"):SetFrameLevel(3000)
    getglobal("ArchiveInfoFrameExCloseBtn"):SetFrameLevel(3010)
  elseif getglobal("WorkSpaceDetail"):IsShown() then
    getglobal("ArchiveInfoFrameEx"):SetFrameLevel(3100)
    getglobal("ArchiveInfoFrameExCloseBtn"):SetFrameLevel(3110)
  else
    getglobal("ArchiveInfoFrameEx"):SetFrameLevel(2600)
    getglobal("ArchiveInfoFrameExCloseBtn"):SetFrameLevel(2610)
  end
  MiniWorksTopicDetailSetLevel()
  local MiniWorksMapShare_CurrentWid = GetMiniWorksInfo("MiniWorksMapShare_CurrentWid")
  local MiniWorksMapShare_CurrentUserUin = GetMiniWorksInfo("MiniWorksMapShare_CurrentUserUin")
  if not ArchiveWorldDesc and isEnableNewLobby and isEnableNewLobby() then
    local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
    MiniWorksMapShare_CurrentWid = worldid or 0
    local worldDesc = AccountManager:findWorldDesc(MiniWorksMapShare_CurrentWid)
    MiniWorksMapShare_CurrentUserUin = worldDesc.realowneruin or 0
  else
    MiniWorksMapShare_CurrentWid = ArchiveWorldDesc.worldid or 0
    MiniWorksMapShare_CurrentUserUin = 0
    MiniWorksMapShare_CurrentUserUin = ArchiveWorldDesc.realowneruin or 0
  end
  SetMiniWorksInfo("MiniWorksMapShare_CurrentWid", MiniWorksMapShare_CurrentWid)
  SetMiniWorksInfo("MiniWorksMapShare_CurrentUserUin", MiniWorksMapShare_CurrentUserUin)
  if getglobal("ArchiveInfoFrameEx"):IsShown() then
    getglobal("MiniWorksSelfCenterProductionPage"):Hide()
  end
  SetMiniWorksBoxsDealMsg(false)
  self:MiniWorksMapInfoIntroduce()
  self.view:InitDetailsAndCommentBtn()
  self.view:initAnnualVoteBtn(false)
  if ArchiveWorldDesc then
    local uin = ArchiveWorldDesc.realowneruin
    local owid = ArchiveWorldDesc.fromowid or ArchiveWorldDesc.worldid
    local isOk, ret = pcall(ArchiveInfoFrameExCtrl.ToolFunc_IsInAnnualVoteTime, self, uin, owid)
    self.view:initAnnualVoteBtn(isOk and ret)
  end
  ArchiveWorldDesc = self.model:GetArchiveWorldDesc()
  if isEnableNewCommonSystem and isEnableNewCommonSystem() then
    self:IsShowCommentBtn()
    getglobal("ArchiveInfoFrameExBodyLeft"):Hide()
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common_comp",
      "miniui/miniworld/common",
      "miniui/miniworld/c_miniwork"
    })
    GetInst("MiniUIManager"):OpenUI("mapCommentMainPage", "miniui/miniworld/commentSystem", "MapCommentMainPageAutoGen", {
      ArchiveWorldDesc = ArchiveWorldDesc,
      CurArchiveMap = CurArchiveMap,
      param = param.CommentParam
    })
    getglobal("ArchiveInfoFrameExBodyCertreBkg1"):Hide()
  else
    getglobal("ArchiveInfoFrameExBodyCertreBkg1"):Show()
    getglobal("ArchiveInfoFrameExBodyLeft"):Show()
    getglobal("ArchiveInfoFrameExBodyLeftMain"):setDealMsg(true)
    getglobal("ArchiveInfoFrameExBodyLeftMain"):resetOffsetPos()
    getglobal("ArchiveInfoFrameExBodyLeftMainCommentContent"):resetOffsetPos()
    getglobal("ArchiveInfoFrameExBodyLeftMainCommentContent"):setDealMsg(true)
    getglobal("ArchiveInfoFrameExBodyLeftMainDetailsContent"):resetOffsetPos()
    getglobal("ArchiveInfoFrameExBodyLeftMainDetailsContent"):setDealMsg(true)
    if ArchiveWorldDesc ~= nil then
      self.topicInfo = nil
      local b_topic_opened = GetInst("ShareArchiveInterface"):IsTopicOpened()
      if b_topic_opened then
        local wid = ArchiveWorldDesc.worldid
        if wid and mapservice.mapTopicList[wid] then
          local topic = mapservice.mapTopicList[wid]
          for key, value in pairs(topic) do
            self.topicInfo = {
              content = value.topic,
              status = value.state
            }
            break
          end
        end
      end
      self.view:UpdateDetailsMapDes({
        memo = ArchiveWorldDesc.memo
      }, self.topicInfo)
    end
    getglobal("ArchiveInfoFrameEx"):setUpdateTime(1)
    self:StartPicRolling2()
  end
  self:MiniWorksComment()
  if param.AppendReportInfo and param.AppendReportInfo.fromSocialHallTeamup then
    self.view:HideJoinGameBtn()
  end
  UpdateUI_WaterMark("ArchiveInfoFrameExBodyRightWaterMarkFrameFont")
end

function ArchiveInfoFrameExCtrl:MiniWorksMapInfoIntroduce()
  local ArchiveWorldDesc = self.model:GetArchiveWorldDesc()
  local CurArchiveMap = self.model:GetCurArchiveMap()
  if ArchiveWorldDesc == nil then
    return
  end
  ArchiveWorldDescWorldId = ArchiveWorldDesc.worldid
  local display_rank = CurArchiveMap.display_rank or 0
  local IsAnnualSelection, title = self:ToolFunc_IsAnnualSelectionMap(ArchiveWorldDesc.fromowid or ArchiveWorldDesc.worldid)
  self.view:UpdateDisplayRank(display_rank, IsAnnualSelection, title)
  if multiGameFeatureMgr:CheckMapUseCurrent(ArchiveWorldDescWorldId) then
    self.view:UpdateMapName(multiGameFeatureMgr.currentOpenRoomInfo.name)
  else
    self.view:UpdateMapName(CurArchiveMap and CurArchiveMap.name or "")
  end
  local mapName = multiGameManager:GetCurrentMapName(ArchiveWorldDescWorldId)
  if mapName then
    self.view:UpdateMapName(mapName)
  end
  if CurArchiveMap then
  end
  self.view:UpdateRecommendCounts(CurArchiveMap.push_up3)
  if AccountManager:getUin() == ArchiveWorldDesc.realowneruin then
    self.view:EnableReportAndCollectBtn(false)
  else
    self.view:EnableReportAndCollectBtn(true)
  end
  self.view:UpdateAuthorInfo(ArchiveWorldDesc)
  self:QueryMapWorkSpaceInfo(ArchiveWorldDesc.worldid)
  local ShortUin = getShortUin(ArchiveWorldDesc.realowneruin)
  local takeBtn01 = getglobal("ArchiveInfoFrameExBodyRightMapDetailsTakeBtn01")
  local takeBtn02 = getglobal("ArchiveInfoFrameExBodyRightMapDetailsTakeBtn02")
  takeBtn01:Hide()
  takeBtn02:Hide()
  if ShortUin == GetMyUin() then
  else
    local fansNum = 0
    local SubscribeNum = 0
    local tResult = false
    tResult, fansNum, SubscribeNum = MiniworksGetSubscribeStateByUin(ShortUin)
    local uin = ArchiveWorldDesc.realowneruin or 0
    if CanFollowPlayer(uin) then
      takeBtn01:Show()
      takeBtn02:Hide()
    else
      takeBtn01:Hide()
      takeBtn02:Show()
    end
  end
  self.view:UpdateMapDownloadCounts(CurArchiveMap.download_count)
  self.view:UpdateMapUpGradeTime(ArchiveWorldDesc.shareVersion)
  self.view:UpdateMapTagType(ArchiveWorldDesc.gameLabel, ArchiveWorldDesc.worldtype, CurArchiveMap.temptype)
  local collect_count = FindCollectCount(CurArchiveMap.owid)
  self.view:InitCollectBtnState(CurArchiveMap, collect_count)
  local like_count = FindLikeCount(CurArchiveMap.owid)
  self.view:InitLikeBtnState(CurArchiveMap, like_count)
  local share_count = FindShareCount(CurArchiveMap.owid)
  self.view:InitShareBtnState(CurArchiveMap, share_count)
  getglobal("ArchiveInfoFrameExBodyRightRewardBtn"):Disable()
  getglobal("ArchiveInfoFrameExBodyRightRewardBtn"):SetGray(false)
  MapRewardClass.RequestRewardCallBack = handler(self, self.UpdateWorksArchiveInfoReward)
  local owid = ArchiveWorldDesc.fromowid or ArchiveWorldDesc.worldid
  if CurArchiveMap and CurArchiveMap.total then
    local total = MapRewardClass:GetMapTotlaScore(CurArchiveMap.owid)
    local curTotal = total > CurArchiveMap.total and total or CurArchiveMap.total
    MapRewardClass:SetMapTotlaScore(curTotal, CurArchiveMap.owid)
  end
  MapRewardClass:SetMapsReward(owid, ArchiveWorldDesc.realowneruin, ArchiveWorldDesc.realNickName, ArchiveWorldDesc.ownerIconFrame)
  self.view:UpdateMapGrade(ArchiveWorldDesc.creditfloat or 3, CurArchiveMap.comment_num or 0)
  getglobal("ArchiveInfoFrameExBodyRightFilterRoomBtn"):Show()
  if CurArchiveMap.display_rank == 2 then
    getglobal("ArchiveInfoFrameExBodyRightFilterRoomBtn"):Show()
    getglobal("ArchiveInfoFrameExBodyRightFilterRoomBtnNormal"):SetGray(false)
    getglobal("ArchiveInfoFrameExBodyRightFilterRoomBtnPushedBG"):SetGray(false)
  else
    getglobal("ArchiveInfoFrameExBodyRightFilterRoomBtn"):Show()
    getglobal("ArchiveInfoFrameExBodyRightFilterRoomBtnNormal"):SetGray(false)
    getglobal("ArchiveInfoFrameExBodyRightFilterRoomBtnPushedBG"):SetGray(false)
  end
  if CurArchiveMap.worldtype == 9 then
    self.view:NeedHideFuncBtn(true)
  else
    self.view:NeedHideFuncBtn(false)
    self:StandReport("48", "MINI_MAP_DETAIL_1", "Multiplayer", "view", {
      cid = ArchiveWorldDesc.worldid
    })
    self:StandReport("48", "MINI_MAP_DETAIL_1", "OnlineRoom", "view", {
      cid = ArchiveWorldDesc.worldid
    })
  end
  self.view:NeedHideDownLoadRoomBtn(multiGameFeatureMgr:CheckMapNotShowDownLoadInfo(ArchiveWorldDescWorldId))
  local funcBtnUi = getglobal("ArchiveInfoFrameExBodyRightFuncBtn")
  if CurArchiveMap and not multiGameFeatureMgr:CheckMapNotShowDownLoadInfo(ArchiveWorldDescWorldId) then
    funcBtnUi:Show()
    UpdateFuncBtnDownloadState(funcBtnUi, CurArchiveMap, "ArchiveInfoFrameEx")
    local state = GetMapDownloadBtnState(CurArchiveMap)
    local cid = CurArchiveMap and CurArchiveMap.owid and tostring(CurArchiveMap.owid) or "0"
    if state.buttontype == DOWNBTN_DOWNLOAD or state.buttontype == DOWNBTN_CONTINUE_DOWNLOAD or state.buttontype == DOWNBTN_PAUSE_DOWNLOAD then
      ArchiveInfoFrameExFrame_StandReportSingleEvent("MINI_MAP_DETAIL_1", "MapDownload", "view", {cid = cid})
    end
  else
    funcBtnUi:Hide()
  end
end

function ArchiveInfoFrameExCtrl:QueryMapWorkSpaceInfo(owid)
  if not owid then
    return
  end
  self.view:ShowPlayerWorkSpaceInfo(false)
  self.model:SetWorkSpaceInfo(nil)
  GetMapWorkSpaceInfo(owid, handler(self, self.MapWorkSpaceInfo), owid)
end

function ArchiveInfoFrameExCtrl:MapWorkSpaceInfo(ret, owid)
  if ret and ret[owid] then
    local studioinfo = ret[owid].studio or {}
    if studioinfo.id then
      GetInst("WorkSpaceDataManager"):ReqQueryDetail(studioinfo.id, handler(self, self.QueryDetailCallback))
    end
  end
end

function ArchiveInfoFrameExCtrl:QueryDetailCallback(ret, data)
  if CheckHttpRpcRet(ret) and ret.code == ErrorCode.OK and ret.data then
    self.model:SetWorkSpaceInfo(ret.data)
    self.view:ShowPlayerWorkSpaceInfo(true, ret.data)
  end
end

function ArchiveInfoFrameExCtrl:WorkSapceDetailOnClick()
  local info = self.model:GetWorkSpaceInfo()
  if info and info.studio_id then
    GetInst("WorkSpaceInterface"):ShowWorkSpace(1, info.studio_id)
  else
    ShowGameTips("\230\156\170\232\142\183\229\143\150\229\183\165\228\189\156\229\174\164id")
  end
end

function ArchiveInfoFrameExCtrl:MiniWorksComment()
  self:MiniWorksCommentInfoLayoutComment()
  self:MiniWorksLoadCommentList()
end

local g_CommentGroupInfo = {
  {
    name = "ArchiveInfoFrameExBodyLeftMainCommentContentConnoisseurComment",
    top_offset = 26,
    title = 1304,
    height = 0,
    commentY = 106,
    comment_num = 0
  },
  {
    name = "ArchiveInfoFrameExBodyLeftMainCommentContentWonderfulComment",
    top_offset = 26,
    title = 6061,
    height = 0,
    commentY = 106,
    comment_num = 0
  },
  {
    name = "ArchiveInfoFrameExBodyLeftMainCommentContentNewComment",
    top_offset = 26,
    title = 6062,
    height = 0,
    commentY = 106,
    comment_num = 0
  }
}

function ArchiveInfoFrameExCtrl:MiniWorksCommentInfoLayoutComment()
  local offsetY = 0
  local offsetX = 0
  for j = 1, 3 do
    local parent_ui_name = g_CommentGroupInfo[j].name
    local top_offset = g_CommentGroupInfo[j].top_offset
    local title = g_CommentGroupInfo[j].title
    local CommentHeight = g_CommentGroupInfo[j].commentY
    if title then
      local text = GetS(title)
      getglobal(parent_ui_name .. "Title"):SetText(text)
    end
    for i = 1, 999 do
      local CommentUIName = parent_ui_name .. "Comment" .. i
      if not HasUIFrame(CommentUIName) then
        break
      end
      local Comment = getglobal(CommentUIName)
      Comment:SetPoint("topleft", parent_ui_name, "topleft", offsetX, top_offset + offsetY + (i - 1) * CommentHeight)
    end
    getglobal(parent_ui_name):Hide()
  end
end

function ArchiveInfoFrameExCtrl:MiniWorksLoadCommentList()
  t_GoodCommentList = {}
  t_ConnoisseurCommentList = {}
  t_CommentList = {}
  CurCommentTime = 0
  self:ArchiveInfoFrameCommentBtn_OnClick()
end

function ArchiveInfoFrameExCtrl:RespNewMapInfoCommentList(t_list)
  local MiniWorksMap_CommentNumForOnce = GetMiniWorksInfo("MiniWorksMap_CommentNumForOnce")
  if getglobal("LoadLoopFrame"):IsShown() then
    ShowLoadLoopFrame(false)
  end
  if type(t_list) ~= "table" then
    ShowGameTips(GetS(771), 3)
    return
  end
  local hasMore = false
  local reset = false
  if #t_list <= 0 then
    if 0 < #t_CommentList then
    else
      getglobal("ArchiveInfoFrameExBodyLeftMainCommentContentNoComment"):Show()
    end
  else
    if MiniWorksMap_CommentNumForOnce <= #t_list then
      hasMore = true
    end
    if #t_CommentList == 0 then
      reset = true
    end
  end
  if t_list.expert and 0 < #t_list.expert then
    local ExpertList = t_list.expert
    for i = 1, #ExpertList do
      if ExpertList[i].nickname ~= nil then
        table.insert(t_ConnoisseurCommentList, {
          uin = ExpertList[i].uin,
          star = ExpertList[i].star,
          msg = unescape(ExpertList[i].msg),
          nickName = unescape(ExpertList[i].nickname),
          headIndex = ExpertList[i].uin_icon,
          headFrameId = ExpertList[i].head_frame_id,
          HasAvatar = ExpertList[i].HasAvatar,
          time = ExpertList[i].create_time,
          prize_count = ExpertList[i].prize_count,
          tread_count = ExpertList[i].tread_count,
          black_stat = ExpertList[i].black_stat,
          tip = ExpertList[i].tip,
          audit_tag = t_list[i] and t_list[i].open_svr or 1
        })
      end
    end
  end
  if t_list.top and 0 < #t_list.top then
    local TopList = t_list.top
    for i = 1, #TopList do
      if TopList[i].nickname ~= nil then
        table.insert(t_GoodCommentList, {
          uin = TopList[i].uin,
          star = TopList[i].star,
          msg = unescape(TopList[i].msg),
          nickName = unescape(TopList[i].nickname),
          headIndex = TopList[i].uin_icon,
          headFrameId = TopList[i].head_frame_id,
          HasAvatar = TopList[i].HasAvatar,
          time = TopList[i].create_time,
          prize_count = TopList[i].prize_count,
          tread_count = TopList[i].tread_count,
          black_stat = TopList[i].black_stat,
          tip = TopList[i].tip,
          audit_tag = t_list[i] and t_list[i].open_svr or 1
        })
      end
    end
  end
  for i = 1, #t_list do
    if t_list[i].nickname ~= nil then
      table.insert(t_CommentList, {
        uin = t_list[i].uin,
        star = t_list[i].star,
        msg = unescape(t_list[i].msg),
        nickName = unescape(t_list[i].nickname),
        headIndex = t_list[i].uin_icon,
        headFrameId = t_list[i].head_frame_id,
        HasAvatar = t_list[i].HasAvatar,
        time = t_list[i].create_time,
        prize_count = t_list[i].prize_count,
        tread_count = t_list[i].tread_count,
        black_stat = t_list[i].black_stat,
        tip = t_list[i].tip,
        audit_tag = t_list[i].open_svr or 1
      })
      if CurCommentTime == 0 or CurCommentTime > t_list[i].create_time then
        CurCommentTime = t_list[i].create_time
      end
    end
  end
  self:MiniWorksDeleteCommentInHistory(t_ConnoisseurCommentList)
  self:MiniWorksDeleteCommentInHistory(t_GoodCommentList)
  self:MiniWorksDeleteCommentInHistory(t_CommentList)
  self:MiniWorksUpdateCommentInfoUI(t_CommentList, hasMore, reset)
end

function ArchiveInfoFrameExCtrl:MiniWorksUpdateCommentInfoUI(t_list, hasMore, reset)
  local num = #t_list
  local name = "Comment"
  local offsetY = 10
  if hasMore then
    getglobal("ArchiveInfoFrameExBodyLeftMainCommentContentMore"):Show()
    if num >= Comment_Max_Num then
      getglobal("ArchiveInfoFrameExBodyLeftMainCommentContentMore"):Hide()
    end
  else
    getglobal("ArchiveInfoFrameExBodyLeftMainCommentContentMore"):Hide()
  end
  g_CommentGroupInfo[1].comment_num = #t_ConnoisseurCommentList
  g_CommentGroupInfo[2].comment_num = #t_GoodCommentList
  g_CommentGroupInfo[3].comment_num = num
  for i = 1, 3 do
    local parent_ui_name = g_CommentGroupInfo[i].name
    local parentUI = getglobal(parent_ui_name)
    local comment_num = g_CommentGroupInfo[i].comment_num
    Log("comment_num" .. i .. "=" .. comment_num)
    if comment_num <= 0 or comment_num == nil then
      parentUI:Hide()
    else
      parentUI:Show()
      getglobal("ArchiveInfoFrameExBodyLeftMainCommentContentNoComment"):Hide()
    end
    g_CommentGroupInfo[i].height = g_CommentGroupInfo[i].top_offset + comment_num * g_CommentGroupInfo[i].commentY
    local section_height = g_CommentGroupInfo[i].top_offset
    for j = 1, 200 do
      local CommentUIName = parent_ui_name .. name .. j
      if not HasUIFrame(CommentUIName) then
        break
      end
      local UIObj = getglobal(CommentUIName)
      if comment_num >= j then
        UIObj:Show()
        if i == 1 then
          MiniWorksUpdateGroupComment(CommentUIName, t_ConnoisseurCommentList[j], 1)
        elseif i == 2 then
          MiniWorksUpdateGroupComment(CommentUIName, t_GoodCommentList[j], 2)
        elseif i == 3 then
          MiniWorksUpdateGroupComment(CommentUIName, t_list[j], 3)
        end
        UIObj:SetPoint("top", parent_ui_name, "top", 0, section_height)
        section_height = section_height + UIObj:GetHeight()
      else
        UIObj:Hide()
      end
    end
    parentUI:SetHeight(section_height)
  end
  local AllFrames = {
    "ArchiveInfoFrameExBodyLeftMainCommentContentConnoisseurComment",
    "ArchiveInfoFrameExBodyLeftMainCommentContentWonderfulComment",
    "ArchiveInfoFrameExBodyLeftMainCommentContentNewComment",
    "ArchiveInfoFrameExBodyLeftMainCommentContentMore"
  }
  if reset then
    getglobal("ArchiveInfoFrameExBodyLeftMainCommentContent"):resetOffsetPos()
  end
  local plane_name = "ArchiveInfoFrameExBodyLeftMainCommentContentPlane"
  local plane_obj = getglobal(plane_name)
  local y = 10
  local totalHeight = 0
  for k = 1, #AllFrames do
    local ui_name = AllFrames[k]
    local ui_obj = getglobal(ui_name)
    local ui_height = ui_obj:GetHeight()
    ui_obj:SetPoint("top", plane_name, "top", 0, totalHeight)
    if ui_obj:IsShownSelf() then
      totalHeight = totalHeight + y + ui_height
    end
  end
  self.view:SetCommentPlaneHight(totalHeight)
  if getglobal("ArchiveInfoFrameExBodyLeftMainCommentContent"):IsShown() then
    self.view:CommentPlaneUpdate(totalHeight)
  end
  for k, v in ipairs(t_ConnoisseurCommentList) do
    local slot = "1" .. k
    self:StandReport("48", "MINI_MAP_Comment_1", "PersonInformation", "view", {slot = slot})
    self:StandReport("48", "MINI_MAP_Comment_1", "CommentCard", "view", {slot = slot})
    self:StandReport("48", "MINI_MAP_Comment_1", "CommentLike", "view", {slot = slot})
    self:StandReport("48", "MINI_MAP_Comment_1", "CommentDislike", "view", {slot = slot})
  end
  for k, v in ipairs(t_GoodCommentList) do
    local slot = "2" .. k
    self:StandReport("48", "MINI_MAP_Comment_1", "PersonInformation", "view", {slot = slot})
    self:StandReport("48", "MINI_MAP_Comment_1", "CommentCard", "view", {slot = slot})
    self:StandReport("48", "MINI_MAP_Comment_1", "CommentLike", "view", {slot = slot})
    self:StandReport("48", "MINI_MAP_Comment_1", "CommentDislike", "view", {slot = slot})
  end
  for k, v in ipairs(t_CommentList) do
    local slot = "3" .. k
    self:StandReport("48", "MINI_MAP_Comment_1", "PersonInformation", "view", {slot = slot})
    self:StandReport("48", "MINI_MAP_Comment_1", "CommentCard", "view", {slot = slot})
    self:StandReport("48", "MINI_MAP_Comment_1", "CommentLike", "view", {slot = slot})
    self:StandReport("48", "MINI_MAP_Comment_1", "CommentDislike", "view", {slot = slot})
  end
end

function ArchiveInfoFrameExCtrl:MiniWorksDeleteCommentInHistory(commentList)
  local MiniWorksMapShare_CurrentWid = GetMiniWorksInfo("MiniWorksMapShare_CurrentWid")
  if commentList and 0 < #commentList and t_DeleteCommentHistory and 0 < #t_DeleteCommentHistory then
    Log("t_DeleteCommentHistory = ")
    for i = #commentList, 1, -1 do
      local uin = commentList[i].uin
      local owid = MiniWorksMapShare_CurrentWid
      Log("i = " .. i .. ", uin = " .. uin)
      for j = 1, #t_DeleteCommentHistory do
        if uin == t_DeleteCommentHistory[j].uin and owid == t_DeleteCommentHistory[j].owid then
          Log("Delete Comment Is: owid = " .. owid .. ", uin = " .. uin)
          table.remove(commentList, i)
          break
        end
      end
    end
  end
end

function ArchiveInfoFrameExCtrl:ArchiveInfoFrameCommentBtn_OnClick()
  local ArchiveWorldDesc = self.model:GetArchiveWorldDesc()
  ArchiveWorldDescWorldId = ArchiveWorldDesc.worldid
  local CurArchiveMap = self.model:GetCurArchiveMap()
  local CurArchiveConnoisseurUin = self.model:GetCurArchiveConnoisseurUin()
  if IsStandAloneMode() then
    return
  end
  if ArchiveWorldDesc.open ~= 1 and ArchiveWorldDesc.open ~= 2 and ArchiveWorldDesc.realowneruin == ArchiveWorldDesc.owneruin then
    ShowGameTips(GetS(766), 3)
    return
  end
  local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(ArchiveWorldDesc.fromowid)
  if mapIsBreakLaw == 1 then
    ShowGameTips(GetS(10565), 3)
    return
  elseif mapIsBreakLaw == 2 then
    ShowGameTips(GetS(3636), 3)
    return
  end
  if getglobal("ArchiveInfoFrameComment"):IsShown() then
    return
  end
  local owid = 0
  if ArchiveWorldDesc.realowneruin == ArchiveWorldDesc.owneruin then
    owid = ArchiveWorldDesc.worldid
  else
    owid = ArchiveWorldDesc.fromowid
  end
  t_CommentList = {}
  CurCommentTime = 0
  local rank = 0
  local uin = 0
  if getglobal("ArchiveInfoFrameEx"):IsShown() and CurArchiveMap then
    rank = CurArchiveMap.rank
    uin = CurArchiveConnoisseurUin
  end
  self:RequestOwCommentList(owid, rank, uin)
end

function ArchiveInfoFrameExCtrl:RequestOwCommentList(owid, rank, uin)
  local wid_ = "w" .. owid
  if 10 <= #wid_ then
    local url = mapservice.getserver() .. "/miniw/map/?act=get_map_comment"
    url = url .. "&fn=w" .. owid
    if CurCommentTime > 0 then
      url = url .. "&co_time=" .. CurCommentTime
    else
      url = url .. "&top=1"
      if rank and (rank == 3 or rank == 2) then
        url = url .. "&expert=1"
        if uin and 0 < tonumber(uin) then
          url = url .. "&op_uin=" .. uin
        end
      end
    end
    url = UrlAddAuth(url)
    if IsMapDetailInfoShown() then
      ns_http.func.rpc(url, handler(self, self.RespNewMapInfoCommentList), nil, nil, true)
    else
      ns_http.func.rpc(url, handler(self, self.RespNewMapInfoCommentList), nil, nil, true)
    end
  end
  ShowLoadLoopFrame(true, "file:ArchiveInfoFrameExCtrl -- func:RequestOwCommentList")
end

function ArchiveInfoFrameExCtrl:MNGF_CommentTemplate_OnClick()
  local commentType = this:GetClientUserData(1)
  local clientID = this:GetClientID()
  local slot = commentType .. clientID
  self:StandReport("48", "MINI_MAP_Comment_1", "CommentCard", "click", {slot = slot})
  local t_CommentFuncData = Gett_CommentFuncData()
  local ArchiveWorldDesc = self.model:GetArchiveWorldDesc()
  ArchiveWorldDescWorldId = ArchiveWorldDesc.worldid
  local authUin = this:GetClientUserData(0)
  local reportBtn = getglobal("MiniWorksMapCommentBoxCommentFuncExReportBtn")
  local deleteBtn = getglobal("MiniWorksMapCommentBoxCommentFuncExDelBtn")
  local copyBtn = getglobal("MiniWorksMapCommentBoxCommentFuncExCopyBtn")
  local translateBtn = getglobal("MiniWorksMapCommentBoxCommentFuncExTranslateBtn")
  t_CommentFuncData.authUin = authUin
  t_CommentFuncData.commentObj = this
  if t_CommentFuncData.authUin == AccountManager:getUin() then
    getglobal("MiniWorksMapCommentBoxCommentFuncExReportBtnNormal"):SetGray(true)
    getglobal("MiniWorksMapCommentBoxCommentFuncExReportBtn"):Disable()
  else
    getglobal("MiniWorksMapCommentBoxCommentFuncExReportBtnNormal"):SetGray(false)
    getglobal("MiniWorksMapCommentBoxCommentFuncExReportBtn"):Enable()
  end
  if CheckMiniWorksArchiveInfoCommentState(authUin) == 1 then
    ShowGameTipsWithoutFilter(GetS(10573))
    return
  end
  if not ArchiveWorldDesc and isEnableNewLobby and isEnableNewLobby() then
    local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
    local worldInfo = AccountManager:findWorldDesc(worldid)
    ArchiveWorldDesc = worldInfo
    ArchiveWorldDescWorldId = ArchiveWorldDesc.worldid
  end
  if not (not CSOWorld:isGmCommandsEnabled() and (ArchiveWorldDesc.realowneruin ~= GetMyUin() or string.find(this:GetName(), "ConnoisseurComment"))) or getExpert().stat == 2 and authUin == GetMyUin() then
    getglobal("ArchiveInfoFrameExBodyLeftMainCommentContentMask"):Show()
    local uiName = this:GetName()
    getglobal("MiniWorksMapCommentBoxCommentFuncEx"):SetPoint("bottomright", uiName, "top", 130, 20)
    if if_open_google_translate_worker_shop() then
      t_CommentFuncData.authUin = authUin
      t_CommentFuncData.commentObj = this
      if string.find(this:GetName(), "ConnoisseurComment") then
        getglobal("MiniWorksMapCommentBoxCommentFuncEx"):SetClientUserData(0, 1)
      else
        getglobal("MiniWorksMapCommentBoxCommentFuncEx"):SetClientUserData(0, 0)
      end
      reportBtn:Show()
      deleteBtn:Show()
      copyBtn:SetAnchorOffset(25, 2)
      copyBtn:Show()
      translateBtn:Hide()
    else
      t_CommentFuncData.authUin = authUin
      t_CommentFuncData.commentObj = this
      if string.find(this:GetName(), "ConnoisseurComment") then
        getglobal("MiniWorksMapCommentBoxCommentFuncEx"):SetClientUserData(0, 1)
      else
        getglobal("MiniWorksMapCommentBoxCommentFuncEx"):SetClientUserData(0, 0)
      end
      reportBtn:Show()
      deleteBtn:Show()
      copyBtn:Show()
      translateBtn:Hide()
    end
    getglobal("MiniWorksMapCommentBoxCommentFuncEx"):Show()
  else
    local uiName = this:GetName()
    getglobal("MiniWorksMapCommentBoxCommentFuncEx"):SetPoint("bottomright", uiName, "top", 130, 20)
    getglobal("ArchiveInfoFrameExBodyLeftMainCommentContentMask"):Show()
    getglobal("MiniWorksMapCommentBoxCommentFuncEx"):Show()
    reportBtn:Show()
    if if_open_google_translate_worker_shop() then
      t_CommentFuncData.authUin = authUin
      t_CommentFuncData.commentObj = this
      deleteBtn:Hide()
      copyBtn:SetAnchorOffset(-150, 2)
      copyBtn:Show()
      translateBtn:Hide()
    else
      reportBtn:Show()
      deleteBtn:Hide()
      copyBtn:Show()
      translateBtn:Hide()
    end
  end
  self:StandReport("48", "MINI_MAP_Comment_1", "CommentReport", "view", {slot = slot})
  self:StandReport("48", "MINI_MAP_Comment_1", "CommentDuplicate", "view", {slot = slot})
  local childBtnList = {
    "MiniWorksMapCommentBoxCommentFuncExReportBtn",
    "MiniWorksMapCommentBoxCommentFuncExDelBtn",
    "MiniWorksMapCommentBoxCommentFuncExCopyBtn",
    "MiniWorksMapCommentBoxCommentFuncExTranslateBtn"
  }
  local index = 0
  local offsetX = 26
  for i = 1, #childBtnList do
    local btn = getglobal(childBtnList[i])
    if btn:IsShown() then
      btn:SetPoint("left", "MiniWorksMapCommentBoxCommentFuncEx", "left", offsetX, -16)
      index = index + 1
      offsetX = offsetX + btn:GetWidth() + 26
    end
  end
  getglobal("MiniWorksMapCommentBoxCommentFuncEx"):SetSize(offsetX, 114)
end

function ArchiveInfoFrameExCtrl:MiniWorksArchiveInfoFrameCommentMask_OnClick()
  getglobal("MiniWorksMapCommentBoxCommentFuncEx"):Hide()
end

function ArchiveInfoFrameExCtrl:MiniWorksArchiveInfoFrameCommentFunc_OnHide()
  getglobal("ArchiveInfoFrameExBodyLeftMainCommentContentMask"):Hide()
end

function ArchiveInfoFrameExCtrl:ReportBtn_OnClick()
  local t_CommentFuncData = Gett_CommentFuncData()
  getglobal("MiniWorksMapCommentBoxCommentFuncEx"):Hide()
  local comment_uin = t_CommentFuncData.authUin
  local CommentObj = t_CommentFuncData.commentObj
  Log("comment_uin = " .. comment_uin)
  local ArchiveWorldDesc = self.model:GetArchiveWorldDesc()
  if CommentObj and ArchiveWorldDesc then
    InformControl:AddInformInfo(104, comment_uin, CommentObj:GetClientString(), ArchiveWorldDesc.fromowid, GetS(10517) .. "#c1ec832" .. GetS(10558)):Enqueue()
  end
  local commentType = CommentObj:GetClientUserData(1)
  local clientID = CommentObj:GetClientID()
  local slot = commentType .. clientID
  self:StandReport("48", "MINI_MAP_Comment_1", "CommentReport", "click", {slot = slot})
end

function ArchiveInfoFrameExCtrl:DelBtn_OnClick()
  local t_CommentFuncData = Gett_CommentFuncData()
  local MiniWorksMapShare_CurrentWid = GetMiniWorksInfo("MiniWorksMapShare_CurrentWid")
  MessageBox(5, GetS(1333), function(btn)
    if btn == "left" then
      getglobal("MiniWorksMapCommentBoxCommentFuncEx"):Hide()
      local expert
      if getglobal("MiniWorksMapCommentBoxCommentFuncEx"):GetClientUserData(0) == 1 then
        expert = 1
      end
      local uin = AccountManager:getUin() or get_default_uin()
      local fn_wid = MiniWorksMapShare_CurrentWid
      local comment_uin = t_CommentFuncData.authUin
      local CommentObj = t_CommentFuncData.commentObj
      local url = mapservice.getserver() .. "/miniw/map/?act=rm_map_comment"
      url = url .. "&fn=" .. fn_wid
      url = url .. "&comment_uin=" .. comment_uin
      if expert then
        url = url .. "&expert=1"
      end
      url = UrlAddAuth(url)
      local auth2 = ""
      if CSOWorld:isGmCommandsEnabled() then
        auth2 = auth2 .. fn_wid .. "#miniw_op_907#" .. os.time() .. "#" .. uin
        Log("before md5 auth2 = " .. auth2)
        auth2 = gFunc_getmd5(auth2)
        url = url .. "&auth2=" .. auth2
      end
      Log("(MiniWorksCommentDeleteBtn_OnClick: url = )" .. url)
      ns_http.func.rpc(url, handler(self, self.MiniWorksRespDeleteComment), nil, nil, true)
      table.insert(t_DeleteCommentHistory, {owid = fn_wid, uin = comment_uin})
    end
  end)
end

function ArchiveInfoFrameExCtrl:MiniWorksCommentDeleteBtn_OnClick()
  local MiniWorksMapShare_CurrentWid = GetMiniWorksInfo("MiniWorksMapShare_CurrentWid")
  local uin = AccountManager:getUin() or get_default_uin()
  local fn_wid = MiniWorksMapShare_CurrentWid
  local comment_uin = this:GetParentFrame():GetClientUserData(0)
  local CommentObj = this:GetParentFrame()
  local url = mapservice.getserver() .. "/miniw/map/?act=rm_map_comment"
  url = url .. "&fn=" .. fn_wid
  url = url .. "&comment_uin=" .. comment_uin
  url = UrlAddAuth(url)
  local auth2 = ""
  if CSOWorld:isGmCommandsEnabled() then
    auth2 = auth2 .. fn_wid .. "#miniw_op_907#" .. os.time() .. "#" .. uin
    Log("before md5 auth2 = " .. auth2)
    auth2 = gFunc_getmd5(auth2)
    url = url .. "&auth2=" .. auth2
  end
  Log("(MiniWorksCommentDeleteBtn_OnClick: url = )" .. url)
  ns_http.func.rpc(url, handler(self, self.MiniWorksRespDeleteComment), nil, nil, true)
  table.insert(t_DeleteCommentHistory, {owid = fn_wid, uin = comment_uin})
end

function ArchiveInfoFrameExCtrl:MiniWorksRespDeleteComment(ret, userdata)
  Log("MiniWorksRespDeleteComment:")
  Log("ret:")
  if ret and ret.ret and ret.ret == 0 then
    self:MiniWorksDeleteCommentInHistory(t_ConnoisseurCommentList)
    self:MiniWorksDeleteCommentInHistory(t_GoodCommentList)
    self:MiniWorksDeleteCommentInHistory(t_CommentList)
    self:MiniWorksUpdateCommentInfoUI(t_CommentList, nil, false)
  end
end

function ArchiveInfoFrameExCtrl:CopyBtn_OnClick()
  local t_CommentFuncData = Gett_CommentFuncData()
  local comment_uin = t_CommentFuncData.authUin
  local CommentObj = t_CommentFuncData.commentObj
  self:StandReport("48", "MINI_MAP_Comment_1", "CommentDuplicate", "click")
  if t_CommentList and #t_CommentList > 0 then
    for i = 1, #t_CommentList do
      if t_CommentList[i].uin == comment_uin then
        local ContentText = string.gsub(t_CommentList[i].msg, "\n", " ")
        GetClientInfo():clickCopy(ContentText)
        ShowGameTips(GetS(739), 3)
        getglobal("MiniWorksMapCommentBoxCommentFuncEx"):Hide()
        return
      end
    end
  end
  if t_GoodCommentList and 0 < #t_GoodCommentList then
    for i = 1, #t_GoodCommentList do
      if t_GoodCommentList[i].uin == comment_uin then
        local ContentText = string.gsub(t_GoodCommentList[i].msg, "\n", " ")
        GetClientInfo():clickCopy(ContentText)
        ShowGameTips(GetS(739), 3)
        getglobal("MiniWorksMapCommentBoxCommentFuncEx"):Hide()
        return
      end
    end
  end
  if t_ConnoisseurCommentList and 0 < #t_ConnoisseurCommentList then
    for i = 1, #t_ConnoisseurCommentList do
      if t_ConnoisseurCommentList[i].uin == comment_uin then
        local ContentText = string.gsub(t_ConnoisseurCommentList[i].msg, "\n", " ")
        GetClientInfo():clickCopy(ContentText)
        ShowGameTips(GetS(739), 3)
        getglobal("MiniWorksMapCommentBoxCommentFuncEx"):Hide()
        return
      end
    end
  end
  getglobal("MiniWorksMapCommentBoxCommentFuncEx"):Hide()
  local commentType = CommentObj:GetClientUserData(1)
  local clientID = CommentObj:GetClientID()
  local slot = commentType .. clientID
  self:StandReport("48", "MINI_MAP_Comment_1", "CommentDuplicate", "click", {slot = slot})
end

function ArchiveInfoFrameExCtrl:TranslateBtn_OnClick()
  local t_CommentFuncData = Gett_CommentFuncData()
  local comment_uin = t_CommentFuncData.authUin
  local CommentObj = t_CommentFuncData.commentObj
  if t_CommentList and #t_CommentList > 0 then
    for i = 1, #t_CommentList do
      if t_CommentList[i].uin == comment_uin then
        if t_CommentList[i].translateText ~= nil and t_CommentList[i].translateText ~= "" then
          if t_CommentList[i].isShowTranslated then
            t_CommentList[i].isShowTranslated = false
            break
          end
          t_CommentList[i].isShowTranslated = true
          break
        end
        do
          local context = string.gsub(t_CommentList[i].msg, "\n", " ")
          local translateText = Google_Language_Translate(context, get_game_lang_str())
          if translateText ~= "" then
            t_CommentList[i].translateText = translateText
            t_CommentList[i].isShowTranslated = true
            break
          end
          ShowGameTips(GetS(2037), 3)
        end
        break
      end
    end
  end
  if t_GoodCommentList and 0 < #t_GoodCommentList then
    for i = 1, #t_GoodCommentList do
      if t_GoodCommentList[i].uin == comment_uin then
        if t_GoodCommentList[i].translateText ~= nil and t_GoodCommentList[i].translateText ~= "" then
          if t_GoodCommentList[i].isShowTranslated then
            t_GoodCommentList[i].isShowTranslated = false
            break
          end
          t_GoodCommentList[i].isShowTranslated = true
          break
        end
        do
          local context = string.gsub(t_GoodCommentList[i].msg, "\n", " ")
          local translateText = Google_Language_Translate(context, get_game_lang_str())
          if translateText ~= "" then
            t_GoodCommentList[i].translateText = translateText
            t_GoodCommentList[i].isShowTranslated = true
            break
          end
          ShowGameTips(GetS(2037), 3)
        end
        break
      end
    end
  end
  if t_ConnoisseurCommentList and 0 < #t_ConnoisseurCommentList then
    for i = 1, #t_ConnoisseurCommentList do
      if t_ConnoisseurCommentList[i].uin == comment_uin then
        if t_ConnoisseurCommentList[i].translateText ~= nil and t_ConnoisseurCommentList[i].translateText ~= "" then
          if t_ConnoisseurCommentList[i].isShowTranslated then
            t_ConnoisseurCommentList[i].isShowTranslated = false
            break
          end
          t_ConnoisseurCommentList[i].isShowTranslated = true
          break
        end
        do
          local context = string.gsub(t_ConnoisseurCommentList[i].msg, "\n", " ")
          local translateText = Google_Language_Translate(context, get_game_lang_str())
          if translateText ~= "" then
            t_ConnoisseurCommentList[i].translateText = translateText
            t_ConnoisseurCommentList[i].isShowTranslated = true
            break
          end
          ShowGameTips(GetS(2037), 3)
        end
        break
      end
    end
  end
  self:MiniWorksUpdateCommentInfoUI(t_CommentList, nil, false)
  getglobal("MiniWorksMapCommentBoxCommentFuncEx"):Hide()
end

function ArchiveInfoFrameExCtrl:Name_OnClick()
  if AccountManager:isFreeze() then
    ShowGameTips(GetS(762), 3)
    return
  end
  local uin = this:GetParentFrame():GetClientUserData(0)
  if uin == AccountManager:getUin() then
    ShowGameTips(GetS(775), 3)
    return
  end
  if getglobal("MiniWorksFrame"):IsShown() then
    MiniWorksFrameCloseBtn_OnClick()
    GetInst("UIManager"):Close(self.define.uiName)
  end
  OpenNewPlayerCenter(uin)
  SearchWatchUin = uin
  local playerCenterLevel = getglobal("PlayerExhibitionCenter"):GetFrameLevel()
  getglobal("RoomFrame"):SetFrameLevel(playerCenterLevel - 1)
  getglobal("ArchiveInfoFrameEx"):SetFrameLevel(playerCenterLevel - 1)
  MiniWorksTopicDetailSetLevel()
  local parent = this:GetParentFrame()
  local commentType = parent:GetClientUserData(1)
  local clientID = parent:GetClientID()
  local slot = commentType .. clientID
  self:StandReport("48", "MINI_MAP_Comment_1", "PersonInformation", "click", {slot = slot})
end

function ArchiveInfoFrameExCtrl:MiniWorksReqPrizeMap(uin, fn_wid, comment_uin, CommentObj, dc)
  if uin and fn_wid and comment_uin then
    local url = mapservice.getserver() .. "/miniw/map/?act=prize_map_comment"
    url = url .. "&fn=" .. fn_wid
    url = url .. "&comment_uin=" .. comment_uin
    url = url .. "&dc=" .. dc
    if string.find(CommentObj:GetName(), "ConnoisseurComment") then
      url = url .. "&expert=1"
    end
    url = UrlAddAuth(url)
    Log("(:MiniWorksReqPrizeMap, url = )" .. url)
    if dc and dc == 1 then
      if get_prize_comment_history(fn_wid, comment_uin) then
        Log("Have Prized! Can`t Prize Again!")
        return
      end
    else
      if dc and dc == 2 and get_prize_comment_history(fn_wid, comment_uin, 1) then
        Log("Have Tread! Can`t Tread Again!")
        return
      else
      end
    end
    local userdata = {
      wid = fn_wid,
      comment_uin = comment_uin,
      _CommentObj = CommentObj,
      _dc = dc
    }
    ns_http.func.rpc(url, MiniWorksRespPrizeMap, userdata, nil, true)
  end
end

function ArchiveInfoFrameExCtrl:MiniWorksCommentPrizeBtn_OnClick()
  local MiniWorksMapShare_CurrentWid = GetMiniWorksInfo("MiniWorksMapShare_CurrentWid")
  local MiniWorksMapShare_CurrentMap = self.model:GetMiniWorksMapShare_CurrentMap()
  if ns_data.IsGameFunctionProhibited("mc", 10583, 10584) then
    return
  end
  local map = MiniWorksMapShare_CurrentMap
  if map and map.black_stat and (map.black_stat == 1 or map.black_stat == 2) then
    ShowGameTipsWithoutFilter(GetS(10570))
    return
  end
  local uin = AccountManager:getUin()
  local fn_wid = MiniWorksMapShare_CurrentWid
  local comment_uin = this:GetParentFrame():GetClientUserData(0)
  local CommentObj = this:GetParentFrame()
  if CheckMiniWorksArchiveInfoCommentState(comment_uin) ~= 0 then
    ShowGameTipsWithoutFilter(GetS(10573))
    return
  end
  self:MiniWorksReqPrizeMap(uin, fn_wid, comment_uin, CommentObj, 1)
  local parent = this:GetParentFrame()
  local commentType = parent:GetClientUserData(1)
  local clientID = parent:GetClientID()
  local slot = commentType .. clientID
  self:StandReport("48", "MINI_MAP_Comment_1", "CommentLike", "click", {slot = slot})
end

function ArchiveInfoFrameExCtrl:MiniWorksCommentTreadBtn_OnClick()
  local MiniWorksMapShare_CurrentWid = GetMiniWorksInfo("MiniWorksMapShare_CurrentWid")
  local MiniWorksMapShare_CurrentMap = self.model:GetMiniWorksMapShare_CurrentMap()
  if ns_data.IsGameFunctionProhibited("mc", 10583, 10584) then
    return
  end
  local map = MiniWorksMapShare_CurrentMap
  if map and map.black_stat and (map.black_stat == 1 or map.black_stat == 2) then
    ShowGameTipsWithoutFilter(GetS(10570))
    return
  end
  local uin = AccountManager:getUin()
  local fn_wid = MiniWorksMapShare_CurrentWid
  local comment_uin = this:GetParentFrame():GetClientUserData(0)
  local CommentObj = this:GetParentFrame()
  if CheckMiniWorksArchiveInfoCommentState(comment_uin) ~= 0 then
    ShowGameTipsWithoutFilter(GetS(10573))
    return
  end
  self:MiniWorksReqPrizeMap(uin, fn_wid, comment_uin, CommentObj, 2)
  local parent = this:GetParentFrame()
  local commentType = parent:GetClientUserData(1)
  local clientID = parent:GetClientID()
  local slot = commentType .. clientID
  self:StandReport("48", "MINI_MAP_Comment_1", "CommentDislike", "click", {slot = slot})
end

function ArchiveInfoFrameExCtrl:UpdateWorksArchiveInfoReward()
  local ArchiveWorldDesc = self.model:GetArchiveWorldDesc()
  ArchiveWorldDescWorldId = ArchiveWorldDesc.worldid
  local state = MapRewardClass:GetRewardState(ArchiveWorldDesc.worldid)
  local rewardBtn = getglobal("ArchiveInfoFrameExBodyRightRewardBtn")
  local rewardBtnIcon = getglobal("ArchiveInfoFrameExBodyRightRewardBtnIcon")
  if ArchiveWorldDesc.realowneruin ~= AccountManager:getUin() then
    getglobal("ArchiveInfoFrameExBodyRightRewardBtn"):Enable()
    if state == 0 then
      rewardBtnIcon:SetTexUV("icon_reward_n.png")
    elseif state == 1 then
      rewardBtnIcon:SetTexUV("icon_reward_h.png")
    else
      if state == 2 then
        getglobal("ArchiveInfoFrameExBodyRightRewardBtn"):Disable()
        getglobal("ArchiveInfoFrameExBodyRightRewardBtn"):SetGray(false)
      else
      end
    end
  end
  if MapRewardClass:GetMapTotlaScore() then
    local score_str = self.view:GetCountStr(MapRewardClass:GetMapTotlaScore())
    if score_str then
      getglobal("ArchiveInfoFrameExBodyRightRewardBtnNum"):SetText(score_str)
    else
      getglobal("ArchiveInfoFrameExBodyRightRewardBtnNum"):SetText(GetS(21780))
    end
    getglobal("ArchiveInfoFrameExBodyRightRewardBtnIcon"):Show()
    getglobal("ArchiveInfoFrameExBodyRightRewardBtnNum"):Show()
  end
  if not MapRewardClass:IsOpen() then
    getglobal("ArchiveInfoFrameExBodyRightRewardBtn"):Disable()
    getglobal("ArchiveInfoFrameExBodyRightRewardBtn"):SetGray(true)
  end
end

function ArchiveInfoFrameExCtrl:ExpandBtnClicked()
  self.view:ToggleExpandFrame()
  self:StandReport("48", "MINI_MAP_DETAIL_1", "More", "click")
  if self.view.widget.ExpandFrame:IsShown() then
    local ArchiveWorldDesc = self.model:GetArchiveWorldDesc()
    ArchiveWorldDescWorldId = ArchiveWorldDesc.worldid
    local cid = ArchiveWorldDesc and ArchiveWorldDesc.fromowid and tostring(ArchiveWorldDesc.fromowid) or "0"
    self:StandReport("48", "MINI_MAP_MORE", "MapReport", "view", {cid = cid})
    self:StandReport("48", "MINI_MAP_MORE", "MapShare", "view", {cid = cid})
  end
end

function ArchiveInfoFrameExCtrl:ShareBtnClicked()
  local MiniWorksMapShare_CurrentWid = GetMiniWorksInfo("MiniWorksMapShare_CurrentWid")
  local MiniWorksMapShare_CurrentUserUin = GetMiniWorksInfo("MiniWorksMapShare_CurrentUserUin")
  local MiniWorksMapShare_CurrentMap = GetMiniWorksInfo("MiniWorksMapShare_CurrentMap")
  self:StandReport("48", "MINI_MAP_MORE", "MapShare", "click", {cid = MiniWorksMapShare_CurrentWid})
  standReportEvent("9702", "SHAREBOX_MAP", "Detailshare", "click")
  
  local function share()
    Log("MiniWorksMapShare_CurrentUserUin\239\188\154" .. MiniWorksMapShare_CurrentUserUin)
    if AccountManager:getUin() == MiniWorksMapShare_CurrentUserUin then
      SetShareScene("map|1")
    else
      SetShareScene("map|2")
    end
    local worldDesc = AccountManager:findWorldDesc(MiniWorksMapShare_CurrentWid)
    local map = MiniWorksMapShare_CurrentMap
    local pic_name = map.download_thumb_md5 .. ".png_"
    if type(map.download_thumb_url) == "string" and #map.download_thumb_url >= 10 then
      pic_name = ns_advert.func.trimUrlFile(map.download_thumb_url) .. "_"
    end
    local imgPath = GetClientInfo():getDataDir() .. "data/http/thumbs/" .. pic_name
    local mapName = map.name or ""
    local myNickName = AccountManager:getNickName() or ""
    local title = GetS(50205, myNickName, mapName)
    local content = GetS(50209)
    local params = {
      campaign = ShareScene.MapDesc,
      map_id = map.owid,
      share_uin = AccountManager:getUin() or 0,
      source = "QRcode"
    }
    local url = ""
    if GetInst("MiniUIManager"):IsShown("activityWholeCreateVoteAutoGen") then
      title = string.format(GetS(55241), map.author_name)
      content = string.format(GetS(55241), map.author_name)
      local shareParam = {}
      shareParam.mapId = params.map_id
      shareParam.sourceType = FxType
      local mgr = ClassList.activityWholeCreateMgr:GetInst()
      url = mgr:GetShareUrl(shareParam)
    else
      url = ShareInterface.getFullShareUrl(ShareScene.MapDesc, title, content, params)
    end
    
    local function callback(tRet)
      if tRet.success and tRet.data and tRet.data.shortAddress then
        t_share_data.url = tRet.data.shortAddress
        if GetInst("MiniUIManager"):GetCtrl("MapDescShare") then
          GetInst("MiniUIManager"):GetCtrl("MapDescShare"):setQrCodeUrl(t_share_data.url)
        end
      end
    end
    
    ShareInterface.getShortLink(url, callback)
    local tShareParams = {}
    tShareParams.shareType = t_share_data.ShareType.MAP
    tShareParams.fromowid = MiniWorksMapShare_CurrentWid
    t_share_data:SetMiniShareParameters(tShareParams)
    if worldDesc == nil then
      worldDesc = CreateWorldDescFromMap(map)
    end
    if ArchiveWorldDesc == nil and worldDesc then
      ArchiveWorldDesc = worldDesc
    end
    local para = {}
    para.BackIco = ""
    para.mapid = map.name
    para.author = map.author_name
    para.authorid = getShortUin(map.author_uin)
    para.map = map
    if GetInst("MiniUIManager"):IsShown("activityWholeCreateVoteAutoGen") then
      para.wholeCreateParam = {
        bottomDesc = string.format(GetS(55245), para.map.name, para.map.author_name),
        title = string.format(GetS(55241), para.map.author_name)
      }
    end
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common",
      "miniui/miniworld/c_miniwork",
      "miniui/miniworld/c_minilobby"
    })
    GetInst("MiniUIManager"):OpenUI("MapDescShare", "miniui/miniworld/share", "MapDescShareAutoGen", para)
    ShareToDynamic:SetActionParameter(25, map.owid)
    SetShareData(imgPath, url, title, content)
    t_share_data.longurl = url
    t_share_data.shareScene = ShareScene.MapDesc
    t_share_data.socialParams = params
    standReportEvent("48", "MINI_MAP_DETAIL_1", "ShareButton", "click")
    NewBattlePassEventOnTrigger("share")
    WWW_ma_press_share(content)
  end
  
  local worldDesc = AccountManager:findWorldDesc(MiniWorksMapShare_CurrentWid)
  if worldDesc then
    local mapOwnerUin = AccountManager:findWorldDesc(MiniWorksMapShare_CurrentWid).owneruin
    local selfUin = AccountManager:getUin()
    if mapOwnerUin == selfUin then
      if ShareArchiveInfoFrameCanShare(true, GetS(344)) then
        share()
      end
    else
      share()
    end
  else
    share()
  end
end

function ArchiveInfoFrameExCtrl:ReportBtnClicked()
  local ArchiveWorldDesc = self.model:GetArchiveWorldDesc()
  ArchiveWorldDescWorldId = ArchiveWorldDesc.worldid
  local cid = ArchiveWorldDesc and ArchiveWorldDesc.fromowid and tostring(ArchiveWorldDesc.fromowid) or "0"
  self:StandReport("48", "MINI_MAP_MORE", "MapReport", "click", {cid = cid})
  if ArchiveWorldDesc == nil then
    return
  end
  local uin = ArchiveWorldDesc.realowneruin
  local nickname = ArchiveWorldDesc.realNickName
  local wid = ArchiveWorldDesc.fromowid
  local shieldList = getkv("MapShield") or {}
  local shieldInfo = {}
  shieldInfo.type = type
  shieldInfo.value = wid
  shieldInfo.reason = GetS(55046)
  table.insert(shieldList, 1, shieldInfo)
  standReportEvent(42, "REPORT_CENTER", "map_dislike", "click", {cid = wid})
  setkv("MapShield", shieldList)
  InformControl:AddInformInfo(101, uin, nickname, wid, GetS(10517) .. "#c1ec832" .. GetS(10556)):Enqueue()
end

function ArchiveInfoFrameExCtrl:IsShowCommentBtn()
  local ArchiveWorldDesc = self.model:GetArchiveWorldDesc()
  if ArchiveWorldDesc and AccountManager:getUin() == ArchiveWorldDesc.realowneruin then
    standReportEvent("48", "MINI_MAP_NEW_Control", "-", "view", {
      cid = tostring(ArchiveWorldDesc.worldid)
    })
    getglobal("ArchiveInfoFrameExBodyRightExpandReportBtn"):Hide()
    local worldId = ArchiveWorldDesc.worldid
    local cStatus = GetInst("CommentSystemService"):GetCommentStatus(worldId)
    if cStatus == 2 or cStatus == 4 then
      local btnName = "ArchiveInfoFrameExBodyRightExpandOpenCommentBtn"
      if cStatus == 2 then
        getglobal(btnName):Enable(false)
      else
        getglobal(btnName):SetDisableState()
        getglobal(btnName .. "Normal"):SetGray(true)
      end
      getglobal("ArchiveInfoFrameExBodyRightExpandOpenCommentBtn"):Show()
      getglobal("ArchiveInfoFrameExBodyRightExpandCloseCommentBtn"):Hide()
      standReportEvent("48", "MINI_MAP_NEW_Control", "OpenArea", "view", {
        cid = tostring(ArchiveWorldDesc.worldid)
      })
    else
      getglobal("ArchiveInfoFrameExBodyRightExpandOpenCommentBtn"):Hide()
      getglobal("ArchiveInfoFrameExBodyRightExpandCloseCommentBtn"):Show()
      standReportEvent("48", "MINI_MAP_NEW_Control", "CloseArea", "view", {
        cid = tostring(ArchiveWorldDesc.worldid)
      })
    end
  else
    getglobal("ArchiveInfoFrameExBodyRightExpandReportBtn"):Show()
    getglobal("ArchiveInfoFrameExBodyRightExpandOpenCommentBtn"):Hide()
    getglobal("ArchiveInfoFrameExBodyRightExpandCloseCommentBtn"):Hide()
  end
end

function ArchiveInfoFrameExCtrl:OpenCommentClicked()
  local ArchiveWorldDesc = self.model:GetArchiveWorldDesc()
  if ArchiveWorldDesc then
    standReportEvent("48", "MINI_MAP_NEW_Control", "OpenArea", "click", {
      cid = tostring(ArchiveWorldDesc.worldid)
    })
    GetInst("CommentSystemService"):ReqOpenComment(ArchiveWorldDesc.worldid, ArchiveWorldDesc.realowneruin, ArchiveWorldDesc.worldname, function(cbData)
      if cbData and cbData.ret == 0 then
        self.view:ShowExpandFrame(false)
        getglobal("ArchiveInfoFrameExBodyRightExpandOpenCommentBtn"):Hide()
        getglobal("ArchiveInfoFrameExBodyRightExpandCloseCommentBtn"):Show()
        local mapDetailInfo = GetInst("UIManager"):GetCtrl("MapDetailInfo")
        if mapDetailInfo then
          mapDetailInfo:ReqCommentInfo(ArchiveWorldDesc.worldid)
        end
        local ctrl = GetInst("MiniUIManager"):GetCtrl("MapComment")
        if ctrl then
          ctrl:Refresh()
        end
      end
    end)
  end
end

function ArchiveInfoFrameExCtrl:CloseCommentClicked()
  local ArchiveWorldDesc = self.model:GetArchiveWorldDesc()
  if ArchiveWorldDesc then
    standReportEvent("48", "MINI_MAP_NEW_Control", "CloseArea", "click", {
      cid = tostring(ArchiveWorldDesc.worldid)
    })
  end
  
  local function cancelBtnCb()
    GetInst("MINIUIMessageBox"):HideMessageBox()
  end
  
  local function closeBtnCb()
    if ArchiveWorldDesc then
      standReportEvent("48", "MINI_MAP_NEW_Control", "CloseAreaOK", "click", {
        cid = tostring(ArchiveWorldDesc.worldid)
      })
      GetInst("CommentSystemService"):ReqCloseComment(ArchiveWorldDesc.worldid, ArchiveWorldDesc.realowneruin, ArchiveWorldDesc.worldname, function(cbData)
        if cbData and cbData.ret == 0 then
          self.view:ShowExpandFrame(false)
          getglobal("ArchiveInfoFrameExBodyRightExpandOpenCommentBtn"):Show()
          getglobal("ArchiveInfoFrameExBodyRightExpandCloseCommentBtn"):Hide()
          local ctrl = GetInst("MiniUIManager"):GetCtrl("MapComment")
          if ctrl then
            ctrl:ShowStateUI(2)
          end
          local mapDetailInfo = GetInst("UIManager"):GetCtrl("MapDetailInfo")
          if mapDetailInfo then
            mapDetailInfo:RefreshCommentCount(0)
          end
        end
      end)
    end
    GetInst("MINIUIMessageBox"):HideMessageBox()
  end
  
  if ArchiveWorldDesc then
    standReportEvent("48", "MINI_MAP_NEW_Control", "CloseAreaOK", "view", {
      cid = tostring(ArchiveWorldDesc.worldid)
    })
  end
  local btnTitles = {
    GetS(29005),
    GetS(970)
  }
  GetInst("MINIUIMessageBox"):ShowMessageBox(2, "", GetS(29004), btnTitles, self, {closeBtnCb, cancelBtnCb})
end

function ArchiveInfoFrameExCtrl:TakeBtnClicked(index)
  self:StandReport("48", "MINI_MAP_DETAIL_1", "Subscribe", "click")
  local ArchiveWorldDesc = self.model:GetArchiveWorldDesc()
  ArchiveWorldDescWorldId = ArchiveWorldDesc.worldid
  local uin = getShortUin(ArchiveWorldDesc.realowneruin)
  TakeOrCancleSubscribeCommonHandle(index, uin)
end

function ArchiveInfoFrameExCtrl:CollectBtnClicked()
  local CurArchiveMap = self.model:GetCurArchiveMap()
  local cid = CurArchiveMap and CurArchiveMap.owid and tostring(CurArchiveMap.owid) or 0
  if (getglobal("MiniWorksFrame"):IsShown() or getglobal("ArchiveInfoFrameEx"):IsShown()) and CurArchiveMap then
    if IsMapCollected(CurArchiveMap.owid) then
      ReqRemoveCollectMap(CurArchiveMap)
      self:StandReport("48", "MINI_MAP_DETAIL_1", "MapCollect", "click", {cid = cid, standby1 = 2})
    else
      ReqAddCollectMap(CurArchiveMap)
      self:StandReport("48", "MINI_MAP_DETAIL_1", "MapCollect", "click", {cid = cid, standby1 = 1})
      ReportEventToAppsFlyer("48", "MINI_MAP_DETAIL_1", "MapCollect", "click", "MapID", cid)
    end
  end
  if getglobal("ExhibitionMapFrame"):IsShown() and CurArchiveMap then
    if IsMapCollected(CurArchiveMap.owid) then
      if t_exhibition.isHost then
        t_exhibitionMap.cancelCollect()
      end
      ReqRemoveCollectMap(CurArchiveMap)
      HideMapDetailInfo()
    else
      ReqAddCollectMap(CurArchiveMap)
      HideMapDetailInfo()
    end
  end
end

function ArchiveInfoFrameExCtrl:UpdateArchiveInfoCollectBtnState(isCollect, count)
  self.view:UpdateCollectBtnState(isCollect, count)
  if isCollect then
    threadpool:work(function()
      GetInst("UserTaskInterface"):UserTaskEventReport("MapCollect", 1)
    end)
  end
end

function ArchiveInfoFrameExCtrl:UpdateArchiveInfoLickBtnState(isLick, isDislike, like_count, dislike_count)
  if isLick and not isDislike then
    if self.model:GetLike() then
      self.view:UpdateLickBtnState(false, isDislike, like_count, dislike_count)
      self.model:SetLike(false)
    else
      self.view:UpdateLickBtnState(true, isDislike, like_count, dislike_count)
      self.model:SetLike(true)
    end
  elseif not isLick and isDislike then
    if self.model:GetDislike() then
      self.view:UpdateLickBtnState(isLick, false, like_count, dislike_count)
      self.model:SetDislike(false)
    else
      self.view:UpdateLickBtnState(isLick, true, like_count, dislike_count)
      self.model:SetDislike(true)
    end
  end
end

function ArchiveInfoFrameExCtrl:AddLikeMap(like_count, dislike_count)
  self.view:AddLikeMap(like_count, dislike_count)
  self.model:SetLike(true)
  if self.model:GetDislike() then
    self.view:CancelDislikeMap(like_count, dislike_count)
    self.model:SetDislike(false)
  end
end

function ArchiveInfoFrameExCtrl:CancelLikeMap(like_count, dislike_count)
  self.view:CancelLikeMap(like_count, dislike_count)
  self.model:SetLike(false)
end

function ArchiveInfoFrameExCtrl:AddDislikeMap(like_count, dislike_count)
  self.view:AddDislikeMap(like_count, dislike_count)
  self.model:SetDislike(true)
  if self.model:GetLike() then
    self.view:CancelLikeMap(like_count, dislike_count)
    self.model:SetLike(false)
  end
end

function ArchiveInfoFrameExCtrl:CancelDislikeMap(like_count, dislike_count)
  self.view:CancelDislikeMap(like_count, dislike_count)
  self.model:SetDislike(false)
end

function ArchiveInfoFrameExCtrl:UpdataShareCountMap(share_count)
  self.view:UpdataShareCountMap(share_count)
end

function ArchiveInfoFrameExCtrl:InitArchiveInfoLikeBtnIconState(isLick, isDislike)
  self.view:InitArchiveInfoLikeBtnIconState(isLick, isDislike)
  self.model:SetLike(isLick)
  self.model:SetDislike(isDislike)
end

function ArchiveInfoFrameExCtrl:UpdateLikeState(isLick, isDislike)
  self.model:SetLike(isLick)
  self.model:SetDislike(isDislike)
end

function ArchiveInfoFrameExCtrl:LikeBtnClicked()
  local CurArchiveMap = self.model:GetCurArchiveMap()
  local cid = CurArchiveMap and CurArchiveMap.owid and tostring(CurArchiveMap.owid) or 0
  if (getglobal("MiniWorksFrame"):IsShown() or getglobal("ArchiveInfoFrameEx"):IsShown()) and CurArchiveMap then
    if not self.model:GetLike() then
      if not self.model:GetDislike() then
        ReqAddLikeMap(CurArchiveMap)
      else
        ReqAddLikeMap(CurArchiveMap)
      end
      standReportEvent("48", "MINI_MAP_DETAIL_1", "Like", "click", {standby2 = 1})
    else
      ReqCancelLikeMap(CurArchiveMap)
      standReportEvent("48", "MINI_MAP_DETAIL_1", "Like", "click", {standby2 = 2})
    end
  end
end

function ArchiveInfoFrameExCtrl:DislikeBtnClicked()
  local CurArchiveMap = self.model:GetCurArchiveMap()
  local cid = CurArchiveMap and CurArchiveMap.owid and tostring(CurArchiveMap.owid) or 0
  if (getglobal("MiniWorksFrame"):IsShown() or getglobal("ArchiveInfoFrameEx"):IsShown()) and CurArchiveMap then
    if not self.model:GetDislike() then
      if not self.model:GetLike() then
        ReqAddDislikeMap(CurArchiveMap)
      else
        ReqAddDislikeMap(CurArchiveMap)
      end
      standReportEvent("48", "MINI_MAP_DETAIL_1", "Dislike", "click", {standby2 = 1})
    else
      ReqCancelDislikeMap(CurArchiveMap)
      standReportEvent("48", "MINI_MAP_DETAIL_1", "Dislike", "click", {standby2 = 2})
    end
  end
end

function ArchiveInfoFrameExCtrl:ShareSuccess()
  local CurArchiveMap = self.model:GetCurArchiveMap()
  if (getglobal("MiniWorksFrame"):IsShown() or getglobal("ArchiveInfoFrameEx"):IsShown()) and CurArchiveMap then
    ReqShareCountMap(CurArchiveMap)
  end
end

function ArchiveInfoFrameExCtrl:FuncBtnClicked()
  standReportHomePageEnterGameParam = false
  local CurArchiveMap = self.model:GetCurArchiveMap()
  local CurArchiveMapOptions = self.model:GetCurArchiveMapOptions()
  if getglobal("ArchiveInfoFrameEx"):IsShown() and CurArchiveMap then
    if setReportParamsCache then
      setReportParamsCache("10001", "CONTENT_PAGE_1_MORE", "game_detail_single", g_stat_game_src.single_from_lobby_new)
    end
    if GetInst("MiniUIGuideMgr"):IsU1GuideRunning() and getglobal("RoomFrame"):IsShown() then
      GetInst("MiniUIGuideMgr"):SetEntrance(EEntrance.Multi_to_MultiGame)
    end
    local funcBtnUi = getglobal("ArchiveInfoFrameExBodyRightFuncBtn")
    MapFuncBtn_OnClick(funcBtnUi, CurArchiveMap, CurArchiveMapOptions, "ArchiveInfoFrameEx")
  end
end

function ArchiveInfoFrameExCtrl:FilterRoomBtnClicked()
  local ArchiveWorldDesc = self.model:GetArchiveWorldDesc()
  ArchiveWorldDescWorldId = ArchiveWorldDesc.worldid
  self:StandReport("48", "MINI_MAP_DETAIL_1", "OnlineRoom", "click", {
    cid = ArchiveWorldDesc.worldid
  })
  if getglobal("ShopSkinDisplay"):IsShown() then
    GetInst("UIManager"):GetCtrl("ShopSkinDisplay"):CloseBtnClicked()
  end
  if getglobal("Shop"):IsShown() then
    GetInst("UIManager"):GetCtrl("Shop"):CloseBtnClicked()
  end
  appendReportInfo = nil
  if self.model:GetIncomingParam() then
    appendReportInfo = self.model:GetIncomingParam().AppendReportInfo
  end
  ArchiveInfoFrameTopFilterRoomOWBtn_OnClick(true, appendReportInfo)
end

function ArchiveInfoFrameExCtrl:FasterEnterBtnClicked(isBanReport)
  local ArchiveWorldDesc = self.model:GetArchiveWorldDesc()
  standReportEvent("48", "MINI_MAP_DETAIL_1", "Multiplayer", "click", {
    standby1 = ArchiveWorldDesc.worldid,
    standby4 = GetCloudServerZone()
  })
  local mapInfo = self.model:GetCurArchiveMap()
  local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(mapInfo.owid)
  if mapIsBreakLaw == 1 then
    ShowGameTips(GetS(10561), 3)
    return
  elseif mapIsBreakLaw == 2 then
    ShowGameTips(GetS(3632), 3)
    return
  end
  if getglobal("MiniWorksFrame"):IsShown() then
    SetIsMiniWorksGotoCenter(true)
  elseif getglobal("PlayerExhibitionCenter"):IsShown() then
    SetIsPlayercenterEnter(true)
  elseif IsLobbyShown() then
    SetIsLocalMap(true)
  end
  if IsUIFrameShown("FriendFrame") then
    getglobal("FriendFrame"):Hide()
  end
  if IsUIFrameShown("MiniWorksPopups") then
    GetInst("UIManager"):Close("MiniWorksPopups")
  end
  if getglobal("ActivityMainFrame"):IsShown() and ActivityMainCtrl then
    ActivityMainCtrl:AntiActive()
  end
  local map = GetMiniWorksInfo("MiniWorksMapShare_CurrentMap")
  local canPlay = CheckMapVersionIsValid(map)
  if canPlay == false then
    return false
  end
  local worldInfo = AccountManager:findWorldDesc(mapInfo.owid)
  if worldInfo then
    local isDown = IsDownloadMap(worldInfo)
    if worldInfo and not isDown and (worldInfo.open == 0 or worldInfo.open == 2) then
      ShowGameTips(GetS(10641))
      return false
    end
  else
    local isDown = IsDownloadMap(map)
    if not isDown and (map.open == 0 or map.open == 2) then
      ShowGameTips(GetS(10641))
      return false
    end
  end
  SetIsStartOnlineEnter(true)
  SetEnterFromArchiveInfoFrame(true)
  if setReportParamsCache then
    print("\230\184\184\230\136\143\232\161\140\228\184\186\229\159\139\231\130\185>>[ArchiveInfoFrameExCtrl:FasterEnterBtnClicked]")
    setReportParamsCache("10001", "CONTENT_PAGE_1_MORE", "game_detail_play", g_stat_game_src.multi_join_from_lobby_detail_new, {
      worldtype = map.worldtype,
      gameLabel = map.label,
      open = map.open,
      owneruin = map.author_uin,
      worldid = map.owid,
      cid = map.owid
    })
  end
  if GetInst("MiniUIGuideMgr"):IsU1GuideRunning() and getglobal("RoomFrame"):IsShown() then
    GetInst("MiniUIGuideMgr"):SetEntrance(EEntrance.Multi_to_MultiGame)
  end
  local result = NewFastEnterFunc(map.owid)
  if result then
    return
  end
  local isNormalMap = false
  local worldType = map.label
  if worldType == 2 or worldType == 3 then
    isNormalMap = true
  end
  if IsEnterFromCloudServer() and not isNormalMap then
    InsertStandReportGameJoinParamArg({
      sceneid = 48,
      cardid = "MINI_MAP_DETAIL_1",
      compid = "Multiplayer"
    })
    GetInst("ReportGameDataManager"):NewGameJoinParam("48", "MINI_MAP_DETAIL_1", "Multiplayer")
    SetMiniWorksOneKeyEnterRoomState(3)
    AccountManager:loginRoomServer()
    SetCurrentSceneForCloudServer(CloudEnterGameScene.mapDetail)
    CloudRoomEntranceCtrl.ReqCloudServerGetRoom(AccountManager:getUin(), mapInfo.owid)
  else
    CurArchiveMap = mapInfo
    SetMiniWorksInfo("MiniWorksMapShare_CurrentMap", mapInfo)
    SetIsStartOnlineEnter(true)
    ArchiveInfoFrameTopFasterEnterOWBtn_OnClick(true, mapInfo.owid, true)
  end
  local eventMgr = GetInst("eventMgr")
  eventMgr:dispatch(EnumGameEvent.EnterRoom_OnQuickEnterRoom)
end

function ArchiveInfoFrameExCtrl:FasterEnterError(errtype)
  if getglobal("ArchiveInfoFrameEx"):IsShown() then
    self:StandReport("48", "MINI_MAP_DETAIL_ONLINE_FAIL", "-", "view")
    ShowGameTips(GetS(25234))
  end
end

function ArchiveInfoFrameExCtrl:RewardBtnClicked()
  local ArchiveWorldDesc = self.model:GetArchiveWorldDesc()
  ArchiveWorldDescWorldId = ArchiveWorldDesc.worldid
  local MiniWorksMapShare_CurrentWid = GetMiniWorksInfo("MiniWorksMapShare_CurrentWid")
  local MiniWorksMapShare_CurrentUserUin = GetMiniWorksInfo("MiniWorksMapShare_CurrentUserUin")
  self:StandReport("48", "MINI_MAP_DETAIL_1", "MapLike", "click", {cid = MiniWorksMapShare_CurrentWid})
  local state = MapRewardClass:GetRewardState(ArchiveWorldDesc.worldid)
  if state == 0 then
    MapRewardClass:SetMapsReward(MiniWorksMapShare_CurrentWid, MiniWorksMapShare_CurrentUserUin, ArchiveWorldDesc.realNickName, ArchiveWorldDesc.ownerIconFrame)
    ArchiveGradeFrameRewardBtnClicked()
  elseif state == 1 then
    ShowGameTips(GetS(21784))
  end
end

function ArchiveInfoFrameExCtrl:CommentMoreBtnClicked()
  self:RequestMoreComment()
end

function ArchiveInfoFrameExCtrl:CommentMaskClicked()
  getglobal("MiniWorksMapCommentBoxCommentFuncEx"):Hide()
  self.view:ShowExpandFrame(false)
end

function ArchiveInfoFrameExCtrl:LeftFrameMaskClicked()
  getglobal("MiniWorksMapCommentBoxCommentFuncEx"):Hide()
  self.view:ShowExpandFrame(false)
end

function ArchiveInfoFrameExCtrl:RightFrameMaskClicked()
  getglobal("MiniWorksMapCommentBoxCommentFuncEx"):Hide()
  self.view:ShowExpandFrame(false)
end

function ArchiveInfoFrameExCtrl:MainFrameMaskClicked()
  getglobal("MiniWorksMapCommentBoxCommentFuncEx"):Hide()
  self.view:ShowExpandFrame(false)
end

function ArchiveInfoFrameExCtrl:MovieFinished()
  self:RequestMoreComment()
end

function ArchiveInfoFrameExCtrl:RequestMoreComment()
  if not getglobal("ArchiveInfoFrameExBodyLeftMainCommentContent"):IsShown() and not getglobal("ArchiveInfoFrameExBodyLeftMainCommentContentMore"):IsShown() then
    Log("RequestMoreComment: XXX! #t_CommentList " .. #t_CommentList)
    return
  end
  if getglobal("LoadLoopFrame"):IsShown() then
    Log("LoadLoopFrame IsShown")
    return
  end
  local ArchiveWorldDesc = self.model:GetArchiveWorldDesc()
  ArchiveWorldDescWorldId = ArchiveWorldDesc.worldid
  local owid = 0
  if ArchiveWorldDesc.realowneruin == ArchiveWorldDesc.owneruin then
    owid = ArchiveWorldDesc.worldid
  else
    owid = ArchiveWorldDesc.fromowid
  end
  Log("LoadLoopFrame1")
  self:RequestOwCommentList(owid)
end

function ArchiveInfoFrameExCtrl:CarouselMovieFinished()
end

function ArchiveInfoFrameExCtrl:CarouselScrollPosition()
end

function ArchiveInfoFrameExCtrl:CarouselUpdate()
  if self.IsCarouselthumbnail then
    if self.ScrollTask.needScroll and self.view:GradualSlideTo(self.ScrollTask.TargetScrollOffsetX) then
      self.view:ReLocateCarouselPlane()
      self:DeleteTime()
      self.ScrollTask = {}
      self.define.rollingPicSeq = threadpool:delay(self.define.rollingPicInterval, function()
        print("\232\174\190\231\189\174\228\184\128\228\184\1705\231\167\146\229\144\142\239\188\140\231\167\187\229\138\168\229\136\176\228\184\139\228\184\128\229\188\160\229\155\190\231\154\132\228\187\187\229\138\161")
        local CurOffsetX = math.abs(self.view:GetCarouselCurOffsetX())
        local mul = math.floor((CurOffsetX + 260) / 520)
        self.ScrollTask = {}
        self.ScrollTask.needScroll = true
        self.ScrollTask.TargetScrollOffsetX = (mul + 1) * -520
      end)
    end
    local curIndex = self.view:GetCurrentThumbnailIndex()
    self.view:SelectCarouselClickItemBtns(curIndex)
  end
end

function ArchiveInfoFrameExCtrl:CreateTaskSliderToCenter()
  if self.IsCarouselthumbnail then
    print("\232\174\190\231\189\174\232\135\170\229\138\168\229\189\146\228\189\141\231\154\132\228\187\187\229\138\161")
    local CurOffsetX = math.abs(self.view:GetCarouselCurOffsetX())
    local mul = math.floor((CurOffsetX + 260) / 520)
    self.ScrollTask = {}
    self.ScrollTask.needScroll = true
    self.ScrollTask.TargetScrollOffsetX = mul * -520
  end
end

function ArchiveInfoFrameExCtrl:CarouselMouseWheel()
  self.view:ReLocateCarouselPlane()
  self:CreateTaskSliderToCenter()
end

function ArchiveInfoFrameExCtrl:CarouselItemClicked()
end

function ArchiveInfoFrameExCtrl:CarouselItemBtnClicked()
  self:DeleteTime()
  local curindex = this:GetClientID()
  self.view:ShowCurrentThumbnailByIndex(curindex)
  self.view:ReLocateCarouselPlane()
  self:CreateTaskSliderToCenter()
end

function ArchiveInfoFrameExCtrl:CarouselItemOnMouseDown()
  self:DeleteTime()
  self.ScrollTask = {}
end

function ArchiveInfoFrameExCtrl:CarouselItemOnMouseUp()
  self.view:ReLocateCarouselPlane()
  self:CreateTaskSliderToCenter()
end

function ArchiveInfoFrameExCtrl:OnMouseUp()
end

function ArchiveInfoFrameExCtrl:CarouselItemOnMouseMove()
end

function ArchiveInfoFrameExCtrl:StartPicRolling2()
  self.IsCarouselthumbnail = false
  local CurArchiveMap = self.model:GetCurArchiveMap()
  if CurArchiveMap.intropics and #CurArchiveMap.intropics > 0 then
    self.view:InitCarouselSlidingFrame(CurArchiveMap, "multiple")
    self.IsCarouselthumbnail = true
    self:CreateTaskSliderToCenter()
  else
    self.view:InitCarouselSlidingFrame(CurArchiveMap)
  end
end

function ArchiveInfoFrameExCtrl:PicLeftBtnClicked()
  local CurArchiveMap = self.model:GetCurArchiveMap()
  if CurArchiveMap.intropics and #CurArchiveMap.intropics > 0 then
    local curPicIndex = self.model:GetCurPicIndex()
    local selectPicIndex = curPicIndex - 1
    if selectPicIndex < 1 then
      selectPicIndex = #CurArchiveMap.intropics
    end
    self:SelectPic(selectPicIndex)
    self:ResetTime()
  end
end

function ArchiveInfoFrameExCtrl:PicRightBtnClicked()
  self:TurnRightPic()
  self:ResetTime()
end

function ArchiveInfoFrameExCtrl:TurnRightPic()
  local CurArchiveMap = self.model:GetCurArchiveMap()
  if CurArchiveMap.intropics and #CurArchiveMap.intropics > 0 then
    local curPicIndex = self.model:GetCurPicIndex()
    local selectPicIndex = curPicIndex + 1
    if selectPicIndex > #CurArchiveMap.intropics then
      selectPicIndex = 1
    end
    self:SelectPic(selectPicIndex)
  end
end

function ArchiveInfoFrameExCtrl:ResetTime()
  if self.define.rollingPicSeq > 0 and threadpool.reset then
    threadpool:reset(self.define.rollingPicSeq)
  end
end

function ArchiveInfoFrameExCtrl:DeleteTime()
  if self.define.rollingPicSeq > 0 and threadpool.kick then
    threadpool:kick(self.define.rollingPicSeq)
    self.define.rollingPicSeq = 0
  end
end

function ArchiveInfoFrameExCtrl:SelectPic(picIndex)
  self.model:SetCurPicIndex(picIndex)
  local CurArchiveMap = self.model:GetCurArchiveMap()
  self.view:SetPic(picIndex, CurArchiveMap)
  statisticsInGameToStr(42010, -1, get_userset_lang(), picIndex)
end

function ArchiveInfoFrameExCtrl:DetailsBtnClicked()
  self.view.widget.DetailsBtn:DisChecked()
  self.view:IsSelectedDetailsBtn(true)
  self.view:DetailsPlaneUpdate()
  self.view:IsSelectedCommentBtn(false)
end

function ArchiveInfoFrameExCtrl:DetailsOpenBtnClicked()
  self.view:DetailsOpenBtnClicked()
end

function ArchiveInfoFrameExCtrl:DetailsCloseBtnClicked()
  self.view:DetailsCloseBtnClicked()
end

function ArchiveInfoFrameExCtrl:CommentBtnClicked()
  self.view.widget.CommentBtn:DisChecked()
  self.view:IsSelectedDetailsBtn(false)
  self.view:IsSelectedCommentBtn(true)
  self.view:CommentPlaneUpdate()
  self:StandReport("48", "MINI_MAP_Comment_1", "-", "view")
end

function ArchiveInfoFrameExCtrl:CloseBtnClicked()
  JsBridge:PopFunction()
  if getglobal("MiniWorksFrame"):IsShown() and HasUIFrame("MiniWorksCommendDetail") and not getglobal("MiniWorksCommendDetail"):IsShown() and (not HasUIFrame("MapTemplateCommend") or not getglobal("MapTemplateCommend"):IsShown()) then
    ShowCurWorksFrame(true)
  end
  if PEC_DynamicJumpOut == true then
    PEC_DynamicJumpOut = false
    PEC_BackFormOtherFrame()
  elseif isEnableNewCommonSystem and isEnableNewCommonSystem() then
    GetInst("CommentSystemInterface"):DoJump()
  end
  GetInst("UIManager"):Close(self.define.uiName)
  self:EnableEntrance(nil, true)
  if multiGameManager and multiGameManager.AutoAdapterLobbyUI and GetClientInfo():isApple() then
    multiGameManager:AutoAdapterLobbyUI()
  end
end

function ArchiveInfoFrameExCtrl:OnHide()
  self:CommentMaskClicked()
  self:DeleteTime()
  self.ScrollTask = {}
  SetMiniWorksBoxsDealMsg(true)
  if isEnableNewCommonSystem and isEnableNewCommonSystem() then
    if GetInst("CommentSystemInterface"):GetNeedShowArchview() then
      return
    end
    GetInst("MiniUIManager"):CloseUI("MapCommentMainPageAutoGen")
    GetInst("CommentSystemInterface"):ClearJump()
  end
  GetInst("eventMgr"):dispatch(GameEnum.eEvent.ePageClose, {
    pageName = "ArchiveInfoFrameExCtrl"
  })
end

function ArchiveInfoFrameExCtrl:OnUpdate()
  UpdateUI_WaterMark("ArchiveInfoFrameExBodyRightWaterMarkFrameFont")
end

function ArchiveInfoFrameExCtrl:OnLoad()
end

function ArchiveInfoFrameExCtrl:LeftMainFrameMovieFinished()
end

function ArchiveInfoFrameExCtrl:LeftMainFrameMovie()
end

function ArchiveInfoFrameExCtrl:LeftDetailsFrameMovie()
  if arg4 < 0 then
    local leftmain = getglobal("ArchiveInfoFrameExBodyLeftMain")
    local leftmainoffset = leftmain:getCurOffsetY()
    local h1 = getglobal("ArchiveInfoFrameExBodyLeftMain"):GetHeight()
    local h2 = getglobal("ArchiveInfoFrameExBodyLeftMainPlane"):GetHeight()
    if leftmainoffset > h1 - h2 then
      local newoffset = leftmainoffset + arg4
      leftmain:setCurOffsetY(newoffset)
      local leftchild = getglobal("ArchiveInfoFrameExBodyLeftMainDetailsContent")
      local leftchildoffset = leftchild:getCurOffsetY()
      local newoffset2 = leftchildoffset - arg4
      leftchild:setCurOffsetY(newoffset2)
    end
  end
end

function ArchiveInfoFrameExCtrl:LeftCommendsFrameMovie()
  if arg4 < 0 then
    local leftmain = getglobal("ArchiveInfoFrameExBodyLeftMain")
    local leftmainoffset = leftmain:getCurOffsetY()
    local h1 = getglobal("ArchiveInfoFrameExBodyLeftMain"):GetHeight()
    local h2 = getglobal("ArchiveInfoFrameExBodyLeftMainPlane"):GetHeight()
    if leftmainoffset > h1 - h2 then
      local newoffset = leftmainoffset + arg4
      leftmain:setCurOffsetY(newoffset)
      local leftchild = getglobal("ArchiveInfoFrameExBodyLeftMainCommentContent")
      local leftchildoffset = leftchild:getCurOffsetY()
      local newoffset2 = leftchildoffset - arg4
      leftchild:setCurOffsetY(newoffset2)
    end
  end
end

function ArchiveInfoFrameExCtrl:NewArchiveInfoFrameIntroduceLinkName_OnClick()
  standReportEvent("48", "MINI_MAP_DETAIL_1", "PersonInformation", "click")
  if getglobal("ShopSkinDisplay"):IsShown() then
    GetInst("UIManager"):GetCtrl("ShopSkinDisplay"):CloseBtnClicked()
  end
  if getglobal("Shop"):IsShown() then
    GetInst("UIManager"):GetCtrl("Shop"):CloseBtnClicked()
  end
  if IsUIFrameShown("ArchiveInfoFrameEx") then
    GetInst("UIManager"):Close("ArchiveInfoFrameEx")
  end
  local ArchiveWorldDesc = self.model:GetArchiveWorldDesc()
  NewArchiveInfoFrameIntroduceLinkName_OnClick(ArchiveWorldDesc, true)
end

function ArchiveInfoFrameExCtrl:AnnualVoteBtn_OnClick()
  local ArchiveWorldDesc = self.model:GetArchiveWorldDesc()
  local uin = ArchiveWorldDesc.realowneruin
  local owid = ArchiveWorldDesc.fromowid or ArchiveWorldDesc.worldid
  pcall(ArchiveInfoFrameExCtrl.ToolFunc_GoToAnnualVote, self, uin, owid)
end

function ArchiveInfoFrameExCtrl:Reset()
  self.model:SetDislike(false)
  self.model:SetLike(false)
  if isEnableNewCommonSystem and isEnableNewCommonSystem() then
    GetInst("MiniUIManager"):CloseUI("MapCommentMainPageAutoGen")
    GetInst("CommentSystemInterface"):ClearJump()
  end
end

function ArchiveInfoFrameExCtrl:StandReport(sID, cID, oID, event, eventTb)
  eventTb = eventTb or {}
  if self.model:GetIncomingParam() then
    local appendReportInfo = self.model:GetIncomingParam().AppendReportInfo
    if "table" == type(appendReportInfo) then
      eventTb.trace_id = appendReportInfo.trace_id
      eventTb.search_keyword = appendReportInfo.search_keyword
      eventTb.standby1 = eventTb.standby1 or appendReportInfo.standby1
    end
  end
  standReportEvent(sID, cID, oID, event, eventTb)
end

function ArchiveInfoFrameExCtrl:OnTopicBtnDown()
  if self.topicInfo and self.topicInfo.content then
    self:GetHttpTopicInfo(self.topicInfo.content)
  end
end

function ArchiveInfoFrameExCtrl:GetHttpTopicInfo(param)
  local url = mapservice.getserver() .. "/miniw/talk_topic?act=getTalkTopicStatus&tt_content=" .. param
  url = UrlAddAuth(url)
  ns_http.func.rpc(url, ArchiveInfoFrameEx_RespTopicInfo, param, nil, true)
end

function ArchiveInfoFrameEx_RespTopicInfo(ret, text)
  if ret and 0 == ret.ret then
    local itemData = ret.data
    if itemData then
      MiniWorksTopicDetailSetLevel()
      GetInst("UIManager"):Open("MiniWorksTopicDetail", itemData)
      GetInst("UIManager"):GetCtrl("ArchiveInfoFrameEx"):CloseBtnClicked()
    end
  else
  end
end

function ArchiveInfoFrameExCtrl:ToolFunc_IsAnnualSelectionMap(owid)
  print("ToolFunc_IsAnnualSelectionMap")
  local title = ""
  local isOk, ret = pcall(function()
    local tmp = ns_ma.annual_selection
    if "table" == type(tmp) and owid then
      for key, maplist in pairs(tmp) do
        if "table" == type(maplist) and maplist[owid] then
          title = key
          return true
        end
      end
    end
    return false
  end)
  return isOk and ret, title
end

function ArchiveInfoFrameExCtrl:ToolFunc_IsInAnnualVoteTime(uin, mapowid)
  if GetInst("developerDataMgr"):GetActivityStage() == 1 and GetInst("developerDataMgr"):BolExistUin(uin) then
    standReportEvent("48", "MINI_MAP_DETAIL_1", "VoteButton", "view")
    return true
  else
    return false
  end
end

function ArchiveInfoFrameExCtrl:ToolFunc_GoToAnnualVote(uin, mapowid)
  if GetInst("developerDataMgr"):GetActivityStage() == 1 then
    standReportEvent("48", "MINI_MAP_DETAIL_1", "VoteButton", "click")
    GetInst("UIManager"):HideAll()
    GetInst("UIManager"):Close(self.define.uiName)
    if getglobal("PlayerExhibitionCenter"):IsShown() then
      getglobal("PlayerExhibitionCenter"):Hide()
    end
    if getglobal("MiniWorksFrame"):IsShown() then
      MiniWorksFrameCloseBtn_OnClick()
    end
    if GetInst("MiniUIManager") then
      GetInst("MiniUIManager"):removeAllUI()
    end
    GetInst("developerDataMgr"):openPanel()
  end
end

function ArchiveInfoFrameExCtrl:CopyUinBtn_OnClick()
  local txt_ = "" .. getShortUin(ArchiveWorldDesc.realowneruin)
  GetClientInfo():clickCopy(txt_)
  ShowGameTipsWithoutFilter(txt_ .. " " .. GetS(739), 3)
end

function ArchiveInfoFrameExCtrl:DisplayEntrance(uiName, isShown)
  if not uiName then
    return
  end
  local entraneUI = getglobal(uiName)
  if not entraneUI then
    return
  end
  if isShown then
    entraneUI:Show()
  elseif entraneUI:IsShown() then
    entraneUI:Hide()
  end
  if uiName == ArchiveInfo_Entrance.ActivityMainFrame then
    if isShown then
      JumpToActivityFrame(5)
    else
      self:DisplayEntrance(ArchiveInfo_Entrance.RecommendMapFrame, false)
    end
  end
end
