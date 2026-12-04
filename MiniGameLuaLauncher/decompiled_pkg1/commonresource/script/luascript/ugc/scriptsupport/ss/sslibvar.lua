if not SSClassVar then
  assert(false)
  return
end
if not SSClassResource then
  assert(false)
  return
end
if not ScriptSupportCtrl then
  assert(false)
  return
end
if not ScriptSupportVariable then
  assert(false)
  return
end
_G.SSLibClassVar = SSClassResource:Class()
SSLibClassVar.__index = SSLibClassVar
SSLibClassVar._version = "1.0"
SSLibClassVar._version100 = "1.0"
SSLibClassVar.datas = nil
SSLibClassVar.categorys = nil
SSLibClassVar.rundata = nil
SSLibClassVar.SCOPE_RATE = 100000000
SSLibClassVar.VARCFG_RATE = 10000
SSLibClassVar.SCOPE = {GLOBAL = 1, LOCAL = 2}
SSLibClassVar.CFGTOVARTYPE = {
  [1002] = SSClassVar.VARTYPE.POSITION,
  [1001] = SSClassVar.VARTYPE.AREAINS,
  [1005] = SSClassVar.VARTYPE.NUMBER,
  [1010] = SSClassVar.VARTYPE.STRING,
  [1014] = SSClassVar.VARTYPE.BOOLEAN,
  [1018] = SSClassVar.VARTYPE.PLAYER,
  [1019] = SSClassVar.VARTYPE.PLAYERGROUP,
  [1025] = SSClassVar.VARTYPE.BLOCKTYPE,
  [1028] = SSClassVar.VARTYPE.ITEMTYPE,
  [1031] = SSClassVar.VARTYPE.CREATURE,
  [1032] = SSClassVar.VARTYPE.ACTORID,
  [1033] = SSClassVar.VARTYPE.CREATUREGROUP,
  [1040] = SSClassVar.VARTYPE.TIMER,
  [1045] = SSClassVar.VARTYPE.EFFECTTYPE,
  [1062] = SSClassVar.VARTYPE.SITEGROUP,
  [1063] = SSClassVar.VARTYPE.AREAGROUP,
  [1064] = SSClassVar.VARTYPE.NUMBERGROUP,
  [1065] = SSClassVar.VARTYPE.STRINGGROUP,
  [1066] = SSClassVar.VARTYPE.BOOLEANGROUP,
  [1067] = SSClassVar.VARTYPE.BLOCKTYPEGROUP,
  [1068] = SSClassVar.VARTYPE.ITEMTYPEGROUP,
  [1069] = SSClassVar.VARTYPE.CREATURETYPEGROUP,
  [1070] = SSClassVar.VARTYPE.TIMERGROUP,
  [1071] = SSClassVar.VARTYPE.EFFECTTYPEGROUP,
  [1084] = SSClassVar.VARTYPE.SORTDATA,
  [1085] = SSClassVar.VARTYPE.LISTDATA
}
SSLibClassVar._vartype_2_cfg_ = delegate(function()
  local t = {}
  for varcfg, vartype in pairs(SSLibClassVar.CFGTOVARTYPE) do
    t[vartype] = varcfg
  end
  return t
end)

function SSLibClassVar:Varcfg2Vartype(varcfg)
  return self.CFGTOVARTYPE[varcfg]
end

function SSLibClassVar:Vartype2Varcfg(vartype)
  return SSLibClassVar._vartype_2_cfg_[vartype]
end

function SSLibClassVar:Instance(ssvarPool, modpacketid)
  if not ssvarPool then
    return nil
  end
  local ins = SSClassResource.Instance(self, "libvar.data")
  ins.ssvarPool = ssvarPool
  ins.modpacketid = modpacketid
  return ins
end

function SSLibClassVar:InitData()
  self.datas = {}
  self.categorys = {}
  self.rundata = nil
end

function SSLibClassVar:Get(playerid, libvarid)
  playerid = playerid or 0
  local libvar = self.datas[libvarid]
  if not libvar then
    return nil
  end
  local scope = libvar.scope
  local vartype = libvar.vartype
  if scope == SSLibClassVar.SCOPE.LOCAL and playerid <= 0 then
    return nil
  end
  local ssvar
  if scope == SSLibClassVar.SCOPE.GLOBAL then
    ssvar = libvar.val
  elseif scope == SSLibClassVar.SCOPE.LOCAL then
    ssvar = libvar.val[playerid]
  else
    print("SS ERROR! lib var, get, scope error!", scope)
    return nil
  end
  if not ssvar then
    local defval = libvar.def
    if (vartype == SSClassVar.VARTYPE.STRING or vartype == SSClassVar.VARTYPE.STRINGGROUP) and libvar.transdef then
      defval = libvar.transdef
    end
    if vartype == SSClassVar.VARTYPE.PLAYERGROUP or vartype == SSClassVar.VARTYPE.CREATUREGROUP or vartype == SSClassVar.VARTYPE.SITEGROUP or vartype == SSClassVar.VARTYPE.AREAGROUP or vartype == SSClassVar.VARTYPE.TIMERGROUP then
      defval = {}
    elseif vartype == SSClassVar.VARTYPE.TIMER then
      defval = {
        name = libvar.name
      }
    elseif vartype == SSClassVar.VARTYPE.SORTDATA then
      defval = {
        ogrinid = libvar.def,
        sort = 1
      }
    elseif vartype == SSClassVar.VARTYPE.LISTDATA then
      defval = {
        ogrinid = libvar.def
      }
    end
    ssvar = self.ssvarPool:NewVar(vartype, defval)
    self:FillVarRunData(libvar, playerid, ssvar)
  end
  return ssvar
end

function SSLibClassVar:Set(playerid, libvarid, ssvar)
  playerid = playerid or 0
  local libvar = self.datas[libvarid]
  if not libvar then
    return false
  end
  if libvar.scope == SSLibClassVar.SCOPE.LOCAL and playerid <= 0 then
    return false
  end
  if ssvar:GetVartype() ~= libvar.vartype then
    return false
  end
  if not self:FillVarRunData(libvar, playerid, ssvar) then
    return false
  end
  return true
end

function SSLibClassVar:GetValue(playerid, libvarid)
  local ssvar = self:Get(playerid, libvarid)
  if ssvar then
    return ssvar:GetValue()
  end
end

function SSLibClassVar:SetValue(playerid, libvarid, val)
  playerid = playerid or 0
  local libvar = self.datas[libvarid]
  if not libvar then
    return false
  end
  if libvar.scope == SSLibClassVar.SCOPE.LOCAL and playerid <= 0 then
    return false
  end
  local oldvalue = self:GetValue(playerid, libvarid)
  local ssvar = self.ssvarPool:NewVar(libvar.vartype, val)
  if not ssvar then
    return false
  end
  if not self:FillVarRunData(libvar, playerid, ssvar) then
    return false
  end
  if not table.equal(oldvalue, val) and GameVM.ScriptSupportListenMgr then
    GameVM.ScriptSupportListenMgr:addChangeVarCount(libvar, playerid)
  end
  return true
end

function SSLibClassVar:NewVar(scope, vartype, libvarid, attr_name, attr_def, iscloud)
  if not self:CheckLibvaridValid(scope, vartype, libvarid) then
    print("SS ERROR! lib var, new var, libvarid is error!", scope, vartype, libvarid)
    return false
  end
  if self.datas[libvarid] then
    print("SS ERROR! lib var, new var, is already exist!", libvarid)
    return false
  end
  if not SSClassVar:CheckVarTypeAvailable(vartype) then
    print("SS ERROR! lib var, new var, vartype is error!", vartype)
    return false
  end
  if not (libvarid and attr_name) or type(libvarid) ~= "number" then
    print("SS ERROR! lib var, new var, def data is error!", libvarid, attr_name)
    return false
  end
  local libvar = {
    id = libvarid,
    name = tostring(attr_name),
    def = attr_def,
    vartype = vartype,
    iscloud = iscloud,
    scope = scope,
    val = nil
  }
  if scope == SSLibClassVar.SCOPE.GLOBAL then
    libvar.val = nil
  elseif scope == SSLibClassVar.SCOPE.LOCAL then
    libvar.val = {}
  else
    print("SS ERROR! lib var, new var, scope error!", scope)
    return false
  end
  self.datas[libvarid] = libvar
  self:InsertCategory(libvar)
  self:Callback_NewVar(libvar)
  self:SetAutoSave()
  return true
end

function SSLibClassVar:DelVar(libvarid)
  local libvar = self.datas[libvarid]
  if not libvar then
    return false
  end
  self:CleanVarRunData(libvar)
  self:RemoveCategory(libvar)
  self.datas[libvarid] = nil
  self:Callback_DelVar(libvar)
  self:SetAutoSave()
  return true
end

function SSLibClassVar:FillVarRunData(libvar, playerid, ssvar)
  if libvar then
    local scope = libvar.scope
    if scope == SSLibClassVar.SCOPE.GLOBAL then
      if libvar.val then
        libvar.val:Decrement()
        libvar.val = nil
      end
      if ssvar then
        ssvar:Increment()
        libvar.val = ssvar
      end
    elseif scope == SSLibClassVar.SCOPE.LOCAL then
      if libvar.val[playerid] then
        libvar.val[playerid]:Decrement()
        libvar.val[playerid] = nil
      end
      if ssvar then
        ssvar:Increment()
        libvar.val[playerid] = ssvar
      end
    else
      print("SS ERROR! lib var, fill var runData, scope error!", scope)
      return false
    end
    self:SetAutoSave()
  end
  return true
end

function SSLibClassVar:CleanVarRunData(libvar)
  if libvar then
    local scope = libvar.scope
    if scope == SSLibClassVar.SCOPE.GLOBAL then
      if libvar.val then
        libvar.val:Decrement()
        libvar.val = nil
      end
    elseif scope == SSLibClassVar.SCOPE.LOCAL then
      for playerid, valChild in pairs(libvar.val) do
        if valChild then
          valChild:Decrement()
          libvar.val[playerid] = nil
        end
      end
    else
      print("SS ERROR! lib var, clean var rundata, scope error!", scope)
      return false
    end
  end
  return true
end

function SSLibClassVar:Clean()
  for _, v in pairs(self.datas) do
    self:CleanVarRunData(v)
  end
  SSClassResource.Clean(self)
end

function SSLibClassVar:GetConfigById(libvarid)
  local libvar = self.datas[libvarid]
  if not libvar then
    return nil
  end
  local out = {}
  for key, val in pairs(libvar) do
    if key ~= "val" then
      out[key] = type(val) == "table" and copy_table(val) or val
    end
  end
  return out
end

function SSLibClassVar:GetCategory()
  local varlist = {}
  
  local function lock_newindex(data)
    return setmetatable(data, {
      __newindex = function(t, k, v)
        print("SS ERROR! lib var, can not new data! k=" .. tostring(k) .. ", v=" .. tostring(v))
      end
    })
  end
  
  for scope, cfgdata in pairs(self.categorys) do
    local newcfgdata = {}
    for vartype, group in pairs(cfgdata) do
      local varlist = {}
      for _, libvarid in ipairs(group) do
        local libvar = self.datas[libvarid]
        if libvar then
          local varcfg = {
            id = libvar.id,
            name = libvar.name,
            def = libvar.def,
            iscloud = libvar.iscloud
          }
          table.insert(varlist, varcfg)
        else
          print("SS ERROR! lib var, libvar is no found!", libvarid)
        end
      end
      newcfgdata[vartype] = lock_newindex(varlist)
    end
    varlist[scope] = lock_newindex(newcfgdata)
  end
  return lock_newindex(varlist)
end

function SSLibClassVar:GetRunData()
  if not self.rundata then
    local rundata = {}
    local rundata_player = {}
    local playerlist = {}
    local scope = SSLibClassVar.SCOPE.GLOBAL
    local category = self.categorys[scope] or {}
    for vartype, group in pairs(category) do
      for _, libvarid in ipairs(group) do
        local libvar = self.datas[libvarid]
        local libvarname = libvar.name or ""
        local ssvar = libvar.val
        local desc = ssvar and ssvar:GetValueDesc() or SSClassVar:GetValueDescByVal(vartype, libvar.def)
        local vardata = {
          pname = nil,
          vname = libvarname,
          value = desc or "nil"
        }
        table.insert(rundata, vardata)
      end
    end
    scope = SSLibClassVar.SCOPE.LOCAL
    category = self.categorys[scope] or {}
    for vartype, group in pairs(category) do
      for _, libvarid in ipairs(group) do
        local libvar = self.datas[libvarid] or {}
        local libvarname = libvar.name or ""
        for playerid, ssvar in pairs(libvar.val) do
          local playername = SSMgrPlayer and SSMgrPlayer:GetPlayerName(playerid)
          local desc = ssvar and ssvar:GetValueDesc() or SSClassVar:GetValueDescByVal(vartype, libvar.def)
          if playername then
            local vardata = {
              pname = playername,
              vname = libvarname,
              value = desc or "nil"
            }
            rundata_player[playerid] = rundata_player[playerid] or {}
            table.insert(rundata_player[playerid], vardata)
          end
        end
      end
    end
    for playerid, group in pairs(rundata_player) do
      for _, vardata in ipairs(group) do
        table.insert(rundata, vardata)
      end
    end
    self.rundata = rundata
    threadpool:work(function()
      threadpool:wait(1)
      self.rundata = nil
    end)
  end
  return self.rundata
end

function SSLibClassVar:Save(owid)
  local ret = false
  local buffer = {
    version = SSLibClassVar._version,
    datas = {},
    allocatedidid = {}
  }
  for scope, category in pairs(self.categorys) do
    local savecategory = {}
    local allocated = {}
    for vartype, group in pairs(category) do
      local savegroup = {}
      for _, libvarid in ipairs(group) do
        local libvar = self.datas[libvarid]
        if libvar then
          local savedata = {}
          for k, v in pairs(libvar) do
            if k == "val" then
              if libvar.scope == SSLibClassVar.SCOPE.GLOBAL then
                savedata.val = v:GetPoolIdx()
              elseif libvar.scope == SSLibClassVar.SCOPE.LOCAL then
                local ssvars = {}
                for playerid, ssvar in pairs(v) do
                  ssvars[playerid] = ssvar:GetPoolIdx()
                end
                savedata.val = ssvars
              else
                print("SS ERROR! lib var, save, scope error!", libvar.scope)
              end
            else
              savedata[k] = type(v) == "table" and copy_table(v) or v
              if k == "def" and v then
                if libvar.vartype == 3 then
                  savedata[k] = tostring(v)
                elseif libvar.vartype == 17 then
                  for i, j in pairs(savedata[k]) do
                    savedata[k][i] = tostring(j)
                  end
                end
              end
            end
          end
          table.insert(savegroup, savedata)
        else
          print("SS ERROR! lib var, can not found!", debug.traceback())
        end
      end
      allocated[vartype] = group._newestid
      savecategory[vartype] = savegroup
    end
    buffer.datas[scope] = savecategory
    buffer.allocatedidid[scope] = allocated
  end
  return self:SaveData(owid, buffer, self.modpacketid)
end

local function load_libvar_data(self, scope, vartype, varinfo, loadbuffer_player, reset)
  local libvarid = varinfo.id
  local libvarname = varinfo.name
  local libvardef = varinfo.def
  if not libvarid or not libvarname then
    print("SS ERROR! lib var, varinfo.? is nil!", varinfo)
    return false
  end
  if not self:NewVar(scope, vartype, libvarid, libvarname, libvardef) then
    print("SS ERROR! lib var, load origin failed.")
    return false
  end
  local libvar = self.datas[libvarid]
  local ret = true
  if reset then
    if scope == SSLibClassVar.SCOPE.GLOBAL then
      libvar.val = nil
    elseif scope == SSLibClassVar.SCOPE.LOCAL then
      libvar.val = {}
    else
      print("SS ERROR! lib var, load_libvar_data, scope error!", scope)
      ret = false
    end
  elseif scope == SSLibClassVar.SCOPE.GLOBAL then
    local ssvar = self.ssvarPool:NewVar(vartype, varinfo.value)
    if ssvar then
      ssvar:Increment()
    else
      print("SS ERROR! lib var, ssvar ins failed!", vartype, varinfo.value)
      ret = false
    end
    libvar.val = ssvar
  elseif scope == SSLibClassVar.SCOPE.LOCAL then
    local vals = {}
    for playerid, buffer_vartype in pairs(loadbuffer_player) do
      local buffer_datas = buffer_vartype[vartype]
      local var = buffer_datas and buffer_datas[libvarid]
      local ssvar = self.ssvarPool:NewVar(vartype, var)
      if ssvar then
        ssvar:Increment()
        vals[playerid] = ssvar
      else
        print("SS ERROR! lib var, ssvar ins failed! 2 ", vartype, varinfo.value)
        ret = false
      end
    end
    libvar.val = vals
  else
    print("SS ERROR! lib var, load_libvar_data private, scope error!", scope)
    ret = false
  end
  return ret
end

function SSLibClassVar:Load(owid, reset)
  local ret = false
  local buffer = self:LoadData(owid, self.modpacketid)
  if buffer then
    local version = buffer.version
    local datas = buffer.datas
    if version and datas and version == SSLibClassVar._version100 then
      ret = self:LoadDatas100(datas, reset)
    end
    local allocatedidid = buffer.allocatedidid
    if allocatedidid then
      for scope, v in pairs(allocatedidid) do
        for vartype, curid in pairs(v) do
          if vartype and curid then
            local category = self.categorys[scope] or {}
            local group = category[vartype] or {}
            group._newestid = curid
            category[vartype] = group
            self.categorys[scope] = category
          end
        end
      end
    end
  else
    ret = self:LoadOrigin(owid, reset)
  end
  if not ret then
    print("SS ERROR! lib var, load failed!", debug.traceback())
  end
  return ret
end

function SSLibClassVar:LoadDatas100(datas, reset)
  local ret = true
  for scope, category in pairs(datas) do
    for vartype, group in pairs(category) do
      for _, savedata in ipairs(group) do
        local libvar = {}
        for k, v in pairs(savedata) do
          if k == "val" then
            if reset then
              if scope == SSLibClassVar.SCOPE.GLOBAL then
                libvar.val = nil
              elseif scope == SSLibClassVar.SCOPE.LOCAL then
                libvar.val = {}
              else
                print("SS ERROR! lib var, load var 100, scope error!", scope)
                ret = false
              end
            elseif scope == SSLibClassVar.SCOPE.GLOBAL then
              local ssvar = self.ssvarPool:GetSSVar(v)
              if ssvar then
                ssvar:Increment()
              else
                print("SS ERROR! lib var, var get failed!", v)
                ret = false
              end
              libvar.val = ssvar
            elseif scope == SSLibClassVar.SCOPE.LOCAL then
              local ssvars = {}
              for playerid, poolidx in pairs(v) do
                local ssvar = self.ssvarPool:GetSSVar(poolidx)
                if ssvar then
                  ssvar:Increment()
                  ssvars[playerid] = ssvar
                else
                  print("SS ERROR! lib var, var get failed! 2 ", poolidx)
                  ret = false
                end
              end
              libvar.val = ssvars
            else
              print("SS ERROR! lib var, load var 100 private, scope error!", scope)
              ret = false
            end
          else
            if k == "def" and v then
              if v and savedata.vartype and savedata.vartype == 3 then
                v = tonumber(v)
              elseif v and savedata.vartype and savedata.vartype == 17 then
                for i, j in pairs(v) do
                  v[i] = tonumber(j)
                end
              end
            end
            libvar[k] = v
          end
        end
        local libvarid = libvar.id
        if libvarid then
          self.datas[libvarid] = libvar
          self:InsertCategory(libvar)
        else
          print("SS ERROR! lib var, libvar.id is nil!", libvar)
          ret = false
        end
      end
    end
  end
  return ret
end

function SSLibClassVar:LoadOrigin(owid, reset)
  owid = owid or ScriptSupportCtrl:getCurOwid()
  if not owid then
    print("SS ERROR! lib var, owid is nil!")
    return false
  end
  local vartype_playergroup = SSClassVar.VARTYPE.PLAYERGROUP
  local vartype_creaturegroup = SSClassVar.VARTYPE.CREATUREGROUP
  local temp_objgroupids = {}
  temp_objgroupids[vartype_playergroup] = {}
  temp_objgroupids[vartype_creaturegroup] = {}
  if not reset then
    self:LoadOrigin_ObjGroup(owid, vartype_playergroup, temp_objgroupids[vartype_playergroup])
    self:LoadOrigin_ObjGroup(owid, vartype_creaturegroup, temp_objgroupids[vartype_creaturegroup])
    if SSMainManager.isDevelopmentMode then
      print("player group origin data:")
      print("pgroups = ", temp_objgroupids[vartype_playergroup])
      print("creature group origin data:")
      print("cgroups = ", temp_objgroupids[vartype_creaturegroup])
    end
  end
  local vartype_timer = SSClassVar.VARTYPE.TIMER
  local temp_timers = {}
  if not reset then
    self:LoadOrigin_Timer(owid, temp_timers)
    if SSMainManager.isDevelopmentMode then
      print("timer origin data:")
      print("timerdata = ", temp_timers)
    end
  end
  local loadbuffer_player = {}
  if not reset then
    local dataPlayer = ScriptSupportVariable:file_to_data(owid, "player_arch.data", "ss/trigger_vars")
    if type(dataPlayer) == "table" then
      for playerid, data_types in pairs(dataPlayer) do
        playerid = tonumber(playerid)
        local loadbuffer_vartype = {}
        for vartype, data_vars in pairs(data_types) do
          local var_datas = {}
          if vartype == vartype_playergroup or vartype == vartype_creaturegroup then
            local objbuffers = temp_objgroupids[vartype]
            for _, var in ipairs(data_vars) do
              local objs = objbuffers[var.value]
              if not objs then
                print("SS ERROR! lib var, load origin failed! objbuffers=", objbuffers)
              end
              var_datas[var.id] = objs or {}
            end
          elseif vartype == vartype_timer then
            for _, var in ipairs(data_vars) do
              local timerinfo = temp_timers[var.value]
              if not timerinfo then
                print("SS ERROR! lib var, load origin failed! timerinfo=", timerinfo)
              end
              timerinfo = timerinfo or {}
              timerinfo.name = var.name
              var_datas[var.id] = timerinfo
            end
          else
            for _, var in ipairs(data_vars) do
              var_datas[var.id] = var.value
            end
          end
          loadbuffer_vartype[vartype] = var_datas
        end
        loadbuffer_player[playerid] = loadbuffer_vartype
      end
    end
  end
  local data = ScriptSupportCtrl:loadVariableData(owid)
  if not data or type(data) ~= "table" then
    return true
  end
  local ret = true
  for scope, cfgdata in pairs(data) do
    if scope == SSLibClassVar.SCOPE.GLOBAL or scope == SSLibClassVar.SCOPE.LOCAL then
      for vartype, group in pairs(cfgdata) do
        for _, varinfo in ipairs(group) do
          if vartype == vartype_playergroup or vartype == vartype_creaturegroup then
            local objbuffers = temp_objgroupids[vartype]
            local objs = varinfo.value and objbuffers[varinfo.value]
            if not reset and not objs then
              print("SS ERROR! lib var, origin var data invailed! vartype=" .. tostring(vartype), varinfo)
            end
            varinfo.value = objs or {}
            varinfo.def = nil
          elseif vartype == vartype_timer then
            local timerinfo = temp_timers[varinfo.value]
            if not reset and not timerinfo then
              print("SS ERROR! lib var, origin var data invailed! vartype=" .. tostring(vartype), varinfo)
            end
            timerinfo = timerinfo or {}
            timerinfo.name = varinfo.name
            varinfo.value = timerinfo
            varinfo.def = nil
          end
          if not load_libvar_data(self, scope, vartype, varinfo, loadbuffer_player, reset) then
            print("SS ERROR! lib var, load origin failed! - load_libvar_data")
            ret = false
          end
        end
      end
    end
  end
  return ret
end

function SSLibClassVar:LoadOrigin_ObjGroup(owid, vartype, ret_groupids)
  local savefile
  if vartype == SSClassVar.VARTYPE.PLAYERGROUP then
    savefile = "pgroup_arch.data"
  elseif vartype == SSClassVar.VARTYPE.CREATUREGROUP then
    savefile = "cgroup_arch.data"
  else
    return false
  end
  local data = ScriptSupportVariable:file_to_data(owid, savefile, "/ss/trigger_vars/")
  if SSMainManager.isDevelopmentMode then
    print("origin obj group:", vartype)
    print(data)
  end
  if not data then
    return true
  end
  if type(data) ~= "table" then
    print("SS ERROR! lib var, load origin - obj group failed! data=", data)
    return false
  end
  local ret = true
  data.dataIdx = nil
  for key, objs in pairs(data) do
    if type(key) ~= "string" then
      print("SS ERROR! lib var, failed! key=", key)
    end
    if ret_groupids[key] then
      print("SS ERROR! lib var, the same objgroup id!", tostring(vartype), tostring(key))
    else
      ret_groupids[key] = objs
    end
  end
  return ret
end

function SSLibClassVar:LoadOrigin_Timer(owid, ret_timers)
  local datas = ScriptSupportVariable:file_to_data(owid, "timervar.data", "timers")
  if SSMainManager.isDevelopmentMode then
    print("origin minitimer:")
    print(datas)
  end
  if not datas then
    return
  end
  local m_maxPauseVal = datas.maxpause or 1
  local m_AllSecond = m_maxPauseVal + 1
  local t_timers = datas.data or {}
  for timerid, val in pairs(t_timers) do
    local interval = val.interval
    local positive = val.positive
    local repeated = val.repeated
    local pauseval = val.pauseval
    local firetime = val.firetime
    interval = 0 < interval and interval or 0
    if 0 < pauseval and firetime == -1 then
      firetime = m_AllSecond - pauseval
      pauseval = 0
    end
    local runtime = delegate(function()
      if firetime == 0 then
        return 0
      end
      if 0 < pauseval then
        if interval == 0 then
          return pauseval
        elseif not repeated and m_AllSecond > firetime + interval then
          return 0
        end
        return interval > pauseval and interval - pauseval or 0
      end
      local deltatime = m_AllSecond - firetime
      if interval == 0 then
        return 0 < deltatime and deltatime or 0
      end
      if deltatime < 0 then
        return 0
      end
      if repeated then
        return deltatime < interval and interval - deltatime or interval
      end
      return positive and interval + deltatime or interval - deltatime
    end)
    local runstate = delegate(function()
      if firetime == 0 then
        return SSMgrClassMiniTimer.RUNSTATE.IDLE
      elseif 0 < pauseval then
        return SSMgrClassMiniTimer.RUNSTATE.PAUSE
      else
        return SSMgrClassMiniTimer.RUNSTATE.PLAYING
      end
    end)
    if ret_timers[timerid] then
      print("SS ERROR! lib var, the same timer id!", tostring(timerid))
    else
      local timerinfo = {
        begtime = interval,
        isbackward = not positive,
        isrepeated = repeated,
        runtime = runtime,
        runstate = runstate
      }
      ret_timers[timerid] = timerinfo
    end
  end
end

function SSLibClassVar:ExportLibVars(libvarids)
  local exportdatas = {}
  for scope, category in pairs(self.categorys) do
    local savecategory = {}
    for vartype, group in pairs(category) do
      local savegroup = {}
      for _, libvarid in ipairs(group) do
        if not libvarids or libvarids[libvarid] then
          local libvar = self.datas[libvarid]
          if libvar then
            local savedata = {}
            for k, v in pairs(libvar) do
              if k == "val" then
                local scope = libvar.scope
                if scope == SSLibClassVar.SCOPE.GLOBAL then
                elseif scope == SSLibClassVar.SCOPE.LOCAL then
                  savedata[k] = {}
                end
              elseif k == "def" then
                if type(v) ~= "table" then
                  local def
                  if libvar.vartype == SSClassVar.VARTYPE.BLOCKTYPE then
                    def = DefMgr:getBlockDef(v, false)
                  elseif libvar.vartype == SSClassVar.VARTYPE.ITEMTYPE then
                    def = DefMgr:getItemDef(v, false)
                  elseif libvar.vartype == SSClassVar.VARTYPE.ACTORID then
                    def = DefMgr:getMonsterDef(v, false)
                  end
                  if def and def.gamemod and def.gamemod:isExportMod() then
                    savedata[k] = 0
                  else
                    savedata[k] = v
                  end
                else
                  local tmp = {}
                  if libvar.vartype == SSClassVar.VARTYPE.BLOCKTYPEGROUP then
                    for _, id in pairs(v) do
                      local def = DefMgr:getBlockDef(id, false)
                      if def and def.gamemod and def.gamemod:isExportMod() then
                        table.insert(tmp, 0)
                      else
                        table.insert(tmp, id)
                      end
                    end
                  elseif libvar.vartype == SSClassVar.VARTYPE.ITEMTYPEGROUP then
                    for _, id in pairs(v) do
                      local def = DefMgr:getItemDef(id, false)
                      if def and def.gamemod and def.gamemod:isExportMod() then
                        table.insert(tmp, 0)
                      else
                        table.insert(tmp, id)
                      end
                    end
                  elseif libvar.vartype == SSClassVar.VARTYPE.CREATURETYPEGROUP then
                    for _, id in pairs(v) do
                      local def = DefMgr:getMonsterDef(id, false)
                      if def and def.gamemod and def.gamemod:isExportMod() then
                        table.insert(tmp, 0)
                      else
                        table.insert(tmp, id)
                      end
                    end
                  else
                    tmp = v and copy_table(v) or {}
                  end
                  savedata[k] = tmp
                end
              elseif k == "iscloud" then
                savedata[k] = false
              else
                savedata[k] = type(v) == "table" and copy_table(v) or v
              end
            end
            table.insert(savegroup, savedata)
          end
        end
      end
      savecategory[vartype] = savegroup
    end
    exportdatas[scope] = savecategory
  end
  local buffer = {
    version = SSLibClassVar._version,
    datas = exportdatas
  }
  return buffer
end

function SSLibClassVar:ImportLibVars(datas)
  self:InitData()
  local ret = false
  local version = buffer.version
  local datas = buffer.datas
  if version and datas and version == SSLibClassVar._version100 then
    ret = self:LoadDatas100(datas)
  end
  return ret
end

function SSLibClassVar:InsertCategory(libvar)
  local scope = libvar.scope
  local vartype = libvar.vartype
  local libvarid = libvar.id
  local libvarname = libvar.name
  local category = self.categorys[scope] or {}
  local group = category[vartype] or {}
  table.insert(group, libvarid)
  group._newestid = libvarid
  group._index_nameToId = group._index_nameToId or {}
  group._index_nameToId[libvarname] = libvarid
  category[vartype] = group
  self.categorys[scope] = category
end

function SSLibClassVar:RemoveCategory(libvar)
  local scope = libvar.scope
  local vartype = libvar.vartype
  local libvarid = libvar.id
  local libvarname = libvar.name
  local category = self.categorys[scope]
  local group = category and category[vartype]
  if group then
    for i, v in ipairs(group) do
      if v == libvarid then
        table.remove(group, i)
        break
      end
    end
    group._index_nameToId[libvarname] = nil
  end
end

function SSLibClassVar:GetLibvar(libvarid)
  return self.datas[libvarid]
end

function SSLibClassVar:Libvarid2Localid(libvarid)
  return libvarid % SSLibClassVar.VARCFG_RATE
end

function SSLibClassVar:Libvarid2Vartype(libvarid)
  local scope = math.floor(libvarid / SSLibClassVar.SCOPE_RATE)
  libvarid = libvarid % SSLibClassVar.SCOPE_RATE
  local varcfg = math.floor(libvarid / SSLibClassVar.VARCFG_RATE)
  local vartype = self:Varcfg2Vartype(varcfg)
  local localid = libvarid % SSLibClassVar.VARCFG_RATE
  return scope, vartype, localid
end

function SSLibClassVar:CheckLibvaridValid(scope, vartype, libvarid)
  if not scope or not vartype then
    print("SS ERROR! lib var, check libid valid! params error!", scope, vartype, libvarid)
  end
  if not libvarid then
    return false
  end
  local varcfg = self:Vartype2Varcfg(vartype)
  local min = scope * SSLibClassVar.SCOPE_RATE + varcfg * SSLibClassVar.VARCFG_RATE + 1
  local max = min + SSLibClassVar.VARCFG_RATE - 2
  return libvarid >= min and libvarid <= max
end

function SSLibClassVar:CalcNewLibvarid(scope, vartype)
  if not scope or not vartype then
    print("SS ERROR! lib var, calc new libid! params error!", scope, vartype)
  end
  local category = self.categorys[scope]
  local group = category and category[vartype]
  local newestid = group and group._newestid or 0
  local varcfg = self:Vartype2Varcfg(vartype)
  local min = scope * SSLibClassVar.SCOPE_RATE + varcfg * SSLibClassVar.VARCFG_RATE
  local max = min + SSLibClassVar.VARCFG_RATE - 2
  if newestid < min or newestid >= max then
    newestid = min
  end
  for libvarid = newestid + 1, max do
    if not self.datas[libvarid] then
      return libvarid
    end
  end
  for libvarid = min + 1, newestid do
    if not self.datas[libvarid] then
      return libvarid
    end
  end
  print("SS ERROR! lib var, libid is overflow!")
  return nil
end

function SSLibClassVar:GetLibvaridByCategory(scope, vartype, idx)
  local category = self.categorys[scope]
  local group = category and category[vartype]
  local libvarid = group and group[idx]
  return libvarid
end

function SSLibClassVar:GetDataByCategory(scope, vartype, idx)
  local libvarid = self:GetLibvaridByCategory(scope, vartype, idx)
  return libvarid and self.datas[libvarid]
end

function SSLibClassVar:GetAvailableVartypesByCategory(scope)
  local vartypes = {}
  local category = self.categorys[scope]
  if category then
    for vartype, group in pairs(category) do
      if 0 < #group then
        table.insert(vartypes, vartype)
      end
    end
  end
  return vartypes
end

function SSLibClassVar:SetDataByCategory(libvarid, varname, vardef, iscloud)
  if not (libvarid and varname) or string.len(varname) == 0 then
    print("SS ERROR! lib var, SetDataByCategory, params error!", libvarid, varname, vardef)
    return false
  end
  local libvar = self.datas[libvarid]
  if not libvar or libvar.id ~= libvarid then
    print("SS ERROR! lib var, SetDataByCategory, libid not same!", libvarid, libvar)
    return false
  end
  local scope = libvar.scope
  local vartype = libvar.vartype
  local oldname = libvar.name
  local olddef = libvar.def
  local oldcloud = libvar.iscloud
  local ret = true
  if oldcloud ~= iscloud then
    libvar.iscloud = iscloud
  end
  if oldname ~= varname then
    do
      local category = self.categorys[scope]
      local group = category and category[vartype]
      local nameToId = group and group._index_nameToId
      if nameToId then
        nameToId[oldname] = nil
        nameToId[varname] = libvarid
      else
        print("SS ERROR! lib var, SetDataByCategory, nameToId is error!", group)
      end
    end
    libvar.name = varname
    self:Callback_ChangeVarName(libvar)
  end
  if not table.equal(olddef, vardef) then
    if type(vardef) == "table" then
      libvar.def = copy_table(vardef)
    else
      libvar.def = vardef
    end
    if vartype ~= SSClassVar.VARTYPE.PLAYERGROUP and vartype ~= SSClassVar.VARTYPE.CREATUREGROUP and vartype ~= SSClassVar.VARTYPE.TIMER and not self:CleanVarRunData(libvar) then
      ret = false
    end
  end
  self:SetAutoSave()
  return ret
end

function SSLibClassVar:DelVarByCategory(scope, vartype, idx)
  local libvar = self:GetDataByCategory(scope, vartype, idx)
  local libvarid = libvar and libvar.id
  if libvarid then
    return self:DelVar(libvarid)
  end
  return false
end

function SSLibClassVar:GetVarCountByCategory(scope)
  local category = self.categorys[scope]
  if not category then
    return 0
  end
  local count = 0
  for vartype, group in pairs(category) do
    count = count + #group
  end
  return count
end

function SSLibClassVar:GetCVarCountByScope(scope)
  local category = self.categorys[scope]
  if not category then
    return 0
  end
  local count = 0
  for vartype, group in pairs(category) do
    for _, libvarid in ipairs(group) do
      local libvar = self.datas[libvarid]
      if libvar and libvar.iscloud then
        count = count + 1
      end
    end
  end
  return count
end

function SSLibClassVar:FindLibvaridByName(scope, vartype, libvarname)
  if not (scope and vartype and libvarname) or not (string.len(libvarname) > 0) then
    print("SS ERROR! lib var, FindLibvaridByName, params is error!", scope, vartype, libvarname)
    return nil
  end
  local category = self.categorys[scope]
  local group = category and category[vartype]
  local nameToId = group and group._index_nameToId
  local libvarid = nameToId and nameToId[libvarname]
  return libvarid
end

function SSLibClassVar:CheckLibvarSameName(scope, vartype, checkname, exceptIdx)
  if not (scope and vartype) or not checkname then
    print("SS ERROR! lib var, CheckLibvarSameName, params is error!", scope, vartype, checkname, exceptIdx)
  end
  local libvarid = self:FindLibvaridByName(scope, vartype, checkname)
  if not libvarid then
    return false
  end
  if exceptIdx then
    local exceptLibvarid = self:GetLibvaridByCategory(scope, vartype, exceptIdx)
    if exceptLibvarid == libvarid then
      return false
    end
  end
  return true
end

function SSLibClassVar:Callback_NewVar(libvar)
end

function SSLibClassVar:Callback_DelVar(libvar)
end

function SSLibClassVar:Callback_ChangeVarName(libvar)
  local scope = libvar.scope
  local vartype = libvar.vartype
  if vartype == SSClassVar.VARTYPE.TIMER then
    local function func_changename(id, name)
      if SSMgrMiniTimer then
        SSMgrMiniTimer:SetTimerName(id, name)
      end
    end
    
    if scope == SSLibClassVar.SCOPE.GLOBAL then
      local value = libvar.val and libvar.val:GetValue()
      local name = libvar.name
      if value and name then
        func_changename(value, name)
      end
    elseif scope == SSLibClassVar.SCOPE.LOCAL then
      local name = libvar.name
      for _, ssvar in pairs(libvar.val) do
        local value = ssvar:GetValue()
        func_changename(value, name)
      end
    end
  end
end

function SSLibClassVar:PackContent(datas, uin)
  if self.io then
    return self.io:PackContent(datas, uin)
  end
end

function SSLibClassVar:UnPackContent(content, uin)
  if self.io then
    return self.io:UnPackContent(content, uin)
  end
end

function SSLibClassVar:ToRunMode(owid, reset)
  if reset then
    for _, v in pairs(self.datas) do
      self:CleanVarRunData(v)
    end
    self.ssvarPool:CleanRefcntZero()
  end
end

function SSLibClassVar:ToEditMode(owid, reset)
  if reset then
    for _, v in pairs(self.datas) do
      self:CleanVarRunData(v)
    end
    self.ssvarPool:CleanRefcntZero()
  end
end

function SSLibClassVar:insertValueInGroup(libvarid, value, index)
  local libvar = self.datas[libvarid]
  if not libvar then
    return false
  end
  if not index or index and index <= 0 or index and index > #libvar.def then
    table.insert(libvar.def, value)
  else
    table.insert(libvar.def, index, value)
  end
  self:SetAutoSave()
  return true
end

function SSLibClassVar:RemoveGroupValueByIndex(libvarid, index)
  local libvar = self.datas[libvarid]
  if not (libvar and index) or index <= 0 then
    return false
  end
  index = index > #libvar.def and #libvar.def or index
  table.remove(libvar.def, index)
  self:SetAutoSave()
  return true
end

function SSLibClassVar:ReplaceAllLibvarCreatures(objSrc, objDes)
  local category = self.categorys[SSLibClassVar.SCOPE.GLOBAL]
  if category then
    local group = category[SSClassVar.VARTYPE.CREATURE]
    if group then
      for _, libvarid in ipairs(group) do
        local libvar = self.datas[libvarid]
        if libvar.val and libvar.val:GetValue() == objSrc then
          libvar.val:SyncData(objDes)
        end
      end
    end
    group = category[SSClassVar.VARTYPE.CREATUREGROUP]
    if group then
      for _, libvarid in ipairs(group) do
        local libvar = self.datas[libvarid]
        if libvar.val then
          local groupid = libvar.val:GetValue()
          local data = SSMgrCreatureGroup:GetData(groupid)
          if data then
            for _, value in pairs(data) do
              if value.val == objSrc then
                value.val = objDes
              end
            end
          end
        end
      end
    end
  end
  category = self.categorys[SSLibClassVar.SCOPE.LOCAL]
  if not category then
    return
  end
  local group = category[SSClassVar.VARTYPE.CREATURE]
  if group then
    for _, libvarid in ipairs(group) do
      local libvar = self.datas[libvarid]
      if libvar.val then
        for playerid, ssvar in pairs(libvar.val) do
          if ssvar:GetValue() == objSrc then
            ssvar:SyncData(objDes)
          end
        end
      end
    end
  end
  group = category[SSClassVar.VARTYPE.CREATUREGROUP]
  if group then
    for _, libvarid in ipairs(group) do
      local libvar = self.datas[libvarid]
      if libvar.val then
        for playerid, ssvar in pairs(libvar.val) do
          local groupid = ssvar:GetValue()
          local data = SSMgrCreatureGroup:GetData(groupid)
          if data then
            for _, value in pairs(data) do
              if value.val == objSrc then
                value.val = objDes
              end
            end
          end
        end
      end
    end
  end
end

function SSLibClassVar:GetByDef(playerid, defname)
  playerid = playerid or 0
  local libvar
  for k, v in pairs(self.datas) do
    if v.def then
      if type(v.def) == "table" and v.def[1] == defname then
        libvar = v
        break
      elseif v.def == defname then
        libvar = v
        break
      end
    end
  end
  if not libvar then
    return nil
  end
  local scope = libvar.scope
  local vartype = libvar.vartype
  if scope == SSLibClassVar.SCOPE.LOCAL and playerid <= 0 then
    return nil
  end
  local ssvar
  if scope == SSLibClassVar.SCOPE.GLOBAL then
    ssvar = libvar.val
  elseif scope == SSLibClassVar.SCOPE.LOCAL then
    ssvar = libvar.val[playerid]
  else
    print("SS ERROR! lib var, get, scope error!", scope)
    return nil
  end
  if not ssvar then
    local defval = libvar.def
    if vartype == SSClassVar.VARTYPE.SORTDATA then
      defval = {
        ogrinid = libvar.def,
        sort = 1
      }
    elseif vartype == SSClassVar.VARTYPE.LISTDATA then
      defval = {
        ogrinid = libvar.def
      }
    end
    ssvar = self.ssvarPool:NewVar(vartype, defval)
    self:FillVarRunData(libvar, playerid, ssvar)
  end
  return ssvar
end

function SSLibClassVar:RecoveryCloudValue(playerid, libvarid, val)
  playerid = playerid or 0
  local libvar = self.datas[libvarid]
  if not libvar then
    return false
  end
  if libvar.scope == SSLibClassVar.SCOPE.LOCAL and playerid <= 0 then
    return false
  end
  if not libvar.iscloud then
    return false
  end
  local newgroupid
  local value = self:GetValue(playerid, libvarid)
  if value and (libvar.vartype >= SSClassVar.VARTYPE.SITEGROUP and libvar.vartype <= SSClassVar.VARTYPE.EFFECTTYPEGROUP or libvar.vartype == SSClassVar.VARTYPE.PLAYERGROUP or libvar.vartype == SSClassVar.VARTYPE.CREATUREGROUP) then
    val = value
    newgroupid = value
  end
  local ssvar = self.ssvarPool:NewVar(libvar.vartype, val)
  if not ssvar then
    return false
  end
  if not self:FillVarRunData(libvar, playerid, ssvar) then
    return false
  end
  return true, newgroupid
end

function SSLibClassVar:GetGroupCloudVarInfo(rungroupid)
  for ix, libvar in pairs(self.datas) do
    if libvar.val and (libvar.vartype >= SSClassVar.VARTYPE.SITEGROUP and libvar.vartype <= SSClassVar.VARTYPE.EFFECTTYPEGROUP or libvar.vartype == SSClassVar.VARTYPE.PLAYERGROUP or libvar.vartype == SSClassVar.VARTYPE.CREATUREGROUP) then
      if libvar.scope == 1 and libvar.val.data then
        if libvar.val.data.value == rungroupid then
          return libvar
        end
      else
        for uin, value in pairs(libvar.val) do
          if value.data.value == rungroupid then
            return libvar, uin
          end
        end
      end
    end
  end
end
