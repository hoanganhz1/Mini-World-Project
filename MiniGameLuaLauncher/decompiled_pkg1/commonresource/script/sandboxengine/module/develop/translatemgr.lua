if not Class then
  assert(false)
  return
end
local TranslateMgr = Class("TranslateMgr")
local print = _G.print

function TranslateMgr:Init()
  self.worldTranslateFromServer = {}
  self.md5FileName = nil
  self.isNotOpen = get_game_env() < 10
  self.isForCreateRoom = false
  self.justUseKey = false
end

function TranslateMgr:GetResUrl(node, dir, md5, extra)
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

function TranslateMgr:getMD5FileName()
  local curStatus = WorldStringTranslateMgr:getTranslateStatus()
  if TRANSLATE_STATUS_NONE ~= curStatus or self.justUseKey then
    return self.md5FileName
  end
end

function TranslateMgr:googleLanCodeToClientNum(code)
  local cfg = {}
  return cfg[code]
end

function TranslateMgr:setIsCreateRoom(flg)
  self.isForCreateRoom = flg
end

function TranslateMgr:IsJustUsekey()
  return self.justUseKey
end

function TranslateMgr:clientLangNumToGoogleCode(lang)
  local cfg = {
    [0] = "zh",
    [1] = "en",
    [2] = "zh-TW",
    [3] = "th",
    [4] = "es",
    [5] = "pt",
    [6] = "fr",
    [7] = "ja",
    [8] = "ar",
    [9] = "ko",
    [10] = "vi",
    [11] = "ru",
    [12] = "tr",
    [13] = "it",
    [14] = "de",
    [15] = "id",
    [16] = "ms"
  }
  return cfg[lang] or "en"
end

function TranslateMgr:downTranslateFile(translateInfo, owid, needLoad)
  if self.isNotOpen then
    return
  end
  MiniLog("HarkeyM downTranslateFile begin:", owid, translateInfo)
  self.justUseKey = false
  if needLoad then
    WorldStringTranslateMgr:clearTranslate()
    WorldStringTranslateMgr:setTranslateStatus(TRANSLATE_STATUS_NONE)
  end
  if not translateInfo then
    return
  end
  local strCode = GetClientInfo():getLanguageCode()
  local md5 = translateInfo[strCode]
  if md5 == nil then
    local lang = GetClientInfo():getLanguageId()
    strCode = self:clientLangNumToGoogleCode(lang)
    md5 = translateInfo[strCode]
  end
  if md5 == nil and self.isForCreateRoom then
    needLoad = false
    self.justUseKey = true
    strCode, md5 = next(translateInfo)
    MiniLog("HarkeyM downTranslateFile for createRoom")
  end
  MiniLog("HarkeyM downTranslateFile code md5", strCode, md5)
  if md5 and owid then
    self.md5FileName = md5
    local url = self:GetResUrl(translateInfo.node, translateInfo.dir, md5)
    if not gFunc_isStdioDirExist("data/http/translate/") then
      gFunc_makeStdioDir("data/http/translate/")
    end
    local temp = "data/http/translate/" .. md5
    local folder = "data/http/translate/" .. md5
    if gFunc_isFileExist(temp) then
      print("translateZip has down!")
      if needLoad then
        self:loadFileFromZip(url, temp, folder)
      end
      return
    end
    local userData = {
      url = url,
      tmpFile = temp,
      owid = owid,
      needLoad = needLoad,
      folder = folder
    }
    if needLoad then
      WorldStringTranslateMgr:setTranslateStatus(TRANSLATE_STATUS_LOADING)
    end
    userData.gid = (needLoad or self.justUseKey) and gen_gid()
    ns_http.func.downloadFile(url, temp, md5, function(ret, val)
      self:downTranslateFileEnd(val, userData)
    end)
    if userData.gid then
      threadpool:work(function()
        print("userData.gid", userData.gid)
        threadpool:wait(userData.gid, 6)
        local curStatus = WorldStringTranslateMgr:getTranslateStatus()
        if TRANSLATE_STATUS_DONE ~= curStatus then
          WorldStringTranslateMgr:setTranslateStatus(TRANSLATE_STATUS_NONE)
        end
      end)
    end
  else
    MiniLog("downTranslateFile code not exist")
  end
end

function TranslateMgr:downTranslateFileEnd(val, userData)
  print("downTranslateFileEnd param:", userData.owid, val)
  if val == 0 and userData.needLoad then
    self:loadFileFromZip(userData.url, userData.tmpFile, userData.folder)
  end
  if userData.gid then
    threadpool:notify(userData.gid, ErrorCode.OK, "Ok")
  end
end

function TranslateMgr:loadFileFromZip(url, zipFile, folder)
  if self.isNotOpen then
    return
  end
  print("TranslateMgr:loadFileFromZip", folder)
  local jsonFile = zipFile
  if not gFunc_isStdioFileExist(jsonFile) then
    print("loadFileFromZip jsonFile not exist!", jsonFile)
    return
  end
  if WorldStringTranslateMgr:loadTransLateJson(jsonFile) then
    WorldStringTranslateMgr:setCurUrl(url)
    MiniLog("TranslateMgr:loadFileFromZip load json ok!", jsonFile)
  else
    print("TranslateMgr:loadFileFromZip load json error!", jsonFile)
  end
  print("TranslateMgr:loadFileFromZip load json ok!", jsonFile)
end

function TranslateMgr:insertTranslateInfo(fromowid, owid)
  if self.isNotOpen then
    return
  end
  print("TranslateMgr:insertTranslateInfo", fromowid, owid)
  fromowid = tonumber(fromowid)
  owid = tonumber(owid)
  local infos = self.worldTranslateFromServer[fromowid]
  if infos == nil then
    return
  end
  local worldDesc = AccountManager:findWorldDesc(owid)
  if nil == worldDesc then
    return
  end
  local shareVersion = worldDesc.shareVersion
  if not infos[shareVersion] then
    return
  end
  CSOWorldMgr:loadDescExt(owid)
  CSOWorldMgr:UpdateWDescExt(owid, "serverTransInfo", infos[shareVersion])
  CSOWorldMgr:saveWDescExtToFile(owid, true)
  self:downTranslateFile(infos[shareVersion], owid, false)
end

function TranslateMgr:setMapTransInfo(fromowid, transInfo, shareVersion)
  if self.isNotOpen then
    return
  end
  if not (fromowid and transInfo and not (tonumber(fromowid) <= 0) and shareVersion) or not transInfo.node then
    return
  end
  local md5 = transInfo.en or transInfo.vi
  print("TranslateMgr:setMapTransInfo", fromowid, transInfo, shareVersion)
  self.worldTranslateFromServer[fromowid] = self.worldTranslateFromServer[fromowid] or {}
  self.worldTranslateFromServer[fromowid][shareVersion] = transInfo
end

function TranslateMgr:getMapTransInfo(desc)
  if desc and desc.shareVersion then
    local owid = desc.fromowid ~= 0 and desc.fromowid or desc.worldid
    local infos = self.worldTranslateFromServer[owid]
    if infos and infos[desc.shareVersion] then
      return infos[desc.shareVersion]
    end
  end
  if desc and desc.worldid then
    local localTranslate = CSOWorldMgr:GetWDescExtValue(desc.worldid, "serverTransInfo")
    if localTranslate then
      return localTranslate
    end
  end
end

function TranslateMgr:downloadWorldTranslate(owid, multiplayer)
  if self.isNotOpen then
    return
  end
  MiniLog("TranslateMgr:downloadWorldTranslate", owid)
  WorldStringTranslateMgr:clearTranslate()
  WorldStringTranslateMgr:setTranslateStatus(TRANSLATE_STATUS_NONE)
  local desc = owid and AccountManager:findWorldDesc(owid)
  if not desc then
    return
  end
  local myUin = AccountManager:getUin()
  local worldUin = desc.realowneruin or desc.owneruin
  if myUin == worldUin and not multiplayer then
    MiniLog("TranslateMgr:downloadWorldTranslate is MyWorld!!")
    return
  end
  if desc.worldtype and desc.worldtype == 4 then
    MiniLog("TranslateMgr:downloadWorldTranslate is create mod map!!")
    return
  end
  local translate = self:getMapTransInfo(desc)
  MiniLog("TranslateMgr:downloadWorldTranslate translate", translate)
  if not translate then
    MiniLog("TranslateMgr:downloadWorldTranslate no translate!!")
    return
  end
  self:downTranslateFile(translate, desc.worldid, true)
end

function TranslateMgr:downRoomTranslate()
  if self.isNotOpen then
    return
  end
  WorldStringTranslateMgr:clearTranslate()
  WorldStringTranslateMgr:setTranslateStatus(TRANSLATE_STATUS_NONE)
  local roomDesc = RoomManager.getCloudServerRoomExtraData and RoomManager:getCloudServerRoomExtraData() or ""
  local ret, roomDesc = pcall(JSON.decode, JSON, roomDesc)
  if not ret then
    print("[downRoomTranslate] ExtraData not json")
    return
  end
  print("[downRoomTranslate] roomDesc", roomDesc)
  local translate = roomDesc and roomDesc.translate
  if not translate then
    print("[downRoomTranslate] no translate!!")
    return
  end
  if type(translate) == "string" then
    ret, translate = pcall(JSON.decode, JSON, translate)
  end
  if not translate then
    print("[downRoomTranslate] no translate2!!")
    return
  end
  self:downTranslateFile(translate, CurrentCloudRoomFromowid, true)
end

function TranslateMgr:downTranslateForEnterRoom()
  if self.isNotOpen then
    return
  end
  if not g_ScreenshotShareRoomDesc or not g_ScreenshotShareRoomDesc.extraData then
    print("[downTranslateForEnterRoom] no shot roomDesc!!")
    return
  end
  local ret, extraData = pcall(JSON.decode, JSON, g_ScreenshotShareRoomDesc.extraData)
  if not extraData then
    print("[downTranslateForEnterRoom] no extraData!!")
    return
  end
  local fromowid = tonumber(g_ScreenshotShareRoomDesc.map_type)
  local shareVersion = tonumber(extraData.map_version)
  print("[downTranslateForEnterRoom] shareVersion", shareVersion, fromowid)
  local translate = self:getMapTransInfo({shareVersion = shareVersion, fromowid = fromowid})
  if not translate then
    threadpool:work(function()
      translate = self:downTranslateFromExtr(extraData)
      self:setMapTransInfo(fromowid, translate, shareVersion)
    end)
  end
  if not translate then
    print("[downTranslateForEnterRoom] no translate!!")
    return
  end
  self:downTranslateFile(translate, fromowid, true)
end

function TranslateMgr:uploadTranslateForMultiplay(owid)
  print("[uploadTranslateForMultiplay]", owid)
  self:uploadTranslateInfo(owid, function(...)
    onRoomTranslateInfoUploaded(...)
  end)
end

function TranslateMgr:uploadTranslateInfo(owid, callBack)
  print("[uploadTranslateInfo]", owid)
  local desc = owid and AccountManager:findWorldDesc(owid)
  if not desc then
    print("uploadTranslateInfo not find this world", owid)
    callBack()
    return
  end
  local translate = self:getMapTransInfo(desc)
  if translate and type(translate) == "table" and next(translate) then
    local info = {}
    info.uploadDir = string.format("data/w%s/", "" .. owid)
    info.uploadFile = string.format("data/w%s/translateInfoToUpload", "" .. owid)
    info.callBack = callBack
    if not gFunc_isStdioDirExist(info.uploadDir) then
      print("uploadTranslateInfo world dir not exist")
      callBack()
      return
    end
    local strTrans = JSON:encode(translate)
    gFunc_writeTxtFile(info.uploadFile, strTrans)
    if not gFunc_isFileExist(info.uploadDir) then
      print("uploadTranslateInfo file not exist")
      callBack()
      return
    end
    self:reqPreUploadUrl(function(content)
      if type(content) == "string" and string.find(content, "ok:") == 1 then
        info.uploadurl = string.sub(content, 4)
        if #info.uploadurl > 0 then
          info.uploadurl = string.gsub(info.uploadurl, "[ \r\n\t]", "")
        end
        local startIdx = string.find(info.uploadurl, "?")
        local paramStr = string.sub(info.uploadurl, startIdx + 1)
        local params = StringSplit(paramStr, "&") or {}
        local node, dir = "", ""
        for i, value in ipairs(params) do
          if string.sub(value, 1, 5) == "node=" then
            node = string.sub(value, 6)
          elseif string.sub(value, 1, 4) == "dir=" then
            dir = string.sub(value, 5)
          end
        end
        if node == "" or dir == "" then
          print("uploadTranslateInfo reqPreUploadUrl node dir", node, dir)
          callBack()
          return
        end
        if #mapservice.thumbnailServers == 0 then
          print("uploadTranslateInfo #(mapservice.thumbnailServers) == 0 ")
          callBack()
          return
        end
        local md5 = gFunc_getSmallFileMd5(info.uploadFile)
        local downloadServer = string.gsub(mapservice.thumbnailServers[1], "%%d", node)
        info.downloadurl = downloadServer .. node .. "/" .. dir .. "/" + md5
        print("uploadTranslateInfo upload url   =", info.uploadurl)
        print("uploadTranslateInfo download url =", info.downloadurl)
        self:reqUploadTempFile(info)
      else
        print("uploadTranslateInfo reqPreUploadUrl error")
        callBack()
        return
      end
    end)
  else
    print("uploadTranslateInfo not translate")
    callBack()
  end
end

function TranslateMgr:reqPreUploadUrl(callBack)
  local requrl = ""
  if GetClientInfo():isPureServer() == true then
    local uin = AccountManager:getUin()
    local curtimestamp = getServerTime()
    local m_s2, m_s2t = CSOWorld:getS2("", "")
    local authbuf = string.format("%d%s%d", curtimestamp, m_s2, uin)
    local auth = gFunc_getmd5(authbuf)
    requrl = string.format("%s/miniw/map/?act=upload_pre_time&auth=%s&time=%u&uin=%d&s2t=%s", CSOWorld:getMapServer(), auth, curtimestamp, uin, m_s2t)
  else
    requrl = getUploadTempPreUrl("time")
  end
  print("reqUploadUrl = '%s'", requrl)
  ns_http.func.rpc_string_raw(requrl, function(content)
    callBack(content)
  end, {})
end

function TranslateMgr:findMd5StrFromCDNUrl(url)
  if type(url) ~= "string" then
    return false
  end
  local startIndex, endIndex = 0, 0
  local startIndex = string.find(url:reverse(), "%/")
  if not startIndex then
    return false
  end
  startIndex = #url - startIndex + 2
  endIndex = startIndex + 32 - 1
  if startIndex < 1 or endIndex > #url then
    return false
  end
  local str = string.sub(url, startIndex, endIndex)
  print("findMd5StrFromCDNUrl md5:", str)
  return string.match(str, "[A-Fa-f0-9]+", 1) == str, str
end

function TranslateMgr:reqUploadTempFile(info)
  print("[reqUploadTempFile] ", info)
  ns_http.func.upload_md5_file(info.uploadFile, info.uploadurl, function(code, content, userdata)
    if content == "progress" then
      if code < 0 then
        info.callBack()
      else
      end
    elseif code == 200 then
      print("reqUploadTempFile finish, resp=", content)
      if string.find(content, "ok:") == 1 or string.find(content, "ok,") == 1 then
        info.callBack(0, info.downloadurl)
      else
        info.callBack()
      end
    end
  end, {})
end

function TranslateMgr:downTranslateFromExtr(extraData)
  if self.isNotOpen then
    return
  end
  print("[downTranslateFromExtr]", extraData.translate)
  if extraData and extraData.translate and type(extraData.translate) == "string" and extraData.translate ~= "" then
    local url = extraData.translate
    local ok, md5 = self:findMd5StrFromCDNUrl(url)
    if ok then
    else
      md5 = os.time()
    end
    local tarFile = g_download_root .. md5
    
    local function getDataFromMd5File()
      if gFunc_isFileExist(tarFile) and gFunc_getSmallFileMd5(tarFile) == md5 then
        local jsonStr = gFunc_readTxtFile(tarFile)
        local ret, data = pcall(JSON.decode, JSON, jsonStr)
        if ret and type(data) == "table" and next(data) then
          return data
        end
      end
    end
    
    local retData = getDataFromMd5File()
    if retData then
      return retData
    end
    local gid = gen_gid()
    ns_http.func.downloadFile(url, tarFile, md5, function(ret, val)
      MiniLog("downTranslateFromExtr param:", tarFile, val)
      retData = getDataFromMd5File()
      threadpool:notify(gid, ErrorCode.OK, "Ok")
    end)
    threadpool:wait(gid, 6)
    return retData
  end
end

function TranslateMgr:getInfoWhenNoWorldInfo(owid)
  self.getMapGidInfo = self.getMapGidInfo or {}
  if self.getMapGidInfo.gid then
    return
  end
  print("TranslateMgr:getInfoWhenNoWorldInfo client no WorldInfo", owid)
  self.getMapGidInfo.gid = gen_gid()
  ReqMapInfo({owid}, function(maps, userdata)
    if self.getMapGidInfo.gid then
      threadpool:notify(self.getMapGidInfo.gid, ErrorCode.OK, "Ok")
      self.getMapGidInfo.gid = nil
    end
  end, {}, {"normal", "select"})
  if self.getMapGidInfo.gid then
    threadpool:wait(self.getMapGidInfo.gid, 6)
  end
  self.getMapGidInfo = {}
end

function TranslateMgr:getLetterTranslate(title, content)
  local transTitle, transContent
  if title then
    local titleMd5Str = WorldStringTranslateMgr:getMd5String(title)
    local translateTitleKey = "letter_title_" .. ITEM_LETTERS .. "_" .. titleMd5Str
    transTitle = WorldStringTranslateMgr:getTransStrByKey(TRANSLATE_TYPE_LETTER, translateTitleKey, title)
  end
  if content then
    local contextMd5Str = WorldStringTranslateMgr:getMd5String(content)
    local translateContentKey = "letter_content_" .. ITEM_LETTERS .. "_" .. contextMd5Str
    transContent = WorldStringTranslateMgr:getTransStrByKey(TRANSLATE_TYPE_LETTER, translateContentKey, content)
  end
  return transTitle, transContent
end

function TranslateMgr:getBookTitleTranslate(title, pageindex)
  local transTitle
  if title then
    local titleMd5Str = WorldStringTranslateMgr:getMd5String(title)
    local translateTitleKey = "book_title_" .. ITEM_BOOK .. "_" .. titleMd5Str
    if pageindex then
      translateTitleKey = "bookletter_title_" .. ITEM_BOOK .. "_" .. pageindex .. "_" .. titleMd5Str
    end
    transTitle = WorldStringTranslateMgr:getTransStrByKey(TRANSLATE_TYPE_BOOK, translateTitleKey, title)
  end
  return transTitle
end

function TranslateMgr:getBookContentTranslate(content, pageindex)
  local transContent
  if content then
    local contentMd5Str = WorldStringTranslateMgr:getMd5String(content)
    local translateContentKey = "book_content_" .. ITEM_BOOK .. "_" .. contentMd5Str
    if pageindex then
      translateContentKey = "bookletter_content_" .. ITEM_BOOK .. "_" .. pageindex .. "_" .. contentMd5Str
    end
    transContent = WorldStringTranslateMgr:getTransStrByKey(TRANSLATE_TYPE_BOOK, translateContentKey, content)
  end
  return transContent
end

function TranslateMgr:getBluePrintTranslate(sheetName)
  local transSheetName
  if sheetName then
    local sheetNameMd5Str = WorldStringTranslateMgr:getMd5String(sheetName)
    local translateSheetNameKey = "blueprint_" .. ITEM_BLUEPRINT .. "_" .. sheetNameMd5Str
    transSheetName = WorldStringTranslateMgr:getTransStrByKey(TRANSLATE_TYPE_BLUE_PRINT, translateSheetNameKey, sheetName)
  end
  return transSheetName
end

function TranslateMgr:getInstructionChipTranslate(title)
  local transTitle
  if title then
    local titleMd5Str = WorldStringTranslateMgr:getMd5String(title)
    local translateTitleKey = "macrochip_" .. ITEM_INSTRUCTION .. "_" .. titleMd5Str
    transTitle = WorldStringTranslateMgr:getTransStrByKey(TRANSLATE_TYPE_WSB_INSTRUCTION_CHIP, translateTitleKey, title)
  end
  return transTitle
end

function TranslateMgr:getWorkShopTranslate(itemId, itemName, itemDesc)
  local transItemName, transItemDesc
  if itemName then
    local nameMd5Str = WorldStringTranslateMgr:getMd5String(itemName)
    local translateTitleKey = "machinecapsule_name_" .. itemId .. "_" .. nameMd5Str
    transItemName = WorldStringTranslateMgr:getTransStrByKey(TRANSLATE_TYPE_MACHINE_CAPSULE, translateTitleKey, itemName)
  end
  if itemDesc then
    local descMd5Str = WorldStringTranslateMgr:getMd5String(itemDesc)
    local translateTitleKey = "machinecapsule_desc_" .. itemId .. "_" .. descMd5Str
    transItemDesc = WorldStringTranslateMgr:getTransStrByKey(TRANSLATE_TYPE_MACHINE_CAPSULE, translateTitleKey, itemDesc)
  end
  return transItemName, transItemDesc
end

function TranslateMgr:getMsgBoardTranslate(posX, posY, posZ, objId, msg)
  if type(posX) ~= "number" or type(posY) ~= "number" or type(posZ) ~= "number" or type(objId) ~= "number" then
    return msg
  end
  if not msg then
    return msg
  end
  local boardTransKey = "board_" .. posX .. "_" .. posY .. "_" .. posZ .. "_" .. objId
  local transBoardMsg = WorldStringTranslateMgr:getTransStrByKey(TRANSLATE_TYPE_MESSAGE_BOARD, boardTransKey, msg)
  if transBoardMsg then
    return transBoardMsg
  end
  return nil
end

function TranslateMgr:getGameIntroTranslate(page, gameIntroTxt)
  if not gameIntroTxt then
    return gameIntroTxt
  end
  if type(page) ~= "number" then
    return gameIntroTxt
  end
  local introMd5Str = WorldStringTranslateMgr:getMd5String(gameIntroTxt)
  local transKey = "game_intro_" .. page .. "_" .. introMd5Str
  local transGameIntro = WorldStringTranslateMgr:getTransStrByKey(TRANSLATE_TYPE_GAME_INTRO, transKey, gameIntroTxt)
  if transGameIntro then
    return transGameIntro
  end
  return nil
end
