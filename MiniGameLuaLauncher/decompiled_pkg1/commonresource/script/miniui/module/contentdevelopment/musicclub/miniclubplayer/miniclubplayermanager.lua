local MiniClubPlayerManager = Class("MiniClubPlayerManager")
local instance

function MiniClubPlayerManager:GetInst()
  if instance == nil then
    instance = ClassList.MiniClubPlayerManager.instance()
  end
  return instance
end

function MiniClubPlayerManager:Init()
  self.m_data = {isAllowAdd = false, musicOpenStatus = nil}
  self.m_EnterWorldMsg = nil
end

function MiniClubPlayerManager:InitUI()
  if GetClientInfo():isPureServer() == true then
    return
  end
  if self:IsMusicPlayerOpened() then
    if IsInHomeLandMap and IsInHomeLandMap() then
      return
    end
    if GetInst("MiniUIManager"):GetUI("MiniClubPlayerAutoGen") == nil then
      self.bInit = false
    end
    if not self.bInit then
      self:SetIsAllowAddMusic(self:IsAllowAddMusicDefault())
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/QQMusicPlayer"
      })
      GetInst("MiniUIManager"):OpenUI("QQMusicPlayer", "miniui/miniworld/QQMusicPlayer", "MiniClubPlayerAutoGen")
      self.autogen = GetInst("MiniUIManager"):GetUI("MiniClubPlayerAutoGen")
      self.bInit = true
    else
      if self.autogen and self.autogen.ctrl and self.autogen.ctrl.InitData then
        self.autogen.ctrl:InitData()
      end
      GetInst("MiniUIManager"):ShowUI("MiniClubPlayerAutoGen")
    end
    self:UpdateOpenStatusUI()
    local ctrl = self:GetController()
    if ctrl and self.m_EnterWorldMsg then
      ctrl:RecvOperaterMsg(self.m_EnterWorldMsg)
      self.m_EnterWorldMsg = nil
    end
  end
end

function MiniClubPlayerManager:SetMiniClubMsg(isShow)
  if self.autogen and self.autogen.ctrl and self.autogen.ctrl.view then
    local buoyBtn = self.autogen.ctrl.view.widgets.m_buoy
    if buoyBtn then
      local msgObject = buoyBtn:getChild("miniclubMsg")
      if not msgObject then
        msgObject = UIPackage:createObject("musicclub", "miniclubMsg")
        buoyBtn:addChild(msgObject)
        msgObject:setName("miniclubMsg")
        msgObject:addRelation(buoyBtn:getChild("buttonScoll"), Left_Right_RelationType)
        msgObject:setPosition(80, -20)
        msgObject:setVisible(false)
      end
      local curMusicId = self.autogen.ctrl.model:GetCurMusicID()
      if isShow then
        if curMusicId and curMusicId == 0 then
          msgObject:setVisible(true)
        else
          msgObject:setVisible(false)
        end
      else
        msgObject:setVisible(false)
      end
    end
    local buoyRBtn = self.autogen.ctrl.view.root:getChild("m_buoy_right")
    if buoyRBtn then
      buoyRBtn:setVisible(false)
    end
  end
end

function MiniClubPlayerManager:GetCurSongDetail()
  if GetClientInfo():isPureServer() == true then
    return nil
  end
  if self.autogen and self.autogen.ctrl then
    local curMusicId = self.autogen.ctrl.model:GetCurMusicID()
    return self:GetSongDetail(curMusicId)
  end
  return nil
end

function MiniClubPlayerManager:GetNextSongDetail()
  if GetClientInfo():isPureServer() == true then
    return nil
  end
  if self.autogen and self.autogen.ctrl and MiniClubMusicIns then
    local nextMusicId = MiniClubMusicIns:GetNextMusicId()
    return self:GetSongDetail(nextMusicId)
  end
  return nil
end

function MiniClubPlayerManager:GetSongDetail(musicId)
  if GetClientInfo():isPureServer() == true then
    return nil
  end
  if musicId and musicId ~= 0 and self.autogen and self.autogen.ctrl then
    return self.autogen.ctrl.model:GetMusicDetailByID(musicId)
  end
  return nil
end

function MiniClubPlayerManager:ShowUI()
  if GetClientInfo():isPureServer() == true then
    return
  end
  if IsInHomeLandMap and IsInHomeLandMap() then
    return
  end
  if self:IsMusicPlayerOpened() and self.bInit then
    GetInst("MiniUIManager"):ShowUI("MiniClubPlayerAutoGen")
  end
end

function MiniClubPlayerManager:CloseUI()
  if GetClientInfo():isPureServer() == true then
    return
  end
  if self:IsMusicPlayerOpened() and self.bInit then
    GetInst("MiniUIManager"):CloseUI("MiniClubPlayerAutoGen")
    self.bInit = false
  end
end

function MiniClubPlayerManager:ResetData()
  self:SetIsAllowAddMusic(self:IsAllowAddMusicDefault())
  if ns_version and ns_version.music_player and ns_version.music_player.default_setting then
    self:SetOpenStatus(ns_version.music_player.default_setting, false)
  end
end

function MiniClubPlayerManager:HideUI()
  if GetClientInfo():isPureServer() == true then
    return
  end
  if self:IsMusicPlayerOpened() and self.bInit then
    GetInst("MiniUIManager"):HideUI("MiniClubPlayerAutoGen")
  end
  self.isOpen = false
end

function MiniClubPlayerManager:QuitUI()
  if GetClientInfo():isPureServer() == true then
    return
  end
  local ctrl = self:GetController()
  if ctrl then
    ctrl:ReqQuit()
  end
  self.isOpen = false
  self.isAddPresetList = false
end

function MiniClubPlayerManager:ClearUp()
  if GetClientInfo():isPureServer() == true then
    return
  end
  local ctrl = self:GetController()
  if ctrl then
    ctrl:OnQuit()
  end
end

function MiniClubPlayerManager:IsMusicPlayerOpened()
  return true
end

function MiniClubPlayerManager:IsOpen()
  return self.isOpen
end

function MiniClubPlayerManager:GetRecommendList()
  if ns_version and ns_version.music_player then
    local data = {}
    local songIdTbl = {}
    for key, value in ipairs(ns_version.music_player.recommend_list) do
      if not songIdTbl[value] then
        data[#data + 1] = value
        songIdTbl[value] = true
      end
    end
    return data
  end
  return nil
end

function MiniClubPlayerManager:GetController()
  if self.autogen and self.autogen.ctrl then
    return self.autogen.ctrl
  end
  return nil
end

function MiniClubPlayerManager:CheckModeCondition(mode, condition_configs)
  if condition_configs.mode then
    local pos_ = string.find("," .. condition_configs.mode .. ",", "," .. tostring(mode) .. ",")
    if pos_ then
    else
      return false
    end
  end
  return true
end

function MiniClubPlayerManager:CheckWorldTypeCondition(condition_configs)
  if condition_configs.world_type and ClientCurGame:isInGame() and CurWorld then
    local worldDesc = AccountManager:findWorldDesc(CurWorld:getOWID())
    if worldDesc.worldtype then
      local pos_ = string.find("," .. condition_configs.world_type .. ",", "," .. worldDesc.worldtype .. ",")
      if pos_ then
      else
        return false
      end
    end
  end
  return true
end

function MiniClubPlayerManager:GetGameMode()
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

function MiniClubPlayerManager:IsAllowAddMusicDefault()
  local defaultConfigVal = 0
  if ns_version.music_player then
    defaultConfigVal = ns_version.music_player.default_allow_insert
  end
  return defaultConfigVal == 1
end

function MiniClubPlayerManager:GetIsAllowAddMusic()
  return self.m_data.isAllowAdd
end

function MiniClubPlayerManager:SetIsAllowAddMusic(value)
  self.m_data.isAllowAdd = value
end

function MiniClubPlayerManager:IsAllowChangeAuthAddMusic()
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

function MiniClubPlayerManager:IsShowInsertUI()
  local mode = self:GetGameMode()
  if 3 == mode and IsCloudServerRoomOwner() then
    return true
  elseif 2 == mode and IsRoomOwner() then
    return true
  end
  return false
end

function MiniClubPlayerManager:GetOpenStatus()
  return 1
end

function MiniClubPlayerManager:SetOpenStatus(openStatus, isUpdateUI, isBroadcast)
  self.m_data.musicOpenStatus = openStatus
  if isUpdateUI then
    self:UpdateOpenStatusUI()
  end
  self:refreshBkgMusic()
  if not isBroadcast or self.m_data.musicOpenStatus == 1 then
  end
end

function MiniClubPlayerManager:refreshBkgMusic()
end

function MiniClubPlayerManager:UpdateOpenStatusUI()
end

function MiniClubPlayerManager:OpenUI()
  if GetInst("MiniUIManager"):GetUI("MiniClubPlayerAutoGen") == nil then
    self.bInit = false
  end
  if not self.bInit then
    self:InitUI()
  else
    self:UpdateOpenStatusUI()
  end
  self:ShowUI()
  self:SetMiniClubMsg(true)
  if GetInst("QQMusicPlayerManager") then
    GetInst("QQMusicPlayerManager"):HideUI()
  end
  self.isOpen = true
end

function MiniClubPlayerManager:isUrlExpire(detail)
  if detail.expire_time and detail.expire_time > os.time() then
    return false
  end
  return true
end

function GetMusicInfoById_MiniClub(song_id)
  print("GetMusicInfoById", song_id)
  if GetInst("QQMusicPlayerManager") then
    if GetClientInfo():isPureServer() == true then
      GetInst("QQMusicPlayerManager"):GetMusicDetailByIdForCloudServer(song_id, OnGetMusicInfoById_MiniClub, {plugin_from = 3})
    else
      local addVal
      if MiniClubMusicIns and MiniClubMusicIns:getUinById(song_id) == AccountManager:getUin() then
        addVal = 1
      end
      GetInst("QQMusicPlayerManager"):GetMusicDetailById(song_id, OnGetMusicInfoById_MiniClub, {plugin_from = 3, add = addVal})
    end
  end
end

function OnGetMusicInfoById_MiniClub(song_id)
  local data = QQMusicDetails[song_id]
  print("OnGetMusicInfoById_MiniClub", song_id, data)
  if data and data.song_play_time then
    local duration = tonumber(data.song_play_time)
    local info = QQMusicInfo(data.song_id)
    info.duration = duration * 1000 + 4000
    info.uin = 0
    if MiniClubMusicIns then
      MiniClubMusicIns:OnGetMusicInfoById(info)
    end
  else
    local info = QQMusicInfo(song_id)
    info.duration = 0
    info.uin = 0
    if MiniClubMusicIns then
      MiniClubMusicIns:OnGetMusicInfoById(info)
    end
  end
end

function GetMusicAddAuth_MiniClub()
  print("GetMusicAddAuth")
  if GetClientInfo():isPureServer() == true then
    return true
  end
  if GetInst("MiniClubPlayerManager") then
    local ret = GetInst("MiniClubPlayerManager"):IsAllowChangeAuthAddMusic()
    return ret and true or false
  end
  return true
end

function MiniClubPlayerManager:HandleEvent(ge)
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

function MiniClubPlayerManager:StandReportEvent(cID, oID, event, eventTb)
end

function MiniClubPlayerManager:StandReportEventWithParam(cID, oID, event)
end

function MiniClubPlayerManager:OnPause()
  if self.m_data.isOnPause then
    return
  end
  self.m_data.isOnPause = true
  self:SetMusicVolume(0, true)
end

function MiniClubPlayerManager:OnResume()
  self:SetMusicVolume()
  self.m_data.isOnPause = false
end

function MiniClubPlayerManager:SetMusicVolume(val, savePreVal)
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
