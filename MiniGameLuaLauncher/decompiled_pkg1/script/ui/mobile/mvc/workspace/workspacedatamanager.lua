local WorkSpaceDataManager = Class("WorkSpaceDataManager")
local instance

function WorkSpaceDataManager:GetInst()
  if instance == nil then
    instance = ClassList.WorkSpaceDataManager.instance()
  end
  return instance
end

JOB_TYPE = {
  NONE = 0,
  CHIEF = 1,
  MEMBER = 2,
  ADMIN = 3
}
WorkSpaceDataManager.JOB_TYPE = JOB_TYPE

function WorkSpaceDataManager:Init()
  self.data = {}
  self.data.isOpen = false
  self.data.selfSpaceData = {}
  self.data.workData = {}
  self.data.memberPageNum = 10
  self.data.mapPageNum = 10
  self.data.workSpaceInfoCacheTime = 30
  self.data.checkCanJoinSeq = nil
  self.data.OPID_JOIN = 5
  self.data.OPID_QUIT = 7
  self.def_cfgKey = "WorkSpaceBanner"
  self.bannerPic = nil
  self.bannerUrl = nil
end

function WorkSpaceDataManager:isOpen()
  local tmpCfg = ns_version.work_space
  if tmpCfg then
    local uinOk = false
    if tmpCfg.uin_list then
      local uin = AccountManager:getUin()
      local pos_ = string.find("," .. tmpCfg.uin_list .. ",", "," .. uin .. ",")
      uinOk = pos_ ~= nil
    end
    local versionOk = true
    if tmpCfg.version_min and tmpCfg.version_min ~= "" then
      local version_min = GetClientInfo():clientVersionFromStr(tmpCfg.version_min)
      local version_now = GetClientInfo():GetClientVersion()
      versionOk = version_min <= version_now
    end
    local apiOk1 = 0
    if tmpCfg.apiids and type(tmpCfg.apiids) == "string" and tmpCfg.apiids ~= "" then
      local finder_ = "," .. GetClientInfo():GetAppId() .. ","
      local ret = string.find("," .. tmpCfg.apiids .. ",", finder_)
      apiOk1 = ret ~= nil and 1 or 0
    end
    local apiOk2 = true
    if tmpCfg.apiids_no and type(tmpCfg.apiids_no) == "string" and tmpCfg.apiids_no ~= "" then
      local finder_ = "," .. GetClientInfo():GetAppId() .. ","
      local ret = string.find("," .. tmpCfg.apiids_no .. ",", finder_)
      apiOk2 = ret == nil
    end
    return uinOk or versionOk and apiOk1 == 1 and apiOk2 or versionOk and tmpCfg.open == 1 and apiOk2
  end
  return self.data.isOpen
end

function WorkSpaceDataManager:GetMyWorkSpaceID()
  return self.data.selfSpaceData.workSpaceId or 0
end

function WorkSpaceDataManager:isInWorkSpace()
  return self:GetMyWorkSpaceID() ~= 0
end

function WorkSpaceDataManager:GetMyJobType()
  return self:GetMyWorkSpaceID() > 0 and self.data.selfSpaceData.position or self.JOB_TYPE.NONE
end

function WorkSpaceDataManager:GetOperationsByJob(tarJobType)
  local cfg = {
    [self.JOB_TYPE.CHIEF] = {
      [self.JOB_TYPE.CHIEF] = {},
      [self.JOB_TYPE.MEMBER] = {delete = 1},
      [self.JOB_TYPE.ADMIN] = {delete = 1},
      [100] = {memberMgr = 1, workSet = 1}
    },
    [self.JOB_TYPE.MEMBER] = {
      [self.JOB_TYPE.CHIEF] = {},
      [self.JOB_TYPE.MEMBER] = {},
      [self.JOB_TYPE.ADMIN] = {},
      [100] = {}
    },
    [self.JOB_TYPE.ADMIN] = {
      [self.JOB_TYPE.CHIEF] = {},
      [self.JOB_TYPE.MEMBER] = {delete = 1},
      [self.JOB_TYPE.ADMIN] = {},
      [100] = {memberMgr = 1, workSet = 1}
    }
  }
  local jobType = self:GetMyJobType()
  if jobType ~= self.JOB_TYPE.NONE and cfg[jobType] then
    if tarJobType then
      return cfg[jobType][tarJobType]
    else
      return cfg[jobType][100]
    end
  end
  return {}
end

function WorkSpaceDataManager:GetJobName(jobType)
  local cfg = {
    [self.JOB_TYPE.CHIEF] = GetS(60001),
    [self.JOB_TYPE.ADMIN] = GetS(60002),
    [self.JOB_TYPE.MEMBER] = GetS(60003)
  }
  return cfg[jobType] or ""
end

function WorkSpaceDataManager:GetRuleUrl()
  local tmpCfg = ns_version.work_space
  local tmpUrl = ClientUrl:GetUrlString("HttpWorkSpace", "/activity/docs/operate_rule_V1_A20210520.html")
  return tmpCfg and tmpCfg.workSpaceRuleUrl or tmpUrl
end

function WorkSpaceDataManager:UpdateSelfWorkInfo()
  self:InitWorkInfo(function()
    JumpToPlayerCenter()
    ExhibitionLeftTabBtnTemplate_OnClick(t_ExhibitionCenter.define.tabStudio)
  end)
end

function WorkSpaceDataManager:InitWorkInfo(callBack)
  if not self:isOpen() then
    return
  end
  self.data.selfSpaceData.workSpaceId = 0
  self.data.selfSpaceData.Name = ""
  self.data.selfSpaceData.position = self.JOB_TYPE.MEMBER
  local url = self:getRequireUrl("studio_query_detail")
  ns_http.func.rpc(url, function(ret)
    if CheckHttpRpcRet(ret) and ret.code == ErrorCode.OK and ret.data and table.num_pairs(ret.data) > 0 then
      self.data.selfSpaceData.workSpaceId = ret.data.studio_id or self.data.selfSpaceData.workSpaceId
      self.data.selfSpaceData.position = ret.data.position or self.data.selfSpaceData.position
    end
    if callBack and type(callBack) == "function" then
      callBack()
    end
    print("InitWorkInfo selfWorkSpaceID = ", self.data.selfSpaceData.workSpaceId, self.data.selfSpaceData.position)
  end, nil, nil, true)
end

function WorkSpaceDataManager:GetWorkSpaceInfo(workSpaceId)
  workSpaceId = workSpaceId or self:GetMyWorkSpaceID()
  if not workSpaceId or workSpaceId <= 0 or not self.data.workData[workSpaceId] then
    return {}
  end
  return self.data.workData[workSpaceId]
end

function WorkSpaceDataManager:ClearWorkSpaceInfoByID(workSpaceId)
  if not workSpaceId or workSpaceId <= 0 or not self.data.workData[workSpaceId] then
    return
  end
  self.data.workData[workSpaceId] = nil
end

function WorkSpaceDataManager:GetMapList(workSpaceId)
  return self:GetWorkSpaceInfo(workSpaceId).mapList or {}
end

function WorkSpaceDataManager:GetReadyMapNum(workSpaceId)
  return self:GetWorkSpaceInfo(workSpaceId).readyMapNum or 0
end

function WorkSpaceDataManager:GetMemberList(workSpaceId)
  return self:GetWorkSpaceInfo(workSpaceId).memberList or {}
end

function WorkSpaceDataManager:GetReadyMemberNum(workSpaceId)
  return self:GetWorkSpaceInfo(workSpaceId).readyMemberNum or 0
end

function WorkSpaceDataManager:ResetWorkSpaceInfoTime(workSpaceId)
  local workData = self:GetWorkSpaceInfo(workSpaceId)
  if workData then
    workData.checkInfoTime = getServerNow()
  end
end

function WorkSpaceDataManager:GetRequestListNum(workSpaceId)
  local listNum = 0
  local list = self:GetWorkSpaceInfo(workSpaceId).requestList
  if list then
    for idx, data in pairs(list) do
      if (self.data.OPID_JOIN == data.op or self.data.OPID_QUIT == data.op) and data.status and 1 == data.status then
        listNum = listNum + 1
      end
    end
  end
  return listNum
end

function WorkSpaceDataManager:OnDealRequestList(uin, accept, errorcode)
  local list = self:GetWorkSpaceInfo().requestList
  if list then
    for idx, data in pairs(list) do
      if uin == data.op_uin then
        if ErrorCode.OK == errorcode then
          data.status = accept
        else
          data.status = 5
        end
      end
    end
  end
end

function WorkSpaceDataManager:getRequireUrl(act, param)
  local web = mapservice.getserver() .. "center/studio/"
  local url = string.format("%s?act=%s&from=2", web, act or "")
  local s2, s2t, s2tpure = get_login_sign()
  local uin_ = AccountManager:getUin() or get_default_uin()
  local now_ = os.time()
  local md5 = gFunc_getmd5(now_ .. s2 .. uin_)
  url = url .. "&auth=" .. md5 .. "&st=" .. s2tpure .. "&ct=" .. now_
  if param then
    for key, value in pairs(param) do
      url = url .. "&" .. key .. "=" .. ns_http.func.url_encode(value)
    end
  end
  print("[WorkSpaceDataManager:getRequireUrl] url:", url)
  return url
end

function WorkSpaceDataManager:gotoWebCheckVipInvite()
  local web = ClientUrl:GetUrlString("HttpDeveloperCenter", "/activity/studio-invite-auth/index.html")
  local tmpCfg = ns_version.work_space
  if tmpCfg and tmpCfg.vipInviteUrl then
    web = tmpCfg.vipInviteUrl
  end
  local url = string.format("s4_%s?from=2&portrait=1", web)
  local conn = _G.container.conn
  if conn and conn.token and conn.token ~= "" then
    url = url .. "&tk=" .. conn.token
  end
  print("WorkSpaceDataManager:gotoWebCheckVipInvite url:", url)
  open_http_link(url)
end

function WorkSpaceDataManager:ReqWorkSpaceInfo(workSpaceId, callBack)
  workSpaceId = workSpaceId or self:GetMyWorkSpaceID()
  if not workSpaceId or workSpaceId <= 0 then
    print("workSpaceId is Error!", gDebugTraceback())
    return
  end
  local workData = self:GetWorkSpaceInfo(workSpaceId)
  if workData.checkInfoTime and os.time() - workData.checkInfoTime <= self.data.workSpaceInfoCacheTime then
    if callBack then
      callBack(workData)
    end
    if IsUIFrameShown("WorkSpaceDetail") then
      GetInst("UIManager"):GetCtrl("WorkSpaceDetail"):RefreshViewByData()
    end
    if IsUIFrameShown("WorkSpaceDetail") then
      GetInst("UIManager"):GetCtrl("WorkSpaceDetail"):RefreshMapList()
    end
    if GetInst("UIManager"):GetCtrl("WorkSpaceDetail") then
      GetInst("UIManager"):GetCtrl("WorkSpaceDetail"):RefreshMemberList()
    end
    if GetInst("UIManager"):GetCtrl("WorkSpaceMemberList") then
      GetInst("UIManager"):GetCtrl("WorkSpaceMemberList"):UpdateListView()
    end
    return
  end
  self.data.workData[workSpaceId] = {}
  local url = self:getRequireUrl("studio_query_detail", {studio_id = workSpaceId})
  local param = {}
  param.workSpaceId = workSpaceId
  param.callback = callBack
  ns_http.func.rpc(url, function(...)
    self:RespWorkSpaceInfo(...)
  end, param, nil, true)
  print("WorkSpaceDataManager:ReqWorkSpaceInfo end")
end

function WorkSpaceDataManager:RespWorkSpaceInfo(ret, param)
  print("WorkSpaceDataManager:RespWorkSpaceInfo", ret)
  local workSpaceId = param.workSpaceId
  local callback = param.callback
  if CheckHttpRpcRet(ret) and ret.code == ErrorCode.OK then
    ret = ret.data
    local tempData = {}
    tempData.workIcon = ret.head
    tempData.workName = ret.name
    tempData.chiefName = ret.leader_name
    tempData.createTime = ret.audit_time or 0
    tempData.memberCount = ret.member_count
    tempData.mapCount = ret.map_count
    tempData.intro = ret.description
    tempData.board = ret.notice
    tempData.vip = ret.vip
    tempData.level = ret.level
    tempData.uin = workSpaceId
    tempData.isSelf = workSpaceId == self:GetMyWorkSpaceID()
    tempData.authentication = ret.vip == 1
    tempData.allow_join = ret.allow_join
    local now = os.time()
    tempData.day = math.floor((now - tempData.createTime) / 86400) .. GetS(3118)
    tempData.mapList = {}
    tempData.mapInfoList = {}
    tempData.curMapPage = 0
    tempData.maxMapPageCount = math.ceil(ret.map_count / self.data.mapPageNum)
    tempData.isReqingMapInfo = false
    tempData.readyMapNum = 0
    tempData.memberList = {}
    tempData.memberInfoList = {}
    tempData.curMemberPage = 0
    tempData.maxMemberPageCount = math.ceil(ret.member_count / self.data.memberPageNum)
    tempData.isReqingMemberInfo = false
    tempData.readyMemberNum = 0
    tempData.checkInfoTime = os.time()
    tempData.requestQuitTime = ret.request_quit_time or 0
    tempData.requestQuitCount = ret.request_quit_count or 0
    tempData.join_time = ret.join_time or 0
    tempData.joinTime = math.ceil((now - tempData.join_time) / 86400) .. GetS(3118)
    tempData.vipMember = ret.vip_member
    if ret.head and ret.head ~= "" then
      tempData.cachePath = g_photo_root .. getHttpUrlLastPart(ret.head) .. "_"
    end
    if self:GetMyWorkSpaceID() == workSpaceId then
      self.data.selfSpaceData.position = ret.position or self.data.selfSpaceData.position
    end
    tempData.requestList = {}
    tempData.isReqingRequestList = false
    self.data.workData[workSpaceId] = tempData
    if callback then
      callback(self.data.workData[workSpaceId])
    end
    if IsUIFrameShown("WorkSpaceDetail") then
      GetInst("UIManager"):GetCtrl("WorkSpaceDetail"):RefreshViewByData()
    end
    self:ReqMapList(workSpaceId)
    self:ReqMemberList(workSpaceId)
    self:ReqWorkSpaceRequestList(workSpaceId)
  elseif ret then
    ShowGameTips(ret.msg)
    print("[WorkSpaceDataManager:RespWorkSpaceInfo] error:", ret.code, ret.msg)
  end
end

function WorkSpaceDataManager:ReqMapList(workSpaceId)
  local workData = self:GetWorkSpaceInfo(workSpaceId)
  if workData then
    if workData.isReqingMapInfo then
      return
    end
    if workData.curMapPage >= workData.maxMapPageCount then
      print("[WorkSpaceDataManager:ReqMemberList] is over!")
      return
    end
    local page = workData.curMapPage + 1
    local param = {
      studio_id = workSpaceId,
      page = page,
      page_count = self.data.mapPageNum
    }
    local url = self:getRequireUrl("studio_get_maps", param)
    workData.isReqingMapInfo = true
    ns_http.func.rpc(url, function(...)
      self:RespMapList(...)
    end, param, nil, true)
  end
end

function WorkSpaceDataManager:RespMapList(ret, param)
  if CheckHttpRpcRet(ret) and ret.code == ErrorCode.OK then
    local workData = self.data.workData[param.studio_id]
    if workData then
      if param.page <= workData.curMapPage then
        print("[WorkSpaceDataManager:RespMapList] this page is ready")
        return
      end
      local owidsList = {}
      local begin = #workData.mapList
      for idx, owid in pairs(ret.data) do
        local index = begin + idx
        owid = tonumber(owid)
        workData.mapList[index] = {owid = owid}
        workData.mapInfoList[owid] = workData.mapList[index]
        table.insert(owidsList, owid)
      end
      workData.curMapPage = param.page
      self:ReqMapdetailInfo(param.studio_id, owidsList, begin)
    end
  else
    print("[WorkSpaceDataManager:RespMapList] error:", ret.code, ret.msg)
  end
end

function WorkSpaceDataManager:ReqMapdetailInfo(workSpaceId, owidsList, oldNum)
  if not owidsList or #owidsList == 0 then
    return
  end
  ReqMapInfo(owidsList, function(...)
    self:RespMapdetailInfo(...)
  end, {
    workSpaceId = workSpaceId,
    ids = owidsList,
    oldNum = oldNum
  })
end

function WorkSpaceDataManager:RespMapdetailInfo(maps, userData)
  local workData = self:GetWorkSpaceInfo(userData.workSpaceId)
  if workData then
    local mapInfoList = workData.mapInfoList
    if mapInfoList then
      local reqNum = #userData.ids
      if reqNum ~= #maps then
        print("[WorkSpaceDataManager:RespMapdetailInfo] req ~= resp" .. reqNum .. "-" .. #maps)
      end
      for idx, mapData in pairs(maps) do
        local info = mapInfoList[mapData.owid]
        if info then
          info.owid = mapData.owid
          info.name = mapData.name
          info.authorName = mapData.author_name
          info.downNum = mapData.download_count or 0
          info.sendNum = mapData.total or 0
          info.authorUin = mapData.author_uin
          info.oldMapData = mapData
          local gameLabel = tonumber(mapData.label) or 0
          if gameLabel == 0 then
            gameLabel = GetLabel2Owtype(mapData.worldtype or 0)
          end
          info.gameLabel = gameLabel
          for idx, value in ipairs(userData.ids) do
            if value == mapData.owid then
              table.remove(userData.ids, idx)
              break
            end
          end
        end
      end
      for idx, tmpOwid in ipairs(userData.ids) do
        for idx1, mapInfo in ipairs(workData.mapList) do
          if mapInfo.owid == tmpOwid then
            table.remove(workData.mapList, idx1)
            break
          end
        end
      end
      workData.readyMapNum = #workData.mapList
      workData.isReqingMapInfo = false
      if IsUIFrameShown("WorkSpaceDetail") then
        GetInst("UIManager"):GetCtrl("WorkSpaceDetail"):RefreshMapList(userData.oldNum)
      end
    end
  end
end

function WorkSpaceDataManager:ReqMemberList(workSpaceId)
  local workData = self:GetWorkSpaceInfo(workSpaceId)
  if workData then
    if workData.isReqingMemberInfo then
      return
    end
    if workData.curMemberPage >= workData.maxMemberPageCount then
      print("[WorkSpaceDataManager:ReqMemberList] is over!")
      return
    end
    local page = workData.curMemberPage + 1
    local param = {
      studio_id = workSpaceId,
      page = page,
      page_count = self.data.memberPageNum
    }
    local url = self:getRequireUrl("studio_get_member", param)
    workData.isReqingMemberInfo = true
    print("WorkSpaceDataManager:ReqMemberList req:", (page - 1) * self.data.memberPageNum + 1, page * self.data.memberPageNum)
    ns_http.func.rpc(url, function(...)
      self:RespMemberList(...)
    end, param, nil, true)
  end
end

function WorkSpaceDataManager:RespMemberList(ret, param)
  if CheckHttpRpcRet(ret) and ret.code == ErrorCode.OK then
    local workData = self.data.workData[param.studio_id]
    if workData then
      if param.page <= workData.curMemberPage then
        print("[WorkSpaceDataManager:RespMemberList] this page is ready")
        return
      end
      local uinList = {}
      local oldNum = #workData.memberList
      local begin = #workData.memberList
      for i = 1, #ret.data do
        local index = begin + i
        local tmp = ret.data[i]
        local tmpMember = {}
        tmpMember.uin = tonumber(tmp.uin)
        tmpMember.job = tmp.position
        tmpMember.join_time = tmp.join_time
        tmpMember.isMe = tmp.uin == AccountManager:getUin()
        tmpMember.operations = self:GetOperationsByJob(tmp.position)
        table.insert(uinList, tmp.uin)
        workData.memberList[index] = tmpMember
        workData.memberInfoList[tmpMember.uin] = tmpMember
      end
      workData.curMemberPage = param.page
      print("WorkSpaceDataManager:RespMemberList end!", workData.curMemberPage)
      self:ReqMemberInfoList(uinList, {
        workSpaceId = param.studio_id,
        oldNum = begin,
        uinList = uinList
      })
    end
  else
    print("[WorkSpaceDataManager:RespMemberList] error:", ret.code, ret.msg)
  end
end

function WorkSpaceDataManager:ReqMemberInfoList(uinList, userData)
  if not uinList or #uinList == 0 then
    return
  end
  local uinlist = table.concat(uinList, ",")
  local myuin = AccountManager:getUin()
  local url = g_http_root_map .. "miniw/profile/?act=getProfileBatch&op_uin_list=" .. uinlist .. "&" .. http_getS1Map(myuin)
  ns_http.func.rpc(url, function(...)
    self:RespMemberInfoList(...)
  end, userData, nil, true)
end

function WorkSpaceDataManager:RespMemberInfoList(ret, userData)
  if CheckHttpRpcRet(ret) == false then
    return
  end
  local workData = self:GetWorkSpaceInfo(userData.workSpaceId)
  if workData then
    local memberInfoList = workData.memberInfoList
    if memberInfoList then
      local reqNum = #userData.uinList
      if reqNum ~= #ret then
        print("[WorkSpaceDataManager:RespMemberInfoList] req ~= resp:" .. reqNum .. "-" .. #ret)
      end
      for idx, roleData in pairs(ret) do
        local uin = roleData.uin
        local profile = roleData.profile
        local info = memberInfoList[uin]
        if info then
          self:RoleInfoParse(info, roleData)
          info.nameAndJob = info.name
          if info.job ~= self.JOB_TYPE.MEMBER then
            info.nameAndJob = info.name .. " [" .. self:GetJobName(info.job) .. "]"
            if info.job == self.JOB_TYPE.CHIEF then
              info.jobIcon = "icon_notify"
            else
              info.jobIcon = "icon_Administrator"
            end
          end
          for idx, value in ipairs(userData.uinList) do
            if value == uin then
              table.remove(userData.uinList, idx)
              break
            end
          end
        end
      end
      for idx, tmpUin in ipairs(userData.uinList) do
        for idx1, meminfo in ipairs(workData.memberList) do
          if meminfo.uin == tmpUin then
            table.remove(workData.memberList, idx1)
            break
          end
        end
      end
      workData.readyMemberNum = #workData.memberList
      workData.isReqingMemberInfo = false
      if GetInst("UIManager"):GetCtrl("WorkSpaceDetail") then
        GetInst("UIManager"):GetCtrl("WorkSpaceDetail"):RefreshMemberList(userData.oldNum)
      end
      if GetInst("UIManager"):GetCtrl("WorkSpaceMemberList") then
        GetInst("UIManager"):GetCtrl("WorkSpaceMemberList"):UpdateListView(userData.oldNum)
      end
    end
  end
end

function WorkSpaceDataManager:RoleInfoParse(info, roleData)
  local uin = roleData.uin
  local profile = roleData.profile
  info.gender = profile.gender or 0
  info.name = ""
  info.SkinID = 0
  info.Model = 0
  info.head_frame_id = profile.head_frame_id
  if profile.RoleInfo then
    info.name = profile.RoleInfo.NickName or ""
    info.SkinID = profile.RoleInfo.SkinID or 0
    info.Model = profile.RoleInfo.Model or 0
  end
  if 0 >= info.Model then
    info.Model = 2
  end
  local header = profile.header
  if header and header.url then
    if AccountManager:getUin() ~= uin and profile.black_stat and (profile.black_stat == 1 or profile.black_stat == 2) then
      info.headIndexFile = "ui/snap_jubao.png"
      info.head_url = nil
    else
      info.head_checked = header.checked or 0
      if info.head_checked == 2 then
        info.head_url = "f"
      else
        info.head_url = header.url
      end
    end
  elseif info.Model and info.SkinID then
    info.head_url = ""
    if AccountManager:getUin() ~= uin and profile.black_stat and (profile.black_stat == 1 or profile.black_stat == 2) then
      info.headIndexFile = "ui/snap_jubao.png"
    elseif AccountManager:getUin() == uin then
      info.headIndexFile = "ui/roleicons/" .. GetHeadIconIndex() .. ".png"
    else
      info.headIndexFile = "ui/roleicons/" .. GetHeadIconIndex(info.Model, info.SkinID) .. ".png"
    end
  end
  local url_ = info.head_url
  if url_ and 3 < #url_ then
    local file_name_ = g_photo_root .. getHttpUrlLastPart(url_) .. "_"
    info.headIndexFile = file_name_
  elseif url_ == "d" then
    info.headIndexFile = "ui/roleicons/" .. GetHeadIconIndex() .. ".png"
  end
end

function WorkSpaceDataManager:ReqApplyJoin(workSpaceId, reason)
  if self:isOpen() then
    local url = self:getRequireUrl("studio_join", {
      studio_id = workSpaceId,
      reason = ns_http.func.url_encode(reason)
    })
    ns_http.func.rpc(url, function(...)
      self:RespApplyJoin(...)
    end, workSpaceId, nil, true)
  end
end

function WorkSpaceDataManager:RespApplyJoin(ret, workSpaceId)
  if CheckHttpRpcRet(ret) and ret.code == ErrorCode.OK then
    ShowGameTips("\230\130\168\231\154\132\231\148\179\232\175\183\229\183\178\231\187\143\229\143\145\233\128\129\239\188\140\232\175\183\232\128\144\229\191\131\231\173\137\229\190\133\229\183\165\228\189\156\229\174\164\230\136\144\229\145\152\229\174\161\230\160\184", 1)
  else
    print("[WorkSpaceDataManager:RespApplyJoin] error:", ret.code, ret.msg)
    if ret.code == 60 then
    end
    ShowGameTips(ret.msg, 3)
  end
end

function WorkSpaceDataManager:ReqConfirmInvite(workSpaceId, accept)
  local param = {studio_id = workSpaceId, accept = accept}
  local url = self:getRequireUrl("studio_invite_confirm", param)
  ns_http.func.rpc(url, function(...)
    self:RespConfirmInvite(...)
  end, param, nil, true)
end

function WorkSpaceDataManager:RespConfirmInvite(ret, param)
  if CheckHttpRpcRet(ret) then
    if ret.code == ErrorCode.OK then
      if param and param.accept == 1 then
        ShowGameTips(GetS(60005), 1)
        self:InitWorkInfo()
      elseif param and param.accept == 0 then
        ShowGameTips(GetS(60008), 1)
      end
    else
      ShowGameTips(ret.msg, 3)
    end
  end
end

function WorkSpaceDataManager:ReqKickMember(memberUin)
  local param = {member_uin = memberUin}
  local url = self:getRequireUrl("studio_kick_member", param)
  ns_http.func.rpc(url, function(...)
    self:RespKickMember(...)
  end, param, nil, true)
end

function WorkSpaceDataManager:RespKickMember(ret, param)
  if CheckHttpRpcRet(ret) then
    if ret.code == ErrorCode.OK then
      ShowGameTips(GetS(60009), 1)
      if param and param.member_uin then
        local oldNum = 0
        local workData = self.data.workData[self:GetMyWorkSpaceID()]
        if workData then
          oldNum = #workData.memberList
          for key, memberData in pairs(workData.memberList) do
            print("param.member_uin", param.member_uin, type(param.member_uin))
            print("memberData.uin", memberData.uin, type(memberData.uin))
            if param.member_uin == memberData.uin then
              table.remove(workData.memberList, key)
              workData.memberInfoList[param.member_uin] = nil
              workData.readyMemberNum = workData.readyMemberNum - 1
              workData.memberCount = workData.memberCount - 1
              break
            end
          end
        else
          print("error! can not find the workSpaceData", gDebugTraceback())
        end
        if GetInst("UIManager"):GetCtrl("WorkSpaceDetail") then
          GetInst("UIManager"):GetCtrl("WorkSpaceDetail"):RefreshViewByData()
        end
        if GetInst("UIManager"):GetCtrl("WorkSpaceDetail") then
          GetInst("UIManager"):GetCtrl("WorkSpaceDetail"):RefreshMemberList(oldNum)
        end
        if GetInst("UIManager"):GetCtrl("WorkSpaceMemberList") then
          GetInst("UIManager"):GetCtrl("WorkSpaceMemberList"):UpdateListView(oldNum)
        end
      end
    else
      ShowGameTips(ret.msg, 3)
    end
  end
end

function WorkSpaceDataManager:ReqQuiteSpace(request)
  local param = {request = request}
  local url = self:getRequireUrl("studio_request_quit", param)
  ns_http.func.rpc(url, function(...)
    self:RespQuiteSpace(...)
  end, param, nil, true)
end

function WorkSpaceDataManager:RespQuiteSpace(ret, param)
  if CheckHttpRpcRet(ret) then
    if ret.code == ErrorCode.OK then
      self:ClearWorkSpaceInfoByID(self:GetMyWorkSpaceID())
      self.data.selfSpaceData = {}
      if GetInst("UIManager"):GetCtrl("WorkSpaceLobby") then
        GetInst("UIManager"):GetCtrl("WorkSpaceLobby"):ExitWorkSpace()
        GetInst("UIManager"):GetCtrl("WorkSpaceLobby"):Refresh()
      end
      GetInst("WorkSpaceInterface"):CloseOpenList()
    else
      ShowGameTips(ret.msg, 3)
    end
  end
end

function WorkSpaceDataManager:ReqCheckCanApplyJoin(studio_id)
  self.data.checkCanJoinSeq = gen_gid()
  local url = self:getRequireUrl("studio_pre_join", {studio_id = studio_id})
  ns_http.func.rpc(url, function(...)
    self:RespCheckCanApplyJoin(...)
  end, {studio_id = studio_id}, nil, true)
  local code, ret = threadpool:wait(self.data.checkCanJoinSeq, 5)
  self.data.checkCanJoinSeq = nil
  return ret
end

function WorkSpaceDataManager:RespCheckCanApplyJoin(ret)
  if CheckHttpRpcRet(ret) then
    if ret.code == ErrorCode.OK then
      if self.data.checkCanJoinSeq ~= nil then
        threadpool:notify(self.data.checkCanJoinSeq, ErrorCode.OK, "ok")
      end
      return
    else
      ShowGameTips(ret.msg)
    end
  else
    ShowGameTips(GetS(32252))
  end
  if self.data.checkCanJoinSeq ~= nil then
    threadpool:notify(self.data.checkCanJoinSeq, ErrorCode.OK, "notOk")
  end
end

function WorkSpaceDataManager:ReqWorkSpacesInfoByUins(uins, callBack, userData)
  if not self:isOpen() then
    return
  end
  local num = #(uins or {})
  if num == 0 then
    return {}, {}, userData
  end
  local seq
  if not callBack then
    seq = gen_gid()
  end
  local uinStr = table.concat(uins, "-")
  local url = self:getRequireUrl("studio_query_uins", {uins = uinStr})
  ns_http.func.rpc(url, function(...)
    self:RespWorkSpacesInfoByUins(...)
  end, {
    uins = uins,
    userData = userData,
    seq = seq,
    callBack = callBack
  }, nil, true)
  if seq then
    local code, ret1, ret2, ret3 = threadpool:wait(seq, 5)
    return ret1 or {}, ret2 or {}, ret3 or {}
  end
end

function WorkSpaceDataManager:RespWorkSpacesInfoByUins(ret, userData)
  local workSpaceByUin = {}
  local workSpaces = {}
  if CheckHttpRpcRet(ret) and ret.code == ErrorCode.OK then
    local uinsKey = {}
    for index, uin in ipairs(userData.uins) do
      uinsKey[uin] = 1
    end
    for index, workInfo in ipairs(ret.data) do
      workInfo.member_uin = tonumber(workInfo.member_uin)
      if uinsKey[workInfo.member_uin] then
        local tempData = {}
        tempData.workName = workInfo.studio_name
        tempData.workSpaceId = workInfo.studio_id
        tempData.level = workInfo.level
        tempData.vip = workInfo.vip
        tempData.authentication = workInfo.vip == 1
        tempData.mVip = workInfo.member_vip
        tempData.uin = workInfo.member_uin
        table.insert(workSpaces, tempData)
        workSpaceByUin[workInfo.member_uin] = tempData
      end
    end
  end
  if not self:isOpen() then
    workSpaces = {}
    workSpaceByUin = {}
  end
  if userData.seq then
    threadpool:notify(userData.seq, ErrorCode.OK, workSpaces, workSpaceByUin, userData.userData)
  elseif userData.callBack then
    userData.callBack(workSpaces, workSpaceByUin, userData.userData)
  end
end

function WorkSpaceDataManager:ReqConfirmVipInvite(accept)
  local param = {accept = accept}
  local url = self:getRequireUrl("studio_invite_vip_confirm", param)
  ns_http.func.rpc(url, function(...)
    self:RespConfirmVipInvite(...)
  end, param, nil, true)
end

function WorkSpaceDataManager:RespConfirmVipInvite(ret, param)
  if CheckHttpRpcRet(ret) then
    if ret.code == ErrorCode.OK then
      if param and param.accept == 1 then
        ShowGameTips(GetS(60107), 1)
        self:InitWorkInfo()
      elseif param and param.accept == 0 then
        ShowGameTips(GetS(60108), 1)
      end
    else
      ShowGameTips(ret.msg, 3)
    end
  end
end

function WorkSpaceDataManager:ChangeWorkSpaceInfo(_name, _desc, _notic, _switch, _head)
  local head = 0
  local _allow_join = _switch
  local contact = 0
  local param = {
    name = _name or "",
    description = _desc or "",
    notice = _notic or "",
    allow_join = _allow_join or 1
  }
  if nil ~= _head then
    param = {
      head = _head,
      name = _name or "",
      description = _desc or "",
      notice = _notic or "",
      allow_join = _allow_join or 1
    }
  end
  local url = self:getRequireUrl("studio_change_profile", param)
  ns_http.func.rpc(url, function(...)
    self:RespChangeWorkSpaceInfo(...)
  end, param, nil, true)
end

function WorkSpaceDataManager:RespChangeWorkSpaceInfo(ret, param)
  if CheckHttpRpcRet(ret) then
    if nil ~= ret then
      if ret.code == ErrorCode.OK then
        if ret.data then
          if not ret.data.req_audit then
            local workData = self:GetWorkSpaceInfo(workSpaceId)
            if param and param.allow_join then
              workData.allow_join = param.allow_join
              ShowGameTips(GetS(542))
            end
          else
            ShowGameTips(GetS(60011))
          end
        else
          ShowGameTips(GetS(60011))
        end
      else
        ShowGameTips(GetS(60012) .. ":" .. ret.msg)
      end
    else
      print("[WorkSpaceDataManager:RespChangeWorkSpaceInfo] error!")
    end
  end
end

function WorkSpaceDataManager:InviteMember(uin, desc)
  local param = {member_uin = uin, letter = desc}
  local url = self:getRequireUrl("studio_invite_member", param)
  ns_http.func.rpc(url, function(...)
    self:RespInviteMember(...)
  end, param, nil, true)
end

function WorkSpaceDataManager:RespInviteMember(ret, param)
  if CheckHttpRpcRet(ret) and nil ~= ret then
    if ret.code == ErrorCode.OK then
      ShowGameTips(GetS(60013))
    else
      ShowGameTips(ret.msg)
    end
  end
end

function WorkSpaceDataManager:ApplyMemberJoin(_uin, _accept)
  local param = {member_uin = _uin, accept = _accept}
  local url = self:getRequireUrl("studio_join_audit", param)
  ns_http.func.rpc(url, function(...)
    self:RespApplyMemberJoin(...)
  end, param, nil, true)
end

function WorkSpaceDataManager:RespApplyMemberJoin(ret, param)
  if CheckHttpRpcRet(ret) then
    if ret.code == ErrorCode.OK then
      print("\229\183\165\228\189\156\229\174\164\229\144\140\230\132\143/\230\139\146\231\187\157\231\148\179\232\175\183\230\136\144\229\138\159!")
    elseif ret.msg then
      ShowGameTips(ret.msg)
    end
    local status = param.accept + 2
    self:OnDealRequestList(param.member_uin, status, ret.code)
    if IsUIFrameShown("WorkSpaceApplyList") then
      GetInst("UIManager"):GetCtrl("WorkSpaceApplyList"):RefreshTableView(1, param.member_uin, status, ret.code)
    end
    if IsUIFrameShown("WorkSpaceMemberList") then
      GetInst("UIManager"):GetCtrl("WorkSpaceMemberList"):UpdateRedTag()
    end
  elseif nil ~= ret then
    print("[WorkSpaceDataManager:RespApplyMemberJoin] error:", ret.code, ret.msg)
  else
    print("[WorkSpaceDataManager:RespApplyMemberJoin] error!")
  end
end

function WorkSpaceDataManager:ApplyMemberLeave(_uin, _accept)
  local param = {member_uin = _uin, accept = _accept}
  local url = self:getRequireUrl("studio_quit_audit", param)
  ns_http.func.rpc(url, function(...)
    self:RespApplyMemberLeave(...)
  end, param, nil, true)
end

function WorkSpaceDataManager:RespApplyMemberLeave(ret, param)
  if CheckHttpRpcRet(ret) then
    if ret.code == ErrorCode.OK then
      print("\229\183\165\228\189\156\229\174\164\229\144\140\230\132\143/\230\139\146\231\187\157\233\128\128\229\135\186\230\136\144\229\138\159!")
    elseif ret.msg then
      ShowGameTips(ret.msg)
    end
    local status = param.accept + 2
    self:OnDealRequestList(param.member_uin, status, ret.code)
    if IsUIFrameShown("WorkSpaceApplyList") then
      GetInst("UIManager"):GetCtrl("WorkSpaceApplyList"):RefreshTableView(2, param.member_uin, status, ret.code)
    end
    if IsUIFrameShown("WorkSpaceMemberList") then
      GetInst("UIManager"):GetCtrl("WorkSpaceMemberList"):UpdateRedTag()
    end
  elseif nil ~= ret then
    print("[WorkSpaceDataManager:RespApplyMemberJoin] error:", ret.code, ret.msg)
  else
    print("[WorkSpaceDataManager:RespApplyMemberJoin] error!")
  end
end

function WorkSpaceDataManager:ReqWorkSpaceRequestList(workSpaceId)
  local workData = self:GetWorkSpaceInfo(workSpaceId)
  if not workData or not workData.uin then
    print("[WorkSpaceDataManager:ReqWorkSpaceRequestList] workData nil")
    return
  end
  if workData.requestTime and os.time() - workData.requestTime <= self.data.workSpaceInfoCacheTime then
    print("[WorkSpaceDataManager:ReqWorkSpaceRequestList] workData.requestTime:" .. tostring(os.time() - workData.requestTime))
    return
  end
  workData.requestTime = os.time()
  if workData.isReqingRequestList then
    print("[WorkSpaceDataManager:ReqWorkSpaceRequestList] isReqingRequestList")
    return
  end
  local url = self:getRequireUrl("studio_get_request")
  ns_http.func.rpc(url, function(...)
    self:RespWorkSpaceRequestList(...)
  end, workSpaceId, nil, true)
  print("WorkSpaceDataManager:ReqWorkSpaceRequestList end")
end

function WorkSpaceDataManager:RespWorkSpaceRequestList(ret, workSpaceId)
  if CheckHttpRpcRet(ret) and ret.code == ErrorCode.OK then
    local workData = self:GetWorkSpaceInfo(workSpaceId)
    if workData then
      local uinList = {}
      for i = 1, #ret.data do
        local tmp = ret.data[i]
        local tmpData = {}
        tmpData.uin = tonumber(tmp.uin)
        tmpData.op = tmp.op
        tmpData.op_uin = tmp.op_uin
        tmpData.op_time = tmp.op_time
        tmpData.status = tmp.state
        if 2 == tmpData.status then
          tmpData.status = 3
        elseif 3 == tmpData.status then
          tmpData.status = 2
        end
        table.insert(uinList, tmp.op_uin)
        workData.requestList[i] = tmpData
      end
      self:ReqRequestList(uinList)
    end
  elseif ret and ret.code and ret.msg then
    print("[WorkSpaceDataManager:RespWorkSpaceRequestList] error:", ret.code, ret.msg)
  else
    print("[WorkSpaceDataManager:RespWorkSpaceRequestList] error")
  end
end

function WorkSpaceDataManager:ReqRequestList(uinList)
  if not uinList or #uinList == 0 then
    return
  end
  local uinlist = table.concat(uinList, ",")
  local myuin = AccountManager:getUin()
  local url = g_http_root_map .. "miniw/profile/?act=getProfileBatch&op_uin_list=" .. uinlist .. "&" .. http_getS1Map(myuin)
  ns_http.func.rpc(url, function(...)
    self:RespRequestList(...)
  end, nil, nil, true)
end

function WorkSpaceDataManager:RespRequestList(ret)
  if CheckHttpRpcRet(ret) == false then
    return
  end
  local workData = self:GetWorkSpaceInfo()
  if workData then
    local requestList = workData.requestList
    if requestList then
      for idx, roleData in pairs(ret) do
        local info = requestList[idx]
        if info then
          self:RequestListInfoParse(info, roleData)
        end
      end
      workData.isReqingRequestList = false
    end
  end
end

function WorkSpaceDataManager:RequestListInfoParse(info, roleData)
  local uin = roleData.uin
  local profile = roleData.profile
  info.gender = profile.gender or 0
  info.name = ""
  info.SkinID = 0
  info.Model = 0
  info.head_frame_id = profile.head_frame_id
  if profile.RoleInfo then
    info.name = profile.RoleInfo.NickName or ""
    info.SkinID = profile.RoleInfo.SkinID or 0
    info.Model = profile.RoleInfo.Model or 0
  end
  if 0 >= info.Model then
    info.Model = 2
  end
  local header = profile.header
  if header and header.url then
    if AccountManager:getUin() ~= uin and profile.black_stat and (profile.black_stat == 1 or profile.black_stat == 2) then
      info.headIndexFile = "ui/snap_jubao.png"
      info.head_url = nil
    else
      info.head_checked = header.checked or 0
      if info.head_checked == 2 then
        info.head_url = "f"
      else
        info.head_url = header.url
      end
    end
  elseif info.Model and info.SkinID then
    info.head_url = ""
    if AccountManager:getUin() ~= uin and profile.black_stat and (profile.black_stat == 1 or profile.black_stat == 2) then
      info.headIndexFile = "ui/snap_jubao.png"
    elseif AccountManager:getUin() == uin then
      info.headIndexFile = "ui/roleicons/" .. GetHeadIconIndex() .. ".png"
    else
      info.headIndexFile = "ui/roleicons/" .. GetHeadIconIndex(info.Model, info.SkinID) .. ".png"
    end
  end
  local url_ = info.head_url
  if url_ and 3 < #url_ then
    local file_name_ = g_photo_root .. getHttpUrlLastPart(url_) .. "_"
    info.headIndexFile = file_name_
  elseif url_ == "d" then
    info.headIndexFile = "ui/roleicons/" .. GetHeadIconIndex() .. ".png"
  end
end

function WorkSpaceDataManager:ReqWorkSpaceList(param, call_back)
  param = param or {}
  param.page = param.page or 1
  param.page_size = param.page_size or 6
  local url = self:getRequireUrl("studio_get_list", param)
  ns_http.func.rpc(url, call_back, param, nil, true)
end

function WorkSpaceDataManager:RespWorkSpaceList(ret)
  if not CheckHttpRpcRet(ret) or ret.code == ErrorCode.OK then
  end
end

function WorkSpaceDataManager:ReqSearchWorkSpaceList(param, call_back)
  param = param or {}
  param.page = param.page or 1
  param.page_size = param.page_size or 6
  local url = self:getRequireUrl("studio_search", param)
  ns_http.func.rpc(url, call_back, param, nil, true)
end

function WorkSpaceDataManager:ReqPreRegisterStudio(call_back)
  local url = self:getRequireUrl("studio_query_registry", {})
  ns_http.func.rpc(url, call_back, param, nil, true)
end

function WorkSpaceDataManager:ReqRegisterStudio(_head, _name, _desc, _contact, call_back)
  local param = {
    head = _head,
    name = _name,
    description = _desc,
    contact = _contact
  }
  if self:isOpen() then
    local url = self:getRequireUrl("studio_register", param)
    ns_http.func.rpc(url, call_back, param, nil, true)
  end
end

function WorkSpaceDataManager:ReqQueryDetail(workSpaceId, call_back)
  if not self:isOpen() then
    return
  end
  local url = self:getRequireUrl("studio_query_detail", {studio_id = workSpaceId})
  local param = {}
  param.workSpaceId = workSpaceId
  ns_http.func.rpc(url, call_back, param, nil, true)
end

function WorkSpaceDataManager:ReqWorkSpaceBanner(callback)
  if self.bannerPic or self.bannerUrl then
    return
  end
  GetInst("VisualCfgMgr"):ReqCfg(self.def_cfgKey, function(code, ret)
    if code == 0 then
      self:InitCfg(callback)
    end
  end)
end

function WorkSpaceDataManager:InitCfg(callback)
  local tb = GetInst("VisualCfgMgr"):GetCfg(self.def_cfgKey) or {}
  if not tb.Banner then
    return
  end
  tb = copy_table(tb.Banner)
  self.bannerPic = tb.Picture
  self.bannerUrl = tb.Url
  if callback then
    callback(self.bannerPic)
  end
end

function WorkSpaceDataManager:ClickBannerToJump()
  if self.bannerUrl then
    SdkManager:BrowserShowWebpage(self.bannerUrl)
  else
    local url = ClientUrl:GetUrlString("HttpDeveloperCollege", "/wiki/695.html?id=695")
    SdkManager:BrowserShowWebpage(url)
  end
end
