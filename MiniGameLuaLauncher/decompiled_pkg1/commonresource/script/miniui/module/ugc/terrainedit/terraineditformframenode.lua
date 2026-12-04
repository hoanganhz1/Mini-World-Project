local TerrainEditFormFrameNode = ClassEx("TerrainEditFormFrameNode")

function TerrainEditFormFrameNode:Init(param)
  if param then
    self.parent = param.parent
    self.root = param.root
    self.model = param.model
  end
  self:Refresh()
end

function TerrainEditFormFrameNode:Refresh()
  if not self.inited then
    self.inited = true
    self:InitData()
    self:InitUI()
  end
end

function TerrainEditFormFrameNode:InitData()
  self.blockItemKeys = {}
  self.blockItemType = {surface = 1, fill = 2}
  self.currentMainTerrainIndex = 1
  self.progressName = "Form_HightSliderFrame"
end

function TerrainEditFormFrameNode:InitUI()
  self.widgets = {}
  if self.root then
    self.widgets.rightFrame = self.root:getChild("rightFrame")
    if self.widgets.rightFrame then
      self.widgets.heightFrame = self.widgets.rightFrame:getChild("heightFrame")
      if self.widgets.heightFrame then
        self.widgets.hightSliderFrame = self.widgets.heightFrame:getChild("hightSliderFrame")
        self.widgets.minHeight = self.widgets.heightFrame:getChild("minHeight")
        self.widgets.maxHeight = self.widgets.heightFrame:getChild("maxHeight")
      end
      self.widgets.surfaceBlockFrame = self.widgets.rightFrame:getChild("surfaceBlockFrame")
      if self.widgets.surfaceBlockFrame then
        self.widgets.surfaceBlockItem = self.widgets.surfaceBlockFrame:getChild("block")
      end
      self.widgets.fillBlockFrame = self.widgets.rightFrame:getChild("fillBlockFrame")
      if self.widgets.fillBlockFrame then
        self.widgets.fillBlockItem = self.widgets.fillBlockFrame:getChild("block")
        self.widgets.numSetFrame = self.widgets.fillBlockFrame:getChild("numSet")
        if self.widgets.numSetFrame then
          self.widgets.leftBtn = self.widgets.numSetFrame:getChild("leftBtn")
          self.widgets.rightBtn = self.widgets.numSetFrame:getChild("rightBtn")
          self.widgets.numText = self.widgets.numSetFrame:getChild("num")
        end
      end
    end
    self.widgets.centerFrame = self.root:getChild("centerFrame")
    if self.widgets.centerFrame then
      self.widgets.preview = self.widgets.centerFrame:getChild("view")
      self.widgets.terrainName = self.widgets.centerFrame:getChild("terrName")
      self.widgets.heightLabel = self.widgets.centerFrame:getChild("heightTitle")
    end
    self.widgets.FormList = self.root:getChild("FormList")
    self.widgets.childFormList = self.root:getChild("childFormList")
  end
  self:RegisterEvents()
  local previewScript = TerrainEditManager:GetInstancePtr():getOrInitTerrainPreView()
  if previewScript.clearTempWorld then
    previewScript:clearTempWorld()
  end
end

function TerrainEditFormFrameNode:OnRemove()
  self:UnRegisterEvents()
  self.inited = false
  self.widgets = {}
  local previewScript = TerrainEditManager:GetInstancePtr():getOrInitTerrainPreView()
  if previewScript.clearTempWorld then
    previewScript:clearTempWorld()
  end
end

function TerrainEditFormFrameNode:RegisterEvents()
  if self.widgets.FormList then
    GetInst("MiniUIComponents"):setCallback(self.widgets.FormList, "GList.itemRenderer", function(comp, idx, obj)
      if self.FormListCellRenderer then
        self:FormListCellRenderer(comp, idx, obj)
      end
    end)
    self.click_FormList_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.FormList, UIEventType_ClickItem, function(obj, context)
      if self.FormListClickItem then
        self:FormListClickItem(obj, context)
      end
    end)
  end
  if self.widgets.childFormList then
    GetInst("MiniUIComponents"):setCallback(self.widgets.childFormList, "GList.itemRenderer", function(comp, idx, obj)
      if self.ChildFormListCellRenderer then
        self:ChildFormListCellRenderer(comp, idx, obj)
      end
    end)
    self.click_childFormList_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.childFormList, UIEventType_ClickItem, function(obj, context)
      if self.ChildFormListClickItem then
        self:ChildFormListClickItem(obj, context)
      end
    end)
  end
  if self.widgets.hightSliderFrame then
    local function changeValueFunc(leftValue, rightValue)
      self:UpdateHeight(leftValue, rightValue)
      
      self:RefreshPreViewFrame()
    end
    
    GetInst("TerrainEditManage"):RegisterDoubleProgressBarByFrame(self.widgets.hightSliderFrame, self.progressName, changeValueFunc, 32, 144)
  end
  self:RegisterBlockItemEvent(self.widgets.surfaceBlockItem, self.blockItemType.surface)
  self:RegisterBlockItemEvent(self.widgets.fillBlockItem, self.blockItemType.fill)
  if self.widgets.leftBtn then
    self.click_leftBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.leftBtn, UIEventType_Click, function(obj, context)
      if self:UpdateFillHeight(-1) then
        self:RefreshPreViewFrame()
      end
    end)
  end
  if self.widgets.rightBtn then
    self.click_rightBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.rightBtn, UIEventType_Click, function(obj, context)
      if self:UpdateFillHeight(1) then
        self:RefreshPreViewFrame()
      end
    end)
  end
end

function TerrainEditFormFrameNode:RegisterBlockItemEvent(item, itype)
  if item then
    local chooseBtn = item:getChild("chooseBtn")
    if chooseBtn then
      self.blockItemKeys[chooseBtn] = GetInst("MiniUIEventDispatcher"):addEventListener(chooseBtn, UIEventType_Click, function(obj, context)
        local function okCallBack(param)
          local childFormData = self.model.MainTerrain[self.currentMainTerrainIndex].ChildTerrain
          
          local setData = childFormData[childFormData.curChildTerrainIndex].Set
          if itype == self.blockItemType.surface then
            setData.SurfaceBlock.blockID = param.blockID
          elseif itype == self.blockItemType.fill then
            setData.FillBlock.blockID = param.blockID
          end
          self:UpdateBlockItem(itype)
          self:RefreshPreViewFrame()
        end
        
        GetInst("TerrainEditEventHandler"):dispatcher(TerrainEditDef.uiEvent.show_plugin_choose_dlg, TerrainEditDef.blockType.MineralBlock, okCallBack)
      end)
    end
    local delBtn = item:getChild("delBtn")
    if delBtn then
      self.blockItemKeys[delBtn] = GetInst("MiniUIEventDispatcher"):addEventListener(delBtn, UIEventType_Click, function(obj, context)
        local childFormData = self.model.MainTerrain[self.currentMainTerrainIndex].ChildTerrain
        local setData = childFormData[childFormData.curChildTerrainIndex].Set
        if itype == self.blockItemType.surface then
          setData.SurfaceBlock.blockID = 0
        elseif itype == self.blockItemType.fill then
          setData.FillBlock.blockID = 0
        end
        self:UpdateBlockItem(itype)
      end)
    end
  end
end

function TerrainEditFormFrameNode:UnRegisterEvents()
  if self.widgets.FormList and self.click_FormList_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.FormList, self.click_FormList_key)
    self.click_FormList_key = nil
  end
  if self.widgets.childFormList and self.click_childFormList_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.childFormList, self.click_childFormList_key)
    self.click_childFormList_key = nil
  end
  if self.widgets.leftBtn and self.click_leftBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.leftBtn, self.click_leftBtn_key)
    self.click_leftBtn_key = nil
  end
  if self.widgets.rightBtn and self.click_rightBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.rightBtn, self.click_rightBtn_key)
    self.click_rightBtn_key = nil
  end
  for k, v in pairs(self.blockItemKeys) do
    GetInst("MiniUIScheduler"):unreg(v)
  end
  self.blockItemKeys = {}
  GetInst("TerrainEditManage"):UnRegisterDoubleProgressBar(self.progressName)
end

function TerrainEditFormFrameNode:RefreshFormPage()
  self:RefreshFormList()
  self:RefreshChildFormList()
  self:RefreshPreViewFrame()
  self:RefreshSetPage()
end

function TerrainEditFormFrameNode:RefreshFormList()
  if self.widgets.FormList and self.model.MainTerrain then
    local num = #self.model.MainTerrain
    self.widgets.FormList:setNumItems(num)
    self.widgets.FormList:setSelectedIndex(self.currentMainTerrainIndex - 1)
  end
end

function TerrainEditFormFrameNode:FormListCellRenderer(comp, idx, obj)
  local index = idx + 1
  local cell = tolua.cast(obj, "miniui.GComponent")
  if cell then
    local cellData = self.model.MainTerrain[index]
    if not cellData then
      return
    end
    local icon = cell:getChild("icon")
    if icon then
      local url = string.format("ui://ugc_terrainedit/%s", cellData.icon)
      icon:setURL(url)
    end
    local nameFrame = cell:getChild("nameFrame")
    if nameFrame then
      local name = nameFrame:getChild("name")
      if name then
        name:setText(GetS(cellData.nameID))
      end
    end
  end
end

function TerrainEditFormFrameNode:FormListClickItem(obj, context)
  local index = self.widgets.FormList:getSelectedIndex()
  self.currentMainTerrainIndex = index + 1
  self:RefreshChildFormList()
  self:RefreshPreViewFrame()
  self:RefreshSetPage()
end

function TerrainEditFormFrameNode:RefreshChildFormList()
  if self.widgets.childFormList and self.model.MainTerrain then
    local childFormListData = self.model.MainTerrain[self.currentMainTerrainIndex].ChildTerrain
    local num = #childFormListData
    self.widgets.childFormList:setNumItems(num)
    self.widgets.childFormList:setSelectedIndex(childFormListData.curChildTerrainIndex - 1)
  end
end

function TerrainEditFormFrameNode:ChildFormListCellRenderer(comp, idx, obj)
  local index = idx + 1
  local cell = tolua.cast(obj, "miniui.GComponent")
  if cell then
    local cellData = self.model.MainTerrain[self.currentMainTerrainIndex].ChildTerrain[index]
    if not cellData then
      return
    end
    local name = cell:getChild("name")
    if name then
      name:setText(GetS(cellData.nameID))
    end
  end
end

function TerrainEditFormFrameNode:ChildFormListClickItem(obj, context)
  local index = self.widgets.childFormList:getSelectedIndex()
  local childFormListData = self.model.MainTerrain[self.currentMainTerrainIndex].ChildTerrain
  childFormListData.curChildTerrainIndex = index + 1
  self:RefreshPreViewFrame()
  self:RefreshSetPage()
end

function TerrainEditFormFrameNode:RefreshPreViewFrame()
  local MainTerrain = self.model.MainTerrain
  local curMainTerrainIndex = self.currentMainTerrainIndex
  local ChildTerrain = MainTerrain[curMainTerrainIndex].ChildTerrain
  local curChildTerrainIndex = ChildTerrain.curChildTerrainIndex
  if self.widgets.preview then
    local previewScript = TerrainEditManager:GetInstancePtr():getOrInitTerrainPreView()
    local worldType = self.model:GetCurorldType()
    local curSelSubTerrainId = ChildTerrain[curChildTerrainIndex].ChildTerrainID
    if previewScript then
      local previewSize = self.widgets.preview:getSize()
      previewScript:setContentSize(previewSize.width, previewSize.height)
      if previewScript.setTempWorld then
        previewScript:setTempWorld(worldType, 1, curSelSubTerrainId)
      end
      if previewScript.setPosition then
        previewScript:setPosition(-35, 15)
      end
      if previewScript.setCenter then
        previewScript:setCenter(0, 0, 0)
      end
      local gloader3D = tolua.cast(self.widgets.preview, "fairygui::GLoader3D")
      TerrainEditManager:GetInstancePtr():setPreViewToGLoader3D(gloader3D)
    end
  end
  if self.widgets.terrainName then
    local nameStrID = ChildTerrain[curChildTerrainIndex].nameID
    self.widgets.terrainName:setText(GetS(nameStrID) .. GetS(10504))
  end
end

function TerrainEditFormFrameNode:RefreshSetPage()
  local childFormData = self.model.MainTerrain[self.currentMainTerrainIndex].ChildTerrain
  local setData = childFormData[childFormData.curChildTerrainIndex].Set
  if not setData then
    return
  end
  self:UpdateHeight(setData.Height.Min, setData.Height.Max)
  self:UpdateBlockItem(self.blockItemType.surface)
  self:UpdateBlockItem(self.blockItemType.fill)
  self:UpdateFillHeight(0)
end

function TerrainEditFormFrameNode:UpdateBlockItem(type)
  local item
  local childFormData = self.model.MainTerrain[self.currentMainTerrainIndex].ChildTerrain
  local setData = childFormData[childFormData.curChildTerrainIndex].Set
  local blockId
  if type == self.blockItemType.surface then
    item = self.widgets.surfaceBlockItem
    blockId = setData.SurfaceBlock.blockID
  elseif type == self.blockItemType.fill then
    item = self.widgets.fillBlockItem
    blockId = setData.FillBlock.blockID
  end
  if item then
    local chooseBtn = item:getChild("chooseBtn")
    local delBtn = item:getChild("delBtn")
    local name = item:getChild("name")
    if chooseBtn and delBtn and name then
      local icon = chooseBtn:getChild("icon")
      local addIcon = chooseBtn:getChild("iconAdd")
      if icon and addIcon then
        if blockId and 0 < blockId then
          name:setVisible(true)
          delBtn:setVisible(true)
          icon:setVisible(true)
          addIcon:setVisible(false)
          local def = GetInst("TerrainEditManage"):GetBlockDefByID(blockId)
          local nameStr, id = GetInst("TerrainEditManage"):GetBlockNameAndId(def)
          if nameStr then
            name:setText(nameStr)
          else
            name:setText("")
          end
          local tex
          if id then
            tex = MiniuiGetItemIconTexture(id)
          end
          if def == nil then
            tex = MiniuiGetItemIconTexture(0)
          end
          if tex then
            icon:setTexture(tex)
          else
            icon:setVisible(false)
            delBtn:setVisible(false)
            addIcon:setVisible(true)
          end
        else
          name:setVisible(false)
          delBtn:setVisible(false)
          icon:setVisible(false)
          addIcon:setVisible(true)
        end
      end
    end
  end
end

function TerrainEditFormFrameNode:UpdateHeight(leftValue, rightValue)
  if self.widgets.minHeight then
    local text1 = GetS(9104) .. "\239\188\154" .. leftValue .. GetS(9111)
    self.widgets.minHeight:setText(text1)
  end
  if self.widgets.maxHeight then
    local text2 = GetS(9105) .. "\239\188\154" .. rightValue - 16 .. GetS(9111)
    self.widgets.maxHeight:setText(text2)
  end
  if self.widgets.hightSliderFrame then
    GetInst("TerrainEditManage"):SetLeftSliderPosByValue(self.progressName, leftValue)
    GetInst("TerrainEditManage"):SetRightSliderPosByValue(self.progressName, rightValue)
  end
  local childFormData = self.model.MainTerrain[self.currentMainTerrainIndex].ChildTerrain
  local setData = childFormData[childFormData.curChildTerrainIndex].Set
  if not setData then
    return
  end
  setData.Height.Min = leftValue
  setData.Height.Max = rightValue
end

function TerrainEditFormFrameNode:UpdateFillHeight(addNum)
  local childFormData = self.model.MainTerrain[self.currentMainTerrainIndex].ChildTerrain
  local setData = childFormData[childFormData.curChildTerrainIndex].Set
  if not setData then
    return
  end
  setData.FillHeight.Val = setData.FillHeight.Val + addNum
  if setData.FillHeight.Val < 1 then
    setData.FillHeight.Val = 1
    return false
  end
  if self.widgets.numText then
    self.widgets.numText:setText(setData.FillHeight.Val .. GetS(9111))
  end
  return true
end
