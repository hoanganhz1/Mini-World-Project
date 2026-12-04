local imageDownloadMgr = Class("imageDownloadMgr")
imageDownloadMgr_CallerType = {
  strongPopQueue = "strongPopQueue"
}
local instance

function imageDownloadMgr:GetInst()
  if instance == nil then
    instance = ClassList.imageDownloadMgr.instance()
  end
  return instance
end

function imageDownloadMgr:Init()
  self.mCmdQueueTable = {}
end

function imageDownloadMgr:downImage(urls, extParam)
  if not urls then
    return
  end
  if type(urls) == "string" then
    urls = {urls}
  end
  if not urls[1] then
    return
  end
  local path = self:GetLocalPicPath(urls[1])
  if path and gFunc_isFileExist(path) then
    GetInst("eventMgr"):dispatch(GameEnum.eEvent.eImageDownloaded, {imagePath = path})
    GetInst("eventMgr"):dispatch(EnumGameEvent.Notice_ImageDownloaded, urls[1])
    return
  end
  local queueKey = self:makeFileKey(urls[1])
  if self.mCmdQueueTable[queueKey] then
    return
  end
  self.mCmdQueueTable[queueKey] = ClassList.cmdMgr:new()
  for key, var in ipairs(urls) do
    self.mCmdQueueTable[queueKey]:pushCmd(ClassList.cmdDownloadImage.new({pic_url = var, extParam = extParam}))
    if key ~= #urls then
      self.mCmdQueueTable[queueKey]:pushCmd(ClassList.cmdDelay.new({delayTime = 0.5}))
    end
  end
  self.mCmdQueueTable[queueKey]:runRepeat(3, function()
    self.mCmdQueueTable[queueKey] = nil
  end)
end

function imageDownloadMgr:makeFileKey(pic_url)
  return ns_advert.func.trimUrlFile(pic_url)
end

function imageDownloadMgr:GetTempPicPath(pic_url)
  if pic_url then
    local path = g_download_root .. ns_advert.func.trimUrlFile(pic_url) .. ".tmp"
    return path
  end
  return g_download_root .. "strongpopup.tmp"
end

function imageDownloadMgr:GetLocalPicPath(pic_url)
  if pic_url then
    local path = g_download_root .. ns_advert.func.trimUrlFile(pic_url) .. "_"
    return path
  end
  return ""
end
