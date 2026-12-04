if not SSClassVar then
  assert(false)
  return
end
if not SSClassIO then
  assert(false)
  return
end
if not SSClassResource then
  assert(false)
  return
end
_G.SSClassPluginAllocate = SSClassResource:Class()
SSClassPluginAllocate.__index = SSClassPluginAllocate
SSClassPluginAllocate.modtype_idx = {
  block = {
    checkdef = function(id)
      local def = DefMgr and DefMgr:getBlockDef(id, false)
      return def and def.CopyID <= 0
    end
  },
  actor = {
    checkdef = function(id)
      local def = DefMgr and DefMgr:getMonsterDef(id, false)
      return def and def.CopyID <= 0
    end
  },
  item = {
    checkdef = function(id)
      local def = DefMgr and DefMgr:getItemDef(id, false)
      return def and def.CopyID <= 0
    end
  },
  craft = {
    checkdef = function(id)
      local def = DefMgr and DefMgr:getCraftingDef(id, false)
      return def and def.CopyID <= 0
    end
  },
  furnace = {
    checkdef = function(id)
      local def = DefMgr and DefMgr:getFurnaceDef(id)
      return def and def.CopyID <= 0
    end
  },
  plot = {
    checkdef = function(id)
      local def = DefMgr and DefMgr:getPlotDef(id)
      return def and def.CopyID and def.CopyID <= 0
    end
  },
  status = {
    checkdef = function(id)
      if not DefMgr then
        return nil
      end
      if not DefMgr:isCustomStatus(id) then
        id = id * 1000 + 1
      end
      local def = DefMgr:getStatusDef(id)
      return def and def.CopyID <= 0
    end,
    checkdef_ui = function(fullid)
      if not DefMgr then
        return nil
      end
      if DefMgr:isCustomStatus(fullid) then
        fullid = math.floor(fullid * 0.001)
      end
      local def = DefMgr:getStatusDef(fullid)
      return def and def.CopyID <= 0
    end
  }
}
SSClassPluginAllocate.modpacket = nil
SSClassPluginAllocate.current = nil
SSClassPluginAllocate.modpacketActivePlugins = nil
SSClassPluginAllocate.origin2current = nil
SSClassPluginAllocate.current2origin = nil

function SSClassPluginAllocate:Instance()
  local ins = SSClassResource.Instance(self)
  ins.current = {}
  ins.modpacketActivePlugins = {}
  ins.modpacket = {}
  ins.origin2current_active = {}
  ins.current2origin_active = {}
  return ins
end

function SSClassPluginAllocate:InitData()
  self.current = {}
  self.modpacketActivePlugins = {}
  self.modpacket = {}
  self.origin2current = {}
  self.current2origin = {}
  self.origin2current_active = {}
  self.current2origin_active = {}
end

function SSClassPluginAllocate:Clean()
  SSClassResource.Clean(self)
end

function SSClassPluginAllocate:SetCurrentPluginAllocate(pluginAllocate, activeMods)
  self.current = pluginAllocate or {}
  self.modpacketActivePlugins = activeMods or {}
end

function SSClassPluginAllocate:LoadOriginPluginAllocateForModPacket(owid, modpacketid)
  local dirpath = ScriptSupportSetting:getMapDirPath(owid, modpacketid)
  if not dirpath then
    print("SS ERROR! modpacket path failed! owid=" .. tostring(owid) .. ", modpacketid=" .. tostring(modpacketid))
    return false
  end
  local filepath = dirpath .. "ss/originid.data"
  local origininfo = SSClassIO:ReadFile(filepath)
  if type(origininfo) ~= "table" then
    return true
  end
  local uuid = origininfo.uuid
  if uuid ~= modpacketid then
    print("SS ERROR! modpacket origin info error! owid=" .. tostring(owid) .. ", modpacketid=" .. tostring(modpacketid) .. ", origininfo=", origininfo)
    return false
  end
  self.modpacket[modpacketid] = origininfo
  self:UpdatePluginAllocate(modpacketid, origininfo)
  return true
end

function SSClassPluginAllocate:UpdatePluginAllocate(modpacketid, origininfo)
  local activeMods = self.modpacketActivePlugins[modpacketid]
  local origin2current_modpacket, current2origin_modpacket = {}, {}
  local origin2current_modpacket_active, current2origin_modpacket_active = {}, {}
  for plugintype, _ in pairs(self.modtype_idx) do
    local curAllocates = self.current[plugintype]
    local activeModIds = activeMods and activeMods[plugintype]
    local author = origininfo.author
    local uuid = origininfo.uuid
    local originids = origininfo.ids and origininfo.ids[plugintype] or {}
    local origin2current_cell = origin2current_modpacket[plugintype] or {}
    local current2origin_cell = current2origin_modpacket[plugintype] or {}
    local origin2current_cell_active = origin2current_modpacket_active[plugintype] or {}
    local current2origin_cell_active = current2origin_modpacket_active[plugintype] or {}
    for originPluginid, englishname in pairs(originids) do
      local sskey = author .. uuid .. englishname
      local curPluginid = curAllocates and curAllocates[sskey]
      if curPluginid then
        origin2current_cell[originPluginid] = curPluginid
        current2origin_cell[curPluginid] = originPluginid
        local activeFlag = activeModIds and activeModIds[curPluginid]
        if activeFlag then
          origin2current_cell_active[originPluginid] = curPluginid
          current2origin_cell_active[curPluginid] = originPluginid
        end
        if plugintype == "block" then
          origin2current_modpacket.item = origin2current_modpacket.item or {}
          current2origin_modpacket.item = current2origin_modpacket.item or {}
          origin2current_modpacket.item[originPluginid] = curPluginid
          current2origin_modpacket.item[curPluginid] = originPluginid
          if activeFlag then
            origin2current_modpacket_active.item = origin2current_modpacket_active.item or {}
            current2origin_modpacket_active.item = current2origin_modpacket_active.item or {}
            origin2current_modpacket_active.item[originPluginid] = curPluginid
            current2origin_modpacket_active.item[curPluginid] = originPluginid
          end
        elseif plugintype == "actor" then
          local curAllocates_item = self.current.item
          local curPluginid_item = curAllocates_item and curAllocates_item[sskey]
          if curPluginid_item then
            origin2current_modpacket.item = origin2current_modpacket.item or {}
            current2origin_modpacket.item = current2origin_modpacket.item or {}
            origin2current_modpacket.item[curPluginid_item] = curPluginid_item
            current2origin_modpacket.item[curPluginid_item] = curPluginid_item
            if activeFlag then
              origin2current_modpacket_active.item = origin2current_modpacket_active.item or {}
              current2origin_modpacket_active.item = current2origin_modpacket_active.item or {}
              origin2current_modpacket_active.item[curPluginid_item] = curPluginid_item
              current2origin_modpacket_active.item[curPluginid_item] = curPluginid_item
            end
          end
        end
      end
    end
    origin2current_modpacket[plugintype] = origin2current_cell
    current2origin_modpacket[plugintype] = current2origin_cell
    origin2current_modpacket_active[plugintype] = origin2current_cell_active
    current2origin_modpacket_active[plugintype] = current2origin_cell_active
  end
  self.origin2current[modpacketid] = origin2current_modpacket
  self.current2origin[modpacketid] = current2origin_modpacket
  self.origin2current_active[modpacketid] = origin2current_modpacket_active
  self.current2origin_active[modpacketid] = current2origin_modpacket_active
end

function SSClassPluginAllocate:TransfomOrigin2Current(modpacketid, plugintype, pluginid, editorFlag)
  if not modpacketid or editorFlag and modpacketid == "" then
    return pluginid
  end
  local origin2current = editorFlag and self.origin2current or self.origin2current_active
  local origin2current_modpacket = origin2current[modpacketid]
  if not origin2current_modpacket then
    return 0
  end
  local modtypeInfo = self.modtype_idx[plugintype]
  if modtypeInfo then
    local check_func = editorFlag and modtypeInfo.checkdef_ui or modtypeInfo.checkdef
    if check_func(pluginid) then
      return pluginid
    end
  end
  local origin2current_cell = origin2current_modpacket[plugintype]
  local currentid = origin2current_cell and origin2current_cell[pluginid] or 0
  if currentid <= 0 then
    return 0
  end
  return currentid
end

function SSClassPluginAllocate:TransfomCurrent2Origin(modpacketid, plugintype, pluginid, editorFlag)
  if not modpacketid or editorFlag and modpacketid == "" then
    return pluginid
  end
  local current2origin = editorFlag and self.current2origin or self.current2origin_active
  local current2origin_modpacket = current2origin[modpacketid]
  if not current2origin_modpacket then
    return 0
  end
  local modtypeInfo = self.modtype_idx[plugintype]
  if modtypeInfo then
    local check_func = editorFlag and modtypeInfo.checkdef_ui or modtypeInfo.checkdef
    if check_func(pluginid) then
      return pluginid
    end
  end
  local current2origin_cell = current2origin_modpacket[plugintype]
  local originid = current2origin_cell and current2origin_cell[pluginid] or 0
  if originid <= 0 then
    return 0
  end
  return originid
end

function SSClassPluginAllocate:CheckOriginPluginidInMap(modpacketid, plugintype, pluginid)
  local pluginid_ex = self:TransfomOrigin2Current(modpacketid, plugintype, pluginid)
  return 0 < pluginid_ex and pluginid or 0
end

function SSClassPluginAllocate:CheckCurrentPluginidInMap(modpacketid, plugintype, pluginid)
  local pluginid_ex = self:TransfomCurrent2Origin(modpacketid, plugintype, pluginid)
  return 0 < pluginid_ex and pluginid or 0
end
