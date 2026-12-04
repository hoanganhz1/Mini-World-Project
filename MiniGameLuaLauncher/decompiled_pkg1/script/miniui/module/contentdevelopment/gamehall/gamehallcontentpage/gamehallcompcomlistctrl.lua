local GameHallCompComListCtrl = ClassEx("GameHallCompComListCtrl", ClassList.UIBaseCtrl)

function GameHallCompComListCtrl:Create(param)
  return ClassList.GameHallCompComListCtrl.new(param)
end

function GameHallCompComListCtrl:Init(param)
  self.super:Init(param)
  self.def_loadType = {reload = 0, append = 1}
  self.pauseReqData = false
  self.registedListener = false
  self.sanboxEvtListener = {}
  self.def_pulldown_reqMinTime = 1
  self.isPause = false
  if not self.guideTarget then
    self.guideTarget = {}
  end
end

function GameHallCompComListCtrl:Start()
  self.super:Start()
  self.cacheData = {}
  self.contentCfg = self.model:GetIncomingParam().contentCfg
  self.RptSceneID = self.model:GetIncomingParam().RptSceneID
  self.MergeRptMgr = ClassList.GameHallMergeReport.new({
    RptSceneID = self.RptSceneID
  })
  self.view:InitView(self.contentCfg)
end

function GameHallCompComListCtrl:Refresh(showingData)
  local guide_condition = GetInst("GuideCondition")
  local guide_config = GetInst("GuideConfig")
  if guide_condition and guide_config and not guide_config:IsUseOldConfig() then
    guide_condition:SetViewPageTimes(GuidePage.Multiplay)
  end
  self.super:Refresh()
  local contentCfg = self.contentCfg
  self.view:Refresh(contentCfg)
  local showingThirdIdxs = self.view:GetSubTitleShowingIdxs(pageidx)
  for index, value in ipairs(showingThirdIdxs) do
    local thirdCfg = self:_getContentCfgSubTitle(contentCfg, index + 1)
    if thirdCfg then
      self:StandbyReport(contentCfg.RptCardID, thirdCfg.RptCompID, "view")
    end
  end
  self:StandbyReport(contentCfg.RptCardID, "-", "view")
  self:RefreshNoDataShowType()
  self:RefreshPullReleaseSupport()
  if "table" == type(showingData) and showingData.cfgToken then
    for index, subCfg in ipairs(self.contentCfg.subTitles or {}) do
      if subCfg.cfg_token == showingData.cfgToken then
        if self.view:SetSubTitleSelected(index - 1) and not self.contentCfg.doNotCacheLastShow then
          self.cacheData = showingData or {}
          self.view:RefreshListCardsView(self.cacheData, self.cacheData.scrollY, self:fillRowSupport())
        end
        break
      end
    end
  end
  if 0 == self.view:GetPageInListItemNum() then
    self.view:SetSubTitleSelected(self.view:GetSubTitleSelectedIdx())
    self:ReqReloadData(self.view:GetSubTitleSelectedIdx())
  end
  self:RegistEvtListener()
  self:RptBannerView(self.view:GetCurBannerIdx() + 1)
end

function GameHallCompComListCtrl:Reset()
  self:UnRegistEvtListener()
  self:CleanDataCache()
  self.super:Reset()
end

function GameHallCompComListCtrl:onPause()
  self.view:onPause()
end

function GameHallCompComListCtrl:RegistEvtListener()
  if not self.registedListener then
    local contentCfg = self.contentCfg
    for subluaIdx, subTitle in ipairs(self.contentCfg.subTitles or {}) do
      for index, evtCfg in ipairs(subTitle.evtListenCfg or {}) do
        if "table" == type(evtCfg) and evtCfg.evt and evtCfg.funcType and "ReloadData" == evtCfg.funcType then
          local subIdx = subluaIdx - 1
          
          local function cb()
            self:ReloadEventListener(subIdx)
          end
          
          SandboxLua.eventDispatcher:CreateEvent(nil, evtCfg.evt)
          local callBack = SandboxLua.eventDispatcher:SubscribeEvent(nil, evtCfg.evt, cb)
          if callBack then
            table.insert(self.sanboxEvtListener, {
              evt = evtCfg.evt,
              callBack = callBack
            })
          end
        end
      end
    end
  end
  self.registedListener = true
end

function GameHallCompComListCtrl:UnRegistEvtListener()
  for index, value in ipairs(self.sanboxEvtListener) do
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, value.evt, value.callBack)
  end
  self.registedListener = false
end

function GameHallCompComListCtrl:ReloadEventListener(subidx)
  if subidx and subidx == self.view:GetSubTitleSelectedIdx() then
    self.view:SetNoDataTipsVisible(false)
    self:ReqReloadData(self.view:GetSubTitleSelectedIdx())
  end
end

function GameHallCompComListCtrl:RefreshPullReleaseSupport(subidx)
  self.view:SetPullReleaseStatus(self:IsPullDownSupport(subidx), self:IsPullUpSupport(subidx))
end

function GameHallCompComListCtrl:RefreshNoDataShowType(subidx)
  subidx = subidx or self.view:GetSubTitleSelectedIdx()
  local subTitleCfg = self:_getContentCfgSubTitle(self.contentCfg, subidx + 1)
  self.controllers.noDataTipType:setSelectedIndex(1 == subTitleCfg.noDataTipType and 1 or 0)
  self.controllers.retryBtnSupport:setSelectedIndex(false == subTitleCfg.noDataRetrySupport and 1 or 0)
  self.view.widgets.labelNoData:setText(subTitleCfg.noDataTipTxt or GetS(28900))
end

function GameHallCompComListCtrl:IsPullDownSupport(subidx)
  subidx = subidx or self.view:GetSubTitleSelectedIdx()
  local subTitleCfg = self:_getContentCfgSubTitle(self.contentCfg, subidx + 1)
  local ret = self.contentCfg.pullDownRefresh
  if ret and subTitleCfg.pullDownRefresh ~= nil and ret then
    ret = subTitleCfg.pullDownRefresh
  end
  return ret
end

function GameHallCompComListCtrl:IsPullUpSupport(subidx)
  subidx = subidx or self.view:GetSubTitleSelectedIdx()
  local subTitleCfg = self:_getContentCfgSubTitle(self.contentCfg, subidx + 1)
  local ret = self.contentCfg.pullUpRefresh
  if ret and subTitleCfg.pullUpRefresh ~= nil and ret then
    ret = subTitleCfg.pullUpRefresh
  end
  return ret
end

function GameHallCompComListCtrl:isScrollRefreshSupport(subidx)
  subidx = subidx or self.view:GetSubTitleSelectedIdx()
  local subTitleCfg = self:_getContentCfgSubTitle(self.contentCfg, subidx + 1)
  local ret = not self.contentCfg.closeScrollBottomRefresh
  if ret and subTitleCfg.closeScrollBottomRefresh ~= nil and ret then
    ret = not subTitleCfg.closeScrollBottomRefresh
  end
  return ret
end

function GameHallCompComListCtrl:isOnlyOnePage(subidx)
  subidx = subidx or self.view:GetSubTitleSelectedIdx()
  local subTitleCfg = self:_getContentCfgSubTitle(self.contentCfg, subidx + 1)
  local ret = self.contentCfg.onlyOnePage
  return ret
end

function GameHallCompComListCtrl:fillRowSupport(subidx)
  subidx = subidx or self.view:GetSubTitleSelectedIdx()
  local subTitleCfg = self:_getContentCfgSubTitle(self.contentCfg, subidx + 1)
  local ret = self.contentCfg.fillRow
  if ret and subTitleCfg.fillRow ~= nil and ret then
    ret = subTitleCfg.fillRow
  end
  return ret
end

function GameHallCompComListCtrl:FGUIHandleEvent(eventName)
end

function GameHallCompComListCtrl:ReportBaseViewEvent()
end

function GameHallCompComListCtrl:CleanDataCache()
  self.cacheData = {}
  self.view:RefreshListCardsView(self.cacheData, nil, nil, true)
end

function GameHallCompComListCtrl:List_subTitleItemRenderer(comp, idx, obj)
  local subTitleCfg = self:_getContentCfgSubTitle(self.contentCfg, idx + 1)
  self.view:RenderList_subTitleItem(obj, subTitleCfg)
  local customData = obj:getCustomData()
  if "table" ~= type(customData) then
    customData = {}
  end
  customData.idx = idx
  obj:setCustomData(customData)
end

function GameHallCompComListCtrl:List_subTitleClickItem(comp, context, obj)
  local customData = obj:getCustomData()
  if "table" == type(customData) and customData.idx then
    local subTitleCfg = self:_getContentCfgSubTitle(self.contentCfg, customData.idx + 1)
    if subTitleCfg then
      self:StandbyReport(self.contentCfg.RptCardID, subTitleCfg.RptCompID, "click")
      self:StandbyReport(subTitleCfg.RptCardID, "-", "view")
    end
    self:RefreshNoDataShowType()
    self:RefreshPullReleaseSupport(customData.idx)
    self:ReqReloadData(customData.idx)
  end
end

function GameHallCompComListCtrl:List_bannerItemRenderer(comp, idx, obj)
  local bannerCfg = self.contentCfg:GetBanners()[idx + 1]
  if bannerCfg then
    self.view:RenderList_bannerItem(obj, bannerCfg)
    local customData = obj:getCustomData()
    if "table" ~= type(customData) then
      customData = {}
    end
    customData.idx = idx
    obj:setCustomData(customData)
  end
end

function GameHallCompComListCtrl:List_bannerClickItem(comp, context, obj)
  local customData = obj:getCustomData()
  if "table" == type(customData) and customData.idx then
    local bannerCfg = self.contentCfg:GetBanners()[customData.idx + 1]
    if bannerCfg then
      self:StandbyReport(self.contentCfg.RptCardID, "Banner", "click", {
        slot = customData.idx + 1,
        cid = bannerCfg.id
      })
      GetInst("GameHallToolInterface"):CommonBannerClickCall(bannerCfg)
    end
  end
end

function GameHallCompComListCtrl:List_bannerScrolling()
  local changed, obj = self.view:List_bannerScrolling()
  if changed and obj then
    local customData = obj:getCustomData()
    if "table" == type(customData) and customData.idx then
      self:RptBannerView(customData.idx + 1)
    end
  end
end

function GameHallCompComListCtrl:RptBannerView(luaidx)
  local bannerCfg = self.contentCfg:GetBanners()[luaidx]
  if bannerCfg then
    self:StandbyReport(self.contentCfg.RptCardID, "Banner", "view", {
      slot = luaidx,
      cid = bannerCfg.id
    })
  end
end

function GameHallCompComListCtrl:GetStayReportInterval()
  if ns_version and ns_version.map_card_stay_report_interval and type(ns_version.map_card_stay_report_interval) == "number" then
    return ns_version.map_card_stay_report_interval
  end
  return 2
end

function GameHallCompComListCtrl:List_cardsItemRenderer(comp, idx, obj)
  obj = tolua.cast(obj, "miniui.GComponent")
  local luaidx = idx + 1
  local contentCfg = self.contentCfg
  local datas = self.cacheData
  if obj.schedHandler then
    GetInst("MiniUIScheduler"):unreg(obj.schedHandler)
    obj.schedHandler = nil
  end
  if datas[luaidx] then
    if luaidx == 1 then
      self.guideTarget.Room = obj
      local ui = GetInst("MiniUIManager"):GetCtrl("GameHallMain")
      DebugGuideLog("\230\184\178\230\159\147\229\174\140\230\136\144 \230\137\167\232\161\140\229\188\149\229\175\188 \232\129\148\230\156\186\229\164\167\229\142\133-\229\156\176\229\155\190\229\141\161 currentPage=", ui.view.currentPage)
      GetInst("MiniUIGuideMgr"):ContinueCurGuide()
    end
    obj:setVisible(true)
    if datas[luaidx].TitleItemMode then
      self.view:RenderItemTitleMode(obj, datas[luaidx].Title)
    else
      obj:setAlpha(1)
      local cardUseState = contentCfg.cardUseState
      local cardStyle = contentCfg.cardStyle
      datas[luaidx].token.rptInfo = datas[luaidx].rptInfo
      local tk, viewOids = contentCfg.cardAdapter:Render(datas[luaidx], obj, cardUseState, cardStyle)
      if datas[luaidx].rptInfo then
        local rptInfo = datas[luaidx].rptInfo
        viewOids = viewOids or {}
        local interval = 0.2
        if self.view.widgets.listCards.schedulerFlag == true and 1 <= luaidx and luaidx <= 6 then
          interval = 0.2
        else
          interval = self:GetStayReportInterval()
        end
        local schedHandler = GetInst("MiniUIScheduler"):regPrivate(obj, function()
          for index, oID in ipairs(viewOids) do
            self.MergeRptMgr:AddRptData(tk, rptInfo.RptCardID, oID, "view", rptInfo)
          end
        end, interval, 0, 0, false)
        obj.schedHandler = schedHandler
      end
    end
  else
    obj:setVisible(false)
  end
end

function GameHallCompComListCtrl:List_cardsItemResource(idx)
  local luaidx = idx + 1
  local contentCfg = self.contentCfg
  local datas = self.cacheData
  local listColCnt = self.view:GetListCardsColNum()
  if datas[luaidx] and datas[luaidx].TitleItemMode then
    if datas[luaidx].Title or datas[idx - idx % listColCnt + 1].Title then
      return "ui://GameHall/CompContentTitleItem"
    else
      return contentCfg.defaultItemUrl
    end
  else
    return contentCfg.defaultItemUrl
  end
end

function GameHallCompComListCtrl:Btn_toTopClick(obj, context)
  self.view:ScrollToTop()
end

function GameHallCompComListCtrl:Btn_reloadClick(obj, context)
  self.view:SetNoDataTipsVisible(false)
  self:ReqReloadData(self.view:GetSubTitleSelectedIdx())
end

function GameHallCompComListCtrl:ListCards_HeadSizeChange(header)
  if not self:IsPullDownSupport() then
    return
  end
  local ctrler = header:getController("c1")
  if ctrler:getSelectedIndex() == 2 or ctrler:getSelectedIndex() == 3 then
    return
  end
  if header:getHeight() > header:getSourceSize().height then
    ctrler:setSelectedIndex(1)
  else
    ctrler:setSelectedIndex(0)
  end
end

function GameHallCompComListCtrl:ListCards_FooterSizeChange(footer)
  if not self:IsPullUpSupport() then
    return
  end
  local curSelectedIndex = self.view:GetListCardsFooterSelectIndex()
  if curSelectedIndex == 2 then
    return
  end
  if footer:getHeight() > footer:getSourceSize().height then
    self.view:SetListCardsFooterSelectIndex(1)
  else
    self.view:SetListCardsFooterSelectIndex(0)
  end
end

function GameHallCompComListCtrl:ListCards_PullDownRelease()
  if not self:IsPullDownSupport() then
    return
  end
  local obj = self.view.widgets.header
  if self.view:GetListCardsHeaderSelectIndex() == 1 then
    local genkey = gFunc_getmd5("PullRelease" .. tostring(gen_gid()))
    
    local function callBack(ret)
      if tolua.isnull(obj) then
        return
      end
      if obj:getCustomData() == genkey and obj:getCustomData() == genkey then
        self.view:SetListCardsHeaderSelectIndex(0)
        self.view:RefreshListCardsHeadLock()
      end
    end
    
    if self:__IN_ReqReloadData(self.view:GetSubTitleSelectedIdx(), self.def_loadType.reload, callBack, self.def_pulldown_reqMinTime) then
      obj:setCustomData(genkey)
      self.view:SetListCardsHeaderSelectIndex(2)
      self.view:RefreshListCardsHeadLock()
    end
  end
end

function GameHallCompComListCtrl:ListCards_PullUpRelease()
  if not self:IsPullUpSupport() then
    return
  end
  local obj = self.view.widgets.footer
  if self.view:GetListCardsFooterSelectIndex() == 1 then
    local genkey = gFunc_getmd5("PullRelease" .. tostring(gen_gid()))
    
    local function callBack(ret)
      if tolua.isnull(obj) then
        return
      end
      if obj:getCustomData() == genkey and obj:getCustomData() == genkey then
        self.view:SetListCardsFooterSelectIndex(0)
        self.view:RefreshListCardsFooterLock(true)
      end
    end
    
    if self:__IN_ReqReloadData(self.view:GetSubTitleSelectedIdx(), self.def_loadType.append, callBack) then
      obj:setCustomData(genkey)
      self.view:SetListCardsFooterSelectIndex(2)
      self.view:RefreshListCardsFooterLock()
    end
  end
end

function GameHallCompComListCtrl:ListCards_Scroll(obj)
  self.view:RefreshToTopBtnShow()
  if self:IsPullUpSupport() and self:isScrollRefreshSupport() then
    self.__preScrollPosY = self.__preScrollPosY or 0
    local scroll = obj:getScrollPane()
    if self.view:GetListCardsFooterSelectIndex() == 0 and 0 >= self.view:GetListCardsFooterHeight() then
      local viewHeight = scroll:getViewSize().height
      local contentHeight = scroll:getContentSize().height
      local overlapHeight = contentHeight - viewHeight
      local checkSpace = viewHeight * 0.5
      if self.__preScrollPosY < scroll:getPosY() and 0 < overlapHeight then
        local space = overlapHeight - scroll:getPosY()
        local preSpace = overlapHeight - self.__preScrollPosY
        if checkSpace > space and checkSpace <= preSpace then
          self.view:SetListCardsFooterSelectIndex(1)
          self:ListCards_PullUpRelease()
        end
      end
    end
    self.__preScrollPosY = scroll:getPosY()
  end
end

function GameHallCompComListCtrl:ListCards_TouchMove(obj, context)
  local inputEvent = context:getInput()
  local touch = inputEvent:getTouch()
  local delta = touch:getDelta()
  self.view:RefreshSubTitlesPos(delta)
end

function GameHallCompComListCtrl:Root_SizeChange(obj, context)
  self.view:Root_SizeChange(self.contentCfg)
end

function GameHallCompComListCtrl:ReqReloadData(subidx)
  if self.pauseReqData then
    return
  end
  CancelAllDownloadingThumbnails()
  
  local function callBack()
    self.view:StopLoadingAni()
  end
  
  if self:__IN_ReqReloadData(subidx, self.def_loadType.reload, callBack) then
    self.view:SwitchToLoadingAni()
  end
end

function GameHallCompComListCtrl:__IN_ReqReloadData(subidx, loadType, callBack, minReqTime)
  print("__IN_ReqReloadData")
  local contentCfg = self.contentCfg
  if not contentCfg then
    return
  end
  if self:isOnlyOnePage(subidx) and loadType == self.def_loadType.append then
    loadType = self.def_loadType.reload
    minReqTime = self.def_pulldown_reqMinTime
  end
  callBack = callBack or function()
  end
  threadpool:work(function()
    local ret = self:SyncLoadPageData(loadType, subidx, minReqTime)
    if self:CheckNodeIsNull() then
      return
    end
    callBack(ret)
  end)
  return true
end

function GameHallCompComListCtrl:_getContentCfgSubTitle(contentCfg, subidx)
  if contentCfg and contentCfg.subTitles then
    return contentCfg.subTitles[subidx] or contentCfg.subTitles[1]
  end
end

function GameHallCompComListCtrl:SyncLoadPageData(loadType, subidx, minReqTime)
  print("SyncLoadPageData")
  if self:CheckNodeIsNull() then
    return nil
  end
  local subluaidx = subidx + 1
  local contentCfg = self.contentCfg
  if not contentCfg then
    return
  end
  local subCfg = self:_getContentCfgSubTitle(contentCfg, subluaidx)
  local curPage = self.cacheData.page or 0
  local curDataCount = self.cacheData.curDataCount or 0
  local curContentCnt = self.cacheData.curContentCnt or 0
  local customData = self.cacheData.customData
  local spreadCache = self.cacheData.spreadCache or {}
  curPage = loadType == self.def_loadType.reload and 0 or curPage
  curDataCount = loadType == self.def_loadType.reload and 0 or curDataCount
  curContentCnt = loadType == self.def_loadType.reload and 0 or curContentCnt
  spreadCache = loadType == self.def_loadType.reload and {} or spreadCache
  if loadType == self.def_loadType.reload then
    customData = nil
  end
  local costTime = 0
  local schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
    costTime = costTime + 0.1
  end, 0.1, nil, 0, false)
  local data, customData, addpage = contentCfg:SyncRequest(curPage, subCfg, curDataCount, customData)
  GetInst("MiniUIScheduler"):unreg(schedulerKey)
  if "number" == type(minReqTime) and minReqTime > costTime then
    threadpool:wait(minReqTime - costTime)
  end
  if addpage == nil then
    addpage = 0 < #data
  end
  data = data or {}
  if self:CheckNodeIsNull() then
    return nil
  end
  if subidx ~= self.view:GetSubTitleSelectedIdx() then
    return nil
  end
  if loadType == self.def_loadType.reload then
    self.cacheData = {}
  end
  local listColCnt = self.view:GetListCardsColNum()
  self.cacheData = self.cacheData
  for index, value in ipairs(data) do
    if value.TitleItemMode then
      while #self.cacheData % listColCnt ~= 0 do
        table.insert(self.cacheData, {TitleItemMode = true})
      end
      table.insert(self.cacheData, value)
      while #self.cacheData % listColCnt ~= 0 do
        table.insert(self.cacheData, {TitleItemMode = true})
      end
    else
      while true do
        local spread, inserted, newSpIdx = contentCfg:GetSpread(curContentCnt + 1, spreadCache.inserted, spreadCache.preSpreadIdx, subCfg)
        if spread then
          table.insert(self.cacheData, spread)
          spreadCache.inserted = inserted
          spreadCache.preSpreadIdx = newSpIdx
          curContentCnt = curContentCnt + 1
          if spread.rptInfo then
            spread.rptInfo.slot = #self.cacheData
            spread.rptInfo.RptSceneID = self.RptSceneID
          end
        else
          break
        end
      end
      table.insert(self.cacheData, value)
      if value.rptInfo then
        value.rptInfo.slot = #self.cacheData
        value.rptInfo.RptSceneID = self.RptSceneID
      end
      curDataCount = curDataCount + 1
      curContentCnt = curContentCnt + 1
    end
  end
  self.cacheData.curDataCount = curDataCount
  self.cacheData.curContentCnt = curContentCnt
  self.cacheData.spreadCache = spreadCache
  self.cacheData.page = self.cacheData.page or 0
  if addpage then
    self.cacheData.page = self.cacheData.page + 1
  end
  self.cacheData.customData = customData
  self.cacheData.cfgToken = subCfg.cfg_token
  local scrollToY
  if loadType == self.def_loadType.reload then
    scrollToY = 0
  end
  self.view:RefreshListCardsView(self.cacheData, scrollToY, self:fillRowSupport())
  return addpage
end

function GameHallCompComListCtrl:CheckNodeIsNull()
  return tolua.isnull(self.view.root)
end

function GameHallCompComListCtrl:StandbyReport(cID, oID, event, eventTb)
  if self.RptSceneID and cID and oID then
    GetInst("GameHallToolInterface"):StandbyReport(self.RptSceneID, cID, oID, event, eventTb)
  end
end

function GameHallCompComListCtrl:GetShowingDatas()
  local lastShowData = self.cacheData
  if self.contentCfg and self.contentCfg.doNotCacheLastShow then
    lastShowData = {
      cfgToken = self.cacheData.cfgToken
    }
  end
  lastShowData.scrollY = self.view:GetPageItemCurScrollY()
  return lastShowData
end

function GameHallCompComListCtrl:GetCfgToken()
  return self.contentCfg.cfg_token
end

function GameHallCompComListCtrl:getGuideTargetNode(guideId)
  if guideId == EGuideId.Multi_Dialog_V2 then
  elseif guideId == EGuideId.Multi_Focus_MapCard_V2 then
    return self.guideTarget.Room
  elseif guideId == EGuideId.Multi_Focus_SmallGame_V2 then
    return self.guideTarget.Room
  end
  return nil
end
