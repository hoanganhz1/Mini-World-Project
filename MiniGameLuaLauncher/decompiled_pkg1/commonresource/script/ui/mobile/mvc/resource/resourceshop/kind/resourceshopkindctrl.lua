local ResourceShopKindCtrl = Class("ResourceShopKindCtrl", ClassList.UIBaseCtrl)

function ResourceShopKindCtrl:Create(param)
  return ClassList.ResourceShopKindCtrl.new(param)
end

function ResourceShopKindCtrl:Init(param)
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
end

function ResourceShopKindCtrl:Start()
  local function callbackItemClick(index)
    self:RankItemClickCallBack(index)
  end
  
  local param = {
    callbackItemClick = callbackItemClick,
    DropBtnUI = "ResourceShopKindRankBtn",
    list = self.define.rankBtnNameList
  }
  GetInst("CommDropDownListCtrl"):Register(param)
  local rankIdx, sortIdx1, sortIdx2, sortIdx3 = self.model:GetRankAndSortIdx()
  self.view:SetFilterLab(sortIdx1, sortIdx2, sortIdx3)
end

function ResourceShopKindCtrl:Refresh()
end

function ResourceShopKindCtrl:Show()
  local curTabIndex = self.model:GetCurTabIndex()
  if curTabIndex == 3 then
    if getglobal("ResourceShopMaterial") then
      getglobal("ResourceShopKind"):Hide()
      getglobal("ResourceShopMaterial"):Show()
    end
    return
  end
  local curPage = self.model:GetCurAndMaxPageNum()
  local rankIdx, sortIdx1, sortIdx2, sortIdx3 = self.model:GetRankAndSortIdx()
  self.view:SetFilterLab(sortIdx1, sortIdx2, sortIdx3)
  self:ChangeList(curPage)
end

function ResourceShopKindCtrl:Hide()
  if getglobal("ResourceShopMaterial") then
    getglobal("ResourceShopMaterial"):Hide()
  end
  getglobal("ResourceShopCloseBtn"):Show()
  GetInst("ResourceService"):ClearAllThumbnailTask()
end

function ResourceShopKindCtrl:Reset()
end

function ResourceShopKindCtrl:SetRefreshFlag(bRefresh)
  self.bRefreshFlag = bRefresh
end

function ResourceShopKindCtrl:ChangeTab(index)
  local curTabIndex = self.model:GetCurTabIndex()
  if index ~= curTabIndex or self.bRefreshFlag then
    self.model:SetCurTabIndex(index)
    if index == 3 then
      if getglobal("ResourceShopMaterial") then
        getglobal("ResourceShopKind"):Hide()
        getglobal("ResourceShopMaterial"):Show()
      end
    else
      if getglobal("ResourceShopMaterial") then
        getglobal("ResourceShopMaterial"):Hide()
      end
      getglobal("ResourceShopKind"):Show()
      getglobal("ResourceShopCloseBtn"):Show()
      local curPage = self.model:GetCurAndMaxPageNum()
      local _, sortIdx1, sortIdx2, sortIdx3 = self.model:GetRankAndSortIdx()
      self.view:SetFilterLab(sortIdx1, sortIdx2, sortIdx3)
      self:ChangeList(curPage)
      self:RefreshRankBtnName()
    end
  end
end

function ResourceShopKindCtrl:PageLeftBtnClicked()
  local curPage, maxPage = self.model:GetCurAndMaxPageNum()
  if curPage == 1 then
    return
  end
  curPage = curPage - 1
  self:ChangeList(curPage)
end

function ResourceShopKindCtrl:PageRightBtnClicked()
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
end

function ResourceShopKindCtrl:AnotherBatchBtnClick()
  if self.lastoptime == nil then
    self.lastoptime = 0
  end
  local nowtime = AccountManager:getSvrTime()
  local duration = nowtime - self.lastoptime
  if duration < self.define.refreshDuration then
    local lefttime = self.define.refreshDuration - duration
    ShowGameTipsWithoutFilter(GetS(16350, lefttime))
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

function ResourceShopKindCtrl:RankBtnClicked()
  local rankIdx = self.model:GetRankAndSortIdx()
  GetInst("CommDropDownListCtrl"):Open("ResourceShopKindRankBtn", rankIdx)
end

function ResourceShopKindCtrl:RankItemClickCallBack(index)
  local rankIdx, sortIdx1, sortIdx2, sortIdx3 = self.model:GetRankAndSortIdx()
  self.model:SetRankAndSortIdx(index, sortIdx1, sortIdx2, sortIdx3)
  self:ChangeList()
end

function ResourceShopKindCtrl:SortBtnClicked()
  local rankIdx, sortIdx1, sortIdx2, sortIdx3 = self.model:GetRankAndSortIdx()
  self.view:ShowSelectLabelFrame(true, {
    sortIdx1,
    sortIdx2,
    sortIdx3
  })
end

function ResourceShopKindCtrl:LabelFrameResetBtnClicked()
  local rankIdx, sortIdx1, sortIdx2, sortIdx3 = self.model:GetRankAndSortIdx()
  self.model:SetRankAndSortIdx(rankIdx, 1, 1, 1)
  for i = 1, 3 do
    self.view:ClickLabelBtn(i, 1)
  end
  self.view:SetFilterLab(1, 1, 1)
end

function ResourceShopKindCtrl:LabelFrameConfirmBtnClicked()
  local rankIdx, sortIdx1, sortIdx2, sortIdx3 = self.model:GetRankAndSortIdx()
  local sortids = self.view:GetSelectSortIndex()
  self.model:SetRankAndSortIdx(rankIdx, sortids[1] or 1, sortids[2] or 1, sortids[3] or 1)
  self.view:ShowSelectLabelFrame(false)
  rankIdx, sortIdx1, sortIdx2, sortIdx3 = self.model:GetRankAndSortIdx()
  self.view:SetFilterLab(sortIdx1, sortIdx2, sortIdx3)
  self:ChangeList()
end

function ResourceShopKindCtrl:JumpToFixedLab(labid)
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

function ResourceShopKindCtrl:LabelFrameCloseBtnClicked()
  self.view:ShowSelectLabelFrame(false)
end

function ResourceShopKindCtrl:ResourceShopLabelBtnClicked()
  self.view:ClickLabelBtn(this:GetClientUserData(0), this:GetClientID())
end

function ResourceShopKindCtrl:ShowPage(curPage)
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

function ResourceShopKindCtrl:ChangeList(page)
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

function ResourceShopKindCtrl:ChangePage()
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

function ResourceShopKindCtrl:ManageEmptyIds(validids, params)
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

function ResourceShopKindCtrl:GetItemParam(index)
  local bq, rank, money = self.model:GetSelectSortIds(1)
  local pagedata = self.model:GetCurPageData(bq, rank, money)
  return {
    id = pagedata[index]
  }
end

function ResourceShopKindCtrl:GetListItemBySkuId(skuid)
  local bq, rank, money = self.model:GetSelectSortIds(1)
  local pagedata = self.model:GetCurPageData(bq, rank, money)
  for i = 1, #pagedata do
    if skuid == pagedata[i] then
      return self.view:GetListView():cellAtIndex(i - 1)
    end
  end
  return nil
end

function ResourceShopKindCtrl:DeleteItem(itemId)
  local curPage = self.model:GetCurAndMaxPageNum()
  self:ChangeList(curPage)
end

function ResourceShopKindCtrl:RefreshRankBtnName()
  local rankIdx = self.model:GetRankAndSortIdx()
  local str = self.define.rankBtnNameList[rankIdx]
  self.view:SetRankBtnName(str)
end

function ResourceShopKindCtrl:UpdateCellInfo(tableview, idx)
  local cell, uiidx = tableview:dequeueCell(0)
  if not cell then
    cell = UIFrameMgr:CreateFrameByTemplate("Button", "ResourceShopKindListItem" .. uiidx, "ResourceShopItemBtn", "ResourceShopKindList")
  else
    cell:Show()
  end
  local bq, rank, money = self.model:GetSelectSortIds(1)
  local pagedata = self.model:GetCurPageData(bq, rank, money)
  local index = idx + 1
  GetInst("UIManager"):GetCtrl("ResourceShop"):RefreshItem(cell, {
    id = pagedata[index],
    index = index,
    list = self.view:GetListView()
  })
  return cell
end

function ResourceShopKindCtrl:GetCellCount()
  local bq, rank, money = self.model:GetSelectSortIds(1)
  local pagedata = self.model:GetCurPageData(bq, rank, money)
  return math.min(self.define.pageMaxNum, #pagedata)
end

function ResourceShopKindCtrl:GetCellSize(idx)
  local colidx = math.mod(idx, 6)
  local width = self.view:GetListRealSize()
  local offset_x = math.floor((width - 1056) / 2)
  return offset_x + 177 * colidx, 15, 174, 253
end

function ResourceShopKindCtrl:RecycleCell(cell)
  if not cell then
    return
  end
  cell:Hide()
end
