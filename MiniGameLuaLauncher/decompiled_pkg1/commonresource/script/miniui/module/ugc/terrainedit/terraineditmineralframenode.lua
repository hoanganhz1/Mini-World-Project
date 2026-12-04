local TerrainEditMineralFrameNode = ClassEx("TerrainEditMineralFrameNode")

function TerrainEditMineralFrameNode:Init(param)
  if param then
    self.parent = param.parent
    self.root = param.root
    self.model = param.model
  end
  self:Refresh()
end

function TerrainEditMineralFrameNode:Refresh()
  if not self.inited then
    self.inited = true
    self:InitData()
    self:InitUI()
  end
end

function TerrainEditMineralFrameNode:InitData()
  self.addIdx = nil
  self.click_leftBtn_keys = {}
  self.click_rightBtn_keys = {}
  self.click_setBtn_keys = {}
  self.click_mineralAddBtn_keys = {}
  self.click_doubleProgress_keys = {}
  self.schedulerKeys = {}
  self.maxMineralHeight = 127
  self.minMineralHeight = 0
  self.heightStepValue = 1
end

function TerrainEditMineralFrameNode:InitUI()
  self.widgets = {}
  if self.root then
    self.widgets.mineralList = self.root:getChild("list_mineral")
  end
  self:RegisterEvents()
end

function TerrainEditMineralFrameNode:OnRemove()
  self:UnRegisterEvents()
  self.inited = false
  self.widgets = {}
  self.addIdx = nil
end

function TerrainEditMineralFrameNode:RegisterEvents()
  if self.widgets.mineralList then
    GetInst("MiniUIComponents"):setCallback(self.widgets.mineralList, "GList.itemRenderer", function(comp, idx, obj)
      if self.MineralListCellRenderer then
        self:MineralListCellRenderer(comp, idx, obj)
      end
    end)
  end
end

function TerrainEditMineralFrameNode:UnRegisterEvents()
  for k, v in pairs(self.click_leftBtn_keys) do
    if k and v then
      GetInst("MiniUIEventDispatcher"):removeEventListener(k, v)
    end
  end
  self.click_leftBtn_keys = {}
  for k, v in pairs(self.click_rightBtn_keys) do
    if k and v then
      GetInst("MiniUIEventDispatcher"):removeEventListener(k, v)
    end
  end
  self.click_rightBtn_keys = {}
  for k, v in pairs(self.click_setBtn_keys) do
    if k and v then
      GetInst("MiniUIEventDispatcher"):removeEventListener(k, v)
    end
  end
  self.click_setBtn_keys = {}
  for k, v in pairs(self.click_mineralAddBtn_keys) do
    if k and v then
      GetInst("MiniUIEventDispatcher"):removeEventListener(k, v)
    end
  end
  self.click_mineralAddBtn_keys = {}
  for k, v in pairs(self.click_doubleProgress_keys) do
    if k and v then
      GetInst("TerrainEditManage"):UnRegisterDoubleProgressBar(v)
    end
  end
  self.click_doubleProgress_keys = {}
  for k, v in pairs(self.schedulerKeys) do
    GetInst("MiniUIScheduler"):unreg(v)
  end
  self.schedulerKeys = {}
end

function TerrainEditMineralFrameNode:RefreshMineralPage()
  self.mineralListData = nil
  self.mineralListData = self.model:GetMineralListData()
  self:RefreshMineralList()
end

function TerrainEditMineralFrameNode:RefreshMineralList()
  if self.mineralListData then
    local num = #self.mineralListData
    self.mineralListNum = num + 1
    self.widgets.mineralList:setNumItems(num + 1)
  else
    self.mineralListNum = 1
    self.widgets.mineralList:setNumItems(1)
  end
end

function TerrainEditMineralFrameNode:MineralListCellRenderer(comp, idx, obj)
  local cell = tolua.cast(obj, "miniui.GComponent")
  local index = idx + 1
  local itemData
  if self.mineralListData and self.mineralListData[index] then
    itemData = self.mineralListData[index]
  end
  local name, def, id
  if itemData then
    def = GetInst("TerrainEditManage"):GetBlockDefByID(itemData.mineralID)
    name, id = GetInst("TerrainEditManage"):GetBlockNameAndId(def)
  end
  if cell then
    cell:setCustomData(index)
    local bg_icon = cell:getChild("bg_icon")
    if bg_icon then
      if index == self.mineralListNum then
        bg_icon:setVisible(false)
      else
        bg_icon:setVisible(true)
      end
    end
    local icon = cell:getChild("icon")
    if icon then
      if index == self.mineralListNum then
        icon:setVisible(false)
      else
        icon:setVisible(true)
        local tex
        if id then
          tex = MiniuiGetItemIconTexture(id)
        end
        if def == nil then
          tex = MiniuiGetItemIconTexture(0)
        end
        if tex then
          icon:setTexture(tex)
        end
      end
    end
    local mineralName = cell:getChild("lbl_name")
    if mineralName then
      if index == self.mineralListNum then
        mineralName:setVisible(false)
      else
        mineralName:setVisible(true)
        if name and type(name) == "string" then
          mineralName:setText(name)
        end
      end
    end
    local addBtn = cell:getChild("btn_right")
    if addBtn then
      if index == self.mineralListNum then
        addBtn:setVisible(false)
      else
        addBtn:setVisible(true)
        self:RegisterRightBtnEvent(addBtn, cell)
      end
    end
    local delBtn = cell:getChild("btn_left")
    if delBtn then
      if index == self.mineralListNum then
        delBtn:setVisible(false)
      else
        delBtn:setVisible(true)
        self:RegisterLeftBtnEvent(delBtn, cell)
      end
    end
    local mineralSlider = cell:getChild("heightSlider")
    if mineralSlider then
      if index == self.mineralListNum then
        mineralSlider:setVisible(false)
      else
        mineralSlider:setVisible(true)
        local sliderName = string.format("mineralProgress_%d", index)
        
        local function changeValueFunc(leftValue, rightValue)
          self:UpdateMineralHeight(cell, leftValue, rightValue)
        end
        
        GetInst("TerrainEditManage"):RegisterDoubleProgressBarByFrame(mineralSlider, sliderName, changeValueFunc, self.minMineralHeight, self.maxMineralHeight)
        self.click_doubleProgress_keys[index] = sliderName
      end
    end
    local maxText = cell:getChild("lbl_maxNum")
    if maxText then
      if index == self.mineralListNum then
        maxText:setVisible(false)
      else
        maxText:setVisible(true)
      end
    end
    local minText = cell:getChild("lbl_minNum")
    if minText then
      if index == self.mineralListNum then
        minText:setVisible(false)
      else
        minText:setVisible(true)
      end
    end
    local minHeightText = cell:getChild("lbl_minHeightNum")
    if minHeightText then
      if index == self.mineralListNum then
        minHeightText:setVisible(false)
      else
        minHeightText:setVisible(true)
      end
    end
    local maxHeightText = cell:getChild("lbl_maxHeightNum")
    if maxHeightText then
      if index == self.mineralListNum then
        maxHeightText:setVisible(false)
      else
        maxHeightText:setVisible(true)
      end
    end
    if itemData then
      self:UpdateMineralHeight(cell, itemData.minHeight, itemData.maxHeight)
      
      local function callback()
        self:UpdateMineralHeight(cell, itemData.minHeight, itemData.maxHeight)
      end
      
      self:RegisterSchedulerKey(cell, callback)
    end
    local btn_set = cell:getChild("btn_set")
    if btn_set then
      if index == self.mineralListNum then
        btn_set:setVisible(false)
      else
        btn_set:setVisible(true)
        self:RegisterSetBtnEvent(btn_set, cell)
      end
    end
    local addMineralBtn = cell:getChild("btn_addItem")
    if addMineralBtn then
      if index == self.mineralListNum then
        addMineralBtn:setVisible(true)
        self:RegisterAddBtnEvent(addMineralBtn, cell)
      else
        addMineralBtn:setVisible(false)
      end
    end
    local addText = cell:getChild("lbl_addText")
    if addText then
      if index == self.mineralListNum then
        addText:setVisible(true)
      else
        addText:setVisible(false)
      end
    end
    local addIcon = cell:getChild("icon_add")
    if addIcon then
      if index == self.mineralListNum then
        addIcon:setVisible(true)
      else
        addIcon:setVisible(false)
      end
    end
  end
end

function TerrainEditMineralFrameNode:UpdateMineralHeight(item, minHeight, maxHeight)
  if tolua.isnull(item) then
    return
  end
  if not (minHeight and maxHeight) or type(minHeight) ~= "number" or type(maxHeight) ~= "number" then
    return
  end
  if minHeight < self.minMineralHeight then
    minHeight = self.minMineralHeight
  elseif minHeight > self.maxMineralHeight then
    minHeight = self.maxMineralHeight
  end
  if maxHeight < self.minMineralHeight then
    maxHeight = self.minMineralHeight
  elseif maxHeight > self.maxMineralHeight then
    maxHeight = self.maxMineralHeight
  end
  local index = item:getCustomData()
  if not index then
    return
  end
  local minHeightText = item:getChild("lbl_minHeightNum")
  if minHeightText then
    minHeightText:setText(string.format("%d%s", minHeight, GetS(9111)))
  end
  local maxHeightText = item:getChild("lbl_maxHeightNum")
  if maxHeightText then
    maxHeightText:setText(string.format("%d%s", maxHeight, GetS(9111)))
  end
  local name = self.click_doubleProgress_keys[index]
  if name then
    GetInst("TerrainEditManage"):SetLeftSliderPosByValue(name, minHeight)
    GetInst("TerrainEditManage"):SetRightSliderPosByValue(name, maxHeight)
  end
  if self.mineralListData and self.mineralListData[index] then
    self.mineralListData[index].minHeight = minHeight
    self.mineralListData[index].maxHeight = maxHeight
  end
end

function TerrainEditMineralFrameNode:UnRegisterSchedulerKey(obj)
  if self.schedulerKeys[obj] then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKeys[obj])
    self.schedulerKeys[obj] = nil
  end
end

function TerrainEditMineralFrameNode:RegisterSchedulerKey(obj, callback)
  self:UnRegisterSchedulerKey(obj)
  self.schedulerKeys[obj] = GetInst("MiniUIScheduler"):regPrivate(obj, function()
    if callback then
      callback()
    end
    self:UnRegisterSchedulerKey(obj)
  end, 0.1, 0, 0, false)
end

function TerrainEditMineralFrameNode:UnRegisterSetBtnEvent(btn)
  if btn and self.click_setBtn_keys[btn] then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, self.click_setBtn_keys[btn])
    self.click_setBtn_keys[btn] = nil
  end
end

function TerrainEditMineralFrameNode:RegisterSetBtnEvent(btn, cell)
  self:UnRegisterSetBtnEvent(btn)
  self.click_setBtn_keys[btn] = GetInst("MiniUIEventDispatcher"):addEventListener(btn, UIEventType_Click, function(obj, context)
    if tolua.isnull(cell) then
      return
    end
    local index = cell:getCustomData()
    if not index or not self.mineralListData[index] then
      return
    end
    local data = self.mineralListData[index].SeniorParam
    
    local function okCallBack(param)
      self.mineralListData[index].SeniorParam = param
    end
    
    local function delCallBack()
      table.remove(self.mineralListData, index)
      self:RefreshMineralList()
    end
    
    local frameParam = {}
    frameParam.okCallback = okCallBack
    frameParam.delCallback = delCallBack
    frameParam.SeniorParam = data
    GetInst("MiniUIManager"):OpenUI("MineralSettingDlg", "miniui/miniworld/ugc_terrainedit", "TerrainEditMineralSettingAutoGen", frameParam)
    context:stopPropagation()
  end)
end

function TerrainEditMineralFrameNode:UnRegisterAddBtnEvent(btn)
  if btn and self.click_mineralAddBtn_keys[btn] then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, self.click_mineralAddBtn_keys[btn])
    self.click_mineralAddBtn_keys[btn] = nil
  end
end

function TerrainEditMineralFrameNode:RegisterAddBtnEvent(btn, cell)
  self:UnRegisterAddBtnEvent(btn)
  self.click_mineralAddBtn_keys[btn] = GetInst("MiniUIEventDispatcher"):addEventListener(btn, UIEventType_Click, function(obj, context)
    if cell then
      local function okCallBack(param)
        self.model:AddMineralToList(self.mineralListData, param.blockID)
        
        self:RefreshMineralList()
      end
      
      local blockType = TerrainEditDef.blockType.MineralBlock
      GetInst("TerrainEditEventHandler"):dispatcher(TerrainEditDef.uiEvent.show_plugin_choose_dlg, blockType, okCallBack)
    end
    context:stopPropagation()
  end)
end

function TerrainEditMineralFrameNode:UnRegisterRightBtnEvent(btn)
  if btn and self.click_rightBtn_keys[btn] then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, self.click_rightBtn_keys[btn])
    self.click_rightBtn_keys[btn] = nil
  end
end

function TerrainEditMineralFrameNode:RegisterRightBtnEvent(btn, cell)
  self:UnRegisterRightBtnEvent(btn)
  self.click_rightBtn_keys[btn] = GetInst("MiniUIEventDispatcher"):addEventListener(btn, UIEventType_Click, function(obj, context)
    if cell then
      local index = cell:getCustomData()
      local itemData
      if index and self.mineralListData and self.mineralListData[index] then
        itemData = self.mineralListData[index]
        if itemData then
          self:UpdateMineralHeight(cell, itemData.minHeight, itemData.maxHeight + self.heightStepValue)
        end
      end
    end
    context:stopPropagation()
  end)
end

function TerrainEditMineralFrameNode:UnRegisterLeftBtnEvent(btn)
  if btn and self.click_leftBtn_keys[btn] then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, self.click_leftBtn_keys[btn])
    self.click_leftBtn_keys[btn] = nil
  end
end

function TerrainEditMineralFrameNode:RegisterLeftBtnEvent(btn, cell)
  self:UnRegisterLeftBtnEvent(btn)
  self.click_leftBtn_keys[btn] = GetInst("MiniUIEventDispatcher"):addEventListener(btn, UIEventType_Click, function(obj, context)
    if cell then
      local index = cell:getCustomData()
      local itemData
      if index and self.mineralListData and self.mineralListData[index] then
        itemData = self.mineralListData[index]
        if itemData then
          self:UpdateMineralHeight(cell, itemData.minHeight - self.heightStepValue, itemData.maxHeight)
        end
      end
    end
    context:stopPropagation()
  end)
end
