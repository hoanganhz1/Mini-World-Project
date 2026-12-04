local ResourceShopTopicCtrl = Class("ResourceShopTopicCtrl", ClassList.UIBaseCtrl)

function ResourceShopTopicCtrl:Create(param)
  return ClassList.ResourceShopTopicCtrl.new(param)
end

function ResourceShopTopicCtrl:Init(param)
  self.define.listdata = {}
end

function ResourceShopTopicCtrl:Start()
  local function callbackItemClick(index)
    self:RankItemClickCallBack(index)
  end
  
  local param = {
    callbackItemClick = callbackItemClick,
    DropBtnUI = "ResourceShopTopicRankBtn",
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

function ResourceShopTopicCtrl:Refresh()
end

function ResourceShopTopicCtrl:Show()
  GetInst("ResourceService"):ReqTopicList(function()
    self:ShowTopic(self.model:GetTopicType(), self.model:GetSelectTopicIdx(), self.model:GetTopicData())
  end)
end

function ResourceShopTopicCtrl:Hide()
  GetInst("ResourceService"):ClearAllThumbnailTask()
end

function ResourceShopTopicCtrl:Reset()
end

function ResourceShopTopicCtrl:ShowTopic(topictype, select)
  local function ShowTopicCallBack(topictype, select)
    self.model:SetTopicType(topictype)
    
    self.view:ShowTopic(topictype, select, self.model:GetTopicData())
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

function ResourceShopTopicCtrl:ManageEmptyIds(emptyids)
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

function ResourceShopTopicCtrl:GetIndexByThemeID(themeid)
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

function ResourceShopTopicCtrl:ShowTopicByThemeID(themeid)
  GetInst("ResourceService"):ClearAllThumbnailTask()
  local index = self:GetIndexByThemeID(themeid)
  if 0 < index then
    self.model:SetSelectTopicIdx(index)
    self:ShowTopic(1, index, self.model:GetTopicData())
  end
end

function ResourceShopTopicCtrl:RankBtnClicked()
  local rankIdx = self.model:GetRankAndSortIdx()
  GetInst("CommDropDownListCtrl"):Open("ResourceShopTopicRankBtn", rankIdx)
end

function ResourceShopTopicCtrl:BackBtnClicked()
  self:ShowTopic(0, 0, self.model:GetTopicData())
end

function ResourceShopTopicCtrl:RankItemClickCallBack(index)
  self.model:SetRankAndSortIdx(index)
  self:ShowTopic(0, 0, self.model:GetTopicData())
end

function ResourceShopTopicCtrl:ResourceShopTopicItemClicked()
  local idx = this:GetParentFrame():GetClientUserData(0)
  self.model:SetSelectTopicIdx(idx)
  self:ShowTopic(1, idx, self.model:GetTopicData())
end

function ResourceShopTopicCtrl:GetItemParam(index)
  local datalist = self.model:GetTopicData(true)
  return {
    id = datalist[index]
  }
end

function ResourceShopTopicCtrl:GetListItemBySkuId(skuid)
  local datalist = self.model:GetTopicData(true)
  for i = 1, #datalist do
    if skuid == datalist[i] then
      return self.view:GetDetailListView():cellAtIndex(i - 1)
    end
  end
  return nil
end

function ResourceShopTopicCtrl:DeleteItem(itemId)
  if self.model:GetTopicType() == 1 then
    self:ShowTopic(1, self.model:GetSelectTopicIdx(), self.model:GetTopicData())
  end
end

function ResourceShopTopicCtrl:UpdateCellInfo(tableview, idx)
  local isDetailList = string.find(tableview:GetName(), "DetailFrame")
  local cell, uiidx = tableview:dequeueCell(0)
  if not cell then
    if isDetailList then
      cell = UIFrameMgr:CreateFrameByTemplate("Button", "ResourceShopTopicDetailFrameListItem" .. uiidx, "ResourceShopItemBtn", "ResourceShopTopicDetailFrameList")
    else
      cell = UIFrameMgr:CreateFrameByTemplate("Frame", "ResourceShopTopicListItem" .. uiidx, "ResourceShopTopicItemTemplate", "ResourceShopTopicList")
    end
  else
    cell:Show()
  end
  local index = idx + 1
  local datalist = self.model:GetTopicData(isDetailList)
  if isDetailList then
    GetInst("UIManager"):GetCtrl("ResourceShop"):RefreshItem(cell, {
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

function ResourceShopTopicCtrl:GetCellCount(tableview)
  local isDetailList = string.find(tableview:GetName(), "DetailFrame")
  return #self.model:GetTopicData(isDetailList)
end

function ResourceShopTopicCtrl:GetCellSize(tableview, idx)
  local isDetailList, colidx = string.find(tableview:GetName(), "DetailFrame"), 0
  local width = self.view:GetListRealSizeWidth(isDetailList)
  local offset_x = math.floor((width - 1056) / 2)
  if isDetailList then
    colidx = math.mod(idx, 6)
    return offset_x + 177 * colidx, 10, 174, 253
  else
    colidx = math.mod(idx, 4)
    return offset_x + 266 * colidx, 10, 252, 140
  end
end

function ResourceShopTopicCtrl:RecycleCell(cell)
  if not cell then
    return
  end
  cell:Hide()
end
