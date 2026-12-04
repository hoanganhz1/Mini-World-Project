local GameHallCompComListView = ClassEx("GameHallCompComListView", ClassList.UIBaseView)

function GameHallCompComListView:Create(param)
  return ClassList.GameHallCompComListView.new(param)
end

function GameHallCompComListView:Init(param)
  self.super:Init(param)
  self.defaultItemWidth = 0
  self.isPause = false
  self.isObjInited = false
end

function GameHallCompComListView:InitView(contentCfg)
  self.widgets.listCards:setNumItems(0)
  self.widgets.listCards:getScrollPane():cancelDragging()
  self.widgets.listSubTitle:setVirtual()
  self.widgets.listSubTitle:setNumItems(0)
  self.widgets.listSubTitle:getScrollPane():cancelDragging()
  self.widgets.listSubTitle:getScrollPane():setMouseWheelEnabled(false)
  local list = self.widgets.listCards
  local listSubTitle = self.widgets.listSubTitle
  local listBanner = self.widgets.listBanner
  local c1 = self.controllers.c1
  list:setDefaultItem(contentCfg.defaultItemUrl)
  list:setVirtual()
  list:getScrollPane():cancelDragging()
  listSubTitle:setVirtual()
  listSubTitle:getScrollPane():cancelDragging()
  listBanner:setVirtualAndLoop()
  listBanner:getScrollPane():cancelDragging()
  self.isObjInited = true
  local subTitles = contentCfg.subTitles or {}
  local banners = contentCfg:GetBanners()
  local showBanner = 0 < #banners
  local showSubTitle = 1 < #subTitles
  if showBanner and showSubTitle then
    c1:setSelectedIndex(1)
    listSubTitle:setNumItems(#subTitles)
    self.widgets.topContent.maxHeight = self.widgets.topContent:getHeight()
    self.widgets.topContent.midHeight = self.widgets.topContent.maxHeight
    local rzobj = self.widgets.topContent:getChild("resizeNode")
    if rzobj then
      self.widgets.topContent.midHeight = rzobj:getHeight()
    end
    self:_IN_RefreshSubTitlesPosition(true)
  elseif showBanner and not showSubTitle then
    c1:setSelectedIndex(2)
    listSubTitle:setNumItems(#subTitles)
    self.widgets.topContent.maxHeight = self.widgets.topContent:getHeight()
    self.widgets.topContent.midHeight = self.widgets.topContent.maxHeight
    self:_IN_RefreshSubTitlesPosition(true)
  elseif not showBanner and showSubTitle then
    c1:setSelectedIndex(3)
    listSubTitle:setNumItems(#subTitles)
    self.widgets.topContent.maxHeight = self.widgets.topContent:getHeight()
    self.widgets.topContent.midHeight = self.widgets.topContent.maxHeight
    self:_IN_RefreshSubTitlesPosition(true)
  else
    c1:setSelectedIndex(0)
    listSubTitle:setNumItems(0)
    self.widgets.topContent.maxHeight = self.widgets.topContent:getHeight()
    self.widgets.topContent.midHeight = self.widgets.topContent.maxHeight
    self:_IN_RefreshSubTitlesPosition(false)
  end
  listSubTitle:setSelectedIndex(0)
  self:ResetBannerList(contentCfg)
end

function GameHallCompComListView:RegObjScheduler(obj, scheduleName, func, interval, repeatTimes, delay, paused)
  local customData = obj:getCustomData()
  if "table" ~= type(customData) then
    customData = {}
  end
  scheduleName = scheduleName or ""
  local schedulerKeys = safe_string2table(customData.ObjSchedulerKeys or "") or {}
  if schedulerKeys[scheduleName] then
    GetInst("MiniUIScheduler"):unreg(schedulerKeys[scheduleName])
  end
  schedulerKeys[scheduleName] = nil
  interval = tonumber(interval) or 0
  if func and 0 < interval then
    schedulerKeys[scheduleName] = GetInst("MiniUIScheduler"):regPrivate(obj, func, interval, repeatTimes, delay, paused)
  end
  customData.ObjSchedulerKeys = table_tostring(schedulerKeys)
  if next(customData) then
    obj:setCustomData(customData)
  else
    obj:setCustomData(nil)
  end
end

function GameHallCompComListView:AutoTurnBannerList()
  if tolua.isnull(self.root) then
    return
  end
  if tolua.isnull(self.widgets.listBanner) then
    return
  end
  if self.isPause then
    return
  end
  local nums = self.widgets.listBanner:getNumItems()
  local firstIdx = self.widgets.listBanner:getFirstChildInView()
  if 1 < nums then
    self.widgets.listBanner:getScrollPane():scrollRight(1, true)
  end
end

function GameHallCompComListView:Refresh(contentCfg)
  self.isPause = false
  self:ResetListCardsColumn(contentCfg)
end

function GameHallCompComListView:onPause()
  self.isPause = true
end

function GameHallCompComListView:Root_SizeChange(contentCfg)
  self:ResetListCardsColumn(contentCfg)
  self:ResetBannerList(contentCfg)
end

function GameHallCompComListView:ResetBannerList(contentCfg)
  local banners, turnSeq = contentCfg:GetBanners()
  local listBanner = self.widgets.listBanner
  local listBannerPot = self.widgets.listBannerPot
  listBannerPot:setNumItems(0)
  listBanner:setNumItems(0)
  self:RegObjScheduler(listBanner, "listBanner")
  if 0 < #banners then
    listBanner:setNumItems(#banners)
    listBanner:setTouchable(true)
    listBanner:getScrollPane():setTouchEffect(1 < #banners)
    listBanner:scrollToView(0)
    if 1 < #banners then
      local thisself = self
      listBannerPot:setNumItems(#banners)
      self:List_bannerScrolling()
      self:RegObjScheduler(listBanner, "listBanner", function()
        thisself:AutoTurnBannerList()
      end, turnSeq, 9999)
    end
  end
end

function GameHallCompComListView:ResetListCardsColumn(contentCfg)
  local list = self.widgets.listCards
  local url2 = UIPackage:normalizeURL(contentCfg.defaultItemUrl)
  local viewWidth = list:getWidth()
  if viewWidth and url2 and url2 ~= "" then
    local tmpObj = UIPackage:createObjectFromURL(url2)
    if tmpObj then
      local itemWidth = tmpObj:getWidth()
      self.defaultItemWidth = itemWidth
      local columnCount = math.floor(viewWidth / itemWidth)
      if 1 < columnCount then
        list:setColumnCount(columnCount)
        local gap = math.floor(viewWidth - itemWidth * columnCount) / (columnCount - 1)
        gap = math.min(gap, 2)
        list:setAlign(1)
        list:setColumnGap(gap)
      else
        list:setColumnCount(1)
        list:setColumnGap(0)
        list:setAlign(1)
      end
    end
  end
end

function GameHallCompComListView:GetListCardsColNum()
  local list = self.widgets.listCards
  return math.max(1, list:getColumnCount())
end

function GameHallCompComListView:GetPageItemCurScrollY()
  if not tolua.isnull(self.root) then
    local plane = self.widgets.listCards:getScrollPane()
    return plane:getPosY()
  end
  return 0
end

function GameHallCompComListView:GetPageInListItemNum()
  if not tolua.isnull(self.root) then
    return self.widgets.listCards:getNumItems()
  end
end

function GameHallCompComListView:ScrollToTop()
  local plane = self.widgets.listCards:getScrollPane()
  if self.widgets.listSubTitle:getNumItems() > 0 then
    self:_IN_RefreshSubTitlesPosition(true)
  else
    self:_IN_RefreshSubTitlesPosition(false)
  end
  plane:setPosY(plane:getPosY() - 1)
  plane:scrollToView({
    x = 0,
    y = 0,
    width = 0,
    height = 0
  }, true, true)
end

function GameHallCompComListView:_IN_RefreshSubTitlesPosition(spread, step)
  if self.widgets.topContent then
    local cury = self.widgets.topContent:getHeight()
    local maxy = self.widgets.topContent.maxHeight
    if step and not spread then
      if self.widgets.header:isVisible() and self.widgets.header:getHeight() > 2 then
        return
      end
    elseif step and spread and self.widgets.listCards:getScrollPane():getPosY() > 0 then
      maxy = self.widgets.topContent.midHeight
    end
    step = math.abs(step or maxy)
    if spread then
      self.widgets.topContent:setHeight(math.min(maxy, cury + step))
    else
      self.widgets.topContent:setHeight(math.max(0, cury - step))
    end
  end
end

function GameHallCompComListView:GetListCardsHeaderSelectIndex()
  return self.widgets.header:getController("c1"):getSelectedIndex()
end

function GameHallCompComListView:SetListCardsHeaderSelectIndex(idx)
  return self.widgets.header:getController("c1"):setSelectedIndex(idx)
end

function GameHallCompComListView:RefreshListCardsHeadLock()
  local header = self.widgets.header
  local list = self.widgets.listCards
  local ctrlIdx = header:getController("c1"):getSelectedIndex()
  if ctrlIdx == 2 then
    list:getScrollPane():lockHeader(header:getSourceSize().height)
  elseif ctrlIdx == 3 or ctrlIdx == 4 then
    list:getScrollPane():lockHeader(0)
  else
    list:getScrollPane():lockHeader(0)
  end
end

function GameHallCompComListView:GetListCardsFooterSelectIndex()
  local v = self.widgets.footer:getController("c1"):getSelectedIndex()
  return v
end

function GameHallCompComListView:SetListCardsFooterSelectIndex(idx)
  return self.widgets.footer:getController("c1"):setSelectedIndex(idx)
end

function GameHallCompComListView:GetListCardsFooterHeight()
  local footer = self.widgets.footer
  local h = footer:getHeight()
  return footer:isVisible() and h or 0
end

function GameHallCompComListView:RefreshListCardsFooterLock(reHeight)
  local footer = self.widgets.footer
  local list = self.widgets.listCards
  local ctrlIdx = footer:getController("c1"):getSelectedIndex()
  if ctrlIdx == 2 then
    local h = footer:getInitSize().height
    list:getScrollPane():lockFooter(h)
    if reHeight then
      footer:setHeight(h)
    end
  elseif ctrlIdx == 3 or ctrlIdx == 4 then
    list:getScrollPane():lockFooter(0)
    if reHeight then
      footer:setHeight(0)
    end
  else
    list:getScrollPane():lockFooter(0)
    if reHeight then
      footer:setHeight(0)
      if list:getScrollPane():isBottomMost() and 0 < list:getScrollPane():getPosY() then
        list:getScrollPane():scrollToView({
          x = 0,
          y = list:getScrollPane():getPosY() - 1,
          width = 0,
          height = 0
        }, false, false)
      end
    end
  end
end

function GameHallCompComListView:RenderList_subTitleItem(obj, subTitleCfg)
  local toolInterface = GetInst("GameHallToolInterface")
  obj = tolua.cast(obj, "miniui.GButton")
  if subTitleCfg then
    obj:setTitle(toolInterface:TransTextToStringdef(subTitleCfg.name))
  else
    obj:setTitle("")
  end
end

function GameHallCompComListView:RenderList_bannerItem(obj, bannerCfg)
  if bannerCfg then
    local toolInterface = GetInst("GameHallToolInterface")
    local textureObj = tolua.cast(obj, "miniui.GComponent"):getChild("loaderTexture")
    textureObj = tolua.cast(textureObj, "miniui.GLoader")
    toolInterface:DownloadPng(textureObj, bannerCfg.imgUrl, "ui/snap_empty.png", true)
    obj:setWidth(self.widgets.listBanner:getWidth())
  end
end

function GameHallCompComListView:List_bannerScrolling()
  local listBanner = self.widgets.listBanner
  local listBannerPot = self.widgets.listBannerPot
  if tolua.isnull(listBanner) or tolua.isnull(listBannerPot) then
    return false, nil
  end
  if listBanner:getNumItems() > 0 then
    local midX = listBanner:getScrollPane():getPosX() + listBanner:getViewWidth() / 2
    local cnt = listBanner:numChildren()
    local childIdx = 1
    local minDist = 16777215
    if 0 < cnt then
      for i = 0, cnt - 1 do
        local obj = listBanner:getChildAt(i)
        local dist = math.abs(midX - obj:getX() - obj:getWidth() / 2)
        if minDist > dist then
          childIdx = i
          minDist = dist
        end
      end
      local itemIdx = listBanner:childIndexToItemIndex(childIdx)
      local preidx = listBannerPot:getSelectedIndex()
      if 0 <= itemIdx and itemIdx < listBannerPot:getNumItems() then
        listBannerPot:setSelectedIndex(itemIdx)
        listBannerPot:resizeToFit(listBannerPot:getNumItems())
        if preidx ~= itemIdx then
          return true, listBanner:getChildAt(childIdx)
        end
      end
    end
  end
  return false, nil
end

function GameHallCompComListView:GetCurBannerIdx()
  local listBannerPot = self.widgets.listBannerPot
  if tolua.isnull(listBannerPot) or listBannerPot:numChildren() == 0 then
    return -1
  end
  return listBannerPot:getSelectedIndex()
end

function GameHallCompComListView:RefreshToTopBtnShow()
  local plane = self.widgets.listCards:getScrollPane()
  self.widgets.btnToTop:setVisible(plane:getPosY() > plane:getViewSize().height)
end

function GameHallCompComListView:RefreshSubTitlesPos(delta)
  if self.widgets.listSubTitle:getNumItems() > 0 and delta.y ~= 0 then
    local plane = self.widgets.listCards:getScrollPane()
    if plane:isBottomMost() and plane:getPosY() ~= 0 then
      return
    else
      self:_IN_RefreshSubTitlesPosition(0 > delta.y, math.abs(delta.y))
    end
  end
end

function GameHallCompComListView:RefreshListCardsView(data, scrollToY, fillRow, onlyClean)
  if tolua.isnull(self.widgets.listCards) then
    return
  end
  if not self.isObjInited then
    return
  end
  local num = #data
  if fillRow then
    local colNum = self:GetListCardsColNum()
    if num > 2 * colNum then
      num = num - num % colNum
    end
  end
  num = math.max(num, 0)
  if 0 < num then
    num = math.max(num, self.widgets.listCards:getColumnCount())
  end
  self.widgets.listCards.schedulerFlag = false
  local itemNum = self.widgets.listCards:getNumItems()
  if not (itemNum ~= 0 and data.page) or data.page == 0 then
    self.widgets.listCards.schedulerFlag = true
  end
  self.widgets.listCards:setNumItems(num)
  self.widgets.listCards:setVisible(onlyClean or 0 < num)
  self:SetNoDataTipsVisible(not onlyClean and num == 0)
  if scrollToY then
    local plane = self.widgets.listCards:getScrollPane()
    plane:scrollToView({
      x = 0,
      y = scrollToY,
      width = 0,
      height = 0
    }, false, true)
  end
  self.widgets.listCards.schedulerFlag = false
end

function GameHallCompComListView:GetSubTitleSelectedIdx(idx)
  return self.widgets.listSubTitle:getSelectedIndex()
end

function GameHallCompComListView:GetSubTitleShowingIdxs(idx)
  local listSubTitle = self.widgets.listSubTitle
  local nums = listSubTitle:getNumItems()
  local showingIdxs = {}
  for index = 0, nums - 1 do
    local cdidx = listSubTitle:itemIndexToChildIndex(index)
    if 0 <= cdidx and cdidx < listSubTitle:numChildren() and listSubTitle:getChildAt(cdidx) then
      table.insert(showingIdxs, index)
    end
  end
  return showingIdxs
end

function GameHallCompComListView:RenderItemTitleMode(obj, text)
  if text then
    obj:setAlpha(1)
    obj:getChild("title"):setText(text)
  else
    obj:setAlpha(0)
  end
  if self.defaultItemWidth and 0 < self.defaultItemWidth then
    obj:setWidth(self.defaultItemWidth)
  end
end

function GameHallCompComListView:SetNoDataTipsVisible(value)
  if not tolua.isnull(self.root) then
    value = not value
    self.widgets.groupNoData:setVisible(not value)
  end
end

function GameHallCompComListView:SwitchToLoadingAni(idx)
  ShowLoadLoopFrame(true, "GameHallCompComListView_" .. tostring(self))
end

function GameHallCompComListView:StopLoadingAni(idx)
  HideLoadLoopFrameByTag("GameHallCompComListView_" .. tostring(self))
end

function GameHallCompComListView:SetPullReleaseStatus(pullDownRefresh, pullUpRefresh)
  self.widgets.header:setAlpha(pullDownRefresh and 1 or 0)
  self.widgets.footer:setAlpha(pullUpRefresh and 1 or 0)
end

function GameHallCompComListView:SetSubTitleSelected(index)
  if 0 <= index and index <= self.widgets.listSubTitle:getNumItems() then
    self.widgets.listSubTitle:scrollToView(index)
    self.widgets.listSubTitle:setSelectedIndex(index)
    return true
  end
  return false
end
