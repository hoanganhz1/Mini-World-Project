local MiniWorksTopicDetailCtrl = Class("MiniWorksTopicDetailCtrl", ClassList.UIBaseCtrl)

function MiniWorksTopicDetailCtrl:Create(param)
  return ClassList.MiniWorksTopicDetailCtrl.new(param)
end

function MiniWorksTopicDetailCtrl:Init(param)
  self.define.MapTypeName = {
    GetS(418),
    GetS(419),
    GetS(3187),
    GetS(1053),
    GetS(3807),
    GetS(3806),
    GetS(413),
    "",
    "",
    "\229\189\149\229\131\143"
  }
  self.define.orderNames = {
    GetS(25251),
    GetS(25252),
    GetS(25253)
  }
  self.define.direction = {FORWARD = 1, BACKWARD = 2}
end

function MiniWorksTopicDetailCtrl:Start()
end

function MiniWorksTopicDetailCtrl:Refresh()
  if isEnableNewCreationCenter and isEnableNewCreationCenter() then
    getglobal("MiniWorksFrameStartCreatingBtn"):Hide()
  end
  local b_topic_opened = GetInst("ShareArchiveInterface"):IsTopicOpened()
  if not b_topic_opened then
    self:CloseBtnClicked()
    return
  end
  self.model:ResetData()
  self.topicInfo = self.model:GetIncomingParam()
  if self.topicInfo then
    self.view:RefreshUILeft(self.topicInfo)
  end
  GetInst("MiniWorksTopicDataManager"):GetTopicState(self.topicInfo.content, self.topicInfo.id)
  local sortType = self.model:GetSortType()
  local pageIndex = self.model:GetmapListPageIndex(self.define.direction.BACKWARD)
  self.view:UpdateSortTitle(sortType)
  self.view:ResetMapList()
  self:RequestDataFromServer(sortType, self.topicInfo.id, pageIndex, self.define.direction.BACKWARD)
end

function MiniWorksTopicDetailCtrl:Reset()
end

function MiniWorksTopicDetailCtrl:CloseBtnClicked()
  if GetInst("UIManager"):GetCtrl("MiniWorksTopic") then
    GetInst("UIManager"):GetCtrl("MiniWorksTopic"):SetListViewEnable(true)
  end
  GetInst("UIManager"):Close(self.define.uiName)
  if isEnableNewCreationCenter and isEnableNewCreationCenter() then
    getglobal("MiniWorksFrameStartCreatingBtn"):Show()
  end
end

function MiniWorksTopicDetailCtrl:OnFollowButtonDown()
  GetInst("MiniWorksTopicDataManager"):SaveAttentionTopic(self.topicInfo)
  self:RefreshFollowBtn()
end

function MiniWorksTopicDetailCtrl:OnFollowedButtonDown()
  GetInst("MiniWorksTopicDataManager"):CancelAttentionById(self.topicInfo.id)
  self:RefreshFollowBtn()
  GetInst("UIManager"):GetCtrl("MiniWorksTopic"):CancelAttentionByDetail()
end

function MiniWorksTopicDetailCtrl:MapItemClicked()
  local idx = this:GetClientID()
  local mapList = self.model:GetMapList()
  local mapInfo = mapList[idx + 1]
  if mapInfo and mapInfo.owid then
    ShowMiniWorksMapDetailByMapID(mapInfo.owid)
  end
end

function MiniWorksTopicDetailCtrl:RefreshFollowBtn()
  local b_attention = GetInst("MiniWorksTopicDataManager"):IsAttentionTopic(self.topicInfo.id)
  self.view:RefreshFollowBtn(b_attention)
end

function MiniWorksTopicDetailCtrl:OnSortButtonDown()
  self.view:ShowSortDropDown(self.model:GetSortType())
end

function MiniWorksTopicDetailCtrl:OnDropDownClose()
  self.view:HideSortDropDown()
end

function MiniWorksTopicDetailCtrl:OnDropDownItemDown(idx)
  local sortType = idx
  self.model:SetSortType(sortType)
  self.view:UpdateSortTitle(sortType)
  self.view:HideSortDropDown()
  local pageIndex = self.model:GetmapListPageIndex(self.define.direction.BACKWARD)
  self:RequestDataFromServer(sortType, self.topicInfo.id, pageIndex, self.define.direction.BACKWARD)
end

function MiniWorksTopicDetailCtrl:OnGetTopicMapListBack(list, pageIndex, direction)
  self.model:SetIsRequesting(false)
  if nil == list then
    local pageIndex = self.model:GetmapListPageIndex(self.define.direction.BACKWARD)
    if pageIndex and 0 < pageIndex then
      ShowGameTips(GetS(60084))
    end
    return
  end
  self.model:SetMapList(list, pageIndex, direction)
  self:RefreshUI()
end

function MiniWorksTopicDetailCtrl:RefreshUI()
  if self.topicInfo then
    local sortType = self.model:GetSortType()
    local refeshArea = false
    local mapList = self.model:GetMapList()
    local listCount = 0
    if type(mapList) == "table" then
      listCount = #mapList
    end
    if listCount > self.model:GetPageMaxCount() then
      refeshArea = true
    end
    self.view:RefreshUI(self.topicInfo, self.model:GetMapList(), sortType, refeshArea)
  end
end

function MiniWorksTopicDetailCtrl:tableCellAtIndex(tableView, idx)
  local sortType = self.model:GetSortType()
  local mapList = self.model:GetMapList()
  local mapInfo = mapList[idx + 1]
  local cell = self.view:UpdateCell(tableView, idx, mapInfo, self.topicInfo)
  self.tableIndex = idx
  return cell
end

function MiniWorksTopicDetailCtrl:numberOfCellsInTableView(tableView)
  local sortType = self.model:GetSortType()
  local count = self.model:GetMapListCount(self.topicInfo.id, sortType)
  return count
end

function MiniWorksTopicDetailCtrl:tableCellSizeForIndex(tableView, idx)
  local cell_width = 463
  local cell_height = 129
  local interval = 11
  local x = 0
  if 0 ~= idx % 2 then
    x = cell_width + interval
  end
  return x, 0, 0, cell_height
end

function MiniWorksTopicDetailCtrl:tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function MiniWorksTopicDetailCtrl:OnScrollPosition()
  local isScrollTop = false
  local i1 = arg1
  local i4 = arg4
  if arg2 == arg3 then
    isScrollTop = true
  end
  if not isScrollTop then
    return
  end
  local mapList = self.model:GetMapList()
  local listcount = #mapList
  local idx = self.tableIndex
  if listcount ~= idx then
  end
  local pageIndex = self.model:GetmapListPageIndex(self.define.direction.FORWARD)
  if 1 < pageIndex then
    pageIndex = pageIndex - 1
    local sortType = self.model:GetSortType()
    self:RequestDataFromServer(sortType, self.topicInfo.id, pageIndex, self.define.direction.FORWARD)
  end
end

function MiniWorksTopicDetailCtrl:OnMoveFinished()
  local pageIndex = self.model:GetmapListPageIndex(self.define.direction.BACKWARD)
  pageIndex = pageIndex + 1
  local sortType = self.model:GetSortType()
  self:RequestDataFromServer(sortType, self.topicInfo.id, pageIndex, self.define.direction.BACKWARD)
end

function MiniWorksTopicDetailCtrl:RequestDataFromServer(sortType, topicId, pageIndex, direction)
  if not self.model:IsRequesting() then
    self.model:SetIsRequesting(true)
    GetInst("MiniWorksTopicDataManager"):GetTopicMapList(sortType, topicId, pageIndex, direction)
  end
end

function MiniWorksTopicDetailSetLevel()
  if getglobal("MiniWorksFrame"):IsShown() then
    local level = getglobal("MiniWorksFrameTitle"):GetFrameLevel() + 1
    getglobal("MiniWorksTopicDetail"):SetFrameLevel(level)
  end
  local b_topicdetail_show = getglobal("MiniWorksTopicDetail"):IsShown()
  local b_playerexhibition_show = getglobal("PlayerExhibitionCenter"):IsShown()
  if getglobal("MiniWorksTopicDetail"):IsShown() then
    local level = getglobal("ArchiveInfoFrameEx"):GetFrameLevel() - 1
    getglobal("MiniWorksTopicDetail"):SetFrameLevel(level)
  end
  if getglobal("PlayerExhibitionCenter"):IsShown() then
    local level = getglobal("ArchiveInfoFrameEx"):GetFrameLevel() - 1
    getglobal("MiniWorksTopicDetail"):SetFrameLevel(level)
  end
end
