local UnactiveCloudArchiveView = Class("UnactiveCloudArchiveView", ClassList.UIBaseView)

function UnactiveCloudArchiveView:Create(param)
  return ClassList.UnactiveCloudArchiveView.new(param)
end

function UnactiveCloudArchiveView:Init(param)
  self.root:makeFullScreen()
end

function UnactiveCloudArchiveView:GetHandleNodes()
  self.widgets = {}
  self.widgets.closeBtn = self.root:getChildByPath("btn_close")
  self.widgets.describeText = self.root:getChildByPath("des")
  self.widgets.confirmBtn = self.root:getChildByPath("ConfirmBtn")
  self.widgets.confirmBtnText = self.root:getChildByPath("ConfirmBtn.n1")
  self.widgets.cloudArchiveList = self.root:getChild("CloudArchiveList")
  self.widgets.describeText:setText(GetS(55176))
  self.widgets.confirmBtnText:setText(GetS(70581))
end

function UnactiveCloudArchiveView:UpdateCell(item, idx, dataList, clickFn)
  DebugCloudArchiveLog("UnactiveCloudArchiveView:UpdateCell", idx)
  local cellData = dataList[idx]
  if not cellData then
    DebugCloudArchiveLog("UpdateCell fail, data is null")
    return
  end
  local cellBg = item:getChild("cellBg")
  local mapImg = item:getChild("cover")
  local mapName = item:getChild("mapName")
  local mapDesc = item:getChild("mapDesc")
  local mapStat = item:getChild("mapStat")
  local selectBtn = item:getChild("selectBtn")
  local roomName = cellData.room_name or cellData.origin_name
  mapName:setText(tostring(roomName))
  local countStr = GetS(55177) .. ":" .. (cellData.player_count and tostring(cellData.player_count) or "0")
  mapDesc:setText(countStr)
  mapStat:setText(GetS(55172))
  
  local function clickSelect(d1, d2)
    DebugCloudArchiveLog("cell clickSelect", cellData.room_name)
    local isSelect = selectBtn:isSelected()
    selectBtn:setSelected(not isSelect)
    isSelect = not isSelect
    if clickFn then
      clickFn(idx, cellData, isSelect)
    end
  end
  
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  MiniUIEventDispatcher:addEventListener(cellBg, UIEventType_Click, clickSelect)
end

function UnactiveCloudArchiveView:UpdateCellMapImage(item, idx, dataList, imgPath)
  if not tolua.isnull(item) then
    local mapImg = item:getChild("cover")
    if mapImg then
      mapImg:setIcon(imgPath)
    end
  end
end

function UnactiveCloudArchiveView:SetArchiveNum(num)
  self.widgets.cloudArchiveList:setNumItems(num)
end

function UnactiveCloudArchiveView:SetTitle(titleName)
  self.widgets.title:setText(titleName)
end
