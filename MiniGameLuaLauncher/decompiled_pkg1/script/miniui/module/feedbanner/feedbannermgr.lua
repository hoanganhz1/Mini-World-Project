local FeedBannerMgr = Class("FeedBannerMgr")
local instance
local feedCacheFile = g_photo_root .. "feedBanner.list"
local testListData = {}
local feedOpendStatus = true

function FeedBannerMgr:GetInst()
  if instance == nil then
    instance = ClassList.FeedBannerMgr.instance()
  end
  return instance
end

function FeedBannerMgr:SetFeedOpenStatus(bStatus)
  feedOpendStatus = bStatus
end

function FeedBannerMgr:GetFeedOpenStatus()
  return feedOpendStatus
end

function FeedBannerMgr:MainUiAligCenter(widgets, offset)
  if self:GetFeedOpenStatus() then
    return
  end
  local offset = offset or {x = -104, y = 0}
  for i, v in ipairs(widgets or {}) do
    local pos = v:getPosition()
    v:setPosition(pos.x + offset.x, pos.y + offset.y)
  end
end

function FeedBannerMgr:InitMgr(param)
  self:LoadFeedCache()
  GetInst("FeedBannerView"):InitView(param)
  GetInst("FeedBannerModel"):InitModel(param)
  self:RegisterUIEvents()
  self:RequestPageData(1, nil, nil, true)
end

function FeedBannerMgr:LoadFeedCache()
  self.bannerTimeCache = {}
  if not gFunc_isFileExist(feedCacheFile) then
    gFunc_writeTxtFile(feedCacheFile, JSON:encode(self.bannerTimeCache))
  else
    local data = gFunc_readTxtFile(feedCacheFile)
    xpcall(function()
      self.bannerTimeCache = JSON:decode(data)
    end, function()
      print("sundy--FeedBannerMgr:LoadFeedCache Faild--->>>", feedCacheFile, data)
    end)
  end
  self:DeleteCacheFile()
end

function FeedBannerMgr:DeleteCacheFile()
  local daySec = 86400
  local timeout = 30 * daySec
  local curTime = GetInst("TimerUtil"):GetZeroTime()
  local removeTab = {}
  for k, v in pairs(self.bannerTimeCache) do
    if v and v + timeout < curTime.day then
      table.insert(removeTab, k)
    end
  end
  for i, v in ipairs(removeTab) do
    xpcall(function()
      gFunc_deleteStdioFile(g_photo_root .. v)
    end, function()
      print("sundy--FeedBannerMgr:DeleteCacheFile Faild--->>>", v)
    end)
  end
end

function FeedBannerMgr:SetFileTimeCache(fName)
  local curTime = GetInst("TimerUtil"):GetZeroTime()
  local cacheTime = self.bannerTimeCache[fName] or 0
  if curTime.day == cacheTime then
    return
  end
  self.bannerTimeCache[fName] = curTime.day
end

function FeedBannerMgr:WriteFileTimeCache()
  local content = JSON:encode(self.bannerTimeCache)
  if content then
    gFunc_writeTxtFile(feedCacheFile, content)
  end
end

function FeedBannerMgr:SetUrlTexture(url, call)
  if "string" == type(url) and 0 < #url and string.find(url, "http") then
    local fileName = getHttpUrlLastPart(url) .. "_"
    local filePath = g_photo_root .. fileName
    if gFunc_isFileExist(filePath) then
      if call then
        call(filePath)
      end
      self:SetFileTimeCache(fileName)
    else
      self:LoadUrlTexture(url, fileName, call)
    end
  elseif call then
    call("ui://c_hpm/img_banner")
  end
end

function FeedBannerMgr:LoadUrlTexture(url, fileName, call)
  if "string" == type(url) and 0 < #url then
    local filePath = g_photo_root .. fileName
    ns_http.func.downloadPng(url, filePath, nil, nil, function()
      local fsize = gFunc_getStdioFileSize(filePath) / 1000
      if 0 < fsize then
        self:SetUrlTexture(url, call)
      end
    end)
  end
end

function FeedBannerMgr:RegisterUIEvents()
  local widgets = GetInst("FeedBannerView"):GetNodes()
  if widgets.list_banner then
    GetInst("MiniUIComponents"):setCallback(widgets.list_banner, "GList.itemRenderer", function(comp, idx, obj)
      local itemData = GetInst("FeedBannerModel"):GetFeedListDataByIdx(idx + 1)
      standReportEvent("1", "MINI_HOMEPAGE_NEWSFEED_1", "NewsFeed", "view", {
        slot = idx,
        standby1 = itemData.id
      })
      self:ItemEvents(idx, obj, itemData)
      GetInst("FeedBannerView"):ItemRenderer(idx, obj, itemData)
    end)
    self:SetListItemNumber(0)
    GetInst("MiniUIEventDispatcher"):addEventListener(widgets.list_banner, UIEventType_PullUpRelease, function(obj, context)
      local curPage = GetInst("FeedBannerModel"):GetFeedListPage()
      local curVersion = GetInst("FeedBannerModel"):GetFeedListVersion()
      self:RequestPageData(curPage + 1, curVersion)
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(widgets.list_banner, UIEventType_PullDownRelease, function(obj, context)
      self:RequestPageData(1)
    end)
  end
end

function FeedBannerMgr:ItemEvents(idx, sender, data)
  local item = tolua.cast(sender, "miniui.GButton")
  GetInst("FeedBannerView"):ItemScrollHead(item, false)
  item.cellData = data
  self:RigisterVirtualCellSrollEndEvent(item, function()
    local posx = item:getScrollPane():getPosX()
    if 0 < posx then
      standReportEvent("1", "MINI_HOMEPAGE_NEWSFEED_1", "Like", "view", {
        standby1 = data.id
      })
      standReportEvent("1", "MINI_HOMEPAGE_NEWSFEED_1", "Dislike", "view", {
        standby1 = data.id
      })
    end
  end)
  local btn_great = item:getChild("btn_great")
  self:RigisterVirtualCellClickEvent(btn_great, function(obj, context)
    if data then
      GetInst("FeedBannerView"):ItemScrollHead(item, true)
      ShowGameTipsWithoutFilter(GetS(1100028))
      standReportEvent("1", "MINI_HOMEPAGE_NEWSFEED_1", "Like", "click", {
        standby1 = data.id
      })
    end
  end)
  local btn_tread = item:getChild("btn_tread")
  self:RigisterVirtualCellClickEvent(btn_tread, function(obj, context)
    if data then
      GetInst("FeedBannerView"):ItemScrollHead(item, true)
      ShowGameTipsWithoutFilter(GetS(1100027))
      standReportEvent("1", "MINI_HOMEPAGE_NEWSFEED_1", "Dislike", "click", {
        standby1 = data.id
      })
    end
  end)
  local btn_banner = item:getChild("btn_banner")
  self:RigisterVirtualCellClickEvent(btn_banner, function(obj, context)
    if not GetInst("FeedBannerView"):ItemScrollHead(item, true) then
      return
    end
    if data then
      standReportEvent("1", "MINI_HOMEPAGE_NEWSFEED_1", "NewsFeed", "click", {
        slot = idx,
        standby1 = data.id
      })
      self:OnBannerJump(data)
    end
  end)
end

function FeedBannerMgr:RigisterVirtualCellSrollEndEvent(sender, call)
  if sender then
    if sender.key then
      GetInst("MiniUIEventDispatcher"):removeEventListener(sender, sender.key)
      sender.key = nil
    end
    sender.key = GetInst("MiniUIEventDispatcher"):addEventListener(sender, UIEventType_ScrollEnd, function(obj, context)
      if call then
        call(obj, context)
      end
    end)
  end
end

function FeedBannerMgr:RigisterVirtualCellClickEvent(sender, call)
  if sender then
    if sender.key then
      GetInst("MiniUIEventDispatcher"):removeEventListener(sender, sender.key)
      sender.key = nil
    end
    sender.key = GetInst("MiniUIEventDispatcher"):addEventListener(sender, UIEventType_Click, function(obj, context)
      if call then
        call(obj, context)
      end
    end)
  end
end

function FeedBannerMgr:SetListItemNumber(count)
  local widgets = GetInst("FeedBannerView"):GetNodes()
  if widgets.list_banner then
    local curItemsCount = widgets.list_banner:getNumItems()
    widgets.list_banner:setVirtual()
    widgets.list_banner:setNumItems(count)
    if count <= curItemsCount then
      widgets.list_banner:getScrollPane():scrollBottom()
    end
  end
end

function FeedBannerMgr:OnBannerJump(data)
  if GetInst("mainDataMgr"):BolInGuide() then
    return
  end
  threadpool:work(function()
    local jump_type = data.jump_type
    local params = string.split(data.jump_to, ",")
    if jump_type == 0 then
      global_jump_ui(tonumber(params[1]), params[2], params[3])
    elseif jump_type == 1 then
      open_http_link(params[1], params[2], params[3])
    elseif jump_type == 2 then
      open_http_link(params[1], params[2], params[3])
    end
  end)
end

function FeedBannerMgr:DealWithErrorCode(ret)
  if ret and ret.ret and ret.ret ~= 0 then
    ShowGameTipsWithoutFilter(GetS(ret.ret))
  end
end

function FeedBannerMgr:RequestPageData(page, version, successCall, bSilence)
  local url = g_http_root .. "/miniw/feed?"
  local reqParams = {
    act = "fetch_homepage_feeds",
    id = page or 1,
    feed_ver = version
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  ShowLoadLoopFrame(true, "FeedBannerMgr:RequestPageData feed?act=fetch_homepage_feeds")
  ns_http.func.rpc(url, function(ret)
    ShowLoadLoopFrame(false)
    if ret and ret.ret == 0 then
      GetInst("FeedBannerModel"):MergeFeedPageData(ret.data)
      self:SetListItemNumber(GetInst("FeedBannerModel"):GetFeedListCount())
      if successCall then
        successCall()
      end
    end
    if not bSilence then
      self:DealWithErrorCode(ret)
    end
  end, nil, nil, true, true)
end
