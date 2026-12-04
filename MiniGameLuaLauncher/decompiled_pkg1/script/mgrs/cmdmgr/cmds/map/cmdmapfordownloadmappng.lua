local cmdMapForDownloadMapPng = ClassEx("cmdMapForDownloadMapPng", ClassList.cmdBase)

function cmdMapForDownloadMapPng:onInit()
end

function cmdMapForDownloadMapPng:onEnter()
  local node = self.mParam.node
  local url = self.mParam.url
  if tolua.isnull(node) then
    self:endSelf()
  end
  local customData = node:getCustomData()
  if "table" ~= type(customData) then
    customData = {}
  end
  customData.DownloadPngGenid = url
  node:setCustomData(customData)
  
  local function callback(status, errcode, filepath, userdata)
    if not tolua.isnull(node) then
      local customData = node:getCustomData()
      if "table" ~= type(customData) then
        customData = {}
      end
      userdata = userdata or {}
      if userdata.url == customData.DownloadPngGenid and status == NewMiniWorksServiceDownloadStatus.downloadSucess then
        node:setURL(filepath)
        self.mCmdMgr:stop()
      else
        self:endSelf()
      end
    else
      self.mCmdMgr:stop()
    end
  end
  
  GetInst("NewMiniWorksService"):DownloadPng(url, nil, nil, 0, {url = url}, callback)
end
