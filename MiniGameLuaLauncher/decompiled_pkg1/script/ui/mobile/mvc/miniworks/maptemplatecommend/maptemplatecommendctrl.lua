local MapTemplateCommendCtrl = Class("MapTemplateCommendCtrl", ClassList.UIBaseCtrl)

function MapTemplateCommendCtrl:Create(param)
  return ClassList.MapTemplateCommendCtrl.new(param)
end

function MapTemplateCommendCtrl:Init(param)
  self.define.buyTypeNameTxtId = {
    3820,
    34407,
    34406
  }
  self.define.curSelectMapOwid = 0
  self.define.cellWidth = 246
  self.define.cellHeight = 218
  self.define.downOwidList = {}
  self.define.loadingLock = false
end

function MapTemplateCommendCtrl:Start()
  self.view:InitView(self.define.buyTypeNameTxtId)
  self.view.root:setUpdateTime(1)
end

function MapTemplateCommendCtrl:Refresh()
  local param = self.model:GetIncomingParam()
  if param then
    self.model:SetShowOptions(param)
    self.model:SetIncomingParam(nil)
  end
  local sortText = self:GetSortText(self.model:GetSortType())
  self.view:RefreshOptionsBtns(self.model:GetShowOptions(), self.define.buyTypeNameTxtId, sortText)
  self.view:RefreshShowOrder(self.model:GetShowOrder())
  self:SwitchList()
end

function MapTemplateCommendCtrl:Reset()
end

function MapTemplateCommendCtrl:Show()
end

function MapTemplateCommendCtrl:Hide()
end

function MapTemplateCommendCtrl:UnlockLoadinglock(owid)
  if owid and self.define.curSelectMapOwid == owid then
    self.define.loadingLock = false
  end
end

function MapTemplateCommendCtrl:UseMapTemplate(owid, shareVersion)
  if owid and self.define.curSelectMapOwid == owid then
    HideNoTransparentLoadLoop()
    self.define.loadingLock = false
    local worldid = GetMapOwidByFromOwid(owid, shareVersion)
    GetInst("TempMapInterface"):CheckAndCreateLogic(worldid)
  end
end

function MapTemplateCommendCtrl:DownloadMapTemplate(parentFrame)
  local clientId = parentFrame:GetClientID() + 1
  local map = self.model:GetMapsDataByClientIdx(clientId)
  if not map then
    return
  end
  if HandleGmMapCommands(map) then
    return
  end
  
  local function checkUI(parentFrame, map)
    local num = 0
    local archiveNum = 0
    local uin = AccountManager:getUin()
    if map.author_uin == uin then
      archiveNum = GetCreateArchiveNum()
      num = CreateArchiveMaxNum()
    else
      archiveNum = GetDownArchiveNum()
      num = DownArchiveMaxNum()
    end
    local btnstate = GetMapDownloadBtnState(map)
    if archiveNum >= num and btnstate.buttontype == DOWNBTN_DOWNLOAD then
      if map.author_uin == uin and CanShowNotEnoughArchiveWithOperate(function()
        checkUI(parentFrame)
      end) then
        return
      end
      MessageBox(4, GetS(10))
      return
    end
    local isStartDownload = MapStatusBtnOnClick(parentFrame:GetName(), map, {fromUiLabel = 7, enter = 1}, nil)
    if not isStartDownload then
      HideNoTransparentLoadLoop()
      self.define.loadingLock = false
    end
  end
  
  if map.owid then
    self.define.downOwidList[map.owid] = self.model:convertClientIdx2DataIdx(clientId)
  end
  checkUI(parentFrame, map)
end

function MapTemplateCommendCtrl:MapTemplateItemDownloadBtnClicked()
  local parentFrame = this:GetParentFrame()
  self:DownloadMapTemplate(parentFrame)
end

function MapTemplateCommendCtrl:MapTemplateItemBuyClicked()
end

function MapTemplateCommendCtrl:MapTemplateItemFreeUseBtnClicked()
  local parentFrame = this:GetParentFrame()
  local clientId = parentFrame:GetClientID() + 1
  local map = self.model:GetMapsDataByClientIdx(clientId)
  if not map or not map.owid then
    return
  end
  ShowNoTransparentLoadLoop()
  self.define.loadingLock = true
  self.define.curSelectMapOwid = map.owid
  local state = GetMapDownloadBtnState(map)
  local status = state.isWaiting and 5 or state.buttontype
  if status == DOWNBTN_ENTERWORLD then
    self:UseMapTemplate(map.owid, map.share_version)
  elseif status == DOWNBTN_PAUSE_DOWNLOAD or status == 5 then
  else
    self:DownloadMapTemplate(parentFrame)
  end
  threadpool:work(function()
    threadpool:wait(5)
    if self.define.loadingLock then
      HideNoTransparentLoadLoop()
      self.define.loadingLock = false
    end
  end)
end

function MapTemplateCommendCtrl:MapTemplateItemClicked()
  local clientId = this:GetClientID() + 1
  local map = self.model:GetMapsDataByClientIdx(clientId)
  ShowMiniWorksMapDetail(map)
end

function MapTemplateCommendCtrl:FilterClassBtnClicked()
  local curOpt = self.model:GetShowOptions()
  self.view:ShowFilterClassDropFrame(curOpt.filterLabel, curOpt.filterSort, mapservice.chosenOrderNames, 3)
end

function MapTemplateCommendCtrl:SortTypeBtnClicked()
  local curOpt = self.model:GetShowOptions()
  self.view:ShowFilterClassDropFrame(curOpt.filterLabel, curOpt.filterSort, mapservice.chosenOrderNames, 2)
end

function MapTemplateCommendCtrl:GetSortText(filterSort)
  local sortText
  if mapservice and mapservice.chosenOrderNames then
    sortText = mapservice.chosenOrderNames[filterSort]
  end
  return sortText or ""
end

function MapTemplateCommendCtrl:RefreshFilterAndSort(filter, order)
  local sortText = self:GetSortText(order)
  self.view:UpdateFilterAndSortBtn(filter, sortText)
  if self:UpdateOptFilter(filter, order, nil) then
    self:SwitchList()
  end
end

function MapTemplateCommendCtrl:SwitchList()
  local listData = self.model:GetListData()
  if self.model:isNeedReqListData(listData) then
    local opt = self.model:GetShowOptions()
    self:RequestMapTemplateList(opt, listData.offset, true)
  else
    self:RefreshListView(true)
  end
end

function MapTemplateCommendCtrl:UpdateOptFilter(filter, order, buyType)
  local isChangeOpt = false
  local curOpt = self.model:GetShowOptions()
  if order and curOpt.filterSort ~= order then
    self.model:SetSortType(order)
    isChangeOpt = true
  end
  if buyType and curOpt.filterBuy ~= buyType then
    self.model:SetBuyType(buyType)
    isChangeOpt = true
  end
  if filter and curOpt.filterLabel ~= filter then
    self.model:SetFilterType(filter)
    isChangeOpt = true
  end
  return isChangeOpt
end

function MapTemplateCommendCtrl:BuyTypeBtnClicked()
  self.view:ShowBuyTypeDropFrame(true, self.model:GetBuyType(), self.define.buyTypeNameTxtId)
end

function MapTemplateCommendCtrl:BuyTypeFilterDropItemBtnClicked()
  local clientId = this:GetClientID()
  local isChange = self:UpdateOptFilter(nil, nil, clientId - 1)
  self.view:UpdateBuyTypeFrameDropItemBtns(self.model:GetBuyType(), self.define.buyTypeNameTxtId)
  self.view:ShowBuyTypeDropFrame(false)
  if isChange then
    self:SwitchList()
  end
end

function MapTemplateCommendCtrl:BuyTypeFilterDropCloseBtnClicked()
  self.view:ShowBuyTypeDropFrame(false)
end

function MapTemplateCommendCtrl:RequestMapTemplateList(curOpt, offset, isFirstReq)
  local function callback(data, reqinfo)
    if data == nil or reqinfo == nil or reqinfo.label == nil or reqinfo.buyType == nil or reqinfo.order == nil or reqinfo.offset == nil then
      return
    end
    local opt = {
      filterLabel = reqinfo.label,
      filterBuy = reqinfo.buyType,
      filterSort = reqinfo.order
    }
    self.model:SetListData(data, opt, reqinfo.offset, true)
    if self.model:isEqualCurrOpt(opt) and (isFirstReq or 0 < #data) then
      if not isFirstReq then
        ShowGameTips(GetS(25213, #data), 3)
      end
      self:RefreshListView(isFirstReq)
    else
    end
  end
  
  self.model:startReqDataLoading(curOpt)
  GetInst("MiniWorksService"):ReqMapTemplateData(curOpt.filterLabel, curOpt.filterSort, curOpt.filterBuy, callback, offset)
end

function MapTemplateCommendCtrl:RefreshListView(isResetPos)
  local allData = self.model:GetListDataMaps()
  local onlyRefreshRect = not isResetPos
  self.view:UpdateListView(#allData, onlyRefreshRect)
end

function MapTemplateCommendCtrl:AscDesBtnClicked()
  local curOrder = self.model:GetShowOrder()
  self.model:SetShowOrder(curOrder == 1 and 0 or 1)
  self.view:RefreshShowOrder(self.model:GetShowOrder())
  self:RefreshListView(true)
end

function MapTemplateCommendCtrl:OnScrollPosition()
end

function MapTemplateCommendCtrl:Update()
  self.model:updateAllReqDataLoading()
end

function MapTemplateCommendCtrl:GetCurDownloadItemFrame(fromowid, owid, from_tdr)
  if not fromowid then
    return nil, nil
  end
  local index = self.define.downOwidList[fromowid]
  if index then
    local data = self.model:GetMapsDataByIndex(index)
    local clientId = self.model:convertDataIdx2ClientIdx(index)
    local downFrame = self.view:GetListViewItemCell(clientId - 1)
    if data and (data.owid == owid or data.owid == fromowid) and data.from_tdr == from_tdr and downFrame then
      return downFrame:GetName(), data
    else
      return nil, nil
    end
  else
    return nil, nil
  end
end

function MapTemplateCommendCtrl:UpdateCellInfo(tableview, idx)
  local cell, uiIndex = tableview:dequeueCell(0)
  cell = cell or UIFrameMgr:CreateFrameByTemplate("Button", "MapTemplateCommendListItem" .. uiIndex, "MapTemplateCommendItem", "MapTemplateCommendList")
  cell:Show()
  local list = self.model:GetListData()
  local data = self.model:GetMapsDataByClientIdx(idx + 1)
  if data then
    self.view:UpdateItem(cell, data)
  end
  if self.model:isNeedReqListData(list, idx + 5) then
    self:RequestMapTemplateList(list.opt, list.offset, false)
  end
  return cell
end

function MapTemplateCommendCtrl:GetCellCount(tableview)
  return #self.model:GetListDataMaps()
end

function MapTemplateCommendCtrl:GetCellSize(tableview, idx)
  local w, h = self.define.cellWidth, self.define.cellHeight
  local offset_x, offset_y, interval_x = 0, 7, 4
  local viewWdith, _ = self.view:GetListViewSize()
  local col = idx % 5
  offset_x = math.floor((viewWdith - (w * 5 + 4 * interval_x)) / 2) + col * (w + interval_x)
  return offset_x, offset_y, w, h
end

function MapTemplateCommendCtrl:RecycleCell(tableview, cell)
  if not cell then
    return
  end
  cell:Hide()
end

function MapTemplateCommendList_tableCellAtIndex(tableview, idx)
  return GetInst("UIManager"):GetCtrl("MapTemplateCommend"):UpdateCellInfo(tableview, idx)
end

function MapTemplateCommendList_numberOfCellsInTableView(tableview)
  return GetInst("UIManager"):GetCtrl("MapTemplateCommend"):GetCellCount(tableview)
end

function MapTemplateCommendList_tableCellSizeForIndex(tableview, idx)
  return GetInst("UIManager"):GetCtrl("MapTemplateCommend"):GetCellSize(tableview, idx)
end

function MapTemplateCommendList_tableCellWillRecycle(tableview, cell)
  return GetInst("UIManager"):GetCtrl("MapTemplateCommend"):RecycleCell(tableview, cell)
end
