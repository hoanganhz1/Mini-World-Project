local MiniWorksTopicModel = Class("MiniWorksTopicModel", ClassList.UIBaseModel)

function MiniWorksTopicModel:Create(param)
  return ClassList.MiniWorksTopicModel.new(param)
end

function MiniWorksTopicModel:Init()
  self.data.direction = {FORWARD = 1, BACKWARD = 2}
  self.data.topCheckTitleList = {
    GetS(25240),
    GetS(25241),
    GetS(25242),
    GetS(25243)
  }
  self.data.topCheckId = 0
  self.data.topicRecommendListData = {}
  self.data.topicHotListData = {}
  self.data.topicNewListData = {}
  self.data.topicMyCreateListData = {}
  self.data.topicAttentionListData = {}
  self.data.topicRecommendStartPageIndex = 1
  self.data.topicRecommendEndPageIndex = 1
  self.data.topicHotStartPageIndex = 1
  self.data.topicHotEndPageIndex = 1
  self.data.topicNewStartPageIndex = 1
  self.data.topicNewEndPageIndex = 1
  self.data.topicRecommendRequesting = false
  self.data.topicHotRequesting = false
  self.data.topicNewRequesting = false
  self.data.onePageItemCount = 20
  self.data.listItemLimit = 100
  self.data.listItemHeight = 143
  self.data.refreshListLastTime = nil
  self.data.refreshListCoolTime = 1
  self.data.recommendRequestTimeStamp = 0
  self.data.hotRequestTimeStamp = 0
  self.data.newRequestTimeStamp = 0
end

function MiniWorksTopicModel:ResetData(listType)
  if listType == 1 then
    self.data.topicRecommendStartPageIndex = 1
    self.data.topicRecommendEndPageIndex = 1
    self.data.topicRecommendListData = {}
  elseif listType == 2 then
    self.data.topicHotStartPageIndex = 1
    self.data.topicHotEndPageIndex = 1
    self.data.topicHotListData = {}
  elseif listType == 3 then
    self.data.topicNewStartPageIndex = 1
    self.data.topicNewEndPageIndex = 1
    self.data.topicNewListData = {}
  end
end

function MiniWorksTopicModel:UpdateRequestTime(listType)
  if listType == 1 then
    self.data.recommendRequestTimeStamp = os.time()
  elseif listType == 2 then
    self.data.hotRequestTimeStamp = os.time()
  elseif listType == 3 then
    self.data.newRequestTimeStamp = os.time()
  end
end

function MiniWorksTopicModel:GetRequestTimeDelty(listType)
  local timeNow = os.time()
  if listType == 1 then
    return timeNow - self.data.recommendRequestTimeStamp
  elseif listType == 2 then
    return timeNow - self.data.hotRequestTimeStamp
  elseif listType == 3 then
    return timeNow - self.data.newRequestTimeStamp
  end
  return 0
end

function MiniWorksTopicModel:SetListRequesting(state, listType)
  if listType == 1 then
    self.data.topicRecommendRequesting = state
  elseif listType == 2 then
    self.data.topicHotRequesting = state
  elseif listType == 3 then
    self.data.topicNewRequesting = state
  end
  if state then
    self:UpdateRequestTime(listType)
  end
end

function MiniWorksTopicModel:IsListRequesting(listType)
  if listType == 1 then
    return self.data.topicRecommendRequesting
  elseif listType == 2 then
    return self.data.topicHotRequesting
  elseif listType == 3 then
    return self.data.topicNewRequesting
  end
end

function MiniWorksTopicModel:SetTopCheckId(checkId)
  self.data.topCheckId = checkId
end

function MiniWorksTopicModel:GetTopCheckId()
  return self.data.topCheckId
end

function MiniWorksTopicModel:GetListItemHeight()
  return self.data.listItemHeight
end

function MiniWorksTopicModel:GetOnePageHeight()
  return self.data.onePageItemCount / 2 * self.data.listItemHeight
end

function MiniWorksTopicModel:GetListOnePageItemCount()
  return self.data.onePageItemCount
end

function MiniWorksTopicModel:GetListItemLimit()
  return self.data.listItemLimit
end

function MiniWorksTopicModel:CanListRefresh()
  local lastTimeStamp = self:GetRefreshListTimeStamp()
  lastTimeStamp = lastTimeStamp or 0
  local nowTimeStamp = os.time()
  if nowTimeStamp - lastTimeStamp > self:GetRefreshListCoolTime() then
    return true
  end
  return false
end

function MiniWorksTopicModel:SetRefreshListTimeStamp(timeStamp)
  if type(timeStamp) ~= "number" or timeStamp == 0 then
    return
  end
  self.data.refreshListLastTime = timeStamp
end

function MiniWorksTopicModel:GetRefreshListTimeStamp()
  return self.data.refreshListLastTime
end

function MiniWorksTopicModel:GetRefreshListCoolTime()
  return self.data.refreshListCoolTime
end

function MiniWorksTopicModel:RequestDataFromServer(listType, direction)
  if self:IsListRequesting(listType) then
    return false
  end
  self:SetListRequesting(true, listType)
  local pageIndex
  if direction == self.data.direction.BACKWARD then
    pageIndex = self:AddCurEndPage(listType)
  elseif direction == self.data.direction.FORWARD then
    pageIndex = self:SubCurStartPage(listType)
  end
  if pageIndex == nil then
    pageIndex = 1
  end
  direction = direction or self.data.direction.BACKWARD
  if direction ~= self.data.direction.BACKWARD and direction ~= self.data.direction.FORWARD then
    return false
  end
  self:UpdateRequestTime(listType)
  local orderId = -1
  if listType == 1 then
    orderId = 9
  elseif listType == 2 then
    orderId = 1
  elseif listType == 3 then
    orderId = 2
  end
  local url = mapservice.getserver() .. "/miniw/talk_topic?act=getTalkTopicList&order=" .. orderId .. "&page=" .. pageIndex
  url = UrlAddAuth(url)
  
  local function GetTopicListResp(ret, userdata)
    ShowLoadLoopFrame(false)
    local listTypeCb = userdata[1]
    local directionCb = userdata[2]
    local pageIndexCb = userdata[3]
    local isMoreTopic = true
    if type(ret) ~= "table" or #ret == 0 then
      isMoreTopic = false
      if directionCb == self.data.direction.BACKWARD then
        pageIndexCb = self:SubCurEndPage(listType)
      elseif directionCb == self.data.direction.FORWARD then
        pageIndexCb = self:AddCurStartPage(listType)
      end
      GetInst("UIManager"):GetCtrl("MiniWorksTopic"):RquestDataCallBack(listType, direction, isMoreTopic)
      return
    end
    if pageIndexCb == self:GetCurEndPage(listTypeCb) and #ret < self.data.onePageItemCount then
      local count = 0
      if listTypeCb == 1 then
        listCount = self:GetRecommendListCount()
      elseif listTypeCb == 2 then
        listCount = self:GetHotListCount()
      elseif listTypeCb == 3 then
        listCount = self:GetNewListCount()
      end
      local lastPageItemCount = listCount % self.data.onePageItemCount
      if 0 < lastPageItemCount then
        isMoreTopic = false
        self:DeleteLastPageItem(listTypeCb, lastPageItemCount)
      end
    end
    if listTypeCb == 1 then
      GetInst("MiniWorksTopicDataManager"):UpdateAttentionTopic(ret)
    end
    self:AddListData(listTypeCb, ret, directionCb)
    GetInst("UIManager"):GetCtrl("MiniWorksTopic"):RquestDataCallBack(listType, direction, isMoreTopic)
    if directionCb == self.data.direction.BACKWARD and #ret < self.data.onePageItemCount then
      pageIndexCb = self:SubCurEndPage(listType)
    end
  end
  
  ns_http.func.rpc(url, GetTopicListResp, {
    listType,
    direction,
    pageIndex
  }, nil, true)
  ShowLoadLoopFrame(true, "file:MiniWorksTopicDataManager -- func:RespGetTopicList")
  return true
end

function MiniWorksTopicModel:RequestMyPageData()
  self.data.topicMyCreateListData = {}
  local uin = AccountManager:getUin()
  for _, value in pairs(mapservice.selfMapInfoList) do
    local topic = value.topic
    if topic ~= nil and type(topic) == "table" then
      local isSelfTopic = false
      local nextPos = next(topic)
      if nextPos ~= nil and 0 < uin and type(topic[nextPos].uin) == "number" and uin == topic[nextPos].uin then
        isSelfTopic = true
      end
      if nextPos ~= nil and type(topic[nextPos].state) == "number" and topic[nextPos].state == 10 then
        isSelfTopic = true
      end
      if topic and isSelfTopic then
        table.insert(self.data.topicMyCreateListData, value)
      end
    end
  end
  
  local function myCreateListSortByTime(src, des)
    return src.create_time > des.create_time
  end
  
  table.sort(self.data.topicMyCreateListData, myCreateListSortByTime)
  self.data.topicAttentionListData = GetInst("MiniWorksTopicDataManager"):GetAttentionTopic()
  GetInst("UIManager"):GetCtrl("MiniWorksTopic"):RquestMyPageDataCallBack()
end

function MiniWorksTopicModel:GetCurStartPage(listType)
  if listType == 1 then
    return self.data.topicRecommendStartPageIndex
  elseif listType == 2 then
    return self.data.topicHotStartPageIndex
  elseif listType == 3 then
    return self.data.topicNewStartPageIndex
  end
  return -1
end

function MiniWorksTopicModel:GetCurEndPage(listType)
  if listType == 1 then
    return self.data.topicRecommendEndPageIndex
  elseif listType == 2 then
    return self.data.topicHotEndPageIndex
  elseif listType == 3 then
    return self.data.topicNewEndPageIndex
  end
  return -1
end

function MiniWorksTopicModel:SetCurStartPage(listType, startPage)
  if listType == 1 then
    self.data.topicRecommendStartPageIndex = startPage
  elseif listType == 2 then
    self.data.topicHotStartPageIndex = startPage
  elseif listType == 3 then
    self.data.topicNewStartPageIndex = startPage
  end
end

function MiniWorksTopicModel:SetCurEndPage(listType, endPage)
  if listType == 1 then
    self.data.topicRecommendEndPageIndex = endPage
  elseif listType == 2 then
    self.data.topicHotEndPageIndex = endPage
  elseif listType == 3 then
    self.data.topicNewEndPageIndex = endPage
  end
end

function MiniWorksTopicModel:SubCurStartPage(listType)
  if listType == 1 then
    self.data.topicRecommendStartPageIndex = self.data.topicRecommendStartPageIndex - 1
    return self.data.topicRecommendStartPageIndex
  elseif listType == 2 then
    self.data.topicHotStartPageIndex = self.data.topicHotStartPageIndex - 1
    return self.data.topicHotStartPageIndex
  elseif listType == 3 then
    self.data.topicNewStartPageIndex = self.data.topicNewStartPageIndex - 1
    return self.data.topicNewStartPageIndex
  end
  return nil
end

function MiniWorksTopicModel:AddCurStartPage(listType)
  if listType == 1 then
    self.data.topicRecommendStartPageIndex = self.data.topicRecommendStartPageIndex + 1
    return self.data.topicRecommendStartPageIndex
  elseif listType == 2 then
    self.data.topicHotStartPageIndex = self.data.topicHotStartPageIndex + 1
    return self.data.topicHotStartPageIndex
  elseif listType == 3 then
    self.data.topicNewStartPageIndex = self.data.topicNewStartPageIndex + 1
    return self.data.topicNewStartPageIndex
  end
  return nil
end

function MiniWorksTopicModel:AddCurEndPage(listType)
  if listType == 1 then
    self.data.topicRecommendEndPageIndex = self.data.topicRecommendEndPageIndex + 1
    return self.data.topicRecommendEndPageIndex
  elseif listType == 2 then
    self.data.topicHotEndPageIndex = self.data.topicHotEndPageIndex + 1
    return self.data.topicHotEndPageIndex
  elseif listType == 3 then
    self.data.topicNewEndPageIndex = self.data.topicNewEndPageIndex + 1
    return self.data.topicNewEndPageIndex
  end
  return nil
end

function MiniWorksTopicModel:SubCurEndPage(listType)
  if listType == 1 then
    self.data.topicRecommendEndPageIndex = self.data.topicRecommendEndPageIndex - 1
    return self.data.topicRecommendEndPageIndex
  elseif listType == 2 then
    self.data.topicHotEndPageIndex = self.data.topicHotEndPageIndex - 1
    return self.data.topicHotEndPageIndex
  elseif listType == 3 then
    self.data.topicNewEndPageIndex = self.data.topicNewEndPageIndex - 1
    return self.data.topicNewEndPageIndex
  end
  return nil
end

function MiniWorksTopicModel:GetTopCheckList()
  return self.data.topCheckTitleList
end

function MiniWorksTopicModel:GetTopCheckListCount()
  return #self.data.topCheckTitleList
end

function MiniWorksTopicModel:DeleteData(listType, direction)
  local isDeleteData = false
  local listData
  if listType == 1 then
    listData = self.data.topicRecommendListData
  elseif listType == 2 then
    listData = self.data.topicHotListData
  elseif listType == 3 then
    listData = self.data.topicNewListData
  end
  if not listData then
    return isDeleteData
  end
  if #listData >= self.data.listItemLimit then
    isDeleteData = true
  end
  if direction == self.data.direction.BACKWARD and isDeleteData then
    for index = 1, self.data.onePageItemCount do
      table.remove(listData, 1)
    end
    self:AddCurStartPage(listType)
  elseif direction == self.data.direction.FORWARD and isDeleteData then
    local remain = #listData % self.data.onePageItemCount
    local deleteCount = remain + self.data.onePageItemCount
    for index = 1, deleteCount do
      table.remove(listData, #listData)
    end
    if 0 < remain then
      self:SubCurEndPage(listType)
    end
    self:SubCurEndPage(listType)
  end
  return isDeleteData
end

function MiniWorksTopicModel:DeleteLastPageItem(listType, deleteCount)
  if type(deleteCount) ~= "number" or deleteCount == 0 or type(listType) ~= "number" or listType < 1 or 3 < listType then
    return false
  end
  if listType == 1 then
    if deleteCount <= #self.data.topicRecommendListData then
      for index = 1, deleteCount do
        table.remove(self.data.topicRecommendListData, #self.data.topicRecommendListData)
      end
    end
  elseif listType == 2 then
    if deleteCount <= #self.data.topicHotListData then
      for index = 1, deleteCount do
        table.remove(self.data.topicHotListData, #self.data.topicHotListData)
      end
    end
  elseif listType == 3 and deleteCount <= #self.data.topicNewListData then
    for index = 1, deleteCount do
      table.remove(self.data.topicNewListData, #self.data.topicNewListData)
    end
  end
  return true
end

function MiniWorksTopicModel:AddListData(listType, newListData, direction)
  if type(newListData) ~= "table" or #newListData <= 0 then
    return false
  end
  local listData
  if listType == 1 then
    listData = self.data.topicRecommendListData
  elseif listType == 2 then
    listData = self.data.topicHotListData
  elseif listType == 3 then
    listData = self.data.topicNewListData
  end
  if not listData then
    return
  end
  if direction == self.data.direction.BACKWARD then
    for _, listItem in ipairs(newListData) do
      table.insert(listData, listItem)
    end
  elseif direction == self.data.direction.FORWARD then
    for index = #newListData, 1, -1 do
      local listItem = newListData[index]
      table.insert(listData, 1, listItem)
    end
  end
  return true
end

function MiniWorksTopicModel:GetRecommendListCount()
  if type(self.data.topicRecommendListData) ~= "table" then
    return 0
  end
  return #self.data.topicRecommendListData
end

function MiniWorksTopicModel:GetRecommendListItemByIndex(index)
  if type(self.data.topicRecommendListData) ~= "table" then
    return nil
  end
  if index < 1 or index > #self.data.topicRecommendListData then
    return nil
  end
  return self.data.topicRecommendListData[index]
end

function MiniWorksTopicModel:GetHotListCount()
  if type(self.data.topicHotListData) ~= "table" then
    return 0
  end
  return #self.data.topicHotListData
end

function MiniWorksTopicModel:GetHotListItemByIndex(index)
  if type(self.data.topicHotListData) ~= "table" then
    return nil
  end
  if index < 1 or index > #self.data.topicHotListData then
    return nil
  end
  return self.data.topicHotListData[index]
end

function MiniWorksTopicModel:GetNewListCount()
  if type(self.data.topicNewListData) ~= "table" then
    return 0
  end
  return #self.data.topicNewListData
end

function MiniWorksTopicModel:GetNewListItemByIndex(index)
  if type(self.data.topicNewListData) ~= "table" then
    return nil
  end
  if index < 1 or index > #self.data.topicNewListData then
    return nil
  end
  return self.data.topicNewListData[index]
end

function MiniWorksTopicModel:GetMyCreateListCount()
  if type(self.data.topicMyCreateListData) ~= "table" then
    return 0
  end
  return #self.data.topicMyCreateListData
end

function MiniWorksTopicModel:GetMyCreateListItemByIndex(index)
  if type(self.data.topicMyCreateListData) ~= "table" then
    return nil
  end
  if index < 1 or index > #self.data.topicMyCreateListData then
    return nil
  end
  return self.data.topicMyCreateListData[index]
end

function MiniWorksTopicModel:GetAttentionListCount()
  if type(self.data.topicAttentionListData) ~= "table" then
    return 0
  end
  return #self.data.topicAttentionListData
end

function MiniWorksTopicModel:GetAttentionListItemByIndex(index)
  if type(self.data.topicAttentionListData) ~= "table" then
    return nil
  end
  if index < 1 or index > #self.data.topicAttentionListData then
    return nil
  end
  return self.data.topicAttentionListData[index]
end

function MiniWorksTopicModel:SetIncomingParam(param)
  self.data.incomingParam = param
end

function MiniWorksTopicModel:GetIncomingParam()
  return self.data.incomingParam
end
