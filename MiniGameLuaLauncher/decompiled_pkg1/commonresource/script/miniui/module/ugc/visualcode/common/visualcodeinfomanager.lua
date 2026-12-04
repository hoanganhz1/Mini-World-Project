local VisualCodeInfoManager = Class("VisualCodeInfoManager")
local instance

function VisualCodeInfoManager:GetInst()
  if instance == nil then
    instance = ClassList.VisualCodeInfoManager.instance()
  end
  return instance
end

function VisualCodeInfoManager:Init()
  self.m_filePath = ""
  self.m_owid = 0
  self.m_ActorInfo = {}
end

function VisualCodeInfoManager:OnEnterWorld(owid)
  if self.m_owid == owid then
    return
  end
  self.m_owid = owid
  self.m_filePath = "data/w" .. owid .. "/visualcode/visualcodeInfo.db"
  self.m_ActorInfo = {}
  self:Load()
end

function VisualCodeInfoManager:OnLeaveWorld()
  self:Save()
  self.m_owid = 0
  self.m_filePath = ""
  self.m_ActorInfo = {}
end

function VisualCodeInfoManager:CheckExist()
  local ActorNameCfg = {
    game = {
      check = function()
        return "visualcode/actor/game_type_2"
      end
    },
    coustomui = {
      check = function(id)
        return "customui/userdefault/" .. id
      end
    },
    block = {
      check = function(id, uuid)
        if not uuid or uuid == "" then
          return "visualcode/actor/blocklocal_blockid_" .. id .. "_type_2"
        else
          return "modpkg/user_1_" .. uuid .. "/visualcode/actor/p_blocklocal_blockid_" .. id .. "_type_2"
        end
      end
    },
    actor = {
      check = function(id, uuid)
        if not uuid or uuid == "" then
          return "visualcode/actor/actorlocal_actorid_" .. id .. "_type_2"
        else
          return "modpkg/user_1_" .. uuid .. "/visualcode/actor/p_actorlocal_actorid_" .. id .. "_type_2"
        end
      end
    },
    item = {
      check = function(id, uuid)
        if not uuid or uuid == "" then
          return "visualcode/actor/itemlocal_itemid_" .. id .. "_type_2"
        else
          return "modpkg/user_1_" .. uuid .. "/visualcode/actor/p_itemlocal_itemid_" .. id .. "_type_2"
        end
      end
    },
    craft = {
      check = function(id, uuid)
        if not uuid or uuid == "" then
          return "visualcode/actor/craftlocal_craftid_" .. id .. "_type_2"
        else
          return "modpkg/user_1_" .. uuid .. "/visualcode/actor/p_craftlocal_craftid_" .. id .. "_type_2"
        end
      end
    },
    furnace = {
      check = function(id, uuid)
        if not uuid or uuid == "" then
          return "visualcode/actor/furnacelocal_furnaceid_" .. id .. "_type_2"
        else
          return "modpkg/user_1_" .. uuid .. "/visualcode/actor/p_furnacelocal_furnaceid_" .. id .. "_type_2"
        end
      end
    },
    plot = {
      check = function(id, uuid)
        if not uuid or uuid == "" then
          return "visualcode/actor/plotlocal_plotid_" .. id .. "_type_2"
        else
          return "modpkg/user_1_" .. uuid .. "/visualcode/actor/p_plotlocal_plotid_" .. id .. "_type_2"
        end
      end
    },
    status = {
      check = function(id, uuid)
        if not uuid or uuid == "" then
          return "visualcode/actor/statuslocal_statusid_" .. id .. "_type_2"
        else
          return "modpkg/user_1_" .. uuid .. "/visualcode/actor/p_statuslocal_statusid_" .. id .. "_type_2"
        end
      end
    }
  }
  local plugindefault = ModMgr:getMapDefaultModUUID()
  local rootpath = "data/w" .. self.m_owid .. "/"
  for actorid, v in pairs(self.m_ActorInfo) do
    local uuid = ""
    local id
    local rkey = actorid
    if string.find(rkey, "game") then
      self.m_ActorInfo[actorid].packageUUID = nil
    end
    if v.packageUUID and v.packageUUID ~= "" then
      local l = string.sub(actorid, 1, 2)
      if l == "p_" then
        rkey = string.sub(actorid, 3)
        uuid = v.packageUUID
      end
      if plugindefault == v.packageUUID then
        self.m_ActorInfo[actorid].packageUUID = ""
      end
    end
    local sstype = ScriptSupportSetting:nameToType(rkey)
    if sstype.require then
      local key, pluginid = next(sstype.require)
      id = pluginid
    end
    for k, s in pairs(ActorNameCfg) do
      if string.find(rkey, k) then
        if not id and k ~= "game" then
          self.m_ActorInfo[actorid] = nil
          break
        end
        local dir = s.check(id, uuid)
        dir = rootpath .. dir
        if not gFunc_isStdioDirExist(dir) then
          self.m_ActorInfo[actorid] = nil
        end
        break
      end
    end
  end
end

function VisualCodeInfoManager:Load()
  local content = GetInst("VCBlockMgr"):ReadFile(self.m_filePath)
  if content and content ~= "" then
    local data = json2table(content)
    self.m_ActorInfo = data[1]
  end
  self:InitHistoryData()
end

function VisualCodeInfoManager:InitHistoryData()
  local mapdir = "data/w" .. tostring(self.m_owid)
  local dirpath = mapdir .. "/visualcode/actor"
  local findlist = ScriptSupportCtrl:findFromDir(dirpath)
  if not findlist then
    return
  end
  for _, findinfo in ipairs(findlist) do
    if findinfo.isdir then
      local actorid = findinfo.name
      if string.find(actorid, "type_2") and not self.m_ActorInfo[actorid] then
        local value = self:DefaultActorInfo()
        if not string.find(actorid, "game") then
          value.packageUUID = ""
        end
        self.m_ActorInfo[actorid] = value
      end
    end
  end
  dirpath = mapdir .. "/customui/userdefault/"
  findlist = ScriptSupportCtrl:findFromDir(dirpath)
  if not findlist then
    return
  end
  for _, findinfo in ipairs(findlist) do
    if findinfo.isdir then
      local dirname = findinfo.name
      local vcdirname = "coustomui_coustomuiid_" .. dirname .. "_type_2"
      if not self.m_ActorInfo[vcdirname] then
        local value = self:DefaultActorInfo()
        value.packageUUID = dirname
        self.m_ActorInfo[vcdirname] = value
      end
    end
  end
  local uin = WorldMgr and WorldMgr:getWorldOwnerUin() or AccountManager:getUin()
  dirpath = mapdir .. "/modpkg"
  findlist = ScriptSupportCtrl:findFromDir(dirpath)
  if not findlist then
    return
  end
  for _, findinfo in ipairs(findlist) do
    if findinfo.isdir and string.find(findinfo.name, "user_1_") then
      local uuid = string.sub(findinfo.name, string.len("user_1_") + 1)
      if uuid and uuid ~= "" then
        local gamemod = ModMgr:getMapModByUUID(uuid)
        if gamemod then
          GetInst("Triggers2BlocksMgr"):ReCoverCheckModpkg(self.m_owid, uuid)
          local canoper = gamemod:GetOpenedit()
          if canoper or gamemod:GetAuthorUin() == uin then
            local tmlist = ScriptSupportCtrl:findFromDir(dirpath .. "/" .. findinfo.name .. "/visualcode/actor/")
            if tmlist then
              for i = 1, #tmlist do
                if tmlist[i].isdir and not self.m_ActorInfo[tmlist[i].name] then
                  local value = self:DefaultActorInfo()
                  value.packageUUID = uuid
                  self.m_ActorInfo[tmlist[i].name] = value
                end
              end
            end
          end
        end
      end
    end
  end
end

function VisualCodeInfoManager:Save()
  if not next(self.m_ActorInfo) then
    return
  end
  local tab = {
    self.m_ActorInfo
  }
  GetInst("VCBlockMgr"):SaveFile(self.m_filePath, table2json(tab))
end

function VisualCodeInfoManager:AddActor(actorid)
  if not self.m_ActorInfo[actorid] then
    local value = self:DefaultActorInfo()
    value.packageUUID = GetInst("VisualCodeUIHelper"):GetCurUUID() or ""
    self.m_ActorInfo[actorid] = value
  end
  self:Save()
end

function VisualCodeInfoManager:DefaultActorInfo()
  local ret = {}
  ret.totalEventCount = 0
  ret.workSpaces = {}
  ret.createtime = os.time()
  return ret
end

function VisualCodeInfoManager:SetActorEventAndBlockCount(actorid, workSpaceId, icount, blockCount)
  if not actorid or not workSpaceId then
    print("Error!", actorid, workSpaceId)
    return
  end
  if not self.m_ActorInfo[actorid] then
    self:AddActor(actorid)
  end
  local tempActorInfo = self.m_ActorInfo[actorid]
  if icount == nil then
    tempActorInfo.workSpaces[workSpaceId] = nil
  else
    tempActorInfo.workSpaces[workSpaceId] = tempActorInfo.workSpaces[workSpaceId] or {eventcount = 0}
    tempActorInfo.workSpaces[workSpaceId].eventcount = icount
    if blockCount then
      tempActorInfo.workSpaces[workSpaceId].blockcount = blockCount
    end
  end
  self:RefreshActorEventAndBlockCount(actorid)
end

function VisualCodeInfoManager:FluctuateActorEventCount(actorid, workSpaceId, icount)
  if not actorid or not workSpaceId then
    print("Error!", actorid, workSpaceId)
    return
  end
  self.m_ActorInfo[actorid].workSpaces[workSpaceId] = self.m_ActorInfo[actorid].workSpaces[workSpaceId] or {eventcount = 0}
  local tempActorInfo = self.m_ActorInfo[actorid].workSpaces[workSpaceId]
  tempActorInfo.eventcount = tempActorInfo.eventcount + icount
  if tempActorInfo.eventcount < 0 then
    tempActorInfo.eventcount = 0
  end
  self:RefreshActorEventAndBlockCount(actorid)
end

function VisualCodeInfoManager:GetActorEventAndBlockCount(actorid, workSpaceId)
  if not actorid or not workSpaceId then
    print("Error!", actorid, workSpaceId)
    return 0
  end
  local tempActorInfo = self.m_ActorInfo[actorid] and self.m_ActorInfo[actorid].workSpaces[workSpaceId]
  if tempActorInfo then
    return tempActorInfo.eventcount or 0, tempActorInfo.blockcount or 0
  end
  return 0, 0
end

function VisualCodeInfoManager:RefreshActorEventAndBlockCount(actorid)
  local tempActorInfo = self.m_ActorInfo[actorid]
  if tempActorInfo then
    local count = 0
    local blockCount = 0
    for _, info in pairs(tempActorInfo.workSpaces) do
      count = count + info.eventcount
      blockCount = blockCount + (info.blockcount or 0)
    end
    tempActorInfo.totalEventCount = count
    tempActorInfo.totalBlockCount = blockCount
    GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.SAVE_CUSTOM_VAR, {
      actorid = actorid,
      icount = tempActorInfo.totalEventCount
    })
  end
  self:Save()
end

function VisualCodeInfoManager:ResetCurrentActorEventAndBlockCount()
  local actor = GetInst("VCActorMgr"):GetCurActor()
  if actor then
    local actorid = actor:GetId()
    local tempActorInfo = self.m_ActorInfo[actorid]
    if tempActorInfo and tempActorInfo.workSpaces then
      local removeIds = {}
      local count = 0
      local blockCount = 0
      for tmpWorkSpaceId, info in pairs(tempActorInfo.workSpaces) do
        if actor:GetWorkspaceById(tmpWorkSpaceId) and not actor:IsInDeletedWorkspaceIds(tmpWorkSpaceId) then
          count = count + info.eventcount
          blockCount = blockCount + (info.blockcount or 0)
        else
          table.insert(removeIds, tmpWorkSpaceId)
        end
      end
      tempActorInfo.totalEventCount = count
      tempActorInfo.totalBlockCount = blockCount
      for i, v in ipairs(removeIds) do
        tempActorInfo.workSpaces[v] = nil
      end
    end
  end
end

function VisualCodeInfoManager:GetActorInfos()
  self:CheckExist()
  return self.m_ActorInfo
end

function VisualCodeInfoManager:ActorID2BlockPram(actorid)
  local sstype = ScriptSupportSetting:nameToType(actorid)
  local fromId, actorClass
  if sstype.name ~= "game" and sstype.name ~= "coustomui" then
    fromId = 3
    actorClass = sstype.name
  end
  local uiid
  if sstype.require then
    local key, id = next(sstype.require)
    uiid = id
  end
  local plugin_types = {
    game = {key = "game"},
    block = {
      key = "blocklocal",
      actortype = VisualCodeDef.ActorType.Block
    },
    actor = {
      key = "actorlocal",
      actortype = VisualCodeDef.ActorType.Actor
    },
    item = {
      key = "itemlocal",
      actortype = VisualCodeDef.ActorType.Item
    },
    craft = {
      key = "craftlocal",
      actortype = VisualCodeDef.ActorType.Craft
    },
    furnace = {
      key = "furnacelocal",
      actortype = VisualCodeDef.ActorType.Furnace
    },
    plot = {
      key = "plotlocal",
      actortype = VisualCodeDef.ActorType.Plot
    },
    status = {
      key = "statuslocal",
      actortype = VisualCodeDef.ActorType.Status
    },
    coustomui = {
      key = "coustomui",
      actortype = VisualCodeDef.ActorType.UI
    }
  }
  local param = {
    fromId = fromId,
    actorClass = actorClass,
    actorDefId = uiid,
    actorDefType = "",
    actorName = plugin_types[sstype.name].key,
    packageUUID = sstype.modpacketid or uiid,
    actorType = plugin_types[sstype.name].actortype,
    uiid = uiid,
    callback = function()
    end
  }
  return param
end
