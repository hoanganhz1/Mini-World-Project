local VisualCodeDebugData = {}

function VisualCodeDebugData:ClearData()
  self.m_CanvesData = {}
  self.m_curid = 0
end

function VisualCodeDebugData:ClearRunData()
  self.m_triggerinfo = {}
  self.m_breakpoint = {}
end

function VisualCodeDebugData:GetVCScriptDirPath(owid, info)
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

function VisualCodeDebugData:InitData()
  local owid = ScriptSupportCtrl:getCurOwid()
  owid = tonumber(owid)
  if not owid then
    return
  end
  if self.m_curid == owid then
    return
  end
  self.m_curid = owid
  self:ClearData()
  local dirpath = self:GetVCScriptDirPath(owid)
  local findlist = ScriptSupportCtrl:findFromDir(dirpath)
  if not findlist then
    return
  end
  for _, findinfo in ipairs(findlist) do
    if findinfo.isdir then
      local dirname = findinfo.name
      local path = dirpath .. dirname .. "/workspace/"
      local dirlist = ScriptSupportCtrl:findFromDir(path)
      if dirlist then
        for _, finddirinfo in ipairs(dirlist) do
          if finddirinfo.isdir then
            local fullpath = path .. finddirinfo.name
            local outlist = ScriptSupportCtrl:findFromDir(fullpath)
            if outlist then
              for ix, fileinfo in ipairs(outlist) do
                if fileinfo.name == "workspace.db" then
                  local content = GetInst("VCBlockMgr"):ReadFile(fullpath .. "/" .. fileinfo.name)
                  local data = json2table(content)
                  self:ParseBlockInfo(data)
                end
              end
            end
          end
        end
      end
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
      local dirlist = ScriptSupportCtrl:findFromDir(path)
      if dirlist then
        for _, finddirinfo in ipairs(dirlist) do
          if finddirinfo.isdir then
            local fullpath = path .. finddirinfo.name
            local outlist = ScriptSupportCtrl:findFromDir(fullpath)
            if outlist then
              for ix, fileinfo in ipairs(outlist) do
                if fileinfo.name == "workspace.db" then
                  local content = GetInst("VCBlockMgr"):ReadFile(fullpath .. "/" .. fileinfo.name)
                  local data = json2table(content)
                  self:ParseBlockInfo(data)
                end
              end
            end
          end
        end
      end
    end
  end
end

function VisualCodeDebugData:ParseBlockInfo(data)
  if not data or not next(data) then
    return
  end
  if data.id then
    local workspace = ClassList.VCWorkSpace.new({})
    workspace:SetId(data.id)
    workspace:LoadTopBlockDB(data.topBlockDB)
    self.m_CanvesData[data.id] = workspace
  end
end

function VisualCodeDebugData:GetBlockInfo(vcgid, id)
  if not vcgid or not id then
    return
  end
  if self.m_CanvesData[vcgid] then
    return self.m_CanvesData[vcgid]:GetBlockById(id)
  end
end

function VisualCodeDebugData:GetCanves(vcgid)
  if not vcgid then
    return
  end
  if self.m_CanvesData[vcgid] then
    return self.m_CanvesData[vcgid]
  end
end

function VisualCodeDebugData:setCurTrigger(info)
  self.m_triggerinfo = info
  return self:setBreakInfo(info)
end

function VisualCodeDebugData:setBreakInfo(info)
  local ret, actorid, wsid = self:IsBreakPoint(info.vcsid, info.paramid)
  if ret then
    if GetInst("MiniUIManager"):IsShown("VisualCodeMainViewAutoGen") then
      GetInst("VisualCodeInterface"):SwitchOpenStatus(true)
    end
    local param = GetInst("VisualCodeInfoManager"):ActorID2BlockPram(actorid)
    GetInst("VisualCodeInterface"):ChangeActor(param)
    GetInst("BlockRefsMgr"):ChangeActor(param)
    return 1
  end
  return 0
end

function VisualCodeDebugData:AddBreakPoint(actorid, vcgid, vsgid, id)
  if not vcgid or not vsgid then
    return
  end
  if not self.m_breakpoint[actorid] then
    self.m_breakpoint[actorid] = {}
  end
  if not self.m_breakpoint[actorid][vcgid] then
    self.m_breakpoint[actorid][vcgid] = {}
  end
  if not self.m_breakpoint[actorid][vcgid][vsgid] then
    self.m_breakpoint[actorid][vcgid][vsgid] = {}
  end
  if vsgid and not id then
    self.m_breakpoint[actorid][vcgid][vsgid] = {begin = 1}
  elseif id then
    self.m_breakpoint[actorid][vcgid][vsgid][id] = 1
  end
end

function VisualCodeDebugData:RemoveBreakPoint(actorid, vcgid, vsgid, id)
  if not self.m_breakpoint[actorid] then
    return
  end
  if not self.m_breakpoint[actorid][vcgid] then
    return
  end
  if not self.m_breakpoint[actorid][vcgid][vsgid] then
    return
  end
  if vsgid and not id then
    self.m_breakpoint[actorid][vcgid][vsgid] = {begin = 0}
  elseif id then
    self.m_breakpoint[actorid][vcgid][vsgid][id] = nil
  end
end

function VisualCodeDebugData:IsBreakPoint(vcsid, id)
  for actorid, info in pairs(self.m_breakpoint) do
    for k, v in pairs(info) do
      if v[vcsid] then
        if vcsid and not id then
          return v[vcsid].begin == 1, actorid, k
        elseif id then
          return v[vcsid][id] == 1, actorid, k
        end
      end
    end
  end
  return false
end

_G.VisualCodeDebugData = VisualCodeDebugData
VisualCodeDebugData:ClearRunData()
