if not SSClassResource then
  assert(false)
  return
end
if not ScriptSupportCtrl then
  assert(false)
  return
end
_G.SSMgrClassAd = SSClassResource:Class()
SSMgrClassAd.__index = SSMgrClassAd
SSMgrClassAd._version = "1.0"
SSMgrClassAd.datas = nil

function SSMgrClassAd:Instance()
  local ins = SSClassResource.Instance(self, "adinfo.data")
  self.datas = {}
  return ins
end

function SSMgrClassAd:InitData()
end

function SSMgrClassAd:Clean()
  SSClassResource.Clean(self)
end

function SSMgrClassAd:LeaveWorld(owid, reset)
  SSClassResource.LeaveWorld(self, owid, reset)
end

function SSMgrClassAd:ToRunMode(owid, reset)
  self:Save(ScriptSupportCtrl:getCurOwid())
end

function SSMgrClassAd:ToEditMode(owid, reset)
end

function SSMgrClassAd:Save(owid)
  local buffer = {
    version = SSMgrClassAd._version,
    datas = {}
  }
  local tab = self.datas[owid] or {}
  if tab.gTri then
    buffer.datas.gTri = copy_table(tab.gTri)
  end
  if tab.uiTri then
    buffer.datas.uiTri = copy_table(tab.uiTri)
  end
  if tab.devStore then
    buffer.datas.devStore = copy_table(tab.devStore)
  end
  return self:SaveData(owid, buffer)
end

function SSMgrClassAd:Load(owid)
  local ret = false
  if not self.datas then
    self.datas = {}
  end
  local buffer = self:LoadData(owid)
  if buffer then
    local version = buffer.version
    local datas = buffer.datas
    if version and datas and version == SSMgrClassAd._version then
      self.datas[owid] = copy_table(datas)
      ret = true
    end
  else
    ret = true
  end
  if ret and SSMainManager.isDevelopmentMode then
    print("SSMgrClassAd = " .. data_to_string(self.datas))
  end
  if not ret then
    print("SS ERROR! load data failed!", owid)
  end
  return ret
end

function SSMgrClassAd:OnDeverloperStoreSave(propList, owid)
  if type(propList) ~= "table" then
    return
  end
  local curowid = owid or ScriptSupportCtrl:getCurOwid()
  if not curowid then
    return
  end
  if not self.datas[curowid] then
    self.datas[curowid] = {}
  end
  local tbl = {}
  for i, v in ipairs(propList) do
    if v.ADExchange == 1 then
      table.insert(tbl, {
        itemid = v.ItemID
      })
    end
  end
  self.datas[curowid].devStore = tbl
end

function SSMgrClassAd:CheckMapAd(owid)
  if not owid then
    return
  end
  local flag = 0
  if not self.datas[owid] then
    self:Load(owid)
  end
  if self.datas[owid] and next(self.datas[owid]) then
    if self:checkDevStoreAdCache(owid) then
      flag = 1
    end
    if self:CheckTriggerAdvstrCache(owid) then
      flag = 1
    end
  else
    local code, result = self:CheckDevStoreAd(owid)
    if code then
      if result then
        flag = 1
      end
    else
      flag = 2
    end
    if self:CheckTriggerAdvstr(owid) then
      flag = 1
    end
    self:Save(owid)
  end
  return flag
end

function SSMgrClassAd:checkDevStoreAdCache(owid)
  if not owid then
    return
  end
  if self.datas[owid] and type(self.datas[owid].devStore) == "table" then
    return #self.datas[owid].devStore > 0
  end
  return
end

function SSMgrClassAd:CheckDevStoreAd(owid)
  if not owid then
    return false
  end
  threadpool:work(function()
    local code, list = GetInst("DevelopStoreDataManager"):SyncGetMapStoreItemList(AccountManager:getUin(), owid, false)
    if code == ErrorCode.OK then
      self:OnDeverloperStoreSave(list, owid)
      for i, v in ipairs(list) do
        if v.ADExchange == 1 then
          return true, true
        end
      end
      return true, false
    end
  end)
  return false
end

function SSMgrClassAd:setTriggerAdvInfo(sstype, triggerid, hasadv, owid)
  local curowid = owid or ScriptSupportCtrl:getCurOwid()
  if not curowid then
    return
  end
  if not self.datas[curowid] then
    self.datas[curowid] = {
      gTri = {},
      uiTri = {}
    }
  end
  if sstype.name == "game" then
    if not self.datas[curowid].gTri then
      self.datas[curowid].gTri = {}
    end
    self.datas[curowid].gTri[triggerid] = hasadv and hasadv or nil
  else
    if not self.datas[curowid].uiTri then
      self.datas[curowid].uiTri = {}
    end
    self.datas[curowid].uiTri[triggerid] = hasadv and hasadv or nil
  end
end

function SSMgrClassAd:CheckTriggerAdvstrCache(owid)
  if not owid then
    return
  end
  if not self.datas[owid] then
    return
  end
  
  local function checkAdv(tbl)
    if type(tbl) == "table" then
      for i, v in pairs(tbl) do
        if v then
          return true
        end
      end
    end
    return false
  end
  
  local flag = false
  if type(self.datas[owid].gTri) == "table" and checkAdv(self.datas[owid].gTri) then
    flag = true
  end
  if type(self.datas[owid].uiTri) == "table" and checkAdv(self.datas[owid].uiTri) then
    flag = true
  end
  return flag
end

function SSMgrClassAd:readFile(owid, dirname, filename, uiid)
  local content = ""
  local dir = "data/w" .. owid
  if uiid then
    dir = dir .. "/customui/userdefault/" .. uiid .. "/ss/trigger/" .. dirname .. "/" .. filename
  else
    dir = dir .. "/ss/trigger/" .. dirname .. "/" .. filename
  end
  local f = io.open(dir, "r")
  if f then
    content = f:read("*a")
    f:close()
    local len = content and string.len(content)
    if len and 0 < len then
      content = xxtea.decrypt(content, len, "b64") or ""
    end
  end
  return content
end

function SSMgrClassAd:CheckTriggerAdvstr(owid)
  if not owid then
    return
  end
  
  local function checkConfig(sstype)
    local hastag = false
    local tab = {}
    for a = 1, 2 do
      sstype.scripttype = a
      local dirname = ScriptSupportSetting:typeToName(sstype)
      local content = ""
      if sstype.require then
        content = self:readFile(owid, dirname, "config.lua", sstype.require.coustomuiid)
      else
        content = self:readFile(owid, dirname, "config.lua")
      end
      if content ~= "" then
        local info = ScriptSupportSetting:SafeReadConfig(content)
        for i = 1, #info do
          for j = 1, #info[i] do
            if info[i][j].hasadv then
              hastag = true
            end
            self:setTriggerAdvInfo(sstype, info[i][j].triggerid, info[i][j].hasadv)
            if info[i][j].hasadv then
              table.insert(tab, info[i][j].triggerid)
            end
          end
        end
        if hastag == false then
          for i = 1, #info do
            for j = 1, #info[i] do
              local script = ""
              if sstype.require then
                script = self:readFile(owid, dirname, info[i][j].file, sstype.require.coustomuiid)
              else
                script = self:readFile(owid, dirname, info[i][j].file)
              end
              local ret = string.find(script, "Player:playAdvertising", 1, true)
              if ret then
                self:setTriggerAdvInfo(sstype, info[i][j].triggerid, true, owid)
              else
                self:setTriggerAdvInfo(sstype, info[i][j].triggerid, false, owid)
              end
            end
          end
        end
      end
    end
    return tab
  end
  
  local sstype = {name = "game", scripttype = 2}
  local len = #checkConfig(sstype)
  if 0 < len then
    return true
  end
  local isInMap = ClientCurGame and ClientCurGame:isInGame()
  if not isInMap then
    UIProjectLibMgr:EnterLibrary(AccountManager:getUin(), UILIB_ENTRYTYPE_MAP, owid)
  end
  local mapuicount = UIProjectLibMgr:GetProjectCount(1)
  for i = 1, mapuicount do
    local project = UIProjectLibMgr:GetProjcetByIndex(1, i)
    if project then
      local id = project:GetId()
      sstype = {
        scripttype = 2,
        name = "coustomui",
        require = {coustomuiid = id}
      }
      local len = #checkConfig(sstype)
      if 0 < len then
        return true
      end
    end
  end
  if not isInMap then
    UIProjectLibMgr:ReleaseLib(UILIBTYPE_MAP)
    UIProjectLibMgr:ReleaseLib(UILIBTYPE_ROOM)
  end
end

function SSMgr_HasAdv(param)
  local pos1 = string.find(param, "&")
  local str = string.sub(param, 5, pos1 - 1)
  local owid = tonumber(str)
  if owid then
    return _G.SSMgrAd:CheckMapAd(owid)
  end
end
