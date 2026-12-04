if not SSClassResource then
  assert(false)
  return
end
if not ScriptSupportCtrl then
  assert(false)
  return
end
_G.SSMgrClassAssets = SSClassResource:Class()
SSMgrClassAssets.__index = SSMgrClassAssets
SSMgrClassAssets._version = "2.0"
local MAX_ASSETS_COUNT = 100000

local function findMd5StrFromCDNUrl(url)
  if url == nil or url == "" then
    return false
  end
  local startIndex, endIndex = 0, 0
  local startIndex = string.find(url:reverse(), "%/") or 0
  startIndex = #url - startIndex + 2
  endIndex = startIndex + 32 - 1
  if startIndex < 1 or endIndex > #url then
    return false
  end
  local str = string.sub(url, startIndex, endIndex)
  MiniLog("findMd5StrFromCDNUrl md5:" .. str)
  return string.match(str, "[A-Fa-f0-9]+", 1) == str, str
end

function SSMgrClassAssets:Instance()
  local ins = SSClassResource.Instance(self, "assets.data")
  self.data = {}
  self.hasLoaded = {}
  self.m_AssetsLoad = true
  self.assetsCount = 0
  self.audioAssetCount = 0
  self.customRes = 0
  return ins
end

function SSMgrClassAssets:InitData()
end

function SSMgrClassAssets:Clean()
  SSClassResource.Clean(self)
end

function SSMgrClassAssets:LeaveWorld(owid, reset)
  SSClassResource.LeaveWorld(self, owid, reset)
end

function SSMgrClassAssets:ToRunMode(owid, reset)
  self:Save(ScriptSupportCtrl:getCurOwid())
end

function SSMgrClassAssets:ToEditMode(owid, reset)
end

function SSMgrClassAssets:Save(owid)
  local buffer = {
    version = SSMgrClassAssets._version,
    data = {}
  }
  buffer.data = copy_table(self.data)
  return self:SaveData(owid, buffer)
end

function SSMgrClassAssets:LoadDataByOwid(owid)
  local buffer = self:LoadData(owid)
  if buffer then
    local version = buffer.version
    local data = buffer.data
    if version and data and version == SSMgrClassAssets._version then
      self.data = copy_table(data)
      return true
    end
  end
  return false
end

function SSMgrClassAssets:Load(owid)
  if not self.data then
    self.data = {}
  end
  local ret = self:LoadDataByOwid(owid)
  if GetClientInfo():isPureServer() ~= true and ret and self.data and type(self.data) == "table" then
    if type(self.data.audio) == "table" then
      local reqaudolist = {}
      for idstr, info in pairs(self.data.audio) do
        if info and info.audioid then
          table.insert(reqaudolist, info.audioid)
        end
      end
      local ownuin = WorldMgr and WorldMgr:getRealOwnerUin() or 0
      self:OnReqDownCustomAudio(reqaudolist, ownuin, function(audiostates)
        local audiolist = {}
        for idstr, info in pairs(self.data.audio) do
          if info and info.audioid then
            local isExist = false
            local fpath = GetInst("ResourceDataManager"):GetCustomAudioPathById(idstr)
            if GetInst("ResourceDataManager"):IsAudioFileExist(fpath) then
              if info.md5 then
                local md5 = gFunc_getBigFileMd5(fpath)
                if md5 == info.md5 then
                  isExist = true
                end
              else
                isExist = true
              end
            end
            if not isExist and audiostates[info.audioid] then
              GetInst("ResourceDataManager"):AddDownloadCustomAudioQueue(info.audioid, idstr, function()
              end, info.url)
            elseif isExist and not audiostates[info.audioid] then
              gFunc_deleteStdioFile(fpath)
            end
            table.insert(audiolist, info.audioid)
          end
        end
        if GetInst("ResourceDataManager") then
          GetInst("ResourceDataManager"):ReqAudioState(audiolist)
        end
      end)
    end
    if type(self.data.custompic) == "table" then
      local custompic = self.data.custompic
      for idstr, url in pairs(custompic) do
        if type(idstr) == "string" then
          GetInst("ResourceDataManager"):DownCustomPicByStrId(idstr, function(userdata, val)
          end)
        end
      end
    end
  end
  if ret and SSMainManager.isDevelopmentMode then
    MiniLog("SSMgrClassAssets = " .. data_to_string(self.datas))
  end
  if not ret then
    MiniLog("SS ERROR! load data failed!", owid)
  end
  self.hasLoaded[owid] = true
  return ret
end

function SSMgrClassAssets:OnSaveAudioInfo(triggerId, info, owid)
  if not triggerId or type(triggerId) ~= "string" or type(info) ~= "table" then
    return
  end
  local curowid = owid or ScriptSupportCtrl:getCurOwid()
  if not curowid then
    return
  end
  if not self.data then
    self.data = {}
  end
  if self.data.audio == nil then
    self.data.audio = {}
  end
  for _, v in ipairs(info) do
    if v.audioid then
      v.url, v.md5 = GetInst("ResourceService"):ReqCustomAudioByIdSyn(v.audioid)
      self.data.audio[tostring(v.audioid)] = v
    end
  end
end

function SSMgrClassAssets:OnSaveCustomPicInfo(id, owid)
  local curowid = owid or ScriptSupportCtrl:getCurOwid()
  if not curowid then
    return
  end
  if not self.data then
    self.data = {}
  end
  if self.data.custompic == nil then
    self.data.custompic = {}
  end
  local idstr = tostring(id) or ""
  local ix = string.find(idstr, "_")
  local typename = ix == 2 and string.sub(idstr, 1, ix) or ""
  if typename == "8_" then
    idstr = string.sub(idstr, 3)
    self.data.custompic[idstr] = ""
  end
end

function SSMgrClassAssets:UploadAllFullyCustomModel(owid, tabConfig)
  local folderPath = string.format("data/w%s/custommodel/fully", owid)
  local config = {
    id = 2,
    srcDir = folderPath .. "/",
    desDir = "fully/",
    fileList = {}
  }
  local map = {}
  local srcdir = LuaInterface:getStdioRoot() .. folderPath
  local size = gFunc_directoryParseCreate(srcdir)
  for i = 1, size do
    local ok, name, bIsDir = gFunc_directoryParseGetResult(i - 1, "", true)
    if ok and name and not bIsDir then
      local startIndex = string.find(name, "%.")
      if 0 < startIndex then
        local skey = string.sub(name, 1, startIndex - 1)
        local suffix = string.sub(name, startIndex + 1)
        if suffix == "fcm" then
          map[name] = 1
        end
      end
    end
  end
  for name, _ in pairs(map) do
    table.insert(config.fileList, name)
  end
  if #config.fileList > 0 then
    table.insert(tabConfig, config)
  end
end

function SSMgrClassAssets:UploadResourceListFile(owid, tabConfig)
  local folderPath = string.format("data/w%s/", owid)
  local config = {
    id = 1,
    srcDir = folderPath,
    desDir = "/",
    owid = owid,
    fileList = {
      "resourceList.data"
    }
  }
  table.insert(tabConfig, config)
end

function SSMgrClassAssets:UploadAllOtherFiles(owid)
  local tabConfig = {}
  self:UploadResourceListFile(owid, tabConfig)
  return tabConfig
end

function SSMgrClassAssets:OnDownLoadCustomFiles(tabConfig, datas)
  if 0 < #tabConfig then
    local tmpFolderPath = "data/http/ugcassets"
    for index, config in ipairs(tabConfig) do
      if config.id == 1 then
        local path = tmpFolderPath
        UGCGetInst("UGCMapResourceMgr"):EnterRemoteWorld(UGCGetInst("UGCMgr").GetCurOwid(), path)
        if datas.data and datas.data.mapResourceUrl then
          local mapResource = UGCGetInst("UGCMapResourceMgr"):GetCurMap()
          if mapResource then
            local count = 0
            local tmpInfo
            local urls = datas.data.mapResourceUrl or {}
            for infoId, url in pairs(urls) do
              tmpInfo = mapResource:GetResourceInfo(infoId)
              if tmpInfo and url and url ~= "" then
                tmpInfo:SetResUrl(url)
                count = count + 1
              end
            end
            MiniLog("OnDownLoadCustomFiles has SetResUrl Ok", count)
          end
        end
        self.customRes = self.customRes + UGCGetInst("UGCMapResourceMgr"):DownCurrentMapResouce(function()
          self.customRes = self.customRes - 1
        end)
      elseif config.id == 2 then
      end
    end
  end
end

function SSMgrClassAssets:GetAudioConfigTab(filepath)
  local content, savedata, datas
  if filepath then
    local file = io.open(LuaInterface:getStdioRoot() .. filepath, "r")
    if file then
      content = file:read("*a")
      file:close()
    end
  else
    print("GetAudioConfigTab ERROR! load filename failed")
  end
  if content then
    local msgpack = loadwwwcache("MessagePack")
    local data = ScriptSupportCtrl:decrypt(content)
    if data and data ~= "" then
      savedata = msgpack.unpack(data)
      if savedata and savedata.owid then
        datas = savedata.data
      else
        datas = savedata
      end
    end
  end
  if not datas or not datas.data then
    print("load datas failed")
    return {}
  end
  local tab = {}
  for _, info in pairs(datas.data) do
    for _, v in pairs(info) do
      if v.audioid then
        tab[v.audioid] = v
      end
    end
  end
  return tab
end

function SSMgrClassAssets:UploadAllUsedCustomAudio(owid)
  if self.data.audio == nil then
    self.data.audio = {}
  end
  local path = "data/w" .. owid .. "/ss/vardata/audio.data"
  local tab = self:GetAudioConfigTab(path)
  for id, value in pairs(tab) do
    self.data.audio[tostring(id)] = value
  end
end

function SSMgrClassAssets:UploadAllUsedCustomPic(owid)
  if GetClientInfo():isPureServer() and self.data.custompic_cloud == true then
    Log("UploadAllUsedCustomPic custompic_cloud")
    return
  end
  if self.data.custompic == nil then
    self.data.custompic = {}
  end
  local map = {}
  local idstr = CTriggerDisplayBoardToolMgr:LoadFromFlatBufferAsString(owid)
  if idstr and idstr ~= "" then
    local tab = string.split(idstr, ",")
    for i, id in pairs(tab) do
      if id ~= "" then
        map[id] = 1
      end
    end
  end
  local isInMap = ClientCurGame and ClientCurGame:isInGame()
  if not isInMap then
    UIProjectLibMgr:EnterLibrary(AccountManager:getUin(), UILIB_ENTRYTYPE_MAP, owid)
  end
  local num = UIProjectLibMgr:GetProjectCount(UILIBTYPE_MAP)
  for i = 1, num do
    local project = UIProjectLibMgr:GetProjcetByIndex(UILIBTYPE_MAP, i)
    if project then
      local pRootDevUINode = project:GetRootNode()
      local idstr = pRootDevUINode:GetAllCustomPicResourceIdsAsString()
      if idstr and idstr ~= "" then
        local tab = string.split(idstr, ",")
        for i, id in pairs(tab) do
          if id ~= "" then
            map[id] = 1
          end
        end
      end
    end
  end
  if not isInMap then
    UIProjectLibMgr:ReleaseLib(UILIBTYPE_MAP)
    UIProjectLibMgr:ReleaseLib(UILIBTYPE_ROOM)
  end
  local actorList = {}
  local param = {
    actorType = VisualCodeDef.ActorType.Global
  }
  local _sstype = GetInst("VCActorMgr"):InitSsType(param)
  local vcActorId = ScriptSupportSetting:typeToName(_sstype)
  local actorPath = GetInst("VCActorMgr"):GetActorPath(param)
  local actor = {
    actorid = vcActorId,
    rootdir = actorPath,
    workspaces = {}
  }
  table.insert(actorList, actor)
  local folderPath = "data/w" .. owid .. "/customui/userdefault"
  local FolderList = {}
  local srcdir = LuaInterface:getStdioRoot() .. folderPath
  local size = gFunc_directoryParseCreate(srcdir)
  for i = 1, size do
    local ok, uiid, bIsDir = gFunc_directoryParseGetResult(i - 1, "", true)
    if ok and uiid and bIsDir then
      local sstype = {
        scripttype = 2,
        name = "coustomui",
        require = {coustomuiid = uiid}
      }
      local dirname = ScriptSupportSetting:typeToName(sstype)
      local path = folderPath .. "/" .. uiid .. "/ss/trigger/" .. dirname .. "/config.lua"
      local configContent = ScriptSupportSetting:readFile(path)
      local groups = ScriptSupportSetting:loadConfigByContent(configContent)
      if groups then
        for gidx, group in ipairs(groups) do
          for didx, info in ipairs(group) do
            for _, action in ipairs(info.action or {}) do
              for _, param in ipairs(action.param or {}) do
                if type(param) == "table" and param.paramtype == 1076 and param.param and type(param.param.param) == "string" then
                  local idstr = param.param.param
                  if string.sub(idstr, 1, 2) == "8_" then
                    map[idstr] = 1
                  end
                end
              end
            end
          end
        end
      end
      local param = {
        actorType = VisualCodeDef.ActorType.UI,
        uiid = uiid,
        actorName = ""
      }
      local _sstype = GetInst("VCActorMgr"):InitSsType(param)
      local vcActorId = ScriptSupportSetting:typeToName(_sstype)
      local actorPath = GetInst("VCActorMgr"):GetActorPath(param)
      local actor = {
        actorid = vcActorId,
        rootdir = actorPath,
        workspaces = {}
      }
      table.insert(actorList, actor)
    end
  end
  local sstype = {name = "game", scripttype = 2}
  local dirname = ScriptSupportSetting:typeToName(sstype)
  local path = "data/w" .. owid .. "/ss/trigger/" .. dirname .. "/config.lua"
  local configContent = ScriptSupportSetting:readFile(path)
  local groups = ScriptSupportSetting:loadConfigByContent(configContent)
  if groups then
    for gidx, group in ipairs(groups) do
      for didx, info in ipairs(group) do
        for _, action in ipairs(info.action or {}) do
          for _, param in ipairs(action.param or {}) do
            if type(param) == "table" and param.paramtype == 1076 and param.param and type(param.param.param) == "string" then
              local idstr = param.param.param
              if string.sub(idstr, 1, 2) == "8_" then
                map[idstr] = 1
              end
            end
          end
        end
      end
    end
  end
  
  local function walkBlock(block)
    local nextBlock = block.nextBlock
    if nextBlock then
      walkBlock(nextBlock)
    end
    local messages = block.messages
    if messages then
      if block.ID == 3190003 or block.ID == 3200001 then
        for _, message in ipairs(messages) do
          local args = message.args
          if args then
            for _, arg in ipairs(args) do
              if arg.paramid == 1076 and type(arg.value) == "string" then
                local idstr = arg.value
                if string.sub(idstr, 1, 2) == "8_" then
                  map[idstr] = 1
                end
              end
            end
          end
        end
      else
        for _, message in ipairs(messages) do
          local args = message.args
          if args then
            for _, arg in ipairs(args) do
              if arg.nextBlock then
                walkBlock(arg.nextBlock)
              end
            end
          end
        end
      end
    end
  end
  
  if 0 < #actorList then
    GetInst("VCActorMgr"):GetActorsWorkspaceCfg(owid, AccountManager:getUin(), actorList)
    for i = 1, #actorList do
      local actor = actorList[i]
      local workspaces = actor.workspaces
      if 0 < #workspaces then
        for j = 1, #workspaces do
          local workspace = workspaces[j]
          local topBlockDB = workspace.topBlockDB
          for k = 1, #topBlockDB do
            local blockDb = topBlockDB[k]
            if blockDb.type == "trigger_block" then
              if blockDb.children and blockDb.children.action then
                for _, action in ipairs(blockDb.children.action) do
                  local block = action.block
                  if block and block.ID == 3190003 or block.ID == 3200001 and block.messages then
                    for _, message in ipairs(block.messages) do
                      local args = message.args
                      if args then
                        for _, arg in ipairs(args) do
                          if arg.paramid == 1076 and type(arg.value) == "string" then
                            local idstr = arg.value
                            if string.sub(idstr, 1, 2) == "8_" then
                              map[idstr] = 1
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            elseif blockDb.type == "EVENT" then
              if blockDb.nextBlock then
                walkBlock(blockDb.nextBlock)
              end
            elseif blockDb.type == "function_def" and blockDb.nextBlock then
              walkBlock(blockDb.nextBlock)
            end
          end
        end
      end
    end
  end
  for id, _ in pairs(map) do
    local idstr = string.sub(id, 3)
    if idstr then
      self.data.custompic[idstr] = ""
    end
  end
end

function SSMgrClassAssets:OfficeMapFillUrl(owid)
  if GetClientInfo():isPureServer() and self.data.custompic_cloud == true then
    Log("SSMgrClassAssets OfficeMapFillUrl return")
    return
  end
  local mapCfg = ns_version.uploadMapFillCustompicUrlMaplist
  if not (owid and mapCfg) or type(mapCfg) ~= "table" or not mapCfg.map_list then
    return
  end
  local mapList = mapCfg.map_list
  local owidSet = mapList[owid .. ""] or mapList[owid]
  if not owidSet then
    return
  end
  local now_ = getServerTime()
  local twoTime = string.split(owidSet, ",")
  if #twoTime ~= 2 or twoTime[1] ~= 0 and now_ < twoTime[1] or twoTime[2] ~= 0 and now_ > twoTime[2] then
    return
  end
  local custompic = self.data.custompic
  if not custompic then
    return
  end
  local idAndUrl = {}
  local list = GetInst("ResourceService"):getCustomPicUploadedList()
  for k, v in pairs(list or {}) do
    idAndUrl[v.id] = v.node .. ";" .. v.dir .. ";" .. v.md5
  end
  for idstr, _ in pairs(custompic) do
    if idAndUrl[idstr] then
      custompic[idstr] = idAndUrl[idstr]
    end
  end
end

function SSMgrClassAssets:ReqMapResourceInfoDownloadUrl(owid)
  local mapResouce = UGCGetInst("UGCMapResourceMgr"):LoadMapResource(owid)
  if not mapResouce then
    return
  end
  self.data.mapResourceUrl = {}
  local needReqCount = mapResouce:InitResourceState(true, function(infoList)
    local url
    local succCount = 0
    for _, info in ipairs(infoList) do
      url = info:GetResUrl()
      if info.id and url then
        self.data.mapResourceUrl[info.id] = url
        succCount = succCount + 1
      end
    end
    self.reqCount = self.reqCount - 1
    print("ReqMapResourceInfoDownloadUrl ok, succNumber", succCount)
  end)
  self.reqCount = (self.reqCount or 0) + needReqCount
  print("ReqMapResourceInfoDownloadUrl needReqCount=>", needReqCount)
end

function SSMgrClassAssets:GetResUrl(node, dir, md5, extra)
  if not (node and dir) or not md5 then
    return ""
  end
  if type(mapservice.thumbnailServers) ~= "table" or not mapservice.thumbnailServers[1] then
    return ""
  end
  extra = extra or ""
  local url = ServerUrlReplaceNode(mapservice.thumbnailServers[1], node) .. tostring(node) .. "/" .. dir .. "/" .. md5 .. extra
  return url
end

function SSMgrClassAssets:ReqCustomPicUrlByStrIds(resTable, call_back)
  local strUinUrl = ""
  local strIdUrl = ""
  for key, value in pairs(resTable) do
    if type(value) == "table" and 0 < #value then
      strUinUrl = strUinUrl .. key .. ","
      for i = 1, #value do
        strIdUrl = strIdUrl .. value[i] .. "_"
      end
      strIdUrl = string.sub(strIdUrl, 1, -2) .. ","
    end
  end
  local strUins = string.sub(strUinUrl, 1, -2)
  local strIds = string.sub(strIdUrl, 1, -2)
  if strUins == "" or strIds == "" then
    if call_back then
      call_back({})
    end
    return
  end
  local url = ClientUrl:GetUrlString("HttpMap") .. "/miniw/cm?act=getCustomModelByIds"
  url = url .. "&op_uins=" .. strUins
  url = url .. "&ids=" .. strIds
  url = UrlAddAuth_Ex(url)
  
  local function rpcCallBack(ret)
    MiniLog("getCustomModelByIds ret:", url)
    local tab = {}
    if type(ret) == "table" and ret.ret == 0 and ret.data and type(ret.data.list) == "table" then
      local list = ret.data.list
      for i = 1, #list do
        tab[list[i].uin .. "_" .. list[i].id] = self:GetResUrl(list[i].node, list[i].dir, list[i].md5)
      end
    end
    if call_back then
      call_back(tab)
    end
  end
  
  ns_http.func.rpc(url, rpcCallBack, nil, nil, true)
end

function SSMgrClassAssets:getFromUin(fromOwid, callback)
  Log("SSMgrClassAssets:getFromUin" .. fromOwid)
  if not isAbroadEvn() then
    callback(false)
    return
  end
  local url = ClientUrl:GetUrlString("HttpMap") .. "/miniw/map/?act=get_single_map_info&fn=" .. fromOwid
  url = UrlAddAuth(url)
  ns_http.func.rpc(url, function(ret)
    local source_map
    if CheckHttpRpcRet(ret, true) and ret._k_ == fromOwid then
      local servermap = ret.select or ret.normal
      if servermap then
        source_map = servermap.author_wid
        if source_map then
          local fromUin = tonumber(fromOwid) % math.pow(2, 32)
          Log("SSMgrClassAssets:getFromUin:notify1")
          if callback then
            callback(true, fromUin)
          end
          return
        end
      end
    end
    if callback then
      callback(false)
    end
  end, nil, nil, true)
end

function SSMgrClassAssets:UploadRoomAssetsConfig(owid, fromOwid, realowneruin)
  print("SSMgrClassAssets:UploadRoomAssetsConfig", owid, fromOwid, realowneruin)
  self:LoadDataByOwid(owid)
  self:UploadAllUsedCustomPic(owid)
  self:UploadAllUsedCustomAudio(owid)
  self:OfficeMapFillUrl(owid)
  local uploadConfig = self:UploadAllOtherFiles(owid)
  self.reqCount = 0
  if 0 < #uploadConfig then
    local tmpFolderPath = "data/http/ugcassets/tmp/"
    local zippath = "data/http/ugcassets/tmp.zip"
    gFunc_deleteStdioDir(tmpFolderPath)
    gFunc_makeStdioDir(tmpFolderPath)
    local count = 0
    for _, config in ipairs(uploadConfig) do
      local srcFolderPath = config.srcDir
      config.srcDir = nil
      local desFolderPath = tmpFolderPath .. config.desDir
      for index, name in ipairs(config.fileList) do
        local srcPath = srcFolderPath .. name
        local desPath = desFolderPath .. name
        if gFunc_isFileExist(srcPath) then
          count = count + 1
          gFunc_copyPkgFile(srcPath, desPath)
        end
      end
    end
    if 0 < count then
      self.data.customConfig = uploadConfig
      gFunc_deleteStdioFile(zippath)
      local err = g_DevEncrypt:zipStdioDir2File(tmpFolderPath, zippath)
      gFunc_deleteStdioDir(tmpFolderPath)
      if err == 0 then
        self.reqCount = self.reqCount + 1
        RoomManager:uploadRoomModels(owid, zippath)
      end
    end
  end
  local custompic = {}
  for idstr, url in pairs(self.data.custompic or {}) do
    if url == "" then
      table.insert(custompic, idstr)
    else
      local ret = string.split(url, ";")
      if #ret == 3 then
        self.data.custompic[idstr] = self:GetResUrl(ret[1], ret[2], ret[3])
      else
        table.insert(custompic, idstr)
      end
    end
  end
  Log("SSMgrClassAssets:UploadRoomAssetsConfig needGetUrlCount:" .. #custompic)
  if 0 < #custompic then
    local assetsDownloadMax = 200
    local count = #custompic
    local loopCount = math.floor(count / assetsDownloadMax)
    self.reqCount = self.reqCount + loopCount + 1
    self:getFromUin(fromOwid, function(needReplace, fromUin)
      Log("SSMgrClassAssets:UploadRoomAssetsConfig:needReplace:" .. tostring(needReplace) .. ",fromUin:" .. (fromUin or -2))
      for i = 0, loopCount do
        local oneLoopIndexBase = assetsDownloadMax * i
        local oneLoopIndexMax = oneLoopIndexBase + assetsDownloadMax
        if oneLoopIndexMax > count then
          oneLoopIndexMax = count
        end
        local downloadParamTable = {}
        local idMaps = {}
        local downloadNum = 0
        for oneDownloadIndex = oneLoopIndexBase + 1, oneLoopIndexMax do
          local idstr = custompic[oneDownloadIndex]
          if type(idstr) == "string" then
            local tab = string.split(idstr, "_")
            if #tab == 2 then
              if needReplace == true then
                tab[1] = fromUin
                idMaps[fromUin .. "_" .. tab[2]] = idstr
              end
              if downloadParamTable[tab[1]] == nil then
                downloadParamTable[tab[1]] = {}
              end
              table.insert(downloadParamTable[tab[1]], tab[2])
              downloadNum = downloadNum + 1
            end
          end
        end
        self:ReqCustomPicUrlByStrIds(downloadParamTable, function(tab)
          MiniLog("ReqCustomPicUrlByStrIds reqCount:" .. self.reqCount)
          self.reqCount = self.reqCount - 1
          for idstr, url in pairs(tab) do
            if idMaps[idstr] then
              self.data.custompic[idMaps[idstr]] = url
              print("SSMgrClassAssets:ReqCustomPicUrlByStrIds idstr:" .. idMaps[idstr])
            else
              self.data.custompic[idstr] = url
              print("SSMgrClassAssets:ReqCustomPicUrlByStrIds idstr:" .. idstr)
            end
            print("SSMgrClassAssets:ReqCustomPicUrlByStrIds url:" .. url)
          end
        end)
      end
    end)
  end
  self:ReqMapResourceInfoDownloadUrl(owid)
  
  local function DoUpload(_owid)
    self.data.authoruin = realowneruin
    self:Save(_owid)
    RoomManager:uploadRoomAudioConfig(_owid)
    self.data.customFilesUrl = nil
  end
  
  if self.reqCount > 0 then
    threadpool:work(function()
      for i = 1, 100 do
        threadpool:wait(0.05)
        if self.reqCount <= 0 then
          MiniLog("UploadAssets cost time:" .. i)
          break
        end
      end
      DoUpload(owid)
    end)
  else
    DoUpload(owid)
  end
end

function onRoomModelsUploaded(ret, url, owid)
  if ret == 0 and url ~= "" then
    _G.SSMgrAssets.data.customFilesUrl = url
  end
  MiniLog("onRoomModelsUploaded reqCount:" .. _G.SSMgrAssets.reqCount, url)
  _G.SSMgrAssets.reqCount = _G.SSMgrAssets.reqCount - 1
end

function SSMgrClassAssets:OnDownLoadConfig(userdata, code)
  local content, savedata, datas
  local filepath = userdata.filepath
  if filepath then
    local file = io.open(LuaInterface:getStdioRoot() .. filepath, "r")
    if file then
      content = file:read("*a")
      file:close()
    else
      self.m_AssetsLoad = true
      return
    end
  else
    MiniLog("OnDownLoadConfig ERROR! load filename failed")
    self.m_AssetsLoad = true
    return
  end
  if content then
    local msgpack = loadwwwcache("MessagePack")
    local data = ScriptSupportCtrl:decrypt(content)
    if data and data ~= "" then
      savedata = msgpack.unpack(data)
      if savedata and savedata.owid then
        datas = savedata.data
      else
        datas = savedata
      end
    end
  end
  if not datas or not datas.data then
    MiniLog("OnDownLoadConfig load datas failed")
    self.m_AssetsLoad = true
    return
  end
  self.assetsCount = 0
  self.audioAssetCount = 0
  self.customRes = 0
  local audiomap = datas.data.audio
  if audiomap then
    local tab = {}
    local reqaudolist = {}
    for _, value in pairs(audiomap) do
      table.insert(tab, value)
      if value.audioid then
        table.insert(reqaudolist, value.audioid)
      end
    end
    self:OnReqDownCustomAudio(reqaudolist, datas.data.authoruin, function(audiostates)
      local count = #tab
      if 0 < count then
        self.audioAssetCount = self.audioAssetCount + count
        local index = 0
        FullyCustomAudioProgress(0, 0)
        for i = 1, count do
          local audioData = tab[i]
          local audioid = audioData.audioid
          local url = audioData.url
          local fileMd5 = audioData.md5
          if url and url ~= "" then
            local file_name_ = "data/http/customaudio/" .. audioid
            local needDownload = true
            if gFunc_isStdioFileExist(file_name_) then
              local check_md5_ = gFunc_getSmallFileMd5(file_name_)
              if check_md5_ == fileMd5 then
                needDownload = false
              else
                gFunc_deleteStdioFile(file_name_)
              end
            end
            if needDownload and not audiostates[audioid] then
              needDownload = false
            end
            if needDownload then
              local audioPath = "data/http/customaudio/" .. audioid .. ".tmp"
              if gFunc_isStdioFileExist(audioPath) then
                gFunc_deleteStdioFile(audioPath)
              end
              
              local function callback(userdata, code)
                index = index + 1
                self.audioAssetCount = self.audioAssetCount - 1
                if userdata and (code == nil or code == 0) then
                  FullyCustomAudioProgress(index, count)
                  gFunc_renameStdioPath(audioPath, file_name_)
                end
              end
              
              ns_http.func.downloadFile(url, audioPath, nil, callback, {})
            else
              index = index + 1
              self.audioAssetCount = self.audioAssetCount - 1
              FullyCustomAudioProgress(index, count)
            end
          else
            index = index + 1
            self.audioAssetCount = self.audioAssetCount - 1
          end
        end
      end
    end)
  end
  local custompic = datas.data.custompic
  if custompic then
    GetInst("ResourceDataManager"):SetCustomPicMaxDown(100)
    local index, count = 0, 0
    for idstr, url in pairs(custompic) do
      count = count + 1
    end
    FullyCustomPicProgress(0, 0)
    self.assetsCount = self.assetsCount + count
    for idstr, url in pairs(custompic) do
      local ok, md5 = findMd5StrFromCDNUrl(url)
      if not ok then
        md5 = nil
      end
      
      local function call_back(userdata, val)
        self.assetsCount = self.assetsCount - 1
        index = index + 1
        FullyCustomPicProgress(index, count)
        if index == count then
          GetInst("ResourceDataManager"):SetCustomPicMaxDown(3)
        end
      end
      
      GetInst("ResourceDataManager"):DownCustomPicByStrIdAndUrl(idstr, url, md5, call_back)
    end
  end
  local customFilesUrl = datas.data.customFilesUrl
  MiniLog("OnDownLoadConfig customFilesUrl", customFilesUrl)
  if customFilesUrl and customFilesUrl ~= "" then
    self.customRes = 1
    local filepath = "data/http/ugcassets/customFilesUrl.zip"
    gFunc_deleteStdioFile(filepath)
    local unzipPath = "data/http/ugcassets/"
    if not gFunc_isStdioDirExist(unzipPath) then
      gFunc_makeStdioDir(unzipPath)
    end
    
    local function callback(userdata, code)
      self.customRes = 0
      if 0 == g_DevEncrypt:unzipFile2StdioDir(filepath, unzipPath) then
        local customConfig = datas.data.customConfig
        self:OnDownLoadCustomFiles(customConfig, datas)
      end
      gFunc_deleteStdioFile(filepath)
    end
    
    ns_http.func.downloadFile(customFilesUrl, filepath, nil, callback, {})
  end
end

function SSMgrClassAssets:OnReqDownCustomAudio(strIds, ownuin, call_back)
  if not (call_back and next(strIds) and ownuin) or ownuin == 0 then
    return
  end
  local uin = AccountManager and AccountManager:getUin()
  if uin == ownuin or isAbroadEvn() then
    local ids = {}
    for key, value in pairs(strIds) do
      ids[value] = 1
    end
    if call_back then
      call_back(ids)
    end
    return
  end
  local url = ClientUrl:GetUrlString("HttpMap") .. "/miniw/cm?act=getCustomModelDefPassByIds"
  url = url .. "&op_uins=" .. ownuin
  url = url .. "&ids=" .. table.concat(strIds, "_")
  url = UrlAddAuth_Ex(url)
  
  local function rpcCallBack(ret)
    local tab = {}
    print(ret)
    if type(ret) == "table" and ret.ret == 0 and ret.data and type(ret.data.list) == "table" then
      for key, value in pairs(ret.data.list) do
        if value.id then
          tab[value.id] = 1
        end
      end
    end
    if call_back then
      call_back(tab)
    end
  end
  
  ns_http.func.rpc(url, rpcCallBack, nil, nil, true)
end

function HandleClientAssetsByUrl(url)
  if not _G.SSMgrAssets then
    return
  end
  _G.SSMgrAssets.m_AssetsLoad = false
  _G.SSMgrAssets.assetsCount = MAX_ASSETS_COUNT
  _G.SSMgrAssets.audioAssetCount = MAX_ASSETS_COUNT
  _G.SSMgrAssets.customRes = MAX_ASSETS_COUNT
  local ok, md5 = findMd5StrFromCDNUrl(url)
  if not ok then
    md5 = os.time()
  end
  local filepath = "data/http/ma/" .. md5 .. ".data"
  
  local function callback(user_data, code)
    _G.SSMgrAssets:OnDownLoadConfig(user_data, code)
  end
  
  ns_http.func.downloadFile(url, filepath, md5, callback, {filepath = filepath})
  _G.SSMgrAssets.startTime = os.time()
end

function GetAssetsLoadFinished()
  if _G.SSMgrAssets.m_AssetsLoad then
    _G.SSMgrAssets.startTime = 0
    return true
  end
  if 0 >= _G.SSMgrAssets.assetsCount and 0 >= _G.SSMgrAssets.audioAssetCount and 0 >= _G.SSMgrAssets.customRes then
    _G.SSMgrAssets.m_AssetsLoad = true
    _G.SSMgrAssets.startTime = 0
    return true
  end
  local now = os.time()
  if now - _G.SSMgrAssets.startTime >= 10 and 0 >= _G.SSMgrAssets.audioAssetCount then
    MiniLog("wangshuai downloadtime over 10s")
    _G.SSMgrAssets.m_AssetsLoad = true
    _G.SSMgrAssets.startTime = 0
    return true
  end
  return false
end

function CheckAssetsConfigValid(filepath)
  local content, savedata, datas
  if filepath then
    local file = io.open(LuaInterface:getStdioRoot() .. filepath, "r")
    if file then
      content = file:read("*a")
      file:close()
    end
  else
    MiniLog("CheckAssetsConfigValid ERROR! load filename failed")
    return false
  end
  if content then
    local msgpack = loadwwwcache("MessagePack")
    local data = ScriptSupportCtrl:decrypt(content)
    if data and data ~= "" then
      savedata = msgpack.unpack(data)
      if savedata and savedata.owid then
        datas = savedata.data
      else
        datas = savedata
      end
    end
  end
  if not datas or not datas.data then
    MiniLog("load datas failed")
    return false
  end
  local data = datas.data
  local valid = false
  if data.audio then
    for key, value in pairs(data.audio) do
      valid = true
      break
    end
  end
  if not valid and data.custompic then
    for key, value in pairs(data.custompic) do
      valid = true
      break
    end
  end
  if not valid and data.customFilesUrl then
    valid = true
  end
  return valid
end

function ParseCustomAssets(owid)
  if not SSMgrAssets then
    return
  end
  SSMgrAssets:LoadDataByOwid(owid)
  SSMgrAssets:UploadAllUsedCustomPic(owid)
  SSMgrAssets:OfficeMapFillUrl(owid)
  SSMgrAssets.data.custompic_cloud = true
  SSMgrAssets:Save(owid)
end

_G.SSMgrAssets = SSMgrClassAssets:Instance()
