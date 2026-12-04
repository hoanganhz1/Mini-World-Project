local ScriptEnvMgr = UGCClass("ScriptEnvMgr")
local instance

function ScriptEnvMgr:GetInst()
  if not instance then
    instance = UGCClassList.ScriptEnvMgr.instance()
  end
  return instance
end

function ScriptEnvMgr:OnInit()
  if Services then
    for key, value in pairs(Services) do
      if value.OnInit then
        value.OnInit()
      end
    end
  end
  self:InitScriptFenv()
end

function ScriptEnvMgr:ToRunMode()
  self.triggerApi = self:BuildTriggerApi()
end

function ScriptEnvMgr:OnClear()
  self.triggerApi = self:BuildTriggerApi()
  self.scriptFenvGTab = {}
end

function ScriptEnvMgr:OnDestroy()
  self.scriptEnv = nil
  self.scriptFenvGTab = nil
  self.scriptEnum = nil
  self.triggerApi = nil
  if Services then
    for key, value in pairs(Services) do
      if value.OnDestroy then
        value.OnDestroy()
      end
    end
  end
  instance = nil
end

function ScriptEnvMgr:InitScriptFenv()
  local scriptEnv = {}
  local genv = _G
  local _ScriptFenv_base_ = {
    io = {},
    loadfile = function()
    end,
    dofile = function()
    end,
    package = {},
    require = function()
    end,
    os = {
      time = os.time,
      date = os.date
    },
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
    end,
    print = function(...)
      MiniLog(...)
    end,
    GetS = GetS
  }
  self:AddEnumToFenv(_ScriptFenv_base_)
  local _ScriptFenv_G_ = _G.GameVMConfig._ScriptFenv_G_
  local gfunc = {}
  for k, v in pairs(_ScriptFenv_G_) do
    if type(genv[k]) == "function" then
      gfunc[k] = genv[k]
    end
  end
  self.triggerApi = self:BuildTriggerApi()
  self.scriptFenvGTab = {}
  self.scriptEnum = {}
  local gtable = {}
  setmetatable(scriptEnv, {
    __index = function(t, key)
      local data = _ScriptFenv_base_[key]
      if data ~= nil then
        return data
      end
      if self.triggerApi[key] then
        return self.triggerApi[key]
      end
      if self.scriptEnum[key] then
        return self.scriptEnum[key]
      end
      local gdata = self.scriptFenvGTab[key]
      if gdata ~= nil then
        return gdata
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
      self.scriptFenvGTab[key] = val
    end,
    __metatable = "read only"
  })
  self.scriptEnv = scriptEnv
end

function ScriptEnvMgr:BuildTriggerApi()
  local triggerApi = {}
  if not _Active_ or not GameVM then
    return triggerApi
  end
  triggerApi.threadpool = self:CrateObjMeta(GameVM.threadpool)
  if APIMgrList then
    for key, value in pairs(APIMgrList) do
      triggerApi[key] = self:CrateObjMeta(GameVM[key])
    end
  end
  triggerApi.SSClassMainManager = self:CrateObjMeta(SSClassMainManager)
  return triggerApi
end

function ScriptEnvMgr:CrateObjMeta(obj)
  if obj then
    local mgrgt = {}
    setmetatable(mgrgt, {
      __index = function(tF, keyF)
        return obj[keyF]
      end,
      __newindex = function(tF, keyF, valF)
        if type(valF) ~= "function" and type(obj[keyF]) ~= "function" then
          obj[keyF] = valF
        end
      end,
      __metatable = "read only"
    })
    return mgrgt
  end
end

function ScriptEnvMgr:AddEnumToFenv(fenv)
  fenv.Mini = CreateParamsDef()
  if ToDevEnum then
    for key, value in pairs(ToDevEnum) do
      fenv[key] = UgcDeepCopy(value)
    end
  end
end

function ScriptEnvMgr:LoadComponent(fileName, path)
  if not (self.scriptEnv and fileName) or not path then
    return
  end
  local luascript = gFunc_readTxtFile(path)
  local f, errorlog = loadstring(luascript)
  if not f then
    SSScriptErrorPrint(errorlog, fileName, "Script Load error!", true)
    return
  end
  setfenv(f, self.scriptEnv)
  local ok, tb = pcall(f)
  if not ok then
    return
  end
  if not tb or type(tb) ~= "table" then
    SSScriptErrorPrint("return value is not table", fileName, "Script Load error!", true)
    return
  end
  return tb
end

function ScriptEnvMgr:AddEnum(name, enum)
  if self.scriptEnum then
    self.scriptEnum[name] = enum
  end
end

function ScriptEnvMgr:RemoveEnum(name)
  if self.scriptEnum then
    self.scriptEnum[name] = nil
  end
end
