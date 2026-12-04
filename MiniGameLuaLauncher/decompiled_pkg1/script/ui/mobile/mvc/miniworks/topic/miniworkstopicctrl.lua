local MiniWorksTopicCtrl = Class("MiniWorksTopicCtrl", ClassList.UIBaseCtrl)

function MiniWorksTopicCtrl:Create(param)
  return ClassList.MiniWorksTopicCtrl.new(param)
end

function MiniWorksTopicCtrl:Init(param)
  self.define.topicState = {
    NEW_LOW_ACTIVE = 0,
    REVIEW_FAIL = 4,
    REVIEWING_HIGH_ACTIVE = 9,
    REVIEW_SUCCESS = 10
  }
end

function MiniWorksTopicCtrl:Start()
  self.view:SetTopCheckTitle(self.model:GetTopCheckList())
  self.view:SwitchCheckBtnByIndex(1, self.model:GetTopCheckListCount())
  self:TopCheckClickReport(1)
  self.view:SwitchVisibleByCheck(1)
  self.model:SetTopCheckId(1)
  self.model:RequestDataFromServer(1)
end

function MiniWorksTopicCtrl:Refresh()
  standReportEvent("3", "MINI_WORKSHOP_CONTAINER_1", "TopicContent", "view")
  self:SetListViewEnable(true)
  GetInst("MiniWorksTopicDataManager"):InitData()
  self.model:RequestMyPageData()
end

function MiniWorksTopicCtrl:Reset()
end

function MiniWorksTopicCtrl:CacheTopicPic(cell, url, index)
  local picTex = self.view:GetChild("Pic", cell)
  if url == nil or url == "" then
    picTex:SetTexture("ui/mobile/texture0/bigtex/img_map_graychart.png")
    return
  end
  local tmpPath = g_download_root .. "topic_" .. ns_advert.func.trimUrlFile(url) .. ".tmp"
  local szFilepath = g_download_root .. "topic_" .. ns_advert.func.trimUrlFile(url) .. "_"
  if gFunc_isFileExist(tmpPath) then
    gFunc_deleteStdioFile(tmpPath)
  end
  if not gFunc_isFileExist(szFilepath) then
    local function downloadFinish()
      gFunc_renameStdioPath(tmpPath, szFilepath)
      
      if picTex and index == cell:GetClientID() then
        picTex:ReleaseTexture(szFilepath)
        picTex:SetTexture(szFilepath)
      end
    end
    
    ns_http.func.downloadPng(url, tmpPath, nil, nil, downloadFinish)
  else
    picTex:ReleaseTexture(szFilepath)
    picTex:SetTexture(szFilepath)
  end
end

function MiniWorksTopicCtrl:RquestDataCallBack(listType, direction, haveMoreTopic)
  self.model:SetListRequesting(false, listType)
  haveMoreTopic = haveMoreTopic or false
  if listType ~= 1 and listType ~= 2 and listType ~= 3 then
    return
  end
  if direction ~= self.model.data.direction.FORWARD and direction ~= self.model.data.direction.BACKWARD then
    return
  end
  if not haveMoreTopic then
    ShowGameTips("\230\178\161\230\156\137\230\155\180\229\164\154\232\175\157\233\162\152\228\186\134\239\188\129", 3)
  end
  local listCount = 0
  if listType == 1 then
    listCount = self.model:GetRecommendListCount()
  elseif listType == 2 then
    listCount = self.model:GetHotListCount()
  elseif listType == 3 then
    listCount = self.model:GetNewListCount()
  end
  if listCount <= self.model:GetListOnePageItemCount() then
    self.view:RefreshListView(listType)
  else
    local isDeleteData = self.model:DeleteData(listType, direction)
    self.view:RefreshListView(listType, true)
    if not isDeleteData then
      return
    end
    local offsetY
    if direction == self.model.data.direction.FORWARD then
      offsetY = -self.model:GetOnePageHeight()
    else
      local onePageHeight = self.model:GetOnePageHeight()
      local listPlane = self.view:GetListPlane(listType)
      offsetY = -listPlane:GetHeight() + onePageHeight
    end
    self.view:ScrollToPosition(listType, offsetY)
  end
end

function MiniWorksTopicCtrl:RquestMyPageDataCallBack()
  local listAttentionCount = self.model:GetAttentionListCount()
  local listMyCreateCount = self.model:GetMyCreateListCount()
  if self.model:GetTopCheckId() == 4 then
    self.view:RefreshMyListView(listAttentionCount, listMyCreateCount)
  end
end

function MiniWorksTopicCtrl:TopCheckClickReport(btnId)
  if type(btnId) ~= "number" or btnId < 0 or 4 < btnId then
    return
  end
  if btnId == 1 then
    standReportEvent("3", "MINI_WORKSHOP_TOPIC_1", "RecommondTitle", "click")
  elseif btnId == 2 then
    standReportEvent("3", "MINI_WORKSHOP_TOPIC_1", "RankingTitle", "click")
  elseif btnId == 3 then
    standReportEvent("3", "MINI_WORKSHOP_TOPIC_1", "NewTitle", "click")
  elseif btnId == 4 then
    standReportEvent("3", "MINI_WORKSHOP_TOPIC_1", "MyTopicTitle", "click")
  end
end

function MiniWorksTopicCtrl:CancelAttentionByDetail()
  self.model:RequestMyPageData()
end

function MiniWorksTopicCtrl:TopCheckBtnClicked()
  local btnID = this:GetClientID()
  if btnID == self.model:GetTopCheckId() then
    return
  end
  self:TopCheckClickReport(btnID)
  self.view:SwitchCheckBtnByIndex(btnID, self.model:GetTopCheckListCount())
  self.view:SwitchVisibleByCheck(btnID)
  self.model:SetTopCheckId(btnID)
  if btnID == 4 then
    self.model:RequestMyPageData()
    return
  end
  self.view:TipsFrameVisible(false)
  self.model:ResetData(btnID)
  local listCount = 0
  if btnID == 1 then
    listCount = self.model:GetRecommendListCount()
  elseif btnID == 2 then
    listCount = self.model:GetHotListCount()
  elseif btnID == 3 then
    listCount = self.model:GetNewListCount()
  end
  if listCount == 0 then
    self.model:RequestDataFromServer(btnID)
  end
end

function MiniWorksTopicCtrl:ListViewItemClicked()
  local parentName = this:GetParent()
  if not parentName then
    return
  end
  local clickId = this:GetClientID() + 1
  local itemData
  if parentName == "MiniWorksTopicRecommendLv" then
    itemData = self.model:GetRecommendListItemByIndex(clickId)
  elseif parentName == "MiniWorksTopicHotLv" then
    itemData = self.model:GetHotListItemByIndex(clickId)
  elseif parentName == "MiniWorksTopicNewLv" then
    itemData = self.model:GetNewListItemByIndex(clickId)
  elseif parentName == "MiniWorksTopicMySlidingPlaneAttentionLv" then
    itemData = self.model:GetAttentionListItemByIndex(clickId)
  end
  if not itemData then
    return
  end
  MiniWorksTopicDetailSetLevel()
  EnterMainMenuInfo.MiniWorkCurrentItem = itemData
  GetInst("UIManager"):Open("MiniWorksTopicDetail", itemData)
  self:SetListViewEnable(false)
end

function MiniWorksTopicCtrl:MyCreateLvItemClicked()
  local clickId = this:GetClientID() + 1
  local itemData = self.model:GetMyCreateListItemByIndex(clickId)
  if not itemData then
    return
  end
  if itemData.owid then
    ShowMiniWorksMapDetailByMapID(itemData.owid)
  end
end

function MiniWorksTopicCtrl:OnScrollPosition(listviewId)
  local isScrollTop = false
  if arg2 == arg3 then
    isScrollTop = true
  end
  if not isScrollTop then
    return
  end
  local pageIndex = self.model:GetCurStartPage(listviewId)
  local isRefresh = self.model:CanListRefresh()
  if not isRefresh then
    return
  end
  if 1 < pageIndex then
    self.model:SetRefreshListTimeStamp(os.time())
    self.model:RequestDataFromServer(listviewId, self.model.data.direction.FORWARD)
  end
end

function MiniWorksTopicCtrl:OnMoveFinished(listviewId)
  local isRefresh = self.model:CanListRefresh()
  if not isRefresh then
    return
  end
  self.model:SetRefreshListTimeStamp(os.time())
  self.model:RequestDataFromServer(listviewId, self.model.data.direction.BACKWARD)
end

function MiniWorksTopicCtrl:UpdateListCell(listType, tableview, index)
  local parentName, itemData, itemName
  if listType == 1 then
    parentName = "MiniWorksTopicRecommendLv"
    itemData = self.model:GetRecommendListItemByIndex(index + 1)
    itemName = "RecommendLvItem"
  elseif listType == 2 then
    parentName = "MiniWorksTopicHotLv"
    itemData = self.model:GetHotListItemByIndex(index + 1)
    itemName = "HotLvItem"
  elseif listType == 3 then
    parentName = "MiniWorksTopicNewLv"
    itemData = self.model:GetNewListItemByIndex(index + 1)
    itemName = "NewLvItem"
  elseif listType == 4 then
    parentName = "MiniWorksTopicMySlidingPlaneAttentionLv"
    itemData = self.model:GetAttentionListItemByIndex(index + 1)
    itemName = "AttentionLvItem"
  end
  local cell, uiidx = tableview:dequeueCell(0)
  if not cell then
    cell = UIFrameMgr:CreateFrameByTemplate("Button", itemName .. uiidx, "MiniWorksTopicItemTemplate", parentName)
  else
    cell:Show()
  end
  local startPageIndex = self.model:GetCurStartPage(listType)
  local actualIndex = index + startPageIndex
  cell:SetClientID(actualIndex)
  self:CacheTopicPic(cell, itemData.thumb_url, actualIndex)
  self.view:UpdateListItemView(cell, itemData, listType)
  return cell
end

function MiniWorksTopicCtrl:GetListCellSize(index)
  local rowIndex = index % 2
  return 531 * rowIndex, 0, 0, self.model:GetListItemHeight()
end

function MiniWorksTopicCtrl:RecycleListCell(cell)
  if not cell then
    return
  end
  cell:Hide()
end

function MiniWorksTopicCtrl:GetRecommendListCount()
  return self.model:GetRecommendListCount()
end

function MiniWorksTopicCtrl:GetHotListCount()
  return self.model:GetHotListCount()
end

function MiniWorksTopicCtrl:GetNewListCount()
  return self.model:GetNewListCount()
end

function MiniWorksTopicCtrl:GetAttentionListCount()
  return self.model:GetAttentionListCount()
end

function MiniWorksTopicCtrl:UpdateMyCreateListCell(tableview, index)
  local cell, uiidx = tableview:dequeueCell(0)
  if not cell then
    cell = UIFrameMgr:CreateFrameByTemplate("Button", "MyTopicItem" .. uiidx, "MiniWorksMyTopicItemTemplate", "MiniWorksTopicMySlidingPlaneMyCreateLv")
  else
    cell:Show()
  end
  local itemData = self.model:GetMyCreateListItemByIndex(index + 1)
  self.view:UpdateMyCreateListItemView(cell, itemData)
  return cell
end

function MiniWorksTopicCtrl:GetMyCreateListCount()
  return self.model:GetMyCreateListCount()
end

function MiniWorksTopicCtrl:GetMyCreateListCellSize(index)
  local rowIndex = index % 2
  return 521 * rowIndex, 0, 0, self.model:GetListItemHeight()
end

function MiniWorksTopicCtrl:RecycleMyCreateListCell(cell)
  if not cell then
    return
  end
  cell:Hide()
end

function MiniWorksTopicCtrl:OnUploadButtonDown()
  if HasUIFrame("MiniWorksTopic") and getglobal("MiniWorksTopic"):IsShown() then
    GetInst("UIManager"):Close("MiniWorksTopic")
  end
  getglobal("MiniWorksFrame"):Hide()
  ShowLobby()
end

function MiniWorksTopicCtrl:SetListViewEnable(b_enable)
  self.view:SetListViewEnable(b_enable)
end
