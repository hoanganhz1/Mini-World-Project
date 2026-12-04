ArchiveNeedPull = {}
ArchiveNeedPush = {}
ArchiveUpLoadTask = {}
ArchiveDownloadTask = {}
ArchiveUploading = false
ArchiveDownloading = false
ArchiveDownloadPngMap = {}
ServerMapList = {}
ns_archive = {}
ArchiveHadUploaded = 0
ArchiveMaxNum = 0
IsPlayerHadPurchase = false
ArchiveCostType = {
  MiniMoney = 1,
  MiniCoin = 2,
  MiniPoint = 3,
  MiniAd = 4
}
ArchiveCostNum = {
  MiniMoney = 0,
  MiniCoin = 0,
  MiniPoint = 0,
  AdNum = 0
}
local RecheckInfosStatus = {}
ArchiveInit = false
PlayerArchive_Root = g_http_root_map

function PlayerArchiveInitSever()
  local env_ = get_game_env()
  PlayerArchive_Root = ClientUrl:GetUrlString("HttpPlayerArchive", "")
end

function PlayerArchiveInit()
  if ArchiveMgr and not ArchiveInit then
    PlayerArchiveInitSever()
    ArchiveMgr:reloadArchDataInfos()
    ArchiveInit = true
  end
end

function WWWGetArchiveList()
  PlayerArchiveInitSever()
  RecheckInfosStatus = {}
  if ArchiveMgr then
    ArchiveMgr:reloadArchDataInfos()
    ArchiveInit = true
  end
  ArchiveNeedPull = {}
  ArchiveNeedPush = {}
  ArchiveUpLoadTask = {}
  ArchiveDownloadTask = {}
  ArchiveUploading = false
  ArchiveDownloading = false
  IsPlayerHadPurchase = false
  ArchiveDownloadPngMap = {}
  ServerMapList = {}
  ns_archive = {}
  ArchiveHadUploaded = 0
  ArchiveMaxNum = 0
end

function WWWGetArchive(callback)
  local size = ArchiveMgr:getArchDataInfosSize()
  for index = 0, size - 1 do
    local data = ArchiveMgr:getArchDataInfo(index)
  end
end

function GetArchivePngName(owid)
  local uin = AccountManager:getUin()
  return "data/rolearch/image/" .. owid .. ".png"
end

function GetArchiveFileName(owid)
  local uin = AccountManager:getUin()
  return "data/rolearch/u" .. uin .. "/w" .. owid .. ".p"
end

function GetArchiveJsonString(owid, uploadFlag)
  local data = ArchiveMgr:getArchDataInfoByOwid(tonumber(owid))
  local id = GetClientInfo():getDeviceID() or nil
  local tb = {}
  if data then
    tb.owid = data.owid
    tb.owname = data.owname
    tb.lastTime = data.lastTime
    tb.playTime = data.playTime
    tb.uploadFlag = uploadFlag
    tb.deviceId = id
    tb.md5 = data.md5
    tb.isOwn = data.isOwn
    tb.moneyCost = data.moneyCost
    tb.coinCost = data.coinCost
    tb.pointCost = data.pointCost
    tb.adNum = data.adNum
    tb.mode = data.mode
    tb.author = data.author
    return JSON:encode(tb), tb.author
  else
  end
end

function ArchiveGetMapList(list)
  if list == nil then
    return {}
  end
  local listMap = {}
  for index, value in ipairs(list) do
    local owid = tostring(value.owid)
    if owid then
      listMap[owid] = value
    end
  end
  return listMap
end

function GetArchiveHadUpload()
  local ret_data = {}
  local size = ArchiveMgr:getArchDataInfosSize()
  for index = 0, size - 1 do
    local data = ArchiveMgr:getArchDataInfo(index)
    if data and data.uploadFlag == true then
      table.insert(ret_data, {
        owid = data.owid,
        index = index,
        lastTime = data.lastTime
      })
    end
  end
  return ret_data
end

function ArchiveDownloadPng(owid, callback)
  if owid == nil then
    return
  end
  if ArchiveDownloadPngMap[owid] == true then
    return
  end
  ArchiveDownloadPngMap[owid] = true
  local uin = AccountManager:getUin()
  local url = g_http_root_map .. "miniw/map?act=getMapDownloadUrl&wid=" .. owid
  if ns_SRR and ns_SRR.cloud_mode == 1 then
    url = url .. "&cloud=1"
  else
    url = AddPlayableArg(url)
  end
  url = UrlAddAuth(url)
  ns_http.func.rpc(url, function(data)
    if data and type(data) == "table" then
      if data.ret == 0 and data.root and data.thumb_md5 then
        local fileName = GetArchivePngName(owid)
        local imgUrl = data.root .. data.thumb_md5 .. ".png"
        ns_http.func.downloadPng(imgUrl, fileName, nil, nil, callback)
      end
      if callback then
        callback(data)
      end
    end
    ArchiveDownloadPngMap[owid] = false
  end, nil, nil, true)
end

function PlayerArchiveStartDownloadTask()
  if ArchiveDownloading == true then
    return
  end
  ArchiveDownloading = true
  if ArchiveNeedPull ~= nil and #ArchiveNeedPull > 0 then
    ShowLoadLoopFrame2(true, "file:PlayerArchiveSlotsInterFace -- func:PlayerArchiveStartDownloadTask")
    ArchiveDownload(ArchiveNeedPull[1].owid, ArchiveNeedPull[1].callback)
  else
    ArchiveNeedPull = {}
    ArchiveDownloading = false
  end
end

function PlayerArchiveStartNextDownloadTask()
  if ArchiveNeedPull ~= nil and #ArchiveNeedPull > 0 then
    ArchiveDownloadTask[ArchiveNeedPull[1].owid] = false
    table.remove(ArchiveNeedPull, 1)
  end
  if ArchiveNeedPull ~= nil and #ArchiveNeedPull > 0 then
    ArchiveDownload(ArchiveNeedPull[1].owid, ArchiveNeedPull[1].callback)
  else
    ArchiveNeedPull = {}
    ArchiveDownloading = false
    ShowLoadLoopFrame2(false)
  end
end

function AddPlayerArchiveDownload(owid, callback)
  if type(owid) == "number" then
    owid = tostring(owid)
  end
  if owid == nil then
    return
  end
  if ArchiveDownloadTask[owid] == true then
    return
  else
    table.insert(ArchiveNeedPull, {owid = owid, callback = callback})
    PlayerArchiveStartDownloadTask()
  end
end

function PlayerArchiveStartUploadTask()
  if ArchiveUploading == true then
    return
  end
  ArchiveUploading = true
  if ArchiveNeedPush ~= nil and #ArchiveNeedPush > 0 then
    ShowLoadLoopFrame2(true, "file:PlayerArchiveSlotsInterFace -- func:PlayerArchiveStartUploadTask")
    ArchiveUpload(ArchiveNeedPush[1].owid, ArchiveNeedPush[1].callback)
  else
    ArchiveUploading = false
    ArchiveNeedPush = {}
  end
end

function PlayerArchiveStartNextUploadTask()
  if ArchiveNeedPush ~= nil and #ArchiveNeedPush > 0 then
    ArchiveUpLoadTask[ArchiveNeedPush[1].owid] = false
    table.remove(ArchiveNeedPush, 1)
  end
  if ArchiveNeedPush ~= nil and #ArchiveNeedPush > 0 then
    ArchiveUpload(ArchiveNeedPush[1].owid, ArchiveNeedPush[1].callback)
  else
    ArchiveNeedPush = {}
    ArchiveUploading = false
    ShowLoadLoopFrame2(false)
  end
end

function AddPlayerArchiveUpload(owid, callback)
  if type(owid) == "number" then
    owid = tostring(owid)
  end
  if owid == nil then
    return
  end
  if ArchiveUpLoadTask[owid] == true then
    return
  else
    table.insert(ArchiveNeedPush, {owid = owid, callback = callback})
    PlayerArchiveStartUploadTask()
  end
end

function ArchiveDownload(owid, callback)
  if type(owid) == "number" then
    owid = tostring(owid)
  end
  if owid == nil then
    return
  end
  ArchiveDownloadTask[owid] = true
  local uin = AccountManager:getUin()
  local url = PlayerArchive_Root .. "miniw/mapbag?act=pull_archive&uin=" .. uin .. "&wid=" .. owid
  url = UrlAddAuth(url)
  local fileName = GetArchiveFileName(owid)
  local haveReturn = false
  local thread = threadpool:delay(30, function()
    if haveReturn == false then
      PlayerArchiveStartNextDownloadTask()
    end
    haveReturn = true
  end)
  
  local function callBack(usrthread, code)
    haveReturn = true
    threadpool:kick(usrthread)
    if callback then
      if code == 0 then
        if gFunc_isStdioFileExist(fileName) then
          callback(0)
        end
      else
        callback(code)
      end
    end
    PlayerArchiveStartNextDownloadTask()
  end
  
  if gFunc_isStdioFileExist(fileName) then
    gFunc_deleteStdioFile(fileName)
  end
  ns_http.func.downloadFile(url, fileName, nil, callBack, thread, nil, ns_http.SecurityTypeHigh)
end

function ArchiveUpload(owid, callback)
  if type(owid) == "number" then
    owid = tostring(owid)
  end
  if owid == nil then
    return
  end
  local jsonString, author = GetArchiveJsonString(owid, true)
  if jsonString == nil or jsonString == "" then
    callback(-1)
    PlayerArchiveStartNextUploadTask()
    return
  end
  local uin = AccountManager:getUin()
  local label = ArchiveGetGameLabel()
  ArchiveUpLoadTask[owid] = true
  local url = PlayerArchive_Root .. "miniw/mapbag?&wid=" .. owid .. "&spact=push_archive&map_info=" .. jsonString .. "&author=" .. author .. "&label=" .. label
  url = url_addParams(url)
  url = UrlAddAuth(url)
  local haveReturn = false
  local thread = threadpool:delay(30, function()
    if haveReturn == false then
      callback(-1)
      PlayerArchiveStartNextUploadTask()
    end
    haveReturn = true
  end)
  
  local function callback_up_(ret1, ret2, usrthread)
    if ret2 == "progress" then
    else
      haveReturn = true
      threadpool:kick(usrthread)
      if callback == nil then
      elseif ret1 == 200 then
        if type(ret2) == "string" and string.sub(ret2, 1, 3) == "ok:" then
          local valueStr = string.sub(ret2, 4)
          local _, _, result, uploaded, maxNum = string.find(valueStr, "(.+):(.+):(.+)")
          if result and uploaded and maxNum then
            ArchiveMaxNum = tonumber(maxNum) or ArchiveMaxNum
            ArchiveHadUploaded = tonumber(uploaded) or ArchiveHadUploaded
            callback(tonumber(result) or -1)
          else
            callback(tonumber(valueStr) or -1)
          end
        else
          callback(-1)
        end
      else
        callback(-1)
      end
      PlayerArchiveStartNextUploadTask()
    end
  end
  
  local dest_file = "data/rolearch/u" .. uin .. "/w" .. owid .. ".p"
  ns_http.func.upload_md5_file(dest_file, url, callback_up_, thread)
end

function ArchiveCancelUpload(owid, callback, author)
  if type(owid) == "number" then
    owid = tostring(owid)
  end
  if owid == nil then
    return
  end
  ShowLoadLoopFrame2(true, "file:PlayerArchiveSlotsInterFace -- func:ArchiveCancelUpload")
  local uin = AccountManager:getUin()
  local label = ArchiveGetGameLabel()
  local url = PlayerArchive_Root .. "miniw/mapbag?&act=remove_archive&wid=" .. owid .. "&author=" .. author .. "&label=" .. label
  url = UrlAddAuth(url)
  local haveReturn = false
  local thread = threadpool:delay(30, function()
    if haveReturn == false then
      ShowLoadLoopFrame2(false)
      callback(-1)
    end
    haveReturn = true
  end)
  ns_http.func.rpc(url, function(data, usrthread)
    haveReturn = true
    threadpool:kick(usrthread)
    ShowLoadLoopFrame2(false)
    if data and type(data) == "table" then
      ArchiveMaxNum = data.max or ArchiveMaxNum
      ArchiveHadUploaded = data.uploaded or ArchiveHadUploaded
      if callback then
        callback(data.result or -1)
      end
    else
      callback(-1)
    end
  end, thread, nil, true)
end

function CheckArchiveInfoInServer(owid)
  local id = tostring(owid)
  return ServerMapList[id] == nil
end

function GetPlayerArchiveMaxNum()
  return ArchiveMaxNum
end

function GetPlayerArchiveUploaded()
  return ArchiveHadUploaded
end

function SetPlayerPurchaseFlag(flag, type, num)
  IsPlayerHadPurchase = flag
  if flag == false then
    ArchiveCostNum.MiniCoin = 0
    ArchiveCostNum.MiniMoney = 0
    ArchiveCostNum.MiniPoint = 0
    ArchiveCostNum.AdNum = 0
  elseif type == ArchiveCostType.MiniCoin then
    ArchiveCostNum.MiniCoin = ArchiveCostNum.MiniCoin + num
  elseif type == ArchiveCostType.MiniMoney then
    ArchiveCostNum.MiniMoney = ArchiveCostNum.MiniMoney + num
  elseif type == ArchiveCostType.MiniPoint then
    ArchiveCostNum.MiniPoint = ArchiveCostNum.MiniPoint + num
  elseif type == ArchiveCostType.MiniAd then
    ArchiveCostNum.AdNum = ArchiveCostNum.AdNum + num
  end
end

function ArchiveGetPlayerPurchaseFlag()
  return IsPlayerHadPurchase
end

function GameEndUploadArchive(owid, needMessage)
  if ArchiveMgr then
    local str = tostring(owid)
    if needMessage == false then
      AddPlayerArchiveUpload(str, function(result)
        if result == 0 then
          ArchiveMgr:resetArchDataInfoUploadFlag(owid, true)
        elseif result == 1 then
          ShowGameTips(GetS(34627), 3)
        else
          ShowGameTips(GetS(34643), 3)
        end
      end)
    else
      MessageBox(4, GetS(34641), function()
        AddPlayerArchiveUpload(str, function(result)
          if result == 0 then
            ArchiveMgr:resetArchDataInfoUploadFlag(owid, true)
          elseif result == 1 then
            ShowGameTips(GetS(34627), 3)
          else
            ShowGameTips(GetS(34643), 3)
          end
        end)
      end, nil, nil, nil, true)
    end
  end
end

function ArchiveGetGameLabel(owid)
  local mode = 0
  if IsRoomClient() then
    if RoomInteractiveData then
      mode = RoomInteractiveData.cur_gameLabel
    end
  else
    local worldDesc = AccountManager:findWorldDesc(owid)
    local serMapInfo
    if not worldDesc then
      serMapInfo = GetMapInfoFromCache and GetMapInfoFromCache(owid) or nil
      if serMapInfo then
        mode = serMapInfo.label
      end
    elseif worldDesc.realowneruin == AccountManager:getUin() then
      local open = worldDesc.open or 0
      if 0 < open then
        mode = worldDesc.gameLabel
      else
        mode = 10
      end
    else
      mode = worldDesc.gameLabel
    end
  end
  mode = mode or 0
  return mode
end

function ArchiveGetIsOwn()
  local ownMap = 0
  if AccountManager then
    local worldDesc = AccountManager:getCurWorldDesc()
    if worldDesc and worldDesc.realowneruin == AccountManager:getUin() then
      ownMap = 1
    end
  end
  return ownMap
end

function ArchiveGetCost()
  return ArchiveCostNum.MiniMoney, ArchiveCostNum.MiniCoin, ArchiveCostNum.MiniPoint, ArchiveCostNum.AdNum
end

function ArchiveGameEnvent(owid, time, type, t)
end

function ArchiveCheckPlayerBack()
  if not ClientBackpack or not DefMgr then
    return 0
  end
  for i = 1, BACK_PACK_GRID_MAX do
    local grid_index = BACKPACK_START_INDEX + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    if 0 < itemId then
      local itemDef = ItemDefCsv:get(itemId)
      if not itemDef then
        return 1
      end
    end
  end
  for i = 1, MAX_SHORTCUT do
    local grid_index = ClientBackpack:getShortcutStartIndex() + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    if 0 < itemId then
      local itemDef = ItemDefCsv:get(itemId)
      if not itemDef then
        return 1
      end
    end
  end
  for i = 1, 5 do
    local grid_index = EQUIP_START_INDEX + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    if 0 < itemId then
      local itemDef = ItemDefCsv:get(itemId)
      if not itemDef then
        return 1
      end
    end
  end
  return 0
end

function GetGameMapModeType()
  if not CurWorld then
    return 0
  end
  if CurWorld:isFreeMode() then
    return 6
  elseif CurWorld:isSurviveMode() then
    return 0
  elseif CurWorld:isCreativeMode() then
    return 1
  elseif CurWorld:isExtremityMode() then
    return 2
  elseif CurWorld:isCreateRunMode() then
    return 3
  elseif CurWorld:isGameMakerMode() then
    return 4
  elseif CurWorld:isGameMakerRunMode() then
    return 5
  end
end

function ArchiveLoadGameEnvent()
  if not WorldMgr or not AccountManager then
    return
  end
  local isOwn = ArchiveGetIsOwn()
  local singal = AccountManager:getMultiPlayer() > 0 and 1 or 0
  local curOwid = WorldMgr:getFromWorldID()
  local label = ArchiveGetGameLabel(curOwid)
  local isHave = false
  local type = 0
  if isOwn == 1 then
    type = singal == 0 and 1 or 3
  else
    type = singal == 0 and 2 or 4
  end
  local data = ArchiveMgr:getArchDataInfoByOwid(curOwid)
  isHave = data == nil and 0 or 1
  local mode = GetGameMapModeType()
  local notGet = -1
  if isHave == 1 then
    notGet = ArchiveMgr:getArchiveItemNotGet() and 1 or 0
  end
end

function PlayerArchiveUploadMapEvent(worldinfo, label)
  local state, attr, cloud = GetMapArchiveSetting(worldinfo.worldid)
  local is_developer = g_DeveloperInfo
  local uin = AccountManager:getUin()
  if is_developer == nil then
    is_developer = AccountManager:dev_developer_info(uin) == ErrorCode.OK
  end
  if state == 0 then
    attr = -1
    cloud = -1
  end
end

function ReqDownloadArchiveFile(owid)
  local key = "" .. owid
  if RecheckInfosStatus[key] and RecheckInfosStatus[key] == 0 then
    return
  end
  local url = PlayerArchive_Root .. "miniw/mapbag?act=get_archive_info_by_wid&wid=" .. owid
  url = UrlAddAuth(url)
  RecheckInfosStatus[key] = 1
  ns_http.func.rpc(url, function(ret, userthread)
    if ret and ret.ret == 0 and ret.data and ret.data ~= "" and ArchiveMgr then
      local list = {}
      list[key] = ret.data
      local listMapLocal = ArchiveGetMapList(GetArchiveHadUpload())
      local deviceId = GetClientInfo():getDeviceID() or nil
      for index, value in pairs(listMapLocal) do
        if not list[index] and value.owid then
          ArchiveMgr:resetArchDataInfoUploadFlag(value.owid, false)
        end
      end
      for index, value in pairs(list) do
        if key == index then
          local serverItem = JSON:decode(value)
          local owid = tostring(serverItem.owid)
          if owid then
            local function callBack(ret)
              if ret then
                if ret == 0 then
                  ServerMapList[owid] = value
                  
                  ArchiveMgr:addArchDataByJson(serverItem.owid, value)
                  if RecheckInfosStatus[key] ~= 1 then
                    local uin = AccountManager:getUin()
                    if RecheckInfosStatus[key] == 2 then
                      ArchiveMgr:UgcModeLoadCloudVar(uin)
                    elseif RecheckInfosStatus[key] == 3 then
                      local player = WorldMgr and WorldMgr:getPlayerByUin(uin)
                      if player then
                        ArchiveMgr:loadRoleArchData(player, tonumber(key))
                      end
                    elseif RecheckInfosStatus[key] == 4 then
                      ArchiveMgr:syncPlayerArch2Host(tonumber(key))
                    end
                  end
                  RecheckInfosStatus[key] = 0
                else
                end
              else
                RecheckInfosStatus[key] = 0
              end
            end
            
            if listMapLocal[owid] ~= nil then
              local localValue = listMapLocal[owid]
              if serverItem.deviceId == nil or serverItem.deviceId ~= deviceId then
                AddPlayerArchiveDownload(owid, callBack)
              elseif serverItem.lastTime > localValue.lastTime then
                AddPlayerArchiveDownload(owid, callBack)
              else
                RecheckInfosStatus[key] = 0
              end
            else
              AddPlayerArchiveDownload(owid, callBack)
            end
          end
        end
      end
    else
      RecheckInfosStatus[key] = 0
    end
  end, nil, nil, false)
end

function CheckPlayerArchiveLoalFile(itype)
  if WorldMgr then
    local key = WorldMgr:getFromWorldID()
    if RecheckInfosStatus[key] and RecheckInfosStatus[key] == 1 then
      RecheckInfosStatus[key] = RecheckInfosStatus[key] + itype
    end
  end
end
