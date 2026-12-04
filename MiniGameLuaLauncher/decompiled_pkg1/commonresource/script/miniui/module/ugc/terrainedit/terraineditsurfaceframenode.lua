local TerrainEditSurfaceFrameNode = ClassEx("TerrainEditSurfaceFrameNode")

function TerrainEditSurfaceFrameNode:Init(param)
  if param then
    self.parent = param.parent
    self.root = param.root
    self.model = param.model
  end
  self:Refresh()
end

function TerrainEditSurfaceFrameNode:Refresh()
  if not self.inited then
    self.inited = true
    self:InitData()
    self:InitUI()
  end
end

function TerrainEditSurfaceFrameNode:InitData()
  self.click_plantAddBtn_keys = {}
  self.click_plantDelBtn_keys = {}
  self.click_slider_keys = {}
  self.click_leftBtn_keys = {}
  self.click_rightBtn_keys = {}
  self.schedulerKeys = {}
  self.plantListData = {}
  self.currentTerrainId = 1
  self.plantListNum = 1
  self.maxDensityBarVal = 1000
  self.minDensityBarVal = 50
  self.stepDensityBarVal = 50
  self.addPlantIdx = nil
end

function TerrainEditSurfaceFrameNode:InitUI()
  self.widgets = {}
  if self.root then
    self.widgets.plantList = self.root:getChild("list_plant")
    self.widgets.terrainList = self.root:getChild("list_terrain")
  end
  self:RegisterEvents()
end

function TerrainEditSurfaceFrameNode:OnRemove()
  self:UnRegisterEvents()
  self.inited = false
  self.widgets = {}
  self.terrainListData = {}
  self.currentTerrainId = 1
  self.plantListNum = 1
  self.plantListData = {}
end

function TerrainEditSurfaceFrameNode:RegisterEvents()
  if self.widgets.plantList then
    GetInst("MiniUIComponents"):setCallback(self.widgets.plantList, "GList.itemRenderer", function(comp, idx, obj)
      if self.PlantListCellRenderer then
        self:PlantListCellRenderer(comp, idx, obj)
      end
    end)
  end
  if self.widgets.terrainList then
    GetInst("MiniUIComponents"):setCallback(self.widgets.terrainList, "GList.itemRenderer", function(comp, idx, obj)
      if self.TerrainListCellRenderer then
        self:TerrainListCellRenderer(comp, idx, obj)
      end
    end)
    self.click_terrainList_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.terrainList, UIEventType_ClickItem, function(obj, context)
      if self.TerrainListClickItem then
        self:TerrainListClickItem(obj, context)
      end
    end)
  end
end

function TerrainEditSurfaceFrameNode:UnRegisterEvents()
  for k, v in pairs(self.click_plantAddBtn_keys) do
    if k and v then
      GetInst("MiniUIEventDispatcher"):removeEventListener(k, v)
    end
  end
  self.click_plantAddBtn_keys = {}
  for k, v in pairs(self.click_plantDelBtn_keys) do
    if k and v then
      GetInst("MiniUIEventDispatcher"):removeEventListener(k, v)
    end
  end
  self.click_plantDelBtn_keys = {}
  for k, v in pairs(self.click_slider_keys) do
    if k and v then
      GetInst("MiniUIEventDispatcher"):removeEventListener(k, v)
    end
  end
  self.click_slider_keys = {}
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
  for k, v in pairs(self.schedulerKeys) do
    GetInst("MiniUIScheduler"):unreg(v)
  end
  self.schedulerKeys = {}
  if self.widgets.terrainList and self.click_terrainList_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.terrainList, self.click_terrainList_key)
    self.click_terrainList_key = nil
  end
end

function TerrainEditSurfaceFrameNode:RefreshSurfacePage()
  self.terrainListData = nil
  self.terrainListData = self.model:GetSurfaceTerrainListData()
  self:RefreshSurfaceTerrainList()
  self:RefreshSurfacePlantList()
end

function TerrainEditSurfaceFrameNode:CheckPlantListData()
  local plantListData = {}
  if self.terrainListData[self.currentTerrainId] then
    local curClassIndex = self.terrainListData[self.currentTerrainId].curClassIndex
    if curClassIndex and self.terrainListData[self.currentTerrainId].ItemClass[curClassIndex] then
      local ItemList = self.terrainListData[self.currentTerrainId].ItemClass[curClassIndex].ItemList
      if ItemList then
        for i = 1, #ItemList do
          if ItemList[i].nDensityVal ~= 0 then
            ItemList[i].itemIndex = i
            table.insert(plantListData, ItemList[i])
          end
        end
      end
    end
  end
  return plantListData
end

function TerrainEditSurfaceFrameNode:RefreshSurfacePlantList()
  self.plantListData = self:CheckPlantListData()
  if self.plantListData then
    local num = #self.plantListData
    self.plantListNum = num + 1
    self.widgets.plantList:setNumItems(num + 1)
  else
    self.plantListNum = 1
    self.widgets.plantList:setNumItems(1)
  end
  if self.addPlantIdx then
    GetInst("TerrainEditManage"):JumpToItemByIdx(self.widgets.plantList, self.addPlantIdx)
  end
end

function TerrainEditSurfaceFrameNode:PlantListCellRenderer(comp, idx, obj)
  local cell = tolua.cast(obj, "miniui.GComponent")
  local index = idx + 1
  local itemData
  if self.plantListData and self.plantListData[index] then
    itemData = self.plantListData[index]
  end
  local name, def, id
  if itemData then
    def = GetInst("TerrainEditManage"):GetBlockDefByID(itemData.blockID)
    name, id = GetInst("TerrainEditManage"):GetBlockNameAndId(def)
    if self.addPlantIdx and self.addPlantIdx == itemData.itemIndex then
      self.addPlantIdx = index
    end
  end
  if cell then
    cell:setCustomData(index)
    local bg_icon = cell:getChild("bg_icon")
    if bg_icon then
      if index == self.plantListNum then
        bg_icon:setVisible(false)
      else
        bg_icon:setVisible(true)
      end
    end
    local icon = cell:getChild("icon")
    if icon then
      if index == self.plantListNum then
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
    local plantName = cell:getChild("lbl_name")
    if plantName then
      if index == self.plantListNum then
        plantName:setVisible(false)
      else
        plantName:setVisible(true)
        if name and type(name) == "string" then
          plantName:setText(name)
        end
      end
    end
    local densityAddBtn = cell:getChild("btn_right")
    if densityAddBtn then
      if index == self.plantListNum then
        densityAddBtn:setVisible(false)
      else
        densityAddBtn:setVisible(true)
        self:RegisterRightBtnEvent(densityAddBtn, cell)
      end
    end
    local densityDelBtn = cell:getChild("btn_left")
    if densityDelBtn then
      if index == self.plantListNum then
        densityDelBtn:setVisible(false)
      else
        densityDelBtn:setVisible(true)
        self:RegisterLeftBtnEvent(densityDelBtn, cell)
      end
    end
    local plantSlider = cell:getChild("plantSlider")
    if plantSlider then
      if index == self.plantListNum then
        plantSlider:setVisible(false)
      else
        plantSlider:setVisible(true)
        self:RegisterSliderEvent(plantSlider, cell)
      end
    end
    local densityText = cell:getChild("lbl_plantDensity")
    if densityText then
      if index == self.plantListNum then
        densityText:setVisible(false)
      else
        densityText:setVisible(true)
      end
    end
    if itemData then
      local nDensityVal = itemData.nDensityVal
      if GetInst("TerrainEditManage"):IsSpecialPlant(itemData.blockID) then
        nDensityVal = math.floor(nDensityVal / 100)
      end
      self:UpdateItemDensity(cell, nDensityVal)
    end
    local btn_del = cell:getChild("btn_del")
    if btn_del then
      if index == self.plantListNum then
        btn_del:setVisible(false)
      else
        btn_del:setVisible(true)
        self:RegisterDeleteBtnEvent(btn_del, cell)
      end
    end
    local addPlantBtn = cell:getChild("btn_plantItem")
    if addPlantBtn then
      if index == self.plantListNum then
        addPlantBtn:setVisible(true)
        self:RegisterAddBtnEvent(addPlantBtn, cell)
      else
        addPlantBtn:setVisible(false)
      end
    end
    local addText = cell:getChild("lbl_addText")
    if addText then
      if index == self.plantListNum then
        addText:setVisible(true)
      else
        addText:setVisible(false)
      end
    end
    local addIcon = cell:getChild("icon_add")
    if addIcon then
      if index == self.plantListNum then
        addIcon:setVisible(true)
      else
        addIcon:setVisible(false)
      end
    end
  end
end

function TerrainEditSurfaceFrameNode:UnRegisterDeleteBtnEvent(btn)
  if btn and self.click_plantDelBtn_keys[btn] then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, self.click_plantDelBtn_keys[btn])
    self.click_plantDelBtn_keys[btn] = nil
  end
end

function TerrainEditSurfaceFrameNode:RegisterDeleteBtnEvent(btn, cell)
  self:UnRegisterDeleteBtnEvent(btn)
  self.click_plantDelBtn_keys[btn] = GetInst("MiniUIEventDispatcher"):addEventListener(btn, UIEventType_Click, function(obj, context)
    if cell then
      local index = cell:getCustomData()
      if not self.plantListData[index] then
        return
      end
      local itemIndex = self.plantListData[index].itemIndex
      local curTerrainIndex = self.currentTerrainId
      local curClassIndex = self.terrainListData[curTerrainIndex].curClassIndex
      self.terrainListData[curTerrainIndex].ItemClass[curClassIndex].ItemList[itemIndex].nDensityVal = 0
      self:RefreshSurfacePlantList()
    end
    context:stopPropagation()
  end)
end

function TerrainEditSurfaceFrameNode:UnRegisterAddBtnEvent(btn)
  if btn and self.click_plantAddBtn_keys[btn] then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, self.click_plantAddBtn_keys[btn])
    self.click_plantAddBtn_keys[btn] = nil
  end
end

function TerrainEditSurfaceFrameNode:RegisterAddBtnEvent(btn, cell)
  self:UnRegisterAddBtnEvent(btn)
  self.click_plantAddBtn_keys[btn] = GetInst("MiniUIEventDispatcher"):addEventListener(btn, UIEventType_Click, function(obj, context)
    if cell then
      local function okCallBack(param)
        local curTerrainIndex = self.currentTerrainId
        
        local curClassIndex = self.terrainListData[curTerrainIndex].curClassIndex
        self.addPlantIdx = self.model:AddPlantBlockToList(self.terrainListData[curTerrainIndex].ItemClass[curClassIndex].ItemList, param.blockID, self.minDensityBarVal)
        self:RefreshSurfacePlantList()
      end
      
      local blockType = TerrainEditDef.blockType.PlantBlock
      GetInst("TerrainEditEventHandler"):dispatcher(TerrainEditDef.uiEvent.show_plugin_choose_dlg, blockType, okCallBack)
    end
    context:stopPropagation()
  end)
end

function TerrainEditSurfaceFrameNode:UnRegisterRightBtnEvent(btn)
  if btn and self.click_rightBtn_keys[btn] then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, self.click_rightBtn_keys[btn])
    self.click_rightBtn_keys[btn] = nil
  end
end

function TerrainEditSurfaceFrameNode:RegisterRightBtnEvent(btn, cell)
  self:UnRegisterRightBtnEvent(btn)
  self.click_rightBtn_keys[btn] = GetInst("MiniUIEventDispatcher"):addEventListener(btn, UIEventType_Click, function(obj, context)
    local index = cell:getCustomData()
    if self.plantListData and self.plantListData[index] then
      local itemData = self.plantListData[index]
      local nDensityVal = itemData.nDensityVal
      if GetInst("TerrainEditManage"):IsSpecialPlant(itemData.blockID) then
        nDensityVal = math.floor(nDensityVal / 100)
      end
      nDensityVal = nDensityVal + self.stepDensityBarVal
      self:UpdateItemDensity(cell, nDensityVal)
    end
    context:stopPropagation()
  end)
end

function TerrainEditSurfaceFrameNode:UnRegisterLeftBtnEvent(btn)
  if btn and self.click_leftBtn_keys[btn] then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, self.click_leftBtn_keys[btn])
    self.click_leftBtn_keys[btn] = nil
  end
end

function TerrainEditSurfaceFrameNode:RegisterLeftBtnEvent(btn, cell)
  self:UnRegisterLeftBtnEvent(btn)
  self.click_leftBtn_keys[btn] = GetInst("MiniUIEventDispatcher"):addEventListener(btn, UIEventType_Click, function(obj, context)
    local index = cell:getCustomData()
    if self.plantListData and self.plantListData[index] then
      local itemData = self.plantListData[index]
      local nDensityVal = itemData.nDensityVal
      if GetInst("TerrainEditManage"):IsSpecialPlant(itemData.blockID) then
        nDensityVal = math.floor(nDensityVal / 100)
      end
      nDensityVal = nDensityVal - self.stepDensityBarVal
      self:UpdateItemDensity(cell, nDensityVal)
    end
    context:stopPropagation()
  end)
end

function TerrainEditSurfaceFrameNode:UnRegisterSliderEvent(slider)
  if slider and self.click_slider_keys[slider] then
    GetInst("MiniUIEventDispatcher"):removeEventListener(slider, self.click_slider_keys[slider])
    self.click_slider_keys[slider] = nil
  end
end

function TerrainEditSurfaceFrameNode:RegisterSliderEvent(slider, cell)
  self:UnRegisterSliderEvent(slider)
  self.click_slider_keys[slider] = GetInst("MiniUIEventDispatcher"):addEventListener(slider, UIEventType_Changed, function(obj, context)
    local dataValue = context:getDataValue()
    if type(dataValue) ~= "boolean" or dataValue == false then
      return
    end
    local densityVal = self.minDensityBarVal + math.floor(obj:getValue() / 100 * (self.maxDensityBarVal - self.minDensityBarVal))
    self:UpdateItemDensity(cell, densityVal)
    context:stopPropagation()
  end)
end

function TerrainEditSurfaceFrameNode:UpdateItemDensity(item, value)
  if not tolua.isnull(item) then
    if value < self.minDensityBarVal then
      value = self.minDensityBarVal
    elseif value > self.maxDensityBarVal then
      value = self.maxDensityBarVal
    end
    local plantSlider = item:getChild("plantSlider")
    self:SetProgressBarValue(value, plantSlider)
    local densityText = item:getChild("lbl_plantDensity")
    if densityText then
      local m_DensityConfig = TerrainParameterBlocks.PlantBlock.m_DensityConfig
      for i = 1, #m_DensityConfig do
        if value <= m_DensityConfig[i].value then
          densityText:setText(GetS(m_DensityConfig[i].descID))
          break
        end
      end
    end
    self:UpdateDensityData(value, item:getCustomData())
  end
end

function TerrainEditSurfaceFrameNode:UpdateDensityData(value, index)
  if not self.plantListData[index] then
    return
  end
  local itemIndex = self.plantListData[index].itemIndex
  local curTerrainIndex = self.currentTerrainId
  local curClassIndex = self.terrainListData[curTerrainIndex].curClassIndex
  local blockID = self.terrainListData[curTerrainIndex].ItemClass[curClassIndex].ItemList[itemIndex].blockID
  if GetInst("TerrainEditManage"):IsSpecialPlant(blockID) then
    value = value * 100
  end
  self.terrainListData[curTerrainIndex].ItemClass[curClassIndex].ItemList[itemIndex].nDensityVal = value
  self.plantListData[index].nDensityVal = value
end

function TerrainEditSurfaceFrameNode:SetProgressBarValue(densityVal, slider)
  if type(densityVal) ~= "number" then
    return
  end
  if densityVal < self.minDensityBarVal then
    densityVal = self.minDensityBarVal
  elseif densityVal > self.maxDensityBarVal then
    densityVal = self.maxDensityBarVal
  end
  local value = 0
  value = math.floor((densityVal - self.minDensityBarVal) / (self.maxDensityBarVal - self.minDensityBarVal) * 100)
  if value < 0 then
    value = 0
  end
  if 100 <= value then
    value = 100
  end
  self:RegisterSchedulerKey(slider, value)
end

function TerrainEditSurfaceFrameNode:UnRegisterSchedulerKey(slider)
  if self.schedulerKeys[slider] then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKeys[slider])
    self.schedulerKeys[slider] = nil
  end
end

function TerrainEditSurfaceFrameNode:RegisterSchedulerKey(slider, value)
  self:UnRegisterSchedulerKey(slider)
  self.schedulerKeys[slider] = GetInst("MiniUIScheduler"):regPrivate(slider, function()
    if not tolua.isnull(slider) then
      slider:setValue(value)
    end
    self:UnRegisterSchedulerKey(slider)
  end, 0.1, 0, 0, false)
end

function TerrainEditSurfaceFrameNode:RefreshSurfaceTerrainList()
  if self.terrainListData and type(self.terrainListData) == "table" and #self.terrainListData > 0 then
    self.widgets.terrainList:setVisible(true)
    self.widgets.terrainList:setNumItems(#self.terrainListData)
    self.widgets.terrainList:setSelectedIndex(0)
    self.currentTerrainId = 1
  else
    self.widgets.terrainList:setVisible(false)
  end
end

function TerrainEditSurfaceFrameNode:TerrainListCellRenderer(comp, idx, obj)
  local cell = tolua.cast(obj, "miniui.GComponent")
  local index = idx + 1
  if cell then
    local terrainNameText = cell:getChild("lbl_name")
    if terrainNameText and self.terrainListData[index] and self.terrainListData[index].nameID then
      terrainNameText:setText(GetS(self.terrainListData[index].nameID))
    end
  end
end

function TerrainEditSurfaceFrameNode:TerrainListClickItem(obj, context)
  local index = self.widgets.terrainList:getSelectedIndex()
  self.currentTerrainId = index + 1
  self:RefreshSurfacePlantList()
end
