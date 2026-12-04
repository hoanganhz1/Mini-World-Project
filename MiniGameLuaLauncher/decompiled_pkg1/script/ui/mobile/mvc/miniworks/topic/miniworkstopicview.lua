local MiniWorksTopicView = Class("MiniWorksTopicView", ClassList.UIBaseView)

function MiniWorksTopicView:GetListPlane(listType)
  if listType == 1 then
    return self.recommendLvPlane
  elseif listType == 2 then
    return self.hotLvPlane
  elseif listType == 3 then
    return self.newLvPlane
  end
  return nil
end

function MiniWorksTopicView:Create(param)
  return ClassList.MiniWorksTopicView.new(param)
end

function MiniWorksTopicView:Init()
  self.topFrame = self:GetChild("TopFrame", self.root)
  self.tipsFrame = self:GetChild("TipsFrame", self.root)
  self.recommendLv = self:GetChild("RecommendLv", self.root)
  self.recommendLvPlane = self:GetChild("Plane", self.recommendLv)
  self.hotlv = self:GetChild("HotLv", self.root)
  self.hotLvPlane = self:GetChild("Plane", self.hotlv)
  self.newlv = self:GetChild("NewLv", self.root)
  self.newLvPlane = self:GetChild("Plane", self.newlv)
  self.mySliding = self:GetChild("MySliding", self.root)
  self.mySlidingPlane = self:GetChild("Plane", self.mySliding)
  self.myCreateFont = self:GetChild("MyCreateFont", self.mySlidingPlane)
  self.myAttentionFont = self:GetChild("MyAttentionFont", self.mySlidingPlane)
  self.myCreateLv = self:GetChild("MyCreateLv", self.mySlidingPlane)
  self.myCreateLvPlane = self:GetChild("Plane", self.myCreateLv)
  self.myAttentionLv = self:GetChild("AttentionLv", self.mySlidingPlane)
  self.myAttentionLvPlane = self:GetChild("Plane", self.myAttentionLv)
  self.myAttentionFont:SetPoint("topleft", "MiniWorksTopicMySlidingPlaneMyCreateLv", "bottomleft", 0, 0)
end

function MiniWorksTopicView:RefreshListView(listType, refeshArea)
  refeshArea = refeshArea or false
  if listType == 1 then
    local listWidth = self.recommendLv:GetRealWidth2()
    local listHeight = self.recommendLv:GetRealHeight2()
    self.recommendLv:initData(listWidth, listHeight, 1, 2, refeshArea)
  elseif listType == 2 then
    local listWidth = self.hotlv:GetRealWidth2()
    local listHeight = self.hotlv:GetRealHeight2()
    self.hotlv:initData(listWidth, listHeight, 1, 2, refeshArea)
  elseif listType == 3 then
    local listWidth = self.newlv:GetRealWidth2()
    local listHeight = self.newlv:GetRealHeight2()
    self.newlv:initData(listWidth, listHeight, 1, 2, refeshArea)
  end
end

function MiniWorksTopicView:ScrollToPosition(listType, offsetY)
  if listType == 1 then
    if offsetY < 0 then
      self.recommendLv:scrollTo(offsetY)
    end
  elseif listType == 2 then
    if offsetY < 0 then
      self.hotlv:scrollTo(offsetY)
    end
  elseif listType == 3 and offsetY < 0 then
    self.newlv:scrollTo(offsetY)
  end
end

function MiniWorksTopicView:RefreshMyListView(attentionListCount, createListCount)
  if attentionListCount == 0 and createListCount == 0 then
    self.mySliding:Hide()
    self:TipsFrameVisible(true)
  else
    self.mySliding:Show()
    self:TipsFrameVisible(false)
  end
  if createListCount == 0 then
    self.myCreateFont:Hide()
    self.myCreateLv:Hide()
  else
    self.myCreateFont:Show()
    self.myCreateLv:Show()
    local createListWidth = self.myCreateLv:GetRealWidth2()
    local createHalfCount = math.ceil(createListCount / 2)
    local createListHeight = createHalfCount * 143
    self.myCreateLv:initData(createListWidth, createListHeight, 1, 2)
    local createPlaneHeight = self.myCreateLvPlane:GetHeight()
    self.myCreateLv:SetHeight(createPlaneHeight)
    self:ResetMySlidePlaneHeight()
  end
  if attentionListCount == 0 then
    self.myAttentionFont:Hide()
    self.myAttentionLv:Hide()
  else
    self.myAttentionFont:Show()
    self.myAttentionLv:Show()
    local attentionHalfCount = math.ceil(attentionListCount / 2)
    local attentionListHeight = attentionHalfCount * 143
    local attentionListWidth = self.myAttentionLv:GetRealWidth2()
    self.myAttentionLv:initData(attentionListWidth, attentionListHeight, 1, 2)
    local attentionPlaneHeight = self.myAttentionLvPlane:GetHeight()
    self.myAttentionLv:SetHeight(attentionPlaneHeight)
    self:ResetMySlidePlaneHeight()
  end
  local parentName = self.myAttentionFont:GetParent()
  if createListCount == 0 and attentionListCount ~= 0 then
    self.myAttentionFont:SetPoint("topleft", parentName, "topleft", 0, 0)
    self.myAttentionLv:SetPoint("topleft", self.myAttentionFont:GetName(), "bottomleft", 0, 20)
  else
    self.myAttentionFont:SetPoint("topleft", "MiniWorksTopicMySlidingPlaneMyCreateLv", "bottomleft", 0, 0)
    self.myAttentionLv:SetPoint("topleft", self.myCreateLv:GetName(), "bottomleft", 0, 44)
  end
end

function MiniWorksTopicView:UpdateListItemView(itemView, itemData, listType)
  if itemData == nil or itemView == nil then
    return
  end
  local curRankFont = self:GetChild("CurRank", itemView)
  curRankFont:Hide()
  local nameFont = self:GetChild("TopicName", itemView)
  local topicName = itemData.content
  if topicName then
    local strLength, bDefault = getStringLength(topicName, 18)
    if bDefault then
      topicName = string.sub(topicName, 1, strLength) .. "..."
    end
    topicName = GetInst("TempMapInterface"):GetTopicFlag() .. " " .. topicName
    if not bDefault then
      topicName = topicName .. " " .. GetInst("TempMapInterface"):GetTopicFlag()
    end
    nameFont:SetText(topicName)
  end
  local mapsCountFont = self:GetChild("MapsCount", itemView)
  if itemData.map_count then
    if type(itemData.map_count) == "number" and itemData.map_count > 10000 then
      local formatStr = string.format("%0.1f", itemData.map_count / 10000) .. GetS(3841)
      mapsCountFont:SetText(formatStr)
    else
      mapsCountFont:SetText(tostring(itemData.map_count))
    end
  end
  local downLoadCountFont = self:GetChild("DownLoadCount", itemView)
  if itemData.download_count then
    if type(itemData.download_count) == "number" and 10000 < itemData.download_count then
      local formatStr = string.format("%0.1f", itemData.download_count / 10000) .. GetS(3841)
      downLoadCountFont:SetText(formatStr)
    else
      downLoadCountFont:SetText(tostring(itemData.download_count))
    end
  end
end

function MiniWorksTopicView:UpdateMyCreateListItemView(itemView, itemData)
  if itemData == nil or itemView == nil then
    return
  end
  local topicNameBkg = self:GetChild("TopicNameBkg", itemView)
  local picTex = self:GetChild("Pic", itemView)
  GetMapThumbnail(itemData, picTex:GetName())
  local topicNameFont = self:GetChild("TopicName", itemView)
  local topic = itemData.topic
  local topicObjItem
  for _, value in pairs(topic) do
    topicObjItem = value
    break
  end
  local topicStateTex = self:GetChild("TopicState", itemView)
  local topicStateName = self:GetChild("TopicStateName", itemView)
  topicStateTex:Show()
  topicStateName:Show()
  if topicObjItem then
    local topicTitle = topicObjItem.topic
    local isHotTopic = self:IsHotTopic(topicTitle)
    local topicState = topicObjItem.state
    local leftStrLength = 18
    if not isHotTopic and topicState == self.define.topicState.NEW_LOW_ACTIVE then
      topicStateTex:SetTexUV("icon_map_tobereviewed")
      topicStateName:SetText(GetS(25255))
      topicStateName:SetTextColor(250, 122, 15)
      topicStateTex:SetWidth(40)
      topicStateName:SetWidth(40)
      topicNameFont:SetPoint("topleft", topicStateTex:GetName(), "topright", 4, 1)
      leftStrLength = 15
    elseif not isHotTopic and topicState == self.define.topicState.REVIEW_FAIL then
      topicStateTex:SetTexUV("icon_map_failed")
      topicStateName:SetText(GetS(25256))
      topicStateName:SetTextColor(255, 67, 62)
      topicStateTex:SetWidth(81)
      topicStateName:SetWidth(81)
      topicNameFont:SetPoint("topleft", topicStateTex:GetName(), "topright", 4, 1)
      leftStrLength = 11
    elseif not isHotTopic and topicState == self.define.topicState.REVIEWING_HIGH_ACTIVE then
      topicStateTex:SetTexUV("icon_map_tobereviewed")
      topicStateName:SetText(GetS(25255))
      topicStateName:SetTextColor(250, 122, 15)
      topicStateTex:SetWidth(40)
      topicStateName:SetWidth(40)
      topicNameFont:SetPoint("topleft", topicStateTex:GetName(), "topright", 4, 1)
      leftStrLength = 15
    else
      topicStateTex:Hide()
      topicStateName:Hide()
      topicNameFont:SetPoint("topleft", topicNameBkg:GetName(), "topleft", 14, 4)
      leftStrLength = 18
    end
    local strLength, bDefault = getStringLength(topicTitle, leftStrLength)
    if bDefault then
      topicTitle = string.sub(topicTitle, 1, strLength) .. "..."
    end
    topicTitle = GetInst("TempMapInterface"):GetTopicFlag() .. " " .. topicTitle
    if not bDefault then
      topicTitle = topicTitle .. " " .. GetInst("TempMapInterface"):GetTopicFlag()
    end
    topicNameFont:SetText(topicTitle)
  end
  local nameFont = self:GetChild("Name", itemView)
  if itemData.name then
    nameFont:SetText(itemData.name)
  end
  local authorNameFont = self:GetChild("AuthorName", itemView)
  if itemData.author_name then
    authorNameFont:SetText(itemData.author_name)
  end
  local curRankFont = self:GetChild("CurRank", itemView)
  curRankFont:Hide()
  local downCountFont = self:GetChild("DownCount", itemView)
  if itemData.download_count then
    if type(itemData.download_count) == "number" and itemData.download_count > 10000 then
      local formatStr = string.format("%0.1f", itemData.download_count / 10000) .. GetS(3841)
      downCountFont:SetText(formatStr)
    else
      downCountFont:SetText(itemData.download_count)
    end
  end
  local timeFont = self:GetChild("Time", itemView)
  local createTime = itemData.create_time
  if createTime then
    local timeFormat = os.date("%Y-%m-%d", createTime)
    timeFont:SetText(timeFormat)
  end
  GetInst("MapKindMgr"):ShowKind(itemData.label, 1, 1, itemData.worldtype, self:GetChild("MapTypeName", itemView), nil, nil)
end

function MiniWorksTopicView:IsHotTopic(topicStr)
  if topicStr == nil then
    return false
  end
  local hotTopicList = ns_version.active_hottopic
  if type(hotTopicList) ~= "table" or #hotTopicList == 0 then
    return false
  end
  for _, value in pairs(hotTopicList) do
    if type(value) == "table" and value.content == topicStr then
      return true
    end
  end
  return false
end

function MiniWorksTopicView:ResetMySlidePlaneHeight()
  local fontHeight1 = self.myCreateFont:GetHeight()
  local fontHeight2 = self.myAttentionFont:GetHeight()
  local attentionLvHeight = self.myAttentionLv:GetHeight()
  local createLvHeight = self.myCreateLv:GetHeight()
  if not self.myCreateFont:IsShown() then
    fontHeight1 = 0
  end
  if not self.myAttentionFont:IsShown() then
    fontHeight2 = 0
  end
  if not self.myAttentionLv:IsShown() then
    attentionLvHeight = 0
  end
  if not self.myCreateLv:IsShown() then
    createLvHeight = 0
  end
  local totalHeight = attentionLvHeight + createLvHeight + fontHeight1 + fontHeight2 + 40
  if totalHeight < self.mySliding:GetHeight() then
    totalHeight = self.mySliding:GetHeight()
  end
  self.mySlidingPlane:SetHeight(totalHeight)
end

function MiniWorksTopicView:SetTopCheckTitle(titleList)
  if not type(titleList) == "table" or #titleList == 0 then
    return
  end
  for index = 1, #titleList do
    local checkBtnName = self:GetChild("SwitchBtn" + index + "Name", self.topFrame)
    local checkTitle = titleList[index]
    checkBtnName:SetText(checkTitle)
  end
end

function MiniWorksTopicView:SwitchCheckBtnByIndex(selectId, listLength)
  if listLength <= 0 then
    return
  end
  for index = 1, listLength do
    local checkBtnName = self:GetChild("SwitchBtn" + index + "Name", self.topFrame)
    local checkPicTex = self:GetChild("SwitchBtn" + index + "Pic", self.topFrame)
    if checkBtnName and checkPicTex then
      if selectId == index then
        checkPicTex:SetTexUV("tab_up_h")
        checkBtnName:SetTextColor(76, 76, 76)
      else
        checkPicTex:SetTexUV("tab_up_n")
        checkBtnName:SetTextColor(191, 228, 227)
      end
    end
  end
end

function MiniWorksTopicView:TipsFrameVisible(visible)
  visible = visible or false
  if visible then
    self.tipsFrame:Show()
  else
    self.tipsFrame:Hide()
  end
end

function MiniWorksTopicView:SwitchVisibleByCheck(type)
  if type == 1 then
    self.recommendLv:Show()
    self.hotlv:Hide()
    self.newlv:Hide()
    self.mySliding:Hide()
    standReportEvent("3", "MINI_WORKSHOP_TOPIC_1", "RecommondTitle", "view")
  elseif type == 2 then
    self.recommendLv:Hide()
    self.hotlv:Show()
    self.newlv:Hide()
    self.mySliding:Hide()
    standReportEvent("3", "MINI_WORKSHOP_TOPIC_1", "RankingTitle", "view")
  elseif type == 3 then
    self.recommendLv:Hide()
    self.hotlv:Hide()
    self.newlv:Show()
    self.mySliding:Hide()
    standReportEvent("3", "MINI_WORKSHOP_TOPIC_1", "NewTitle", "view")
  elseif type == 4 then
    self.recommendLv:Hide()
    self.hotlv:Hide()
    self.newlv:Hide()
    self.mySliding:Show()
    standReportEvent("3", "MINI_WORKSHOP_TOPIC_1", "MyTopicTitle", "view")
  end
end

function MiniWorksTopicView:SetListViewEnable(b_enable)
  self.recommendLv:setDealMsg(b_enable)
  self.hotlv:setDealMsg(b_enable)
  self.newlv:setDealMsg(b_enable)
end

function MiniWorksTopicRecommendLv_tableCellAtIndex(tableview, idx)
  return GetInst("UIManager"):GetCtrl("MiniWorksTopic"):UpdateListCell(1, tableview, idx)
end

function MiniWorksTopicRecommendLv_numberOfCellsInTableView(tableview)
  return GetInst("UIManager"):GetCtrl("MiniWorksTopic"):GetRecommendListCount()
end

function MiniWorksTopicRecommendLv_tableCellSizeForIndex(tableview, idx)
  return GetInst("UIManager"):GetCtrl("MiniWorksTopic"):GetListCellSize(idx)
end

function MiniWorksTopicRecommendLv_tableCellWillRecycle(tableview, cell)
  return GetInst("UIManager"):GetCtrl("MiniWorksTopic"):RecycleListCell(cell)
end

function MiniWorksTopicHotLv_tableCellAtIndex(tableview, idx)
  return GetInst("UIManager"):GetCtrl("MiniWorksTopic"):UpdateListCell(2, tableview, idx)
end

function MiniWorksTopicHotLv_numberOfCellsInTableView(tableview)
  return GetInst("UIManager"):GetCtrl("MiniWorksTopic"):GetHotListCount()
end

function MiniWorksTopicHotLv_tableCellSizeForIndex(tableview, idx)
  return GetInst("UIManager"):GetCtrl("MiniWorksTopic"):GetListCellSize(idx)
end

function MiniWorksTopicHotLv_tableCellWillRecycle(tableview, cell)
  return GetInst("UIManager"):GetCtrl("MiniWorksTopic"):RecycleListCell(cell)
end

function MiniWorksTopicNewLv_tableCellAtIndex(tableview, idx)
  return GetInst("UIManager"):GetCtrl("MiniWorksTopic"):UpdateListCell(3, tableview, idx)
end

function MiniWorksTopicNewLv_numberOfCellsInTableView(tableview)
  return GetInst("UIManager"):GetCtrl("MiniWorksTopic"):GetNewListCount()
end

function MiniWorksTopicNewLv_tableCellSizeForIndex(tableview, idx)
  return GetInst("UIManager"):GetCtrl("MiniWorksTopic"):GetListCellSize(idx)
end

function MiniWorksTopicNewLv_tableCellWillRecycle(tableview, cell)
  return GetInst("UIManager"):GetCtrl("MiniWorksTopic"):RecycleListCell(cell)
end

function MiniWorksTopicMySlidingPlaneAttentionLv_tableCellAtIndex(tableview, idx)
  return GetInst("UIManager"):GetCtrl("MiniWorksTopic"):UpdateListCell(4, tableview, idx)
end

function MiniWorksTopicMySlidingPlaneAttentionLv_numberOfCellsInTableView(tableview)
  return GetInst("UIManager"):GetCtrl("MiniWorksTopic"):GetAttentionListCount()
end

function MiniWorksTopicMySlidingPlaneAttentionLv_tableCellSizeForIndex(tableview, idx)
  return GetInst("UIManager"):GetCtrl("MiniWorksTopic"):GetListCellSize(idx)
end

function MiniWorksTopicMySlidingPlaneAttentionLv_tableCellWillRecycle(tableview, cell)
  return GetInst("UIManager"):GetCtrl("MiniWorksTopic"):RecycleListCell(cell)
end

function MiniWorksTopicMySlidingPlaneMyCreateLv_tableCellAtIndex(tableview, idx)
  return GetInst("UIManager"):GetCtrl("MiniWorksTopic"):UpdateMyCreateListCell(tableview, idx)
end

function MiniWorksTopicMySlidingPlaneMyCreateLv_numberOfCellsInTableView(tableview)
  return GetInst("UIManager"):GetCtrl("MiniWorksTopic"):GetMyCreateListCount()
end

function MiniWorksTopicMySlidingPlaneMyCreateLv_tableCellSizeForIndex(tableview, idx)
  return GetInst("UIManager"):GetCtrl("MiniWorksTopic"):GetMyCreateListCellSize(idx)
end

function MiniWorksTopicMySlidingPlaneMyCreateLv_tableCellWillRecycle(tableview, cell)
  return GetInst("UIManager"):GetCtrl("MiniWorksTopic"):RecycleMyCreateListCell(cell)
end
