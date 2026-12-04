local ResourceSidebarModel = Class("ResourceSidebarModel", ClassList.UIBaseModel)

function ResourceSidebarModel:Create(param)
  return ClassList.ResourceSidebarModel.new(param)
end

function ResourceSidebarModel:Init(param)
  self.super:Init(param)
  self.m_curTypeId = {}
  self.m_curTypeId[SceneEditorUIDef.MAIN_TAB.TYPE_RES] = 1
  self.m_curTypeId[SceneEditorUIDef.MAIN_TAB.TYPE_OBJECT] = 1
  self.m_curTypeId[SceneEditorUIDef.MAIN_TAB.OBJ_PLACE] = 4
  self.m_curTypeId[SceneEditorUIDef.MAIN_TAB.BASE_NODE] = 1
  self.m_curStyleId = {}
  self.m_curStyleId[SceneEditorUIDef.MAIN_TAB.TYPE_RES] = {}
  self.m_curStyleId[SceneEditorUIDef.MAIN_TAB.OBJ_PLACE] = {}
  self.m_curStyleId[SceneEditorUIDef.MAIN_TAB.BASE_NODE] = {}
  self.m_selectedResItemIndex = {}
  self.m_selectedObjItemIndex = {}
  self.m_selectedNodeItemIndex = {}
  self.m_isShowAll = false
  self.m_data = {}
  self.m_data.moreConfig = {
    {
      title = GetS(3627),
      icon = "icon_more_4"
    },
    {
      title = GetS(100999),
      icon = "icon_more_1"
    },
    {
      title = GetS(300218),
      icon = "icon_more_2"
    },
    {
      title = GetS(1000406),
      icon = "icon_more_3"
    }
  }
  self.m_tubesStatus = false
  self.m_searchStatus = false
  self.m_bagStatus = false
  self.m_objSelectNode = nil
  self.m_objOptionNode = nil
  self.m_setSelecting = false
  self.m_setSelectingCallback = nil
  self.m_setSelectingId = nil
  self.m_filterResData = {
    [10500] = true,
    [11100] = true,
    [12833] = true,
    [12834] = true,
    [12835] = true,
    [15528] = true,
    [10119] = true,
    [10120] = true,
    [10121] = true,
    [10501] = true,
    [11071] = true
  }
  self.m_newSelecting = false
  self:InitData()
end

function ResourceSidebarModel:InitData()
  self.m_data.resTypeConfig = GetInst("ResourceLibDataManager"):GetSidebarFirstClassifyConfig()
  self.m_data.objTypeConfig = GetInst("WorldObjDataManager"):GetConfig()
  self.m_objData = {}
  self.m_filterTypes = {
    [SceneEditorUIDef.OBJTYPE.AREA] = true,
    [SceneEditorUIDef.OBJTYPE.POS] = true,
    [SceneEditorUIDef.OBJTYPE.DISPLAYBOARD] = true,
    [SceneEditorUIDef.OBJTYPE.ACTOR_EGG] = true,
    [SceneEditorUIDef.OBJTYPE.ITEM] = true,
    [SceneEditorUIDef.OBJTYPE.NODE] = true
  }
  self.m_filterShowTypes = {
    [SceneEditorUIDef.OBJTYPE.AREA] = true,
    [SceneEditorUIDef.OBJTYPE.POS] = true,
    [SceneEditorUIDef.OBJTYPE.DISPLAYBOARD] = true,
    [SceneEditorUIDef.OBJTYPE.ACTOR_EGG] = true,
    [SceneEditorUIDef.OBJTYPE.ITEM] = true,
    [SceneEditorUIDef.OBJTYPE.NODE] = true
  }
end

function ResourceSidebarModel:ResetData()
end

function ResourceSidebarModel:SetCurTypeId(index)
  local tabId = GetInst("SceneEditorUIDataCenter"):GetTabId()
  if tabId == SceneEditorUIDef.MAIN_TAB.TYPE_RES or tabId == SceneEditorUIDef.MAIN_TAB.OBJ_PLACE or tabId == SceneEditorUIDef.MAIN_TAB.BASE_NODE then
    self.m_curTypeId[tabId] = index
  end
end

function ResourceSidebarModel:GetCurTypeId()
  local tabId = GetInst("SceneEditorUIDataCenter"):GetTabId()
  if tabId == SceneEditorUIDef.MAIN_TAB.TYPE_RES or tabId == SceneEditorUIDef.MAIN_TAB.OBJ_PLACE or tabId == SceneEditorUIDef.MAIN_TAB.BASE_NODE then
    return self.m_curTypeId[tabId]
  end
  return 1
end

function ResourceSidebarModel:SetCurStyleId(index)
  local tabId = GetInst("SceneEditorUIDataCenter"):GetTabId()
  if tabId == SceneEditorUIDef.MAIN_TAB.TYPE_RES or tabId == SceneEditorUIDef.MAIN_TAB.OBJ_PLACE or tabId == SceneEditorUIDef.MAIN_TAB.BASE_NODE then
    local curTypeId = self.m_curTypeId[tabId]
    self.m_curStyleId[tabId][curTypeId] = index
  end
end

function ResourceSidebarModel:GetCurStyleId()
  local tabId = GetInst("SceneEditorUIDataCenter"):GetTabId()
  if tabId == SceneEditorUIDef.MAIN_TAB.TYPE_RES or tabId == SceneEditorUIDef.MAIN_TAB.OBJ_PLACE or tabId == SceneEditorUIDef.MAIN_TAB.BASE_NODE then
    local curTypeId = self:GetCurTypeId()
    if not self.m_curStyleId[tabId][curTypeId] then
      self.m_curStyleId[tabId][curTypeId] = 1
    end
    return self.m_curStyleId[tabId][curTypeId]
  end
  return 1
end

function ResourceSidebarModel:ClearCurStyleId()
  local tabId = GetInst("SceneEditorUIDataCenter"):GetTabId()
  if tabId == SceneEditorUIDef.MAIN_TAB.OBJ_PLACE or tabId == SceneEditorUIDef.MAIN_TAB.BASE_NODE then
    self.m_curStyleId[tabId] = {}
  end
end

function ResourceSidebarModel:SaveTmpObjPlaySelectId()
  self.tmpSelectData = {
    curTypeId = self.m_curTypeId[SceneEditorUIDef.MAIN_TAB.OBJ_PLACE],
    m_curStyleId = self.m_curStyleId[SceneEditorUIDef.MAIN_TAB.OBJ_PLACE],
    m_selectedObjItemIndex = self.m_selectedObjItemIndex
  }
  self.m_selectedObjItemIndex = {}
  self.m_curStyleId[SceneEditorUIDef.MAIN_TAB.OBJ_PLACE] = {}
end

function ResourceSidebarModel:RecoveryObjPlaySelectId()
  if self.tmpSelectData then
    self.m_curTypeId[SceneEditorUIDef.MAIN_TAB.OBJ_PLACE] = self.tmpSelectData.curTypeId
    self.m_curStyleId[SceneEditorUIDef.MAIN_TAB.OBJ_PLACE] = self.tmpSelectData.m_curStyleId
    self.m_selectedObjItemIndex = self.tmpSelectData.m_selectedObjItemIndex
  end
end

function ResourceSidebarModel:GetMoreConfig()
  return self.m_data.moreConfig
end

function ResourceSidebarModel:GetMoreConfigByIndex(index)
  return self.m_data.moreConfig[index]
end

function ResourceSidebarModel:GetTubesStatus()
  return self.m_tubesStatus
end

function ResourceSidebarModel:SetTubesStatus(tubesStatus)
  self.m_tubesStatus = tubesStatus
end

function ResourceSidebarModel:GetSearchStatus()
  return self.m_searchStatus
end

function ResourceSidebarModel:SetSearchStatus(searchStatus)
  self.m_searchStatus = searchStatus
end

function ResourceSidebarModel:GetBagStatus()
  return self.m_bagStatus
end

function ResourceSidebarModel:SetBagStatus(bagStatus)
  self.m_bagStatus = bagStatus
end

function ResourceSidebarModel:GetObjSelectNode()
  return self.m_objSelectNode
end

function ResourceSidebarModel:SetObjSelectNode(objSelectNode)
  self.m_objSelectNode = objSelectNode
end

function ResourceSidebarModel:GetObjOptionNode()
  return self.m_objOptionNode
end

function ResourceSidebarModel:SetObjOptionNode(objOptionNode)
  self.m_objOptionNode = objOptionNode
end

function ResourceSidebarModel:GetResStyleData()
  GetInst("ResourceLibDataManager"):ReloadSidebarData()
  local tabId = SceneEditorUIDef.MAIN_TAB.TYPE_RES
  if GetInst("SceneEditorUIDataCenter"):GetIsInObjPlaceMode() then
    tabId = SceneEditorUIDef.MAIN_TAB.OBJ_PLACE
  elseif GetInst("SceneEditorUIDataCenter"):GetIsSceneTreeMode() then
    tabId = SceneEditorUIDef.MAIN_TAB.BASE_NODE
  end
  local curTypeId = self.m_curTypeId[tabId]
  local typeConfig = self.m_data.resTypeConfig[curTypeId]
  if curTypeId and typeConfig then
    self.m_data.resStyleData = {}
    self.m_data.resStyleDataIndex = {}
    local curStyleId = self.m_curStyleId[tabId][curTypeId]
    local styleConfig
    if curStyleId and self.m_data.resStyleConfig[curStyleId] then
      styleConfig = self.m_data.resStyleConfig[curStyleId]
    end
    local data = {}
    if not styleConfig or not styleConfig.classifyID then
      data = GetInst("ResourceLibDataManager"):GetSidebarFirstClassifyData(typeConfig.classifyID)
    else
      data = GetInst("ResourceLibDataManager"):GetSidebarSecondClassifyData(typeConfig.classifyID, styleConfig.classifyID)
    end
    if data then
      if styleConfig and styleConfig.classifyID % 10 == 9 then
        if not UGCModeMgr:IsPrefabEditScene() then
          table.insert(data, {
            add = true,
            firstClassify = typeConfig.classifyID
          })
        end
      elseif typeConfig.classifyID == 999 then
        table.insert(data, {
          add = true,
          firstClassify = typeConfig.classifyID,
          secondClassify = styleConfig.classifyID
        })
      end
      if 0 < #data then
        local count = #data
        local index = 1
        for i = count, 1, -1 do
          if data[i].resourceID then
            if not self.m_filterResData[data[i].resourceID] then
              local resourceID = data[i].resourceID
              if type(resourceID) == "number" and IsDyeableBlockLua(resourceID) then
                local defaultID = GetDefaultBlockId(resourceID)
                self.m_data.resStyleDataIndex[defaultID] = index
              else
                self.m_data.resStyleDataIndex[resourceID] = index
              end
              self.m_data.resStyleData[index] = data[i]
              index = index + 1
            end
          elseif data[i].add then
            self.m_data.resStyleData[index] = data[i]
            index = index + 1
          end
        end
      end
    end
    if GetInst("SceneEditorUIDataCenter"):GetIsInObjPlaceMode() or GetInst("SceneEditorUIDataCenter"):GetIsSceneTreeMode() then
      local params = GetInst("SceneEditorUIDataCenter"):GetSpecialModeParams()
      if params.menufilter and params.menufilter[typeConfig.classifyID] and params.menufilter[typeConfig.classifyID] ~= SceneEditorUIDef.OBJTYPE_ADDMODE_PARAM.ALL and self.m_data.resStyleData[1] then
        local fTabs = params.menufilter[typeConfig.classifyID][self.m_data.resStyleData[1].secondClassify]
        if type(fTabs) == "table" then
          local newData = {}
          local newDataIndex = {}
          local ids = {}
          for i = 1, #fTabs do
            ids[fTabs[i]] = true
          end
          local n = 0
          local resourceID = 0
          for i = 1, #self.m_data.resStyleData do
            resourceID = self.m_data.resStyleData[i].resourceID
            if resourceID and ids[resourceID] then
              n = n + 1
              newData[n] = self.m_data.resStyleData[i]
              newDataIndex[resourceID] = n
            end
          end
          self.m_data.resStyleData = newData
          self.m_data.resStyleDataIndex = newDataIndex
        end
      end
      if typeConfig and typeConfig.classifyID == SceneEditorUIDef.OBJTYPE_ADDMODE_PARAM.CLASSIFYID_ACTOR_EGG then
        local tmpData = copy_table(self.m_data.resStyleData)
        for i = 1, #tmpData do
          self:ChangEggDataToActor(tmpData[i])
        end
        self.m_data.resStyleData = tmpData
      elseif typeConfig and typeConfig.classifyID == SceneEditorUIDef.OBJTYPE_ADDMODE_PARAM.CLASSIFYID_ITEM then
        local tmpData = copy_table(self.m_data.resStyleData)
        self.m_data.resStyleData = tmpData
      end
    end
    return self.m_data.resStyleData
  end
  return nil
end

function ResourceSidebarModel:ChangEggDataToActor(data)
  if data.resourceID and data.resourceID > 10000 then
    data.resourceID = data.resourceID - 10000
    data.editAble = 0
    data.iconClick = 0
    local def = ModEditorMgr:getMonsterDefById(data.resourceID) or MonsterCsv:get(data.resourceID)
    if def then
      data.resourceName = def.Name
    end
  end
end

function ResourceSidebarModel:GetResStyleDataByIndex(index)
  if self.m_data.resStyleData and index then
    return self.m_data.resStyleData[index]
  end
  return nil
end

function ResourceSidebarModel:GetResStyleConfig()
  local tabId = GetInst("SceneEditorUIDataCenter"):GetTabId()
  local curTypeId = self.m_curTypeId[tabId]
  GetInst("SceneEditorUIDataCenter"):GetSpecialModeParams()
  local typeConfig = self.m_data.resTypeConfig[curTypeId]
  if curTypeId and typeConfig then
    self.m_data.resStyleConfig = {}
    local config = GetInst("ResourceLibDataManager"):GetSidebarSecondClassifyConfig(typeConfig.classifyID)
    if self.m_isShowAll then
      local secondConfig = {
        classifyID = 0,
        classifyString = GetS(3930),
        addButton = false,
        sortID = -1
      }
      table.insert(self.m_data.resStyleConfig, secondConfig)
    end
    for i = 1, #config do
      table.insert(self.m_data.resStyleConfig, config[i])
    end
    if GetInst("SceneEditorUIDataCenter"):GetIsInObjPlaceMode() or GetInst("SceneEditorUIDataCenter"):GetIsSceneTreeMode() then
      local params = GetInst("SceneEditorUIDataCenter"):GetSpecialModeParams()
      if params and params.menufilter and params.menufilter[typeConfig.classifyID] and params.menufilter[typeConfig.classifyID] ~= SceneEditorUIDef.OBJTYPE_ADDMODE_PARAM.ALL then
        local tb = {}
        for i = 1, #self.m_data.resStyleConfig do
          if params.menufilter[typeConfig.classifyID][self.m_data.resStyleConfig[i].classifyID] then
            table.insert(tb, self.m_data.resStyleConfig[i])
          end
        end
        self.m_data.resStyleConfig = tb
      end
    end
    return self.m_data.resStyleConfig
  end
  return nil
end

function ResourceSidebarModel:GetResToolIndex()
  for key, value in ipairs(self.m_data.resTypeConfig) do
    if value.classifyID == 4 then
      return key
    end
  end
  return nil
end

function ResourceSidebarModel:GetResStyleConfigByIndex(index)
  if self.m_data.resStyleConfig then
    return self.m_data.resStyleConfig[index]
  end
  return nil
end

function ResourceSidebarModel:GetResStyleIdBySecondClassify(secondClassify)
  for i, v in ipairs(self.m_data.resStyleConfig) do
    if v.classifyID == secondClassify then
      return i
    end
  end
  return nil
end

function ResourceSidebarModel:GetResDataIndexByResourceID(resourceID)
  if self.m_data.resStyleDataIndex then
    local index = self.m_data.resStyleDataIndex[resourceID]
    if not index and IsDyeableBlockLua(resourceID) then
      local defaultID = GetDefaultBlockId2(resourceID)
      index = self.m_data.resStyleDataIndex[defaultID]
    end
    return index
  end
  return nil
end

local specialItem = {
  [10116] = SceneEditorUIDef.OBJTYPE.AREA,
  [10117] = SceneEditorUIDef.OBJTYPE.POS,
  [10118] = SceneEditorUIDef.OBJTYPE.DISPLAYBOARD
}
local sceneNodeItem = {
  [10995] = MeshType_Cylinder,
  [10996] = MeshType_Conus,
  [10997] = MeshType_Cube,
  [10998] = MeshType_Sphere,
  [10999] = MeshType_Bevel
}

function ResourceSidebarModel:setCurItemIDByIndex(index)
  local data = self:GetResStyleDataByIndex(index)
  if data then
    if specialItem[data.resourceID] then
      GetInst("WorldObjDataManager"):CreateTriggerObj(specialItem[data.resourceID])
      CurMainPlayer:setItem(0, SHORTCUT_SINGLE_INDEX_EDIT)
    elseif data.firstClassify == 16 and data.resourceID then
      if data.secondClassify == 119 then
        TriggerObjLibMgr:SetCreateMeshType(-1)
        GetInst("SceneTreeInterface"):SetWaitCreatePrefab(data.resourceID)
      else
        TriggerObjLibMgr:SetCreateMeshType(data.resourceID)
      end
      GetInst("WorldObjDataManager"):CreateTriggerObj(SceneEditorUIDef.OBJTYPE.NODE)
      CurMainPlayer:setItem(0, SHORTCUT_SINGLE_INDEX_EDIT)
    elseif sceneNodeItem[data.resourceID] then
      TriggerObjLibMgr:SetCreateMeshType(sceneNodeItem[data.resourceID])
      GetInst("WorldObjDataManager"):CreateTriggerObj(SceneEditorUIDef.OBJTYPE.NODE)
      CurMainPlayer:setItem(0, SHORTCUT_SINGLE_INDEX_EDIT)
    else
      GetInst("WorldObjDataManager"):CreateTriggerObj(SceneEditorUIDef.OBJTYPE.NONE)
      CurMainPlayer:setItem(0, SHORTCUT_SINGLE_INDEX_EDIT)
      if GetInst("SceneEditorUIDataCenter"):GetIsInObjPlaceMode() then
        if data.resourceID then
          if data.firstClassify == SceneEditorUIDef.OBJTYPE_ADDMODE_PARAM.CLASSIFYID_ACTOR_EGG then
            local monsterID = data.resourceID
            if 0 < data.copyID then
              monsterID = data.InvolvedID
            end
            GetInst("WorldObjDataManager"):CreateTriggerObj(SceneEditorUIDef.OBJTYPE.ACTOR_EGG)
            LivingToolMgr:setSelectType(TOOL_SELECT_TYPE_MOD)
            LivingToolMgr:setSelectMonsterID(monsterID)
          elseif data.firstClassify == SceneEditorUIDef.OBJTYPE_ADDMODE_PARAM.CLASSIFYID_ITEM then
            GetInst("WorldObjDataManager"):CreateTriggerObj(SceneEditorUIDef.OBJTYPE.ITEM)
            TriggerObjLibMgr:SetDropItemType(data.resourceID)
          end
          return
        end
      elseif data.firstClassify == SceneEditorUIDef.OBJTYPE_ADDMODE_PARAM.CLASSIFYID_ITEM then
        if data.resourceID then
          GetInst("WorldObjDataManager"):CreateTriggerObj(SceneEditorUIDef.OBJTYPE.DROP)
          TriggerObjLibMgr:SetDropItemType(data.resourceID)
        end
      else
        if CurMainPlayer and CurMainPlayer.setItem and data and data.resourceID then
          CurMainPlayer:setItem(data.resourceID, SHORTCUT_SINGLE_INDEX_EDIT)
        end
        if data.resourceID and IsDyeableBlockLua(data.resourceID) then
          local index = CurMainPlayer:getCurShortcut() + CurMainPlayer:getShortcutStartIndex()
          local color = GetInst("ResourceLibDataManager"):GetBlockCacheColor(data.resourceID)
          local new_blockid, new_blockdata = Color2BlockInfo(color, data.resourceID)
          local bp = CurMainPlayer:getBackPack()
          local data = GridCopyData()
          data.resid = new_blockid
          data.num = bp:getGridNum(index)
          data.userdata_str = tostring(new_blockdata)
          bp:replaceItem_byGridCopyData(data, index)
          GetInst("SceneEditorUIDataCenter"):SetSelectAreaFillID(new_blockid)
        elseif data.resourceID and SceneEditorIsBlockID(data.resourceID) then
          GetInst("SceneEditorUIDataCenter"):SetSelectAreaFillID(data.resourceID)
        end
      end
    end
  end
end

function ResourceSidebarModel:SetResSelectedItemIndex(index)
  local tabId = GetInst("SceneEditorUIDataCenter"):GetTabId()
  local curTypeId = self.m_curTypeId[tabId]
  local tb = self.m_selectedResItemIndex
  if tabId == SceneEditorUIDef.MAIN_TAB.OBJ_PLACE then
    tb = self.m_selectedObjItemIndex
  elseif tabId == SceneEditorUIDef.MAIN_TAB.BASE_NODE then
    tb = self.m_selectedNodeItemIndex
  end
  if self.m_curStyleId[tabId] and self.m_curStyleId[tabId][curTypeId] and tb[curTypeId] then
    local curStyleId = self.m_curStyleId[tabId][curTypeId]
    tb[curTypeId][curStyleId] = index
    self:setCurItemIDByIndex(index)
  end
end

function ResourceSidebarModel:GetResSelectedItemIndex()
  local tabId = GetInst("SceneEditorUIDataCenter"):GetTabId()
  local curTypeId = self.m_curTypeId[tabId]
  if not self.m_curStyleId[tabId] then
    return 1
  end
  if not self.m_curStyleId[tabId][curTypeId] then
    return 1
  end
  local tb = self.m_selectedResItemIndex
  if tabId == SceneEditorUIDef.MAIN_TAB.OBJ_PLACE then
    tb = self.m_selectedObjItemIndex
  elseif tabId == SceneEditorUIDef.MAIN_TAB.BASE_NODE then
    tb = self.m_selectedNodeItemIndex
  end
  local curStyleId = self.m_curStyleId[tabId][curTypeId]
  if tb[curTypeId] then
    if not tb[curTypeId][curStyleId] then
      local data = self:GetResStyleDataByIndex(1)
      if data and data.add then
        data = self:GetResStyleDataByIndex(2)
        if data then
          tb[curTypeId][curStyleId] = 2
        else
          tb[curTypeId][curStyleId] = 0
        end
      else
        tb[curTypeId][curStyleId] = 1
      end
    end
  else
    tb[curTypeId] = {}
    tb[curTypeId][curStyleId] = 1
  end
  return tb[curTypeId][curStyleId]
end

function ResourceSidebarModel:GetResTypeConfig()
  self.m_data.resTypeConfig = GetInst("ResourceLibDataManager"):GetSidebarFirstClassifyConfig()
  local switch = G_CheckObjectUIShowEnable()
  if GetInst("SceneEditorUIDataCenter"):GetIsInObjPlaceMode() or GetInst("SceneEditorUIDataCenter"):GetIsSceneTreeMode() then
    local params = GetInst("SceneEditorUIDataCenter"):GetSpecialModeParams()
    if params and params.menufilter then
      local tb = {}
      for i = 1, #self.m_data.resTypeConfig do
        if (self.m_data.resTypeConfig[i].classifyID ~= 16 or switch) and params.menufilter[self.m_data.resTypeConfig[i].classifyID] then
          table.insert(tb, self.m_data.resTypeConfig[i])
        end
      end
      self.m_data.resTypeConfig = tb
    end
  end
  return self.m_data.resTypeConfig
end

function ResourceSidebarModel:GetResTypeConfigByIndex(index)
  if self.m_data.resTypeConfig then
    return self.m_data.resTypeConfig[index]
  end
  return nil
end

function ResourceSidebarModel:GetIndexByFirstClassify(firstClassify)
  for i = 1, #self.m_data.resTypeConfig do
    if self.m_data.resTypeConfig[i].classifyID == firstClassify then
      return i
    end
  end
  return nil
end

function ResourceSidebarModel:GetFilterCfg()
  local cfg = {
    {
      name = GetS(14524),
      menuType = SceneEditorUIDef.OBJTYPE.ACTOR_EGG
    },
    {
      name = GetS(12596),
      menuType = SceneEditorUIDef.OBJTYPE.ITEM
    },
    {
      name = GetS(14522),
      menuType = SceneEditorUIDef.OBJTYPE.AREA
    },
    {
      name = GetS(14523),
      menuType = SceneEditorUIDef.OBJTYPE.POS
    },
    {
      name = GetS(14539),
      menuType = SceneEditorUIDef.OBJTYPE.DISPLAYBOARD
    },
    {
      name = GetS(300444),
      menuType = SceneEditorUIDef.OBJTYPE.NODE
    }
  }
  return cfg
end

function ResourceSidebarModel:GetFilterShowData()
  return self.m_filterShowTypes
end

function ResourceSidebarModel:SetFilterShow(menuType, isOpen)
  self.m_filterShowTypes[menuType] = isOpen
  local vis = 2
  if isOpen then
    vis = 1
  end
  GetInst("UGCCommon"):UGCStandReportEvent("5008", "MINI_ADVANCEDMODEACTOR_DISPLAYACTOR", "-", "click", {standby1 = vis, standby2 = menuType})
  if menuType == SceneEditorUIDef.OBJTYPE.NODE then
  else
    GetInst("WorldObjDataManager"):SetShowEffectState(isOpen, menuType)
  end
end

function ResourceSidebarModel:GetFilterData()
  return self.m_filterTypes
end

function ResourceSidebarModel:SetFilter(menuType, isOpen)
  self.m_filterTypes[menuType] = isOpen
end

function ResourceSidebarModel:GetIsFilter(menuType)
  return self.m_filterTypes[menuType]
end

function ResourceSidebarModel:SetNotFilter()
  for key, _ in pairs(self.m_filterTypes) do
    self.m_filterTypes[key] = true
  end
end

function ResourceSidebarModel:GetIsFilterType()
  for key, _ in pairs(self.m_filterTypes) do
    self.m_filterTypes[key] = true
    if self.m_filterTypes[key] ~= true then
      return true
    end
  end
  return false
end

function ResourceSidebarModel:GetDataByTypeUUID(menuType, uuid, data)
  data = data or self.objFilterData
  if data then
    for i = 1, #data do
      if data[i].menuType == menuType and data[i].itemData then
        local item
        for j = 1, #data[i].itemData do
          item = data[i].itemData[j]
          if item.uuid == uuid then
            return item, i, j
          end
        end
      end
    end
  end
end

function ResourceSidebarModel:GetDataByTypeInstanceid(menuType, instanceid, data)
  data = data or self.objFilterData
  if data then
    for i = 1, #data do
      if data[i].menuType == menuType and data[i].itemData then
        local item
        for j = 1, #data[i].itemData do
          item = data[i].itemData[j]
          if item.instanceid == tonumber(instanceid) then
            return item, i, j
          end
        end
      end
    end
  end
end

function ResourceSidebarModel:RefreshObjData()
  local data = {}
  local tmpData = self:RefreshNormalItemData(SceneEditorUIDef.OBJTYPE.AREA)
  if tmpData then
    table.insert(data, tmpData)
  end
  tmpData = self:RefreshNormalItemData(SceneEditorUIDef.OBJTYPE.POS)
  if tmpData then
    table.insert(data, tmpData)
  end
  tmpData = self:RefreshNormalItemData(SceneEditorUIDef.OBJTYPE.DISPLAYBOARD)
  if tmpData then
    table.insert(data, tmpData)
  end
  tmpData = self:RefreshSpecicalItemData(SceneEditorUIDef.OBJTYPE.ACTOR_EGG, data)
  if tmpData then
    table.insert(data, tmpData)
  end
  tmpData = self:RefreshSpecicalItemData(SceneEditorUIDef.OBJTYPE.ITEM, data)
  if tmpData then
    table.insert(data, tmpData)
  end
  tmpData = self:AddEntityData()
  if tmpData then
    table.insert(data, tmpData)
  end
  self.objFilterData = nil
  self.m_objData = data
end

function ResourceSidebarModel:RefreshSpecicalItemData(menuType, srcTb)
  local itemData = GetInst("WorldObjDataManager"):GetObjData(menuType)
  local itemTypeMap = {}
  local list = {}
  for i = 1, #itemData do
    if itemData[i].itemType and itemData[i].itemType > 0 then
      if not itemTypeMap[itemData[i].itemType] then
        itemTypeMap[itemData[i].itemType] = {}
        table.insert(list, itemData[i].itemType)
      end
      table.insert(itemTypeMap[itemData[i].itemType], itemData[i])
    end
  end
  local itemType
  for i = 1, #list do
    itemType = list[i]
    local data = self:GetMemuData(menuType, itemType)
    if data == nil then
      data = {}
      data.isExpand = false
      data.menuType = menuType
      data.itemType = itemType
    end
    if menuType == SceneEditorUIDef.OBJTYPE.ACTOR_EGG then
      local obj = MonsterCsv:get(itemType)
      if obj then
        data.name = obj.Name
      end
    elseif menuType == SceneEditorUIDef.OBJTYPE.ITEM then
      local obj = ItemDefCsv:get(itemType)
      if obj then
        data.name = obj.Name
      end
    end
    data.itemData = itemTypeMap[itemType]
    if data.name then
      table.insert(srcTb, data)
    end
  end
end

function ResourceSidebarModel:AddEntityData()
  local proj = GetInst("SceneProjectMgr"):GetCurProject()
  if proj and GetInst("SceneTreeInterface"):IsSceneProject(proj) then
    local scene = proj:GetScene()
    if scene then
      local children = scene.children
      if 0 < #children then
        local objData = self:GetMemuData(SceneEditorUIDef.OBJTYPE.NODE, nil)
        objData = objData or {
          isExpand = false,
          menuType = SceneEditorUIDef.OBJTYPE.NODE,
          itemData = {},
          name = GetS(300444)
        }
        objData.itemData = {}
        for _, v in ipairs(children) do
          local child = {
            menuType = SceneEditorUIDef.OBJTYPE.NODE,
            resourceName = v.name,
            uuid = v.uuid,
            instanceid = v.instanceid,
            index = v.index
          }
          table.insert(objData.itemData, child)
        end
        return objData
      end
    end
  else
    return nil
  end
end

function ResourceSidebarModel:RefreshNormalItemData(menuType)
  local data = self:GetMemuData(menuType)
  local itemData = GetInst("WorldObjDataManager"):GetObjData(menuType)
  if 0 < #itemData then
    if data == nil then
      data = {}
      local cfg = GetInst("WorldObjDataManager"):GetConfig()
      for key, v in pairs(cfg[menuType]) do
        data[key] = v
      end
      data.name = data.classifyString
      data.isExpand = false
      data.menuType = menuType
      data.itemType = nil
    end
    data.itemData = itemData
    return data
  else
    return nil
  end
end

function ResourceSidebarModel:GetMemuData(menuType, itemType)
  for i = 1, #self.m_objData do
    local data = self.m_objData[i]
    if data.menuType == menuType and data.itemType == itemType then
      return data
    end
  end
end

function ResourceSidebarModel:GetItemDataByUUID(uuid)
  for i = 1, #self.m_objData do
    local data = self.m_objData[i]
    if data.itemData then
      for j = 1, #data.itemData do
        if data.itemData[j].uuid == uuid then
          return data.itemData[j], i, j
        end
      end
    end
  end
end

function ResourceSidebarModel:GetFilterObjData()
  local data = {}
  for i = 1, #self.m_objData do
    local objData = self.m_objData[i]
    if objData.itemData and self.m_filterTypes[objData.menuType] then
      table.insert(data, objData)
    end
  end
  self.objFilterData = data
  return data
end

function ResourceSidebarModel:GetAllObjData()
  return self.m_objData
end

function ResourceSidebarModel:GetObjDataByType(itemType)
  local data = {}
  for i = 1, #self.m_objData do
    local objData = self.m_objData[i]
    if objData.itemData and itemType == objData.menuType then
      table.insert(data, objData)
    end
  end
  return data
end

function ResourceSidebarModel:SearchObj(text)
  local resultTmp = {}
  if text == nil or text == "" then
    return resultTmp
  end
  local srcData
  if GetInst("SceneEditorUIDataCenter"):GetIsObjSelectMode() then
    local params = GetInst("SceneEditorUIDataCenter"):GetSpecialModeParams()
    if params and params.objSelectType ~= nil then
      srcData = self:GetObjDataByType(params.objSelectType)
    end
  end
  if srcData == nil then
    srcData = self.m_objData
  end
  for i = 1, #srcData do
    local data = srcData[i]
    resultTmp[i] = false
    if data.itemData then
      for j = 1, #data.itemData do
        if string.find(data.itemData[j].resourceName, text) ~= nil then
          if resultTmp[i] == false then
            resultTmp[i] = {}
            for key, value in pairs(data) do
              resultTmp[i][key] = value
            end
            resultTmp[i].itemData = {}
            resultTmp[i].isExpand = true
          end
          table.insert(resultTmp[i].itemData, data.itemData[j])
        end
      end
    end
  end
  local result = {}
  for i = 1, #resultTmp do
    if resultTmp[i] then
      table.insert(result, resultTmp[i])
    end
  end
  return result
end

function ResourceSidebarModel:RefreshTriggerObjName(srcData)
  local data = self:GetItemDataByUUID(srcData.uuid)
  if data then
    data.resourceName = srcData.resourceName
  end
end

function ResourceSidebarModel:GetObjData(curTypeId)
  return GetInst("WorldObjDataManager"):GetObjData(curTypeId)
end

function ResourceSidebarModel:SetSelectingCallBack(callback)
  self.m_setSelecting = true
  self.m_setSelectingCallback = callback
end

function ResourceSidebarModel:SetNewSelecting(callback)
  self.m_newSelecting = true
  self.m_setSelectingCallback = callback
end

function ResourceSidebarModel:DisSelecting()
  self.m_setSelecting = false
  self.m_newSelecting = false
  self.m_setSelectingCallback = nil
  self.m_setSelectingId = nil
  GetInst("ResourceLibDataManager"):ChangeCheckBlockState(false)
end

function ResourceSidebarModel:GetSelectingCallback()
  return self.m_setSelectingCallback
end

function ResourceSidebarModel:IsSelectingMode()
  return self.m_setSelecting
end

function ResourceSidebarModel:IsNewSelectingMode()
  return self.m_newSelecting
end

function ResourceSidebarModel:SetSelectingId(id)
  self.m_setSelectingId = id
end

function ResourceSidebarModel:GetSelectingId()
  return self.m_setSelectingId
end

function ResourceSidebarModel:isEdit(itemID, itemData, curType)
  if not itemData and itemID then
    if curType and curType == "actor" then
      local def = ModEditorMgr:getMonsterDefById(itemID) or MonsterCsv:get(itemID)
      if def and def.gamemod and def.CopyID > 0 then
        local customItemCount = ModMgr:getItemCount()
        for i = 1, customItemCount do
          local modItemDef = ModMgr:tryGetItemDefByIndex(i - 1)
          if modItemDef and modItemDef.InvolvedID == itemID then
            local isEnableEdit = GetInst("PluginDataManager"):GetPluginEdit(def.gamemod)
            if isEnableEdit then
              return true
            end
            return false
          end
        end
      else
        itemID = itemID + 10000
      end
    end
    local itemDef = DefMgr:getItemDef(itemID)
    if itemDef then
      local configDef = GetInst("ResourceLibDataManager"):GetDataConfigDef(1, 1, itemDef.ResType or 0)
      if configDef then
        local editType = GetInst("ResourceLibDataManager"):GetItemEditType(configDef.FirstClassifyID, itemID)
        itemData = {}
        itemData.editAble = configDef.Editable
        itemData.editType = editType
      end
    end
  end
  if itemData then
    if itemData.editAble and 0 < itemData.editAble and itemData.editType and 0 < itemData.editType and not self:IsSelectingMode() and UGCModeMgr:GetToolType() ~= UGCTOOLTYPE_REMOVEBLOCK then
      return true
    end
  else
    return false
  end
  return false
end
