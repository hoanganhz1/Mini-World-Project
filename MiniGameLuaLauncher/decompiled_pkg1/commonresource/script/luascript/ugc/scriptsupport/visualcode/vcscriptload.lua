_G.VCScriptLoad = {}
VCScriptLoad.def = {
  Globel = 1,
  UI = 2,
  ModPack = 3
}

function VCScriptLoad:LoadVCScript(owid)
  if type(owid) ~= "number" then
    return
  end
  self.reload = {
    false,
    false,
    false
  }
  self.isreloaded = {
    false,
    false,
    {}
  }
  self:LoadGameVCScript(owid)
  self:LoadUIVCScript(owid)
end

function VCScriptLoad:LoadGameVCScript(owid)
  local dirpath = self:GetVCScriptDirPath(owid)
  local findlist = ScriptSupportCtrl:findFromDir(dirpath)
  if not findlist then
    return
  end
  local loadidx = self.def.Globel
  local actorlist = {}
  for _, findinfo in ipairs(findlist) do
    if findinfo.isdir then
      local dirname = findinfo.name
      local path = dirpath .. dirname .. "/workspace/"
      local actor = {}
      actor.actorid = dirname
      actor.rootdir = ""
      actor.workspaces = {}
      local dirlist = ScriptSupportCtrl:findFromDir(path)
      if dirlist then
        for _, finddirinfo in ipairs(dirlist) do
          if finddirinfo.isdir then
            local sstype = ScriptSupportSetting:nameToType(dirname)
            local fullpath = path .. finddirinfo.name
            self:LoadVCScriptDir(owid, dirname, fullpath, sstype, loadidx)
            if self.reload[loadidx] then
              self.reload[loadidx] = false
              actor.sstype = sstype
              table.insert(actor.workspaces, finddirinfo.name)
            end
          end
        end
      end
      if #actor.workspaces > 0 then
        table.insert(actorlist, actor)
      end
    end
  end
  if not self.isreloaded[loadidx] and 0 < #actorlist and self:ReloadVCScript(owid, actorlist) then
    self.isreloaded[loadidx] = true
    self:LoadGameVCScript(owid)
  end
end

function VCScriptLoad:LoadUIVCScript(owid)
  local dirpath = self:GetVCScriptDirPath(owid, {isui = true})
  local findlist = ScriptSupportCtrl:findFromDir(dirpath)
  if not findlist then
    return
  end
  local loadidx = self.def.UI
  local actorlist = {}
  for _, findinfo in ipairs(findlist) do
    if findinfo.isdir then
      local dirname = findinfo.name
      local vcdirname = "coustomui_coustomuiid_" .. dirname .. "_type_2"
      local path = dirpath .. dirname .. "/visualcode/actor/" .. vcdirname .. "/workspace/"
      local actor = {}
      actor.actorid = vcdirname
      actor.rootdir = "customui/userdefault/" .. dirname
      actor.workspaces = {}
      local dirlist = ScriptSupportCtrl:findFromDir(path)
      if dirlist then
        for _, finddirinfo in ipairs(dirlist) do
          if finddirinfo.isdir then
            local sstype = ScriptSupportSetting:nameToType(vcdirname)
            if not sstype.require then
              sstype.require = {}
            end
            sstype.require.coustomuiid = dirname
            local fullpath = path .. finddirinfo.name
            self:LoadVCScriptDir(owid, vcdirname, fullpath, sstype, loadidx)
            if self.reload[loadidx] then
              self.reload[loadidx] = false
              actor.sstype = sstype
              table.insert(actor.workspaces, finddirinfo.name)
            end
          end
        end
      end
      if #actor.workspaces > 0 then
        table.insert(actorlist, actor)
      end
    end
  end
  if not self.isreloaded[loadidx] and 0 < #actorlist and self:ReloadVCScript(owid, actorlist) then
    self.isreloaded[loadidx] = true
    self:LoadUIVCScript(owid)
  end
end

function VCScriptLoad:LoadModPackVCScript(owid, sstype, sstype_origin)
  if type(sstype) ~= "table" or type(sstype_origin) ~= "table" then
    return
  end
  local dirpath = self:GetVCScriptDirPath(owid, {
    modpacketid = sstype.modpacketid
  })
  local findlist = ScriptSupportCtrl:findFromDir(dirpath)
  if not findlist then
    return
  end
  sstype.scripttype = ScriptSupportCtrl.scriptType.trigger
  sstype_origin.scripttype = ScriptSupportCtrl.scriptType.trigger
  local dirname = ScriptSupportSetting:typeToName(sstype_origin)
  local path = dirpath .. sstype.modpacketid .. "_" .. dirname .. "/workspace/"
  if not GetInst("UgcFileSystem"):IsDirExisted(path) then
    path = dirpath .. "p_" .. dirname .. "/workspace/"
  end
  local loadidx = self.def.ModPack
  local actorlist = {}
  local actor = {}
  actor.actorid = dirname
  actor.rootdir = "modpkg/user_1_" .. sstype.modpacketid
  actor.workspaces = {}
  local dirlist = ScriptSupportCtrl:findFromDir(path)
  if dirlist then
    for _, finddirinfo in ipairs(dirlist) do
      if finddirinfo.isdir then
        local fullpath = path .. finddirinfo.name
        self:LoadVCScriptDir(owid, dirname, fullpath, sstype, loadidx)
        if self.reload[loadidx] then
          self.reload[loadidx] = false
          actor.sstype = sstype
          table.insert(actor.workspaces, finddirinfo.name)
        end
      end
    end
  end
  if #actor.workspaces > 0 then
    table.insert(actorlist, actor)
    if not self.isreloaded[loadidx][sstype.modpacketid] and self:ReloadVCScript(owid, actorlist) then
      self.isreloaded[loadidx][sstype.modpacketid] = true
      self:LoadModPackVCScript(owid, sstype, sstype_origin)
    end
  end
end

function VCScriptLoad:GetVCScriptDirPath(owid, info)
  local mapdir = "data/w" .. tostring(owid)
  if not info then
    return mapdir .. "/visualcode/actor/"
  elseif info.isui then
    return mapdir .. "/customui/userdefault/"
  elseif info.modpacketid then
    mapdir = ""
    local modpacketid = info.modpacketid
    if not owid then
      if modpacketid then
        local moddesc = ModMgr and ModMgr:getModDescByUUID(modpacketid)
        if moddesc then
          mapdir = moddesc.rootDir .. "/"
        end
      end
    elseif not modpacketid then
      if AccountManager and AccountManager.getSpecialType and 1 == AccountManager:getSpecialType() then
        mapdir = "data/homegarden/homegarden_map/w" .. tostring(owid) .. "/"
      else
        mapdir = "data/w" .. tostring(owid) .. "/"
      end
    else
      local moddesc = ModMgr and ModMgr:getMapModDescByUUID(modpacketid)
      if moddesc then
        mapdir = moddesc.rootDir .. "/"
      end
    end
    return mapdir .. "/visualcode/actor/"
  end
  return ""
end

function VCScriptLoad:LoadVCScriptDir(wid, dirname, dirpath, sstype, loadidx)
  sstype = sstype or ScriptSupportSetting:nameToType(dirname)
  if not sstype or not next(sstype) then
    print("VCScriptLoad ERROR! load script data failed! dirname=" .. tostring(dirname))
    return
  end
  sstype.logic2 = true
  local info = {}
  info.toggle = true
  info.loadidx = loadidx
  info.scripttype = sstype.scripttype
  info.type = sstype.scripttype
  info.file = "script.lua"
  info.wid = wid
  self:LoadVCScriptInfo(sstype, dirpath, info)
end

function VCScriptLoad:CheckDebugMode()
  local debug = false
  if zmqMgr_ and zmqMgr_.IsDevelopRoom and zmqMgr_:IsDevelopRoom() then
    debug = true
  elseif ns_SRR and ns_SRR.cloud_mode == 1 then
    debug = false
  else
    debug = ScriptSupportDebug:getDebugOnOff()
    if debug and (not (AccountManager and WorldMgr) or AccountManager:getUin() ~= WorldMgr:getWorldOwnerUin()) then
      debug = false
    end
  end
  return debug
end

function VCScriptLoad:LoadVCScriptInfo(sstype, dirpath, info)
  local scripttype = info.scripttype
  local debug = self:CheckDebugMode()
  if debug then
    local filePath = dirpath .. "/script_debug.lua"
    if gFunc_isStdioFileExist(filePath) then
      info.file = "script_debug.lua"
    end
  else
    info.file = "script.lua"
  end
  local encodeDisable = not ScriptSupportCtrl:getEncryptionFlag()
  local content = ScriptSupportSetting:loadScriptContentByInfo(sstype, dirpath, info, encodeDisable)
  if info.reload then
    self.reload[info.loadidx] = true
  end
  if not content or string.len(content) == 0 then
    return
  end
  if debug then
    local projectjson = GetInst("VCBlockMgr"):ReadFile(dirpath .. "/workspace.db")
    if projectjson and projectjson ~= "" then
      ScriptSupportDebug:setBlockInfo(json2table(projectjson))
    end
  end
  local title = info.title or ""
  local reqkey, reqval
  if ScriptSupportCtrl:checkLocalMainType(sstype.name) or sstype.name == "coustomui" then
    reqkey, reqval = next(sstype.require or {})
  end
  scriptsupport.push_ss_pushscript(scripttype, content, title, reqkey, reqval, sstype.modpacketid)
end

function VCScriptLoad:ReloadVCScript(owid, actorlist)
  local uin = AccountManager:getUin()
  if uin <= 0 then
    return false
  end
  return GetInst("VCActorMgr"):ForceGenActorsCode(owid, uin, actorlist)
end

function VCScriptLoad:ExportScript(owid, dstdir)
  local function exportfile(path, dirname)
    local dirlist = ScriptSupportCtrl:findFromDir(path)
    
    if dirlist then
      for _, finddirinfo in ipairs(dirlist) do
        if finddirinfo.isdir then
          local fullpath = path .. finddirinfo.name
          local outdir = dstdir .. "/" .. dirname .. "/" .. finddirinfo.name .. "/"
          local outlist = ScriptSupportCtrl:findFromDir(fullpath)
          if outlist then
            for ix, findinfo in ipairs(outlist) do
              local filename = findinfo.name
              local dirsrc = fullpath .. "/" .. filename
              local dirdst = outdir .. "/" .. filename
              local content = ""
              if string.find(filename, ".lua") then
                content = ScriptSupportSetting:readFile(dirsrc)
              else
                content = GetInst("VCBlockMgr"):ReadFile(dirsrc)
              end
              if content and content ~= "" then
                if ix == 1 and not GetInst("UgcFileSystem"):IsDirExisted(outdir) then
                  GetInst("UgcFileSystem"):MakeDir(outdir)
                end
                ScriptSupportSetting:writeFile(dirdst, content, true)
              end
            end
          end
        end
      end
    end
  end
  
  local dirpath = self:GetVCScriptDirPath(owid)
  local findlist = ScriptSupportCtrl:findFromDir(dirpath)
  if not findlist then
    return
  end
  for _, findinfo in ipairs(findlist) do
    if findinfo.isdir then
      local dirname = findinfo.name
      local path = dirpath .. dirname .. "/workspace/"
      exportfile(path, dirname)
    end
  end
  dirpath = self:GetVCScriptDirPath(owid, {isui = true})
  findlist = ScriptSupportCtrl:findFromDir(dirpath)
  if not findlist then
    return
  end
  for _, findinfo in ipairs(findlist) do
    if findinfo.isdir then
      local dirname = findinfo.name
      local vcdirname = "coustomui_coustomuiid_" .. dirname .. "_type_2"
      local path = dirpath .. dirname .. "/visualcode/actor/" .. vcdirname .. "/workspace/"
      exportfile(path, dirname)
    end
  end
  dirpath = "data/w" .. owid .. "/modpkg/"
  findlist = ScriptSupportCtrl:findFromDir(dirpath)
  if not findlist then
    return
  end
  for _, findinfo in ipairs(findlist) do
    if findinfo.isdir then
      local dirname = findinfo.name
      local tmlist = ScriptSupportCtrl:findFromDir(dirpath .. dirname .. "/visualcode/actor/")
      for i = 1, #tmlist do
        if tmlist[i].isdir then
          local path = dirpath .. dirname .. "/visualcode/actor/" .. tmlist[i].name .. "/workspace/"
          exportfile(path, dirname)
        end
      end
    end
  end
  local vcBlockMgr = GetInst("VCBlockMgr")
  local UgcFileSystem = GetInst("UgcFileSystem")
  local exportDbFile
  
  function exportDbFile(path)
    local findlist = ScriptSupportCtrl:findFromDir(path)
    if not findlist then
      return
    end
    for _, findinfo in ipairs(findlist) do
      if not findinfo.isdir then
        if string.find(findinfo.name, ".db") then
          local target = path .. findinfo.name
          local contant = vcBlockMgr:ReadFile(target)
          UgcFileSystem:SaveFile(string.gsub(target, "data/w" .. owid, dstdir), contant)
        end
      else
        exportDbFile(path .. findinfo.name .. "/")
      end
    end
  end
  
  dirpath = "data/w" .. owid .. "/visualcode/"
  exportDbFile(dirpath)
  dirpath = "data/w" .. owid .. "/customui/"
  exportDbFile(dirpath)
end
