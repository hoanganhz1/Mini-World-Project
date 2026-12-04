if not SandboxClass then
  assert(false)
  return
end
local CSOWorldMgrClass = SandboxClass:Class("CSOWorldMgrClass")
local WDESC_NAME = SANDBOX_LUAMSG_NAME.UGC.WDESC_EX_TO_CLIENT

function CSOWorldMgrClass:constructor()
  self._mgr = CSOWorldMgrClass
  setmetatable(self, {
    __index = function(t, k)
      if t._mgr[k] then
        return t._mgr[k]
      end
    end,
    __newindex = function(t, k, v)
      t._mgr[k] = v
    end
  })
  self._data = {}
  self:setData("wlist", {})
  self:setData("maplist", {})
  self._handlerTab = {}
  self._handleIndex = 0
  SandboxLuaMsg:SubscibeMsgHandle(WDESC_NAME, function(wdesc)
    self:OnWdescExClientHandle(wdesc)
  end)
end

function CSOWorldMgrClass:setData(key, data)
  if not key then
    return
  end
  self._data[key] = data
end

function CSOWorldMgrClass:getData(key)
  return self._data[key]
end

function CSOWorldMgrClass:findMapDescExt(owid)
  local maplist = self:getData("maplist")
  return maplist[owid]
end

function CSOWorldMgrClass:AddMapDescExt(owid, mapinfo)
  local maplist = self:getData("maplist")
  if maplist[owid] or type(mapinfo) ~= "table" then
    return
  end
  maplist[owid] = mapinfo
end

function CSOWorldMgrClass:DelMapDescExt(owid)
  local maplist = self:getData("maplist")
  if not maplist[owid] then
    return
  end
  local realdata = maplist[owid].__REAL_DATA__
  for key, value in pairs(realdata) do
    maplist[owid][key] = nil
  end
end

function CSOWorldMgrClass:findWDescExt(owid)
  if owid == nil then
    return nil
  end
  local worldlist = self:getData("wlist")
  if worldlist[owid] then
    return worldlist[owid]
  end
  return nil
end

function CSOWorldMgrClass:AddWDescExt(owid, worldinfo)
  local worldlist = self:getData("wlist")
  if worldlist[owid] or type(worldinfo) ~= "table" then
    return
  end
  worldlist[owid] = worldinfo
end

function CSOWorldMgrClass:DelWDescExt(owid)
  print("CSOWorldMgr:DelWDescExt", owid)
  local worldlist = self:getData("wlist")
  if not worldlist[owid] then
    return
  end
  local realdata = worldlist[owid].__REAL_DATA__
  if not realdata then
    return
  end
  for key, value in pairs(realdata) do
    worldlist[owid][key] = nil
  end
  worldlist[owid] = nil
  GetInst("LocalDataManager"):RemoveFromWid("root", "wdesc.ex", owid)
  if UGCGetInst("UGCMapResourceMgr") then
    UGCGetInst("UGCMapResourceMgr"):DeleteMap(owid)
  end
end

function CSOWorldMgrClass:UpdateWDescExt(owid, key, value)
  if owid == nil or key == nil then
    return
  end
  local worldlist = self:getData("wlist")
  if not worldlist[owid] then
    self:loadDescExt(owid)
    return
  end
  local worldinfo = worldlist[owid]
  worldinfo[key] = value
end

function CSOWorldMgrClass:GetWDescExtValue(owid, key)
  if owid == nil or key == nil then
    return
  end
  local worldlist = self:getData("wlist")
  if not worldlist[owid] then
    return
  end
  local worldinfo = worldlist[owid]
  return worldinfo[key]
end

function CSOWorldMgrClass:saveWDescExtToFile(owid, force)
  print("CSOWorldMgr:saveWDescExtToFile", owid)
  local worldinfo = self:findWDescExt(owid)
  if not worldinfo then
    self:loadDescExt(owid)
  end
  GetInst("LocalDataManager"):CreateData("root", "wdesc.ex", owid):SetSerializeFlag("json"):SetEncryptFlag("xxtea_64"):Save(force)
end

function CSOWorldMgrClass:loadDescExt(owid)
  if not owid then
    return
  end
  local worldinfo = GetInst("LocalDataManager"):CreateData("root", "wdesc.ex", owid):SetSerializeFlag("json"):SetEncryptFlag("xxtea_64"):GetDataChunk()
  worldinfo.owid = owid
  self:AddWDescExt(owid, worldinfo)
end

function CSOWorldMgrClass:OnSyncWdescToClient(uin)
  print("CSOWorldMgr:OnSyncWdescToClient", uin)
  if CurWorld then
    local owid = CurWorld:getOWID()
    local wdesc = self:findWDescExt(owid)
    if wdesc then
      SandboxLuaMsg.sendToClient(uin, WDESC_NAME, wdesc.__REAL_DATA__)
      print("CSOWorldMgr:OnSyncWdescToClient", owid, WDESC_NAME, wdesc.__REAL_DATA__)
    end
  end
end

function CSOWorldMgrClass:OnWdescExClientHandle(wdesc)
  print("CSOWorldMgr:OnWdescExClientHandle", WDESC_NAME, wdesc)
  if wdesc and wdesc.owid then
    for key, value in pairs(wdesc) do
      self:UpdateWDescExt(wdesc.owid, key, value)
    end
    for idx, callback in pairs(self._handlerTab) do
      callback(wdesc.owid, wdesc)
    end
  end
end

function CSOWorldMgrClass:addCallback(callback)
  if callback then
    self._handleIndex = self._handleIndex + 1
    self._handlerTab[self._handleIndex] = callback
    return self._handleIndex
  end
end

function CSOWorldMgrClass:removeCallback(idx)
  if idx and self._handlerTab[idx] then
    self._handlerTab[idx] = nil
  end
end

function OnSaveWDescEx(owid)
end

function OnLoadWDescEx(owid)
  if CSOWorldMgr then
    CSOWorldMgr:loadDescExt(owid)
  end
end

function OnDeleteWDescEx(owid)
  if CSOWorldMgr then
    CSOWorldMgr:DelWDescExt(owid)
  end
end

function getUploadRetUrlExParams(owid)
  g_UploadRetWid = owid
  local exParams = ""
  if CSOWorldMgr then
    if GetClientInfo():getIsOverseasVer() then
      local shareArchive = GetInst("UIManager"):GetCtrl("ShareArchive")
      if shareArchive and shareArchive.model and shareArchive.model.IsUploadOfficialTemplate and shareArchive.model:IsUploadOfficialTemplate() then
        local selfUin = AccountManager:getUin()
        local s2 = ""
        local s2t = ""
        s2, s2t = CSOWorld:getS2(s2, s2t)
        local officialParam = gFunc_getmd5(selfUin .. "official_temp" .. s2t)
        exParams = "&tk=" .. officialParam
      end
      local worldinfo = CSOWorldMgr:findWDescExt(owid)
      if not worldinfo then
        return exParams
      end
    else
      local templateType = GetInst("GameHallCacheManager"):GetData("release_map_template_type", tostring(owid))
      GetInst("GameHallCacheManager"):DelData("release_map_template_type", tostring(owid))
      if templateType == 3 and GetInst("ShareArchiveInterface"):IsUploadOfficialTemplateEnable(owid) then
        local selfUin = AccountManager:getUin()
        local s2 = ""
        local s2t = ""
        s2, s2t = CSOWorld:getS2(s2, s2t)
        local officialParam = gFunc_getmd5(selfUin .. "official_temp" .. s2t)
        exParams = "&tk=" .. officialParam
      end
      local worldinfo = CSOWorldMgr:findWDescExt(owid)
      if not worldinfo then
        return exParams
      end
    end
  end
  return exParams
end

function onCreateMapInfoHttp(src, map)
end

_G.CSOWorldMgr = SandboxClass.CSOWorldMgrClass:new()
