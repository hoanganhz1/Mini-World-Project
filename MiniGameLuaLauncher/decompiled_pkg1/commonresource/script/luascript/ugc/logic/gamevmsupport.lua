_G._owid_ = nil
_G._LoadMode_ = {}
_G._Active_ = false
_G._GScriptFenv_ = nil
_G._UScriptFenv_ = nil
_G._GameVMSupport_ = nil
_G._funcScriptCodeTick_ = nil
_G.APIMgrList = {
  ScriptSupportEvent = "ScriptSupportEvent",
  Game = "ApiGame",
  World = "ApiWorld",
  Actor = "ApiActor",
  Player = "ApiPlayer",
  PlayerGroup = "ApiPlayerGroup",
  Creature = "ApiCreature",
  CreatureGroup = "ApiCreatureGroup",
  GameRule = "ApiGameRule",
  MapMark = "ApiMapMark",
  UI = "ApiUI",
  GameEventQue = "ApiGameEventQue",
  WorldContainer = "ApiWorldContainer",
  MiniTimer = "ApiMiniTimer",
  Block = "ApiBlock",
  Team = "ApiTeam",
  Area = "ApiArea",
  Spawnport = "ApiSpawnport",
  Backpack = "ApiBackpack",
  VarLib2 = "ApiVarLib2",
  ObjectLib = "ApiObjectLib",
  Item = "ApiItem",
  Chat = "ApiChat",
  Debug = "ApiDebug",
  Task = "ApiTask",
  Buff = "ApiBuff",
  Graphics = "ApiGraphics",
  ListenParam = "ApiListenParam",
  Valuegroup = "ApiValuegroup",
  ScriptSupportListenMgr = "ScriptSupportListenMgr",
  Customui = "ApiCustomui",
  DisPlayBoard = "ApiDisplayBoard",
  MiniCode = "ApiMiniCode",
  CloudSever = "ApiCloudSever",
  Dynamic = "ApiDynamic"
}
_G.VarClassName = {
  TriggerCreatureVar = true,
  TriggerCGroupVar = true,
  TriggerValueGroupVar = true,
  TriggerValuePrivateGroupVar = true,
  TriggerItemVar = true,
  TriggerPlayerVar = true,
  TriggerPGroupVar = true,
  TriggerTeamVar = true,
  TriggerVarLibVar = true,
  TriggerVarLibVar2 = true,
  TriggerWorldValue = true
}
_G.wrapper = {}
_G.wrapper.stub = {}
_G.GameVM = {}
local ApiList = {
  "ScriptSupportListenMgr",
  "ScriptSupportEvent",
  "Spawnport",
  "Item",
  "MiniTimer",
  "World",
  "Creature",
  "WorldContainer",
  "Graphics",
  "UI",
  "MiniCode",
  "ListenParam",
  "Buff",
  "CreatureGroup",
  "PlayerGroup",
  "Block",
  "Task",
  "Backpack",
  "Team",
  "Actor",
  "Debug",
  "DisPlayBoard",
  "MapMark",
  "Valuegroup",
  "GameEventQue",
  "Customui",
  "Chat",
  "Player",
  "ObjectLib",
  "CloudSever",
  "Area",
  "Game",
  "GameRule",
  "VarLib2",
  "Dynamic"
}

function GameVmTriggerInit(owid, debugToggle, loadMode, msec)
  _G._owid_ = owid
  _G._LoadMode_ = loadMode or {}
  _G._Active_ = false
  _G._GameVMSupport_ = _G._GameVMSupport_ or {}
  _G._funcScriptCodeTick_ = {}
  _G.wrapper.stub = nil
  _G.GameVM = {}
  InitGameAPI()
  for _, apiname in ipairs(ApiList) do
    local classname = APIMgrList[apiname]
    if classname and class[classname] then
      _G.GameVM[apiname] = class[classname].new()
    end
  end
  _G.GameVM.Trigger = class.Trigger.new(debugToggle, _LoadMode_)
  Dev_HotFixByFile()
  InitScriptFenv("_GScriptFenv_")
  InitScriptFenv("_UScriptFenv_")
  SSTPrintInit(_G._GScriptFenv_)
  SSTPrintInit(_G._UScriptFenv_)
  _G.GameVM.threadpool = _G.GameVM_threadpool
  _G.GameVM.threadpool:init(msec, 250)
  _G._Active_ = true
end

function SSTReleaseTrigger()
  GameVmClassSnyc:Singleton():ClearData()
  _G.GameVM.threadpool:exit()
  _G.GameVM.threadpool = nil
  _G._Active_ = false
  _G.wrapper.stub = {}
  ReleaseScriptFenv()
  _G.GameVM.Trigger:stop()
  _G.GameVM.Trigger = nil
  for apiname, _ in pairs(_G.GameVM) do
    _G.GameVM[apiname] = nil
  end
  _G._funcScriptCodeTick_ = nil
  _G._LoadMode_ = nil
  _G._owid_ = nil
end

function InitScriptFenv(name)
  local os_time = os.time
  local os_date = os.date
  local genv = _G
  local _ScriptFenv_buffer_ = {}
  local _ScriptFenv_base_ = {
    io = {},
    loadfile = function()
    end,
    dofile = function()
    end,
    package = {},
    require = function()
    end,
    os = {time = os_time, date = os_date},
    debug = {
      traceback = function()
        return ""
      end
    },
    loadstring = function()
      _G.ShowGameTips("Please use LoadLuaScript")
    end,
    isTypeError = _G.isTypeError or function()
      return true
    end
  }
  local _ScriptFenv_G_ = _G.GameVMConfig._ScriptFenv_G_
  local gfunc = {}
  for k, v in pairs(_ScriptFenv_G_) do
    if type(genv[k]) == "function" then
      gfunc[k] = genv[k]
    end
  end
  local gtable = {}
  _G[name] = setmetatable({}, {
    __index = function(t, key)
      local data = _ScriptFenv_base_[key]
      if data ~= nil then
        return data
      end
      local data = _ScriptFenv_buffer_[key]
      if data ~= nil then
        return data
      end
      if _ScriptFenv_G_[key] then
        if gfunc[key] then
          return gfunc[key]
        elseif key == "CurEventParam" then
          return genv[key]
        else
          if gtable[key] then
            return gtable[key]
          end
          local rr = genv[key]
          if type(rr) == "table" then
            local ret = {}
            setmetatable(ret, {
              __index = function(tT, keyT)
                if genv[key] and genv[key][keyT] then
                  return genv[key][keyT]
                end
              end,
              __newindex = function(tT, keyT, valT)
              end,
              __metatable = "read only"
            })
            gtable[key] = ret
            return ret
          end
          return rr
        end
      end
    end,
    __newindex = function(t, key, val)
      if _ScriptFenv_base_[key] ~= nil then
        return
      end
      _ScriptFenv_buffer_[key] = val
    end,
    __metatable = "read only"
  })
end

function ReleaseScriptFenv()
  _G._GScriptFenv_ = nil
  _G._UScriptFenv_ = nil
end

function IsDebugOn()
  return _LoadMode_.debug and _LoadMode_.pc and true or false
end

function SSTTick(msec)
  if not _G._Active_ then
    return
  end
  _G.GameVM.ScriptSupportListenMgr:Tick()
  _G.GameVM.threadpool:update(msec)
  ScriptSupportTask:OnTick()
  GameVmClassSnyc:Singleton():OnTick()
end

function SSTRemoveListenMgr(data)
  _G.GameVM.ScriptSupportListenMgr:removeListenObjs(data)
end

function SSTRefreshGraphicsEvent(data)
end

function SSTParseParam(param)
  local CurEventParam = {}
  if not param then
    return CurEventParam
  end
  if param.def then
    CurEventParam = copy_table(param.def)
  end
  local t_param = {
    eventobjid = param.eventobjid,
    toobjid = param.toobjid
  }
  local obevent = param.eventobjid and param.eventobjid > 0 and observer_event_info and observer_event_info(t_param) or nil
  local objtype, toltype, shortix
  if obevent then
    objtype = obevent.objtype
    toltype = obevent.toltype
    shortix = obevent.shortix
    if not param.x or not param.z then
      param.x, param.y, param.z = obevent.x, obevent.y, obevent.z
    end
  end
  local eventobjid = param.eventobjid
  if eventobjid then
    if objtype then
      objtype = GameActorTypeToObjType[objtype]
      if objtype == OBJ_TYPE.OBJTYPE_PLAYER then
        CurEventParam.TriggerByPlayer = eventobjid
        if shortix then
          CurEventParam.EventShortCutIdx = shortix
        elseif Player and Player.getCurShotcut then
          local ret, shotcut = _G.GameVM.Player:getCurShotcut(eventobjid)
          if ret == ErrorCode.OK then
            CurEventParam.EventShortCutIdx = shotcut
          end
        end
      elseif objtype == OBJ_TYPE.OBJTYPE_CREATURE then
        CurEventParam.TriggerByCreature = eventobjid
      elseif objtype == OBJ_TYPE.OBJTYPE_DROPITEM then
        CurEventParam.EventTargetDropItem = eventobjid
      elseif objtype == OBJ_TYPE.OBJTYPE_MISSILE then
        CurEventParam.TriggerByMissile = eventobjid
      end
    elseif _G.GameVM.Actor and _G.GameVM.Actor.getObjType then
      local ret, objtype = _G.GameVM.Actor:getObjType(eventobjid)
      print("SSTParseParam2", ret, objtype)
      if ret == ErrorCode.OK then
        if objtype == OBJ_TYPE.OBJTYPE_PLAYER then
          CurEventParam.TriggerByPlayer = eventobjid
        elseif objtype == OBJ_TYPE.OBJTYPE_CREATURE then
          CurEventParam.TriggerByCreature = eventobjid
        elseif objtype == OBJ_TYPE.OBJTYPE_DROPITEM then
          CurEventParam.EventTargetDropItem = eventobjid
        elseif objtype == OBJ_TYPE.OBJTYPE_MISSILE then
          CurEventParam.TriggerByMissile = eventobjid
        end
      elseif eventobjid ~= 0 and param.msgStr == "Game.AnyPlayer.LeaveGame" then
        CurEventParam.TriggerByPlayer = eventobjid
      end
    end
  end
  local toobjid = param.toobjid
  if toobjid then
    if toltype then
      toltype = GameActorTypeToObjType[toltype]
      if toltype == OBJ_TYPE.OBJTYPE_PLAYER then
        CurEventParam.EventTargetPlayer = toobjid
      elseif toltype == OBJ_TYPE.OBJTYPE_CREATURE then
        CurEventParam.EventTargetCreature = toobjid
      elseif toltype == OBJ_TYPE.OBJTYPE_DROPITEM then
        CurEventParam.EventTargetDropItem = toobjid
      elseif toltype == OBJ_TYPE.OBJTYPE_MISSILE then
        CurEventParam.TriggerByMissile = toobjid
      end
    elseif _G.GameVM.Actor and _G.GameVM.Actor.getObjType then
      local ret, objtype = _G.GameVM.Actor:getObjType(toobjid)
      if ret == ErrorCode.OK then
        if objtype == OBJ_TYPE.OBJTYPE_PLAYER then
          CurEventParam.EventTargetPlayer = toobjid
        elseif objtype == OBJ_TYPE.OBJTYPE_CREATURE then
          CurEventParam.EventTargetCreature = toobjid
        elseif objtype == OBJ_TYPE.OBJTYPE_DROPITEM then
          CurEventParam.EventTargetDropItem = toobjid
        elseif objtype == OBJ_TYPE.OBJTYPE_MISSILE then
          CurEventParam.TriggerByMissile = toobjid
        end
      end
    end
  end
  local x = param.x
  local y = param.y or -1
  local z = param.z
  if x and z then
    CurEventParam.EventTargetPos = {
      x = x,
      y = y,
      z = z
    }
  elseif not CurEventParam.EventTargetPos and eventobjid and _G.GameVM.Actor and _G.GameVM.Actor.getPosition then
    local ret, x, y, z = _G.GameVM.Actor:getPosition(eventobjid)
    if ret == ErrorCode.OK then
      CurEventParam.EventTargetPos = {
        x = x,
        y = y,
        z = z
      }
    end
  end
  CurEventParam.EventTargetItemNum = param.itemnum
  CurEventParam.EventTargetAct = param.act
  CurEventParam.EventTargetEffect = param.effectid
  CurEventParam.EventADName = param.EventADName
  CurEventParam.EventExeResult = param.EventExeResult
  CurEventParam.EquipItemPos = param.itemix
  CurEventParam.Hurtlv = param.hurtlv
  CurEventParam.Itemnum = param.itemnum
  CurEventParam.ex_customparams = param.ex_customparams
  CurEventParam.EventElementID = param.btnelenemt
  CurEventParam.EventUIID = param.CoustomUI
  CurEventParam.EventString = param.content
  CurEventParam.EventAreaid = param.areaid
  if param.customdata then
    CurEventParam.CloudValue = json2table(param.customdata)
  end
  if param.defaultvalue and param.msgStr == "Item.Create" then
    CurEventParam.DropItemType = param.defaultvalue
  end
  CurEventParam.EventQQMusic = param.qqMusicId
  local helperobjid = param.helperobjid
  if helperobjid then
    CurEventParam.HelpObjid = helperobjid
  end
  if param.msgStr == "Player.InvateFriend" then
    CurEventParam.EventTargetPlayer = toobjid
  end
  return CurEventParam
end

function SSTParseParamEx(CurEventParam, param, modpacketid)
  CurEventParam.EventTargetBlock = param.blockid
  CurEventParam.EventTargetItemID = param.itemid
  CurEventParam.Actorid = param.actorid
  CurEventParam.Craftid = param.craftid
  CurEventParam.Furanceid = param.furanceid
  CurEventParam.Plotid = param.plotid
  CurEventParam.EventTargetBuff = {
    id = param.buffid,
    lvl = param.bufflvl or 1
  }
  CurEventParam.targetactorid = param.targetactorid
  CurEventParam.modpacketid = modpacketid or nil
end

local plugintype_fill = {
  block = {
    plugintype = "blockid",
    transCurrent2Origin = function(pluginid, modpacketid)
      return SSClassMainManager:TransfomCurrent2Origin(modpacketid, "block", pluginid)
    end
  },
  actor = {
    plugintype = "actorid",
    transCurrent2Origin = function(pluginid, modpacketid)
      return SSClassMainManager:TransfomCurrent2Origin(modpacketid, "actor", pluginid)
    end
  },
  item = {
    plugintype = "itemid",
    transCurrent2Origin = function(pluginid, modpacketid)
      return SSClassMainManager:TransfomCurrent2Origin(modpacketid, "item", pluginid)
    end
  },
  craft = {
    plugintype = "craftid",
    transCurrent2Origin = function(pluginid, modpacketid)
      return SSClassMainManager:TransfomCurrent2Origin(modpacketid, "craft", pluginid)
    end
  },
  furnace = {
    plugintype = "furnaceid",
    transCurrent2Origin = function(pluginid, modpacketid)
      return SSClassMainManager:TransfomCurrent2Origin(modpacketid, "furnace", pluginid)
    end
  },
  plot = {
    plugintype = "plotid",
    transCurrent2Origin = function(pluginid, modpacketid)
      return SSClassMainManager:TransfomCurrent2Origin(modpacketid, "plot", pluginid)
    end
  },
  status = {
    plugintype = "buffid",
    transCurrent2Origin = function(pluginid, modpacketid)
      local ok, pluginid_origin = TransfomStatusCurrent2Origin(modpacketid, pluginid)
      return pluginid_origin
    end
  }
}

function SSTFillPluginData(param, param_def, modpacketid)
  for _, info in pairs(plugintype_fill) do
    local plugintype = info.plugintype
    local pluginid = param_def[plugintype]
    if pluginid then
      param[plugintype] = info.transCurrent2Origin(pluginid, modpacketid)
    end
  end
end

function copy_table(ori_tab)
  if type(ori_tab) ~= "table" then
    return nil
  end
  local new_tab = {}
  for i, v in pairs(ori_tab) do
    local vtyp = type(v)
    if vtyp == "table" then
      new_tab[i] = copy_table(v)
    elseif vtyp == "thread" then
      new_tab[i] = v
    elseif vtyp == "userdata" then
      new_tab[i] = v
    else
      new_tab[i] = v
    end
  end
  return new_tab
end

function SSTPrintInit(fenv)
  local newgt = fenv
  if not newgt then
    return
  end
  if _G.GameVM.UI and _G.GameVM.UI.Print2Wnd and _G.GameVM.UI.InitPrintData then
    newgt.print_console = _G.print
    
    function newgt.print(...)
      _G.GameVM.UI:Print2Wnd(...)
    end
    
    function newgt.printtag(tag, ...)
      _G.GameVM.UI:Print2WndWithTag(tag, ...)
    end
    
    function newgt.error(...)
      local tag = "error"
      _G.GameVM.UI:Print2WndWithTag(tag, ...)
    end
    
    function newgt.warn(...)
      local tag = "warning"
      _G.GameVM.UI:Print2WndWithTag(tag, ...)
    end
    
    _G.GameVM.UI:InitPrintData()
  end
end

function LoadLuaScript(luascript, scriptname)
  if not luascript or string.len(luascript) == 0 then
    return nil
  end
  scriptname = scriptname or "(noname)"
  local fcallback
  repeat
    do break end -- pseudo-goto
    if IsDebugOn() then
      local filepath = LoadLuaScriptDebug(luascript, scriptname)
      if filepath then
        local f, errorlog = loadfile(filepath)
        if f then
          fcallback = f
        else
          SSScriptErrorPrint(errorlog, scriptname, "COMPILE ERROR!")
        end
      else
        SSScriptErrorPrint(nil, scriptname, "COMPILE ERROR!")
      end
    end
  until true
  if not fcallback then
    local f, errorlog = loadstring(luascript)
    if f then
      fcallback = f
    else
      SSScriptErrorPrint(errorlog, scriptname, "COMPILE ERROR!")
    end
  end
  return function(...)
    if fcallback then
      return DoLuaScriptFunction(fcallback, scriptname, ...)
    end
  end
end

function LoadLuaScriptDebug(luascript, scriptname)
  scriptname = string.gsub(scriptname, "[\\/:*?\"<>|]", "_") or ""
  if string.len(scriptname) > 100 then
    scriptname = string.sub(scriptname, 1, 100)
  end
  return scriptsupport.load_debug_file(luascript, scriptname)
end

function DoLuaScript(luascript, scriptname, mod, modpacketid)
  local fcallback = LoadLuaScript(luascript, scriptname)
  if fcallback then
    return fcallback(mod, modpacketid)
  end
end

function DoLuaScriptFunction(f, scriptname, mod, modpacketid)
  local script_Fenv
  if mod and mod.coustomuiid then
    script_Fenv = _G._UScriptFenv_
  else
    script_Fenv = _G._GScriptFenv_
  end
  if not script_Fenv then
    print("SS ERROR! script_Fenv is nil! ", mod)
    return nil
  end
  local genv = _G
  local newgt = {
    __FILE__ = scriptname,
    __ssmod__ = mod,
    __modpacketid__ = modpacketid
  }
  local newgt_api = copy_table(newgt)
  newgt._G = script_Fenv
  newgt_api._G = genv
  newgt_api.print = script_Fenv.print_console
  
  local function getApiMgr(mgrins, gt, validkeys, force)
    mgrins = mgrins or {}
    local mgrgt = {}
    setmetatable(mgrgt, {
      __index = function(tF, keyF)
        local methodins = mgrins[keyF]
        if not validkeys or validkeys[keyF] then
          if type(methodins) == "function" then
            setfenv(methodins, gt)
          end
          return methodins
        end
        if force then
          return
        end
        return methodins
      end,
      __newindex = function(tF, keyF, valF)
        if type(valF) ~= "function" and type(mgrins[keyF]) ~= "function" then
          mgrins[keyF] = valF
          return
        end
      end,
      __metatable = "read only"
    })
    return mgrgt
  end
  
  local triggerins = _G.GameVM.Trigger or {}
  local classins = _G.class or {}
  local apiTriggerList = triggerins:getApiList()
  local env = {
    __index = function(t, key)
      if key == "Trigger" then
        local triggergt = {}
        setmetatable(triggergt, {
          __index = function(tT, keyT)
            local tgt = triggerins[keyT]
            if type(tgt) == "function" then
              setfenv(tgt, newgt_api)
            elseif apiTriggerList[keyT] then
              return getApiMgr(tgt, newgt_api)
            end
            return tgt
          end,
          __newindex = function(tT, keyT, valT)
            if type(valT) ~= "function" and apiTriggerList[keyT] == nil and keyT ~= "getApiList" then
              triggerins[keyT] = valT
            end
          end,
          __metatable = "read only"
        })
        return triggergt
      elseif key == "class" then
        local classgt = {}
        setmetatable(classgt, {
          __index = function(tC, keyC)
            if not VarClassName[keyC] then
              return
            end
            local mgrins = classins[keyC]
            local pkeys = {
              "Data",
              "PrivateData",
              "NO"
            }
            for i = 1, #pkeys do
              local data = mgrins.template[pkeys[i]]
              if data and data.set and data.get then
                setfenv(data.set, newgt)
                setfenv(data.get, newgt)
              end
            end
            local mgrgt = {}
            setmetatable(mgrgt, {
              __index = function(tF, keyF)
                local methodins = mgrins[keyF]
                if keyF == "new" then
                  return function(...)
                    local obj = methodins(...) or {}
                    return obj
                  end
                end
              end,
              __newindex = function(tF, keyF, valF)
                return
              end,
              __metatable = "read only"
            })
            return mgrgt
          end,
          __newindex = function(tC, keyC, valC)
          end,
          __metatable = "read only"
        })
        return classgt
      elseif key == "ScriptSupportEvent" then
        return getApiMgr(genv.GameVM[key], newgt_api, {
          registerEvent = true,
          registerEvent_NoError = true,
          regDynamicEventOnce = true,
          dispatchEvent = true
        })
      elseif key == "SSClassMainManager" then
        return getApiMgr(genv[key], newgt_api, {
          TransfomCurrent2Origin = true,
          TransfomOrigin2Current = true,
          CheckOriginPluginidInMap = true
        }, true)
      elseif APIMgrList[key] and APIMgrList[key] ~= "" then
        return getApiMgr(genv.GameVM[key], newgt_api)
      elseif key == "Coustomui" and APIMgrList.Customui ~= "" then
        return getApiMgr(genv.GameVM.Customui, newgt_api)
      elseif key == "threadpool" then
        return getApiMgr(genv.GameVM[key], newgt_api, {
          wait = true,
          work = true,
          notify = true
        })
      elseif key == "GameVM" then
        local mgrgt = {}
        setmetatable(mgrgt, {
          __index = function(tF, keyF)
            return getApiMgr(genv.GameVM[keyF], newgt_api)
          end,
          __newindex = function(tF, keyF, valF)
          end,
          __metatable = "read only"
        })
        return mgrgt
      end
      local rr = script_Fenv[key]
      return rr
    end,
    __newindex = function(t, key, val)
      if APIMgrList[key] and APIMgrList[key] ~= "" then
        return
      end
      script_Fenv[key] = val
    end,
    __metatable = "read only"
  }
  setmetatable(newgt_api, env)
  setmetatable(newgt, env)
  setfenv(f, newgt)
  local ok, ret = pcall(f)
  if not ok then
    SSScriptErrorPrint(ret, scriptname, "RUN ERROR!")
    return nil
  end
  return ret
end

function SSScriptErrorPrint(errorlog, script, title, ignore)
  _G.print("SSLuaScript Failed! errorlog=" .. tostring(errorlog))
  if _G.IsServerBuild and gFunc_ActionLog then
    local msg = "[ERROR]SSLuaScript Failed! script=" .. tostring(script) .. " errorlog=" .. tostring(errorlog)
    gFunc_SLOG(msg)
    gFunc_ActionLog(0, "ss_lua_error", msg)
  end
  script = script and tostring(script) or "<no tip>"
  title = title and tostring(title) or "ERROR"
  local errorPrint
  if _G._GScriptFenv_ and _G._GScriptFenv_.print then
    errorPrint = _G._GScriptFenv_ and _G._GScriptFenv_.print
  elseif _G._UScriptFenv_ and _G._UScriptFenv_.print then
    errorPrint = _G._UScriptFenv_ and _G._UScriptFenv_.print
  else
    errorPrint = _G.print
  end
  local scriptlimit = 33
  if scriptlimit < string.len(script) then
    script = string.sub(script, 1, scriptlimit - 3) .. "..."
  end
  local content = title .. "#cff0000[" .. script .. "]#n"
  
  local function get_error_desc(errorlog)
    if type(errorlog) ~= "string" then
      return
    end
    local begi, endi = string.find(errorlog, "%[string \"(.+)\"%]:")
    if not begi then
      return
    end
    local checki = string.find(errorlog, "luascript")
    if checki == begi + string.len("[string \"") then
      return
    end
    begi, endi = string.find(errorlog, "(%d+):", endi + 1)
    if not begi then
      return
    end
    local numline = tonumber(string.sub(errorlog, begi, endi - 1) or 0) or 0
    local errorContent = string.sub(errorlog, endi + 1) or ""
    numline = "#cff0000" .. tostring(numline) .. "#n"
    errorContent = "#cff0000" .. errorContent .. "#n"
    return ":" .. numline .. ":" .. errorContent
  end
  
  local errordesc = errorlog
  if not ignore then
    errordesc = get_error_desc(errorlog)
  end
  if errordesc then
    content = content .. errordesc
  end
  errorPrint(content)
end

function SSCallApi(modulename, methodname, paramjson)
  if not (modulename and methodname) or not paramjson then
    assert(false)
    return
  end
  local module = _G[modulename]
  local method = module and module[methodname]
  if not method then
    assert(false)
    return
  end
  local params = {}
  if 0 < #paramjson then
    local ok, dataT = pcall(JSON.decode, JSON, paramjson)
    if not ok then
      assert(false)
      return
    else
      params = dataT
    end
  end
  local ret = {
    method(module, unpack(params))
  }
  if not ret[1] then
    return
  end
  local ok, jsonout = pcall(JSON.encode, JSON, ret)
  if not ok then
    return
  end
  return jsonout
end

function TransfomStatusCurrent2Origin(modpacketid, buffid, bufflv)
  bufflv = bufflv or 1
  if not modpacketid or modpacketid == "" then
    return ErrorCode.OK, buffid, bufflv
  end
  buffid = SSClassMainManager:TransfomCurrent2Origin(modpacketid, "status", buffid)
  if not buffid then
    return ErrorCode.FAILED, 0, 0
  end
  return ErrorCode.OK, buffid, bufflv
end

function TransfomPluginOrigin2Current(modpacketid, buffid, bufflv)
  bufflv = bufflv or 1
  if not modpacketid or modpacketid == "" then
    return ErrorCode.OK, buffid, bufflv
  end
  buffid = SSClassMainManager:TransfomOrigin2Current(modpacketid, "status", buffid)
  if not buffid then
    return ErrorCode.FAILED, 0, 0
  end
  return ErrorCode.OK, buffid, bufflv
end

function RegisterScript(scripttype, content, title, reqkey, reqval, modpacketid)
  local _scriptname_ = title
  local _luascriptstr_ = content
  local _mod_ = {}
  if reqkey and reqval then
    _mod_[reqkey] = reqval
  end
  local f = DoLuaScript(_luascriptstr_, _scriptname_, _mod_, modpacketid)
  if f then
    table.insert(_G._funcScriptCodeTick_, {func = f, title = _scriptname_})
  end
end

function InitGameAPI(scripttype, content, title, reqkey, reqval, modpacketid)
  _G.wrapper.stub = _G.wrapper.stub or {}
  local stub = _G.wrapper.stub
  local bunittest = false
  if ClassList.UnitTestManager and ClassList.UnitTestManager:GetInst():GetIsTest() then
    bunittest = true
  end
  local services = _G.GameVMConfig
  for servicename, v in pairs(services) do
    if type(v) == "table" then
      local methods = v.methods
      if methods then
        for methodname, vv in pairs(methods) do
          if bunittest then
            vv.host = 1
          end
          if vv.isOpen == true then
            stub[servicename] = stub[servicename] or {}
            if vv.host and vv.host == 100 then
              stub[servicename][methodname] = function(...)
                local sev = servicename
                local met = methodname
                return GameVmClassSnyc:Singleton():runClientFunc(sev, met, ...)
              end
            elseif vv.host and vv.host == 101 then
              stub[servicename][methodname] = function(...)
                local sev = servicename
                local met = methodname
                return GameVmClassSnyc:Singleton():HostRunBlockFunc(sev, met, ...)
              end
            elseif vv.host and vv.host == 200 then
              stub[servicename][methodname] = function(...)
                local sev = servicename
                local met = methodname
                return GameVmClassSnyc:Singleton():BoardCastMsg(sev, met, ...)
              end
            else
              stub[servicename][methodname] = function(...)
                local sev = servicename
                local met = methodname
                if _G.GameVmSeversList[sev][met] then
                  return _G.GameVmSeversList[sev][met](_G.GameVmSeversList[sev], ...)
                else
                  return ErrorCode.FAILED
                end
              end
            end
          end
        end
      end
    end
  end
  local services = _G.GameVMConfigEx
  if type(services) == "table" then
    for servicename, v in pairs(services) do
      if type(v) == "table" then
        local methods = v.methods
        if methods then
          for methodname, vv in pairs(methods) do
            if vv.isOpen == true then
              stub[servicename] = stub[servicename] or {}
              stub[servicename][methodname] = function(...)
                local sev = _G.GameVmSeversList[servicename]
                if sev and sev[methodname] then
                  return sev[methodname](sev, ...)
                else
                  return ErrorCode.FAILED
                end
              end
            end
          end
        end
      end
    end
  end
end

local m_Hasregister = false
local m_CloudMsgPoos = {}

function RegisterAllEvent()
  if _G.GameVM.ScriptSupportEvent then
    if RegisterInternalEvents then
      RegisterInternalEvents()
    end
    _G.GameVM.ScriptSupportEvent:listenEventList()
  end
  m_Hasregister = true
  for k, v in pairs(m_CloudMsgPoos) do
    if v.itype and v.itype == 0 then
      local msgid = v.content
      v.content = ""
      v.itype = nil
      ScriptSupport_TriggerEvent(msgid, v)
    else
      local values = {
        value = v.customdata
      }
      v.customdata = table2json(values)
      ScriptSupport_TriggerEvent("mapservice.notify", v)
    end
  end
end

function UNRegisterAllEvent()
  if _G.GameVM.ScriptSupportEvent then
    _G.GameVM.ScriptSupportEvent:unregAllEvent()
  end
  m_Hasregister = false
  m_CloudMsgPoos = {}
end

function _G.__game_to_load_system__(owid, debugToggle, loadMode, msec)
  loadMode = loadMode or {}
  if GameVmTriggerInit then
    local ok, ret = pcall(GameVmTriggerInit, owid, debugToggle, loadMode, msec)
    if ok then
      return true
    else
      SSScriptErrorPrint(ret, "", "RUN ERROR!")
    end
  end
  return false
end

function OnCloudMsgTriggerEvent(content)
  print("OnCloudMsgTriggerEvent ", content)
  if not content or type(content) ~= "string" then
    return
  end
  content = json2table(content)
  if m_Hasregister then
    if content.itype and content.itype == 0 then
      local param = {}
      param.customdata = content.content
      ScriptSupport_TriggerEvent(content.msgId, param)
    else
      local param = {}
      param.content = content.msgId
      local values = {
        value = content.content
      }
      param.customdata = table2json(values)
      ScriptSupport_TriggerEvent("mapservice.notify", param)
    end
  else
    local param = {}
    param.content = content.msgId
    param.customdata = content.content
    param.itype = content.itype
    table.insert(m_CloudMsgPoos, param)
  end
end

function reportOnlinePlayer(player, apiid, appkey, now, room_id)
  local owid
  if WorldMgr and WorldMgr.getFromWorldID then
    owid = WorldMgr:getFromWorldID()
  end
  if not owid then
    print("reportOnlinePlayer no owid")
    return
  end
  local env_ = GetIWorldConfig():getGameData("game_env") or 1
  local base_url = ""
  if env_ == 1 then
    base_url = "124.70.174.136:8080/api/v1/action/exp_map?"
  else
    base_url = "https://credit-api.mini1.cn/api/v1/action/exp_map?"
  end
  local params = {}
  print("reportOnlinePlayer 001")
  table.insert(params, "aid=" .. owid)
  table.insert(params, "appid=" .. apiid)
  table.insert(params, "channel=0")
  table.insert(params, "country=" .. (type(gFunc_getCountry) == "function" and gFunc_getCountry() or "-"))
  table.insert(params, "enter_ts=" .. player:getEnterTs())
  table.insert(params, "language=" .. player:getLang())
  if room_id then
    table.insert(params, "room_id=" .. room_id)
  else
    table.insert(params, "room_id=" .. player:getUin())
  end
  table.insert(params, "ts=" .. now)
  table.insert(params, "uin=" .. player:getUin())
  local t = table.concat(params, "&")
  local t2 = t .. "&" .. appkey
  local t3 = gFunc_getmd5(t2)
  local url_ = base_url .. t .. "&sign=" .. t3
  ns_http.func.rpc_string_raw(url_)
end

function Dev_HotFixByFile()
  local content = ""
  local root = scriptsupport.getStdioRoot and scriptsupport.getStdioRoot() or ""
  local filepath = "data/http/ma/dev_hotfix.lua"
  local file = io.open(root .. filepath, "r")
  if file then
    content = file:read("*a")
    file:close()
  end
  local data = json2table(content)
  if data and type(data) == "table" then
    for k, v in pairs(data) do
      local ok, fun = pcall(loadstring, v)
      if type(fun) == "function" then
        ok = pcall(fun)
        print(ok)
      else
        print(v)
      end
    end
  end
end
