local MaterialLibTopicCtrl = Class("MaterialLibTopicCtrl", ClassList.UIBaseCtrl)

function MaterialLibTopicCtrl:Create(param)
  return ClassList.MaterialLibTopicCtrl.new(param)
end

function MaterialLibTopicCtrl:Init(param)
  self.define.listdata = {}
end

function MaterialLibTopicCtrl:Start()
  local function callbackItemClick(index)
    self:RankItemClickCallBack(index)
  end
  
  local param = {
    callbackItemClick = callbackItemClick,
    DropBtnUI = "MaterialLibTopicRankBtn",
    list = {
      GetS(16240),
      GetS(16241),
      GetS(33178)
    }
  }
  if not ResourceCenterPluginPackageSwitch() then
    param.list = {
      GetS(16240),
      GetS(16241)
    }
  end
  GetInst("CommDropDownListCtrl"):Register(param)
  GetInst("ResourceService"):ReqTopicList(function()
    self:ShowTopic(0, 0, self.model:GetTopicData())
  end)
end

function MaterialLibTopicCtrl:Refresh()
  self:Show()
  standReportEvent("5", "MINI_CREATIONCENTER_SUBJECT_1", "-", "view")
end

function MaterialLibTopicCtrl:Show()
  GetInst("ResourceService"):ReqTopicList(function()
    self:ShowTopic(self.model:GetTopicType(), self.model:GetSelectTopicIdx(), self.model:GetTopicData())
  end)
end

function MaterialLibTopicCtrl:Hide()
  GetInst("ResourceService"):ClearAllThumbnailTask()
  self:BackBtnClicked()
end

function MaterialLibTopicCtrl:Reset()
end

function MaterialLibTopicCtrl:ShowTopic(topictype, select)
  local function ShowTopicCallBack(topictype, select)
    self.model:SetTopicType(topictype)
    
    self.view:ShowTopic(topictype, select, self.model:GetTopicData())
    if topictype == 1 then
      local data = self.model:GetTopicData()
      local id = data[select] and data[select].id or ""
      standReportEvent("5", "MINI_CREATIONCENTER_SUBJECT_2", "-", "view", {standby2 = id})
    end
  end
  
  if topictype == 0 then
    ShowTopicCallBack(topictype, select)
  else
    local datalist = self.model:GetTopicData(true)
    GetInst("ResourceService"):ReqResShopSkuInfo(datalist, function(skulist, data)
      self:ManageEmptyIds(data.emptyids)
      ShowTopicCallBack(data.topictype, data.select)
    end, {
      topictype = topictype,
      select = select,
      clearemptyids = true
    })
  end
end

function MaterialLibTopicCtrl:ManageEmptyIds(emptyids)
  if type(emptyids) ~= "table" then
    return
  end
  local datalist = self.model:GetTopicData(true)
  for i = #datalist, 1, -1 do
    if emptyids[datalist[i]] then
      table.remove(datalist, i)
    end
  end
end

function MaterialLibTopicCtrl:GetIndexByThemeID(themeid)
  local datalist = self.model:GetTopicData()
  if datalist then
    for i = 1, #datalist do
      if themeid == datalist[i].id then
        return i
      end
    end
  end
  return 0
end

function MaterialLibTopicCtrl:ShowTopicByThemeID(themeid)
  GetInst("ResourceService"):ClearAllThumbnailTask()
  local index = self:GetIndexByThemeID(themeid)
  if 0 < index then
    self.model:SetSelectTopicIdx(index)
    self:ShowTopic(1, index, self.model:GetTopicData())
  end
end

function MaterialLibTopicCtrl:RankBtnClicked()
  local rankIdx = self.model:GetRankAndSortIdx()
  GetInst("CommDropDownListCtrl"):Open("MaterialLibTopicRankBtn", rankIdx)
end

function MaterialLibTopicCtrl:BackBtnClicked()
  local idx = self.model:GetSelectTopicIdx()
  local data = self.model:GetTopicData()
  local id = ""
  if idx and data and data[idx] then
    id = data[idx].id
  end
  standReportEvent("5", "MINI_CREATIONCENTER_SUBJECT_2", "Back", "click", {standby2 = id})
  self:ShowTopic(0, 0, self.model:GetTopicData())
end

function MaterialLibTopicCtrl:RankItemClickCallBack(index)
  self.model:SetRankAndSortIdx(index)
  self:ShowTopic(0, 0, self.model:GetTopicData())
end

function MaterialLibTopicCtrl:MaterialLibTopicItemClicked()
  local idx = this:GetParentFrame():GetClientUserData(0)
  self.model:SetSelectTopicIdx(idx)
  self:ShowTopic(1, idx, self.model:GetTopicData())
  local exData = {
    cid = tostring(G_GetFromMapid())
  }
  standReportEvent("5", "MINI_CREATIONCENTER_SUBJECT_1", "SubjectCard", "click", exData)
end

function MaterialLibTopicCtrl:GetItemParam(index)
  local datalist = self.model:GetTopicData(true)
  return {
    id = datalist[index]
  }
end

function MaterialLibTopicCtrl:GetListItemBySkuId(skuid)
  local datalist = self.model:GetTopicData(true)
  for i = 1, #datalist do
    if skuid == datalist[i] then
      return self.view:GetDetailListView():cellAtIndex(i - 1)
    end
  end
  return nil
end

function MaterialLibTopicCtrl:DeleteItem(itemId)
  if self.model:GetTopicType() == 1 then
    self:ShowTopic(1, self.model:GetSelectTopicIdx(), self.model:GetTopicData())
  end
end

function MaterialLibTopicCtrl:UpdateCellInfo(tableview, idx)
  local isDetailList = string.find(tableview:GetName(), "DetailFrame")
  local cell, uiidx = tableview:dequeueCell(0)
  if not cell then
    if isDetailList then
      cell = UIFrameMgr:CreateFrameByTemplate("Button", "MaterialLibTopicDetailFrameListItem" .. uiidx, "MaterialLibItemBtn", "MaterialLibTopicDetailFrameList")
    else
      cell = UIFrameMgr:CreateFrameByTemplate("Frame", "MaterialLibTopicListItem" .. uiidx, "MaterialLibTopicItemTemplate", "MaterialLibTopicList")
    end
  else
    cell:Show()
  end
  local index = idx + 1
  local datalist = self.model:GetTopicData(isDetailList)
  if isDetailList then
    GetInst("UIManager"):GetCtrl("MaterialLib"):RefreshItem(cell, {
      id = datalist[index],
      index = index,
      list = self.view:GetDetailListView()
    })
  else
    self.view:SetTopicInfo(cell:GetName(), datalist[index], idx)
    cell:SetClientUserData(0, index)
  end
  return cell
end

function MaterialLibTopicCtrl:GetCellCount(tableview)
  local isDetailList = string.find(tableview:GetName(), "DetailFrame")
  return #self.model:GetTopicData(isDetailList)
end

function MaterialLibTopicCtrl:GetCellSize(tableview, idx)
  local isDetailList, colidx = string.find(tableview:GetName(), "DetailFrame"), 0
  local width = self.view:GetListRealSizeWidth(isDetailList)
  local w = isDetailList and 1240 or 1056
  local offset_x = math.floor((width - w) / 2)
  if isDetailList then
    colidx = math.mod(idx, 7)
    return offset_x + 177 * colidx, 10, 174, 253
  else
    colidx = math.mod(idx, 4)
    return offset_x + 266 * colidx, 10, 252, 140
  end
end

function MaterialLibTopicCtrl:RecycleCell(cell)
  if not cell then
    return
  end
  cell:Hide()
end

function MaterialLibTopicList_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("MaterialLibTopic"):UpdateCellInfo(tableView, index)
end

function MaterialLibTopicList_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("MaterialLibTopic"):GetCellCount(tableView)
end

function MaterialLibTopicList_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("MaterialLibTopic"):GetCellSize(tableView, index)
end

function MaterialLibTopicList_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("MaterialLibTopic"):RecycleCell(cell)
end
