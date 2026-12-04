local ReportManager = Class("ReportManager")
local instance

function ReportManager:GetInst()
  if instance == nil then
    instance = ClassList.ReportManager.instance()
  end
  return instance
end

function ReportManager:Init()
end

function ReportManager:OpenReportView(param)
  if not GetInst("UIManager"):CheckUINeedPkg("ResourceShop") then
    return
  end
  self:SetReportData(param)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/common_comp"
  })
  GetInst("MiniUIManager"):OpenUI("Report", "miniui/miniworld/Report", "ReportAutoGen")
end

function ReportManager:GetTidTypeTbl()
  self.typeTbl = self.typeTbl or {
    map = 101,
    player_center = 102,
    connect_room_ui = 103,
    map_comment = 104,
    room = 106,
    player_dynamic = 107,
    player_dynamic_comment = 108,
    resource_shop = 109,
    cloud_server_room = 110,
    cooperate_mode = 111,
    cloud_server_notice = 112,
    chat = 113,
    connect_room_voice = 114,
    pet_nickname = 115,
    player_center_nickname = 116,
    player_center_mood = 117,
    group_name = 118,
    player_center_avatar = 119,
    map_detail = 121,
    player_center_only = 1102,
    teamup_name = 120
  }
  return self.typeTbl
end

function ReportManager:GetCurTidType()
  if self.data and self.data.tid then
    return self.data.tid
  end
end

function ReportManager:getReportIdByStringId(stringId)
  self.reportIdMap = self.reportIdMap or {
    [500090] = 1,
    [500091] = 2,
    [10532] = 3,
    [500092] = 4,
    [500093] = 5,
    [10700] = 6,
    [10701] = 7,
    [10702] = 8,
    [10703] = 9,
    [10704] = 10,
    [10705] = 11,
    [500094] = 12,
    [999999] = 13,
    [192003] = 14,
    [192004] = 15
  }
  if stringId and 0 < stringId then
    return self.reportIdMap[stringId]
  end
end

function ReportManager:GetNormalSubSelTypeTbl()
  if not self.normalTypeTbl then
    self.normalTypeTbl = {}
    self.normalTypeTbl.stringIdTbl = {
      500090,
      500091,
      10532,
      500092,
      500093,
      10700,
      10701,
      10702,
      10703,
      10704,
      10705,
      500094
    }
    self.normalTypeTbl.count = #self.normalTypeTbl.stringIdTbl
  end
  return self.normalTypeTbl
end

function ReportManager:GetPlayerCenterSubSelTypeTbl()
  if not self.playerCenterTypeTbl then
    self.playerCenterTypeTbl = {
      head = 1,
      nickname = 2,
      mood = 3,
      avatar = 4
    }
    self.playerCenterTypeTbl.stringIdTbl = {
      500095,
      500096,
      500097,
      500098
    }
    self.playerCenterTypeTbl.count = #self.playerCenterTypeTbl.stringIdTbl
  end
  return self.playerCenterTypeTbl
end

function ReportManager:GetRoomVoiceSubSelTypeTbl()
  if not self.roomVoiceTypeTbl then
    self.roomVoiceTypeTbl = {player = 1, player_voice = 2}
    self.roomVoiceTypeTbl.stringIdTbl = {9797, 9798}
    self.roomVoiceTypeTbl.count = #self.roomVoiceTypeTbl.stringIdTbl
  end
  return self.roomVoiceTypeTbl
end

function ReportManager:GetChatSubSelTypeTbl()
  self.chatTypeTbl = self.chatTypeTbl or {
    friendChat = 1,
    groupChat = 2,
    onlineChat = 3,
    cloudServerChat = 4,
    homeLandChat = 5
  }
  return self.chatTypeTbl
end

function ReportManager:GetMapDetailSubSelTypeTbl()
  if not self.mapDetailSelTypeTbl then
    self.mapDetailSelTypeTbl = {aberrant_behavior = 1, map_content = 2}
    self.mapDetailSelTypeTbl.stringIdTbl = {192001, 192002}
    self.mapDetailSelTypeTbl.count = #self.mapDetailSelTypeTbl.stringIdTbl
  end
  return self.mapDetailSelTypeTbl
end

function ReportManager:GetMapDetailAberrantBehaviorSubSelTypeTbl()
  if not self.mapDetailAberrantBehaviorSelTypeTbl then
    self.mapDetailAberrantBehaviorSelTypeTbl = {}
    self.mapDetailAberrantBehaviorSelTypeTbl.stringIdTbl = {
      10532,
      500092,
      500093,
      500090,
      10700,
      10703,
      500091,
      10701,
      10704,
      500094
    }
    self.mapDetailAberrantBehaviorSelTypeTbl.count = #self.mapDetailAberrantBehaviorSelTypeTbl.stringIdTbl
  end
  return self.mapDetailAberrantBehaviorSelTypeTbl
end

function ReportManager:GetMapDetailMapContentSubSelTypeTbl()
  if not self.mapDetailMapContentSelTypeTbl then
    self.mapDetailMapContentSelTypeTbl = {
      map_copy = 1,
      ad_aberrant = 2,
      unfair_play = 3,
      title_cover_unconformable = 4,
      other = 5
    }
    self.mapDetailMapContentSelTypeTbl.stringIdTbl = {
      192003,
      10702,
      10705,
      192004,
      500094
    }
    self.mapDetailMapContentSelTypeTbl.count = #self.mapDetailMapContentSelTypeTbl.stringIdTbl
  end
  return self.mapDetailMapContentSelTypeTbl
end

function ReportManager:SetReportData(param)
  self.data = param
end

function ReportManager:GetReportData()
  return self.data or {}
end

function ReportManager:GetReportUrlByParams(params)
  local url, bNoAddParam = "", false
  if params.tid == self:GetTidTypeTbl().map_detail then
    url = g_http_root .. "miniw/map_content_report?"
    params.act = "report_map"
    local paramStr, md5 = http_getParamMD5(params)
    url = url .. paramStr .. "&md5=" .. md5
    bNoAddParam = true
  else
    url = g_http_root_map .. "miniw/profile?act=player_report2&" .. http_getS1Map()
    for k, v in pairs(params) do
      url = url .. "&" .. k .. "=" .. v
    end
  end
  return url, bNoAddParam
end

function ReportManager:RequestSend(sendData, callback)
  local tb = {
    cid = tostring(self.data.wid),
    ctype = "1",
    standby1 = tostring(sendData.selId1),
    standby2 = tostring(self.data.op_uin)
  }
  standReportEvent("42", "REPORT_CENTER", "ReportButton", "click", tb)
  local params = {}
  params.tid = self.data.tid
  params.op_uin = self.data.op_uin
  params.id = sendData.selId1
  local msg = string.gsub(sendData.msg or "", " ", "")
  params.msg = ns_http.func.url_encode(msg)
  params.select_type = self.data.select_type
  if self.data.tid == self:GetTidTypeTbl().map then
    params.wid = self.data.wid
  elseif self.data.tid == self:GetTidTypeTbl().connect_room_ui then
  elseif self.data.tid == self:GetTidTypeTbl().connect_room_voice then
    local roomVoiceSubSelTypeTbl = self:GetRoomVoiceSubSelTypeTbl()
    if sendData.roomVoiceSubType == roomVoiceSubSelTypeTbl.player then
      params.tid = self:GetTidTypeTbl().connect_room_ui
    elseif sendData.roomVoiceSubType == roomVoiceSubSelTypeTbl.player_voice then
      params.tid = self:GetTidTypeTbl().connect_room_voice
      local roomType = 3
      print("Yome Room type: ", AllRoomManager.RoomType.CloudServer)
      if cache ~= nil and AllRoomManager.RoomType.CloudServer == cache.type then
        local roomInfo = AllRoomManager.CSRoomsList[cache.roomid]
        print("Yome Room info: ", roomInfo)
        if roomInfo then
          roomType = roomInfo.isServer and 2 or 1
        end
      end
      params.ismaster = ClientCurGame:getHostUin() == AccountManager:getUin() and 1 or 0
      params.roomid = GYouMeVoiceMgr:getRoomID()
      params.scene = roomType
      params.type = "voice"
      params.voiceid = self.data.voiceId or ""
      params.node = self.data.node or ""
      params.dir = self.data.dir or ""
    end
  elseif self.data.tid == self:GetTidTypeTbl().map_comment then
    params.wid = self.data.wid
    params.id2 = self.data.id2
    params.id3 = self.data.id3
    params.content = ns_http.func.url_encode(self.data.comentMsg or "")
    params.type = "map_comment"
  elseif self.data.tid == self:GetTidTypeTbl().player_center then
    local playerCenterSubSelTypeTbl = self:GetPlayerCenterSubSelTypeTbl()
    if sendData.playCenterSubType == playerCenterSubSelTypeTbl.head then
      params.tid = self:GetTidTypeTbl().player_center
    elseif sendData.playCenterSubType == playerCenterSubSelTypeTbl.nickname then
      params.tid = self:GetTidTypeTbl().player_center_nickname
      params.nickname = ns_http.func.url_encode(self.data.nickname)
    elseif sendData.playCenterSubType == playerCenterSubSelTypeTbl.mood then
      params.tid = self:GetTidTypeTbl().player_center_mood
      params.mood = ns_http.func.url_encode(self.data.mood)
    elseif sendData.playCenterSubType == playerCenterSubSelTypeTbl.avatar then
      params.tid = self:GetTidTypeTbl().player_center_avatar
      local code, ret = AccountManager:getAccountData():other_query_avatar_all(self.data.op_uin)
      if code == ErrorCode.OK and type(ret) == "table" then
        params.avatar_id = ""
        params.avatar_name = ""
        for k, v in pairs(ret) do
          if v.ts and v.name and GetS(9255) ~= v.name and "default" ~= v.name then
            if string.len(params.avatar_id) == 0 then
              params.avatar_id = k
              params.avatar_name = v.name
            else
              params.avatar_id = params.avatar_id .. "," .. k
              params.avatar_name = params.avatar_name .. "," .. v.name
            end
          end
        end
        MiniLog("ReportAvart ", self.data.op_uin, params.avatar_name)
        params.avatar_name = ns_http.func.url_encode(params.avatar_name)
      end
    end
  elseif self.data.tid == self:GetTidTypeTbl().player_dynamic then
    params.type = "posting"
    params.pid = self.data.pid
  elseif self.data.tid == self:GetTidTypeTbl().player_dynamic_comment then
    params.type = "posting"
    params.pid = self.data.pid
    params.op_create_time = self.data.op_create_time
  elseif self.data.tid == self:GetTidTypeTbl().resource_shop then
    params.uin_goods_id = self.data.uin_goods_id
  elseif self.data.tid == self:GetTidTypeTbl().group_name then
    params.group_id = self.data.group_id
    params.group_name = ns_http.func.url_encode(self.data.group_name)
  elseif self.data.tid == self:GetTidTypeTbl().pet_nickname then
    params.petId = ns_http.func.url_encode(self.data.petId)
    params.petName = ns_http.func.url_encode(self.data.petName)
    params.type = "pet"
  elseif self.data.tid == self:GetTidTypeTbl().player_center_only then
    params.tid = self:GetTidTypeTbl().player_center
  elseif self.data.tid == self:GetTidTypeTbl().room then
    params.wid = self.data.wid or 0
    params.type = "room"
  elseif self.data.tid == self:GetTidTypeTbl().cooperate_mode then
    params.wid = self.data.wid or 0
  elseif self.data.tid == self:GetTidTypeTbl().cloud_server_room then
    local roomId = self.data.roomId
    if not roomId then
      local _, csroomid = getRoomUinAndRoomID(GetCurrentCSRoomId())
      roomId = csroomid or 1
    end
    params.room_id = roomId
    params.wid = self.data.wid or 0
  elseif self.data.tid == self:GetTidTypeTbl().cloud_server_notice then
    local roomId = self.data.roomId
    if not roomId then
      local _, csroomid = getRoomUinAndRoomID(GetCurrentCSRoomId())
      roomId = csroomid or 1
    end
    params.room_id = roomId
    params.wid = self.data.wid or 0
  elseif self.data.tid == self:GetTidTypeTbl().chat then
    params.chat_time = self.data.chatTime or 0
    params.content = ns_http.func.url_encode(self.data.content)
    params.chatType = self.data.chatType
    params.chatExt = self.data.chatExt
  elseif self.data.tid == self:GetTidTypeTbl().map_detail then
    params.tid = GetInst("ReportManager"):GetTidTypeTbl().map
    if sendData.mapDetailSubType == GetInst("ReportManager"):GetMapDetailSubSelTypeTbl().map_content and (sendData.subSelId == GetInst("ReportManager"):GetMapDetailMapContentSubSelTypeTbl().map_copy or sendData.subSelId == GetInst("ReportManager"):GetMapDetailMapContentSubSelTypeTbl().title_cover_unconformable) then
      params.tid = GetInst("ReportManager"):GetTidTypeTbl().map_detail
    end
    params.wid = self.data.wid
    params.main_id = sendData.mapDetailSubType
    params.proof_wid = sendData.proof_wid or ""
    params.nickname = ns_http.func.url_encode(self.data.nickname or "")
    if sendData.cdnFileTbl then
      params.proof_pictures = ""
      for i, v in ipairs(sendData.cdnFileTbl) do
        if i == 1 then
          params.proof_pictures = v
        else
          params.proof_pictures = params.proof_pictures .. "," .. v
        end
      end
      params.proof_pictures = ns_http.func.url_encode(params.proof_pictures)
    end
  elseif self.data.tid == self:GetTidTypeTbl().teamup_name then
    params.team_name = ns_http.func.url_encode(self.data.team_name or "")
    params.team_id = self.data.team_id or 0
  end
  local url, bNoAddParam = self:GetReportUrlByParams(params)
  print("ReportManager:RequestSend=", url)
  ShowLoadLoopFrame(true, "func:ReportManager:RequestSend")
  ns_http.func.rpc(url, function(ret)
    ShowLoadLoopFrame(false)
    if ret then
      if ret.ret == 0 then
        ShowGameTips(GetS(4745), 3)
        local data = self:GetReportData()
        if data and data.callback then
          data.callback()
        end
      elseif ret.ret == 1 then
        ShowGameTips(ret.data.msg)
      elseif ret.ret == 103 then
        ShowGameTips(GetS(10537), 3)
      elseif ret.ret then
        ShowGameTips(GetS(4729) .. "(" .. ret.ret .. ")", 3)
      else
        ShowGameTips(GetS(4729), 3)
      end
    else
      ShowGameTips(GetS(4729), 3)
    end
    if callback then
      callback()
    end
  end, nil, nil, true, bNoAddParam)
end
