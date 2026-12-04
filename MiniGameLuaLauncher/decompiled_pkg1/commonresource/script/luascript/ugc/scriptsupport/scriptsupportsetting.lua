local defCode = {}
defCode.Desc = "-- description: config code\n"
defCode.Beg = "return {\n"
defCode.End = "}\n"
defCode.groupBeg = "    {\n        groupname = [[<string:gname>]],\n"
defCode.groupEnd = "    },\n"
defCode.fieldBeg = "        {\n"
defCode.fieldEnd = "        },\n"
defCode.fieldType = {
  type = 1,
  title = 2,
  desc = 2,
  file = 2,
  triggerid = 2,
  event = 3,
  condition = 3,
  action = 3,
  toggle = 4,
  hasadv = 4
}
local scriptCodeTamplate1 = {
  "-- description: script code",
  ""
}
local scriptCodeTamplate2 = {
  "",
  "--------------------------------------------------------------------",
  "--{{{ \230\184\184\230\136\143\229\188\128\229\167\139\239\188\140\230\137\167\232\161\140\228\184\128\230\172\161  <game start> run once!",
  "--### template : \229\136\157\229\167\139\229\140\150  init ###  ",
  "--[==[ \229\174\154\228\185\137lua\229\143\152\233\135\143,\230\137\167\232\161\140\229\188\128\229\143\145\232\128\133API\231\173\137   ",
  "local msg = 'hello, mini world!'",
  "Game:msgBox(msg)",
  "--]==]",
  "",
  "--### template : \230\179\168\229\134\140\232\167\166\229\143\145\229\153\168   register tigger ###",
  "--[==[ \228\189\191\231\148\168\232\161\168\230\131\133\229\138\168\228\189\156\239\188\140\229\188\185\230\182\136\230\129\175[msg]  ",
  "local function func_event(param)",
  "    local playerid = CurEventParam.TriggerByPlayer",
  "    if playerid then",
  "        local ret, name = Player:getNickname(playerid)",
  "        if ret == ErrorCode.OK then",
  "            Chat:sendSystemMsg('[' .. name .. '] say mini')",
  "        end",
  "    end",
  "end",
  "ScriptSupportEvent:registerEvent('Player.PlayAction', func_event)",
  "--]==]",
  "--}}}",
  "",
  "--------------------------------------------------------------------",
  "--{{{ \230\184\184\230\136\143\230\151\182\233\146\159\239\188\140\230\175\143\230\151\182\233\146\159(50ms)\230\137\167\232\161\140\228\184\128\230\172\161  <game tick> run once per tick!",
  "--[==[",
  "local bloodtick = 0",
  "return function()",
  "    -- \230\136\191\228\184\187\230\175\143\231\167\146\229\155\158\229\164\1411\231\130\185\232\161\128   ",
  "    bloodtick = bloodtick + 1",
  "    if bloodtick >= 20 then",
  "        bloodtick = 0",
  "",
  "        local playerid = 0 -- \230\136\191\228\184\187",
  "        local ret, hp = Player:getAttr(playerid, PLAYERATTR.CUR_HP)",
  "        if ret == ErrorCode.OK then",
  "            hp = hp + 1",
  "            Player:setAttr(playerid, PLAYERATTR.CUR_HP, hp)",
  "        end",
  "    end",
  "end",
  "--]==]",
  "--}}}",
  ""
}
defCode.luaScriptSample1 = table.concat(scriptCodeTamplate1, "\n")
defCode.luaScriptSample2 = table.concat(scriptCodeTamplate2, "\n")
defCode.pyScriptSample = ""
_G.ScriptSupportSetting = {
  constructor = function(self)
    self.owid = nil
    self.config = {}
    self.modpacketid = nil
    self.triggeridTo = {}
    self.reportFlag = false
    self.luaScriptSample = nil
    self.pyScriptSample = nil
  end,
  typeToName = function(self, typeD)
    local name = typeD.name
    local require = typeD.require
    local scripttype = typeD.scripttype
    if not name then
      print("SS ERROR! sstype to name failed! sstype=", typeD)
      return "error"
    end
    if type(require) == "table" then
      local key, value = next(require)
      local param
      if ScriptSupportCtrl.requireKey[key] then
        param = "_" .. key .. "_" .. tostring(value)
        name = name .. param
      end
    end
    name = name .. "_" .. ScriptSupportCtrl.scriptTypeKey .. "_" .. tostring(scripttype)
    return name
  end,
  nameToType = function(self, name)
    if type(name) ~= "string" then
      return {}
    end
    
    local function getFeild(str, index)
      if not index then
        return
      end
      local begi, endi = string.find(str, "_", index)
      if not begi or not endi then
        local len = #str
        if len == 0 then
          return
        else
          begi, endi = 1, len + 1
        end
      end
      local strFeild = string.sub(str, index, endi - 1)
      if not strFeild then
        return
      end
      return endi + 1, strFeild
    end
    
    local typeD = {}
    local index = 1
    local begi, endi, strKey, strVal
    index, strVal = getFeild(name, index)
    if not strVal or not ScriptSupportCtrl.mainType[strVal] then
      return typeD
    end
    typeD.name = strVal
    local len = string.len(name)
    while index <= len do
      index, strKey = getFeild(name, index)
      if not index then
        return typeD
      end
      index, strVal = getFeild(name, index)
      if not index then
        return typeD
      end
      if strKey == ScriptSupportCtrl.scriptTypeKey then
        typeD.scripttype = tonumber(strVal)
      elseif ScriptSupportCtrl.requireKey[strKey] then
        typeD.require = typeD.require or {}
        if strKey == "coustomuiid" then
          typeD.require[strKey] = strVal
        else
          typeD.require[strKey] = tonumber(strVal)
        end
      end
    end
    return typeD
  end,
  checkLoadedType = function(self, sstype)
    if not self.owid then
      return false
    end
    if sstype.modpacketid ~= self.modpacketid then
      return false
    end
    local name = self:typeToName(sstype)
    if not name then
      return false
    end
    if not self.config[name] then
      return false, name
    end
    return true, name
  end,
  clearLoadedType = function(self, sstype)
    if not self.owid then
      return false
    end
    if sstype.modpacketid ~= self.modpacketid then
      return false
    end
    local name = self:typeToName(sstype)
    if not name then
      return false
    end
    self.config[name] = nil
    return true
  end,
  getMapDirPath = function(self, owid, modpacketid, uiID)
    if uiID == nil then
      if not owid then
        if not modpacketid then
          print("SS ERROR! owid is nil & modpacketid is nil!")
          return nil
        else
          local moddesc = ModMgr and ModMgr:getModDescByUUID(modpacketid)
          if moddesc then
            return moddesc.rootDir .. "/"
          else
            print("SS ERROR! modpacket can not found! modpacketid=" .. tostring(modpacketid))
            return nil
          end
        end
      elseif not modpacketid then
        if AccountManager and AccountManager.getSpecialType and 1 == AccountManager:getSpecialType() then
          return "data/homegarden/homegarden_map/w" .. tostring(owid) .. "/"
        end
        return "data/w" .. tostring(owid) .. "/"
      else
        local moddesc = ModMgr and ModMgr:getMapModDescByUUID(modpacketid)
        if moddesc then
          return moddesc.rootDir .. "/"
        else
          print("SS ERROR! modpacket can not found! modpacketid=" .. tostring(modpacketid) .. ", owid=" .. tostring(owid))
          return nil
        end
      end
    else
      return "data/w" .. owid .. "/customui/userdefault/" .. uiID .. "/"
    end
  end,
  getScriptDirPath = function(self, owid, modpacketid, uiID)
    local mapdir = self:getMapDirPath(owid, modpacketid, uiID)
    if mapdir then
      return mapdir .. "ss/trigger/"
    end
  end,
  getScriptFileDirPath = function(self, sstype, owid)
    owid = owid or self.owid
    local modpacketid = sstype and sstype.modpacketid
    local dirpath = self:getScriptDirPath(owid, modpacketid, sstype and sstype.require and sstype.require.coustomuiid)
    if dirpath then
      local name = self:typeToName(sstype)
      if name then
        return dirpath .. name .. "/"
      end
    end
  end,
  delScriptFile = function(self, path, filename)
    if not path or not filename then
      return false
    end
    local filepath = path .. filename
    if ScriptSupportCtrl:checkFileExist(filepath) then
      ScriptSupportCtrl:delFile(filepath)
      return true
    end
    return false
  end,
  makeScriptPath = function(self, sstype)
    local ret, name = self:checkLoadedType(sstype)
    if not ret then
      return
    end
    local owid = self.owid
    if not owid then
      return
    end
    local modpacketid = sstype and sstype.modpacketid
    local path = self:getMapDirPath(owid, modpacketid, sstype and sstype.require and sstype.require.coustomuiid)
    if not path or not ScriptSupportCtrl:checkDirectoryExist(path) then
      return
    end
    path = self:getScriptDirPath(owid, modpacketid, sstype and sstype.require and sstype.require.coustomuiid)
    path = path .. name .. "/"
    if not ScriptSupportCtrl:checkDirectoryExist(path) then
      ScriptSupportCtrl:createDirectory(path)
    end
    return path
  end,
  randomNewFileName = function(self, dirpath, scripttype)
    local curtime = os.time()
    for i = 1, 99 do
      local val = curtime * 100 + i
      local filename = "script_" .. tostring(val)
      if scripttype == ScriptSupportCtrl.scriptType.pyscript then
        filename = filename .. ".py"
      else
        filename = filename .. ".lua"
      end
      local pathscript = dirpath .. filename
      if not ScriptSupportCtrl:checkFileExist(pathscript) then
        return filename
      end
    end
  end,
  setTriggeridTo = function(self, info, group)
    local triggerid = info.triggerid
    if triggerid then
      self.triggeridTo[triggerid] = {info = info, group = group}
      self:Callback_TriggerSet(triggerid, info)
    end
  end,
  clearTriggeridTo = function(self, info)
    local triggerid = info.triggerid
    if triggerid then
      self:Callback_TriggerDel(triggerid, info)
      self.triggeridTo[triggerid] = nil
    end
  end,
  cleanAllTriggeridTo = function(self)
    for triggerid, v in pairs(self.triggeridTo) do
      local info = v.info
      self:Callback_TriggerDel(triggerid, info)
    end
    self.triggeridTo = {}
  end,
  getInfoByTriggerid = function(self, triggerid)
    if triggerid then
      local data = self.triggeridTo[triggerid]
      if data then
        return data.info
      end
    end
  end,
  getGroupByTriggerid = function(self, triggerid)
    if triggerid then
      local data = self.triggeridTo[triggerid]
      if data then
        return data.group
      end
    end
  end,
  loadConfigByContent = function(self, content, sstype)
    if not content then
      return {}
    end
    local tdata
    local ver2 = ScriptSupportCtrl:checkVersionV2(content)
    if ver2 then
      tdata = self:loadConfigByContentV2(content, sstype)
    else
      tdata = self:loadConfigByContentV1(content)
    end
    if tdata then
      for _, group in ipairs(tdata) do
        for _, info in ipairs(group) do
          self:setTriggeridTo(info, group)
        end
      end
    end
    return tdata or {}
  end,
  loadConfigByContentV1 = function(self, content)
    if not content then
      return
    end
    local tdata = self:SafeReadConfig(content)
    if not tdata then
      return
    end
    local fieldType = defCode.fieldType
    for _, group in ipairs(tdata) do
      for _, info in ipairs(group) do
        for key, v in pairs(info) do
          local fieldcell = fieldType[key]
          if fieldcell == 3 then
            local value = ScriptSupportCtrl:jsonToTable(v)
            info[key] = value or {}
          end
        end
      end
    end
    if tdata.mini and not ScriptSupportCtrl:checkScriptMini(tdata.mini) then
      return
    end
    return tdata
  end,
  loadConfigByContentV2 = function(self, content, sstype)
    if not content then
      return
    end
    if sstype then
      local content, descCfg = ScriptSupportCtrl:destroyScriptCode(content, sstype)
      if not descCfg or not descCfg.mini and not descCfg.modpacket then
        local errorlog = ""
        if descCfg and descCfg.mini then
          errorlog = "mini"
        elseif descCfg and descCfg.modpacket then
          errorlog = "modpacket"
        end
        print("SS ERROR! check desc failed! [" .. errorlog .. "] content=" .. string.sub(content, 1, ScriptSupportCtrl.descLength))
        return
      end
    end
    local tdata = self:SafeReadConfig(content)
    return tdata
  end,
  loadConfigFile = function(self, cfgpath, reportFlag, sstype)
    local content = self:readFile(cfgpath)
    self.reportFlag = reportFlag or false
    return self:loadConfigByContent(content, sstype)
  end,
  loadSettingScript = function(self, owid, sstype)
    if sstype.modpacketid ~= self.modpacketid or owid ~= self.owid then
      self.owid = owid
      self.modpacketid = sstype.modpacketid
      self.config = {}
    else
      local ret, name = self:checkLoadedType(sstype)
      if ret then
        local groups = self.config[name]
        if groups then
          return groups
        end
      end
    end
    local name = self:typeToName(sstype)
    if not name then
      print("SS ERROR! name make failed! sstype=", sstype)
      return
    end
    local path = self:getScriptFileDirPath(sstype, owid)
    local cfgpath = path and path .. "config.lua"
    if not cfgpath then
      print("SS ERROR! cfgpath make failed! path=" .. tostring(path))
      return
    end
    local tdata = self:loadConfigFile(cfgpath, true, sstype) or {}
    self.config[name] = tdata
    return tdata
  end,
  remakeScripts = function(self, sstype, cfg)
    local path = self:getScriptFileDirPath(sstype)
    if not path then
      return
    end
    for _, group in ipairs(cfg) do
      for _, info in ipairs(group) do
        if info.file then
          local content
          if info.type == ScriptSupportCtrl.scriptType.trigger then
            content = ScriptSupportCtrl:createScriptCommand(sstype, info)
          elseif info.type == ScriptSupportCtrl.scriptType.scriptedit or info.type == ScriptSupportCtrl.scriptType.pyscript then
            content = self:loadScriptContentByInfo(sstype, path, info)
          end
          if content then
            local filepath = path .. info.file
            self:writeFile(filepath, ScriptSupportCtrl:createScriptCode(content, sstype))
          end
        end
      end
    end
  end,
  saveSettingScript = function(self, owid, sstype, groups)
    local newgroups = copy_table(groups)
    local oldcfg = self:loadSettingScript(owid, sstype)
    if not oldcfg then
      return false, "not found src config"
    end
    local dirpath = self:makeScriptPath(sstype)
    if not dirpath then
      return false, "make dir failed"
    end
    for gidx, group in ipairs(newgroups) do
      local index = {}
      index.groupidx = gidx
      local ret, errorcode = self:addSettingGroup(sstype, index, group)
      if not ret then
        return false, errorcode
      end
      for infoidx, info in ipairs(group) do
        local triggerid = ScriptSupportCtrl:makeTriggerID()
        if not triggerid then
          return false, "trigger id get failed!"
        end
        info.triggerid = triggerid
        index.dataidx = infoidx
        local ret, errorcode = self:addSettingInfo(sstype, index, info, dirpath)
        if not ret then
          return false, errorcode
        end
      end
    end
    return self:writeSettingScriptConfigFile(sstype)
  end,
  loadSettingScriptContent = function(self, sstype, index)
    if not self:checkLoadedType(sstype) then
      return
    end
    local path = self:getScriptFileDirPath(sstype)
    local info = self:getSettingInfoData(sstype, index)
    if not (path and info) or not info.file then
      return
    end
    return self:loadScriptContentByInfo(sstype, path, info)
  end,
  readFile = function(self, filepath, encodeDisable)
    if not filepath then
      return
    end
    local exportLua = 0
    local oldpath = filepath
    if _G.IsServerBuild and exportLua == 2 then
      encodeDisable = true
    end
    local content
    filepath = LuaInterface:getStdioRoot() .. filepath
    local filedata = io.open(filepath, "r")
    if filedata then
      content = filedata:read("*a")
      filedata:close()
    end
    if not encodeDisable and content then
      content = ScriptSupportCtrl:decrypt(content)
    end
    if _G.IsServerBuild and exportLua == 1 then
      self:writeFile(oldpath, content, true)
    end
    return content
  end,
  writeFile = function(self, filepath, content, encodeDisable)
    if not filepath or not content then
      return false
    end
    if not encodeDisable then
      content = ScriptSupportCtrl:encrypt(content)
    end
    filepath = LuaInterface:getStdioRoot() .. filepath
    local file = io.open(filepath, "w")
    if not file then
      return false
    end
    file:write(content)
    file:close()
    return true
  end,
  loadScriptContentByInfo = function(self, sstype, path, info, encodeDisable)
    local filename = info and info.file
    if not filename then
      return
    end
    local pathend = string.sub(path, -1)
    if pathend ~= "/" and pathend ~= "\\" then
      path = path .. "/"
    end
    local content = self:readFile(path .. filename, encodeDisable)
    if not content then
      return
    end
    local descCfg
    if sstype.logic2 then
      if not info.wid then
        return
      end
      content, descCfg = GetInst("VCTriggerGenCode"):RemoveDescHeader(content, sstype, info.wid)
      info.title = descCfg.title
    else
      content, descCfg = ScriptSupportCtrl:destroyScriptCode(content, sstype)
    end
    if not descCfg or not descCfg.mini and not descCfg.modpacket then
      print("SS ERROR! check desc failed! content=" .. string.sub(content, 1, ScriptSupportCtrl.descLength))
      return
    end
    if info.type == ScriptSupportCtrl.scriptType.trigger and (not descCfg or descCfg.version ~= 0) then
      print("--- <setting> check version failed! ---", ScriptSupportCtrl.version)
      if sstype.logic2 then
        info.reload = true
        return ""
      else
        content = ScriptSupportCtrl:createScriptCommand(sstype, info)
        if content then
          local filepath = path .. filename
          self:writeFile(filepath, ScriptSupportCtrl:createScriptCode(content, sstype))
        end
      end
    end
    return content
  end,
  translateTriggerAndCreateContentByInfo = function(self, sstype, path, info)
    local filename = info and info.file
    if not filename then
      return
    end
    local pathend = string.sub(path, -1)
    if pathend ~= "/" and pathend ~= "\\" then
      path = path .. "/"
    end
    local content = self:readFile(path .. filename)
    if not content then
      return
    end
    local descCfg
    content, descCfg = ScriptSupportCtrl:destroyScriptCode(content, sstype)
    if not descCfg or not descCfg.mini and not descCfg.modpacket then
      print("SS ERROR! check desc failed! content=" .. string.sub(content, 1, ScriptSupportCtrl.descLength))
      return
    end
    DevTranslation:translateTriggerData(sstype, info)
    content = ScriptSupportCtrl:createScriptCommand(sstype, info)
    return content
  end,
  getSettingGroupNum = function(self, sstype)
    local groups = self:getSettingGroupList(sstype)
    if groups then
      return #groups
    end
    return 0
  end,
  getSettingInfoNum = function(self, sstype, index)
    local groups = self:getSettingGroupList(sstype)
    if groups then
      local groupidx = index.groupidx
      if groupidx then
        local group = groups[groupidx]
        return #group
      end
    end
    return 0
  end,
  getSettingGroupList = function(self, sstype)
    local ret, name = self:checkLoadedType(sstype)
    if not ret then
      print("== type check failed ==", name or "name failed")
      return
    end
    return self.config[name]
  end,
  getSettingGroupData = function(self, sstype, index)
    local groups = self:getSettingGroupList(sstype)
    if not groups then
      print("== groups found failed ==")
      return
    end
    local groupidx = index and index.groupidx
    return groupidx and groups[groupidx]
  end,
  getSettingInfoData = function(self, sstype, index)
    local group = self:getSettingGroupData(sstype, index)
    if not group then
      print("== group found failed ==")
      return
    end
    local dataidx = index and index.dataidx
    return dataidx and group[dataidx]
  end,
  setSettingGroupData = function(self, sstype, index, name)
    local group = self:getSettingGroupData(sstype, index)
    if not group then
      return false, "not found group"
    end
    group.groupname = name
    local ret, errorcode = self:writeSettingScriptConfigFile(sstype)
    if not ret then
      return false, errorcode
    end
    return true
  end,
  swapGroupDataByIndex = function(self, sstype, groupidx1, groupidx2)
    local groups = self:getSettingGroupList(sstype)
    if not groups then
      return false, "not found groups"
    end
    if groupidx1 < 1 or groupidx2 < 1 or groupidx1 > #groups or groupidx2 > #groups then
      return false, "groupidx error"
    end
    if groupidx1 == groupidx2 then
      return false, "groupidx1 == groupidx2"
    end
    groups[groupidx1], groups[groupidx2] = groups[groupidx2], groups[groupidx1]
    local ret, errorcode = self:writeSettingScriptConfigFile(sstype)
    if not ret then
      return false, errorcode
    end
    return true
  end,
  setSettingInfoData = function(self, sstype, index, info)
    local group = self:getSettingGroupData(sstype, index)
    if not group then
      return false, "not found group"
    end
    local dataidx = index and index.dataidx
    local oldinfo = dataidx and group[dataidx]
    info.file = nil
    if info.content then
      info.file = oldinfo and oldinfo.file
      if not info.file then
        local dirpath = self:makeScriptPath(sstype)
        local filename = dirpath and self:randomNewFileName(dirpath, info.type)
        if not filename then
          return false, "random file failed"
        end
        info.file = filename
      end
    end
    if oldinfo then
      local filename = oldinfo.file
      if filename and filename ~= info.file then
        local path = self:getScriptFileDirPath(sstype)
        if path then
          self:delScriptFile(path, filename)
        end
      end
      group[dataidx] = info
    else
      table.insert(group, info)
    end
    self:setTriggeridTo(info, group)
    return true
  end,
  writeSettingScriptDataFile = function(self, filepath, content)
    content = content or "-- no data"
    return self:writeFile(filepath, content)
  end,
  makeCodeForConfigV2 = function(self, groups, sstype)
    local groups = copy_table(groups)
    local fieldType = defCode.fieldType
    for _, gdata in ipairs(groups) do
      gdata.groupname = gdata.groupname or "groupname xxx"
      for _, info in ipairs(gdata) do
        for key, val in pairs(info) do
          if fieldType[key] == nil then
            info[key] = nil
          end
        end
      end
    end
    local ret, val = ScriptSupportCtrl:dataToCode(groups)
    if not ret then
      assert(false)
    end
    local content = defCode.Desc
    content = content .. "return "
    content = content .. (val or "")
    content = ScriptSupportCtrl:createScriptCode(content, sstype)
    return content
  end,
  writeSettingScriptConfigFile = function(self, sstype)
    local groups = self:getSettingGroupList(sstype)
    if not groups then
      return false, "write config failed - get groups failed"
    end
    local code = self:makeCodeForConfigV2(groups, sstype)
    local path = self:getScriptFileDirPath(sstype)
    if not path then
      return false, "write config failed - get path failed"
    end
    local filepath = path .. "config.lua"
    if not self:writeFile(filepath, code) then
      return false, "write config failed - filepath=" .. filepath
    end
    return true
  end,
  saveSettingScriptContent = function(self, sstype, index, content)
    local info = self:getSettingInfoData(sstype, index)
    if not info or not info.file then
      return false, "not found scriptdata"
    end
    local path = self:getScriptFileDirPath(sstype)
    local filepath = path .. info.file
    if not self:writeSettingScriptDataFile(filepath, content) then
      return false, "write config failed"
    end
    return true
  end,
  saveSettingScriptTitle = function(self, sstype, index, title)
    local info = self:getSettingInfoData(sstype, index)
    if not info then
      return false, "not found scriptdata"
    end
    info.title = title
    return self:writeSettingScriptConfigFile(sstype)
  end,
  saveSettingScriptData = function(self, sstype, index, info)
    local ret, errorcode = self:setSettingInfoData(sstype, index, info)
    if not ret then
      return false, errorcode
    end
    local ret, errorcode = self:writeSettingScriptConfigFile(sstype)
    if not ret then
      return false, errorcode
    end
    local path = self:getScriptFileDirPath(sstype)
    local filename = info.file
    if path and filename then
      local filepath = path .. filename
      local content = info.content
      if content then
        if not self:writeSettingScriptDataFile(filepath, content) then
          return false, "write scriptdata failed"
        end
      else
        info.file = nil
        self:delScriptFile(path, filename)
      end
    end
    return true
  end,
  addSettingGroup = function(self, sstype, index, group, savecfg)
    local newgroup = {
      groupname = group and group.groupname or "new group~"
    }
    local groups = self:getSettingGroupList(sstype)
    if not groups then
      return false, "not found groups"
    end
    local groupidx = index and index.groupidx
    if groupidx and groups[groupidx] then
      table.insert(groups, groupidx, newgroup)
    else
      table.insert(groups, newgroup)
      local dataidx = index and index.dataidx
      index = {
        groupidx = #groups,
        dataidx = dataidx
      }
    end
    if savecfg then
      local dirpath = self:makeScriptPath(sstype)
      if not dirpath then
        return false, "make dir failed"
      end
      local ret, errorcode = self:writeSettingScriptConfigFile(sstype)
      if not ret then
        return false, errorcode
      end
    end
    return true, index
  end,
  addSettingInfo = function(self, sstype, index, info, dirpath)
    local group = self:getSettingGroupData(sstype, index)
    if not group then
      return false, "not found group"
    end
    info.file = nil
    local dataidx = index and index.dataidx
    local oldinfo = dataidx and group[dataidx]
    if oldinfo then
      table.insert(group, dataidx, info)
    else
      table.insert(group, info)
    end
    self:setTriggeridTo(info, group)
    return self:saveSettingInfo(sstype, index, dirpath)
  end,
  addSettingScript = function(self, sstype, index, info)
    local group = self:getSettingGroupData(sstype, index)
    if not group then
      local ret, idx = self:addSettingGroup(sstype, index)
      if not ret then
        return false, idx
      else
        index = idx
      end
    end
    info.content = info.content or ""
    if sstype.scripttype == ScriptSupportCtrl.scriptType.scriptedit then
      if not self.luaScriptSample then
        local healthTip = GetS(10647)
        if healthTip then
          healthTip = "--{{ " .. healthTip .. " }}\n"
        else
          healthTip = ""
        end
        self.luaScriptSample = defCode.luaScriptSample1 .. healthTip .. defCode.luaScriptSample2
      end
      if info and info.iscopy == true then
      else
        info.content = info.content .. self.luaScriptSample
      end
    elseif sstype.scripttype == ScriptSupportCtrl.scriptType.pyscript then
      if not self.pyScriptSample then
        self.pyScriptSample = defCode.pyScriptSample
      end
      info.content = info.content .. self.pyScriptSample
    end
    local ret, errorcode = self:addSettingInfo(sstype, index, info)
    if not ret then
      return false, errorcode
    end
    return self:writeSettingScriptConfigFile(sstype)
  end,
  saveSettingInfo = function(self, sstype, index, dirpath)
    dirpath = dirpath or self:makeScriptPath(sstype)
    if not dirpath then
      return false, "get dirpath failed"
    end
    local info = self:getSettingInfoData(sstype, index)
    if not info then
      return false, "not found scriptdata"
    end
    if info.content then
      if not info.file then
        local filename = self:randomNewFileName(dirpath, info.type)
        if not filename then
          return false, "random file failed"
        end
        info.file = filename
      end
      local filepath = dirpath .. info.file
      if not self:writeSettingScriptDataFile(filepath, info.content) then
        return false, "write content failed"
      end
    else
      local filename = info.file
      if filename then
        info.file = nil
        self:delScriptFile(dirpath, filename)
      end
    end
    return true
  end,
  removeSettingConfig = function(self, sstype)
    local groups = self:getSettingGroupList(sstype)
    if not groups then
      return false, "not found groups"
    end
    local path = self:getScriptFileDirPath(sstype)
    if not path then
      return false, "can not get dirpath"
    end
    self:cleanAllTriggeridTo()
    for _, group in ipairs(groups) do
      for _, info in ipairs(group) do
        local filename = info.file
        if filename then
          self:delScriptFile(path, filename)
        end
      end
    end
    local name = self:typeToName(sstype)
    self.config[name] = {}
    return self:writeSettingScriptConfigFile(sstype)
  end,
  removeSettingGroup = function(self, sstype, index)
    local group = self:getSettingGroupData(sstype, index)
    if not group then
      return false, "not found group"
    end
    local path = self:getScriptFileDirPath(sstype)
    if not path then
      return false, "can not get dirpath"
    end
    for _, info in ipairs(group) do
      if SSMgrAd and info.triggerid then
        SSMgrAd:setTriggerAdvInfo(sstype, info.triggerid, false)
      end
      self:clearTriggeridTo(info)
      local filename = info.file
      if filename then
        self:delScriptFile(path, filename)
      end
    end
    local groups = self:getSettingGroupList(sstype)
    table.remove(groups, index.groupidx)
    return self:writeSettingScriptConfigFile(sstype)
  end,
  removeSettingScript = function(self, sstype, index, isMove)
    local info = self:getSettingInfoData(sstype, index)
    if not info then
      return false, "not found scriptdata"
    end
    local path = self:getScriptFileDirPath(sstype)
    if not path then
      return false, "can not get dirpath"
    end
    if SSMgrAd and info.triggerid then
      SSMgrAd:setTriggerAdvInfo(sstype, info.triggerid, false)
    end
    if not isMove then
      self:clearTriggeridTo(info)
    end
    local filename = info.file
    if filename then
      self:delScriptFile(path, filename)
    end
    local group = self:getSettingGroupData(sstype, index)
    table.remove(group, index.dataidx)
    return self:writeSettingScriptConfigFile(sstype)
  end,
  importSettingScript = function(self, dirsrc, dirdst)
    self:copySettingScript(dirsrc, dirdst, true, false)
  end,
  exportSettingScript = function(self, dirsrc, dirdst)
    return self:copySettingScript(dirsrc, dirdst, false, true)
  end,
  copySettingScript = function(self, dirsrc, dirdst, readEncodeDisable, writeEncodeDisable)
    if not ScriptSupportCtrl:checkDirectoryExist(dirdst) then
      ScriptSupportCtrl:createDirectory(dirdst)
    end
    local cfgpathsrc = dirsrc .. "config.lua"
    local cfgpathdst = dirdst .. "config.lua"
    local content = self:readFile(cfgpathsrc, readEncodeDisable)
    if not content then
      print("<copySettingScript> load failed!!!", cfgpathsrc)
      return false
    end
    if not self:writeFile(cfgpathdst, content, writeEncodeDisable) then
      print("<copySettingScript> write failed!!!", cfgpathdst)
      return false
    end
    local groups = self:loadConfigByContent(content)
    if not groups then
      print("<copySettingScript> parse failed!!!", cfgpathsrc)
      return false
    end
    local ret = true
    for gidx, group in ipairs(groups) do
      for didx, info in ipairs(group) do
        local filename = info.file
        if filename then
          local filepathsrc = dirsrc .. filename
          local filepathdst = dirdst .. filename
          local content = self:readFile(filepathsrc, readEncodeDisable)
          if not content then
            print("<copySettingScript> info read failed!!!", filepathsrc, info)
            ret = false
          elseif not self:writeFile(filepathdst, content, writeEncodeDisable) then
            print("<copySettingScript> info write failed!!!", filepathdst, info)
            ret = false
          end
        end
      end
    end
    return ret
  end,
  Callback_TriggerSet = function(self, triggerid, info)
    if self.reportFlag and ScriptSupportReport then
      ScriptSupportReport:SetScriptData(triggerid, info)
    end
  end,
  Callback_TriggerDel = function(self, triggerid, info)
    if self.reportFlag and ScriptSupportReport then
      ScriptSupportReport:DelScriptData(triggerid)
    end
  end,
  SetReportFlag = function(self, flage)
    self.reportFlag = flage
  end,
  translateTriggerAndCreateContentByInfoEx = function(self, sstype, path, info, transinfo)
    local filename = info and info.file
    if not filename then
      return
    end
    local pathend = string.sub(path, -1)
    if pathend ~= "/" and pathend ~= "\\" then
      path = path .. "/"
    end
    local content = self:readFile(path .. filename)
    if not content then
      return
    end
    local descCfg
    content, descCfg = ScriptSupportCtrl:destroyScriptCode(content, sstype)
    if not descCfg or not descCfg.mini and not descCfg.modpacket then
      print("SS ERROR! check desc failed! content=" .. string.sub(content, 1, ScriptSupportCtrl.descLength))
      return
    end
    if transinfo and transinfo.title then
      info.title = transinfo.title
    end
    local replaceText
    
    function replaceText(tab1, tab2)
      for k, v in pairs(tab1) do
        if type(v) ~= type(tab2[k]) then
          print("error type fail ", tab1, tab2)
          return
        end
        if type(v) == "table" then
          replaceText(v, tab2[k])
        else
          local key = "###222@@@111#333###"
          local orgStr = DefMgr:filterString(tab2[k])
          local flg = false
          local tmpVal = v
          while true do
            local pos1, pos2 = string.find(tmpVal, key, 1, true)
            if pos1 and pos2 then
              flg = true
              tmpVal = string.sub(tmpVal, 1, pos1 - 1) .. orgStr .. string.sub(tmpVal, pos2 + 1)
            else
              break
            end
          end
          if flg then
            tab2[k] = tmpVal
          end
        end
      end
    end
    
    if transinfo and transinfo.action and info.action then
      replaceText(transinfo.action, info.action)
    end
    content = ScriptSupportCtrl:createScriptCommand(sstype, info)
    return content
  end,
  SafeReadConfig = function(self, content)
    local tdata = {}
    local func = assert(loadstring(content))
    if func then
      local t = {}
      setfenv(func, t)
      local ok, data = pcall(func)
      if ok and type(data) == "table" then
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
        local info = {
          owid = WorldMgr and WorldMgr:getFromWorldID() or nil,
          msg = data or ""
        }
        if GetInst("ReportGameLuaErrManager") and info.owid then
          local erstr = table2json(info)
          GetInst("ReportGameLuaErrManager"):AddErrToCache(erstr)
        end
      end
    end
    return tdata
  end
}
ScriptSupportSetting:constructor()
