local MiniWorksTopicDetailView = Class("MiniWorksTopicDetailView", ClassList.UIBaseView)

function MiniWorksTopicDetailView:Create(param)
  return ClassList.MiniWorksTopicDetailView.new(param)
end

function MiniWorksTopicDetailView:Init()
  self.widget = {}
  self.widget.name = self:GetChild("TitleName")
  self.widget.name:SetText(GetS(25247))
  self.widget.pic = self:GetChild("LeftPic")
  self.widget.topicTitle = self:GetChild("LeftTopicTitle")
  self.widget.down = self:GetChild("LeftDownTip")
  self.widget.count = self:GetChild("LeftCountTip")
  self.widget.followBtn = self:GetChild("LeftFollowBtn")
  self.widget.followedBtn = self:GetChild("LeftFollowedBtn")
  self.widget.mapList = self:GetChild("RightMapList")
  self.widget.mapListPlane = self:GetChild("RightMapListPlane")
  self.widget.sortTitle = self:GetChild("RightSortTitle")
  self.widget.sortBtn = self:GetChild("RightSortBtn")
end

function MiniWorksTopicDetailView:RefreshUILeft(topicInfo)
  local flag = GetInst("TempMapInterface"):GetTopicFlag()
  self.widget.topicTitle:SetText(flag .. " " .. topicInfo.content .. " " .. flag)
  self:ShowDownCount(self.widget.down, topicInfo.download_count)
  self.widget.count:SetText(topicInfo.map_count)
  local b_attention = GetInst("MiniWorksTopicDataManager"):IsAttentionTopic(topicInfo.id)
  self:RefreshFollowBtn(b_attention)
  self:RefreshTopicPic(self.widget.pic, topicInfo.thumb_url)
end

function MiniWorksTopicDetailView:RefreshUI(topicInfo, mapList, sortType, refeshArea)
  self:InitDropDown(sortType)
  self:RefreshMapList(mapList, topicInfo, refeshArea)
end

function MiniWorksTopicDetailView:RefreshTopicPic(picIcon, url)
  if url == nil or url == "" then
    picIcon:SetTexture("ui/mobile/texture0/bigtex/img_map_graychart.png")
    return
  end
  local tmpPath = g_download_root .. "topic_" .. ns_advert.func.trimUrlFile(url) .. ".tmp"
  local szFilepath = g_download_root .. "topic_" .. ns_advert.func.trimUrlFile(url) .. "_"
  if gFunc_isFileExist(szFilepath) then
    picIcon:ReleaseTexture(szFilepath)
    picIcon:SetTexture(szFilepath)
  end
end

function MiniWorksTopicDetailView:RefreshFollowBtn(b_attention)
  if b_attention then
    self.widget.followBtn:Hide()
    self.widget.followedBtn:Show()
  else
    self.widget.followBtn:Show()
    self.widget.followedBtn:Hide()
  end
end

function MiniWorksTopicDetailView:RefreshMapList(mapList, topicInfo, refeshArea)
  local row = #(mapList or {})
  if 0 < row then
    row = math.ceil(row / 2)
  end
  local listWidth = self.widget.mapList:GetRealWidth2()
  local listHeight = self.widget.mapList:GetRealHeight2()
  self.widget.mapList:initData(listWidth, listHeight, row, 2, refeshArea)
end

function MiniWorksTopicDetailView:ResetMapList()
  local listWidth = self.widget.mapList:GetRealWidth2()
  local listHeight = self.widget.mapList:GetRealHeight2()
  self.widget.mapList:initData(listWidth, listHeight, 1, 2, false)
end

function MiniWorksTopicDetailView:RefreshItem(item, mapData, topicInfo)
  local Pic = getglobal(item:GetName() .. "Pic")
  local PicExp = getglobal(item:GetName() .. "PicExplain")
  GetMapThumbnail(mapData, Pic:GetName())
  local MapName = getglobal(item:GetName() .. "MapName")
  MapName:SetText(ReplaceFilterString(mapData.name))
  local AuthorName = getglobal(item:GetName() .. "AuthorName")
  G_VipNamePreFixEntrency(AuthorName, mapData.author_uin, mapData.author_name)
  local DownCount = getglobal(item:GetName() .. "DownCount")
  if mapData.download_count then
    self:ShowDownCount(DownCount, mapData.download_count)
  end
  local Time = getglobal(item:GetName() .. "Time")
  self:ShowUnixTime(Time, mapData.create_time)
  local MapTypeName = getglobal(item:GetName() .. "MapTypeName")
  local gameLabel = tonumber(mapData.label) or 0
  self:UpdateMapTagType(MapTypeName, gameLabel, mapData.worldtype)
  local TopicTitle = getglobal(item:GetName() .. "TopicTitle")
  local flag = GetInst("TempMapInterface"):GetTopicFlag()
  TopicTitle:SetText(flag .. " " .. topicInfo.content .. " " .. flag)
end

function MiniWorksTopicDetailView:ShowDownCount(node, download_num)
  if 1000 < download_num then
    node:SetText(string.format("%0.1f", download_num / 1000) .. "K")
  elseif 10000 < download_num then
    node:SetText(string.format("%0.1f", download_num / 10000) .. GetS(3841))
  else
    node:SetText(tostring(download_num))
  end
end

function MiniWorksTopicDetailView:ShowUnixTime(node, shareVersion)
  local str = os.date("%Y-%m-%d", shareVersion)
  node:SetText(str)
end

function MiniWorksTopicDetailView:InitDropDown(sortType)
  for i = 1, 3 do
    local filterText = getglobal("MiniWorksTopicDetail_DropDownType" .. i .. "Font")
    local check = getglobal("MiniWorksTopicDetail_DropDownType" .. i .. "Checked")
    filterText:SetText(self.define.orderNames[i])
    if sortType == i then
      check:Show()
    else
      check:Hide()
    end
  end
end

function MiniWorksTopicDetailView:ShowSortDropDown(sortType)
  self.widget.mapList:setDealMsg(false)
  getglobal("MiniWorksTopicDetail_DropDown"):Show()
  self:InitDropDown(sortType)
end

function MiniWorksTopicDetailView:HideSortDropDown()
  self.widget.mapList:setDealMsg(true)
  getglobal("MiniWorksTopicDetail_DropDown"):Hide()
end

function MiniWorksTopicDetailView:UpdateSortTitle(sortType)
  if self.define.orderNames[sortType] then
    self.widget.sortTitle:SetText(self.define.orderNames[sortType])
  end
end

function MiniWorksTopicDetailView:UpdateMapTagType(node, gameLabel, worldtype)
  if gameLabel == 0 then
    gameLabel = GetLabel2Owtype(worldtype)
  end
  self:SetRoomTag(node, gameLabel)
end

function MiniWorksTopicDetailView:SetRoomTag(node, index)
  GetInst("MapKindMgr"):ShowKind(index, 1, 1, nil, node, nil, nil)
end

function MiniWorksTopicDetailRightMapList_tableCellAtIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MiniWorksTopicDetail"):tableCellAtIndex(tableView, idx)
end

function MiniWorksTopicDetailRightMapList_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("MiniWorksTopicDetail"):numberOfCellsInTableView(tableView)
end

function MiniWorksTopicDetailRightMapList_tableCellSizeForIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MiniWorksTopicDetail"):tableCellSizeForIndex(tableView, idx)
end

function MiniWorksTopicDetailRightMapList_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("MiniWorksTopicDetail"):tableCellWillRecycle(tableView, cell)
end

function MiniWorksTopicDetailView:UpdateCell(tableView, idx, mapInfo, topicInfo)
  local typeName = "Button"
  local tableViewName = self.widget.mapList:GetName()
  local templateName = "MiniWorksTopicDetailItemTemplate"
  local cell, uiidx = tableView:dequeueCell(0, templateName)
  if not cell then
    local cell_name = tableViewName .. "Item" .. uiidx
    cell = UIFrameMgr:CreateFrameByTemplate(typeName, cell_name, templateName, tableViewName)
  end
  cell:Show()
  self:RefreshItem(cell, mapInfo, topicInfo)
  local str = tostring(mapInfo.owid)
  cell:SetClientID(idx)
  return cell
end

function MiniWorksTopicDetailView:UpdateCellUI(cell)
end
