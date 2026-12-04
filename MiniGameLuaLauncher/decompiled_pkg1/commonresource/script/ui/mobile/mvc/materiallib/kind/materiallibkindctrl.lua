local MaterialLibKindCtrl = Class("MaterialLibKindCtrl", ClassList.UIBaseCtrl)

function MaterialLibKindCtrl:Create(param)
  return ClassList.MaterialLibKindCtrl.new(param)
end

function MaterialLibKindCtrl:Init(param)
  self.define.pageMaxNum = 12
  self.define.oneReqPageNum = 10
  self.define.maxPage = 100
  self.define.refreshDuration = 5
  self.define.resTagsTitle = {
    GetS(16216),
    GetS(16217),
    GetS(16218)
  }
  self.define.tabNum = 2
  self.define.rankBtnNameList = {
    GetS(16300),
    GetS(16213),
    GetS(16214)
  }
  self.define.loadLabelBtnIsFinish = false
  self.define.tabs = {
    GetS(16203),
    GetS(4058)
  }
end

function MaterialLibKindCtrl:Start()
  local function callbackItemClick(index)
    self:RankItemClickCallBack(index)
  end
  
  local param = {
    callbackItemClick = callbackItemClick,
    DropBtnUI = "MaterialLibKindRankBtn",
    list = self.define.rankBtnNameList
  }
  GetInst("CommDropDownListCtrl"):Register(param)
  local rankIdx, sortIdx1, sortIdx2, sortIdx3 = self.model:GetRankAndSortIdx()
  self.view:SetFilterLab(sortIdx1, sortIdx2, sortIdx3)
  self:ChangeList()
end

function MaterialLibKindCtrl:Refresh()
  local curTabIndex = self.model:GetCurTabIndex()
  standReportEvent("5", "MINI_CREATIONCENTER_RESOURCEMARKET_1", "-", "view", {standby1 = curTabIndex})
end

function MaterialLibKindCtrl:Show()
  local curPage = self.model:GetCurAndMaxPageNum()
  local rankIdx, sortIdx1, sortIdx2, sortIdx3 = self.model:GetRankAndSortIdx()
  self.view:SetFilterLab(sortIdx1, sortIdx2, sortIdx3)
  self:ChangeList(curPage)
end

function MaterialLibKindCtrl:Hide()
  GetInst("ResourceService"):ClearAllThumbnailTask()
end

function MaterialLibKindCtrl:Reset()
end

function MaterialLibKindCtrl:SetRefreshFlag(bRefresh)
  self.bRefreshFlag = bRefresh
end

function MaterialLibKindCtrl:ChangeTab(index)
  index = index or this:GetClientID()
  local curTabIndex = self.model:GetCurTabIndex()
  if index ~= curTabIndex or self.bRefreshFlag then
    self.model:SetCurTabIndex(index)
    self.view:SetSelectTab(index)
    GetInst("UIManager"):GetCtrl("MaterialLib").model:SetChildTabIndex(index)
    local curPage = self.model:GetCurAndMaxPageNum()
    local _, sortIdx1, sortIdx2, sortIdx3 = self.model:GetRankAndSortIdx()
    self.view:SetFilterLab(sortIdx1, sortIdx2, sortIdx3)
    self:ChangeList(curPage)
    self:RefreshRankBtnName()
    standReportEvent("5", "MINI_CREATIONCENTER_RESOURCEMARKET_1", "Tab", "click", {standby1 = index})
  end
end

function MaterialLibKindCtrl:PageLeftBtnClicked()
  local curPage, maxPage = self.model:GetCurAndMaxPageNum()
  if curPage == 1 then
    return
  end
  curPage = curPage - 1
  self:ChangeList(curPage)
  standReportEvent("5", "MINI_CREATIONCENTER_RESOURCEMARKET_1", "LastPage", "click")
end

function MaterialLibKindCtrl:PageRightBtnClicked()
  local curPage, maxPage = self.model:GetCurAndMaxPageNum()
  if maxPage <= curPage and (math.mod(curPage, self.define.oneReqPageNum) ~= 0 or curPage > self.define.maxPage - 5) then
    return
  end
  local bq, rank, money = self.model:GetSelectSortIds(1)
  local pagedata = self.model:GetPageData(curPage, bq, rank, money)
  local nextpagedata = self.model:GetPageData(curPage + 1, bq, rank, money)
  if (not (pagedata and nextpagedata) or #pagedata < self.define.maxPage and #nextpagedata == 0) and curPage > self.define.maxPage - 5 then
    return
  end
  curPage = curPage + 1
  self:ChangeList(curPage)
  standReportEvent("5", "MINI_CREATIONCENTER_RESOURCEMARKET_1", "NextPage", "click")
end

function MaterialLibKindCtrl:AnotherBatchBtnClick()
  if self.lastoptime == nil then
    self.lastoptime = 0
  end
  local nowtime = AccountManager:getSvrTime()
  local duration = nowtime - self.lastoptime
  if duration < self.define.refreshDuration then
    local lefttime = self.define.refreshDuration - duration
    ShowGameTips(GetS(16350, lefttime))
    return
  end
  self.lastoptime = nowtime
  local rankIdx, sortIdx1, sortIdx2, sortIdx3 = self.model:GetRankAndSortIdx()
  local bq, rank, money = self.model:GetSelectSortIds(1)
  self.reqPage = 1
  local reqinfo = {
    type = self.model:GetCurTabIndex(),
    order = rankIdx,
    bq = bq,
    rank = rank,
    money = money,
    page = self.reqPage,
    clearall = true
  }
  GetInst("ResourceService"):ReqSkuListByType(reqinfo, true, function()
    self:ChangePage()
  end)
end

function MaterialLibKindCtrl:RankBtnClicked()
  local rankIdx = self.model:GetRankAndSortIdx()
  GetInst("CommDropDownListCtrl"):Open("MaterialLibKindRankBtn", rankIdx)
end

function MaterialLibKindCtrl:RankItemClickCallBack(index)
  local rankIdx, sortIdx1, sortIdx2, sortIdx3 = self.model:GetRankAndSortIdx()
  self.model:SetRankAndSortIdx(index, sortIdx1, sortIdx2, sortIdx3)
  self:ChangeList()
  standReportEvent("5", "MINI_CREATIONCENTER_RESOURCEMARKET_1", "OrderBy", "click", {standby1 = index})
end

function MaterialLibKindCtrl:SortBtnClicked()
  local rankIdx, sortIdx1, sortIdx2, sortIdx3 = self.model:GetRankAndSortIdx()
  self.view:ShowSelectLabelFrame(true, {
    sortIdx1,
    sortIdx2,
    sortIdx3
  })
  standReportEvent("5", "MINI_CREATIONCENTER_RESOURCEMARKET_1", "Select", "click")
end

function MaterialLibKindCtrl:LabelFrameResetBtnClicked()
  if not self.define.loadLabelBtnIsFinish then
    return
  end
  local rankIdx, sortIdx1, sortIdx2, sortIdx3 = self.model:GetRankAndSortIdx()
  self.model:SetRankAndSortIdx(rankIdx, 1, 1, 1)
  for i = 1, 3 do
    self.view:ClickLabelBtn(i, 1)
  end
  self.view:SetFilterLab(1, 1, 1)
  standReportEvent("5", "MINI_CREATIONCENTER_RESOURCEMARKET_1", "Reset", "click")
end

function MaterialLibKindCtrl:LabelFrameConfirmBtnClicked()
  local rankIdx, sortIdx1, sortIdx2, sortIdx3 = self.model:GetRankAndSortIdx()
  local sortids = self.view:GetSelectSortIndex()
  self.model:SetRankAndSortIdx(rankIdx, sortids[1] or 1, sortids[2] or 1, sortids[3] or 1)
  self.view:ShowSelectLabelFrame(false)
  rankIdx, sortIdx1, sortIdx2, sortIdx3 = self.model:GetRankAndSortIdx()
  self.view:SetFilterLab(sortIdx1, sortIdx2, sortIdx3)
  self:ChangeList()
  local resTags = GetInst("ResourceConfig"):GetKindFilterConf(1)
  if resTags and 0 < #resTags then
    local labelId = sortids[1] or 1
    local name = resTags[1][labelId] and resTags[1][labelId].name or ""
    standReportEvent("5", "MINI_CREATIONCENTER_RESOURCEMARKET_1", "Reset", "click", {standby1 = name})
  end
end

function MaterialLibKindCtrl:JumpToFixedLab(labid)
  local resTags = GetInst("ResourceConfig"):GetKindFilterConf(1)
  if not resTags or #resTags == 0 then
    return
  end
  local bqTags = resTags[1]
  local rankIdx, sortIdx1, sortIdx2, sortIdx3 = self.model:GetRankAndSortIdx()
  for i = 1, #bqTags do
    if labid == bqTags[i].id then
      sortIdx1 = i
      break
    end
  end
  self.model:SetRankAndSortIdx(rankIdx, sortIdx1, sortIdx2, sortIdx3)
  self.view:SetFilterLab(sortIdx1, sortIdx2, sortIdx3)
  self:ChangeList(1)
end

function MaterialLibKindCtrl:LabelFrameCloseBtnClicked()
  self.view:ShowSelectLabelFrame(false)
end

function MaterialLibKindCtrl:MaterialLibLabelBtnClicked()
  self.view:ClickLabelBtn(this:GetClientUserData(0), this:GetClientID())
end

function MaterialLibKindCtrl:ShowPage(curPage)
  local rankIdx, sortIdx1, sortIdx2, sortIdx3 = self.model:GetRankAndSortIdx()
  local bq, rank, money = self.model:GetSelectSortIds(1)
  local reqInfo = {
    type = self.model:GetCurTabIndex(),
    order = rankIdx,
    bq = bq,
    rank = rank,
    money = money,
    page = curPage
  }
  local data = GetInst("ResourceService"):GetResShopKindData(reqInfo.type, rankIdx, rank, money, bq)
  self.model:SetCurAndMaxPageNum(curPage, #data)
  self.view:refreshPageLab(curPage)
  self.view:BuildList(self:GetCellCount())
end

function MaterialLibKindCtrl:ChangeList(page)
  local rankIdx, sortIdx1, sortIdx2, sortIdx3 = self.model:GetRankAndSortIdx()
  local bq, rank, money = self.model:GetSelectSortIds(1)
  self.reqPage = page or 1
  local reqinfo = {
    type = self.model:GetCurTabIndex(),
    order = rankIdx,
    bq = bq,
    rank = rank,
    money = money,
    page = self.reqPage
  }
  local data = GetInst("ResourceService"):GetResShopKindData(reqinfo.type, reqinfo.order, reqinfo.rank, reqinfo.money, reqinfo.bq)
  if #data >= self.reqPage then
    self:ChangePage()
  else
    GetInst("ResourceService"):ReqSkuListByType(reqinfo, true, function()
      self:ChangePage()
    end)
  end
end

function MaterialLibKindCtrl:ChangePage()
  GetInst("ResourceService"):ClearAllThumbnailTask()
  local bq, rank, money = self.model:GetSelectSortIds(1)
  local pagedata = self.model:GetReqPageData(self.reqPage, bq, rank, money)
  if #pagedata == 0 then
    self:ShowPage(self.reqPage)
    return
  end
  local params = {
    page = self.reqPage,
    bq = bq,
    rank = rank,
    money = money,
    tabIndex = self.model:GetCurTabIndex()
  }
  GetInst("ResourceService"):ReqResShopSkuInfo(pagedata, function(ids, data)
    if data then
      self:ManageEmptyIds(data.validids, params)
    end
    self:ShowPage(self.reqPage)
  end, {clearemptyids = true})
end

function MaterialLibKindCtrl:ManageEmptyIds(validids, params)
  if type(validids) ~= "table" then
    return
  end
  local pagedata = self.model:GetPageDataEx(params.tabIndex, params.page, params.bq, params.rank, params.money)
  local nextpagedata = self.model:GetPageDataEx(params.tabIndex, params.page + 1, params.bq, params.rank, params.money)
  if pagedata then
    for i = 1, 12 do
      if i > #validids then
        for j = #pagedata, i, -1 do
          table.remove(pagedata, j)
        end
        break
      else
        pagedata[i] = validids[i]
      end
    end
    if nextpagedata then
      for i = 1, 12 do
        if i + 12 > #validids then
          for j = #nextpagedata, i, -1 do
            table.remove(nextpagedata, j)
          end
          break
        else
          nextpagedata[i] = validids[i + 12]
        end
      end
    end
  end
end

function MaterialLibKindCtrl:GetItemParam(index)
  local bq, rank, money = self.model:GetSelectSortIds(1)
  local pagedata = self.model:GetCurPageData(bq, rank, money)
  return {
    id = pagedata[index]
  }
end

function MaterialLibKindCtrl:GetListItemBySkuId(skuid)
  local bq, rank, money = self.model:GetSelectSortIds(1)
  local pagedata = self.model:GetCurPageData(bq, rank, money)
  for i = 1, #pagedata do
    if skuid == pagedata[i] then
      return self.view:GetListView():cellAtIndex(i - 1)
    end
  end
  return nil
end

function MaterialLibKindCtrl:DeleteItem(itemId)
  local curPage = self.model:GetCurAndMaxPageNum()
  self:ChangeList(curPage)
end

function MaterialLibKindCtrl:RefreshRankBtnName()
  local rankIdx = self.model:GetRankAndSortIdx()
  local str = self.define.rankBtnNameList[rankIdx]
  self.view:SetRankBtnName(str)
end

function MaterialLibKindCtrl:UpdateCellInfo(tableview, idx)
  local cell, uiidx = tableview:dequeueCell(0)
  if not cell then
    cell = UIFrameMgr:CreateFrameByTemplate("Button", "MaterialLibKindListItem" .. uiidx, "MaterialLibItemBtn", "MaterialLibKindList")
  else
    cell:Show()
  end
  local bq, rank, money = self.model:GetSelectSortIds(1)
  local pagedata = self.model:GetCurPageData(bq, rank, money)
  local index = idx + 1
  GetInst("UIManager"):GetCtrl("MaterialLib"):RefreshItem(cell, {
    id = pagedata[index],
    index = index,
    list = self.view:GetListView()
  })
  return cell
end

function MaterialLibKindCtrl:GetCellCount()
  local bq, rank, money = self.model:GetSelectSortIds(1)
  local pagedata = self.model:GetCurPageData(bq, rank, money)
  return math.min(self.define.pageMaxNum, #pagedata)
end

function MaterialLibKindCtrl:GetCellSize(idx)
  local colidx = math.mod(idx, 6)
  local width = self.view:GetListRealSize()
  local offset_x = math.floor((width - 1056) / 2)
  return offset_x + 177 * colidx, 15, 174, 253
end

function MaterialLibKindCtrl:RecycleCell(cell)
  if not cell then
    return
  end
  cell:Hide()
end

function MaterialLibKindList_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("MaterialLibKind"):UpdateCellInfo(tableView, index)
end

function MaterialLibKindList_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("MaterialLibKind"):GetCellCount()
end

function MaterialLibKindList_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("MaterialLibKind"):GetCellSize(index)
end

function MaterialLibKindList_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("MaterialLibKind"):RecycleCell(cell)
end
