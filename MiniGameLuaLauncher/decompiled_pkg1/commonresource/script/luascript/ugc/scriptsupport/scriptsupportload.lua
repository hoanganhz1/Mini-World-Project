_G.ScriptSupportLoad = {
  constructor = function(self)
    self.m_transconfig = {}
    self.m_varlibcfg = {}
    self.m_transText = true
  end,
  loadSSSystem = function(self, owid)
    self:LoadTranslateConfig()
    local dirpath = ScriptSupportSetting:getScriptDirPath(owid)
    if string.find(dirpath, "homegarden_map") then
      return
    end
    local findlist = dirpath and ScriptSupportCtrl:findFromDir(dirpath)
    if not findlist then
      return
    end
    ScriptSupportCtrl:loadToolInfoUin(owid)
    if RegisterPrimaryEvent then
      RegisterPrimaryEvent()
    end
    for _, findinfo in ipairs(findlist) do
      if findinfo.isdir then
        local dirname = findinfo.name
        local fullpath = dirpath .. dirname
        self:loadTriggerDir(dirname, fullpath)
        print("SS Load! script dir fullpath=" .. fullpath)
      end
    end
    SSMainManager:LoadALLMapUIPacket_Script(owid)
    local VCScriptLoad = _G.VCScriptLoad
    VCScriptLoad:LoadVCScript(owid)
  end,
  loadSSSystem_ModPacket = function(self, owid, dirpath, sstype, sstype_origin)
    if not sstype then
      return
    end
    ScriptSupportCtrl:loadToolInfoUin(owid)
    for _, scripttype in pairs(ScriptSupportCtrl.scriptType) do
      sstype.scripttype = scripttype
      sstype_origin.scripttype = scripttype
      local dirname = ScriptSupportSetting:typeToName(sstype_origin)
      local fullpath = dirpath .. dirname
      self:loadTriggerDir(dirname, fullpath, sstype)
      print("SS Load modpacket! script dir fullpath=" .. fullpath)
    end
  end,
  loadSSSystem_UIPacket = function(self, owid, sstype)
    if not sstype then
      return
    end
    local coustomuiid = sstype.require and sstype.require.coustomuiid
    local dirpath = ScriptSupportSetting:getScriptDirPath(owid, nil, coustomuiid)
    for _, scripttype in pairs(ScriptSupportCtrl.scriptType) do
      sstype.scripttype = scripttype
      local dirname = ScriptSupportSetting:typeToName(sstype)
      local fullpath = dirpath .. dirname
      self:loadTriggerDir(coustomuiid, fullpath, sstype)
    end
  end,
  releaseSSSystem = function(self)
  end,
  loadTriggerDir = function(self, dirname, dirpath, sstype)
    sstype = sstype or ScriptSupportSetting:nameToType(dirname)
    if not sstype or not next(sstype) then
      print("SS ERROR! load scriptsupport data failed! dirname=" .. tostring(dirname))
      return
    end
    self:loadTriggerData(sstype, dirpath)
  end,
  loadTriggerData = function(self, sstype, dirpath)
    local cfgpath = dirpath .. "/config.lua"
    MiniLog("<loadTriggerData> cfgpath=", cfgpath)
    local groups = ScriptSupportSetting:loadConfigFile(cfgpath, false, sstype)
    if not groups or not next(groups) then
      return
    end
    if ScriptSupportDebug:getDebugOnOff() then
      local scripttype = sstype and sstype.scripttype
      if scripttype == ScriptSupportCtrl.scriptType.trigger then
        ScriptSupportDebug:setTriggerConfig(sstype, groups)
      end
    end
    local dirname = ScriptSupportSetting:typeToName(sstype)
    for gidx, group in ipairs(groups) do
      for didx, info in ipairs(group) do
        local transinfo
        if self.m_transconfig[dirname] and self.m_transconfig[dirname][gidx] then
          transinfo = self.m_transconfig[dirname][gidx][didx]
        else
          print("error no find m_transconfig ", dirname, gidx, self.m_transconfig[dirname])
        end
        self:loadScriptInfo(sstype, dirpath, info, transinfo)
      end
    end
  end,
  loadScriptInfo = function(self, sstype, dirpath, info, transinfo)
    local toggle = info.toggle
    local scripttype = info.type
    if toggle == false and (scripttype == ScriptSupportCtrl.scriptType.scriptedit or scripttype == ScriptSupportCtrl.scriptType.pyscript) then
      return
    end
    local content
    if DevTranslation and DevTranslation.isDoTranslate and DevTranslation:isDoTranslate() and scripttype == ScriptSupportCtrl.scriptType.trigger then
      content = ScriptSupportSetting:translateTriggerAndCreateContentByInfo(sstype, dirpath, info)
    elseif scripttype == ScriptSupportCtrl.scriptType.trigger and self.m_transText and transinfo then
      content = ScriptSupportSetting:translateTriggerAndCreateContentByInfoEx(sstype, dirpath, info, transinfo)
    else
      content = ScriptSupportSetting:loadScriptContentByInfo(sstype, dirpath, info)
    end
    if not content or string.len(content) == 0 then
      return
    end
    if not info.CheckEscape and info.type == 1 then
      content = ScriptSupportCtrl:CheckSpcStr(content)
    end
    if ScriptSupportDebug:getDebugOnOff() then
      ScriptSupportDebug:setTriggerInfo(info)
    end
    local title = info.title or ""
    local reqkey, reqval
    if ScriptSupportCtrl:checkLocalMainType(sstype.name) or sstype.name == "coustomui" then
      local require = sstype.require or {}
      reqkey, reqval = next(require)
    end
    scriptsupport.push_ss_pushscript(scripttype, content, title, reqkey, reqval, sstype.modpacketid)
  end,
  LoadTranslateConfig = function(self)
    local file = TranslateMgr:getMD5FileName()
    MiniLog("win LoadTranslateConfig file:", file)
    if not file or file == "" then
      return
    end
    local justUserKeyFlg = TranslateMgr:IsJustUsekey()
    local path = LuaInterface:getStdioRoot() .. "data/http/translate/" .. file
    local file = io.open(path, "r")
    local content = ""
    if file then
      content = file:read("*a")
      file:close()
    else
      MiniLog("win LoadTranslateConfig fail  ", path)
      return
    end
    local jstab = json2table(content)
    self.m_transconfig = {}
    local varlibs = {}
    local transparam
    
    function transparam(i, params, tab, value)
      tab.param = tab.param or {}
      local ix = tonumber(params[i])
      if i == #params then
        tab.param[ix] = value
      else
        i = i + 1
        tab.param[ix] = tab.param[ix] or {}
        tab.param[ix] = transparam(i, params, tab.param[ix], value)
      end
      return tab
    end
    
    MiniLog("LoadTranslateConfig", path)
    for k, v in pairs(jstab) do
      local str = string.sub(k, 1, 3)
      if str == "14_" then
        if string.sub(k, 1, 4) == "14_v" then
          local vid = string.sub(k, 4)
          local orivalue = "$@" .. vid .. "%<ogrstr>$%@" .. DefMgr:filterString(v) .. "$@"
          self.m_transconfig[vid] = orivalue
        elseif string.find(k, "varlib") then
          local tmps = utils.split(k, "_")
          local varlib
          if not varlibs[tmps[2]] then
            varlibs[tmps[2]] = SSMgrResource and SSMgrResource:GetVarLibIns(tmps[2] ~= "global" and tmps[2] or "")
          end
          varlib = varlibs[tmps[2]]
          local varid = tonumber(tmps[4])
          if varlib and varlib.datas and varlib.datas[varid] then
            local orivalue = "$@" .. string.sub(k, 4) .. "%<ogrstr>$%@" .. DefMgr:filterString(v) .. "$@"
            if varlib.datas[varid].vartype == 4 and varlib.datas[varid].def then
              varlib.datas[varid].transdef = orivalue
            elseif varlib.datas[varid].vartype == 18 then
              local gix = tonumber(tmps[5])
              if gix and varlib.datas[varid].def[gix] then
                local ix1, ix2 = string.find(orivalue, "<ogrstr>")
                if ix1 and ix2 then
                  orivalue = string.sub(orivalue, 1, ix1 - 1) .. varlib.datas[varid].def[gix] .. string.sub(orivalue, ix2 + 1)
                else
                  orivalue = string.gsub(orivalue, "<ogrstr>", varlib.datas[varid].def[gix], 1)
                end
                varlib.datas[varid].transdef = varlib.datas[varid].transdef or {}
                varlib.datas[varid].transdef[gix] = orivalue
              end
            end
          end
        else
          k = string.sub(k, 3)
          local tab = utils.split(k, "_")
          local ix = 1
          local isError = false
          local sstype = tab[ix]
          if sstype == "game" and tab[2] and tab[3] then
            sstype = sstype .. "_" .. tab[2] .. "_" .. tab[3]
            ix = 3
          elseif tab[2] and tab[3] and tab[4] and tab[5] then
            sstype = sstype .. "_" .. tab[2] .. "_" .. tab[3] .. "_" .. tab[4] .. "_" .. tab[5]
            ix = 5
          else
            isError = true
          end
          ix = ix + 1
          if not isError then
            local STriggers = self.m_transconfig[sstype] or {}
            local str = tab[ix]
            local str2 = tab[ix + 1]
            if str2 == "title" then
              ix = ix + 2
              local groupid = tonumber(tab[ix])
              if groupid then
                STriggers[groupid] = STriggers[groupid] or {}
                ix = ix + 1
                local triggerid = tonumber(tab[ix])
                STriggers[groupid][triggerid] = STriggers[groupid][triggerid] or {}
                STriggers[groupid][triggerid].title = v
                self.m_transconfig[sstype] = STriggers
              end
            else
              ix = ix + 1
              local groupid = tonumber(tab[ix])
              if groupid then
                STriggers[groupid] = STriggers[groupid] or {}
                ix = ix + 1
                local triggerid = tonumber(tab[ix])
                STriggers[groupid][triggerid] = STriggers[groupid][triggerid] or {}
                ix = ix + 1
                local ss = tab[ix]
                if tonumber(ss) == nil then
                  STriggers[groupid][triggerid][ss] = STriggers[groupid][triggerid][ss] or {}
                else
                  print("ERROR Trans fail ", content)
                end
                ix = ix + 1
                local pos = tonumber(tab[ix])
                ix = ix + 1
                STriggers[groupid][triggerid][ss][pos] = STriggers[groupid][triggerid][ss][pos] or {}
                local orivalue = ""
                if justUserKeyFlg then
                  orivalue = "$@" .. string.sub(k, 2) .. "%###222@@@111#333###$%@###222@@@111#333###$@"
                else
                  orivalue = "$@" .. string.sub(k, 2) .. "%###222@@@111#333###$%@" .. DefMgr:filterString(v) .. "$@"
                end
                STriggers[groupid][triggerid][ss][pos] = transparam(ix, tab, STriggers[groupid][triggerid][ss][pos], orivalue)
                self.m_transconfig[sstype] = STriggers
              end
            end
          end
        end
      end
    end
  end,
  GetTranslateString = function(self, vid, orgStr)
    if self.m_transconfig[vid] then
      local txt = self.m_transconfig[vid] or ""
      local ix1, ix2 = string.find(txt, "<ogrstr>")
      if ix1 and ix2 then
        txt = string.sub(txt, 1, ix1 - 1) .. orgStr .. string.sub(txt, ix2 + 1)
      else
        txt = string.gsub(txt, "<ogrstr>", orgStr, 1)
      end
      return txt
    end
  end
}
ScriptSupportLoad:constructor()

function ScriptSupportInit(owid)
  if ScriptSupportDebug:getDebugOnOff() then
    ScriptSupportDebug:clearTriggerConfig()
    ScriptSupportDebug:clearTriggerInfo()
  end
  if zmqMgr_ and zmqMgr_.IsDevelopRoom and zmqMgr_:IsDevelopRoom() then
    ScriptSupportDebug:setDebugOnOff(true)
  end
  local isAdventureMode = WorldMgr and WorldMgr:isAdventureMode() or false
  if not isAdventureMode then
    ScriptSupportLoad:loadSSSystem(owid)
  elseif GetClientInfo():isPC() and GetClientInfo():getApiId() == 999 then
    ScriptSupportDebug:setDebugOnOff(true)
  end
  if ScriptSupportDebug:getDebugOnOff() then
    ScriptSupportDebug:startLog()
  end
end

function ScriptSupportRelease()
  ScriptSupportDebug:endLog()
  ScriptSupportLoad:releaseSSSystem()
end

function ScriptSupportWorldEnter(owid)
  if ScriptSupportReport then
    ScriptSupportReport:Init()
  end
  ScriptSupportConfig:load(owid)
end

function ScriptSupportWorldQuit()
  ScriptSupportConfig:save()
  if ScriptSupportReport then
    ScriptSupportReport:Clean()
  end
end

local _LogIgnoreList_ = {
  varlib = {updateVarData = true},
  actor = {getPosition = true, getObjType = true},
  varlib2 = {getLibVar = true}
}

function SSDebug_CheckLogIgnore(service, method)
  local ignoreMothed = service and _LogIgnoreList_[service]
  if ignoreMothed and method and ignoreMothed[method] then
    return true
  end
  return false
end

function ScriptSupport_TriggerEvent(eventname, eventparams)
  local params = eventparams and copy_table(eventparams) or {}
  local obevent = observer_event_parse(params)
  if obevent then
    scriptsupport.ss_trigger_event(eventname, obevent)
  end
end

_G.ScriptSupportLoadMode = {
  ssvar1 = false,
  ssvar2 = true,
  debug = nil,
  pc = nil
}
local LoadModeBuffer

function ScriptSupport_LockLoadModeCount()
  if LoadModeBuffer then
    return -1
  end
  LoadModeBuffer = {}
  for k, v in pairs(ScriptSupportLoadMode) do
    if v then
      table.insert(LoadModeBuffer, k)
    end
  end
  if ScriptSupportDebug:getDebugOnOff() then
    table.insert(LoadModeBuffer, "debug")
  end
  return #LoadModeBuffer
end

function ScriptSupport_UnockLoadModeCount()
  if LoadModeBuffer then
    LoadModeBuffer = nil
  end
end

function ScriptSupport_GetLoadModeByIndex(index)
  return LoadModeBuffer and LoadModeBuffer[index] or ""
end

function ScriptSupport_CheckLoadMode_ssvar1()
  return ScriptSupportLoadMode.ssvar1 or false
end

function ScriptSupport_CheckLoadMode_ssvar2()
  return ScriptSupportLoadMode.ssvar2 or false
end

function SSGMCommand_Export(srcdir, dirpath)
  if not dirpath then
    print("export dirpath is error!!! dirpath=[" .. tostring(dirpath) .. "]")
    return
  end
  local outlist = ScriptSupportCtrl:findFromDir(srcdir)
  if not outlist then
    return
  end
  for _, findinfo in ipairs(outlist) do
    if findinfo.isdir then
      local dirname = findinfo.name
      local dirsrc = srcdir .. "/" .. dirname .. "/"
      local dirdst = dirpath .. "/" .. dirname .. "/"
      local ret = ScriptSupportSetting:exportSettingScript(dirsrc, dirdst)
      if not ret then
        print("setting export dirpath is error!!! dirsrc=[" .. tostring(dirsrc) .. "] dirdst=[" .. tostring(dirdst) .. "]")
      end
    end
  end
end

function SSGMCommand_Import(dirpath, dstdir)
  if not dirpath or not ScriptSupportCtrl:checkDirectoryExist(dirpath) then
    print("import dirpath is error!!! dirpath=[" .. tostring(dirpath) .. "]")
    return
  end
  local outlist = ScriptSupportCtrl:findFromDir(dirpath)
  if not outlist then
    return
  end
  for _, findinfo in ipairs(outlist) do
    if findinfo.isdir then
      local dirname = findinfo.name
      local dirsrc = dirpath .. "/" .. dirname .. "/"
      local dirdst = dstdir .. "/" .. dirname .. "/"
      local ret = ScriptSupportSetting:importSettingScript(dirsrc, dirdst)
    end
  end
end

function SSGMCommand_ExportCfg()
end

function SSGMCommand_Hotfix()
end

function ScriptSupportGMCommand(param1, param2, param3, param4)
  print("--SSCMD-- param1=[" .. tostring(param1) .. "],param2=[" .. tostring(param2) .. "],param3=[" .. tostring(param3) .. "],param4=[" .. tostring(param4) .. "]")
  param1 = param1 and string.lower(param1)
  param2 = param2 and string.lower(param2)
  param3 = param3 and string.lower(param3)
  param4 = param4 and string.lower(param4)
  if param1 == "export" then
    local VCScriptLoad = _G.VCScriptLoad
    local srcdir = "data/w" .. tostring(ScriptSupportCtrl:getCurOwid()) .. "/ss/trigger"
    local dstdir = param2 .. "/ss/trigger"
    SSGMCommand_Export(srcdir, dstdir)
    if ModMgr then
      local modCount = ModMgr:getMapModCount()
      for idx = 1, modCount do
        local moddesc = ModMgr:getMapModDescByIndex(idx - 1)
        if moddesc then
          srcdir = moddesc.rootDir .. "/ss/trigger"
          dstdir = param2 .. "/" .. moddesc.uuid .. "/ss/trigger"
          SSGMCommand_Export(srcdir, dstdir)
        end
      end
    end
    local rootpath = "data/w" .. tostring(ScriptSupportCtrl:getCurOwid()) .. "/customui/userdefault/"
    local findlist = ScriptSupportCtrl:findFromDir(rootpath)
    if findlist then
      for _, uiids in pairs(findlist) do
        if uiids.isdir then
          local dirname = uiids.name
          srcdir = rootpath .. dirname .. "/ss/trigger"
          dstdir = param2 .. "/" .. dirname .. "/ss/trigger"
          SSGMCommand_Export(srcdir, dstdir)
        end
      end
    end
    VCScriptLoad:ExportScript(ScriptSupportCtrl:getCurOwid(), param2)
  elseif param1 == "import" then
    local srcdir = param2 .. "/ss/trigger"
    local dstdir = "data/w" .. tostring(ScriptSupportCtrl:getCurOwid()) .. "/ss/trigger"
    SSGMCommand_Import(srcdir, dstdir)
    if ModMgr then
      local modCount = ModMgr:getMapModCount()
      for idx = 1, modCount do
        local moddesc = ModMgr:getMapModDescByIndex(idx - 1)
        if moddesc then
          srcdir = param2 .. "/" .. moddesc.uuid .. "/ss/trigger"
          dstdir = moddesc.rootDir .. "/ss/trigger"
          SSGMCommand_Import(srcdir, dstdir)
        end
      end
    end
  elseif param1 == "exportcfg" then
    SSGMCommand_ExportCfg()
  elseif param1 == "hotfix" then
    threadpool:work(function()
      SSGMCommand_Hotfix()
      SSGMCommand_Hotfix()
      SSGMCommand_Hotfix()
    end)
  elseif param1 == "aigc" then
    game_setting[GameBaseSettingUtils.RuleId.GameForDev3]:setValue(true)
  elseif param1 == "rebuild" then
    print("------------- rebuild begin --------------")
    dofile("./res/luascript/ugc/scriptsupport/ScriptSupportConfig.lua")
    dofile("./res/luascript/ugc/scriptsupport/ScriptSupportSetting.lua")
    dofile("./res/luascript/ugc/scriptsupport/ScriptSupportCtrl.lua")
    dofile("./res/luascript/ugc/scriptsupport/ScriptSupportTrigger.lua")
    dofile("./res/luascript/ugc/scriptsupport/ScriptSupportTriggerFactor.lua")
    dofile("./res/luascript/ugc/scriptsupport/ScriptSupportLoad.lua")
    dofile("./res/luascript/ugc/scriptsupport/ScriptSupportDebug.lua")
    dofile("./res/luascript/ugc/scriptsupport/ScriptSupportFunc.lua")
    dofile("./res/luascript/ugc/scriptsupport/ScriptSupportTask.lua")
    print("------------- rebuild end --------------")
  elseif param1 == "debug" then
    local uuidStr = "testforpackmodpacket"
    local plugins = {
      [2] = {
        {ID = 408},
        {ID = 123}
      }
    }
    if SSMainManager then
      SSMainManager:PackModPacket(uuidStr, plugins)
    end
  elseif param1 == "debug2" then
    local uuidStr = "testforpackmodpacket"
    local plugins = {
      [2] = {
        {ID = 408},
        {ID = 123}
      }
    }
    if SSMainManager then
      SSMainManager:LoadModPacket(uuidStr, plugins)
    end
  end
end
