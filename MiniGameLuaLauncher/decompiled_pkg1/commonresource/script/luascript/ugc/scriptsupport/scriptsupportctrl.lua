_G.ScriptSupportCtrl = {
  version = "2022-04-20",
  versionV2 = "2019-11-5",
  localTypeMin = 1000,
  localTypeMax = 1999,
  mainType = {
    game = 1,
    block = 2,
    actor = 3,
    coustomui = 4,
    blocklocal = 1000,
    actorlocal = 1001,
    itemlocal = 1002,
    craftlocal = 1003,
    furnacelocal = 1004,
    statuslocal = 1005,
    plotlocal = 1006
  },
  requireKey = {
    actorid = true,
    blockid = true,
    areaid = false,
    timeid = false,
    itemid = true,
    craftid = true,
    furnaceid = true,
    plotid = true,
    statusid = true,
    coustomuiid = true
  },
  scriptTypeKey = "type",
  scriptType = {
    scriptedit = 1,
    trigger = 2,
    pyscript = 3
  },
  descLength = 256,
  m_bconvertmode = false,
  constructor = function(self)
    self.versionheader = "-- version: "
    self.miniheader = "-- mini: "
    self.modpacketheader = "-- modpacket: "
    self.uipacketheader = "-- uipacket: "
    self.title = "-- title: "
    self.owid = nil
    self.toolInfoUin = nil
    self.toolInfoOwid = nil
  end,
  loadToolInfoUin = function(self, wid)
    if self.toolInfoOwid == wid then
      return
    end
    self.toolInfoOwid = wid
    self.toolInfoUin = AccountManager:GetUinFromWorldToolsInfoFile(wid)
  end,
  getEncryptionFlag = function(self)
    return true
  end,
  getDebugFlag = function(self)
    return true
  end,
  getMini = function(self)
    local wdesc = AccountManager:getCurWorldDesc()
    if wdesc and not self.m_bconvertmode then
      return wdesc.realowneruin or ""
    end
    if AccountManager and self.owid and tonumber(self.owid) then
      local owid = tonumber(self.owid)
      local ownUin = OWorldUtils:getUinFromOWID(owid)
      if ownUin == AccountManager:getUin() then
        return ownUin
      end
    end
    return ""
  end,
  isModeMap = function(self, worldid)
    local wdesc = AccountManager:findWorldDesc(worldid)
    if wdesc then
      return wdesc.gwid > 0 or 0 < wdesc.pwid
    end
    return false
  end,
  getCurOwid = function(self)
    if self.m_bconvertmode then
      return self.owid
    end
    local wdesc = AccountManager:getCurWorldDesc()
    if wdesc then
      return wdesc.worldid
    else
      return self.owid
    end
  end,
  encrypt = function(self, content)
    local len = content and string.len(content)
    if len and 0 < len and self:getEncryptionFlag() then
      content = xxtea.encrypt(content, len, "b64") or ""
    end
    return content
  end,
  decrypt = function(self, content)
    local len = content and string.len(content)
    if len and 0 < len and self:getEncryptionFlag() then
      content = xxtea.decrypt(content, len, "b64") or ""
    end
    return content
  end,
  checkDesc = function(self, content, key)
    local desc = string.sub(content, 1, self.descLength)
    if desc then
      local begi, endi = string.find(desc, key)
      if begi and endi then
        local begn, endn = string.find(desc, "\n", endi + 1)
        if begn and endn then
          local conver = string.sub(desc, endi + 1, endn - 1)
          return conver
        end
      end
    end
  end,
  checkScriptMini = function(self, scriptmini, ver2plus)
    local wid = self:getCurOwid()
    if wid == 9999901 then
      return true
    end
    if not scriptmini or string.len(scriptmini) == 0 then
      return true
    end
    local miniid = tonumber(scriptmini) or 0
    local mapmini = tonumber(self:getMini()) or 0
    if miniid == 0 or mapmini == 0 then
      return false
    end
    if miniid == mapmini then
      return true
    end
    if self:isModeMap(wid) == true then
      if WorldMgr and WorldMgr.IsUinInHistoryList then
        return WorldMgr:IsUinInHistoryList(wid, scriptmini)
      end
      return true
    end
    if not ver2plus and 1000000000 < mapmini and miniid == mapmini - 1000000000 then
      return true
    end
    if self.toolInfoUin and 0 < self.toolInfoUin and self.toolInfoUin == mapmini then
      return true
    end
    return false
  end,
  versionToNumber = function(self, content)
    if not content then
      return 0
    end
    local val = {}
    local begi = 1
    local begi2, endi2
    for i = 1, 3 do
      begi2, endi2 = string.find(content, "-", begi)
      if begi2 and begi < begi2 then
        val[i] = tonumber(string.sub(content, begi, begi2 - 1))
        begi = begi2 + 1
      elseif not begi2 then
        val[i] = tonumber(string.sub(content, begi))
      end
    end
    if not (val[1] and val[2]) or not val[3] then
      return 0
    end
    return (val[1] * 100 + val[2]) * 100 + val[3]
  end,
  checkVersionV2 = function(self, content)
    local ver = self:checkDesc(content, self.versionheader)
    return self:checkVersionV2ByVer(ver)
  end,
  checkVersionV2ByVer = function(self, ver)
    local curver = self:versionToNumber(ver)
    local v2 = self:versionToNumber(self.versionV2)
    if curver >= v2 and v2 ~= 0 then
      return true
    end
    return false
  end,
  tableToJson = function(self, val)
    if type(val) ~= "table" then
      return
    end
    local ok, json = pcall(JSON.encode, JSON, val)
    if ok then
      return json
    end
  end,
  jsonToTable = function(self, json)
    if type(json) ~= "string" then
      return
    end
    local ok, val = pcall(JSON.decode, JSON, json)
    if ok then
      return val
    end
  end,
  dataToCode = function(self, value, tab)
    tab = tab or 0
    local contentArr = {}
    local vtype = type(value)
    if vtype == "table" then
      local offset = string.rep("    ", tab)
      local offsetNext = offset .. "    "
      table.insert(contentArr, "{\n")
      for key, val in pairs(value) do
        local keyStr
        local keytype = type(key)
        if keytype == "number" then
          keyStr = "[" .. tostring(key) .. "]"
        elseif keytype == "string" and not string.find(key, "[^%w_]+") then
          keyStr = key
        end
        local ret, value = self:dataToCode(val, tab + 1)
        if keyStr and ret then
          table.insert(contentArr, offsetNext)
          table.insert(contentArr, keyStr .. " = ")
          table.insert(contentArr, value)
          table.insert(contentArr, ",\n")
        else
          assert(false)
          return false
        end
      end
      table.insert(contentArr, offset)
      table.insert(contentArr, "}")
    elseif vtype == "number" or vtype == "boolean" then
      table.insert(contentArr, tostring(value))
    elseif vtype == "string" then
      local num
      for i = 1, 20 do
        local strFlag = "]" .. string.rep("=", i) .. "]"
        if not string.find(value, strFlag) then
          num = i
          break
        end
      end
      if num then
        table.insert(contentArr, "[" .. string.rep("=", num) .. "[")
        table.insert(contentArr, value)
        table.insert(contentArr, "]" .. string.rep("=", num) .. "]")
      else
        assert(false)
        return false
      end
    else
      assert(false)
      return false
    end
    return true, table.concat(contentArr)
  end,
  codeToData = function(self, content)
    if type(content) ~= "string" then
      return false
    end
    local str = "return " .. content
    local ok, func = pcall(loadstring, str)
    if not ok or type(func) ~= "function" then
      return false
    end
    local data = func()
    local datatype = type(data)
    if datatype ~= "table" and datatype ~= "number" and datatype ~= "boolean" and datatype ~= "string" then
      return false
    end
    return true, data
  end,
  makeNewID = function(checkIDs)
    local curtime = os.time()
    local idxMax = 100
    local varidbase = curtime * idxMax
    local varidmax = varidbase + idxMax
    local varid = varidbase + 1
    local idx = 1
    repeat
      local varid = varidbase + idx
      if not checkIDs or not checkIDs[varid] then
        return varid
      end
    until varidmax > varid
  end,
  makeTriggerID = function(self)
    local function makeID(v)
      local mini = tostring(v:getMini())
      
      local curtime = os.time()
      local randomid = math.random(1, 10000)
      local content = mini .. tostring(curtime) .. tostring(randomid)
      return content
    end
    
    local function checkTriggeridExist(triggerid)
      return ScriptSupportSetting:getInfoByTriggerid(content)
    end
    
    for i = 1, 10 do
      local triggerid = makeID(self)
      if not checkTriggeridExist(triggerid) then
        return triggerid
      end
    end
    return
  end,
  checkDirectoryExist = function(self, path)
    if not string.find("/\\", string.sub(path, -1)) then
      path = path .. "/"
    end
    return gFunc_isStdioDirExist(path)
  end,
  createDirectory = function(self, path)
    if not string.find("/\\", string.sub(path, -1)) then
      path = path .. "/"
    end
    if not self:checkDirectoryExist(path) then
      gFunc_makeStdioDir(path)
    end
  end,
  delDirectory = function(self, path)
    gFunc_deleteStdioDir(path)
  end,
  checkFileExist = function(self, filepath)
    return gFunc_isStdioFileExist(filepath)
  end,
  delFile = function(self, filepath)
    gFunc_deleteStdioFile(filepath)
  end,
  renameFile = function(self, filesrc, filedst)
    gFunc_renameStdioPath(filesrc, filedst)
  end,
  findFromDir = function(self, dirpath)
    if string.find("/\\", string.sub(dirpath, -1)) then
      dirpath = string.sub(dirpath, 1, string.len(dirpath) - 1)
    end
    dirpath = LuaInterface:getStdioRoot() .. dirpath
    local outlist = {}
    local size = gFunc_directoryParseCreate(dirpath)
    for i = 1, size do
      local ok, dirChild, isdir = gFunc_directoryParseGetResult(i - 1, "", true)
      if ok then
        table.insert(outlist, {name = dirChild, isdir = isdir})
      end
    end
    return outlist
  end,
  copyFile = function(self, srcfilepath, dstfilepath)
    local content
    srcfilepath = LuaInterface:getStdioRoot() .. srcfilepath
    local filedata = io.open(srcfilepath, "r")
    if filedata then
      content = filedata:read("*a")
      filedata:close()
    else
      return false
    end
    dstfilepath = LuaInterface:getStdioRoot() .. dstfilepath
    local file = io.open(dstfilepath, "w")
    if file then
      file:write(content)
      file:close()
    else
      return false
    end
    return true
  end,
  copyDir = function(self, srcdir, dstdir)
    if not self:checkDirectoryExist(srcdir) then
      print("SS ERROR! copy dir failed! srcdir is nil! srcdir=" .. tostring(srcdir) .. ", dstdir=" .. tostring(dstdir))
      return
    end
    self:createDirectory(dstdir)
    local outlist = self:findFromDir(srcdir)
    for _, outinfo in ipairs(outlist) do
      if not outinfo.isdir then
        local srcfilepath = srcdir .. "/" .. outinfo.name
        local dstfilepath = dstdir .. "/" .. outinfo.name
        self:copyFile(srcfilepath, dstfilepath)
      else
        local srcdirchild = srcdir .. "/" .. outinfo.name
        local dstdirchild = dstdir .. "/" .. outinfo.name
        self:copyDir(srcdirchild, dstdirchild)
      end
    end
  end,
  printErrorCode = function(self, errorcode)
    if errorcode then
      local msg = "=== SS ERROR === " .. errorcode
      print(msg)
    end
  end,
  makeSSType = function(self, plugintype, pluginid, scripttype, modpacketid, localflag)
    local plugin_types = {
      game = {globalname = "game"},
      block = {
        globalname = "block",
        localname = "blocklocal",
        pluginkey = "blockid"
      },
      actor = {
        globalname = "actor",
        localname = "actorlocal",
        pluginkey = "actorid"
      },
      item = {
        globalname = "item",
        localname = "itemlocal",
        pluginkey = "itemid"
      },
      craft = {
        globalname = "craft",
        localname = "craftlocal",
        pluginkey = "craftid"
      },
      furnace = {
        globalname = "furnace",
        localname = "furnacelocal",
        pluginkey = "furnaceid"
      },
      plot = {
        globalname = "plot",
        localname = "plotlocal",
        pluginkey = "plotid"
      },
      status = {
        globalname = "status",
        localname = "statuslocal",
        pluginkey = "statusid"
      },
      coustomui = {
        globalname = "coustomui",
        localname = "coustomui",
        pluginkey = "coustomuiid"
      }
    }
    local plugin_info = plugintype and plugin_types[plugintype]
    if not plugin_info then
      print("SS ERROR! plugin type is error! plugintype=" .. tostring(plugintype))
      return nil
    end
    if modpacketid ~= nil and modpacketid ~= "" then
      local PluginAllocate = SSMgrResource:GetPluginAllocate()
      if PluginAllocate then
        pluginid = PluginAllocate:TransfomCurrent2Origin(modpacketid, plugintype, pluginid, true)
      end
    end
    local sstype = {
      name = localflag and plugin_info.localname or plugin_info.globalname,
      require = nil,
      scripttype = scripttype,
      modpacketid = modpacketid
    }
    if plugin_info.pluginkey and pluginid then
      sstype.require = {
        [plugin_info.pluginkey] = pluginid
      }
    end
    return sstype
  end,
  checkScriptExist = function(self, owid, sstype)
    if not sstype then
      print("SS ERROR! <checkScriptExist> sstype is nil!")
      return false
    end
    if not owid and not sstype.modpacketid then
      print("SS ERROR! <checkScriptExist> error owid or modpacket! owid=" .. tostring(owid) .. ", modpacket=" .. tostring(sstype.modpacketid))
      return false
    end
    if not sstype.name or not self.mainType[sstype.name] then
      print("SS ERROR! <checkScriptExist> error sstype!" .. tostring(sstype.name))
      return false
    end
    local config = ScriptSupportSetting:loadSettingScript(owid, sstype)
    if not config or not config[1] then
      return false
    end
    local ok = false
    for _, v in ipairs(config) do
      if v[1] then
        ok = true
        break
      end
    end
    return ok
  end,
  getScriptList = function(self, owid, sstype, defgname)
    print("-- <getScriptList> --")
    print("-- owid=", owid)
    print("-- sstype=", sstype)
    if not sstype then
      print("SS ERROR! <getScriptList> sstype is nil!")
      return {}
    end
    if not owid and not sstype.modpacketid then
      print("SS ERROR! <getScriptList> error owid or modpacket! owid=" .. tostring(owid) .. ", modpacket=" .. tostring(sstype.modpacketid))
      return {}
    end
    self.owid = owid
    self:loadToolInfoUin(owid)
    if not sstype.name or not self.mainType[sstype.name] then
      print("SS ERROR! <getScriptList> error sstype!" .. tostring(sstype.name))
      return {}
    end
    local config = ScriptSupportSetting:loadSettingScript(owid, sstype)
    if config then
      if defgname and config[1] == nil then
        local index = {groupidx = 1, dataidx = 1}
        local group = {
          groupname = tostring(defgname)
        }
        local ret, errorcode = ScriptSupportSetting:addSettingGroup(sstype, index, group, false)
        if ret then
          config = ScriptSupportSetting:loadSettingScript(owid, sstype)
        elseif errorcode then
          self:printErrorCode(errorcode)
        end
      end
      config = config and copy_table(config)
    end
    return config
  end,
  getScriptGroupData = function(self, sstype, index)
    print("-- <getSettingGroupData> --")
    local owid = self.owid
    if not owid and not sstype.modpacketid then
      self:printErrorCode("error owid or modpacket! owid=" .. tostring(owid) .. ", modpacket=" .. tostring(sstype.modpacketid))
      return {}
    end
    local group = ScriptSupportSetting:getSettingGroupData(sstype, index)
    group = group and copy_table(group)
    return group
  end,
  getScriptData = function(self, sstype, index)
    print("-- <getScriptData> --", sstype, index)
    local owid = self.owid
    if not owid and not sstype.modpacketid then
      self:printErrorCode("error owid or modpacket! owid=" .. tostring(owid) .. ", modpacket=" .. tostring(sstype.modpacketid))
      return false
    end
    local info = ScriptSupportSetting:getSettingInfoData(sstype, index)
    local content = ScriptSupportSetting:loadSettingScriptContent(sstype, index)
    if info then
      info.content = content
    end
    local data = {}
    data.scriptData = info and copy_table(info) or {}
    data.scriptData.content = content or ""
    return data
  end,
  setScriptGroupName = function(self, sstype, index, name)
    if type(name) ~= "string" then
      self:printErrorCode("<name> is not string type")
      return false
    end
    local owid = self.owid
    if not owid then
      self:printErrorCode("error owid or modpacket! owid=" .. tostring(owid) .. ", modpacket=" .. tostring(sstype.modpacketid))
      return false
    end
    return ScriptSupportSetting:setSettingGroupData(sstype, index, name)
  end,
  swapScriptGroupDataByIndex = function(self, sstype, groupidx1, groupidx2)
    print("-- <swapScriptGroupDataByIndex> --", sstype, groupidx1, groupidx2)
    local owid = self.owid
    if not owid then
      self:printErrorCode("error owid or modpacket! owid=" .. tostring(owid) .. ", modpacket=" .. tostring(sstype.modpacketid))
      return false
    end
    return ScriptSupportSetting:swapGroupDataByIndex(sstype, groupidx1, groupidx2)
  end,
  setScriptData = function(self, sstype, index, data)
    print("-- <setScriptData> --")
    print("-- sstype=", sstype)
    print("-- index=", index)
    print("-- data.toggle=", data.scriptData.toggle)
    print("-- data.event=", data.scriptData.event)
    print("-- data.condition=", data.scriptData.condition)
    print("-- data.action=", data.scriptData.action)
    if not sstype then
      local errorcode = "sstype is nil"
      self:printErrorCode(errorcode)
      return false, errorcode
    end
    local owid = self.owid
    if not owid then
      return false, "error owid or modpacket! owid=" .. tostring(owid) .. ", modpacket=" .. tostring(sstype.modpacketid)
    end
    if not sstype.name or not self.mainType[sstype.name] then
      print("SS ERROR! <setScriptData> error sstype!" .. tostring(sstype.name))
      local errorcode = "sstype is error! " .. tostring(sstype.name)
      self:printErrorCode(errorcode)
      return false, errorcode
    end
    if not (index and index.groupidx) or not index.dataidx then
      local errorcode = "index is error"
      self:printErrorCode(errorcode)
      return false, errorcode
    end
    local infosrc = ScriptSupportSetting:getSettingInfoData(sstype, index)
    if not infosrc then
      local errorcode = "not found data"
      self:printErrorCode(errorcode)
      return false, errorcode
    end
    local scriptData = data and data.scriptData
    if not scriptData then
      local errorcode = "data.scriptData is nil"
      self:printErrorCode(errorcode)
      return false, errorcode
    end
    local info = copy_table(scriptData)
    info.file = nil
    if info.toggle == nil then
      info.toggle = true
    end
    if not info.triggerid then
      local triggerid = self:makeTriggerID()
      if not triggerid then
        return false, "trigger id get failed!"
      end
      info.triggerid = triggerid
    end
    if data.scriptData.action and type(data.scriptData.action) == "table" then
      local audioList = {}
      local hasCustomAudio = false
      for _, action in ipairs(data.scriptData.action) do
        for _, param in ipairs(action.param or {}) do
          if type(param) == "table" and param.paramtype == 1046 and param.param and param.param.param and type(param.param.param) == "number" and param.param.param < 0 then
            hasCustomAudio = true
            local info = {}
            info.audioid = math.abs(param.param.param)
            table.insert(audioList, info)
          end
        end
      end
      if hasCustomAudio then
        SSMgrAssets:OnSaveAudioInfo(info.triggerid, audioList)
      end
    end
    local scripttype = sstype.scripttype
    info.type = scripttype
    if scripttype == self.scriptType.scriptedit or scripttype == self.scriptType.pyscript then
      local title = info.title
      local content = info.content
      if not title then
        local errorcode = "[1] <set> title is nil"
        self:printErrorCode(errorcode)
        return false, errorcode
      end
      if info.content == infosrc.content and info.title == infosrc.title and info.toggle == infosrc.toggle then
        return false, "nochange"
      end
      if content then
        info.content = self:createScriptCode(content, sstype)
        local ret = self:checkAdvert(info.content)
        info.hasadv = ret
        SSMgrAd:setTriggerAdvInfo(sstype, info.triggerid, ret)
        info.CheckEscape = true
        info.content = self:CheckSpcStr(info.content)
      end
    elseif scripttype == self.scriptType.trigger then
      local event = info.event
      local condition = info.condition
      local action = info.action
      local toggle = info.toggle
      
      local function funcFillToggle(arr)
        if not arr then
          return
        end
        for _, cell in ipairs(arr) do
          cell.toggle = cell.toggle ~= false
        end
      end
      
      funcFillToggle(event)
      funcFillToggle(condition)
      funcFillToggle(action)
      if ScriptSupportFunc:DataCompareExclude(info, infosrc, {content = true, file = true}) then
        return false, "nochange"
      end
      if event and action then
        local content = self:createScriptCommand(sstype, info)
        info.content = content and self:createScriptCode(content, sstype)
        local ret = self:checkAdvert(info.content)
        info.hasadv = ret
        SSMgrAd:setTriggerAdvInfo(sstype, info.triggerid, ret)
      end
    else
      return false, "scripttype error!!!"
    end
    local ret, errorcode = ScriptSupportSetting:saveSettingScriptData(sstype, index, info)
    if not ret then
      errorcode = errorcode and "[" .. tostring(scripttype) .. "] <set> " .. errorcode
      self:printErrorCode(errorcode)
      return false, errorcode
    end
    return true
  end,
  addScriptGroup = function(self, sstype, index, group)
    print("-- <addScriptGroup> --", sstype)
    local owid = self.owid
    if not owid then
      return false, "error owid or modpacket! owid=" .. tostring(owid) .. ", modpacket=" .. tostring(sstype.modpacketid)
    end
    local config = ScriptSupportSetting:loadSettingScript(owid, sstype)
    if not config then
      return false, "get config failed"
    end
    local grouptype = type(group)
    if grouptype == "string" then
      group = {groupname = group}
    elseif grouptype == "table" then
    else
      group = nil
    end
    local ret, errorcode = ScriptSupportSetting:addSettingGroup(sstype, index, group, true)
    if not ret then
      self:printErrorCode(errorcode)
      return false, errorcode
    end
    return true
  end,
  addScriptData = function(self, sstype, index, data)
    print("-- <addScriptData> --", sstype)
    local owid = self.owid
    if not owid then
      return false, "error owid or modpacket! owid=" .. tostring(owid) .. ", modpacket=" .. tostring(sstype.modpacketid)
    end
    local scriptData = data and data.scriptData
    if not scriptData then
      local errorcode = "data.scriptData is nil"
      self:printErrorCode(errorcode)
      return false, errorcode
    end
    local info = copy_table(scriptData)
    info.file = nil
    if info.toggle == nil then
      info.toggle = true
    end
    local group = ScriptSupportSetting:getSettingGroupData(sstype, index)
    if not group then
      local errorcode = "not found group"
      self:printErrorCode(errorcode)
      return false, errorcode
    end
    local triggerid = self:makeTriggerID()
    if not triggerid then
      return false, "trigger id get failed!"
    end
    info.triggerid = triggerid
    if data and data.isAddByMove then
      info.triggerid = scriptData.triggerid
    end
    if data and data.isAddByMove ~= nil then
      info.iscopy = true
    end
    local scripttype = sstype.scripttype
    info.type = scripttype
    if scripttype == self.scriptType.scriptedit or scripttype == self.scriptType.pyscript then
      local title = info.title
      local content = info.content
      if not title then
        local errorcode = "[1] <add> title is nil"
        self:printErrorCode(errorcode)
        return false, errorcode
      end
      if content then
        info.content = self:createScriptCode(content, sstype)
      end
    elseif scripttype == self.scriptType.trigger then
      local event = info.event
      local condition = info.condition
      local action = info.action
      local toggle = info.toggle
      if event and action then
        local content = self:createScriptCommand(sstype, info)
        info.content = content and self:createScriptCode(content, sstype)
      end
    else
      return false, "scripttype error!!!"
    end
    local ret, errorcode = ScriptSupportSetting:addSettingScript(sstype, index, info)
    if not ret then
      errorcode = errorcode and "[" .. tostring(scripttype) .. "] <add> " .. errorcode
      self:printErrorCode(errorcode)
      return false, errorcode
    end
    if info.hasadv then
      SSMgrAd:setTriggerAdvInfo(sstype, info.triggerid, ret)
    end
    return true
  end,
  createScriptCommand = function(self, sstype, info)
    print("-- <createScriptCommand> --")
    if self:checkLocalMainType(sstype.name) then
      local require = sstype.require
      if not require then
        print("SS ERROR! get local require failed! sstype=", sstype)
      else
        local key, val = next(require)
        if not key or not self.requireKey[key] then
          print("SS ERROR! create trigger script param error! sstype=", sstype)
        else
        end
      end
    end
    return ScriptSupportTrigger:makeTriggerCode(info)
  end,
  createScriptCode = function(self, content, sstype)
    print("-- <createScriptCode> --  sstype=", sstype)
    
    local function addDescInfo(desc, descheader, descinfo)
      return desc .. descheader .. tostring(descinfo) .. "\n"
    end
    
    if sstype then
      local desc = ""
      desc = addDescInfo(desc, self.versionheader, self.version)
      desc = addDescInfo(desc, self.miniheader, self:getMini())
      if sstype.modpacketid then
        desc = addDescInfo(desc, self.modpacketheader, sstype.modpacketid)
      elseif sstype and sstype.require and sstype.require.coustomuiid then
        desc = addDescInfo(desc, self.uipacketheader, sstype.require.coustomuiid)
      end
      if string.len(desc) > 0 then
        content = desc .. content
      end
    end
    return content
  end,
  destroyScriptCode = function(self, content, sstype)
    local function delDescInfo(content, descheader)
      local descinfo = ""
      
      local desc = string.sub(content, 1, self.descLength)
      local begi, endi = string.find(desc, descheader)
      if begi and endi then
        local begn, endn = string.find(desc, "\n", endi + 1)
        if begn and endn then
          descinfo = string.sub(desc, endi + 1, endn - 1)
          if 1 < begi then
            content = string.sub(content, 1, begi - 1) .. string.sub(content, endn + 1)
          else
            content = string.sub(content, endn + 1)
          end
        end
      end
      return content, descinfo
    end
    
    local varinfo, miniinfo, modpacketidinfo, uipacketidinfo
    content, varinfo = delDescInfo(content, self.versionheader)
    content, miniinfo = delDescInfo(content, self.miniheader)
    content, modpacketidinfo = delDescInfo(content, self.modpacketheader)
    content, uipacketidinfo = delDescInfo(content, self.uipacketheader)
    if uipacketidinfo and uipacketidinfo ~= "" then
      uipacketidinfo = StringSplit(uipacketidinfo, "_")[1]
    end
    local descCfg = {}
    if sstype then
      if varinfo == self.version then
        descCfg.version = 0
      elseif self:checkVersionV2ByVer(varinfo) then
        descCfg.version = 2
      else
        descCfg.version = 1
      end
      local ver2plus = descCfg.version == 0 or 1 < descCfg.version
      if self:checkScriptMini(miniinfo, ver2plus) then
        descCfg.mini = true
      elseif ScriptSupportFunc:checkIsChannel999() and self:checkFileExist("data/trigger.on") then
        descCfg.mini = true
      else
        descCfg.mini = false
      end
      local modpacketid = sstype.modpacketid or ""
      local coustomuiid = sstype and sstype.require and sstype.require.coustomuiid or ""
      if modpacketid ~= "" and modpacketidinfo ~= "" and modpacketidinfo == modpacketid then
        descCfg.modpacket = true
      elseif coustomuiid ~= "" and uipacketidinfo ~= "" and uipacketidinfo == coustomuiid then
        descCfg.modpacket = true
      else
        descCfg.modpacket = false
      end
    end
    return content, descCfg
  end,
  delScriptConfig = function(self, sstype, owid)
    print("-- <delScriptConfig> --", sstype, owid)
    if not owid then
      return false, "error owid or modpacket! owid=" .. tostring(owid) .. ", modpacket=" .. tostring(sstype.modpacketid)
    end
    local dirpath = ScriptSupportSetting:getScriptFileDirPath(sstype, owid)
    if dirpath then
      self:delDirectory(dirpath)
    end
    ScriptSupportSetting:clearLoadedType(sstype)
    return true
  end,
  delScriptGroup = function(self, sstype, index)
    print("-- <delScriptGroup> --")
    local owid = self.owid
    if not owid then
      return false, "error owid or modpacket! owid=" .. tostring(owid) .. ", modpacket=" .. tostring(sstype.modpacketid)
    end
    if not index or not index.groupidx then
      return self:delScriptConfig(sstype)
    end
    local ret, errorcode = ScriptSupportSetting:removeSettingGroup(sstype, index)
    if not ret then
      self:printErrorCode(errorcode)
      return false, errorcode
    end
    return true
  end,
  delScriptData = function(self, sstype, index, isMove)
    print("-- <delScriptData> --")
    local owid = self.owid
    if not owid then
      return false, "error owid or modpacket! owid=" .. tostring(owid) .. ", modpacket=" .. tostring(sstype.modpacketid)
    end
    if not index or not index.groupidx then
      return self:delScriptConfig(sstype)
    end
    if not index.dataidx then
      return self:delScriptGroup(sstype, index)
    end
    local ret, errorcode = ScriptSupportSetting:removeSettingScript(sstype, index, isMove)
    if not ret then
      self:printErrorCode(errorcode)
      return false, errorcode
    end
    return true
  end,
  cloneScript = function(self, typeSrc, typeDst)
    print("-- <cloneScript> 1--", typeSrc)
    print("-- <cloneScript> 2--", typeDst)
    local owid = self.owid
    if not owid then
      print("SS ERROR! error owid or modpacket! owid=" .. tostring(owid) .. ", modpacket=" .. tostring(typeSrc.modpacketid))
      return false
    end
    if ScriptSupportFunc:DataCompare(typeSrc, typeDst) then
      return false
    end
    local config = ScriptSupportSetting:loadSettingScript(owid, typeSrc)
    if not config or not next(config) then
      return false
    end
    local ret, errorcode = ScriptSupportSetting:saveSettingScript(owid, typeDst, config)
    if not ret then
      self:printErrorCode(errorcode)
      return false, errorcode
    end
    return true
  end,
  getInfoByTriggerid = function(self, triggerid)
    return ScriptSupportSetting:getInfoByTriggerid(triggerid)
  end,
  getGroupByTriggerid = function(self, triggerid)
    return ScriptSupportSetting:getGroupByTriggerid(triggerid)
  end,
  saveVariableData = function(self, owid, data)
    return ScriptSupportVariable:saveVariableData(owid, data)
  end,
  loadVariableData = function(self, owid)
    local datas = ScriptSupportVariable:loadVariableData(owid)
    if datas then
      local validinfos = {}
      local sameinfos = {}
      for scope, cfgdata in pairs(datas) do
        if scope ~= 0 then
          for vartype, group in pairs(cfgdata) do
            for _, varinfo in ipairs(group) do
              local libvarid = varinfo.id
              if validinfos[libvarid] then
                print("ERROR! original libvar id same!" .. tostring(libvarid))
                local sinfo = {
                  scope = scope,
                  vartype = vartype,
                  data = varinfo
                }
                table.insert(sameinfos, sinfo)
              end
              validinfos[libvarid] = true
            end
          end
          for _, sinfo in ipairs(sameinfos) do
            local scope = sinfo.scope
            local vartype = sinfo.vartype
            local varinfo = sinfo.data
            local libvarid = varinfo.id
            repeat
              libvarid = libvarid + 1
            until not validinfos[libvarid]
            varinfo.id = libvarid
            validinfos[libvarid] = true
          end
        end
      end
    end
    return datas
  end,
  callService = function(self, service, method, data)
    data = data or {}
    local json = self:tableToJson(data)
    if json and __dev_to_game_call__ then
      json = __dev_to_game_call__(service, method, json)
      if json then
        local val = self:jsonToTable(json)
        if val then
          return unpack(val)
        end
      end
    end
  end,
  checkLocalMainType = function(self, sstypename)
    local maintype = sstypename and self.mainType[sstypename] or -1
    if maintype >= self.localTypeMin and maintype <= self.localTypeMax then
      return true
    end
    return false
  end,
  GetModPacketPath = function(self, modpacketid, owid)
    if not modpacketid then
      print("SS ERROR! modpacket make failed! modpacketid=" .. tostring(modpacketid))
      return nil
    end
    local path = ScriptSupportSetting:getMapDirPath(owid, modpacketid)
    if not path then
      return nil
    end
    return path .. "ss"
  end,
  packScripts = function(self, owid, sstype, modpacketid, dirpath)
    dirpath = dirpath or self:GetModPacketPath(modpacketid)
    if not dirpath then
      return 0
    end
    local packFileCount = 0
    local sstypeSrc = copy_table(sstype)
    local sstypeDst = copy_table(sstype)
    sstypeDst.modpacketid = modpacketid
    for _, scripttype in pairs(self.scriptType) do
      sstypeSrc.scripttype = scripttype
      sstypeDst.scripttype = scripttype
      if self:checkScriptExist(owid, sstypeSrc) then
        local dirname = ScriptSupportSetting:typeToName(sstypeSrc)
        local srcdir = ScriptSupportSetting:getScriptDirPath(owid) .. dirname
        local dstdir = dirpath .. "/trigger/" .. dirname
        local descCfg
        local findlist = self:findFromDir(srcdir)
        if findlist then
          self:createDirectory(dstdir)
          for _, findinfo in ipairs(findlist) do
            if not findinfo.isdir then
              local filename = findinfo.name
              local srcfilepath = srcdir .. "/" .. filename
              local dstfilepath = dstdir .. "/" .. filename
              local content = ScriptSupportSetting:readFile(srcfilepath)
              if not content then
                print("SS ERROR! can not read from srcfile! srcfilepath=" .. srcfilepath)
              else
                content, descCfg = self:destroyScriptCode(content, sstypeSrc)
                if not descCfg or not descCfg.mini and not descCfg.modpacket then
                  print("SS ERROR! content is not valid! content=" .. tostring(content))
                else
                  content = self:createScriptCode(content, sstypeDst)
                  if not ScriptSupportSetting:writeFile(dstfilepath, content) then
                    print("SS ERROR! can not write to dstfile! dstfilepath=" .. dstfilepath)
                  else
                    packFileCount = packFileCount + 1
                  end
                end
              end
            end
          end
        end
      end
    end
    return packFileCount
  end,
  checkAdvert = function(self, content, type)
    local tstr = type == 1 and "Player:playAdvertising" or "Trigger.Player:playAdvertising"
    local ret = string.find(content, tstr, 1, true)
    if ret then
      return true
    end
    return false
  end,
  CheckSpcStr = function(self, content)
    local spcstr = "\\abfnrtv'\"0"
    local ix = 1
    local newcontent = ""
    local ret = true
    while ret do
      local fix = string.find(content, "\\", ix, true)
      if fix then
        local tmstr = string.sub(content, fix + 1, fix + 1)
        if tmstr == "(" then
          tmstr = "%("
        end
        if not string.find(spcstr, tmstr) then
          newcontent = newcontent .. string.sub(content, 1, fix) .. "\\"
          content = string.sub(content, fix + 1)
          ix = 1
        else
          ix = fix + 2
        end
      else
        ret = false
      end
    end
    if newcontent == "" then
      return content
    elseif content ~= "" then
      newcontent = newcontent .. content
    end
    return newcontent
  end,
  SetConvertMode = function(self, mode)
    self.m_bconvertmode = mode
  end
}
ScriptSupportCtrl:constructor()
