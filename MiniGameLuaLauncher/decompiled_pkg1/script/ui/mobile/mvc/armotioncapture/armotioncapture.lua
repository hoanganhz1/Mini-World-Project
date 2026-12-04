local ResTypeEnum = _G.g_enum_comm.ResCenter.ResType
local MotionTypeEnum = _G.g_enum_comm.MotionType
local MotionFromEnum = _G.g_enum_comm.ResCenter.MotionFrom
MotionAudit_Status = {
  ACT_CHECK_STATE = {
    INIT = 0,
    REVIEWING = 1,
    REVIEWED = 2,
    CHECKED = 3,
    PADON = 4
  },
  ACT_CHECK_RESULT = {
    OK = 0,
    PORNOGRAPHIC = 1,
    POLITICS = 2,
    VIOLENCE = 3,
    STEAL = 4,
    EXTERNALHANGING = 5,
    ADVERTISEMENT = 6,
    CHEAT = 7,
    OTHER = 8
  }
}
MotionDataType = {SINGLE = 1, GROUP = 2}
ARMotionCapture = {
  MotionsList = {},
  MotionsData = {},
  MotionFileCount = 0,
  MotionFileUploadCount = 0,
  MotionFileSizeCount = 0,
  MotionFileList = {},
  MotionFileData = {},
  MotionDataReqState = 0,
  MotionDataReqList = {},
  OffMotionData = {},
  SeatConfig = {},
  ReviewerConfig = {},
  SeatUpType = {SEAT_TOKEN = 1},
  OwnSeatCount = 0,
  CurUseSeatID = {},
  SeatData = {},
  MapMotionData = {},
  CurSeatData = {},
  DownLoadList = {},
  DownLoadHandle = nil,
  IsDownLoading = false,
  UpLoadList = {},
  UpLoadHandle = nil,
  IsUpLoading = false,
  MotionReferences = {},
  MapMotionReferences = {},
  isInModelMap = false
}

function ARMotionCapture:PlayCustomAnim(actorBody, motionId, isLoop, from)
  if from and from == MotionFromEnum.OFFICIAL then
    motionId = tonumber(motionId)
  else
    motionId = CustomMotionMgr:findCusMotionID(motionId)
  end
  if motionId then
    actorBody = tolua.cast(actorBody, "ActorBody")
    actorBody:playAnimByMotionId(motionId, isLoop)
  end
end

function ARMotionCapture:ClearData()
  self.OwnSeatCount = 0
  self.SeatData = {}
  self.CurSeatData = {}
  self.MotionsList = {}
  self.MotionsData = {}
  self.MotionFileList = {}
  self.MotionFileData = {}
  self.MotionDataReqList = {}
  self.CurUseSeatID = {}
  self.MapMotionData = {}
  self.MotionFileCount = 0
  self.MotionFileUploadCount = 0
  self.MotionFileSizeCount = 0
  self.ReviewerConfig = {}
end

function ARMotionCapture:ReLoadData()
  ARMotionCapture:Init()
  ARMotionCapture:LoadSelfSeatData()
end

function ARMotionCapture:GetDataByKey(key)
  return ARMotionCapture[key]
end

function ARMotionCapture:Init()
  self:LoadOfficialMotionConfig()
  threadpool:work(function()
    self:LoadMotionFileList()
  end)
end

function ARMotionCapture:GetOffcMotionsData()
  return self.OffMotionData
end

function ARMotionCapture:GetOffcMotion(id)
  return self.OffMotionData[id]
end

function ARMotionCapture:GetResUrl(node, dir, md5)
  if not (node and dir) or not md5 then
    return ""
  end
  if type(mapservice.thumbnailServers) ~= "table" or not mapservice.thumbnailServers[1] then
    return ""
  end
  local url = ServerUrlReplaceNode(mapservice.thumbnailServers[1], node) .. tostring(node) .. "/" .. dir .. "/" .. md5
  return url
end

function ARMotionCapture:LoadOfficialMotionConfig()
  if next(self.OffMotionData) then
    return
  end
  local count = DefMgr:getRoleActionNum()
  for i = 1, count do
    local def = DefMgr:getRoleActionDef(i - 1)
    local skin = {}
    skin.ID = def.ID
    skin.Name = def.Name
    skin.SkinID = def.SkinID
    skin.CharacterID = def.CharacterID
    skin.ActionID = def.ActionID
    skin.Toaction = def.Toaction
    skin.Tomodel = def.Tomodel
    skin.Close = def.Close
    skin.FileSize = 0
    skin.From = MotionFromEnum.OFFICIAL
    skin.NeedDownload = false
    skin.MotionID = def.Toaction
    skin.Type = def.Type
    skin.StringID = def.StringID
    self.OffMotionData[skin.ID] = skin
  end
end

function ARMotionCapture:GetFilePath(fileName, libType)
  if not fileName or string.len(fileName) <= 0 then
    return nil
  end
  if libType and MAP_MODEL_CLASS == libType then
    local owid = self:getCurWorldId()
    if 0 == owid then
      return nil
    end
    return "data/w" .. owid .. "/custommotion/" .. fileName .. ".cmt"
  end
  return "data/custommotion/" .. fileName .. ".cmt"
end

function ARMotionCapture:CallbackUpLoadMotionFile(seatid, callback)
  if not seatid then
    return
  end
  local seatData = self:GetSeatData(seatid)
  if seatData and seatData.Motion then
    for k, v in pairs(seatData.Motion) do
      local motionID = v.ID
      local motionData = self:GetMotionFileData(motionID)
      if motionData and motionData.NeedUpload then
        local param = {motionID = motionID}
        if callback then
          function param.callback_param(ret)
            if ret == ErrorCode.OK then
              callback(nil, motionData)
            else
              ShowGameTipsWithoutFilter(GetS(20487))
            end
          end
        end
        self:UpLoadMotionFile(param)
      elseif motionData and callback then
        callback(nil, motionData)
      end
    end
  end
end

function ARMotionCapture:DeleteMotionFile(path)
  gFunc_deleteStdioFile(path)
end

function ARMotionCapture:CancleMotionFile(motionsID)
  local motionsData = self:GetSingleMotionData(motionsID)
  if not motionsData then
    return
  end
  for k, v in pairs(motionsData.Motion) do
    self:UpMotionFileData(v.MotionID, "Token", nil)
    self:UpMotionFileData(v.MotionID, "NeedUpload", true)
    self:SaveMotionFileData(v.MotionID, false, "", true)
  end
end

function ARMotionCapture:DownloadMotionFile(param)
  if not param.motionID then
    return
  end
  local motionData = self:GetMotionFileData(param.motionID, param.uin)
  if not motionData then
    return
  end
  if not motionData.NeedDownload then
    return
  end
  table.insert(self.DownLoadList, param)
  if self.DownLoadHandle == nil then
    self:StartDownloadThread()
  end
end

function ARMotionCapture:StartDownloadThread()
  local function downLoad()
    local downLoadParam = self.DownLoadList[1]
    
    local motionData = self:GetMotionFileData(downLoadParam.motionID, downLoadParam.uin)
    
    local function downLoadCallback()
      self.IsDownLoading = false
      table.remove(self.DownLoadList, 1)
      self:UpMotionFileData(downLoadParam.motionID, "NeedDownload", false, motionData.AuthUin)
      self:LoadMotionRes(downLoadParam.motionID, motionData.AuthUin)
      if downLoadParam.callback then
        downLoadParam.callback()
      end
    end
    
    self.IsDownLoading = true
    if not motionData.NeedDownload then
      downLoadCallback()
    else
      ns_http.func.downloadFile(motionData.DownloadUrl, "data/custommotion/" .. motionData.FileName .. ".cmt", motionData.FileMD5, downLoadCallback)
    end
  end
  
  local function check()
    if #self.DownLoadList == 0 then
      threadpool:kick(self.DownLoadHandle)
      self.DownLoadHandle = nil
      return
    elseif self.IsDownLoading then
      return
    else
      downLoad()
    end
  end
  
  self.DownLoadHandle = threadpool:timer(2592000, 0.1, check, nil)
end

function ARMotionCapture:UpLoadMotionFile(param)
  if not param.motionID then
    return
  end
  local motionData = self:GetMotionFileData(param.motionID)
  if not motionData then
    return
  end
  if not motionData.NeedUpload then
    return
  end
  table.insert(self.UpLoadList, param)
  if self.UpLoadHandle == nil then
    self:StartUpLoadThread()
  end
end

function ARMotionCapture:StartUpLoadThread()
  local function upLoad()
    self.IsUpLoading = true
    
    local upLoadParam = self.UpLoadList[1]
    local motionData = self:GetMotionFileData(upLoadParam.motionID)
    local fileName = motionData.FileName
    local upload_pre_url = g_http_root_map .. "/miniw/skin/?act=upload_pre" .. addUploadNodeInfo() .. "&" .. http_getRealNameMobileSum() .. "&" .. http_getS1Map()
    ns_http.func.rpc(upload_pre_url, function(ret)
      local callback_ret = ErrorCode.FAILED
      if ret and 0 == ret.ret then
        local upload_url = ret.url
        local filePath = self:GetFilePath(fileName)
        local _, upload_ret, upload_token = asy_upload:upload_md5_file(filePath, upload_url)
        if 200 == upload_ret then
          local upPrn = string_trim(string.sub(upload_token, 4))
          local _, _, token, node, dir = string.find(upPrn, "%a+=(.+)&%a+=(.+)&%a+=(.+)")
          local md5 = gFunc_getSmallFileMd5(filePath)
          local downloadUrl = self:GetResUrl(node, dir, md5)
          self:UpMotionFileData(upLoadParam.motionID, "DownloadUrl", downloadUrl)
          self:UpMotionFileData(upLoadParam.motionID, "FileMD5", md5)
          self:UpMotionFileData(upLoadParam.motionID, "NeedUpload", false)
          self:SaveMotionFileData(upLoadParam.motionID, false, upPrn)
          callback_ret = ErrorCode.OK
          if upLoadParam.callback then
            upLoadParam.callback()
          end
        end
      end
      if upLoadParam.callback_param then
        upLoadParam.callback_param(callback_ret)
      end
      table.remove(self.UpLoadList, 1)
      self.IsUpLoading = false
    end)
  end
  
  local function check()
    if #self.UpLoadList == 0 then
      threadpool:kick(self.UpLoadHandle)
      self.UpLoadHandle = nil
      return
    elseif self.IsUpLoading then
      return
    else
      upLoad()
    end
  end
  
  self.UpLoadHandle = threadpool:timer(2592000, 0.1, check, nil)
end

function ARMotionCapture:BuildMotionData(motionID, fileName, motionType)
  local uin = AccountManager:getUin()
  local time = AccountManager:getSvrTime()
  motionType = motionType or MotionTypeEnum.CUSTOM
  local data = {
    MotionID = motionID or "",
    FileName = fileName or "",
    AuthUin = uin,
    CreateTime = time,
    LastUpTime = time,
    ResType = ResTypeEnum.ANIMATION_TYPE,
    MotionType = motionType,
    Name = "",
    From = MotionFromEnum.AR_CAPTURE,
    TextTag = "",
    FileMD5 = "",
    FileSize = "",
    NeedUpload = true,
    NeedDownload = false,
    DownloadUrl = ""
  }
  return data
end

function ARMotionCapture:BuildMotionsData()
  local uin = AccountManager:getUin()
  local time = AccountManager:getSvrTime()
  local motionsData = {
    AuthUin = uin,
    CreateTime = time,
    LastUpTime = time,
    DataType = MotionDataType.SINGLE,
    From = MotionFromEnum.AR_CAPTURE,
    NeedAddToRC = true,
    Motion = {}
  }
  return motionsData
end

function ARMotionCapture:NewMotionID()
  local uin = AccountManager:getUin()
  local time = AccountManager:getSvrTime()
  local motionID = uin .. time
  return motionID
end

function ARMotionCapture:NewMotionsData(motionsID, motionID, motionType, fileName, from, libType)
  local uin = AccountManager:getUin()
  uin = libType and libType == MAP_LIB and self:getCurOWRealUin() or uin
  if not motionsID then
    local time = AccountManager:getSvrTime()
    motionsID = uin .. time
  end
  local motionData = self:BuildMotionsData()
  if from then
    motionData.From = from
  else
    motionData.From = MotionFromEnum.CUSTOM_MODEL
  end
  if motionID then
    motionType = motionType or MotionTypeEnum.CUSTOM
    local data = self:BuildMotionData(motionID, fileName, motionType)
    motionData.Motion[motionType] = data
  end
  if libType and libType == MAP_LIB then
    if not self.MapMotionData[uin] then
      self.MapMotionData[uin] = {}
    end
    self.MapMotionData[uin][motionsID] = motionData
  else
    if not self.MotionsData[uin] then
      self.MotionsData[uin] = {}
    end
    self.MotionsData[uin][motionsID] = motionData
  end
  return motionsID
end

function GetNewMotionData(from, libType, motionID)
  return ARMotionCapture:NewMotionsData(motionID, nil, nil, nil, from, libType)
end

function CusModelAddMotionsData(motionsID, motionType, fileName, idEnd, motionName)
  ARMotionCapture:CusModelAddMotionsData(motionsID, motionType, fileName, idEnd, motionName)
end

function ARMotionCapture:CusModelAddMotionsData(motionsID, motionType, fileName, isEnd, motionName)
  local motionsData, libType = self:GetSingleMotionData(motionsID)
  if not motionsData then
    return false
  end
  motionType = self:GetMotionIDToMotionType(motionType)
  if 18 < motionType or motionType <= 0 then
    motionType = 0
  end
  if motionsData.Motion then
    local k, v = next(motionsData.Motion)
    if k and k ~= motionType then
      motionsData.DataType = MotionDataType.GROUP
    end
  end
  local data = self:BuildMotionData(fileName, fileName, motionType)
  if not data.MotionID then
    data.MotionID = fileName
  end
  data.Name = motionName or ""
  data.From = motionsData.From or MotionFromEnum.CUSTOM_MODEL
  local path = self:GetFilePath(data.FileName, libType)
  data.FileSize = gFunc_getStdioFileSize(path)
  data.FileMD5 = gFunc_getSmallFileMd5(path)
  motionsData.Motion[motionType] = data
  if libType == MAP_LIB then
    if self.MapMotionReferences[fileName] then
      self.MapMotionReferences[fileName] = self.MapMotionReferences[fileName] + 1
    else
      self.MapMotionReferences[fileName] = 1
    end
  elseif self.MotionReferences[fileName] then
    self.MotionReferences[fileName] = self.MotionReferences[fileName] + 1
  else
    self.MotionReferences[fileName] = 1
  end
  if isEnd and 1 == tonumber(isEnd) then
    threadpool:work(function()
      if libType == MAP_LIB then
        self:SaveLocalMapMotionData()
        ResourceCenterCheckAndAddOneResource(motionsID, true, 0, MAP_MODEL_CLASS, ANIMATION_TYPE)
      else
        threadpool:work(function()
          self:AddMotionFileData(data)
          self:SaveMotionFileData(data.MotionID)
        end)
        self:SaveMotionsData(motionsID)
      end
    end)
  end
end

function ARMotionCapture:SaveMotionData(data)
  for k, v in pairs(data.Motion) do
    self:AddMotionFileData(v)
    self:SaveMotionFileData(v.MotionID)
  end
end

function ARMotionCapture:SaveMotionsData(motionsID, del)
  while not ns_http do
    threadpool:wait(0)
  end
  local timeout = timeout or config and config.timeout or 30
  local seq = gen_gid()
  local mtionData = self:GetSingleMotionData(motionsID)
  if not mtionData then
    return
  end
  local url = g_http_root_map .. "/miniw/skin/?act=set_custom_motion_data&name=" .. motionsID .. "&del="
  if del and true == del then
    del = 1
    url = url .. del .. "&" .. http_getS1Map()
  else
    local tTab = copy_table(mtionData)
    for k, v in pairs(tTab.Motion) do
      tTab.Motion[k] = v.MotionID
    end
    local jsMtionData = JSON:encode(tTab)
    del = 0
    url = url .. del .. "&data=" .. jsMtionData .. "&modtime=" .. mtionData.LastUpTime .. "&" .. http_getS1Map()
  end
  ns_http.func.rpc(url, function(ret)
    if ret and 0 == ret.ret then
      if 1 == del then
        self:SetSingleMotionData(motionsID, nil, nil)
      elseif mtionData.NeedAddToRC and true == mtionData.NeedAddToRC then
        ResourceCenterCheckAndAddOneResource(motionsID, true, 0, RES_MODEL_CLASS, ANIMATION_TYPE)
        mtionData.NeedAddToRC = false
      end
      self:SaveLocalMotionData()
    end
    threadpool:notify(seq, ErrorCode.OK, ret)
  end)
  return threadpool:wait(seq, timeout, tick)
end

function ARMotionCapture:UpMotionsData(motionsID, motionType, key, value, uin)
  uin = uin or AccountManager:getUin()
  local motionData = self:GetSingleMotionData(motionsID, uin)
  if not (motionData and motionData.Motion[motionType] and key) or nil == value then
    return
  end
  local motionID = motionData.Motion[motionType].MotionID
  self:UpMotionFileData(motionID, key, value)
  motionData.Motion[motionType] = self:GetMotionData(motionID)
end

function ARMotionCapture:GetAllMotionsData(uin, libType)
  uin = uin or AccountManager:getUin()
  if libType and libType == MAP_LIB then
    if self.MapMotionData[uin] then
      return self.MapMotionData[uin]
    end
  elseif self.MotionsData[uin] then
    return self.MotionsData[uin]
  end
  return nil
end

function ARMotionCapture:GetAllSingleMotionsData()
  local uin = AccountManager:getUin()
  if self.MotionsData[uin] then
    local tab = self.MotionsData[uin]
    local temp = {}
    for k, v in pairs(tab) do
      if v.DataType == MotionDataType.SINGLE then
        temp[k] = v
      end
    end
    return temp
  end
  return nil
end

function ARMotionCapture:GetSingleMotionData(motionID, uin)
  if not motionID then
    return nil
  end
  uin = uin or AccountManager:getUin()
  motionID = tostring(motionID)
  if self.MotionsData[uin] and self.MotionsData[uin][motionID] then
    local tmd = self.MotionsData[uin][motionID]
    for k, v in pairs(tmd.Motion) do
      local temp = self:GetMotionFileData(v.MotionID)
      if temp then
        tmd.Motion[k] = temp
      end
    end
    return tmd, PUBLIC_LIB
  end
  uin = self:getCurOWRealUin()
  if uin and self.MapMotionData[uin] and self.MapMotionData[uin][motionID] then
    return self.MapMotionData[uin][motionID], MAP_LIB
  end
  if self.isInModelMap then
    for key, value in pairs(self.MapMotionData) do
      for k, v in pairs(value) do
        if k == motionID then
          return v, MAP_LIB
        end
      end
    end
  end
  return nil
end

function ARMotionCapture:SetSingleMotionData(motionID, uin, data)
  if not motionID then
    return nil
  end
  uin = uin or AccountManager:getUin()
  motionID = tostring(motionID)
  if self.MotionsData[uin] and self.MotionsData[uin][motionID] then
    self.MotionsData[uin][motionID] = data
  end
  return nil
end

function ARMotionCapture:GetMotionsMotion(motionsID, motionType, uin)
  if not motionsID then
    return nil
  end
  if string.len(motionsID) <= 10 then
    return self.OffMotionData[motionsID]
  end
  uin = uin or AccountManager:getUin()
  motionsID = tostring(motionsID)
  if self.MotionsData[uin] and self.MotionsData[uin][motionsID] then
    if not motionType or nil == motionType then
      local _, motion = next(self.MotionsData[uin][motionsID].Motion)
      return motion
    else
      motionType = tostring(motionType)
      return self.MotionsData[uin][motionsID].Motion[motionType]
    end
  end
  return nil
end

function ARMotionCapture:DeleteMotionData(motionsID, menuType)
  if not motionsID or string.len(motionsID) <= 0 then
    return
  end
  local path
  if MAP_MODEL_CLASS == menuType then
    self:DelMapMotion(motionsID)
  elseif RES_MODEL_CLASS == menuType then
    local uin = AccountManager:getUin()
    local motionData = self:GetSingleMotionData(motionsID)
    if not motionData then
      return
    end
    for k, v in pairs(motionData.Motion) do
      local fileName = v.FileName
      local count = self:GetOneMotionReference(fileName, RES_MODEL_CLASS)
      if count <= 1 then
        path = self:GetFilePath(fileName)
        self:DeleteMotionFile(motionsID)
        self:SaveMotionFileData(v.MotionID, true)
      end
      count = count - 1
      if count <= 0 then
        count = 0
      end
      self:SetOneMotionReference(fileName, count, RES_MODEL_CLASS)
    end
    self:SaveMotionsData(motionsID, true)
  end
end

function ARMotionCapture:GetMotionsList()
  return self.MotionsList
end

function ARMotionCapture:LoadMotionsList(notuse_cache)
  if g_HttpMergeData.get_custom_motion_list and g_HttpMergeData.get_custom_motion_list.data and not notuse_cache then
    local ret = g_HttpMergeData.get_custom_motion_list.data
    if type(ret) == "string" then
      ret = safe_string2table(ret)
      g_HttpMergeData.get_custom_motion_list.data = ret
    end
    if 0 == ret.ret then
      self.MotionsList = copy_table(ret.act)
      self:LoadMotionsListData()
    end
  else
    while not ns_http do
      threadpool:wait(0)
    end
    local timeout = timeout or config and config.timeout or 30
    local seq = gen_gid()
    local url = g_http_root_map .. "/miniw/skin/?act=get_custom_motion_list&" .. http_getS1Map()
    ns_http.func.rpc(url, function(ret)
      if not g_HttpMergeData.get_custom_motion_list then
        g_HttpMergeData.get_custom_motion_list = {}
      end
      g_HttpMergeData.get_custom_motion_list.data = ret
      g_HttpMergeData.get_custom_motion_list.time = os.time()
      if ret and 0 == ret.ret then
        self.MotionsList = copy_table(ret.act)
        self:LoadMotionsListData()
      end
      threadpool:notify(seq, ErrorCode.OK, ret)
    end)
    return threadpool:wait(seq, timeout, tick)
  end
end

function ARMotionCapture:LoadMotionsListData()
  local motionData = self:GetAllMotionsData() or {}
  local motionsList = self:GetMotionsList() or {}
  local uin = AccountManager:getUin()
  if not self.MotionsData[uin] then
    self.MotionsData[uin] = {}
  end
  local motions = {}
  for k, v in pairs(motionsList) do
    table.insert(motions, k)
  end
  if next(motions) then
    self.MotionDataReqList = motions
    self:StartMotionsDataReqList()
  end
end

function ARMotionCapture:StartMotionsDataReqList()
  if 1 == self.MotionDataReqState then
    return
  end
  self.MotionDataReqState = 1
  threadpool:work(function()
    while true do
      local motionsList = self.MotionDataReqList
      if not next(motionsList) then
        self.MotionDataReqState = 0
        self:BuildMotionUseMap()
        return
      end
      local motionsID = ""
      local count = 0
      for k, v in pairs(motionsList) do
        if 0 == count then
          motionsID = v
        else
          motionsID = motionsID .. "," .. v
        end
        table.remove(motionsList, k)
        count = count + 1
        if 10 <= count then
          break
        end
      end
      self:LoadMotionsData(motionsID)
      self:LoadMotionListInform()
      threadpool:wait(0.5)
    end
  end)
end

function ARMotionCapture:LoadMotionsData(motionsID, uin, opuin)
  while not ns_http do
    threadpool:wait(0)
  end
  local timeout = timeout or config and config.timeout or 30
  local seq = gen_gid()
  uin = uin or AccountManager:getUin()
  local url = g_http_root_map .. "/miniw/skin/?act=get_custom_motion_data&name=" .. motionsID .. "&" .. http_getS1Map()
  if opuin then
    url = url .. "&op_uin=" .. opuin
  end
  ns_http.func.rpc(url, function(ret)
    if ret and 0 == ret.ret then
      if not self.MotionsData[uin] then
        self.MotionsData[uin] = {}
      end
      local temp = {}
      for k, v in pairs(ret.act) do
        if v.data then
          local tdata = JSON:decode(v.data)
          self.MotionsData[uin][k] = tdata
          if not self.MotionsData[uin][k].Motion then
            self.MotionsData[uin][k] = nil
          else
            for p, q in pairs(tdata.Motion) do
              local tmotionID = 0
              if "table" == type(q) then
                tmotionID = q.MotionID
              else
                tmotionID = q
                self.MotionsData[uin][k].Motion[p] = nil
              end
              local tmotion = self:GetMotionFileData(tmotionID)
              if tmotion then
                self.MotionsData[uin][k].Motion[p] = tmotion
              end
            end
          end
          ResourceCenterCheckAndAddOneResource(k, true, 0, RES_MODEL_CLASS, ANIMATION_TYPE)
        end
      end
      self:SaveLocalMotionData()
    end
    threadpool:notify(seq, ErrorCode.OK)
  end)
  return threadpool:wait(seq, timeout, tick)
end

function ARMotionCapture:LoadLocalMotionData()
  local md = getkv("MotionData", "cusmotion")
  local uin = AccountManager:getUin()
  if not md or "table" ~= type(md) or md[uin] then
  end
end

function ARMotionCapture:SaveLocalMotionData()
  local uin = AccountManager:getUin()
  local md = self:GetAllMotionsData(uin)
  if md then
    setkv("MotionData", {
      [uin] = md
    }, "cusmotion")
  end
end

function ARMotionCapture:LoadLocalMotionsData()
  local md = getkv("MotionsData", "cusmotion")
  local uin = AccountManager:getUin()
  if not md or "table" ~= type(md) or md[uin] then
  end
end

function ARMotionCapture:SaveLocalMotionsData()
  local uin = AccountManager:getUin()
  local md = self:GetAllMotionsData(uin)
  if md then
    setkv("MotionsData", {
      [uin] = md
    }, "cusmotion")
  end
end

function ARMotionCapture:BuildMotionUseMap()
  self.MotionReferences = {}
  self:SetMotionReference(self:GetAllMotionsData(), self.MotionReferences)
end

function ARMotionCapture:SeatToMotionData(SeatData)
  local uin = AccountManager:getUin()
  local time = AccountManager:getSvrTime()
  local motionID = uin .. time
  local motionData = {
    AuthUin = uin,
    CreateTime = time,
    LastUpTime = time,
    DataType = MotionDataType.GROUP,
    Name = SeatData.name,
    NeedAddToRC = true,
    Motion = {}
  }
  for k, v in pairs(SeatData.Motion) do
    local motion = self:IDGetMotionFileData(v.ID)
    motionData.Motion[k] = motion
  end
  if not self.MotionsData[uin] then
    self.MotionsData[uin] = {}
  end
  self.MotionsData[uin][motionID] = motionData
  self:SetMotionReference({motionData}, self.MotionReferences)
  self:SaveMotionsData(motionID)
  local worldType = 0
  local owid = self:getCurWorldId()
  if ClientCurGame and ClientCurGame:isInGame() then
    local desc = AccountManager:getCurWorldDesc()
    if desc then
      worldType = desc.worldtype
    end
    owid = self:getCurWorldId()
  end
  if 0 <= worldType then
    local activeDays = 0
    if AccountManager.get_active_days then
      activeDays = AccountManager:get_active_days()
      if 15 <= activeDays then
        activeDays = 3
      elseif 8 <= activeDays then
        activeDays = 2
      elseif 2 <= activeDays then
        activeDays = 1
      else
        activeDays = 0
      end
    end
    local gameType = 0 < AccountManager:getMultiPlayer() and "multi" or "single"
    local ownMap = 0
    local worldDesc = AccountManager:getCurWorldDesc()
    if (AccountManager:getMultiPlayer() == 0 or IsRoomOwner()) and worldDesc and worldDesc.realowneruin == AccountManager:getUin() then
      ownMap = 1
    end
    local motionIDListStr = ""
    local statisticsMotionID
    local maxMotionType = 18
    for i = 1, maxMotionType do
      statisticsMotionID = nil
      for _, motion in pairs(motionData.Motion) do
        if motion.FileName and motion.FileName ~= "" and i == _ then
          statisticsMotionID = motion.MotionID
          break
        end
      end
      local suffix = i == maxMotionType and "" or "_"
      if statisticsMotionID then
        motionIDListStr = motionIDListStr .. statisticsMotionID .. suffix
      else
        motionIDListStr = motionIDListStr .. "0" .. suffix
      end
    end
    statisticsGameEventNew(30043, ownMap, activeDays, worldType, gameType, 2, motionID, owid, motionIDListStr)
  end
  return
end

function ARMotionCapture:AddMotionFileData(data, uin)
  uin = uin or AccountManager:getUin()
  data.check_state = data.check_state or MotionAudit_Status.ACT_CHECK_STATE.INIT
  if not self.MotionFileData[uin] then
    self.MotionFileData[uin] = {}
  end
  self.MotionFileData[uin][data.MotionID] = data
end

function ARMotionCapture:UpMotionFileData(motionID, key, value, uin)
  uin = uin or AccountManager:getUin()
  if not self.MotionFileData[uin] or not self.MotionFileData[uin][motionID] then
    return
  end
  self.MotionFileData[uin][motionID].LastUpTime = AccountManager:getSvrTime()
  self.MotionFileData[uin][motionID][key] = value
end

function ARMotionCapture:SaveMotionFileData(motionID, del, param, isCancle)
  while not ns_http do
    threadpool:wait(0)
  end
  local timeout = timeout or config and config.timeout or 30
  local seq = gen_gid()
  local mtionData = self:GetMotionFileData(motionID)
  if not mtionData then
    return
  end
  local url = g_http_root_map .. "/miniw/skin/?act=set_cus_motion_file_data&name=" .. motionID .. "&del="
  if del and true == del then
    del = 1
    url = url .. del .. "&" .. http_getS1Map()
  else
    local jsMtionData = JSON:encode(mtionData)
    del = 0
    url = url .. del .. "&data=" .. jsMtionData .. "&modtime=" .. mtionData.LastUpTime .. "&" .. http_getS1Map()
    if isCancle ~= true and mtionData.FileMD5 then
      url = url .. "&md5=" .. mtionData.FileMD5
    end
    url = url .. "&act_name=" .. (mtionData.Name or "")
  end
  if param then
    url = url .. "&" .. param
  end
  ns_http.func.rpc(url, function(ret)
    local upCode = 2
    if ret and 0 == ret.ret then
      if ret.total then
        self.MotionFileCount = ret.total.act_num or 0
        self.MotionFileUploadCount = ret.total.upload_num or 0
        self.MotionFileSizeCount = ret.total.upload_size or 0
      end
      if 1 == del then
        local uin = AccountManager:getUin()
        self.MotionFileData[uin][motionID] = nil
      end
      upCode = 1
    end
    if 1 ~= del and MotionFromEnum.AR_CAPTURE == mtionData.From then
      statisticsGameEventNew(50014, mtionData.MotionType, mtionData.MotionID, upCode)
    end
    threadpool:notify(seq, ErrorCode.OK, ret)
  end)
  return threadpool:wait(seq, timeout, tick)
end

function ARMotionCapture:GetMotionFileData(motionID, uin)
  if not motionID then
    return nil
  end
  if string.len(motionID) <= 8 then
    local offMData = self.OffMotionData
    for i = 1, #offMData do
      if tostring(offMData[i].MotionID) == tostring(motionID) then
        return copy_table(self.OffMotionData[i])
      end
    end
  end
  uin = uin or AccountManager:getUin()
  if uin and self.MotionFileData and self.MotionFileData[uin] then
    return copy_table(self.MotionFileData[uin][motionID])
  end
  return nil
end

function ARMotionCapture:IDGetMotionFileData(id, uin)
  if not id then
    return nil
  end
  if string.len(id) <= 8 then
    return copy_table(self.OffMotionData[id])
  end
  uin = uin or AccountManager:getUin()
  if self.MotionFileData[uin] then
    return copy_table(self.MotionFileData[uin][id])
  end
  return nil
end

function ARMotionCapture:LoadMotionFileList(notuse_cache)
  if g_HttpMergeData.get_cus_motion_file_list and g_HttpMergeData.get_cus_motion_file_list.data and not notuse_cache then
    local ret = g_HttpMergeData.get_cus_motion_file_list.data
    if type(ret) == "string" then
      ret = safe_string2table(ret)
      g_HttpMergeData.get_cus_motion_file_list.data = ret
    end
    if 0 == ret.ret then
      self.MotionFileList = ret.file_list
      if ret.total then
        self.MotionFileCount = ret.total.act_num or 0
        self.MotionFileUploadCount = ret.total.upload_num or 0
        self.MotionFileSizeCount = ret.total.upload_size or 0
      end
      self:LoadMotionFileListData()
    end
  else
    while not ns_http do
      threadpool:wait(0)
    end
    local timeout = timeout or config and config.timeout or 30
    local seq = gen_gid()
    local url = g_http_root_map .. "/miniw/skin/?act=get_cus_motion_file_list&" .. http_getS1Map()
    ns_http.func.rpc(url, function(ret)
      if not g_HttpMergeData.get_cus_motion_file_list then
        g_HttpMergeData.get_cus_motion_file_list = {}
      end
      g_HttpMergeData.get_cus_motion_file_list.data = ret
      g_HttpMergeData.get_cus_motion_file_list.time = os.time()
      if ret and 0 == ret.ret then
        self.MotionFileList = ret.file_list
        if ret.total then
          self.MotionFileCount = ret.total.act_num or 0
          self.MotionFileUploadCount = ret.total.upload_num or 0
          self.MotionFileSizeCount = ret.total.upload_size or 0
        end
        self:LoadMotionFileListData()
      end
      threadpool:notify(seq, ErrorCode.OK, ret)
    end)
    return threadpool:wait(seq, timeout, tick)
  end
end

function ARMotionCapture:LoadMotionFileListData()
  local uin = AccountManager:getUin()
  local motionData = self.MotionFileData[uin] or {}
  local motionsList = self.MotionFileList or {}
  local motions = {}
  for k, v in pairs(motionsList) do
    table.insert(motions, v)
  end
  threadpool:work(function()
    while true do
      if not next(motions) then
        break
      end
      local motionID = ""
      local fcount = 0
      for k, v in pairs(motions) do
        if 0 == fcount then
          motionID = v
        else
          motionID = motionID .. "," .. v
        end
        table.remove(motions, k)
        fcount = fcount + 1
        if 20 <= fcount then
          break
        end
      end
      self:LoadMotionFileData(motionID)
      threadpool:wait(0.5)
    end
    self:LoadMotionsList()
    self:CheckLocalFile()
  end)
end

function ARMotionCapture:LoadMotionFileData(motionID, opuin)
  while not ns_http do
    threadpool:wait(0)
  end
  local timeout = timeout or config and config.timeout or 30
  local seq = gen_gid()
  opuin = opuin or AccountManager:getUin()
  local url = g_http_root_map .. "/miniw/skin/?act=get_cus_motion_file_data&name=" .. motionID .. "&" .. http_getS1Map()
  if opuin then
    url = url .. "&op_uin=" .. opuin
  end
  ns_http.func.rpc(url, function(ret)
    if ret and 0 == ret.ret then
      for k, v in pairs(ret.file_data) do
        if v.data then
          local mdata = JSON:decode(v.data)
          mdata.check_state = v.check_state
          mdata.review_ret = v.review_ret
          mdata.check_ret = v.check_ret
          self:AddMotionFileData(mdata, opuin)
        end
      end
    end
    threadpool:notify(seq, ErrorCode.OK)
  end)
  return threadpool:wait(seq, timeout, tick)
end

function ARMotionCapture:LoadVerifyMotionFileData(motionID, opuin)
  while not ns_http do
    threadpool:wait(0)
  end
  local timeout = timeout or config and config.timeout or 30
  local seq = gen_gid()
  opuin = opuin or AccountManager:getUin()
  local url = g_http_root_map .. "/miniw/skin/?act=get_cus_motion_file_nocheck&name=" .. motionID .. "&" .. http_getS1Map()
  if opuin then
    url = url .. "&op_uin=" .. opuin
  end
  ns_http.func.rpc(url, function(ret)
    if ret and 0 == ret.ret then
      for k, v in pairs(ret.file_data) do
        if v.data then
          local mdata = JSON:decode(v.data)
          mdata.check_state = v.check_state
          mdata.review_ret = v.review_ret
          mdata.check_ret = v.check_ret
          self:AddMotionFileData(mdata, opuin)
        end
      end
    end
    threadpool:notify(seq, ErrorCode.OK)
  end)
  return threadpool:wait(seq, timeout, tick)
end

function ARMotionCapture:GetMotionFileList()
  return self.MotionFileList
end

function ARMotionCapture:GetAllMotionFileData(uin)
  uin = uin or AccountManager:getUin()
  return self.MotionFileData[uin]
end

function ARMotionCapture:CheckLocalFile()
  local motionFileData = self:GetAllMotionFileData() or {}
  if not next(motionFileData) then
    return
  end
  for k, v in pairs(motionFileData) do
    local path = self:GetFilePath(v.FileName)
    if not gFunc_isStdioFileExist(path) or v.FileMD5 and string.len(v.FileMD5) > 0 and v.FileMD5 ~= gFunc_getSmallFileMd5(path) then
      self:UpMotionFileData(k, "NeedDownload", true)
    else
      self:UpMotionFileData(k, "NeedDownload", false)
      local isSave = false
      if not v.FileSize or 0 >= v.FileSize then
        isSave = true
        self:UpMotionFileData(k, "FileSize", gFunc_getStdioFileSize(path))
      end
      if not v.FileMD5 or string.len(v.FileMD5) <= 0 then
        isSave = true
        self:UpMotionFileData(k, "FileMD5", gFunc_getSmallFileMd5(path))
      end
      if isSave then
        self:SaveMotionFileData(v.MotionID)
      end
    end
  end
end

function ARMotionCapture:LoadMotionRes(motionID, checkuin)
  local motionData = self:GetMotionFileData(motionID, checkuin)
  if not motionData then
    return
  end
  local uin = checkuin
  local curUin = AccountManager:getUin()
  if not checkuin then
    uin = curUin
  end
  local path = self:GetFilePath(motionData.FileName)
  if gFunc_isStdioFileExist(path) then
    CustomMotionMgr:loadOneResCustomMotion(path, uin, curUin == uin and PUBLIC_LIB or MAP_LIB)
  end
end

function ARMotionCapture:GetMotionFileCount()
  return self.MotionFileCount
end

function ARMotionCapture:GetMotionFileUploadCount()
  return self.MotionFileUploadCount
end

function ARMotionCapture:GetMotionFileSizeCount()
  return self.MotionFileSizeCount
end

function ARMotionCapture:GetResDepotFromType(from)
  if not from then
    return MAP_MODEL_CLASS
  end
  local tMap = {
    [MotionFromEnum.AR_CAPTURE] = RES_MODEL_CLASS,
    [MotionFromEnum.CUSTOM_MODEL] = MAP_MODEL_CLASS
  }
  if MotionFromEnum.OFFICIAL == from then
  end
  return tMap[from]
end

function ARMotionCapture:LoadMotionListInform()
  if GetInst("UIManager") and GetInst("UIManager"):GetCtrl("BasicActions", "uiCtrlOpenList") then
    GetInst("UIManager"):GetCtrl("BasicActions"):Refresh()
  end
end

local SeatDataNeedUp = false

function ARMotionCapture:GetSeatOpenState()
  if not SeatDataNeedUp then
    return false
  end
  return if_open_ar_motion_seat()
end

function ARMotionCapture:GetSeatDataNeedUp()
  return SeatDataNeedUp
end

function ARMotionCapture:SetSeatDataNeedUp(state)
  SeatDataNeedUp = state
end

function ARMotionCapture:GetReviewerConfig()
  return self.ReviewerConfig or {}
end

function ARMotionCapture:LoadMotionSeatConfig(notuse_cache)
  if g_HttpMergeData.get_custom_motion_seat_config and g_HttpMergeData.get_custom_motion_seat_config.data and not notuse_cache then
    local ret = g_HttpMergeData.get_custom_motion_seat_config.data
    if type(ret) == "string" then
      ret = safe_string2table(ret)
      g_HttpMergeData.get_custom_motion_seat_config.data = ret
    end
    if ret.ret and 0 == ret.ret then
      self.SeatConfig = copy_table(ret.config.act)
      self.ReviewerConfig = copy_table(ret.reviewer_info)
    end
  else
    while not ns_http do
      threadpool:wait(0)
    end
    local timeout = timeout or config and config.timeout or 30
    local seq = gen_gid()
    local url = g_http_root_map .. "/miniw/skin/?act=get_custom_motion_seat_config" .. "&" .. http_getS1Map()
    ns_http.func.rpc(url, function(ret)
      if not g_HttpMergeData.get_custom_motion_seat_config then
        g_HttpMergeData.get_custom_motion_seat_config = {}
      end
      g_HttpMergeData.get_custom_motion_seat_config.data = ret
      g_HttpMergeData.get_custom_motion_seat_config.time = os.time()
      if ret and ret.ret and 0 == ret.ret then
        self.SeatConfig = copy_table(ret.config.act)
        self.ReviewerConfig = copy_table(ret.reviewer_info)
      end
      threadpool:notify(seq, ErrorCode.OK, ret)
    end, nil, nil, true)
    return threadpool:wait(seq, timeout, tick)
  end
end

function ARMotionCapture:LoadSelfSeatData(notuse_cache)
  if g_HttpMergeData.get_custom_motion_seat and g_HttpMergeData.get_custom_motion_seat.data and not notuse_cache then
    local ret = g_HttpMergeData.get_custom_motion_seat.data
    if type(ret) == "string" then
      ret = safe_string2table(ret)
      g_HttpMergeData.get_custom_motion_seat.data = ret
    end
    local uin = AccountManager:getUin()
    if ret.ret and 0 == ret.ret then
      if not self.SeatData[uin] then
        self.SeatData[uin] = {}
      end
      self.OwnSeatCount = ret.max_act
      if ret.act and next(ret.act) then
        for k, v in pairs(ret.act) do
          self.SeatData[uin][k] = JSON:decode(v.data)
          local curUsed = ret.used_act or 0
          if k == curUsed then
            self:SetCurUseSeatID(k)
            self.SeatData[uin][k].isUsed = true
          else
            self.SeatData[uin][k].isUsed = false
          end
        end
      end
    end
  else
    while not ns_http do
      threadpool:wait(0)
    end
    local timeout = timeout or config and config.timeout or 30
    local seq = gen_gid()
    local uin = AccountManager:getUin()
    local url = g_http_root_map .. "/miniw/skin/?act=get_custom_motion_seat&" .. http_getS1Map()
    ns_http.func.rpc(url, function(ret)
      if not g_HttpMergeData.get_custom_motion_seat then
        g_HttpMergeData.get_custom_motion_seat = {}
      end
      g_HttpMergeData.get_custom_motion_seat.data = ret
      g_HttpMergeData.get_custom_motion_seat.time = os.time()
      if ret and ret.ret and 0 == ret.ret then
        if not self.SeatData[uin] then
          self.SeatData[uin] = {}
        end
        self.OwnSeatCount = ret.max_act
        if ret.act and next(ret.act) then
          for k, v in pairs(ret.act) do
            self.SeatData[uin][k] = JSON:decode(v.data)
            local curUsed = ret.used_act or 0
            if k == curUsed then
              self:SetCurUseSeatID(k)
              self.SeatData[uin][k].isUsed = true
            else
              self.SeatData[uin][k].isUsed = false
            end
          end
        end
      end
      threadpool:notify(seq, ErrorCode.OK, ret)
    end, nil, nil, true)
    return threadpool:wait(seq, timeout, tick)
  end
end

function ARMotionCapture:GetCurUseSeatID(uin)
  uin = uin or AccountManager:getUin()
  return self.CurUseSeatID[uin]
end

function ARMotionCapture:SetCurUseSeatID(seatID, uin)
  uin = uin or AccountManager:getUin()
  self.CurUseSeatID[uin] = seatID or 0
end

function CusMotionGetCurUseSeat(uin, actorbody)
  if not actorbody or not uin then
    return 0
  end
  if not actorbody.isPlayer or not actorbody:isPlayer() then
    return 0
  end
  local canUse = false
  local skinID = actorbody:getSkinID()
  if 0 ~= skinID then
    local skinDef = RoleSkinCsv:get(skinID)
    if skinDef and skinDef.Arbody and 1 == skinDef.Arbody then
      canUse = true
    end
  elseif actorbody:isAvatarModel() then
    canUse = true
  else
    local modelID = actorbody:getModelID()
    local modelDef = DefMgr:getRoleDef(modelID, 0)
    if modelDef and modelDef.Arbody and 1 == modelDef.Arbody then
      canUse = true
    end
  end
  if not canUse then
    return 0
  end
  threadpool:work(function()
    threadpool:wait(3)
    local seatId = ARMotionCapture:GetCurUseSeatID(uin)
    if not seatId then
      ARMotionCapture:LoadOtherSeatData(uin)
    elseif 0 == seatId then
      return
    else
      local seatDate = ARMotionCapture:GetSeatData(seatId, uin)
      if seatDate then
        ARMotionCapture:ReLoadMotion(seatDate, uin)
      end
    end
  end)
  return 0
end

function ARMotionCapture:LoadActorCusAnimBySingleMotion(uin, MotionFileID, MotionID)
  local actorbody, player
  if CurMainPlayer and CurMainPlayer:getUin() == uin then
    player = CurMainPlayer
  else
    if not ClientCurGame or not ClientCurGame.getPlayerByUin then
      return
    end
    player = ClientCurGame:getPlayerByUin(uin)
    if player == nil then
      return
    end
  end
  if player and player:getBody() then
    actorbody = player:getBody()
  end
  local seatId = ARMotionCapture:GetCurUseSeatID(uin)
  if not seatId or 0 == seatId or not actorbody then
    return
  end
  local fileData = ARMotionCapture:IDGetMotionFileData(MotionFileID, uin)
  if fileData and not fileData.NeedDownload then
    local tMotionID = ARMotionCapture:GetMotionTypeToMotionID(MotionID)
    if tMotionID then
      actorbody:addCustomAnimMap(tMotionID, fileData.MotionID)
    end
  end
  actorbody:loadCusAnim()
end

function ARMotionCapture:LoadOtherSeatData(uin)
  if not uin or uin == AccountManager:getUin() then
    return
  end
  local url = g_http_root_map .. "/miniw/skin/?act=get_other_custom_motion_seat&" .. "op_uin=" .. uin .. "&" .. http_getS1Map()
  ns_http.func.rpc(url, function(ret)
    if ret and 0 == ret.ret then
      if not self.SeatData[uin] then
        self.SeatData[uin] = {}
      end
      if ret.act and ret.act.data then
        self.SeatData[uin][1] = JSON:decode(ret.act.data) or {}
        ARMotionCapture:SetCurUseSeatID(1, uin)
        threadpool:work(function()
          threadpool:wait(5)
          local data = ARMotionCapture:GetSeatData(1, uin)
          ARMotionCapture:ReLoadMotion(data, uin)
        end)
      end
    end
  end, nil, nil, true)
end

function ARMotionCapture:ReLoadMotion(SeatData, uin)
  if SeatData and SeatData.Motion then
    for k, v in pairs(SeatData.Motion) do
      local fileData = ARMotionCapture:IDGetMotionFileData(v.ID, uin)
      if ARMotionCapture:MotionIsViolations(fileData) then
        break
      end
      if not fileData then
        ARMotionCapture:LoadMotionFileData(v.ID, uin)
        fileData = ARMotionCapture:IDGetMotionFileData(v.ID, uin)
      end
      ARMotionCapture:CheckSingleLocalFile(v.ID, uin)
      fileData = ARMotionCapture:IDGetMotionFileData(v.ID, uin)
      if fileData and fileData.NeedDownload then
        local downloadInfo = {
          motionID = fileData.MotionID,
          motionType = fileData.MotionType,
          uin = uin
        }
        
        function downloadInfo.callback()
          threadpool:work(function()
            threadpool:wait(10)
            ARMotionCapture:LoadActorCusAnimBySingleMotion(uin, v.ID, k)
          end)
        end
        
        ARMotionCapture:DownloadMotionFile(downloadInfo)
      elseif fileData and fileData.AuthUin then
        ARMotionCapture:LoadMotionRes(v.ID, fileData.AuthUin)
        ARMotionCapture:LoadActorCusAnimBySingleMotion(uin, v.ID, k)
      else
        ARMotionCapture:LoadActorCusAnimBySingleMotion(uin, v.ID, k)
      end
    end
  end
end

function ARMotionCapture:ClearMotionData(uin)
  if uin and uin ~= AccountManager:getUin() then
    self.CurUseSeatID[uin] = nil
    self.SeatData[uin] = nil
    self.MotionFileData[uin] = nil
  end
end

function ARMotionCapture:CheckSingleLocalFile(MotionID, uin)
  uin = uin or AccountManager:getUin()
  local motionData = ARMotionCapture:IDGetMotionFileData(MotionID or 0, uin)
  if not (motionData and next(motionData)) or not MotionID then
    return
  end
  local isSave = false
  local path = self:GetFilePath(motionData.FileName)
  if not gFunc_isStdioFileExist(path) or motionData.FileMD5 and 0 < string.len(motionData.FileMD5) and motionData.FileMD5 ~= gFunc_getSmallFileMd5(path) then
    self:UpMotionFileData(MotionID, "NeedDownload", true, uin)
  else
    self:UpMotionFileData(MotionID, "NeedDownload", false, uin)
    if not motionData.FileSize or 0 >= motionData.FileSize then
      isSave = true
      self:UpMotionFileData(MotionID, "FileSize", gFunc_getStdioFileSize(path), uin)
    end
    if not motionData.FileMD5 or 0 >= string.len(motionData.FileMD5) then
      isSave = true
      self:UpMotionFileData(MotionID, "FileMD5", gFunc_getSmallFileMd5(path), uin)
    end
  end
  return isSave
end

function ARMotionCapture:GetSeatData(seq, uin)
  uin = uin or AccountManager:getUin()
  if not self.SeatData[uin] then
    return nil
  end
  if not seq then
    return self.SeatData[uin]
  else
    return self.SeatData[uin][seq]
  end
end

function ARMotionCapture:SetCurSeatData(curSeat)
  self.CurSeatData = curSeat
end

function ARMotionCapture:GetCurSeatData()
  return self.CurSeatData
end

function ARMotionCapture:AddMotionToSeatData(motionID, motionType, seq)
  if not motionType or not seq then
    return nil
  end
  if not self.CurSeatData then
    self.CurSeatData = {}
  end
  if not self.CurSeatData[seq] then
    self.CurSeatData[seq] = {}
  end
  if not self.CurSeatData[seq].Motion then
    self.CurSeatData[seq].Motion = {}
  end
  if not motionID then
    self.CurSeatData[seq].Motion[motionType] = nil
    return
  end
  local motion = self:IDGetMotionFileData(motionID)
  if motion then
    local info = {ID = motionID}
    if motion.From == MotionFromEnum.OFFICIAL then
      info.motionID = tostring(motion.Toaction)
    else
      local motionId = CustomMotionMgr:findCusMotionID(motion.MotionID)
      info.motionID = tostring(motionId)
    end
    self.CurSeatData[seq].Motion[motionType] = info
  end
end

function ARMotionCapture:UpdateSeatData(utype, ...)
  local switch = {
    [self.SeatUpType.SEAT_TOKEN] = function(...)
      local seq, token = ...
      local uin = AccountManager:getUin()
      self.SeatDate[uin][seq].Token = token
    end
  }
  switch[utype](...)
end

function ARMotionCapture:GetNilSeq()
  local seatConfig = self.SeatConfig
  local uin = AccountManager:getUin()
  local seatDate = self.SeatData[uin]
  if not seatConfig or not seatDate then
    return 0
  end
  for i = 1, self.OwnSeatCount do
    local curConfig = seatConfig[i]
    if curConfig then
      local isHas = false
      for k, v in pairs(seatDate) do
        if curConfig.ID == k then
          isHas = true
        end
      end
      if not isHas then
        return curConfig.ID
      end
    else
      return 0
    end
  end
end

function ARMotionCapture:SaveSeatMotionData(mSeq, name, isDel, isSaveRC)
  local param = ""
  local token = ""
  local seq = 0
  local data
  if true == isDel then
    isDel = 1
    if not mSeq or mSeq <= 0 then
      return
    end
    seq = mSeq
  else
    isDel = 0
    if mSeq then
      seq = mSeq
    else
      seq = self:GetNilSeq()
    end
    if seq <= 0 then
      return
    end
    data = self.CurSeatData[mSeq]
    if name == nil then
      name = GetS(3941)
    end
    if data == nil then
      return
    end
    data.Name = name
    param = param .. "&data=" .. JSON:encode(data)
  end
  
  local function callback(ret)
    if ret and 0 == ret.ret then
      if data == nil then
        data = self.CurSeatData[mSeq]
      end
      local uin = AccountManager:getUin()
      if isDel == 0 and isSaveRC then
        self:SeatToMotionData(data)
        ShowGameTipsWithoutFilter(GetS(20381))
        self.SeatData[uin][mSeq] = data
        statisticsGameEventNew(30048, mSeq)
      elseif isDel == 0 then
        ShowGameTipsWithoutFilter(GetS(20380))
        self.SeatData[uin][mSeq] = data
        statisticsGameEventNew(30048, mSeq)
      elseif isDel == 1 then
        ShowGameTipsWithoutFilter(GetS(21833))
        local curSeatId = self:GetCurUseSeatID()
        if curSeatId == mSeq then
          self:SetCurUseSeatID(0)
        end
        self.SeatData[uin][mSeq] = nil
        self.CurSeatData[mSeq] = nil
        if GetInst("UIManager"):GetCtrl("ArchiveUseAction") then
          GetInst("UIManager"):GetCtrl("ArchiveUseAction"):Refresh()
        end
      end
      if isDel == 0 then
        GetInst("UIManager"):GetCtrl("ArchiveActionEdit"):CloseBtnClicked()
        GetInst("UIManager"):Open("ArchiveUseAction")
      end
    else
      ShowGameTipsWithoutFilter(GetS(3941))
    end
  end
  
  local url = g_http_root_map .. "/miniw/skin/?act=set_custom_motion_seat&seq=" .. seq .. "&del=" .. isDel .. "&" .. http_getS1Map() .. param
  ns_http.func.rpc(url, callback, nil, nil, true)
end

function ARMotionCapture:BuyMotionSeat(ret_callback)
  local function callback(ret)
    if ret and 0 == ret.ret then
      threadpool:work(function()
        ARMotionCapture:LoadSelfSeatData(true)
        
        if ret_callback then
          ret_callback()
        end
        ShowGameTipsWithoutFilter(GetS(4773))
      end)
    else
      ShowGameTipsWithoutFilter(GetS(4774))
    end
  end
  
  local url = g_http_root_map .. "/miniw/skin/?act=buy_custom_motion_seat_position" .. "&" .. http_getS1Map()
  ns_http.func.rpc(url, callback, nil, nil, true)
end

function ARMotionCapture:UseMotionSeat(seatId, ret_callback)
  if not seatId or not tonumber(seatId) then
    return
  end
  
  local function callback(ret)
    if ret.ret then
      local uin = AccountManager:getUin()
      local oldUsedSeatID = ret.old_seq or 0
      if self.SeatData[uin] then
        if self.SeatData[uin][oldUsedSeatID] and self.SeatData[uin][oldUsedSeatID].isUsed then
          self.SeatData[uin][oldUsedSeatID].isUsed = false
        end
        if self.SeatData[uin][seatId] and not self.SeatData[uin][seatId].isUsed then
          self.SeatData[uin][seatId].isUsed = true
          self:SetCurUseSeatID(seatId)
        else
          self:SetCurUseSeatID(0)
        end
        if ret_callback then
          ret_callback()
        end
      end
    end
  end
  
  local url = g_http_root_map .. "/miniw/skin/?act=set_used_custom_motion_seat&seq=" .. seatId .. "&" .. http_getS1Map()
  ns_http.func.rpc(url, callback, nil, nil, true)
end

function ARMotionCapture:GetMotionIDToMotionType(motionID)
  local motionMap = {
    [MotionTypeEnum.CUSTOM] = 0,
    [MotionTypeEnum.STAND] = 100100,
    [MotionTypeEnum.RUN] = 100101,
    [MotionTypeEnum.SIT_DOWN] = 100103,
    [MotionTypeEnum.LIE_DOWN] = 100102,
    [MotionTypeEnum.SWIMMING] = 100104,
    [MotionTypeEnum.ATTACK] = 100105,
    [MotionTypeEnum.DIE] = 100106,
    [MotionTypeEnum.BEAR_ATTACK] = 100107,
    [MotionTypeEnum.SAY_HELLO] = 100140,
    [MotionTypeEnum.THINK_DOWN] = 100162,
    [MotionTypeEnum.WEEP] = 100159,
    [MotionTypeEnum.GET_ANGRY] = 100158,
    [MotionTypeEnum.STRETCH_ONESELF] = 100163,
    [MotionTypeEnum.VICTORY] = 100155,
    [MotionTypeEnum.THANKS] = 100131,
    [MotionTypeEnum.LEISURE_ACTION] = 100130,
    [MotionTypeEnum.FALL_GROUND] = 100157,
    [MotionTypeEnum.POSE] = 100133
  }
  for k, v in pairs(motionMap) do
    if tonumber(v) == tonumber(motionID) then
      return k
    end
  end
  return 0
end

function ARMotionCapture:GetMotionTypeToMotionID(motionType)
  local motionMap = {
    [MotionTypeEnum.CUSTOM] = 0,
    [MotionTypeEnum.STAND] = 100100,
    [MotionTypeEnum.RUN] = 100101,
    [MotionTypeEnum.SIT_DOWN] = 100103,
    [MotionTypeEnum.LIE_DOWN] = 100102,
    [MotionTypeEnum.SWIMMING] = 100104,
    [MotionTypeEnum.ATTACK] = 100105,
    [MotionTypeEnum.DIE] = 100106,
    [MotionTypeEnum.BEAR_ATTACK] = 100107,
    [MotionTypeEnum.SAY_HELLO] = 100140,
    [MotionTypeEnum.THINK_DOWN] = 100162,
    [MotionTypeEnum.WEEP] = 100159,
    [MotionTypeEnum.GET_ANGRY] = 100158,
    [MotionTypeEnum.STRETCH_ONESELF] = 100163,
    [MotionTypeEnum.VICTORY] = 100155,
    [MotionTypeEnum.THANKS] = 100131,
    [MotionTypeEnum.LEISURE_ACTION] = 100130,
    [MotionTypeEnum.FALL_GROUND] = 100157,
    [MotionTypeEnum.POSE] = 100133
  }
  return motionMap[motionType]
end

function ARMotionCapture:getCurOWRealUin()
  if ClientCurGame then
    if ClientCurGame and ClientCurGame:isInGame() then
      local wdesc = AccountManager:getCurWorldDesc()
      if wdesc then
        return wdesc.realowneruin
      end
    else
      local _, realuin = GetInst("ResourceDataManager"):GetSelectMapInfo()
      return realuin
    end
  end
  return nil
end

function ARMotionCapture:getCurWorldDesc()
  if ClientCurGame then
    if ClientCurGame and ClientCurGame:isInGame() then
      return AccountManager:getCurWorldDesc()
    else
      local owid = self:getCurWorldId()
      return 0 < owid and AccountManager:findWorldDesc(owid) or nil
    end
  end
end

function ARMotionCapture:getCurWorldId()
  if ClientCurGame then
    if ClientCurGame and ClientCurGame:isInGame() then
      return CurWorld and CurWorld:getOWID() or 0
    else
      local owid, _ = GetInst("ResourceDataManager"):GetSelectMapInfo()
      return owid or 0
    end
  end
end

function ARMotionCapture:LoadLocalMapMotionData()
  local owid = self:getCurWorldId()
  if owid == 0 then
    return
  end
  local file_ = "data/w" .. owid .. "/custommotion/MotionData.list"
  local s_ = gFunc_readTxtFile(file_)
  local t_
  if s_ ~= "" then
    t_ = ScriptSupportSetting:SafeReadConfig("do local ret=" .. s_ .. " return ret end")
  end
  t_ = t_ or {}
  self.MapMotionData = t_
  self.MapMotionReferences = {}
  local uin = self:getCurOWRealUin()
  if uin then
    if not self.MapMotionData[uin] then
      self.MapMotionData[uin] = {}
    end
    self:SetMotionReference(self:GetAllMotionsData(uin, MAP_LIB), self.MapMotionReferences)
  end
  local worldDesc = AccountManager:getCurWorldDesc()
  self.isInModelMap = false
  if worldDesc and worldDesc.gwid and worldDesc.pwid then
    self.isInModelMap = 0 < worldDesc.gwid and 0 < worldDesc.pwid
  end
end

function ARMotionCapture:SaveLocalMapMotionData()
  local owid = self:getCurWorldId()
  if owid == 0 then
    return
  end
  local file_ = "data/w" .. owid .. "/custommotion/MotionData.list"
  local s_ = table_tostring(self.MapMotionData)
  gFunc_writeTxtFile(file_, s_)
end

function ARMotionCapture:ClearMapMotionData()
  self.MapMotionData = {}
  self.isInModelMap = false
end

function ARMotionCapture:MoveMapMotionToGeneraMotion(motionsID)
  local uin = ARMotionCapture:getCurOWRealUin()
  if not uin then
    return
  end
  local authuin = AccountManager:getUin()
  if self.MapMotionData[uin] and self.MapMotionData[uin][motionsID] and self.MotionsData[authuin] then
    self.MotionsData[authuin][motionsID] = {}
    self:CloneTable(self.MapMotionData[uin][motionsID], self.MotionsData[authuin][motionsID])
    self.MotionsData[authuin][motionsID].NeedAddToRC = false
    self:SaveMotionData(self.MapMotionData[uin][motionsID])
    self:SaveMotionsData(motionsID, false)
    self:ResetMotionReference(self:GetAllMotionsData())
  else
  end
end

function ARMotionCapture:MoveGeneraMotionToMapMoton(motionsID)
  local uin = ARMotionCapture:getCurOWRealUin()
  if not uin then
    return
  end
  local authuin = AccountManager:getUin()
  if self.MotionsData[authuin] and self.MotionsData[authuin][motionsID] and self.MapMotionData[uin] then
    self.MapMotionData[uin][motionsID] = {}
    self:CloneTable(self.MotionsData[authuin][motionsID], self.MapMotionData[uin][motionsID])
    self:SaveLocalMapMotionData()
    self:SetMotionReference({
      self.MapMotionData[uin][motionsID]
    }, self.MapMotionReferences)
  else
  end
end

function ARMotionCapture:CloneTable(org, res)
  for k, v in pairs(org) do
    if type(v) ~= "table" then
      res[k] = v
    else
      res[k] = {}
      self:CloneTable(v, res[k])
    end
  end
end

function ARMotionCapture:DelMapMotion(motionsID)
  local uin = ARMotionCapture:getCurOWRealUin()
  if not uin then
    return
  end
  if self.MotionsData[uin] and self.MotionsData[uin][motionsID] then
    for k, v in pairs(self.MotionsData[uin][motionsID].Motion) do
      if not v.FileName then
        break
      end
      self.MapMotionReferences[v.FileName] = self.MapMotionReferences[v.FileName] - 1
    end
    self.MotionsData[uin][motionsID] = nil
    self:SaveLocalMapMotionData()
  end
end

function ARMotionCapture:ResetMotionReference(srcTable)
  if not srcTable then
    return
  end
  self.MotionReferences = {}
  for k, v in pairs(srcTable) do
    for motionType, motionInfo in pairs(v.Motion) do
      if not motionInfo.FileName then
        break
      end
      if self.MotionReferences[motionInfo.FileName] then
        self.MotionReferences[motionInfo.FileName] = self.MotionReferences[motionInfo.FileName] + 1
      else
        self.MotionReferences[motionInfo.FileName] = 1
      end
    end
  end
end

function ARMotionCapture:SetMotionReference(srcTable, desTable)
  if not srcTable or not desTable then
    return
  end
  for k, v in pairs(srcTable) do
    for motionType, motionInfo in pairs(v.Motion) do
      if not motionInfo.FileName then
        break
      end
      if desTable[motionInfo.FileName] then
        desTable[motionInfo.FileName] = desTable[motionInfo.FileName] + 1
      else
        desTable[motionInfo.FileName] = 1
      end
    end
  end
end

function ARMotionCapture:GetOneMotionReference(fileName, libType)
  if libType and libType == MAP_LIB and self.MapMotionReferences[fileName] then
    return self.MapMotionReferences[fileName]
  elseif self.MotionReferences[fileName] then
    return self.MotionReferences[fileName]
  end
  return 0
end

function ARMotionCapture:SetOneMotionReference(fileName, num, libType)
  if libType and libType == MAP_LIB and self.MapMotionReferences[fileName] then
    self.MapMotionReferences[fileName] = num
  elseif self.MotionReferences[fileName] then
    self.MotionReferences[fileName] = num
  end
end

function ARMotionCapture:IsMotionGroupHaveOffce(fileName)
  local motionData = self:GetSingleMotionData(fileName)
  if motionData == nil then
    return false
  end
  if motionData.DataType == MotionDataType.GROUP then
    for _, value in pairs(motionData.Motion) do
      if value.From == MotionFromEnum.OFFICIAL then
        return true
      end
    end
  end
  return false
end

function ARMotionCapture:MotionIsViolations(motionData)
  if motionData and type(motionData.Motion) == "table" then
    for _, motion in pairs(motionData.Motion) do
      if motion.check_state and motion.check_state ~= MotionAudit_Status.ACT_CHECK_STATE.INIT and (motion.review_ret and motion.review_ret ~= MotionAudit_Status.ACT_CHECK_RESULT.OK or motion.check_ret and motion.check_ret ~= MotionAudit_Status.ACT_CHECK_RESULT.OK) then
        return true
      end
    end
  elseif motionData and motionData.check_state and motionData.check_state ~= MotionAudit_Status.ACT_CHECK_STATE.INIT and (motionData.review_ret and motionData.review_ret ~= MotionAudit_Status.ACT_CHECK_RESULT.OK or motionData.check_ret and motionData.check_ret ~= MotionAudit_Status.ACT_CHECK_RESULT.OK) then
    return true
  end
  return false
end
