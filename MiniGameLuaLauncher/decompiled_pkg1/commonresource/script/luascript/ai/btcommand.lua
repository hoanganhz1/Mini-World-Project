if not BTClass then
  assert(false)
  return
end
if not loadwwwcache then
  assert(false)
  return
end
local BTCommandClass = BTClass:Class("BTCommand")

function BTCommandClass:LoadConfig(dir, filename)
  local path = dir .. "." .. filename
  local cfg = loadwwwcache(path)
  if not cfg then
    return nil
  end
  return cfg
end

function BTCommandClass:LoadAIEditConfig(filename)
  if not self.filecache then
    self.filecache = {}
  end
  if self:IsAbleUseConfig() and self.filecache[filename] then
    return self.filecache[filename][2]
  end
  local text = GetInst("AIFileManager"):LoadReadFile(filename)
  if not text then
    MiniLog("LoadAIEditConfig load nil ", filename)
    return nil
  end
  if LuaInterface and LuaInterface:isdebug() then
    MiniLog("LoadAIEditConfig filename ", filename)
    MiniLog("LoadAIEditConfig text ", text)
  end
  local ok, func = pcall(loadstring, text, filename)
  local fenv = GetAiCfgFenv()
  if ok and func and fenv then
    setfenv(func, fenv)
    self.filecache[filename] = {
      ok,
      func()
    }
    return self.filecache[filename][2]
  else
    if LuaInterface and LuaInterface:isdebug() then
      local wrfilename = filename:gsub(".lua", "")
      wrfilename = wrfilename .. "1.lua"
      gFunc_deleteFileByFullPath(wrfilename)
      gFunc_writeTxtFileByFullPath(wrfilename, text)
      LuaInterface:loadpackage(wrfilename)
      gFunc_deleteFileByFullPath(wrfilename)
    end
    MiniLog("LoadAIEditConfig loadstring err ", filename)
  end
  return nil
end

function BTCommandClass:IsAbleUseConfig()
  if WorldMgr and WorldMgr:IsRentServerHost() then
    return true
  elseif AccountManager:getMultiPlayer() == 0 then
    local wdesc = AccountManager:getCurWorldDesc()
    if wdesc and wdesc.realowneruin == wdesc.owneruin then
      return false
    end
  end
  return true
end
