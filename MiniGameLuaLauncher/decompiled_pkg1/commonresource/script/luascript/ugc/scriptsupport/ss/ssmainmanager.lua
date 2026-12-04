if not loadwwwcache then
  assert(false)
  return
end
if not SSClassVar then
  assert(false)
  return
end
if not SSMgrClassResource then
  assert(false)
  return
end
if not SSMgrClassArea then
  assert(false)
  return
end
if not SSMgrClassObjGroup then
  assert(false)
  return
end
if not SSMgrClassMiniTimer then
  assert(false)
  return
end
if not SSMgrClassPlayer then
  assert(false)
  return
end
if not SSMgrClassGameMode then
  assert(false)
  return
end
if not SSMgrClassShopModel then
  assert(false)
  return
end
if not SSMgrValueTypeGroup then
  assert(false)
  return
end
_G.SSClassMainManager = {}
SSClassMainManager.__index = SSClassMainManager
SSClassMainManager.datapack = nil
SSClassMainManager.isDevelopmentMode = nil
SSClassMainManager.isWorldInside = nil
SSClassMainManager.isRunning = nil
SSClassMainManager.mgrs = nil
local Edit2Run = 0

function SSClassMainManager:Instance(isDevelopmentMode)
  local ins = {}
  setmetatable(ins, self)
  ins.isDevelopmentMode = isDevelopmentMode and true or false
  ins.isWorldInside = nil
  ins.isRunning = false
  ins.mgrs = {}
  ins.tickTimeMs = nil
  ins:Init()
  return ins
end

function SSClassMainManager:Init()
  self:InitPack()
  _G.SSMgrArea = _G.SSMgrArea or SSMgrClassArea:Instance()
  table.insert(self.mgrs, _G.SSMgrArea)
  _G.SSMgrPlayerGroup = _G.SSMgrPlayerGroup or SSMgrClassObjGroup:Instance(2000000)
  table.insert(self.mgrs, _G.SSMgrPlayerGroup)
  _G.SSMgrCreatureGroup = _G.SSMgrCreatureGroup or SSMgrClassObjGroup:Instance(1000000)
  table.insert(self.mgrs, _G.SSMgrCreatureGroup)
  _G.SSMgrMiniTimer = _G.SSMgrMiniTimer or SSMgrClassMiniTimer:Instance()
  _G.SSMgrMiniTimer:OpenAutoSave()
  table.insert(self.mgrs, _G.SSMgrMiniTimer)
  _G.SSMgrPlayer = _G.SSMgrPlayer or SSMgrClassPlayer:Instance()
  _G.SSMgrPlayer:OpenAutoSave()
  table.insert(self.mgrs, _G.SSMgrPlayer)
  _G.SSMgrResource = _G.SSMgrResource or SSMgrClassResource:Instance()
  _G.SSMgrGameMode = _G.SSMgrGameMode or SSMgrClassGameMode:Instance()
  table.insert(self.mgrs, _G.SSMgrGameMode)
  _G.SSMgrShopModel = _G.SSMgrShopModel or SSMgrClassShopModel:Instance()
  table.insert(self.mgrs, _G.SSMgrShopModel)
  _G.SSMgrAd = _G.SSMgrAd or SSMgrClassAd:Instance()
  table.insert(self.mgrs, _G.SSMgrAd)
  _G.SSMgrAssets = _G.SSMgrAssets or SSMgrClassAssets:Instance()
  table.insert(self.mgrs, _G.SSMgrAssets)
  _G.SSMgrValueGroup = _G.SSMgrValueGroup or SSMgrValueTypeGroup:Instance(3000000)
  table.insert(self.mgrs, _G.SSMgrValueGroup)
  _G.SSMgrValueList = _G.SSMgrValueList or SSMgrValueListType:Instance()
  table.insert(self.mgrs, _G.SSMgrValueList)
end

function SSClassMainManager:InitPack()
  self.datapack = delegate(function()
    local msgpack = loadwwwcache("MessagePack")
    if msgpack and ScriptSupportCtrl then
      msgpack.set_number("float")
      msgpack.set_array("without_hole")
      return {
        fpack = function(data)
          local packet = msgpack.pack(data)
          return packet and ScriptSupportCtrl:encrypt(packet)
        end,
        funpack = function(packet)
          local data = ScriptSupportCtrl:decrypt(packet)
          return data and msgpack.unpack(data)
        end
      }
    end
    return {
      fpack = function(data)
        print("SS ERROR! fpack is nil!")
        return nil
      end,
      funpack = function(packet)
        print("SS ERROR! funpack is nil!")
        return nil
      end
    }
  end)
end

function SSClassMainManager:Clean()
  for _, mgr in ipairs(self.mgrs) do
    mgr:Clean()
  end
  SSMgrResource:Clean()
end

function SSClassMainManager:EnterWorld(owid)
  if not WorldMgr then
    return
  end
  if self.isWorldInside then
    print("SS ERROR! main manager, isWorldInside is true!", debug.traceback())
    self:LeaveWorld()
  end
  self.isWorldInside = owid
  local reset = self:GetGameRuleValue(GMRULE_SAVEMODE) == 1
  ScriptSupportWorldEnter(owid)
  self:Clean()
  SSMgrResource:EnterWorld(owid, reset)
  for _, mgr in ipairs(self.mgrs) do
    mgr:EnterWorld(owid, reset)
  end
  if UIEditorDef then
    UIEditorDef:add_ui_editor_root_node(owid)
  end
  Edit2Run = 0
  if scriptprintDataMgr then
    scriptprintDataMgr:EnterWorld(owid)
  end
  if ScriptSupportTask then
    ScriptSupportTask:ClearSyncData()
  end
  if GameVmReport then
    GameVmReport:OnEnterWorld()
  end
  if GameVmInterface then
    GameVmInterface:OnEnterWorld()
  end
  local wdesc = AccountManager and AccountManager:getCurWorldDesc() or nil
  if wdesc and 0 < wdesc.editorSceneSwitch then
    local gameRule = WorldMgr:getGameMakerManager()
    if gameRule then
      gameRule:NomalToUGCMap()
    end
  end
  self.debugmsg = nil
end

function SSClassMainManager:LeaveWorld()
  if not self.isWorldInside then
    return
  end
  local owid = self.isWorldInside
  local reset = self:GetGameRuleValue(GMRULE_SAVEMODE) == 1
  SSMgrResource:LeaveWorld(owid, reset)
  for _, mgr in ipairs(self.mgrs) do
    mgr:LeaveWorld(owid, reset)
  end
  self:Clean()
  ScriptSupportWorldQuit()
  self.isWorldInside = nil
  self.isRunning = false
  Edit2Run = 0
  if scriptprintDataMgr then
    scriptprintDataMgr:LeaveWrold()
  end
  if ScriptSupportTask then
    ScriptSupportTask:ClearSyncData()
  end
  if GameVmReport then
    GameVmReport:OnLeaveWorld()
  end
  if GameVmInterface then
    GameVmInterface:OnLeaveWorld()
  end
end

function SSClassMainManager:ToRunMode(owid)
  local reset = self:GetGameRuleValue(GMRULE_SAVEMODE) == 1
  SSMgrResource:ToRunMode(owid, reset)
  for _, mgr in ipairs(self.mgrs) do
    mgr:ToRunMode(owid, reset)
  end
  self.isRunning = true
  self.tickTimeMs = nil
  if UIEditorDef then
    UIEditorDef:toggleGameModel()
  end
  if Edit2Run == 2 then
    Edit2Run = 1
  else
    Edit2Run = 0
  end
  ScriptSupportSetting:SetReportFlag(false)
  if ScriptSupportTask then
    ScriptSupportTask:ClearSyncData()
  end
end

function SSClassMainManager:ToEditMode()
  self.isRunning = false
  local reset = self:GetGameRuleValue(GMRULE_SAVEMODE) == 1
  local owid = self.isWorldInside
  local isCreativeMode = WorldMgr and WorldMgr.isCreativeMode and WorldMgr:isCreativeMode() or false
  if isCreativeMode then
    SSMgrResource:ClearVarlibRunData()
  end
  SSMgrResource:ToEditMode(owid, reset)
  for _, mgr in ipairs(self.mgrs) do
    mgr:ToEditMode(owid, reset)
  end
  if UIEditorDef then
    UIEditorDef:toggleGameModel()
  end
  Edit2Run = 2
  ScriptSupportSetting:SetReportFlag(true)
  if GameVmInterface then
    GameVmInterface:OnChangeGameMode()
  end
end

function SSClassMainManager:OnTick(sec)
  if self.isWorldInside then
    self:Tick(sec)
    if self.isRunning then
      local funcTick = _G._funcScriptCodeTick_
      if funcTick then
        for _, val in ipairs(funcTick) do
          local ok, error = pcall(val.func)
          if not ok then
            SSScriptErrorPrint(error, val.title, "RUN ERROR(tick)")
          end
        end
      end
    end
  end
end

function SSClassMainManager:Tick(msec)
  if self.tickTimeMs == nil then
    self.tickTimeMs = msec - 50
  end
  local detatime = msec - self.tickTimeMs
  self.tickTimeMs = msec
  if not self.isWorldInside then
    return
  end
  SSMgrResource:Tick()
  for _, mgr in ipairs(self.mgrs) do
    mgr:Tick()
  end
  if self.isRunning then
    self:TickRunning(detatime)
  end
  if SSTTick then
    SSTTick(msec)
  end
end

function SSClassMainManager:TickRunning(detatime)
  SSMgrResource:TickRunning(detatime)
  for _, mgr in ipairs(self.mgrs) do
    mgr:TickRunning(detatime)
  end
end

function SSClassMainManager:OnPlayerEnter(playerid)
  if SSMgrMiniTimer.OnPlayerEnter then
    SSMgrMiniTimer:OnPlayerEnter(playerid)
  end
  if ScriptSupportTask then
    ScriptSupportTask:InitSyncData(playerid)
  end
end

function SSClassMainManager:OnPlayerLeave(playerid)
  if ScriptSupportTask then
    ScriptSupportTask:ClearSyncData(playerid)
  end
  if GameVmReport then
    GameVmReport:PlayerLeaveGame(playerid)
  end
end

function SSClassMainManager:GetGameRuleValue(ruleId, def)
  def = def or 0
  if WorldMgr and WorldMgr.getGameRuleValue ~= nil then
    local val = WorldMgr:getGameRuleValue(ruleId, def)
    return val
  end
  return def
end

function SSClassMainManager:PackData2Content(data)
  if type(data) == "table" and self.datapack.fpack then
    return self.datapack.fpack(data)
  end
end

function SSClassMainManager:UnpackContent2Data(content)
  if type(content) == "string" and string.len(content) > 0 and self.datapack.funpack then
    return self.datapack.funpack(content)
  end
end

local modtype_idx = {
  block = {"blocklocal", "blockid"},
  actor = {"actorlocal", "actorid"},
  item = {"itemlocal", "itemid"},
  craft = {"craftlocal", "craftid"},
  furnace = {
    "furnacelocal",
    "furnaceid"
  },
  plot = {"plotlocal", "plotid"},
  status = {
    "statuslocal",
    "statusid"
  },
  ui = {
    "coustomui",
    "coustomuiid"
  }
}

function SSClassMainManager:ParseModType(modtype)
  local modtypeinfo = modtype_idx[modtype]
  if not modtypeinfo then
    print("SS ERROR! modtype error! modtype=" .. tostring(modtype))
    print(debug.traceback())
    return nil
  end
  return modtypeinfo[1], modtypeinfo[2]
end

function SSClassMainManager:LoadModPacket_Script(modpacketid, mods)
  local owid = self.isWorldInside
  if not owid then
    print("SS ERROR! modpacket load script failed! is out of world! modpacketid=" .. tostring(modpacketid))
    return false
  end
  if not mods or not next(mods) then
    return true
  end
  local PluginAllocate = SSMgrResource:GetPluginAllocate()
  local dirpath = ScriptSupportSetting:getScriptDirPath(owid, modpacketid)
  if not dirpath then
    print("SS ERROR! load ss failed! owid=" .. tostring(owid) .. ", modpacketid=" .. tostring(modpacketid))
    return false
  end
  local VCScriptLoad = _G.VCScriptLoad
  for modtype, modids in pairs(mods) do
    local modtypelocal, modtypekey = self:ParseModType(modtype)
    if modtypelocal and ScriptSupportCtrl:checkLocalMainType(modtypelocal) then
      local sstype = {
        name = modtypelocal,
        require = nil,
        scripttype = 0,
        modpacketid = modpacketid
      }
      local sstype_origin = copy_table(sstype)
      for _, modid in ipairs(modids) do
        sstype.require = {
          [modtypekey] = modid
        }
        sstype_origin.require = {
          [modtypekey] = PluginAllocate:TransfomCurrent2Origin(modpacketid, modtype, modid, true)
        }
        ScriptSupportLoad:loadSSSystem_ModPacket(owid, dirpath, sstype, sstype_origin)
        VCScriptLoad:LoadModPackVCScript(owid, sstype, sstype_origin)
      end
    end
  end
  return true
end

function SSClassMainManager:LoadModPacket_VarLib(modpacketid)
  local owid = self.isWorldInside
  if not owid then
    print("SS ERROR! modpacket load varlib failed! is out of world! modpacketid=" .. tostring(modpacketid))
    return false
  end
  local reset = self:GetGameRuleValue(GMRULE_SAVEMODE) == 1
  SSMgrResource:LoadModPacket(owid, reset, modpacketid)
  return true
end

function SSClassMainManager:LoadPluginAllocated(dir, pluginAllocated, activeMods)
  local owid = self.isWorldInside
  if not owid then
    print("SS ERROR! modpacket load plugin allocated failed! is out of world! dir=" .. tostring(dir) .. ", pluginAllocated, activeMods=", pluginAllocated, activeMods)
    return false
  end
  SSMgrResource:SetPluginAllocated(pluginAllocated, activeMods)
  return true
end

function SSClassMainManager:ReleaseModPacket(modpacketid)
  local owid = self.isWorldInside
  if not owid then
    return false
  end
  SSMgrResource:ReleaseModPacket(owid, modpacketid)
  return true
end

function SSClassMainManager:DeleteModPacket(modpacketid)
  if SSMgrResource then
    SSMgrResource:DeleteModPacket(modpacketid)
  end
end

function SSClassMainManager:PackModPacket_Script(modpacketid, mods)
  local owid = self.isWorldInside
  if not owid then
    return 0
  end
  if not mods then
    return 0
  end
  local dirpath = ScriptSupportCtrl:GetModPacketPath(modpacketid)
  if not dirpath then
    print("SS ERROR! get modpacket path failed! modpacketid=" .. tostring(modpacketid))
    return 0
  end
  local validCout = 0
  local modtypelocal, modtypekey
  for modtype, modids in pairs(mods) do
    local modtypelocal, modtypekey = self:ParseModType(modtype)
    if modtypelocal and ScriptSupportCtrl:checkLocalMainType(modtypelocal) then
      local sstype = {
        name = modtypelocal,
        require = {
          [modtypekey] = 0
        },
        scripttype = 0
      }
      for _, modid in ipairs(modids) do
        sstype.require = {
          [modtypekey] = modid
        }
        local packNum = ScriptSupportCtrl:packScripts(owid, sstype, modpacketid, dirpath)
        if 0 < packNum then
        end
        validCout = validCout + packNum
      end
    end
  end
  return validCout
end

function SSClassMainManager:PackModPacket_VarLib(modpacketid, libvars)
  local owid = self.isWorldInside
  if not owid then
    return false
  end
  local dirpath = ScriptSupportCtrl:GetModPacketPath(modpacketid)
  if not dirpath then
    return false
  end
  local libvarMgr = SSMgrResource and SSMgrResource:GetVarLibIns()
  if not libvarMgr then
    return false
  end
  local datas = libvarMgr:ExportLibVars(libvars)
  local dstdir = dirpath .. "/vardata"
  ScriptSupportCtrl:createDirectory(dstdir)
  local filepath = dstdir .. "/libvar.data"
  if not SSClassIO:WriteFile(filepath, datas) then
    print("SS ERROR! modpacket pack libvar data failed! datas=", datas)
    return false
  end
  return true
end

function SSClassMainManager:PackModPacket_Originid(modpacketid, originidInfos)
  if not originidInfos then
    return false
  end
  local originids = copy_table(originidInfos)
  local origininfo = {
    author = AccountManager:getUin(),
    uuid = modpacketid,
    ids = originids
  }
  local dirpath = ScriptSupportCtrl:GetModPacketPath(modpacketid)
  if not dirpath then
    return false
  end
  local filepath = dirpath .. "/originid.data"
  if not SSClassIO:WriteFile(filepath, origininfo) then
    print("SS ERROR! modpacket pack originid failed! origininfo=", origininfo)
    return false
  end
  return true
end

function SSClassMainManager:PackModPacket_Blocks(modpacketid, mods)
  return GetInst("VCActorMgr"):packScripts(modpacketid, mods)
end

function SSClassMainManager:PackModPacket(modpacketid, mods, originidInfos)
  local owid = self.isWorldInside
  if not owid then
    print("SS ERROR! pack mod failed! outside world!")
    return false
  end
  local validCount = self:PackModPacket_Script(modpacketid, mods)
  if not validCount then
    print("SS ERROR! pack script failed! modpacketid=" .. tostring(modpacketid) .. ", mods=", mods)
  end
  if IsUGCEditMode() then
    local validCount2 = self:PackModPacket_Blocks(modpacketid, mods)
  end
  local ret = self:PackModPacket_VarLib(modpacketid, nil)
  if not ret then
    print("SS ERROR! pack varlib failed! modpacketid=" .. tostring(modpacketid))
  end
  local ret2 = self:PackModPacket_Originid(modpacketid, originidInfos)
  if not ret2 then
    print("SS ERROR! pack originid failed! modpacketid=" .. tostring(modpacketid) .. ", originidInfos=", originidInfos)
  end
  return 0 < validCount and ret and ret2
end

function SSClassMainManager:UnPackModPacket()
  local owid = owid or self.isWorldInside
  if not owid then
    return false
  end
end

function SSClassMainManager:SyncToGlobal(modpacketid)
  local owid = self.isWorldInside
  if not owid then
    print("SS ERROR! pack mod failed! outside world!")
    return false
  end
  local srcdir = ScriptSupportCtrl:GetModPacketPath(modpacketid, owid)
  local dstdir = ScriptSupportCtrl:GetModPacketPath(modpacketid)
  if not srcdir or not dstdir then
    print("SS ERROR! sync pack failed! srcdir=" .. tostring(srcdir) .. ", dstdir=" .. tostring(dstdir))
    return false
  end
  local copylist = {
    {name = "trigger", isdir = true},
    {name = "config.lua", isdir = false}
  }
  for _, copyinfo in ipairs(copylist) do
    local srcpath = srcdir .. "/" .. copyinfo.name
    local dstpath = dstdir .. "/" .. copyinfo.name
    if copyinfo.isdir then
      ScriptSupportCtrl:copyDir(srcpath, dstpath)
    else
      ScriptSupportCtrl:copyFile(srcpath, dstpath)
    end
  end
  local libvarMgr = SSMgrResource and SSMgrResource:GetVarLibIns(modpacketid)
  if libvarMgr then
    local datas = libvarMgr:ExportLibVars(nil)
    local dstdir2 = dstdir .. "/vardata"
    ScriptSupportCtrl:createDirectory(dstdir2)
    local dstpath = dstdir2 .. "/libvar.data"
    if not SSClassIO:WriteFile(dstpath, datas) then
      print("SS ERROR! 2 modpacket pack libvar data failed! datas=", datas)
    end
  end
  return true
end

function SSClassMainManager:TransfomOrigin2Current(modpacketid, plugintype, pluginid)
  if not modpacketid then
    return pluginid
  end
  local PluginAllocate = _G.SSMgrResource:GetPluginAllocate()
  if PluginAllocate then
    return PluginAllocate:TransfomOrigin2Current(modpacketid, plugintype, pluginid)
  end
  return pluginid
end

function SSClassMainManager:TransfomCurrent2Origin(modpacketid, plugintype, pluginid, editorFlag)
  if not modpacketid then
    return pluginid
  end
  local PluginAllocate = _G.SSMgrResource:GetPluginAllocate()
  if PluginAllocate then
    return PluginAllocate:TransfomCurrent2Origin(modpacketid, plugintype, pluginid, editorFlag)
  end
  return pluginid
end

function SSClassMainManager:CheckCurrentPluginidInMap(modpacketid, plugintype, Currpluginid, editorFlag)
  if not modpacketid then
    return Currpluginid
  end
  local PluginAllocate = _G.SSMgrResource:GetPluginAllocate()
  if PluginAllocate then
    return PluginAllocate:CheckCurrentPluginidInMap(modpacketid, plugintype, Currpluginid, editorFlag)
  end
  return Currpluginid
end

function SSClassMainManager:CheckOriginPluginidInMap(modpacketid, plugintype, Originid)
  if not modpacketid then
    return Originid
  end
  local PluginAllocate = _G.SSMgrResource:GetPluginAllocate()
  if PluginAllocate then
    return PluginAllocate:CheckOriginPluginidInMap(modpacketid, plugintype, Originid)
  end
  return Originid
end

function SSClassMainManager:GetLibvarCloudData(owid, playerid)
  local rundata_player = ScriptGameLogic:GetRunDataTab(playerid)
  if next(rundata_player) then
    local libvarMgr = SSMgrResource and SSMgrResource:GetVarLibIns()
    if not libvarMgr then
      return "", ""
    end
    local content = libvarMgr:PackContent(rundata_player, playerid) or ""
    if string.len(content) > 64512 then
      ShowGameTips(GetS(34647), 3)
      self:SLogMsg("CloudVar1 " .. owid .. " " .. tostring(playerid) .. "json = " .. content)
      content = ""
    end
    return content, ScriptGameLogic:__table2string(rundata_player)
  end
  if self.debugmsg then
    self:SLogMsg("CloudVar6 " .. owid .. " " .. tostring(playerid))
  end
  return "", ""
end

function SSClassMainManager:ClearRoleLibvarData(playerid)
  local libvarMgr = SSMgrResource and SSMgrResource:GetVarLibIns()
  if not libvarMgr then
    return ""
  end
  local scope = SSLibClassVar.SCOPE.LOCAL
  local category = libvarMgr.categorys[scope]
  if not category then
    return
  end
  for vartype, group in pairs(category) do
    for _, libvarid in ipairs(group) do
      local libvar = libvarMgr.datas[libvarid] or {}
      local ssvar = libvar.val[playerid]
      if ssvar then
        ssvar:Decrement()
        libvar.val[playerid] = nil
      end
    end
  end
  gFunc_SLOG("ClearRoleLibvarData uin=" .. playerid)
end

function SSClassMainManager:SetLibvarCloudData(owid, playerid, varJson)
  local libvarMgr = SSMgrResource and SSMgrResource:GetVarLibIns()
  if not libvarMgr then
    self:SLogMsg("CloudVar no data ")
    return false
  end
  if self.debugmsg == nil and gFunc_isCloudVarDebugOn then
    self.debugmsg = gFunc_isCloudVarDebugOn()
  end
  if varJson == "" then
    self:SLogMsg("CloudVar2 " .. owid .. " " .. tostring(playerid))
    return false
  end
  local rundata = libvarMgr:UnPackContent(varJson, playerid)
  if not rundata or not next(rundata) then
    self:SLogMsg("CloudVar9 " .. owid .. " " .. tostring(playerid))
    return false
  end
  ScriptGameLogic:RecoverCloudData(playerid, rundata)
  return true
end

local function key_to_string(key)
  local typekey = type(key)
  if typekey == "string" then
    return key
  elseif typekey == "number" or typekey == "boolean" then
    return "[" .. tostring(key) .. "]"
  else
    return "[(" .. tostring(key) .. ")]"
  end
end

function data_to_string(data, tab)
  local typedata = type(data)
  if not data or typedata == "number" or typedata == "boolean" then
    return tostring(data)
  elseif typedata == "string" then
    return "'" .. tostring(data) .. "'"
  elseif typedata == "table" then
    tab = tab or ""
    local content = "{\n"
    local tabnext = tab .. "    "
    for k, v in pairs(data) do
      local kstr = key_to_string(k)
      content = content .. tabnext .. kstr .. " = " .. data_to_string(v, tabnext) .. ",\n"
    end
    content = content .. tab .. "}"
    return content
  else
    return "(" .. tostring(data) .. ")"
  end
end

function SSClassMainManager:Singleton(isDevelopmentMode)
  if not _G.SSMainManager then
    _G.SSMainManager = SSClassMainManager:Instance(isDevelopmentMode)
  end
end

function SSClassMainManager:LoadALLMapUIPacket_Script(owid)
  if GetClientInfo():isPureServer() then
    UIProjectLibMgr:EnterLibrary(AccountManager:getUin(), UILIB_ENTRYTYPE_MAP, owid)
  end
  local mapuicount = UIProjectLibMgr:GetProjectCount(1)
  for i = 1, mapuicount do
    local project = UIProjectLibMgr:GetProjcetByIndex(1, i)
    if project then
      local id = project:GetId()
      self:LoadUIPacket_Script(owid, id)
    end
  end
end

function SSClassMainManager:LoadUIPacket_Script(owid, coustomuiid)
  local sstype = {
    name = "coustomui",
    require = {coustomuiid = coustomuiid}
  }
  ScriptSupportLoad:loadSSSystem_UIPacket(owid, sstype)
end

function SSClassMainManager:isEditToRun()
  return Edit2Run == 1
end

function SSClassMainManager:SLogMsg(str)
  if self.debugmsg then
    gFunc_SLOG(str)
  end
end

function SSClassMainManager:CheckCloudValue(path, owid, playerid)
  if not path or owid == 0 or playerid == 0 then
    return
  end
  local content = ""
  local f = io.open(path, "r")
  if f then
    content = f:read("*a")
    f:close()
  end
  if content == "" then
    return
  end
  local rundata = loadstring(content)()
  if rundata then
    ScriptGameLogic:RecoverCloudData(playerid, rundata)
  end
  local c1, c2 = self:GetLibvarCloudData(owid, playerid)
  ArchiveMgr:CloudVarSaveOrLoadTest(playerid, c1)
end

function OnIQiYiTriggerEvent(eventid, content)
  if content and content ~= "" then
    local t_param = {content = content}
    local param = {}
    param[1] = "IQiYiEvent"
    param[2] = t_param
    ScriptSupportTask:reportTaskToHost(SSTASKID.PLAYER_OP_DISPLAYBOARD, param)
  end
end

function OnMiniVipTriggerEvent(playerid, viplevel)
  local param = {}
  param[1] = "minivip"
  param[2] = viplevel
  ScriptSupportTask:reportTaskToHost(SSTASKID.PLAYER_OP_GAMEMSG, param)
end

function OnDeveloperBuyItemTriggerEventHost(itemid, playerid, itemnum)
  local param = {}
  param.eventobjid = playerid
  param.itemid = itemid
  param.itemnum = itemnum
  ScriptSupport_TriggerEvent("Developer.BuyItem", param)
end
