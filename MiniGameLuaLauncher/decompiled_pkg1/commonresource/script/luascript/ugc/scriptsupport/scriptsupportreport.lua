if not SSClassTriggerContent then
  assert(false)
end
_G.ScriptSupportReport = {}
ScriptSupportReport.triggerContent = nil

function ScriptSupportReport:Init()
  if self.triggerContent then
    self:Clean()
  end
  self.triggerContent = SSClassTriggerContent:Instance(function(key, content)
    ScriptSupportReport:ReportString(key, content)
  end)
end

function ScriptSupportReport:Clean()
  if self.triggerContent then
    self.triggerContent:Clean()
    self.triggerContent = nil
  end
end

function ScriptSupportReport:SetScriptData(triggerid, info)
  if self.triggerContent then
    if info.type == ScriptSupportCtrl.scriptType.trigger then
      return self.triggerContent:SetTriggerInfo(triggerid, info)
    elseif info.type == ScriptSupportCtrl.scriptType.scriptedit then
      return self.triggerContent:SetScriptInfo(triggerid, info)
    end
  end
  return false
end

function ScriptSupportReport:DelScriptData(triggerid)
  if self.triggerContent then
    return self.triggerContent:DelTriggerInfo(triggerid)
  end
  return false
end

function ScriptSupportReport:ReportString(key, content)
  print("SS report string: key=" .. tostring(key) .. ", content=" .. tostring(content))
  if scriptsupport and scriptsupport.ss_report_string then
    scriptsupport.ss_report_string(key, content)
  end
end

function ScriptSupportReport:SyncLibvarSetString(libvarid, content)
  local keyreal = "LIBVAR:" .. tostring(libvarid)
  self:ReportString(keyreal, content)
end

function ScriptSupportReport:SyncLibvarDelString(libvarid)
  self:SyncLibvarSetString(libvarid, nil)
end

function ScriptSupportReport:FindAllTriggerContents(owid, f_callback)
  local triggerContent = SSClassTriggerContent:Instance(f_callback)
  if triggerContent then
    local dir = "data/w" .. tostring(owid) .. "/ss/trigger"
    local childList = scriptsupport.ss_find_all_dirs(dir) or {}
    print("SS Report! find triggers, dir=" .. tostring(dir) .. ", childList=" .. table.tostring(childList))
    for _, ssname in ipairs(childList) do
      local sstype = ScriptSupportSetting:nameToType(ssname)
      local scripttype = sstype and sstype.scripttype
      if scripttype == ScriptSupportCtrl.scriptType.trigger then
        local cfgpath = dir .. "/" .. ssname .. "/config.lua"
        local groups = ScriptSupportSetting:loadConfigFile(cfgpath) or {}
        for gidx, group in ipairs(groups) do
          for didx, info in ipairs(group) do
            triggerContent:SetTriggerInfo(info.triggerid, info)
          end
        end
      end
    end
    triggerContent:Release()
  end
  if not self:FindLibvarContentsVer(owid, f_callback) then
    print("SS Report! failed! can not found config! owid=" .. tostring(owid))
  end
end

function ScriptSupportReport:FindLibvarContentsVer(owid, f_callback)
  if type(f_callback) ~= "function" then
    return true
  end
  local varpool = SSVarClassPool and SSVarClassPool:Instance()
  if not varpool or not varpool:Load(owid) then
    return false
  end
  local libvar = SSLibClassVar and SSLibClassVar:Instance(varpool)
  if not libvar or not libvar:Load(owid) then
    return false
  end
  for scope, cfgdata in pairs(libvar.categorys) do
    local group = cfgdata[SSClassVar.VARTYPE.STRING]
    if group then
      for _, libvarid in ipairs(group) do
        local libvar = libvar.datas[libvarid]
        local content = libvar and libvar.def
        if content and string.len(content) > 1 then
          local keyreal = "LIBVAR:" .. tostring(libvarid)
          f_callback(keyreal, content)
        end
      end
    end
  end
  return true
end

function ReportTriggerContent(owid)
  ScriptSupportReport:FindAllTriggerContents(owid, fcallback)
end
