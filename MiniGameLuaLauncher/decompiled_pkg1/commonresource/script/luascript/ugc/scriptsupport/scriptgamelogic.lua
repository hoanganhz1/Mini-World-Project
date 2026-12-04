local CJson = require("cjson")
local CodePackType = {
  CJson = 1,
  MsgPack = 2,
  Tale2String = 3,
  Table2Json = 4
}
local ScriptGameLogic = {
  init = function(self)
    self.VarPlainTxt = false
    self.m_curCodeType = CodePackType.CJson
  end,
  SnycAllDisplayBoardToClient = function(self, uin)
    if not uin or uin == 0 then
      print("ERROR  SnycAllDisplayBoardToClient Fail01 ")
    end
    local param = {}
    param[1] = "ReceiveDisplayBoardForToHost"
    param[2] = {}
    local count = TriggerObjLibMgr:GetDisplayBoardCount()
    local ix = 0
    for i = 1, count do
      local def = TriggerObjLibMgr:GetDisplayBoardByIndex(ix)
      if def then
        local data = {}
        table.insert(data, def.visible)
        table.insert(data, def.startPosX)
        table.insert(data, def.startPosY)
        table.insert(data, def.startPosZ)
        table.insert(data, def.endPosX)
        table.insert(data, def.endPosY)
        table.insert(data, def.endPosZ)
        table.insert(data, def.uuid)
        table.insert(data, def.mapid)
        table.insert(data, def.width)
        table.insert(data, def.height)
        table.insert(data, def.rotationX)
        table.insert(data, def.rotationY)
        table.insert(data, def.rotationZ)
        table.insert(data, def.directionX)
        table.insert(data, def.directionY)
        table.insert(data, def.directionZ)
        table.insert(data, def.type)
        table.insert(data, def.videoType)
        table.insert(data, def.pathOrLink)
        table.insert(data, def.alphaPlate)
        table.insert(data, def.colorPlateR)
        table.insert(data, def.colorPlateG)
        table.insert(data, def.colorPlateB)
        table.insert(data, def.scaleType)
        table.insert(data, def.alignType)
        if not def.commonProperty then
          def.commonProperty = 1
        end
        table.insert(data, def.commonProperty)
        table.insert(param[2], data)
        ix = ix + 1
        if ix % 10 == 0 or count <= ix then
          if param[1] and 0 < #param[2] then
            local ret = ScriptSupportTask:sendTaskToPlayer(uin, SSTASKID.PLAYER_OP_DISPLAYBOARD, param)
            if not ret then
              print("ERROR  SnycAllDisplayBoardToClient Fail02 ")
            end
          end
          param[2] = {}
        end
      end
    end
  end,
  SnycAllPlayerVarLib = function(self, info)
    if not WorldMgr then
      return
    end
    local owid = WorldMgr:getWorldId()
    local mainuin = 0
    if ns_SRR and ns_SRR.cloud_mode == 1 then
      self.VarPlainTxt = false
    elseif AccountManager then
      mainuin = AccountManager:getUin()
      self.VarPlainTxt = true
    end
    for uin, v in pairs(info) do
      if v.cloudvar then
        if not self.VarPlainTxt then
          local content, plain = SSMainManager:GetLibvarCloudData(owid, uin)
          if content and content ~= "" then
            if mainuin == 0 then
              ArchiveMgr:setClientVarData(uin, content, plain)
            elseif uin ~= mainuin then
              local params = {}
              params[tostring(uin)] = content
              ScriptSupportTask:sendTaskToPlayer(uin, SSTASKID.PLAYER_USER_VARLIB, params)
            else
              ArchiveMgr:setClientVarData(uin, content, plain)
            end
          end
        else
          local player = WorldMgr:getPlayerByUin(uin)
          if player then
            local key = "varlibPlainText"
            local content = self:GetCloudVarPlainTxt(uin)
            if content ~= "" then
              if mainuin == 0 then
                player:setUserData(key, content)
              elseif uin ~= mainuin then
                local tinfo = {
                  {}
                }
                tinfo[1][key] = content
                if next(tinfo[1]) or next(tinfo[2]) then
                  local params = {}
                  params[tostring(uin)] = tinfo
                  ScriptSupportTask:sendTaskToPlayer(uin, SSTASKID.PLAYER_USER_VARLIB, params)
                end
              else
                player:setUserData(key, content)
              end
            end
          end
        end
      end
      if v.userdata and GameVM.ScriptSupportListenMgr then
        local tinfo = {
          {},
          {}
        }
        local player = WorldMgr:getPlayerByUin(uin)
        if player then
          for key, _ in pairs(v.userdata) do
            local ret, value = GameVM.ScriptSupportListenMgr:GetPlayerUserDataCache(uin, key)
            if ret == ErrorCode.OK then
              local tstr = self:EncodeData(value)
              if tstr and tstr ~= "" then
                if mainuin == 0 then
                  player:setUserData(key, tstr)
                elseif uin ~= mainuin then
                  tinfo[1][key] = tstr
                else
                  player:setUserData(key, tstr)
                end
              end
            elseif mainuin ~= 0 and uin ~= mainuin then
              table.insert(tinfo[2], key)
            end
          end
          if next(tinfo[1]) or next(tinfo[2]) then
            local params = {}
            params[tostring(uin)] = tinfo
            ScriptSupportTask:sendTaskToPlayer(uin, SSTASKID.PLAYER_USER_VARLIB, params)
          end
        end
      end
    end
  end,
  SyncAllBlockAnimInfo = function(self, uin)
    local mgr
    if TriggerScriptMgr then
      mgr = TriggerScriptMgr:GetSingletonPtr():GetGlobalDataMgr()
    end
    if mgr then
      local str = mgr:GetBlockAnimDataJsonStr()
      if str ~= "" then
        local tdata = {}
        table.insert(tdata, "blockanims")
        table.insert(tdata, str)
        ScriptSupportTask:sendTaskToPlayer(uin, SSTASKID.ITEM_PLAY_ANIM, tdata)
      end
    end
  end,
  SyncAllTriggerAttrInfo = function(self, uin)
    local mgr
    if TriggerScriptMgr then
      mgr = TriggerScriptMgr:GetSingletonPtr():GetGlobalDataMgr()
    end
    if mgr then
      local str = mgr:GetTriggerAttrDataJsonStr()
      if str ~= "" then
        local tdata = {}
        table.insert(tdata, "allattrstate")
        table.insert(tdata, str)
        ScriptSupportTask:sendTaskToPlayer(uin, SSTASKID.TRIGGERSTATEATTR, tdata)
      end
    end
  end,
  __table2string = function(self, value, indent, vmap)
    local str = ""
    local typevalue = type(value)
    if typevalue ~= "table" then
      if not indent or not vmap then
        str = "[=[" .. SSMgrValueList:OgrinValue2String(typevalue, value) .. "]=]"
      elseif type(value) == "string" then
        if string.byte(value, 1) == 91 then
          str = string.format("'%s'", value)
        elseif value:match("%[") then
          str = string.format("\"%s\"", value)
        else
          str = string.format("[[%s]]", value)
        end
      else
        str = tostring(value)
      end
    else
      indent = indent or ""
      vmap = vmap or {}
      if type(vmap) == "table" then
        if vmap[value] then
          return "(" .. tostring(value) .. ")"
        end
        vmap[value] = true
      end
      local auxTable = {}
      local iauxTable = {}
      local iiauxTable = {}
      for i, v in pairs(value) do
        if type(i) == "number" then
          if i == 0 then
            table.insert(iiauxTable, i)
          else
            table.insert(iauxTable, i)
          end
        else
          table.insert(auxTable, i)
        end
      end
      table.sort(iauxTable)
      str = str .. "{"
      local separator = ""
      local entry = ""
      local barray = true
      local kk, vv
      for i, k in ipairs(iauxTable) do
        if i == k and barray then
          entry = self:__table2string(value[k], indent, vmap)
          str = str .. separator .. indent .. entry
          separator = ","
        else
          barray = false
          table.insert(iiauxTable, k)
        end
      end
      for i, fieldName in ipairs(iiauxTable) do
        kk = tostring(fieldName)
        if type(fieldName) == "number" then
          kk = "[" .. kk .. "]"
        end
        if type(fieldName) == "string" then
          kk = "[\"" .. kk .. "\"]"
        end
        entry = kk .. "=" .. self:__table2string(value[fieldName], indent, vmap)
        str = str .. separator .. indent .. entry
        separator = ","
      end
      for i, fieldName in ipairs(auxTable) do
        kk = tostring(fieldName)
        if type(fieldName) == "number" then
          kk = "[" .. kk .. "]"
        end
        if type(fieldName) == "string" then
          kk = "[\"" .. kk .. "\"]"
        end
        vv = value[fieldName]
        entry = kk .. "=" .. self:__table2string(value[fieldName], indent, vmap)
        str = str .. separator .. indent .. entry
        separator = ","
      end
      str = str .. indent .. "}"
    end
    return str
  end,
  __string2table = function(self, tstr)
    local tdata = {}
    if tstr and tstr ~= "" then
      local func = assert(loadstring("return " .. tstr))
      if func then
        local t = {}
        setfenv(func, t)
        local ok, data = pcall(func)
        if ok then
          if type(data) == "table" then
            local function copy_table2(ori_tab)
              if type(ori_tab) ~= "table" then
                return nil
              end
              local new_tab = {}
              for i, v in pairs(ori_tab) do
                local vtyp = type(v)
                if vtyp == "table" then
                  new_tab[i] = copy_table2(v)
                elseif vtyp == "number" or vtyp == "string" or vtyp == "boolean" then
                  new_tab[i] = v
                end
              end
              return new_tab
            end
            
            tdata = copy_table2(data)
          else
            tdata = SSMgrValueList:OgrinString2Value(data)
          end
        end
      end
    end
    return tdata
  end,
  __table2cjson = function(self, varval)
    local jstr = CJson.encode(varval)
    return jstr
  end,
  __cjson2table = function(self, tstr)
    if string.sub(tstr, 1, 1) == "{" then
      local varval = CJson.decode(tstr)
      return varval
    else
      return self:__string2table(tstr)
    end
  end,
  GetCloudVarPlainTxt = function(self, playerid)
    if not playerid or playerid == 0 then
      return ""
    end
    local rundata_player = self:GetRunDataTab(playerid)
    if next(rundata_player) then
      return self:__table2string(rundata_player)
    end
    gFunc_SLOG("ScriptGameLogic GetCloudVarPlainTxt Not Data " .. playerid)
    return ""
  end,
  SetCloudVarPlainTxt = function(self, playerid, varJson)
    if not playerid or playerid == 0 or varJson == "" then
      return ""
    end
    local rundata = self:__string2table(varJson)
    if not rundata or not next(rundata) then
      gFunc_SLOG("ScriptGameLogic SetCloudVarPlainTxt Not rundata ")
    end
    self:RecoverCloudData(playerid, rundata)
    return true
  end,
  GetRunDataTab = function(self, playerid)
    local libvarMgr = SSMgrResource and SSMgrResource:GetVarLibIns()
    if not libvarMgr then
      return {}
    end
    local rundata_player = {}
    local scope = SSLibClassVar.SCOPE.LOCAL
    local category = libvarMgr.categorys[scope]
    if not category then
      return {}
    end
    for vartype, group in pairs(category) do
      for _, libvarid in ipairs(group) do
        local libvar = libvarMgr.datas[libvarid] or {}
        if libvar.iscloud then
          for pid, ssvar in pairs(libvar.val) do
            if pid == playerid then
              local varval = ssvar and ssvar:GetValue()
              local vardata = {
                libvarid = libvarid,
                value = varval or nil,
                vartype = vartype
              }
              if vartype == SSClassVar.VARTYPE.TIMER then
                if SSMgrMiniTimer and varval then
                  vardata.ref = SSMgrMiniTimer:GetData(varval)
                end
              elseif vartype == SSClassVar.VARTYPE.AREAINS then
                if SSMgrArea and varval then
                  vardata.ref = SSMgrArea:GetAreaData(varval)
                end
              elseif vartype == SSClassVar.VARTYPE.PLAYERGROUP then
                if SSMgrPlayerGroup and varval then
                  vardata.ref = SSMgrPlayerGroup:GetData(varval)
                end
              elseif vartype == SSClassVar.VARTYPE.CREATUREGROUP then
                if SSMgrCreatureGroup and varval then
                  vardata.ref = SSMgrCreatureGroup:GetData(varval)
                end
              elseif (libvar.vartype == SSClassVar.VARTYPE.SITEGROUP or libvar.vartype == SSClassVar.VARTYPE.AREAGROUP or libvar.vartype == SSClassVar.VARTYPE.NUMBERGROUP or libvar.vartype == SSClassVar.VARTYPE.STRINGGROUP or libvar.vartype == SSClassVar.VARTYPE.BOOLEANGROUP or libvar.vartype == SSClassVar.VARTYPE.BLOCKTYPEGROUP or libvar.vartype == SSClassVar.VARTYPE.ITEMTYPEGROUP or libvar.vartype == SSClassVar.VARTYPE.CREATURETYPEGROUP or libvar.vartype == SSClassVar.VARTYPE.TIMERGROUP or libvar.vartype == SSClassVar.VARTYPE.EFFECTTYPEGROUP) and SSMgrValueGroup and varval then
                vardata.ref = SSMgrValueGroup:GetData(varval)
              end
              table.insert(rundata_player, vardata)
            end
          end
        end
      end
    end
    return rundata_player
  end,
  RecoverCloudData = function(self, playerid, rundata)
    local libvarMgr = SSMgrResource and SSMgrResource:GetVarLibIns()
    if not libvarMgr then
      gFunc_SLOG("ScriptGameLogic SetCloudVarPlainTxt Not libvarMgr ")
    end
    for _, libvar in ipairs(rundata) do
      local libvarid = libvar.libvarid
      local ret, groupid = libvarMgr:RecoveryCloudValue(playerid, libvarid, libvar.value)
      if ret then
        if libvar.vartype == SSClassVar.VARTYPE.TIMER then
          if SSMgrMiniTimer and libvar.ref then
            SSMgrMiniTimer:SetData(libvar.value, libvar.ref)
          end
        elseif libvar.vartype == SSClassVar.VARTYPE.AREAINS then
          if SSMgrArea and libvar.ref then
            SSMgrArea:ReloadAreaRect(libvar.value, libvar.ref)
          end
        elseif libvar.vartype == SSClassVar.VARTYPE.PLAYERGROUP then
          if SSMgrPlayerGroup and libvar.ref then
            SSMgrPlayerGroup:NewGroupByGroupid(groupid, libvar.ref)
          end
        elseif libvar.vartype == SSClassVar.VARTYPE.CREATUREGROUP then
          if SSMgrCreatureGroup and libvar.ref then
            SSMgrCreatureGroup:NewGroupByGroupid(groupid, libvar.ref)
          end
        elseif (libvar.vartype == SSClassVar.VARTYPE.SITEGROUP or libvar.vartype == SSClassVar.VARTYPE.AREAGROUP or libvar.vartype == SSClassVar.VARTYPE.NUMBERGROUP or libvar.vartype == SSClassVar.VARTYPE.STRINGGROUP or libvar.vartype == SSClassVar.VARTYPE.BOOLEANGROUP or libvar.vartype == SSClassVar.VARTYPE.BLOCKTYPEGROUP or libvar.vartype == SSClassVar.VARTYPE.ITEMTYPEGROUP or libvar.vartype == SSClassVar.VARTYPE.CREATURETYPEGROUP or libvar.vartype == SSClassVar.VARTYPE.TIMERGROUP or libvar.vartype == SSClassVar.VARTYPE.EFFECTTYPEGROUP) and SSMgrValueGroup and libvar.ref then
          SSMgrValueGroup:NewGroupByGroupid(groupid, libvar.ref, libvar.vartype)
        end
      end
    end
  end,
  EncodeData = function(self, value)
    if self.m_curCodeType == CodePackType.CJson then
      return self:__table2cjson(value)
    elseif self.m_curCodeType == CodePackType.Tale2String then
      return self:__table2string(value)
    end
    return ""
  end,
  DncodeData = function(self, tstr)
    local CurVal
    if self.m_curCodeType == CodePackType.CJson then
      CurVal = self:__cjson2table(tstr)
    elseif self.m_curCodeType == CodePackType.Tale2String then
      CurVal = self:__string2table(tstr)
    end
    return CurVal or {}
  end,
  ReqCategoryCloudRoom = function(self, tdata)
    if not tdata or not next(tdata) then
      return ErrorCode.FAILED
    end
    self.m_transdata = copy_table(tdata)
    local params = {}
    params.uin = tdata.teammate[1]
    params.aid = tonumber(tdata.mapid) or WorldMgr:getFromWorldID()
    params.tag = tdata.roomtype
    table.remove(tdata.teammate, 1)
    params.teammates = tdata.teammate
    params.app_id = 1000
    params.scene_id = 1001
    params.session_id = get_session_id()
    local ver = GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()) or "nil"
    params.version = ver
    if TeleportRegisterManager and TeleportRegisterManager:playerTelepot(table2json(params)) then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  OnCategoryCloudRoomCallBack = function(self, roominfo)
    local ret = json2table(roominfo)
    if ret then
      if ret.code and ret.code == 0 then
        ret.roomtype = self.m_transdata.roomtype
        for k, v in pairs(self.m_transdata.teammate) do
          ScriptSupportTask:sendTaskToPlayer(v, SSTASKID.PLAYER_TRANSMIT, ret)
        end
      else
        print(ret)
        local tips = GetS(300429) .. "(" .. tostring(ret.code) .. ")"
        for k, v in pairs(self.m_transdata.teammate) do
          _G.GameVmSeversList.player:notifyGameInfo2Self(v, tips)
        end
      end
    end
  end
}
ScriptGameLogic.__index = ScriptGameLogic
ScriptGameLogic:init()
_G.ScriptGameLogic = ScriptGameLogic

function _G.ClientPlayerEnterWorld(uin)
  if GameVM.ScriptSupportListenMgr then
    GameVM.ScriptSupportListenMgr:ClearPlayerUserdataCaChe(uin)
  end
  ScriptGameLogic:SnycAllDisplayBoardToClient(uin)
  ScriptGameLogic:SyncAllBlockAnimInfo(uin)
  ScriptGameLogic:SyncAllTriggerAttrInfo(uin)
  if CSOWorldMgr then
    CSOWorldMgr:OnSyncWdescToClient(uin)
  end
  if WorldMgr and WorldMgr:getGameMakerManager() then
    WorldMgr:getGameMakerManager():OnSyncWglobalToClient(uin)
  end
  local rankingMgr = UGCGetInst("RankingMgr")
  if rankingMgr then
    rankingMgr:OnPlayerEnter(uin)
  end
end
