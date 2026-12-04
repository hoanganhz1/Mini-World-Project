local VisualCfgMgr = Class("VisualCfgMgr")
local instance

function VisualCfgMgr:GetInst()
  if instance == nil then
    instance = ClassList.VisualCfgMgr.instance()
    instance:AfterInit()
  end
  return instance
end

function VisualCfgMgr:Init()
end

function VisualCfgMgr:AfterInit()
  self.md5s = {}
  self.cfgs = {}
  self.autoDownKeys = {}
  self:InitAutoDownKeys()
end

function VisualCfgMgr:InitAutoDownKeys()
  self.autoDownKeys = {
    "mapTags",
    "ComPolicyTestABkeys",
    "toolConfig"
  }
end

function VisualCfgMgr:SetCfg(key, value)
  if key and value then
    self.cfgs[key] = value
    local localCfgs = GetInst("LocalDataManager"):CreateData("developer", "visualCfgs"):GetDataChunk()
    local env = get_game_env()
    localCfgs[key .. env] = value
  end
end

function VisualCfgMgr:ReqCfgMd5List()
  local function rspCfgMD5List(ret)
    if ret then
      self.md5s = ret
      
      self:StartAutoReqCfg()
      print("\230\139\137\229\143\150\229\143\175\232\167\134\229\140\150\233\133\141\231\189\174MD5\230\136\144\229\138\159")
    else
      print("\230\139\137\229\143\150\229\143\175\232\167\134\229\140\150\233\133\141\231\189\174MD5\229\164\177\232\180\165")
    end
  end
  
  local url, fileName = getLuaConfigFileInfo("configIndex")
  ns_http.func.downloadLuaConfig(url, fileName, ns_data.cf_md5s.configIndex, rspCfgMD5List, "cdn")
end

function VisualCfgMgr:StartAutoReqCfg()
  local autoDownKeys = copy_table(self.autoDownKeys)
  local myself = self
  
  local function callback()
  end
  
  self.autoReqCfg_seq = gen_gid()
  local seq = self.autoReqCfg_seq
  
  function callback()
    if seq ~= self.autoReqCfg_seq then
      return
    end
    if not autoDownKeys or #autoDownKeys == 0 then
      return
    end
    local reqKey = autoDownKeys[1]
    if not reqKey then
      return
    end
    table.remove(autoDownKeys, 1)
    myself:ReqCfg(reqKey, callback)
  end
  
  callback()
end

function VisualCfgMgr:ReqCfg(key, callback)
  local function rspCfg(ret)
    if ret then
      print("\230\139\137\229\143\150\229\143\175\232\167\134\229\140\150\233\133\141\231\189\174\230\149\176\230\141\174\230\136\144\229\138\159")
      
      self:SetCfg(key, ret)
      if callback then
        callback(ErrorCode.OK, ret)
      end
    else
      print("\230\139\137\229\143\150\229\143\175\232\167\134\229\140\150\233\133\141\231\189\174\230\149\176\230\141\174\229\164\177\232\180\165")
      if callback then
        callback(-1)
      end
    end
  end
  
  if key == "toolConfig" and isAbroadEvn() then
    local data = self:GettoolConfig()
    rspCfg(data)
    return
  end
  key = self:TransKey(key)
  if key and self.md5s[key] then
    local url, fileName = getLuaConfigFileInfo(self.md5s[key])
    if url and fileName then
      local beginIndex = string.find(fileName, "_", 1)
      if beginIndex then
        fileName = string.sub(fileName, 1, beginIndex - 1)
      end
      ns_http.func.downloadLuaConfig(url, fileName, self.md5s[key], rspCfg, "cdn")
    else
      print("\232\142\183\229\143\150\229\143\175\232\167\134\229\140\150\233\133\141\231\189\174\230\149\176\230\141\174\229\175\185\229\186\148\231\154\132url\229\164\177\232\180\165")
      if callback then
        callback(-2)
      end
    end
  else
    print("\232\142\183\229\143\150\229\143\175\232\167\134\229\140\150\233\133\141\231\189\174\230\149\176\230\141\174\229\175\185\229\186\148\231\154\132md5\229\128\188\229\164\177\232\180\165")
    if callback then
      callback(-3)
    end
  end
end

function VisualCfgMgr:GetCfg(key, lastCfgEnabled)
  key = self:TransKey(key)
  if key then
    if not self.cfgs[key] then
      if lastCfgEnabled then
        local localCfgs = GetInst("LocalDataManager"):CreateData("developer", "visualCfgs"):GetDataChunk()
        local env = get_game_env()
        if localCfgs and localCfgs[key .. env] then
          self.cfgs[key] = localCfgs[key .. env]
          return self.cfgs[key]
        else
          return nil
        end
      else
        return nil
      end
    else
      return self.cfgs[key]
    end
  else
    return nil
  end
end

function VisualCfgMgr:SwitchCheck(switchData)
  if switchData and switchData.list then
    local tempSwitchData = {}
    for k, v in pairs(switchData.list) do
      if v.key and v.value then
        tempSwitchData[v.key] = v.value
      end
    end
    local len = 0
    for key, value in pairs(tempSwitchData) do
      len = len + 1
    end
    if len == 1 and tempSwitchData.allOpen and tonumber(tempSwitchData.allOpen) == 0 then
      return false
    end
    if tempSwitchData.allOpen and tonumber(tempSwitchData.allOpen) == 1 then
      return true
    else
      return check_apiid_ver_conditions(tempSwitchData)
    end
  end
  return false
end

function VisualCfgMgr:HasCfgMD5(key)
  if key and self.md5s[key] then
    local url, fileName = getLuaConfigFileInfo(self.md5s[key])
    if url and fileName then
      return true
    end
  end
  return false
end

function VisualCfgMgr:TransKey(key)
  local env = tonumber(get_game_env())
  if 10 <= env then
    local testKey = key .. "_default" .. "_default" .. "_" .. get_game_lang()
    if not self.md5s[testKey] then
      key = key .. "_default" .. "_default" .. "_1"
    else
      key = testKey
    end
  end
  return key
end

function VisualCfgMgr:GettoolConfig()
  local langName = gFunc_getLanguage()
  local rootcfg = "ui.mobile.common.teachconfig.toolConfig"
  if langName and gFunc_isFileExist("ui/mobile/common/teachconfig/toolConfig_" .. langName .. ".lua") then
    rootcfg = "ui.mobile.common.teachconfig.toolConfig_" .. langName
  end
  local cfg = require(rootcfg)
  if cfg then
    return cfg
  end
end
