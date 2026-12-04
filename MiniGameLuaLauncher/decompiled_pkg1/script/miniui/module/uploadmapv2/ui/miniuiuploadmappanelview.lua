local MiniUIUploadMapPanelView = Class("MiniUIUploadMapPanelView")

function MiniUIUploadMapPanelView:IsAllowClick()
  local current = os.time()
  if self.clickTime and current <= self.clickTime + 1 then
    ShowGameTips(GetS(170129))
    return false
  end
  self.clickTime = current
  return true
end

function MiniUIUploadMapPanelView:init()
  self.clickTime = nil
  if not self.rootNode then
    return
  end
  self.img_emptyBg = self.rootNode:getChildByPath("n23")
  self.img_emptyBg:setURL("ui/mobile/texture2/bigtex/img_noroom.png")
  self.btn_addAllMap = self.rootNode:getChildByPath("btn_addallmaps")
  self.btn_close = self.rootNode:getChildByPath("btn_close")
  self.list_map = self.rootNode:getChildByPath("list_map")
  self:registerEventCallbacks()
  self.taskCellDict = {}
  self.controller_full = self.rootNode:getController("isNotEmpty")
end

function MiniUIUploadMapPanelView:onShow(_param)
  local needUploadMapList = _param.needUploadMapList or {}
  local isNotEmpty = false
  if needUploadMapList then
    for i, v in ipairs(needUploadMapList) do
      self:addUploadCell(v.worldId)
    end
    if 0 < #needUploadMapList then
      isNotEmpty = true
    end
  end
  self.controller_full:setSelectedIndex(isNotEmpty and 1 or 0)
end

function MiniUIUploadMapPanelView:addUploadCell(worldId)
  local worldDesc = AccountManager:findWorldDesc(worldId)
  if not worldDesc then
    return
  end
  local cell = self.list_map:addItemFromPool("ui://uploadmapv2/main_map")
  cell:setName("cell_" .. tostring(worldId))
  cell.worldId = worldId
  local text_worldName = cell:getChild("n0")
  text_worldName:setText(worldDesc.worldname)
  cell.process = cell:getChild("n1")
  cell.process:setValue(worldDesc.openpushprocess)
  cell.controller_status = cell:getController("c1")
  cell.controller_status:setSelectedIndex(0)
  cell.btn_start = cell:getChild("n8")
  GetInst("MiniUIEventDispatcher"):addEventListener(cell.btn_start, UIEventType_Click, function(obj, context)
    if not self:IsAllowClick() then
      return
    end
    if self.owner.onStartUpload then
      self.owner:onStartUpload(worldId)
    end
  end)
  cell.btn_pause = cell:getChild("n9")
  GetInst("MiniUIEventDispatcher"):addEventListener(cell.btn_pause, UIEventType_Click, function(obj, context)
    if not self:IsAllowClick() then
      return
    end
    if self.owner.onPauseUpload then
      self.owner:onPauseUpload(worldId)
    end
  end)
  cell.btn_cancel = cell:getChild("n11")
  GetInst("MiniUIEventDispatcher"):addEventListener(cell.btn_cancel, UIEventType_Click, function(obj, context)
    if not self:IsAllowClick() then
      return
    end
    if self.owner.onCancelUpload then
      self.owner:onCancelUpload(worldId)
    end
  end)
  self.taskCellDict[worldId] = cell
  self.owner:addUIData(worldId)
  return cell
end

function MiniUIUploadMapPanelView:registerEventCallbacks()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_addAllMap, UIEventType_Click, function(obj, context)
    if self.owner.onAddUnUploadMaps then
      self.owner:onAddUnUploadMaps()
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_close, UIEventType_Click, function(obj, context)
    if self.owner.onClosePanel then
      self.owner:onClosePanel()
    end
  end)
end

function MiniUIUploadMapPanelView:clearData()
end

function MiniUIUploadMapPanelView:getCellWithWorldId(_worldId)
  return self.taskCellDict[_worldId]
end

function MiniUIUploadMapPanelView:updateDisplay(_displayData)
  local worldId = _displayData.worldId
  local worldDesc = AccountManager:findWorldDesc(worldId)
  if not worldDesc then
    return
  end
  if worldDesc.iCloudArchive and worldDesc.iCloudArchive == 1 then
    return
  end
  local cell = self:getCellWithWorldId(worldId)
  if not cell and _displayData.status ~= EUploadMapStatus.Remove then
    cell = self:addUploadCell(worldId)
    self.controller_full:setSelectedIndex(1)
  end
  if _displayData.status == EUploadMapStatus.Ready then
    cell.controller_status:setSelectedIndex(0)
  elseif _displayData.status == EUploadMapStatus.Upload then
    cell.controller_status:setSelectedIndex(1)
    cell.process:setValue(_displayData.process or 0)
  elseif _displayData.status == EUploadMapStatus.Finish then
    self.list_map:removeChild(cell)
    self.taskCellDict[worldId] = nil
    self.owner:removeUIData(worldId)
  elseif _displayData.status == EUploadMapStatus.Cancel then
    self.list_map:removeChild(cell)
    self.taskCellDict[worldId] = nil
    self.owner:removeUIData(worldId)
  elseif _displayData.status == EUploadMapStatus.Pause then
    cell.controller_status:setSelectedIndex(0)
    cell.process:setValue(_displayData.process or 0)
  end
  if _displayData.status ~= EUploadMapStatus.Upload then
    if self.taskCellDict and next(self.taskCellDict) then
      self.controller_full:setSelectedIndex(1)
    else
      self.controller_full:setSelectedIndex(0)
    end
  end
end
