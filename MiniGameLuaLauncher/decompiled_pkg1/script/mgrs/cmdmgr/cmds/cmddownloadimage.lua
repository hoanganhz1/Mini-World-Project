local cmdDownloadImage = ClassEx("cmdDownloadImage", ClassList.cmdBase)

function cmdDownloadImage:onInit()
end

function cmdDownloadImage:onEnter()
  local url = self.mParam.pic_url
  local extParam = self.mParam.extParam
  local fileName = GetInst("imageDownloadMgr"):GetLocalPicPath(url)
  self.startTime = getServerTime()
  
  local function callback(status, errcode, filepath, userdata)
    local event = "failed"
    if status == NewMiniWorksServiceDownloadStatus.downloadSucess then
      gFunc_renameStdioPath(filepath, fileName)
      GetInst("eventMgr"):dispatch(GameEnum.eEvent.eImageDownloaded, {imagePath = fileName})
      GetInst("eventMgr"):dispatch(EnumGameEvent.Notice_ImageDownloaded, url)
      self.mCmdMgr:stop()
      event = "success"
    else
      GetInst("eventMgr"):dispatch(EnumGameEvent.Notice_ImageDownloadFail, url)
      self:endSelf()
    end
    if extParam.type == imageDownloadMgr_CallerType.strongPopQueue then
      local faceId = extParam.id
      local standByParam = {
        extra_id = faceId,
        extra_id_type = "face_id",
        standby3 = errcode,
        standby1 = status,
        standby4 = getServerTime() - self.startTime
      }
      standReportEvent("10000", "TECH_MARK", "FacePopUpLoad", event, standByParam)
    end
  end
  
  GetInst("NewMiniWorksService"):DownloadPng(url, fileName, nil, 0, {url = url}, callback)
end
