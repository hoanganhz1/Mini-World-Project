local TerrainEditMonsterFrameNode = ClassEx("TerrainEditMonsterFrameNode")

function TerrainEditMonsterFrameNode:Init(param)
  if param then
    self.parent = param.parent
    self.root = param.root
    self.model = param.model
  end
  self:Refresh()
end

function TerrainEditMonsterFrameNode:Refresh()
  if not self.inited then
    self.inited = true
    self:InitData()
    self:InitUI()
  end
end

function TerrainEditMonsterFrameNode:InitData()
  self.currentTerrainIndex = 1
end

function TerrainEditMonsterFrameNode:InitUI()
  self.widgets = {}
  if self.root then
    self.widgets.terrainList = self.root:getChild("terrainList")
    self.widgets.monsterClassList = self.root:getChild("monsterTypeList")
    self.widgets.monsterFrame = self.root:getChild("monsterFrame")
    if self.widgets.monsterFrame then
      self.widgets.monsterlist = self.widgets.monsterFrame:getChild("monsterlist")
      self.widgets.addBtn = self.widgets.monsterFrame:getChild("addBtn")
      self.widgets.delBtn = self.widgets.monsterFrame:getChild("delBtn")
    end
    self.widgets.preview = self.root:getChild("preview")
  end
  self:RegisterEvents()
  if self.widgets.preview then
    local previewManager = TerrainEditManager:GetInstancePtr():getOrInitTerrainMonsterPreView()
    if previewManager.setPreviewContent then
      previewManager:setPreviewContent(tolua.cast(self.widgets.preview, "fairygui::GComponent"))
    end
  end
end

function TerrainEditMonsterFrameNode:OnRemove()
  self:UnRegisterEvents()
  self.inited = false
  self.widgets = {}
  self.currentTerrainIndex = 1
end

function TerrainEditMonsterFrameNode:RegisterEvents()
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
  if self.widgets.monsterClassList then
    GetInst("MiniUIComponents"):setCallback(self.widgets.monsterClassList, "GList.itemRenderer", function(comp, idx, obj)
      if self.MonsterClassListCellRenderer then
        self:MonsterClassListCellRenderer(comp, idx, obj)
      end
    end)
    self.click_monsterClassList_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.monsterClassList, UIEventType_ClickItem, function(obj, context)
      if self.MonsterClassListClickItem then
        self:MonsterClassListClickItem(obj, context)
      end
    end)
  end
  if self.widgets.monsterlist then
    GetInst("MiniUIComponents"):setCallback(self.widgets.monsterlist, "GList.itemRenderer", function(comp, idx, obj)
      if self.MonsterListCellRenderer then
        self:MonsterListCellRenderer(comp, idx, obj)
      end
    end)
    self.click_monsterList_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.monsterlist, UIEventType_ClickItem, function(obj, context)
      if self.MonsterListClickItem then
        self:MonsterListClickItem(obj, context)
      end
    end)
  end
  if self.widgets.addBtn then
    self.click_addBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.addBtn, UIEventType_Click, function(obj, context)
      self:SetMonsterNum(1)
    end)
  end
  if self.widgets.delBtn then
    self.click_delBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.delBtn, UIEventType_Click, function(obj, context)
      self:SetMonsterNum(0)
    end)
  end
end

function TerrainEditMonsterFrameNode:UnRegisterEvents()
  if self.widgets.terrainList and self.click_terrainList_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.terrainList, self.click_terrainList_key)
    self.click_terrainList_key = nil
  end
  if self.widgets.monsterClassList and self.click_monsterClassList_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.monsterClassList, self.click_monsterClassList_key)
    self.click_monsterClassList_key = nil
  end
  if self.widgets.monsterlist and self.click_monsterList_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.monsterlist, self.click_monsterList_key)
    self.click_monsterList_key = nil
  end
  if self.widgets.addBtn and self.click_addBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.addBtn, self.click_addBtn_key)
    self.click_addBtn_key = nil
  end
  if self.widgets.delBtn and self.click_delBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.delBtn, self.click_delBtn_key)
    self.click_delBtn_key = nil
  end
end

function TerrainEditMonsterFrameNode:RefreshMonsterPage()
  self:RefreshTerrainList()
  self:RefreshMonsterClassList()
  self:RefreshMonsterList()
  self:RefreshMonsterPreview()
end

function TerrainEditMonsterFrameNode:RefreshTerrainList()
  if self.widgets.terrainList and self.model.monsterTerrainListData then
    local num = #self.model.monsterTerrainListData
    self.widgets.terrainList:setNumItems(num)
    self.widgets.terrainList:setSelectedIndex(self.currentTerrainIndex - 1)
  end
end

function TerrainEditMonsterFrameNode:TerrainListCellRenderer(comp, idx, obj)
  local index = idx + 1
  local cell = tolua.cast(obj, "miniui.GComponent")
  if cell then
    local cellData = self.model.monsterTerrainListData[index]
    if not cellData then
      return
    end
    local name = cell:getChild("name")
    if name then
      name:setText(GetS(cellData.nameID))
    end
  end
end

function TerrainEditMonsterFrameNode:TerrainListClickItem(obj, context)
  local index = self.widgets.terrainList:getSelectedIndex()
  self.currentTerrainIndex = index + 1
  self:RefreshMonsterClassList()
  self:RefreshMonsterList()
  self:RefreshMonsterPreview()
end

function TerrainEditMonsterFrameNode:RefreshMonsterClassList()
  if self.widgets.monsterClassList and self.model.monsterTerrainListData then
    local terrainData = self.model.monsterTerrainListData[self.currentTerrainIndex]
    local monsterClassListData = terrainData.MonsterClass
    local num = #monsterClassListData
    self.widgets.monsterClassList:setNumItems(num)
    terrainData.curClassIndex = 1
    self.widgets.monsterClassList:setSelectedIndex(0)
    if num <= 6 then
      GetInst("TerrainEditManage"):SetListTouchable(false, self.widgets.monsterClassList)
    else
      GetInst("TerrainEditManage"):SetListTouchable(true, self.widgets.monsterClassList)
    end
  end
end

function TerrainEditMonsterFrameNode:MonsterClassListCellRenderer(comp, idx, obj)
  local index = idx + 1
  local cell = tolua.cast(obj, "miniui.GComponent")
  if cell then
    local cellData = self.model.monsterTerrainListData[self.currentTerrainIndex].MonsterClass[index]
    if not cellData then
      return
    end
    local name = cell:getChild("name")
    if name then
      name:setText(GetS(cellData.nameID))
    end
  end
end

function TerrainEditMonsterFrameNode:MonsterClassListClickItem(obj, context)
  local index = self.widgets.monsterClassList:getSelectedIndex()
  local terrainData = self.model.monsterTerrainListData[self.currentTerrainIndex]
  terrainData.curClassIndex = index + 1
  self:RefreshMonsterList()
  self:RefreshMonsterPreview()
end

function TerrainEditMonsterFrameNode:RefreshMonsterList()
  if self.widgets.monsterlist and self.model.monsterTerrainListData then
    local terrainData = self.model.monsterTerrainListData[self.currentTerrainIndex]
    local monsterClassListData = terrainData.MonsterClass
    local monsterClassData = monsterClassListData[terrainData.curClassIndex]
    local monsterListData = monsterClassData.MonsterList
    local num = #monsterListData
    self.widgets.monsterlist:setNumItems(num)
    monsterClassData.curMonsterIndex = 1
    self.widgets.monsterlist:setSelectedIndex(0)
    GetInst("TerrainEditManage"):JumpToItemByIdx(self.widgets.monsterlist, 1)
  end
end

function TerrainEditMonsterFrameNode:MonsterListCellRenderer(comp, idx, obj)
  local index = idx + 1
  local cell = tolua.cast(obj, "miniui.GComponent")
  if cell then
    local terrainData = self.model.monsterTerrainListData[self.currentTerrainIndex]
    local monsterClassListData = terrainData.MonsterClass
    local monsterClassData = monsterClassListData[terrainData.curClassIndex]
    local monsterListData = monsterClassData.MonsterList
    local cellData = monsterListData[index]
    if not cellData then
      return
    end
    local monsterDef = GetInst("TerrainEditManage"):GetMonsterDefByID(cellData.MonsterID)
    if not monsterDef then
      return
    end
    local name = cell:getChild("name")
    if name then
      name:setText(monsterDef.Name)
    end
    local icon = cell:getChild("icon")
    if icon then
      MiniuiSetActorIcon(icon, monsterDef.ID)
    end
  end
end

function TerrainEditMonsterFrameNode:MonsterListClickItem(obj, context)
  local index = self.widgets.monsterlist:getSelectedIndex()
  local terrainData = self.model.monsterTerrainListData[self.currentTerrainIndex]
  local monsterClassListData = terrainData.MonsterClass
  local monsterClassData = monsterClassListData[terrainData.curClassIndex]
  monsterClassData.curMonsterIndex = index + 1
end

function TerrainEditMonsterFrameNode:RefreshMonsterPreview()
  local curTerrainIndex = self.currentTerrainIndex
  local curClassIndex = self.model.monsterTerrainListData[curTerrainIndex].curClassIndex
  local terrainID = self.model.monsterTerrainListData[curTerrainIndex].terrainID
  local typeID = self.model.monsterTerrainListData[curTerrainIndex].MonsterClass[curClassIndex].typeID
  local previewManager = TerrainEditManager:GetInstancePtr():getOrInitTerrainMonsterPreView()
  if previewManager then
    if previewManager.setBiomeMonster then
      previewManager:setBiomeMonster(terrainID, typeID)
    end
    if previewManager.updateMonsters then
      previewManager:updateMonsters()
    end
  end
end

function TerrainEditMonsterFrameNode:SetMonsterNum(nType)
  local curTerrainIndex = self.currentTerrainIndex
  local curClassIndex = self.model.monsterTerrainListData[curTerrainIndex].curClassIndex
  local curMonsterIndex = self.model.monsterTerrainListData[curTerrainIndex].MonsterClass[curClassIndex].curMonsterIndex
  local MonsterList = self.model.monsterTerrainListData[curTerrainIndex].MonsterClass[curClassIndex].MonsterList
  local terrainID = self.model.monsterTerrainListData[curTerrainIndex].terrainID
  local MonsterID = MonsterList[curMonsterIndex].MonsterID
  local monsterDef = MonsterCsv:get(MonsterID)
  local monsterType = 1
  if monsterDef ~= nil then
    monsterType = monsterDef.Type
  end
  local previewManager = TerrainEditManager:GetInstancePtr():getOrInitTerrainMonsterPreView()
  if nType == 1 then
    local addNum = 0
    if previewManager and previewManager.getNeedAddNumForShowOneMonster then
      addNum = previewManager:getNeedAddNumForShowOneMonster(1, terrainID, monsterType, MonsterID)
    end
    MonsterList[curMonsterIndex].curNum = MonsterList[curMonsterIndex].curNum + addNum
  else
    local deNum = 0
    if previewManager and previewManager.getNeedAddNumForShowOneMonster then
      deNum = previewManager:getNeedAddNumForShowOneMonster(0, terrainID, monsterType, MonsterID)
    end
    MonsterList[curMonsterIndex].curNum = MonsterList[curMonsterIndex].curNum - deNum
  end
  if 0 > MonsterList[curMonsterIndex].curNum then
    MonsterList[curMonsterIndex].curNum = 0
  end
  local def = DefMgr:getBiomeDef(terrainID)
  ModMgr:SetBiomeMonsterValByID(MonsterID, MonsterList[curMonsterIndex].curNum, def)
  self:RefreshMonsterPreview()
end
