local QQMusicPlayerManager = Class("QQMusicPlayerManager")
local instance

function QQMusicPlayerManager:GetInst()
  if instance == nil then
    instance = ClassList.QQMusicPlayerManager.instance()
  end
  return instance
end

function QQMusicPlayerManager:Init()
  self.m_data = {
    isAllowAdd = false,
    musicOpenStatus = nil,
    isMapSettingOpen = nil
  }
  self.m_EnterWorldMsg = nil
  self.m_downLoadingMap = {}
  self.m_encodingMap = {}
  self.m_2bEncodeMap = {}
  if CSOWorldMgr then
    CSOWorldMgr:addCallback(function()
      self:OnRecvWdesc()
    end)
  end
end

function QQMusicPlayerManager:InitUI()
  if GetClientInfo():isPureServer() == true then
    return
  end
  if IsMusicPlayerBlackList() then
    return
  end
  if self:IsMusicPlayerOpened() then
    if IsInHomeLandMap and IsInHomeLandMap() then
      return
    end
    if GetInst("MiniUIManager"):GetUI("QQMusicPlayerAutoGen") == nil then
      self.bInit = false
    end
    if not self.bInit then
      self:SetIsAllowAddMusic(self:IsAllowAddMusicDefault())
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/QQMusicPlayer"
      })
      local param = {}
      GetInst("MiniUIManager"):OpenUI("QQMusicPlayer", "miniui/miniworld/QQMusicPlayer", "QQMusicPlayerAutoGen")
      self.autogen = GetInst("MiniUIManager"):GetUI("QQMusicPlayerAutoGen")
      self.bInit = true
    else
      if self.autogen and self.autogen.ctrl and self.autogen.ctrl.InitData then
        self.autogen.ctrl:InitData()
      end
      GetInst("MiniUIManager"):ShowUI("QQMusicPlayerAutoGen")
    end
    self:UpdateOpenStatusUI()
    local ctrl = self:GetController()
    if ctrl and self.m_EnterWorldMsg then
      ctrl:RecvOperaterMsg(self.m_EnterWorldMsg)
      self.m_EnterWorldMsg = nil
    end
  end
end

function QQMusicPlayerManager:OnEnterGame()
  if GetInst("MiniUIManager"):GetUI("QQMusicPlayerAutoGen") == nil then
    return
  end
  self:LeaderRefreshNotify()
  if self:IsShowInsertUI() and 2 == self:GetGameMode2() then
    self:SetIsAllowAddMusic(self:IsAllowAddMusicDefault())
  end
  if IsMusicPlayerBlackList() then
    self:CloseUI()
  end
  self:DoMapSettingOpen()
end

function QQMusicPlayerManager:DoMapSettingOpen()
  local mode = self:GetGameMode()
  if not self:IsShowInsertUI() and not mode == 1 then
    return
  end
  self:UpdateMapSettingOpen()
  if GetInst("MiniUIManager"):GetUI("QQMusicPlayerAutoGen") then
    if self.m_data.isMapSettingOpen == true then
      local ctrl = self:GetController()
      if ctrl then
        ctrl:ReqSwitch(true)
      end
    elseif self.m_data.isMapSettingOpen == false then
      local ctrl = self:GetController()
      if ctrl then
        ctrl:ReqSwitch(false)
      end
    end
  end
  if self:IsShowInsertUI() and self.m_data.isMapSettingOpen ~= nil then
    RentPermitsMgr:SetPermitValue(0, CS_PERMIT_ChatBubble, self.m_data.isMapSettingOpen, function()
    end)
  end
end

function QQMusicPlayerManager:OnRecvWdesc()
  if not CurWorld then
    return
  end
  self:DoMapSettingOpen()
end

function QQMusicPlayerManager:ShowUI()
  if GetClientInfo():isPureServer() == true then
    return
  end
  if IsInHomeLandMap and IsInHomeLandMap() then
    return
  end
  if IsMusicPlayerBlackList() then
    return
  end
  if self:IsMusicPlayerOpened() and self.bInit then
    GetInst("MiniUIManager"):ShowUI("QQMusicPlayerAutoGen")
    if getglobal("RoomUIFrame"):IsShown() then
      local ctrl = self:GetController()
      if ctrl and ctrl.ShowRoomBuoy then
        ctrl:ShowRoomBuoy()
      end
    end
  end
end

function QQMusicPlayerManager:CloseUI()
  if GetClientInfo():isPureServer() == true then
    return
  end
  if self:IsMusicPlayerOpened() and self.bInit then
    GetInst("MiniUIManager"):CloseUI("QQMusicPlayerAutoGen")
    self.bInit = false
  end
end

function QQMusicPlayerManager:ResetData()
  self:SetIsAllowAddMusic(self:IsAllowAddMusicDefault())
  if ns_version and ns_version.music_player and ns_version.music_player.default_setting then
    self:SetOpenStatus(ns_version.music_player.default_setting, false)
  end
end

function QQMusicPlayerManager:HideUI()
  if GetClientInfo():isPureServer() == true then
    return
  end
  if self:IsMusicPlayerOpened() and self.bInit then
    GetInst("MiniUIManager"):HideUI("QQMusicPlayerAutoGen")
  end
end

function QQMusicPlayerManager:ShowRoomBuoy()
  local ctrl = self:GetController()
  if ctrl and ctrl.ShowRoomBuoy then
    ctrl:ShowRoomBuoy()
  end
end

function QQMusicPlayerManager:HideRoomBuoy()
  local ctrl = self:GetController()
  if ctrl and ctrl.HideRoomBuoy then
    ctrl:HideRoomBuoy()
  end
end

function QQMusicPlayerManager:QuitUI()
  if GetClientInfo():isPureServer() == true then
    return
  end
  local ctrl = self:GetController()
  if ctrl then
    ctrl:ReqQuit()
  end
end

function QQMusicPlayerManager:ChangeMusicPlayerSwitch(open)
  if GetClientInfo():isPureServer() == true then
    return
  end
  local ctrl = self:GetController()
  if ctrl then
    ctrl:ReqSwitch(open)
  end
  if (self:GetGameMode() == 2 or self:GetGameMode() == 3) and (IsRoomOwner() or self:IsCloudServerRoomRuleOwner()) then
    GetIWorldConfig():setGameData("QQMPOpenVal", open and 1 or 2)
    if open then
      self:SetMusicVolume(1)
    end
  end
end

function QQMusicPlayerManager:CheckSelfSwitchCanOp(open)
  if GetClientInfo():isPureServer() == true then
    return
  end
  if self:GetGameMode() == 2 or self:GetGameMode() == 3 then
    if IsRoomOwner() or self:IsCloudServerRoomRuleOwner() then
      return true
    elseif self.m_data.musicOpenStatus == 1 then
      return true
    else
      return not open
    end
  else
    return true
  end
end

function QQMusicPlayerManager:ChangeMusicPlayerSwitchPersonal(open)
  if GetClientInfo():isPureServer() == true then
    return
  end
  local openStatus = open and 1 or 2
  if self:GetGameMode() == 2 or self:GetGameMode() == 3 then
    if IsRoomOwner() or self:IsCloudServerRoomRuleOwner() then
      self:ChangeMusicPlayerSwitch(open)
      GetIWorldConfig():setGameData("QQMPOpenVal", openStatus)
    elseif self.m_data.musicOpenStatus == 1 then
      if openStatus == 1 then
        self:ShowUI()
        self:SetMusicVolume(1)
      else
        self:HideUI()
        self:SetMusicVolume(0)
      end
      GetIWorldConfig():setGameData("QQMPOpenVal", openStatus)
    end
  else
    self:ChangeMusicPlayerSwitch(open)
    GetIWorldConfig():setGameData("QQMPOpenVal", openStatus)
  end
end

function QQMusicPlayerManager:ClearUp()
  if GetClientInfo():isPureServer() == true then
    return
  end
  local ctrl = self:GetController()
  if ctrl then
    ctrl:OnQuit()
  end
end

function QQMusicPlayerManager:IsMusicPlayerOpened()
  if ns_version == nil or ns_version.music_player == nil then
    return false
  end
  local b_open = check_apiid_ver_conditions(ns_version.music_player, false)
  if b_open then
    local mode = self:GetGameMode()
    b_open = self:CheckModeCondition(mode, ns_version.music_player)
    if 1 == mode and b_open and b_open then
      b_open = self:CheckWorldTypeCondition(ns_version.music_player)
    end
  end
  return b_open
end

function QQMusicPlayerManager:GetRecommendList()
  if ns_version and ns_version.music_player then
    local data = {}
    local songIdTbl = {}
    for key, value in ipairs(ns_version.music_player.new_recommend_list or {}) do
      if not songIdTbl[value] then
        data[#data + 1] = value
        songIdTbl[value] = true
      end
    end
    return data
  end
  return nil
end

function QQMusicPlayerManager:GetController()
  local autogen = GetInst("MiniUIManager"):GetUI("QQMusicPlayerAutoGen")
  if autogen and autogen.ctrl then
    return autogen.ctrl
  end
  return nil
end

function QQMusicPlayerManager:CheckModeCondition(mode, condition_configs)
  if condition_configs.mode then
    local pos_ = string.find("," .. condition_configs.mode .. ",", "," .. tostring(mode) .. ",")
    if pos_ then
    else
      return false
    end
  end
  return true
end

function QQMusicPlayerManager:CheckWorldTypeCondition(condition_configs)
  if condition_configs.world_type and ClientCurGame and ClientCurGame:isInGame() and CurWorld then
    local worldDesc = AccountManager:findWorldDesc(CurWorld:getOWID())
    if worldDesc and worldDesc.worldtype then
      local pos_ = string.find("," .. condition_configs.world_type .. ",", "," .. worldDesc.worldtype .. ",")
      if pos_ then
      else
        return false
      end
    end
  end
  return true
end

function QQMusicPlayerManager:GetGameMode()
  local mode = 0
  if AccountManager:getMultiPlayer() == 0 then
    mode = 1
  elseif ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() then
    mode = 3
  else
    mode = 2
  end
  return mode
end

function QQMusicPlayerManager:GetGameMode2()
  local mode = 0
  if AccountManager:getMultiPlayer() == 0 then
    mode = 1
  elseif ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() then
    local roomid = GetCurrentCSRoomId()
    if 36 <= #roomid then
      mode = 4
    else
      mode = 3
    end
  else
    mode = 2
  end
  return mode
end

function QQMusicPlayerManager:SupplyRoomId(url, uin)
  local mode = self:GetGameMode2()
  local room_id
  if mode == 1 then
    room_id = ""
    url = url .. "&room_id=" .. room_id
  elseif mode == 2 then
    room_id = tostring(uin)
    url = url .. "&room_id=" .. room_id
  elseif mode == 3 or mode == 4 then
    room_id = GetCurrentCSRoomId()
    url = url .. "&room_id=" .. room_id
  end
  return url
end

function QQMusicPlayerManager:IsAllowAddMusicDefault()
  local defaultConfigVal = 0
  if ns_version.music_player then
    defaultConfigVal = ns_version.music_player.default_allow_insert
  end
  return defaultConfigVal == 1
end

function QQMusicPlayerManager:GetIsAllowAddMusic()
  return self.m_data.isAllowAdd
end

function QQMusicPlayerManager:SetIsAllowAddMusic(value)
  self.m_data.isAllowAdd = value
end

function QQMusicPlayerManager:IsAllowChangeAuthAddMusic()
  local model = self:GetGameMode()
  if model <= 1 then
    return false
  end
  if ns_version and ns_version.music_player and ns_version.music_player.show_allow_insert then
    local pos = string.find(ns_version.music_player.show_allow_insert, tostring(model - 1), 1, true)
    if pos then
      return true
    end
  end
  return false
end

function QQMusicPlayerManager:IsShowInsertUI()
  local mode = self:GetGameMode()
  if 3 == mode then
    return self:IsCloudServerRoomRuleOwner()
  elseif 2 == mode and IsRoomOwner() then
    return true
  end
  return false
end

function QQMusicPlayerManager:IsCloudServerRoomRuleOwner()
  if GetClientInfo():isPureServer() then
    if IsCloudServerRoomOwner() then
      return true
    end
    if ClientCurGame and ClientCurGame.getGameLeaderUin then
      local gameLeaderUin = ClientCurGame:getGameLeaderUin() or 0
      if 0 < gameLeaderUin then
        return gameLeaderUin == AccountManager:getUin()
      end
    end
    return false
  end
  if CheckIsNeeModify() then
    if ClientCurGame and ClientCurGame.getGameLeaderUin then
      local gameLeaderUin = ClientCurGame:getGameLeaderUin() or 0
      if 0 < gameLeaderUin then
        return gameLeaderUin == AccountManager:getUin()
      end
    end
    return IsCloudServerRoomOwner()
  elseif IsCloudServerRoomOwner() then
    return true
  end
  return false
end

function QQMusicPlayerManager:GetOpenStatus()
  if IsMusicPlayerBlackList() then
    return 2
  end
  local open_status = self.m_data.musicOpenStatus
  local personal_status = GetIWorldConfig():getGameData("QQMPOpenVal")
  if open_status == 1 then
    if personal_status == 0 then
      return open_status
    else
      if self.m_data.isMapSettingOpen == true then
        return 1
      elseif self.m_data.isMapSettingOpen == false then
        return 2
      end
      return personal_status
    end
  else
    return 2
  end
end

function QQMusicPlayerManager:SetOpenStatus(openStatus, isUpdateUI, isBroadcast)
  self.m_data.musicOpenStatus = openStatus
  self.m_data.isMapSettingOpen = nil
  if isUpdateUI then
    self:UpdateOpenStatusUI()
  end
  self:refreshBkgMusic()
  if isBroadcast and self.m_data.musicOpenStatus == 1 then
    local personal_status = GetIWorldConfig():getGameData("QQMPOpenVal")
    if personal_status == 0 or personal_status == 1 then
      self:SetMusicVolume(1)
    else
      self:SetMusicVolume(0)
    end
  end
end

function QQMusicPlayerManager:refreshBkgMusic()
  if not GetClientInfo():isPureServer() and self:IsMusicPlayerOpened() and ClientCurGame and ClientCurGame:isInGame() then
    if self:GetOpenStatus() == 1 then
      self.m_data.BgMusicOpenVal = GetIWorldConfig():getGameData("musicopen")
      GetIWorldConfig():setGameData("musicopen", 0)
    else
      local val = self.m_data.BgMusicOpenVal
      if val then
        GetIWorldConfig():setGameData("musicopen", val)
        self.m_data.BgMusicOpenVal = nil
      end
    end
  end
end

function QQMusicPlayerManager:UpdateOpenStatusUI()
  local openStatus = self:GetOpenStatus()
  if openStatus == 1 then
    self:ShowUI()
    self:StandReportEventWithParam("SUAPENSION_WINDOW", "-", "view")
  else
    self:HideUI()
  end
end

function QQMusicPlayerManager:OpenUI()
  self:UpdateOpenStatusUI()
end

QQMusicDetails = {}
DetailsQueryList = {}

function QQMusicPlayerManager:isUrlExpire(detail)
  if detail.expire_time and detail.expire_time > os.time() then
    return false
  end
  return true
end

function GetMusicInfoById(song_id)
  print("GetMusicInfoById", song_id)
  if GetInst("QQMusicPlayerManager") then
    if GetClientInfo():isPureServer() == true then
      print("GetMusicInfoById", 111)
      GetInst("QQMusicPlayerManager"):GetMusicDetailByIdForCloudServer(song_id, OnGetMusicInfoById)
    else
      print("GetMusicInfoById", 222)
      local addVal
      if QQMusicPlayerIns and QQMusicPlayerIns:getUinById(song_id) == AccountManager:getUin() then
        addVal = 1
      end
      GetInst("QQMusicPlayerManager"):GetMusicDetailById(song_id, OnGetMusicInfoById, {plugin_from = 1, add = addVal})
    end
  end
end

function OnGetMusicInfoById(song_id)
  local data = QQMusicDetails[song_id]
  print("OnGetMusicInfoById", song_id, data)
  if data and data.song_play_time then
    local duration = tonumber(data.song_play_time)
    local info = QQMusicInfo(data.song_id)
    info.duration = duration * 1000 + 4000
    info.uin = 0
    if QQMusicPlayerIns then
      QQMusicPlayerIns:OnGetMusicInfoById(info)
    end
  else
    local info = QQMusicInfo(song_id)
    info.duration = 0
    info.uin = 0
    if QQMusicPlayerIns then
      QQMusicPlayerIns:OnGetMusicInfoById(info)
    end
  end
end

function GetMusicAddAuth()
  print("GetMusicAddAuth")
  if GetClientInfo():isPureServer() == true then
    return false
  end
  if GetInst("QQMusicPlayerManager") then
    local ret = GetInst("QQMusicPlayerManager"):IsAllowAddMusicDefault()
    return ret and true or false
  end
  return true
end

function GetMusicPlayerOpenStatus()
  print("GetMusicPlayerOpenStatus")
  if GetClientInfo():isPureServer() == true then
    local white = true
    if GetInst("QQMusicPlayerManager") then
      GetInst("QQMusicPlayerManager"):UpdateMapSettingOpen()
      if GetInst("QQMusicPlayerManager").m_data.isMapSettingOpen == true then
        return true, white
      elseif GetInst("QQMusicPlayerManager").m_data.isMapSettingOpen == false then
        return false, white
      end
    end
    return false, white
  end
  if GetInst("QQMusicPlayerManager") then
    local white = GetInst("QQMusicPlayerManager"):IsMusicPlayerOpened()
    white = white and true or false
    GetInst("QQMusicPlayerManager"):UpdateMapSettingOpen()
    if GetInst("QQMusicPlayerManager").m_data.isMapSettingOpen == true then
      return true, white
    elseif GetInst("QQMusicPlayerManager").m_data.isMapSettingOpen == false then
      return false, white
    end
    local personal_status = GetIWorldConfig():getGameData("QQMPOpenVal")
    if personal_status == 0 then
      local defaultConfigVal = 2
      if ns_version.music_player then
        defaultConfigVal = ns_version.music_player.default_setting
      end
      GetInst("QQMusicPlayerManager").m_data.musicOpenStatus = defaultConfigVal
    else
      GetInst("QQMusicPlayerManager").m_data.musicOpenStatus = personal_status
    end
    local switch = GetInst("QQMusicPlayerManager").m_data.musicOpenStatus == 1
    return switch, white
  end
  return true, true
end

function QQMusicPlayerManager:GetMusicDetailByIdForCloudServer(song_id, callback, param)
  Log("GetMusicDetailByIdForCloudServer" .. (song_id or "nil"))
  if QQMusicDetails[song_id] and not self:isUrlExpire(QQMusicDetails[song_id]) then
    if callback then
      callback(song_id)
    end
    return
  end
  local song_id_list = {song_id}
  local plugin_from = 1
  if param and param.plugin_from then
    plugin_from = param.plugin_from
  end
  local params = {
    {
      "act",
      "qqmusic_query_detail"
    },
    {
      "ct",
      tostring(os.time())
    },
    {
      "s2t",
      tostring(os.time())
    },
    {"from", 6},
    {
      "ids",
      table.concat(song_id_list, ",")
    },
    {
      "sub_from",
      self:GetGameMode()
    },
    {
      "uin",
      AccountManager:getUin()
    },
    {
      "plugin_from",
      plugin_from
    },
    {
      "is_allow_add",
      self:GetIsAllowAddMusic() and 1 or 0
    }
  }
  local url = mapservice.getserver() .. "center/music/?"
  local auth = ""
  print("auth_test \229\142\159\229\167\139\229\143\130\230\149\176\232\161\168", params)
  table.sort(params, function(a, b)
    return a[1] < b[1]
  end)
  print("auth_test \230\142\146\229\186\143\229\144\142\229\143\130\230\149\176\232\161\168", params)
  for i, value in ipairs(params) do
    auth = auth .. value[2]
    if 1 < i then
      url = url .. "&"
    end
    url = url .. value[1] .. "=" .. value[2]
  end
  print("auth_test \230\142\146\229\186\143\229\144\142\229\143\130\230\149\176\230\139\188\230\142\165", auth)
  auth = gFunc_urlEscape(auth)
  print("auth_test url_encode", auth)
  auth = auth .. "6tZwR6zAcAkcj2NxMYOBuU1sCl8bphyH"
  print("auth_test \230\139\188\230\142\165key", auth)
  auth = gFunc_getmd5(auth)
  print("auth_test md5", auth)
  url = url .. "&auth=" .. auth
  print("auth_test url", url)
  local _userdata = {idlist = song_id_list}
  if DetailsQueryList[url] then
    table.insert(DetailsQueryList[url], {callback = callback, cloudserver = true})
    return
  end
  DetailsQueryList[url] = {}
  table.insert(DetailsQueryList[url], {callback = callback, cloudserver = true})
  ns_http.func.rpc_string_raw(url, function(ret)
    ret = safe_string2table(ret)
    if ret and ret.code == 0 and ret.data and ret.data.list then
      for k, v in ipairs(ret.data.list) do
        v.song_id = tonumber(v.song_id) or 0
        QQMusicDetails[v.song_id] = v
      end
    end
    if DetailsQueryList[url] then
      for _, value in ipairs(DetailsQueryList[url]) do
        if value.callback then
          if value.cloudserver then
            value.callback(song_id)
          else
            value.callback(ret, _userdata)
          end
        end
      end
      DetailsQueryList[url] = nil
    end
  end, _userdata, nil, true)
end

function QQMusicPlayerManager:GetMusicDetailById(song_id, callback, param)
  Log("GetMusicDetailByIdForCloudServer" .. (song_id or "nil"))
  if QQMusicDetails[song_id] and not self:isUrlExpire(QQMusicDetails[song_id]) then
    if callback then
      callback(song_id, QQMusicDetails[song_id])
    end
    return
  end
  self:GetMusicDetail({song_id}, function()
    if callback then
      callback(song_id, QQMusicDetails[song_id])
    end
  end, param)
end

function QQMusicPlayerManager:GetMusicDetail(song_id_list, callback, param)
  if ns_version.music_player and check_apiid_ver_conditions(ns_version.music_player) then
    song_id_list = song_id_list or {}
    local slist = table.concat(song_id_list, ",")
    local ostime = getServerTime()
    local s2_, s2t_, pure_s2t_ = get_login_sign()
    local url = mapservice.getserver() .. "center/music/?act=qqmusic_query_detail"
    url = url .. "&s2t=" .. tostring(pure_s2t_) .. "&ct=" .. tostring(ostime) .. "&from=2" .. "&v2=1"
    url = url .. "&ids=" .. slist
    local uin = AccountManager:getUin() or get_default_uin()
    local md5 = gFunc_getmd5(ostime .. s2_ .. uin)
    if param and type(param) == "table" and param.sub_from then
      url = url .. "&auth=" .. md5 .. "&sub_from=" .. tostring(param.sub_from)
    else
      url = url .. "&auth=" .. md5 .. "&sub_from=" .. self:GetGameMode()
    end
    if param and type(param) == "table" then
      if param.add then
        local worldDesc = AccountManager:getCurWorldDesc()
        local gameLabel = ""
        if worldDesc then
          gameLabel = worldDesc.gameLabel
        elseif g_ScreenshotShareRoomDesc and g_ScreenshotShareRoomDesc.gameLabel then
          gameLabel = g_ScreenshotShareRoomDesc.gameLabel
        else
          gameLabel = ""
        end
        local style = self:GetRoomStyle() or 0
        url = url .. "&add=" .. tostring(param.add) .. "&game_label=" .. gameLabel .. "&style=" .. tostring(style + 1)
      end
      if param.plugin_from then
        url = url .. "&plugin_from=" .. tostring(param.plugin_from)
      end
    end
    local is_allow_add = self:GetIsAllowAddMusic() and 1 or 0
    url = url .. "&is_allow_add=" .. tostring(is_allow_add)
    if GetIWorldConfig().getGameData then
      local personal_status = GetIWorldConfig():getGameData("QQMPOpenVal")
      local val = personal_status == 1 and 1 or 0
      url = url .. "&open_setting=" .. tostring(val)
    end
    url = self:SupplyRoomId(url, uin)
    local _userdata = {idlist = song_id_list}
    if DetailsQueryList[url] then
      table.insert(DetailsQueryList[url], {callback = callback, cloudserver = false})
      return
    end
    DetailsQueryList[url] = {}
    table.insert(DetailsQueryList[url], {callback = callback, cloudserver = false})
    ns_http.func.rpc(url, function(ret)
      ret = ret or {}
      if ret.code == 0 and ret.data and ret.data.list then
        for k, v in ipairs(ret.data.list) do
          v.song_id = tonumber(v.song_id) or 0
          QQMusicDetails[v.song_id] = v
        end
      end
      if DetailsQueryList[url] then
        for _, value in ipairs(DetailsQueryList[url]) do
          if value.callback then
            if value.cloudserver then
              value.callback(song_id_list[0] and tonumber(song_id_list[0]))
            else
              value.callback(ret, _userdata)
            end
          end
        end
        DetailsQueryList[url] = nil
      end
    end, _userdata, nil, true)
  end
end

function QQMusicPlayerManager:GetMusicSearch(txt, page, page_size, callback, param)
  local url = mapservice.getserver() .. "center/music/?act=qqmusic_search"
  local s2_, s2t_, pure_s2t_ = get_login_sign()
  local ostime = getServerTime()
  url = url .. "&st=" .. tostring(pure_s2t_) .. "&ct=" .. tostring(ostime) .. "&from=2"
  url = url .. "&txt=" .. tostring(txt) .. "&page=" .. tostring(page) .. "&page_size=" .. tostring(page_size) .. "&v2=1"
  local uin = AccountManager:getUin() or get_default_uin()
  local md5 = gFunc_getmd5(ostime .. s2_ .. uin)
  if param and type(param) == "table" and param.sub_from then
    url = url .. "&auth=" .. md5 .. "&sub_from=" .. tostring(param.sub_from)
  else
    url = url .. "&auth=" .. md5 .. "&sub_from=" .. self:GetGameMode()
  end
  if param and type(param) == "table" and param.plugin_from then
    url = url .. "&plugin_from=" .. tostring(param.plugin_from)
  end
  local is_allow_add = self:GetIsAllowAddMusic() and 1 or 0
  url = url .. "&is_allow_add=" .. tostring(is_allow_add)
  url = self:SupplyRoomId(url, uin)
  local _userdata = {
    txt = txt,
    page = page,
    page_size = page_size
  }
  ns_http.func.rpc(url, function(...)
    if callback then
      callback(...)
    end
  end, _userdata, nil, true)
end

function QQMusicPlayerManager:HandleEvent(ge)
  if ge == nil or ge.body == nil or ge.body.qqMusicPlayer == nil then
    return
  end
  if not self:IsMusicPlayerOpened() then
    return
  end
  local data = ge.body.qqMusicPlayer
  local cmd = {}
  cmd.type = data.type
  cmd.musicId = data.musicId
  cmd.state = data.state
  cmd.volume = data.volume
  cmd.uin = data.uin
  cmd.startPos = data.startPos
  cmd.duration = data.duration
  cmd.playMode = data.playMode
  cmd.isPaused = data.isPaused
  cmd.isOpen = data.isOpen
  cmd.musicList = {}
  local ret, temp = pcall(JSON.decode, JSON, data.musicList)
  if ret then
    for i = 1, MUSIC_COUNT_MAX do
      if temp[i] ~= -1 then
        cmd.musicList[i] = temp[i]
      else
        break
      end
    end
  end
  local ctrl = self:GetController()
  if not ctrl then
    if cmd.type == QQT_BROADCAST then
      self.m_EnterWorldMsg = cmd
    end
    return
  end
  ctrl:RecvOperaterMsg(cmd)
end

function QQMusicPlayerManager:HandleEventEx(data)
  if not ClientCurGame then
    return
  end
  if data == nil then
    return
  end
  if not self:IsMusicPlayerOpened() then
    return
  end
  local cmd = {}
  cmd.type = data.type
  cmd.musicId = data.musicId
  cmd.state = data.state
  cmd.volume = data.volume
  cmd.uin = data.uin
  cmd.startPos = data.startPos
  cmd.duration = data.duration
  cmd.playMode = data.playMode
  cmd.isPaused = data.isPaused
  cmd.isOpen = data.isOpen
  cmd.musicList = {}
  local ret, temp = pcall(JSON.decode, JSON, data.musicList)
  if ret then
    for i = 1, MUSIC_COUNT_MAX do
      if temp[i] ~= -1 then
        cmd.musicList[i] = temp[i]
      else
        break
      end
    end
  end
  local ctrl = self:GetController()
  if not ctrl then
    if cmd.type == QQT_BROADCAST then
      self.m_EnterWorldMsg = cmd
    end
    return
  end
  ctrl:RecvOperaterMsg(cmd)
end

function QQMusicPlayerManager:StandReportEvent(cID, oID, event, eventTb)
  local sceneID = "410"
  standReportEvent(sceneID, cID, oID, event, eventTb)
end

function QQMusicPlayerManager:StandReportEventWithParam(cID, oID, event)
  local sceneID = "410"
  local eventTb = {
    cid = 0,
    standby1 = 0,
    standby2 = 0
  }
  local owid = G_GetFromMapid()
  eventTb.cid = tostring(owid)
  eventTb.standby1 = GetInst("QQMusicPlayerManager"):GetGameMode()
  if not isAbroadEvn() then
    if WorldMgr and WorldMgr.getGameMode then
      eventTb.standby2 = WorldMgr:getGameMode()
    end
  elseif AccountManager and owid then
    local worldInfo = AccountManager:findWorldDesc(owid)
    if worldInfo then
      eventTb.standby2 = worldInfo.worldtype
    end
  end
  standReportEvent(sceneID, cID, oID, event, eventTb)
end

function QQMusicPlayerManager:OnPause()
  if self.m_data.isOnPause then
    return
  end
  self.m_data.isOnPause = true
  self:SetMusicVolume(0, true)
end

function QQMusicPlayerManager:OnResume()
  self:SetMusicVolume()
  self.m_data.isOnPause = false
end

function QQMusicPlayerManager:SetMusicVolume(val, savePreVal)
  if not self:IsMusicPlayerOpened() then
    return
  end
  local ctrl = self:GetController()
  if not ctrl then
    return
  end
  local oldVal = ctrl:GetMediaVolume()
  if savePreVal then
    self.m_data.prevVol = oldVal
  end
  if val and oldVal == val then
    return
  end
  if val == nil then
    val = self.m_data.prevVol
    self.m_data.prevVol = nil
  end
  ctrl:SetMediaVolume(val)
end

function QQMusicPlayerManager:DownloadQQMusic(song_id, url, callback, userData, progressCallback_)
  if not song_id then
    return
  end
  song_id = tonumber(song_id)
  if self.m_downLoadingMap[song_id] then
    print("DownloadQQMusic 1111", song_id)
    table.insert(self.m_downLoadingMap[song_id], callback)
    return
  end
  local savePath = "data/http/qqmusic/"
  if not gFunc_isStdioDirExist(savePath) then
    gFunc_makeStdioDir(savePath)
  end
  local temp = savePath .. tostring(song_id) .. ".tmp"
  if gFunc_isFileExist(temp) then
    gFunc_deleteStdioFile(temp)
  end
  local md5 = gFunc_getmd5(url)
  userData = userData or {}
  userData.savePath = savePath .. tostring(song_id)
  userData.fileName = md5
  userData.fileFormat = ".m4a"
  userData.song_id = song_id
  ns_http.func.downloadFile(url, temp, md5, function(ret, val)
    print("DownloadQQMusic", temp)
    if val == 0 and ret and ret.savePath then
      gFunc_renameStdioPath(temp, ret.savePath .. ret.fileFormat)
    end
    if self.m_downLoadingMap[song_id] then
      for _, func in ipairs(self.m_downLoadingMap[song_id]) do
        func(ret, val)
      end
      self.m_downLoadingMap[song_id] = nil
    end
  end, userData, progressCallback_)
  if not self.m_downLoadingMap[song_id] then
    self.m_downLoadingMap[song_id] = {}
  end
  table.insert(self.m_downLoadingMap[song_id], callback)
end

function QQMusicPlayerManager:OnClickAllowSetting(isAllow)
  if not self:IsAllowChangeAuthAddMusic() then
    return
  end
  if IsRoomOwner() or self:IsCloudServerRoomRuleOwner() then
    local ctrl = self:GetController()
    if ctrl then
      ctrl:ReqAddAuth(isAllow)
    end
  end
end

function QQMusicPlayerManager:TransCodeAndPlayMusic(savePath, fileFormat, song_id, callback)
  if not song_id then
    return -1
  end
  song_id = tonumber(song_id)
  local item = {
    savePath = savePath,
    fileFormat = fileFormat,
    song_id = song_id,
    callback = callback
  }
  if self.m_encodingMap[song_id] then
    print("TransCodeAndPlayMusic 11", song_id)
    table.insert(self.m_encodingMap[song_id], item)
    return 0
  end
  if table.num_pairs(self.m_encodingMap) >= 2 then
    if not self.m_2bEncodeMap[song_id] then
      self.m_2bEncodeMap[song_id] = {}
    end
    table.insert(self.m_2bEncodeMap[song_id], item)
    return -2
  end
  if FmodSoundSystemEX and FmodSoundSystemEX:GetSingletonPtr() then
    local StdioRoot = LuaInterface:getStdioRoot()
    local sRealSrcPath = StdioRoot .. savePath .. fileFormat
    local sRealDestPath = StdioRoot .. savePath .. ".ogg"
    if not self.m_encodingMap[song_id] then
      self.m_encodingMap[song_id] = {}
    end
    table.insert(self.m_encodingMap[song_id], item)
    return FmodSoundSystemEX:GetSingletonPtr():doAudioEncodeAsync(sRealSrcPath, sRealDestPath)
  end
  return -3
end

function M4AAudioEncodeCallBack(iRet, src, dest)
  print("M4AAudioEncodeCallBack", iRet, src, dest)
  local manager = GetInst("QQMusicPlayerManager")
  local isOk = false
  local isDelete = false
  for song_id, itemTab in pairs(manager.m_encodingMap) do
    if string.find(src, "" .. song_id, 1, true) then
      for _, item in ipairs(itemTab) do
        print("M4AAudioEncodeCallBack", song_id)
        if not isDelete then
          local sRealSrcPath = item.savePath .. item.fileFormat
          if gFunc_isFileExist(sRealSrcPath) then
            gFunc_deleteStdioFile(sRealSrcPath)
          end
          isDelete = true
        end
        if item.callback then
          item.callback(iRet, song_id, item.savePath .. ".ogg")
        end
      end
      manager.m_encodingMap[song_id] = nil
      isOk = true
      break
    end
  end
  if isOk then
    for song_id, itemTab in pairs(manager.m_2bEncodeMap) do
      for _, item in ipairs(itemTab) do
        manager:TransCodeAndPlayMusic(item.savePath, item.fileFormat, item.song_id, item.callback)
      end
      manager.m_2bEncodeMap[song_id] = nil
      break
    end
  end
end

function QQMusicPlayerManager:IsMapPartySettingOpened()
  if ns_version == nil or ns_version.map_party_setting == nil then
    return false
  end
  return check_apiid_ver_conditions(ns_version.map_party_setting, false)
end

function QQMusicPlayerManager:UpdateMapSettingOpen()
  self.m_data.isMapSettingOpen = nil
  local gameModel = self:GetGameMode()
  if gameModel == 1 then
    if self:GetMapMusicOpen() then
      self.m_data.isMapSettingOpen = true
    else
      self.m_data.isMapSettingOpen = nil
    end
  else
    local style = self:GetRoomStyle()
    if style ~= nil then
      if style == 1 then
        self.m_data.isMapSettingOpen = true
      else
        self.m_data.isMapSettingOpen = false
      end
      return
    end
    if self:GetMapMusicOpen() then
      self.m_data.isMapSettingOpen = true
      return
    end
  end
end

function QQMusicPlayerManager:GetRoomStyle()
  if self:IsShowInsertUI() then
    if RoomInteractiveData then
      return RoomInteractiveData.curStyle
    end
  elseif AccountManager then
    local roomDesc = AccountManager:getCurHostRoom()
    if roomDesc and roomDesc.extraData then
      local t_extra = JSON:decode(roomDesc.extraData)
      if t_extra and t_extra.style and t_extra.style > 0 then
        return t_extra.style
      end
    end
  end
  return nil
end

function QQMusicPlayerManager:GetMapMusicOpen()
  if CurWorld then
    local owid = CurWorld:getOWID()
    if owid and GetInst("ShareArchiveInterface") then
      return GetInst("ShareArchiveInterface"):WDescMusicValue(owid)
    end
  end
  return nil
end

function QQMusicPlayerManager:LeaderRefreshNotify()
  local ctrl = self:GetController()
  if ctrl and ctrl.OnLeaderRefreshNotify then
    ctrl:OnLeaderRefreshNotify()
  end
end

function IsMusicPlayerBlackList()
  local curOwid = G_GetFromMapid()
  print("IsMusicPlayerBlackList", curOwid, get_game_env())
  local blacklist = {}
  if ns_version and ns_version.music_player and ns_version.music_player.black_cid_list and type(ns_version.music_player.black_cid_list) == "table" then
    blacklist = ns_version.music_player.black_cid_list
  end
  for index, owid in ipairs(blacklist) do
    if tostring(owid) == tostring(curOwid) then
      return true
    end
  end
  return false
end
