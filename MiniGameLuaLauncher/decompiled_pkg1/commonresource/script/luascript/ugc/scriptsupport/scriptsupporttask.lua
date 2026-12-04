_G.SSTASKID = {
  HOST_TRIGGEREVENT = 1,
  HOST_RECEIVETASK = 2,
  HOST_MERGEMSGID = 3,
  HOST_MSGPACK = 4,
  HOST_BordCast = 5,
  PLAYER_USER_VARLIB = 9000,
  PLAYER_ADVERTISING = 10001,
  PLAYER_APPENDSPEED = 10002,
  PLAYER_ADVERTISING_CALLBACK = 10003,
  PLAYER_PLAY_ACT = 10004,
  PLAYER_SHOW_TIMERWND = 10005,
  ACTOR_SHOW_NAME = 10006,
  ACTOR_SET_NAME = 10007,
  WORLD_SET_LIGHT = 10008,
  TEAM_RESULTS = 10009,
  PLAYER_DEVGOODS = 10010,
  WORLD_SET_HOURS = 10011,
  PLAYER_VIDEO_URL = 10012,
  PLAYER_SHOWUI = 10013,
  PLAYER_DEVGOODS_DETAILS = 10014,
  CUSTOMUI_SETTEXT = 10015,
  CUSTOMUI_SETTEXTURE = 10016,
  CUSTOMUI_SETSIZE = 10017,
  CUSTOMUI_SETFONTSIZE = 10018,
  CUSTOMUI_SETCOLOR = 10019,
  CUSTOMUI_SHOWELEMENT = 10020,
  CUSTOMUI_ROTATEELEMENT = 10022,
  CUSTOMUI_SETELEMENTALPHA = 10023,
  CUSTOMUI_SETELEMENTSTATE = 10024,
  CUSTOMUI_SETELEMENTPOSITION = 10025,
  CUSTOMUI_SMOOTHANIM = 10026,
  CUSTOMUI_ANIMEFFECT = 10027,
  PLAYER_CAMERA_SHAKE = 10100,
  PLAYER_CAMERA_SHAKE_STOP = 10101,
  PLAYER_CHANGE_MOVE_TYPE = 10102,
  PLAYER_PLAY_QQMUSIC = 10103,
  PLAYER_OP_QQMUSIC = 10104,
  PLAYER_OP_DISPLAYBOARD = 10105,
  PLAYER_OP_GAMEMSG = 10106,
  ITEM_PLAY_ANIM = 10107,
  ITEM_PLAY_MOTION = 10108,
  PLAYER_RANKING = 10109,
  PLAYER_SHOWRANK = 10110,
  WORLD_SKYBOX = 10111,
  PLAYER_TRANSMIT = 10112,
  PLAYER_CAMERA = 10113,
  PLAYER_DEVSKIN = 10114,
  DYNAMIC_API = 10200,
  PLAYER_MOBILEVIBRATE = 10201,
  TRIGGERSTATEATTR = 10202,
  REPORTTOHOST = 10203
}
local DataJsonLenMax = 61440
local MergeMsgID = {
  [SSTASKID.CUSTOMUI_SETTEXT] = {1},
  [SSTASKID.CUSTOMUI_SETTEXTURE] = {1},
  [SSTASKID.CUSTOMUI_SETSIZE] = {1},
  [SSTASKID.CUSTOMUI_SETFONTSIZE] = {1},
  [SSTASKID.CUSTOMUI_SETCOLOR] = {1},
  [SSTASKID.CUSTOMUI_ROTATEELEMENT] = {1},
  [SSTASKID.CUSTOMUI_SETELEMENTALPHA] = {1},
  [SSTASKID.CUSTOMUI_SETELEMENTSTATE] = {1},
  [SSTASKID.CUSTOMUI_SETELEMENTPOSITION] = {1}
}
local MsgPackID = {
  [SSTASKID.CUSTOMUI_SMOOTHANIM] = {1},
  [SSTASKID.CUSTOMUI_ANIMEFFECT] = {1},
  [SSTASKID.WORLD_SKYBOX] = {1},
  [SSTASKID.PLAYER_CAMERA] = {1},
  [SSTASKID.HOST_BordCast] = {1}
}
local CloudRunTask = {
  [SSTASKID.ACTOR_SHOW_NAME] = true,
  [SSTASKID.ACTOR_SET_NAME] = true,
  [SSTASKID.ITEM_PLAY_MOTION] = true,
  [SSTASKID.ITEM_PLAY_ANIM] = true,
  [SSTASKID.WORLD_SET_HOURS] = true,
  [SSTASKID.TEAM_RESULTS] = true,
  [SSTASKID.WORLD_SET_LIGHT] = true,
  [SSTASKID.TRIGGERSTATEATTR] = true
}
_G.ScriptSupportTask = {
  TaskReg = {
    [SSTASKID.HOST_TRIGGEREVENT] = "Host_TriggerEvent",
    [SSTASKID.HOST_RECEIVETASK] = "Host_ReceiveTask",
    [SSTASKID.HOST_MERGEMSGID] = "Host_MergeMsg",
    [SSTASKID.HOST_MSGPACK] = "Host_MergeMsg",
    [SSTASKID.HOST_BordCast] = "HOST_BordCast",
    [SSTASKID.PLAYER_USER_VARLIB] = "Player_VarLib",
    [SSTASKID.PLAYER_ADVERTISING] = "Player_PlayAD",
    [SSTASKID.PLAYER_APPENDSPEED] = "Player_AppendSpeed",
    [SSTASKID.PLAYER_ADVERTISING_CALLBACK] = "Player_PlayAD_Callback",
    [SSTASKID.PLAYER_PLAY_ACT] = "Player_PlayAct",
    [SSTASKID.PLAYER_SHOW_TIMERWND] = "Player_ShowTimerWnd",
    [SSTASKID.ACTOR_SHOW_NAME] = "Actor_ShowNickName",
    [SSTASKID.ACTOR_SET_NAME] = "Actor_SetNickName",
    [SSTASKID.WORLD_SET_LIGHT] = "World_setLightByPos",
    [SSTASKID.TEAM_RESULTS] = "Team_setGameResult",
    [SSTASKID.PLAYER_DEVGOODS] = "Player_DevGoodsBuyDialog",
    [SSTASKID.PLAYER_DEVGOODS_DETAILS] = "Player_DevGoodsDetailedBuyDialog",
    [SSTASKID.WORLD_SET_HOURS] = "World_SETHOURS",
    [SSTASKID.PLAYER_VIDEO_URL] = "Player_ViceoUrl",
    [SSTASKID.PLAYER_SHOWUI] = "Player_showUI",
    [SSTASKID.CUSTOMUI_SETTEXT] = "CustomUI_setText",
    [SSTASKID.CUSTOMUI_SETTEXTURE] = "CustomUI_setTexture",
    [SSTASKID.CUSTOMUI_SETSIZE] = "CustomUI_setSize",
    [SSTASKID.CUSTOMUI_SETFONTSIZE] = "CustomUI_setFontSize",
    [SSTASKID.CUSTOMUI_SETCOLOR] = "CustomUI_setColor",
    [SSTASKID.CUSTOMUI_SHOWELEMENT] = "CustomUI_showElement",
    [SSTASKID.CUSTOMUI_ROTATEELEMENT] = "CustomUI_rotateElement",
    [SSTASKID.CUSTOMUI_SETELEMENTALPHA] = "CustomUI_setAplha",
    [SSTASKID.CUSTOMUI_SETELEMENTSTATE] = "CustomUI_setState",
    [SSTASKID.CUSTOMUI_SETELEMENTPOSITION] = "CustomUI_setPosition",
    [SSTASKID.CUSTOMUI_SMOOTHANIM] = "CustomUI_SmoothAnim",
    [SSTASKID.CUSTOMUI_ANIMEFFECT] = "CustomUI_AnimEffect",
    [SSTASKID.PLAYER_CAMERA_SHAKE] = "Player_shakeCamera",
    [SSTASKID.PLAYER_CAMERA_SHAKE_STOP] = "Player_stopShakeCamera",
    [SSTASKID.PLAYER_CHANGE_MOVE_TYPE] = "Player_changeMoveType",
    [SSTASKID.PLAYER_PLAY_QQMUSIC] = "Player_playQQMusic",
    [SSTASKID.PLAYER_OP_QQMUSIC] = "Player_opQQMusic",
    [SSTASKID.PLAYER_OP_DISPLAYBOARD] = "Player_DisplayBoard",
    [SSTASKID.PLAYER_OP_GAMEMSG] = "Player_GameMsg",
    [SSTASKID.ITEM_PLAY_ANIM] = "Item_Play_Anim",
    [SSTASKID.ITEM_PLAY_MOTION] = "Item_Play_Motion",
    [SSTASKID.PLAYER_RANKING] = "Player_Ranking",
    [SSTASKID.PLAYER_SHOWRANK] = "Player_ShowRank",
    [SSTASKID.PLAYER_MOBILEVIBRATE] = "Player_MobileVibrate",
    [SSTASKID.WORLD_SKYBOX] = "WorldSkyBox",
    [SSTASKID.PLAYER_TRANSMIT] = "TransmitPlayer",
    [SSTASKID.PLAYER_CAMERA] = "PlayerCameraMsg",
    [SSTASKID.PLAYER_DEVSKIN] = "PlayerOpenDevSkin",
    [SSTASKID.TRIGGERSTATEATTR] = "TriggerStateAttr",
    [SSTASKID.DYNAMIC_API] = "Dynamic_Api",
    [SSTASKID.REPORTTOHOST] = "Report2Host"
  },
  constructor = function(self)
    self.DevEventPermits = {}
    self.DevActionPermits = {}
    self.m_PkgMsg = {}
    self.m_lastSyncData = {}
    self.m_UinList = {}
    self.taskBatchSendCount = 0
    self.taskBatchSendCountMax = 1
    self.m_customuiitemingroe = {}
  end,
  getAllPlayersUin = function(self)
    if not next(self.m_UinList) and ClientCurGame then
      local size = ClientCurGame:requireArrayOfAllPlayers()
      for i = 1, size do
        local player = ClientCurGame:getIthPlayerInArray(i - 1)
        if player then
          self:InitSyncData(player:getUin())
        end
      end
    end
    return self.m_UinList
  end,
  _tojson = function(self, tab)
    return ScriptSupportCtrl:tableToJson(tab)
  end,
  _totab = function(self, json)
    return ScriptSupportCtrl:jsonToTable(json)
  end,
  OnTick = function(self)
    if not self:batchTableHasAny() then
      return
    end
    self.taskBatchSendCount = self.taskBatchSendCount + 1
    if self.taskBatchSendCount >= self.taskBatchSendCountMax then
      for uin, tdTable in pairs(self.m_PkgMsg) do
        local maxIdx = tdTable.idx
        local msgList = tdTable.msg
        local tabs = {}
        for i = 1, maxIdx do
          if msgList[i] then
            table.insert(tabs, msgList[i])
          end
        end
        if 0 < #tabs then
          local paramjson = self:_tojson(tabs) or ""
          if string.len(paramjson) <= DataJsonLenMax then
            if WorldMgr and WorldMgr.syncSSTaskToPlayer then
              WorldMgr:syncSSTaskToPlayer(uin, SSTASKID.HOST_MERGEMSGID, paramjson)
            end
          else
            local len = 0
            local curmsg = {}
            local count = 0
            for i = 1, #tabs do
              local curjson = self:_tojson(tabs[i]) or ""
              local tlen = string.len(curjson)
              if len + tlen > DataJsonLenMax then
                curjson = self:_tojson(curmsg) or ""
                if WorldMgr and WorldMgr.syncSSTaskToPlayer and curjson ~= "" then
                  WorldMgr:syncSSTaskToPlayer(uin, SSTASKID.HOST_MERGEMSGID, curjson)
                end
                curmsg = {}
                len = 0
                count = 0
              end
              count = count + 1
              curmsg[count] = tabs[i]
              len = len + tlen
            end
            if 0 < #curmsg then
              local curjson = self:_tojson(curmsg) or ""
              if WorldMgr and WorldMgr.syncSSTaskToPlayer then
                WorldMgr:syncSSTaskToPlayer(uin, SSTASKID.HOST_MERGEMSGID, curjson)
              end
              curmsg = {}
            end
          end
        end
      end
      self.m_PkgMsg = {}
      self.taskBatchSendCount = 0
      for uin, tdTable in pairs(self.m_lastSyncData) do
        for taskid, tab in pairs(tdTable) do
          for key, _ in pairs(tab) do
            self.m_lastSyncData[uin][taskid][key].idx = -1
          end
        end
      end
    end
  end,
  batchTableHasAny = function(self)
    if next(self.m_PkgMsg) then
      return true
    end
    return false
  end,
  ClearSyncData = function(self, playerid)
    if playerid then
      self.m_lastSyncData[playerid] = nil
      for i, uin in ipairs(self.m_UinList) do
        if uin == playerid then
          table.remove(self.m_UinList, i)
          break
        end
      end
    else
      self.m_lastSyncData = {}
      self.m_UinList = {}
      self.m_customuiitemingroe = {}
    end
  end,
  InitSyncData = function(self, playerid)
    for _, uin in ipairs(self.m_UinList) do
      if uin == playerid then
        return
      end
    end
    table.insert(self.m_UinList, playerid)
  end,
  pushOneUinMsg = function(self, uin, taskid, param, key)
    if not self.m_lastSyncData[uin] then
      self.m_lastSyncData[uin] = {}
    end
    if not self.m_lastSyncData[uin][taskid] then
      self.m_lastSyncData[uin][taskid] = {}
    end
    if not self.m_PkgMsg[uin] then
      self.m_PkgMsg[uin] = {
        idx = 0,
        msg = {}
      }
    end
    local oldParamTab = self.m_lastSyncData[uin][taskid][key]
    if not oldParamTab then
      local idx = self.m_PkgMsg[uin].idx + 1
      self.m_PkgMsg[uin].idx = idx
      self.m_PkgMsg[uin].msg[idx] = {p = param, i = taskid}
      self.m_lastSyncData[uin][taskid][key] = {param = param, idx = idx}
    else
      local oldIdx = oldParamTab.idx
      if oldIdx == -1 then
        if table.equal(oldParamTab.param, param) then
        else
          self.m_PkgMsg[uin].msg[oldIdx] = nil
          local idx = self.m_PkgMsg[uin].idx + 1
          self.m_PkgMsg[uin].idx = idx
          self.m_PkgMsg[uin].msg[idx] = {p = param, i = taskid}
          oldParamTab.param = param
          oldParamTab.idx = idx
        end
      else
        self.m_PkgMsg[uin].msg[oldIdx] = nil
        local idx = self.m_PkgMsg[uin].idx + 1
        self.m_PkgMsg[uin].idx = idx
        self.m_PkgMsg[uin].msg[idx] = {p = param, i = taskid}
        oldParamTab.param = param
        oldParamTab.idx = idx
      end
    end
  end,
  pushMsg = function(self, playerid, taskid, param)
    local paramix = MergeMsgID[taskid]
    local key = ""
    for _, v in pairs(paramix) do
      local ix1 = paramix[v]
      if ix1 and param[ix1] then
        key = tostring(param[ix1])
      end
    end
    if playerid == 0 then
      local array = self:getAllPlayersUin()
      for i = 1, #array do
        self:pushOneUinMsg(array[i], taskid, param, key)
      end
    else
      self:pushOneUinMsg(playerid, taskid, param, key)
    end
  end,
  Host_MergeMsg = function(self, playerid, tdata)
    local key = next(tdata)
    if type(key) == "number" then
      for i = 1, #tdata do
        local taskid = tdata[i].i
        local funcname = self.TaskReg[taskid]
        local func = funcname and self[funcname]
        if func then
          func(self, playerid, tdata[i].p)
        end
      end
    else
      for k, v in pairs(tdata) do
        k = tonumber(k)
        local funcname = self.TaskReg[k]
        local func = funcname and self[funcname]
        if func then
          for i = 1, #v do
            func(self, playerid, v[i])
          end
        end
      end
    end
  end,
  HOST_BordCast = function(self, playerid, tdata)
    if tdata and #tdata == 3 then
      local sev = tdata[1]
      local met = tdata[2]
      if _G.GameVmSeversList[sev][met] then
        return _G.GameVmSeversList[sev][met](_G.GameVmSeversList[sev], unpack(tdata[3]))
      end
    end
  end,
  reportTaskToHost = function(self, taskid, tdata)
    if not self.TaskReg[taskid] then
      assert(false)
      return false
    end
    local paramjson = self:_tojson(tdata) or ""
    if string.len(paramjson) > DataJsonLenMax then
      assert(false)
      return false
    end
    if WorldMgr and WorldMgr.syncSSTaskToHost then
      local ret = WorldMgr:syncSSTaskToHost(taskid, paramjson)
      if ret then
        return true
      end
    end
    return false
  end,
  Report2Host = function(self, playerid, tdata)
    if tdata and tdata.event == "invatefriend" then
      local param = {
        eventobjid = playerid,
        toobjid = tdata.destUin
      }
      ScriptSupport_TriggerEvent("Player.InvateFriend", param)
    end
  end,
  receiveTaskForHost = function(self, playerid, taskid, paramjson)
    if not playerid then
      return
    end
    local tdata = self:_totab(paramjson) or {}
    local funcname = self.TaskReg[taskid]
    local func = funcname and self[funcname]
    if func then
      func(self, playerid, tdata)
    end
  end,
  sendTaskToPlayer = function(self, playerid, taskid, tdata)
    playerid = playerid or 0
    if taskid == nil or tdata == nil then
      return false
    end
    if not self.TaskReg[taskid] then
      assert(false)
      return false
    end
    if MergeMsgID[taskid] and not self:_ignoreMergeMsg(taskid, tdata) then
      self:pushMsg(playerid, taskid, tdata)
      return true
    elseif MsgPackID[taskid] then
      self:PackMessage(playerid, taskid, tdata)
      return true
    end
    local paramjson = self:_tojson(tdata) or ""
    if string.len(paramjson) > DataJsonLenMax then
      assert(false)
      return false
    end
    if WorldMgr and WorldMgr.syncSSTaskToPlayer then
      local ret = WorldMgr:syncSSTaskToPlayer(playerid, taskid, paramjson)
      if ret then
        return true
      end
    end
    return false
  end,
  receiveTaskForPlayer = function(self, taskid, paramjson)
    local playerid = 0
    if ns_SRR and ns_SRR.cloud_mode == 1 then
      if not CloudRunTask[taskid] then
        return
      end
    else
      playerid = CurMainPlayer and CurMainPlayer:getUin()
      if not playerid then
        return
      end
    end
    local tdata = self:_totab(paramjson) or {}
    if tdata and tdata.triggerevent and tdata.triggerevent.params and tdata.triggerevent.params.def and tdata.triggerevent.params.def.msgStr then
      local triggerID = 3160001
      if tdata.triggerid then
        triggerID = tdata.triggerid
      end
      if not self:checkDevFunPermits(tdata.triggerevent.params.def.msgStr, triggerID) then
        return
      end
    end
    local funcname = self.TaskReg[taskid]
    local func = funcname and self[funcname]
    if func then
      func(self, playerid, tdata)
    end
  end,
  checkDevFunPermits = function(self, eventname, actionid)
    if not eventname then
      return true
    end
    if ns_version and ns_version.Disable_TriggerID and next(ns_version.Disable_TriggerID) and not next(self.DevEventPermits) and not next(self.DevActionPermits) then
      local tab = ns_version.Disable_TriggerID
      local relapiid = check_apiid_ver_conditions(tab)
      if relapiid then
        local eventid = utils.split(tab.ID, ",")
        if eventid then
          for k, v in pairs(eventid) do
            local id = tonumber(v)
            if TriggerFactorToEvent[id] then
              local name = TriggerFactorToEvent[id]
              if type(name) == "table" then
                name = name[1]
              end
              self.DevEventPermits[name] = true
            else
              self.DevActionPermits[id] = true
            end
          end
        end
      end
    end
    if self.DevEventPermits[eventname] and self.DevActionPermits[actionid] then
      return false
    end
    return true
  end,
  sendTaskToAll = function(self, taskid, tdata)
    return self:sendTaskToPlayer(0, taskid, tdata)
  end,
  Host_TriggerEvent = function(self, playerid, tdata)
    local eventname = tdata.name
    local eventparams = tdata.params or {}
    if not eventname then
      return
    end
    eventparams.eventobjid = playerid
    ScriptSupport_TriggerEvent(eventname, eventparams)
  end,
  Host_ReceiveTask = function(self, playerid, tdata)
    local taskname = tdata and tdata[1]
    if not taskname then
      return
    end
    GameVM.Task:receive(taskname, tdata and tdata[2])
  end,
  Player_VarLib = function(self, playerid, tdata)
    local curuin
    if AccountManager then
      curuin = AccountManager:getUin()
    end
    if curuin and tdata[tostring(curuin)] then
      if type(tdata[tostring(curuin)]) == "table" then
        local data = tdata[tostring(curuin)]
        local player = CurWorld:getActorMgr():findPlayerByUin(playerid)
        if player then
          for i = 1, 2 do
            if data[i] then
              for k, v in pairs(data[i]) do
                if i == 1 then
                  player:setUserData(k, v)
                else
                  player:removeUserData(v)
                end
              end
            end
          end
        end
      else
        ArchiveMgr:setClientVarData(playerid, tdata[tostring(curuin)])
      end
    end
  end,
  Player_PlayAD = function(self, playerid, tdata)
    local adname = tdata.adname
    local callbackevent = tdata.triggerevent
    if not adname or not callbackevent then
      return
    end
    local transtr
    if tdata.transtr and tdata.transtr ~= "" then
      transtr = WorldStringTranslateMgr:getTransByMultiplekeys(14, tdata.transtr)
    end
    adname = transtr and transtr ~= "" and transtr or adname
    ScriptSupportFunc:playAdvertisingForSelf(adname, callbackevent)
  end,
  Player_PlayAD_Callback = function(self, playerid, tdata)
    local adname = tdata.adname
    local taskname = tdata.taskname
    local eventname = tdata.msgStr
    if not adname or not taskname then
      return
    end
    ScriptSupportFunc:playAdvertisingTaskForSelf(adname, taskname, eventname)
  end,
  Player_AppendSpeed = function(self, playerid, tdata)
    if CurMainPlayer then
      CurMainPlayer:setMotionChange(tdata.vx, tdata.vy, tdata.vz, true)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  Player_PlayAct = function(self, playerid, tdata)
    local objid = tdata.objid
    local actid = tdata.actid
    if not objid or not actid then
      return ErrorCode.FAILED
    end
    if CurWorld then
      local actor = CurWorld:getActorMgr():findActorByWID(objid)
      if actor and actor.playActForTrigger and actor:playActForTrigger(actid) then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  Player_ShowTimerWnd = function(self, playerid, tdata)
    local time = tdata.time
    local title = tdata.title
    local wndrunmode = tdata.wndrunmode
    if SetSSTimerUI then
      local transtr = title
      if tdata.translate and tdata.translate ~= "" then
        transtr = WorldStringTranslateMgr:getTransByMultiplekeys(14, tdata.translate)
      end
      transtr = transtr or title
      MiniLog("Player_ShowTimerWnd", ScriptSupportCtrl:tableToJson(tdata))
      SetSSTimerUI(time, transtr, wndrunmode)
    end
  end,
  Actor_ShowNickName = function(self, playerid, tdata)
    local objid = tdata.targetid
    local show = tdata.show
    if CurWorld then
      local actor = CurWorld:getActorMgr():findActorByWID(objid)
      if actor and actor.showNickName then
        actor:showNickName(show)
      end
    end
  end,
  Actor_SetNickName = function(self, playerid, tdata)
    local objid = tdata.targetid
    local name = tdata.name
    if CurWorld then
      local actor = CurWorld:getActorMgr():findActorByWID(objid)
      if actor and actor.setNickName then
        if DefMgr:checkFilterString(name) then
          name = "****"
        end
        actor:setNickName(name)
      end
    end
  end,
  World_setLightByPos = function(self, playerid, tdata)
    if CurWorld and CurWorld.setBlockLightEx then
      CurWorld:setBlockLightEx(tdata.x, tdata.y, tdata.z, tdata.lv)
    end
  end,
  Team_setGameResult = function(self, playerid, tdata)
    local teamid = tdata.teamid
    local result = tdata.result
    if ClientCurGame.setTeamResults then
      ClientCurGame:setTeamResults(teamid, result)
    end
  end,
  Player_DevGoodsBuyDialog = function(self, playerid, tdata)
    local msg = ""
    if tdata and tdata.msgStr and TriggerEventToFactor then
      msg = TriggerEventToFactor(tdata.msgStr)
    end
    if OpenDevGoodsBuyDialog then
      local transtr
      if tdata.customDesc and tdata.customDesc ~= "" then
        transtr = WorldStringTranslateMgr:getTransByMultiplekeys(14, tdata.customDesc)
      end
      transtr = transtr and transtr ~= "" and transtr or tdata.customDesc
      OpenDevGoodsBuyDialog(tdata.itemid, transtr, msg)
    end
  end,
  Player_DevGoodsDetailedBuyDialog = function(self, playerid, tdata)
    local msg = ""
    if tdata and tdata.msgStr and TriggerEventToFactor then
      msg = TriggerEventToFactor(tdata.msgStr)
    end
    if OpenDevGoodsBuyDetailedDialog then
      OpenDevGoodsBuyDetailedDialog(tdata.itemid, msg)
    end
  end,
  World_SETHOURS = function(self, playerid, tdata)
    local timehour = math.floor(tdata.time)
    if timehour < 0 then
      timehour = 0
    elseif 24 < timehour then
      timehour = 24
    end
    if CurWorld and CurWorld.setHours then
      CurWorld:setHours(timehour)
      return ErrorCode.OK
    end
  end,
  Player_ViceoUrl = function(self, playerid, tdata)
    print("Player_ViceoUrl", tdata)
    if tdata and tdata.url and ns_version and ns_version.video_trigger_URL and ns_version.video_trigger_URL.url then
      local urlTab = StringSplit(ns_version.video_trigger_URL.url, ",") or {}
      for i, _url in ipairs(urlTab) do
        if tdata.url == _url then
          if string.sub(tdata.url, 1, 4) ~= "http" then
            tdata.url = "http://" .. tdata.url
          end
          open_http_link(tdata.url)
          break
        end
      end
    end
  end,
  Player_showUI = function(self, playerid, tdata)
    if tdata and tdata[1] then
      if tdata[2] == 1 then
        if tdata[3] and type(tdata[3]) == "table" then
          LuaGameEventTb.event(tdata[1], tdata[3])
        else
          threadpool:work(function()
            if UIEditorDef then
              UIEditorDef:ui_editor_show_ui(tdata[1])
              if type(tdata[3]) == "number" and tdata[3] ~= 0 then
                UIEditorDef:setElementAnimEffect(tdata[1], tdata[3], tdata[4], 2)
              end
            end
          end)
        end
      elseif UIEditorDef then
        if type(tdata[3]) == "number" and tdata[3] ~= 0 then
          UIEditorDef:setElementAnimEffect(tdata[1], tdata[3], tdata[4], 2)
        else
          UIEditorDef:ui_editor_close_ui(tdata[1])
        end
      end
    end
  end,
  CustomUI_setText = function(self, playerid, tdata)
    if UIEditorDef then
      local transtr = tdata[2]
      if tdata[6] and tdata[6] ~= "" then
        transtr = WorldStringTranslateMgr:getTransByMultiplekeys(14, tdata[6])
      end
      transtr = transtr or tdata[2]
      UIEditorDef:setElementText(tdata[1], transtr)
    end
  end,
  CustomUI_setTexture = function(self, playerid, tdata)
    if UIEditorDef then
      UIEditorDef:setElementTexture(unpack(tdata))
    end
  end,
  CustomUI_setSize = function(self, playerid, tdata)
    if UIEditorDef then
      UIEditorDef:setElementSize(unpack(tdata))
    end
  end,
  CustomUI_setFontSize = function(self, playerid, tdata)
    if UIEditorDef then
      UIEditorDef:setElementFontSize(unpack(tdata))
    end
  end,
  CustomUI_setColor = function(self, playerid, tdata)
    if UIEditorDef then
      local transtr = ""
      if tdata[2] and type(tdata[2]) == "string" and tdata[2] ~= "" then
        transtr = WorldStringTranslateMgr:getTransByMultiplekeys(14, tdata[2])
      end
      tdata[2] = transtr and transtr ~= "" and transtr or tdata[2]
      UIEditorDef:setElementColor(unpack(tdata))
    end
  end,
  CustomUI_showElement = function(self, playerid, tdata)
    if UIEditorDef then
      local elementid, visible = unpack(tdata)
      if visible == 1 then
        UIEditorDef:setElementShow(elementid)
      else
        UIEditorDef:setElementHide(elementid)
      end
    end
  end,
  CustomUI_rotateElement = function(self, playerid, tdata)
    if UIEditorDef then
      UIEditorDef:setElementRotation(unpack(tdata))
    end
  end,
  CustomUI_setAplha = function(self, playerid, tdata)
    if UIEditorDef then
      UIEditorDef:setElementAlpha(unpack(tdata))
    end
  end,
  CustomUI_setState = function(self, playerid, tdata)
    if UIEditorDef then
      UIEditorDef:setElementState(unpack(tdata))
    end
  end,
  CustomUI_setPosition = function(self, playerid, tdata)
    if UIEditorDef then
      UIEditorDef:setElementPosition(unpack(tdata))
    end
  end,
  Player_shakeCamera = function(self, playerid, tdata)
    local power = tdata.power
    local duration = tdata.duration
    if not power or not duration then
      return ErrorCode.FAILED
    end
    if CurMainPlayer then
      CurMainPlayer:setShakeCamera(true, power, duration)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  Player_stopShakeCamera = function(self, playerid, tdata)
    if CurMainPlayer then
      CurMainPlayer:setShakeCamera(false)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  Player_changeMoveType = function(self, playerid, tdata)
    local objid = tdata.objid
    local moveType = tdata.moveType
    if not objid or not moveType then
      return ErrorCode.FAILED
    end
    if CurWorld then
      local player = CurWorld:getActorMgr():findPlayerByUin(objid)
      if player.isNewMoveSyncSwitchOn and player:isNewMoveSyncSwitchOn() then
        if player and player.changeMoveFlag then
          player:changeMoveFlag(0, moveType == MOVETYPE.FLY)
          return ErrorCode.OK
        end
      elseif player and player.setFlying then
        player:setFlying(moveType == MOVETYPE.FLY)
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  Player_playQQMusic = function(self, playerid, tdata)
    if tdata and tdata.musicId and tdata.volume and tdata.isLoop ~= nil then
      GetInst("QQMusicTriggerManager"):PlayQQMusic4Trigger(tdata.musicId, tdata.volume, tdata.isLoop)
    end
    return ErrorCode.FAILED
  end,
  Player_opQQMusic = function(self, playerid, tdata)
    print("Player_opQQMusic", tdata)
    if tdata and tdata.operate then
      GetInst("QQMusicTriggerManager"):OperateQQMusic4Trigger(tdata.operate)
    end
    return ErrorCode.FAILED
  end,
  Player_DisplayBoard = function(self, playerid, tdata)
    if tdata[1] == "IQiYiEvent" then
      local param = {}
      param.eventobjid = playerid
      param.content = tdata[2].content
      ScriptSupport_TriggerEvent("mapservice.notify", param)
    else
      local boardmgr = TriggerObjLibMgr:getDisplayBoardMgr()
      if boardmgr and boardmgr[tdata[1]] and type(tdata[2]) == "table" then
        local fun = boardmgr[tdata[1]]
        local param = tdata[2]
        fun(boardmgr, unpack(param))
        return ErrorCode.OK
      elseif tdata[1] == "ReceiveDisplayBoardForToHost" then
        GameVmInterface[tdata[1]](GameVmInterface, tdata)
      end
    end
    return ErrorCode.FAILED
  end,
  Player_GameMsg = function(self, playerid, tdata)
    local opercode = tdata[1]
    if opercode == "OpenAppraiseView" then
      GetInst("TriggerMapInteractiveInterFace"):ShowThumbup()
    elseif opercode == "OpenCollectionView" then
      GetInst("TriggerMapInteractiveInterFace"):ShowCollect()
    elseif opercode == "OpenFollowAuthorView" then
    elseif opercode == "getviplevel" then
      local viplevel = GetInst("NewDeveloperStoreInterface"):GetVipLevel()
      local taskname = tdata[2]
      if taskname then
        local param = {
          [1] = viplevel,
          [2] = taskname
        }
        local data = {}
        table.insert(data, taskname)
        table.insert(data, param)
        self:reportTaskToHost(SSTASKID.HOST_RECEIVETASK, data)
      end
    elseif opercode == "minivip" then
      local param = {}
      param.eventobjid = playerid
      local level = tdata[2]
      if level then
        ScriptSupport_TriggerEvent("MiNiVip_" .. level, param)
      end
    elseif opercode == "DeveloperBuItem" then
      if not GetClientInfo():isPureServer() then
        local itemid = tdata[2]
        local param = {}
        param.eventobjid = playerid
        param.itemid = itemid
        ScriptSupport_TriggerEvent("Developer.BuyItem", param)
      end
    elseif opercode == "hasfriend" then
      local taskname = tdata[2]
      local uin = tdata[3]
      local fridData = GetFriendDataByUin(uin)
      if taskname then
        local param = {
          [1] = fridData and 1 or 0,
          [2] = taskname
        }
        local data = {}
        table.insert(data, taskname)
        table.insert(data, param)
        self:reportTaskToHost(SSTASKID.HOST_RECEIVETASK, data)
      end
    elseif opercode == "applyfriend" then
      local paramUin = tdata[2]
      if GetFriendDataByUin(paramUin) ~= nil then
        ShowGameTips(GetS(38), 3)
      else
        GetInst("BattleEndFriendListGData"):AddFriend(paramUin)
        standReportEvent("43", "PLAYER_INFO_HOMEPAGE", "FriendRequestButton", "click", {
          standby1 = paramUin,
          standby2 = "applybytrigger"
        })
      end
    elseif opercode == "OpenInviteBulletBox" then
      GetInst("MiniUIManager"):OpenUI("InviteFriendlist", "miniui/miniworld/roomInviteFriend", "InviteFriendlistAutoGen", {disableOperateUI = true, standtriggerevent = 1})
    end
    return ErrorCode.FAILED
  end,
  Dynamic_Api = function(self, playerid, tdata)
    if OGC_DYNAMIC_API_CALL then
      OGC_DYNAMIC_API_CALL(tdata)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  Item_Play_Anim = function(self, playerid, tdata)
    if not CurWorld then
      return
    end
    
    local function checkmodel(animid, mode)
      local anims = {
        [100100] = 0,
        [100101] = 0,
        [100102] = 2,
        [100103] = 0,
        [100104] = 0,
        [100105] = 1,
        [100106] = 2,
        [100107] = 1,
        [100108] = 1,
        [100109] = 1
      }
      if 3 <= mode then
        local def = DefMgr:getTriggerActDef(animid)
        if def then
          mode = anims[def.ActID] or 0
        else
          mode = 0
        end
      end
      return mode
    end
    
    local itype = tdata[1]
    if itype == "dropitem" then
      local _, objid, animid, playmode = unpack(tdata)
      playmode = checkmodel(animid, playmode)
      local actor = CurWorld:getActorMgr():findActorByWID(objid)
      if actor then
        local actortype = actor:getObjType()
        if actortype == 2 then
          local itemobj = tolua.cast(actor, "ClientItem")
          if itemobj then
            itemobj:playAct(animid, playmode)
          end
        elseif actortype == 16 then
          local itemobj = tolua.cast(actor, "ClientActorProjectile")
          if itemobj then
            itemobj:playAct(animid, playmode)
          end
        end
      end
    elseif itype == "block" then
      local _, x, y, z, animid, playmode = unpack(tdata)
      playmode = checkmodel(animid, playmode)
      GameVmInterface:BlockPlayAct(x, y, z, animid, playmode)
    elseif itype == "handitem" then
      local _, objid, animid, playmode = unpack(tdata)
      playmode = checkmodel(animid, playmode)
      if CurMainPlayer and objid == CurMainPlayer:getUin() then
        threadpool:work(function()
          threadpool:wait(0.2)
          GameVmInterface:PlayHandAct(objid, animid, playmode)
        end)
      else
        GameVmInterface:PlayHandAct(objid, animid, playmode)
      end
    elseif itype == "blockanims" then
      local data = json2table(tdata[2])
      if next(data) then
        local mgr
        if TriggerScriptMgr then
          mgr = TriggerScriptMgr:GetSingletonPtr():GetGlobalDataMgr()
        end
        if mgr then
          for k, v in pairs(data) do
            mgr:SetBlockAnimData(v.x, v.y, v.z, v.id, v.mode)
          end
        end
      end
    end
  end,
  Item_Play_Motion = function(self, playerid, tdata)
    local itype = tdata[1]
    if itype == "SetPlayerShortcutIxEffect" then
      local _, objid, effectname, scale = unpack(tdata)
      GameVmInterface:SetPlayerShortcutIxEffect(objid, effectname, scale)
    elseif itype == "StopPlayerShortcutIxEffect" then
      local _, objid, effectname = unpack(tdata)
      GameVmInterface:StopPlayerShortcutIxEffect(objid, effectname)
    elseif itype == "SetPlayerShortcutItemEffect" then
      local _, playerid, itemid, effectname, scale = unpack(tdata)
      GameVmInterface:SetPlayerShortcutItemEffect(playerid, itemid, effectname, scale)
    elseif itype == "StopPlayerShortcutItemEffect" then
      local _, playerid, itemid, effectname = unpack(tdata)
      GameVmInterface:StopPlayerShortcutItemEffect(playerid, itemid, effectname)
    elseif itype == "handeffs" then
      GameVmInterface:SetPlayerHandData(tdata[2])
    end
  end,
  Player_Ranking = function(self, playerid, tdata)
    local rankingMgr = UGCGetInst("RankingMgr")
    if rankingMgr then
      rankingMgr:ReceiveData(tdata)
    end
  end,
  Player_ShowRank = function(self, playerid, tdata)
    if tdata and tdata[1] then
      local id = tdata[1]
      if type(id) == "number" and 0 < id or type(id) == "string" then
        local ctrl = GetInst("MiniUIManager"):GetCtrl("Rank")
        if not ctrl then
          GetInst("MiniUIManager"):OpenUI("rankMain", "miniui/miniworld/ugc_rank", "RankAutoGen", {disableOperateUI = false})
          ctrl = GetInst("MiniUIManager"):GetCtrl("Rank")
        end
        if type(id) == "string" or type(id) == "number" and 10000 < id then
          id = RankSetData:GetRankIndex(id)
          ctrl:OpenRank(id)
        else
          ctrl:OpenRank(id)
        end
      else
        local ctrl = GetInst("MiniUIManager"):GetCtrl("Rank")
        if ctrl then
          ctrl:CloseRank()
        end
      end
    end
  end,
  Player_MobileVibrate = function(self, playerid, tdata)
    if type(tdata) == "table" then
      GameVmInterface:SetMobileVibrateWithTimeAndAmplitude(tdata.time, tdata.amplitude)
    end
  end,
  PackMessage = function(self, playerid, taskid, param)
    local paramix = MsgPackID[taskid]
    local key = ""
    for _, v in pairs(paramix) do
      local ix1 = paramix[v]
      if ix1 and param[ix1] then
        key = tostring(param[ix1])
      end
    end
    local ResetID
    if taskid == SSTASKID.CUSTOMUI_SMOOTHANIM then
      local itype = {
        [50001] = SSTASKID.CUSTOMUI_SETELEMENTPOSITION,
        [50002] = SSTASKID.CUSTOMUI_SETELEMENTPOSITION,
        [50003] = SSTASKID.CUSTOMUI_SETSIZE,
        [50004] = SSTASKID.CUSTOMUI_SETSIZE,
        [50005] = SSTASKID.CUSTOMUI_ROTATEELEMENT,
        [50006] = SSTASKID.CUSTOMUI_ROTATEELEMENT
      }
      ResetID = itype[param[2]]
    end
    if playerid == 0 then
      local array = self:getAllPlayersUin()
      for i = 1, #array do
        local uin = array[i]
        if not self.m_PkgMsg[uin] then
          self.m_PkgMsg[uin] = {
            idx = 0,
            msg = {}
          }
        end
        local idx = self.m_PkgMsg[uin].idx + 1
        self.m_PkgMsg[uin].idx = idx
        self.m_PkgMsg[uin].msg[idx] = {p = param, i = taskid}
        if ResetID and self.m_lastSyncData[uin] and self.m_lastSyncData[uin][ResetID] and self.m_lastSyncData[uin][ResetID][key] then
          self.m_lastSyncData[uin][ResetID][key] = nil
        end
      end
    else
      if not self.m_PkgMsg[playerid] then
        self.m_PkgMsg[playerid] = {
          idx = 0,
          msg = {}
        }
      end
      local idx = self.m_PkgMsg[playerid].idx + 1
      self.m_PkgMsg[playerid].idx = idx
      self.m_PkgMsg[playerid].msg[idx] = {p = param, i = taskid}
      if ResetID and self.m_lastSyncData[playerid] and self.m_lastSyncData[playerid][ResetID] and self.m_lastSyncData[playerid][ResetID][key] then
        self.m_lastSyncData[playerid][ResetID][key] = nil
      end
    end
  end,
  CustomUI_SmoothAnim = function(self, playerid, tdata)
    if UIEditorDef then
      UIEditorDef:setElementSmoothAnim(unpack(tdata))
    end
  end,
  CustomUI_AnimEffect = function(self, playerid, tdata)
    if UIEditorDef then
      if #tdata == 4 then
        UIEditorDef:setElementAnimEffect(unpack(tdata))
      else
        local elementid, text, animid, time, mode, transtr = unpack(tdata)
        if transtr and transtr ~= "" then
          transtr = WorldStringTranslateMgr:getTransByMultiplekeys(14, transtr)
          if not transtr and transtr == "" then
            transtr = text
          end
          text = transtr or text
        end
        if type(animid) == "number" then
          local def = GetInst("CsvConfig"):GetOneLineById("DevUIAnimation", animid)
          if def then
            if def.Type == 4 then
              UIEditorDef:setElementAnimEffect(elementid, animid, time, mode, text)
            end
          else
            UIEditorDef:setElementState(elementid, text, animid, time)
          end
        end
      end
    end
  end,
  _ignoreMergeMsg = function(self, taskid, tdata)
    if taskid == SSTASKID.CUSTOMUI_SETTEXT then
      local itemid = tdata[1]
      if itemid and self.m_customuiitemingroe[itemid] == nil then
        local data = utils.split(itemid, "_")
        local uiid = data[1]
        local type
        local project = UIProjectLibMgr:GetProjcet(UILIBTYPE_MAP, uiid)
        if project then
          local pDevNode = project:FindNodeById(itemid)
          if pDevNode then
            type = pDevNode:GetControlType()
          end
        end
        if type then
          self.m_customuiitemingroe[itemid] = type == 7
          return self.m_customuiitemingroe[itemid]
        end
      else
        return self.m_customuiitemingroe[itemid]
      end
    end
    return false
  end,
  _ResetMergeMsg = function(self, uin, taskid, param)
    uin = uin or 0
    local tkey = ""
    if MergeMsgID[taskid] then
      local paramix = MergeMsgID[taskid]
      for _, v in pairs(paramix) do
        local ix1 = paramix[v]
        if ix1 and param[ix1] then
          tkey = tostring(param[ix1])
        end
      end
    elseif MsgPackID[taskid] then
      local paramix = MsgPackID[taskid]
      for _, v in pairs(paramix) do
        local ix1 = paramix[v]
        if ix1 and param[ix1] then
          tkey = tostring(param[ix1])
        end
      end
    end
    if tkey and tkey ~= "" then
      if uin == 0 then
        for uin, data in pairs(self.m_lastSyncData) do
          for _taskid, v in pairs(data) do
            if _taskid ~= taskid then
              for k, vv in pairs(v) do
                if type(k) == "string" and string.find(k, tkey) then
                  v[k] = nil
                end
              end
            end
          end
        end
      elseif self.m_lastSyncData[uin] then
        for _taskid, v in pairs(self.m_lastSyncData[uin]) do
          if _taskid ~= taskid then
            for k, vv in pairs(v) do
              if type(k) == "string" and string.find(k, tkey) then
                v[k] = nil
              end
            end
          end
        end
      end
    end
  end,
  TransmitPlayer = function(self, playerid, tdata)
    if GameVmInterface then
      GameVmInterface:TransmitPlayer(tdata)
    end
  end,
  WorldSkyBox = function(self, playerid, tdata)
    if not tdata then
      return
    end
    local envInterface = GetInst("UGCEnvInterface")
    if envInterface then
      envInterface:OnTriggerTask(playerid, tdata)
    end
  end,
  PlayerCameraMsg = function(self, playerid, tdata)
    if type(tdata) ~= "table" then
      return
    end
    local camInterface = GetInst("UGCCamInterface")
    if not camInterface then
      return
    end
    camInterface:OnTriggerTask(playerid, tdata)
  end,
  PlayerOpenDevSkin = function(self, playerid, tdata)
    GameVmInterface:OpenDevSkin(tdata)
  end,
  TriggerStateAttr = function(self, playerid, tdata)
    GameVmInterface:TriggerStateAttr(tdata)
  end
}
ScriptSupportTask:constructor()

function _G.SSTaskReceiveForHost(uin, taskid, paramjson)
  ScriptSupportTask:receiveTaskForHost(uin, taskid, paramjson)
end

function _G.SSTaskReceiveForPlayer(taskid, paramjson)
  ScriptSupportTask:receiveTaskForPlayer(taskid, paramjson)
end
