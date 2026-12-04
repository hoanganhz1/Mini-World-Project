local ModsLibSelectorMgr = Class("ModsLibSelectorMgr")
local instance

function ModsLibSelectorMgr:GetInst()
  if instance == nil then
    instance = ClassList.ModsLibSelectorMgr.instance()
  end
  return instance
end

function ModsLibSelectorMgr:Init(param)
  self.define = {}
  self.define.SelectorType = {}
  self.define.SelectorType = {}
  self.define.SelectorType.Block = 1
  self.define.SelectorType.Actor = 2
  self.define.SelectorType.Item = 3
  self.define.SelectorType.Recipe = 4
  self.define.SelectorType.Smelt = 5
  self.define.SelectorType.Plot = 6
  self.define.SelectorType.Status = 7
  self.define.SelectorType.CustomStatus = 1007
  self.define.SelectorType.Effect = 8
  self.define.SelectorType.BlockSurface = 10
  self.define.SelectorType.LivingModel = 11
  self.define.SelectorType.Ammo = 12
  self.define.SelectorType.LivingFeature = 13
  self.define.SelectorType.ItemModel = 14
  self.define.SelectorType.ItemSkill = 15
  self.define.SelectorType.PlotIcon = 16
  self.define.SelectorType.PlotTarget = 17
  self.define.SelectorType.StateIcon = 18
  self.define.SelectorType.SoundEffect = 19
  self.define.SelectorType.SpecialEffect = 20
  self.define.SelectorType.ImageLib = 21
  self.define.SelectorCfg = {
    [self.define.SelectorType.Block] = {
      titlename = GetS(3960, GetS(3931)),
      tabbtnnameIDList = {
        3961,
        3962,
        3963,
        16100,
        3627
      },
      tempbtnName = GetS(3644, GetS(3931)),
      hasNewBtn = false,
      getConfigList = function(isTemp)
        return GetInst("ModsLibDataManager"):GetBlockConfList(isTemp)
      end,
      funcLoadOriginalDef = function()
        return self:LoadOriginalDef_Block()
      end,
      getModDataList = function()
        return GetInst("ModsLibDataManager"):GetBlockList()
      end
    },
    [self.define.SelectorType.Actor] = {
      titlename = GetS(3960, GetS(3932)),
      tabbtnnameIDList = {
        3964,
        3965,
        3966,
        16100,
        3627
      },
      tempbtnName = GetS(3644, GetS(3932)),
      hasNewBtn = true,
      getConfigList = function(isTemp)
        return GetInst("ModsLibDataManager"):GetActorConfList(isTemp)
      end,
      getModDataList = function()
        return GetInst("ModsLibDataManager"):GetActorList()
      end
    },
    [self.define.SelectorType.Item] = {
      titlename = GetS(3960, GetS(3933)),
      tabbtnnameIDList = {
        3755,
        3756,
        3757,
        3013,
        16100,
        3627
      },
      tempbtnName = GetS(3644, GetS(3933)),
      hasNewBtn = true,
      getConfigList = function(isTemp)
        return GetInst("ModsLibDataManager"):GetItemConfList(isTemp)
      end,
      getModDataList = function()
        return GetInst("ModsLibDataManager"):GetItemList()
      end
    },
    [self.define.SelectorType.Status] = {
      titlename = GetS(3960, GetS(9550)),
      tabbtnnameIDList = {
        3755,
        1150,
        1151,
        1152,
        1152,
        1152
      },
      tempbtnName = GetS(3644, GetS(9550)),
      hasNewBtn = true,
      viewType = 2,
      getConfigList = function(isTemp)
        return GetInst("ModsLibDataManager"):GetStatusConfList(isTemp)
      end,
      getModDataList = function()
        return GetInst("ModsLibDataManager"):GetStatusList()
      end,
      SetSelectorInfoIcon = function(cell, id)
        if cell and id then
          local configNode = self.define.SelectorCfg[self.define.SelectorType.StateIcon]
          local iconDef = DefMgr:getIconLibDef(id)
          if iconDef and iconDef.Type then
            cell:setIcon("ui/" .. configNode.filePath[iconDef.Type] .. "/" .. iconDef.IconName .. ".png")
          end
        end
      end
    },
    [self.define.SelectorType.CustomStatus] = {
      titlename = GetS(3960, GetS(9550)),
      tabbtnnameIDList = {
        3755,
        1150,
        1151,
        1152,
        4544,
        1152
      },
      tempbtnName = GetS(3644, GetS(9550)),
      hasNewBtn = true,
      viewType = 2,
      getConfigList = function(isTemp)
        local filterlist = {}
        local statuslist = GetInst("ModsLibDataManager"):GetStatusCustomConfList(isTemp, self.data.isSelectAllMod)
        local needFilter = GetInst("ModsLibPkgManager"):IsNeedFilterCustomItem()
        if needFilter then
          local add = false
          local list = GetInst("ModsLibPkgManager"):SelectCustomStatusPlugins()
          for key, value in pairs(statuslist) do
            if value.CopyID and value.CopyID > 0 then
              for k, v in pairs(list) do
                if v.ID == value.ID then
                  add = true
                  break
                end
              end
              if add then
                table.insert(filterlist, value)
              end
            else
              table.insert(filterlist, value)
            end
          end
        end
        return needFilter and filterlist or statuslist
      end,
      SetSelectorInfoIcon = function(cell, id)
        if cell and id then
          local configNode = self.define.SelectorCfg[self.define.SelectorType.StateIcon]
          local iconDef = DefMgr:getIconLibDef(id)
          if iconDef and iconDef.Type then
            cell:setIcon("ui/" .. configNode.filePath[iconDef.Type] .. "/" .. iconDef.IconName .. ".png")
          end
        end
      end
    },
    [self.define.SelectorType.Effect] = {
      viewType = 2,
      titlename = GetS(25402),
      tabbtnnameIDList = {25400, 25401},
      getConfigList = function(isTemp)
        local ConfList = GetInst("ModsLibDataManager"):GetStatusEffectConfList()
        for i = 1, #ConfList do
          local uilist = {}
          for k = 1, 5 do
            local effectParam = ConfList[i].EffectParam[k - 1]
            table.insert(uilist, {
              Type = effectParam.UIType,
              CurValue = effectParam.Default,
              StringId = effectParam.DescStringID
            })
          end
          local descstr = GetInst("ModsLibDataManager"):GetFeatureUiDescStr(ConfList[i], uilist)
          ConfList[i].DescTreatment = descstr
        end
        return ConfList
      end
    },
    [self.define.SelectorType.Recipe] = {
      titlename = GetS(3960, GetS(1231)),
      tempbtnName = GetS(3644, GetS(1231)),
      tabbtnnameIDList = {
        2135,
        2136,
        2137,
        2138,
        2139,
        2140,
        2141
      },
      hasNewBtn = true,
      getConfigList = function(isTemp)
        return GetInst("ModsLibDataManager"):GetRepiceConfList(isTemp)
      end,
      getModDataList = function()
        return GetInst("ModsLibDataManager"):GetRepiceList()
      end
    },
    [self.define.SelectorType.Smelt] = {
      titlename = GetS(3960, GetS(1230)),
      tempbtnName = GetS(3644, GetS(1230)),
      tabbtnnameIDList = {
        9060,
        9061,
        9062,
        9063
      },
      hasNewBtn = true,
      getConfigList = function(isTemp)
        return GetInst("ModsLibDataManager"):GetSmeltingConfList(isTemp)
      end,
      getModDataList = function()
        return GetInst("ModsLibDataManager"):GetSmeltingList()
      end
    },
    [self.define.SelectorType.Plot] = {
      titlename = GetS(3960, GetS(11006)),
      tempbtnName = GetS(3644, GetS(11006)),
      tabbtnnameIDList = {
        3755,
        3756,
        3757,
        3013,
        16100,
        3627
      },
      hasNewBtn = true,
      getConfigList = function(isTemp)
        return GetInst("ModsLibDataManager"):GetPlotConfList(isTemp)
      end,
      getModDataList = function()
        return GetInst("ModsLibDataManager"):GetPlotList()
      end
    },
    [self.define.SelectorType.BlockSurface] = {
      titlename = GetS(4549),
      tabbtnnameIDList = {
        3961,
        3962,
        3963,
        16100,
        3627
      },
      funcLoadOriginalDef = function()
        return self:LoadOriginalDef_BlockSurface()
      end
    },
    [self.define.SelectorType.ItemModel] = {
      titlename = GetS(3759),
      tabbtnnameIDList = {
        3755,
        3756,
        3757,
        100006,
        16100,
        3627
      },
      funcLoadOriginalDef = function()
        return self:LoadOriginalDef_ItemModel()
      end
    },
    [self.define.SelectorType.StateIcon] = {
      titlename = GetS(3960, GetS(11094)),
      tabbtnnameIDList = {
        25601,
        25602,
        25603,
        25604
      },
      filePath = {
        "bufficons",
        "itemskillicons",
        "aiicons",
        "animact"
      },
      getConfigList = function(isTemp)
        return GetInst("ModsLibDataManager"):GetIconLibConfList()
      end
    }
  }
  self.data = {}
  self.data.openType = 1
  self.data.curSelectorType = nil
  self.data.isTemp = false
  self.data.cellicon = nil
  self.data.OriginalInfo = {}
  self.data.paramList = {}
  self.data.curShowTabList = {}
  self.data.curShowCellDataList = {}
  self.data.isSelectAllMod = false
end

function ModsLibSelectorMgr:OpenSelector(SelectorType, isTemp, cellicon, filter, SelectAllMod)
  print("OpenSelector:SelectorType = ", SelectorType)
  local thread_event = "ModsLibSelector"
  self.data.curSelectorType = SelectorType
  self.data.openType = 1
  self.data.isTemp = isTemp
  self.data.cellicon = cellicon
  self.data.isSelectAllMod = SelectAllMod or false
  
  local function OnClose(strType, curTabIndex, curCellIndex)
    local ret = {
      tabIndex = 0,
      cellIndex = 0,
      strType = "cancel"
    }
    if "ok" == strType then
      ret.tabIndex = curTabIndex
      ret.cellIndex = curCellIndex
      ret.strType = "ok"
      if self.data.cellicon then
        self:SetCellIcon(self.data.cellicon, curTabIndex, curCellIndex, SelectorType)
      end
      if ChooseOriginalType == "ai_buff" then
        local param = self.data.paramList[SelectorType]
        local index = param.tablist[ret.tabIndex].datalist[ret.cellIndex].ID
        local feature_item_data = CurEditFeatureItemData
        local feature_item_uidata = GetFeatureTableItem(feature_item_data.name)
        local param_uidata = feature_item_uidata.Parameters[CurEditFeatureParamIndex]
        param_uidata.Save(feature_item_data, param_uidata.Name, index)
        local ctrl = GetInst("MiniUIManager"):GetCtrl("FeatureEditFrame")
        if ctrl and ctrl.UpdateByParam then
          ctrl:UpdateByParam()
        end
      end
    end
    threadpool:notify(thread_event, ErrorCode.OK, ret)
  end
  
  local param = self:GetParamByType(SelectorType)
  if param then
    if filter and param.tablist then
      self.curShowTabList = filter(param.tablist)
    else
      self.curShowTabList = param.tablist
    end
    param.OnClose = OnClose
    GetInst("MiniUIManager"):OpenUI("SelectorFrame", "miniui/miniworld/ugc_selector", "SelectorFrameAutoGen", param)
    local code, ret = threadpool:wait(thread_event, 10000000)
    local id = 0
    if ErrorCode.OK == code and "ok" == ret.strType and ret and 0 < ret.tabIndex and 0 < ret.cellIndex then
      local param = self.data.paramList[SelectorType]
      id = param.tablist[ret.tabIndex].datalist[ret.cellIndex].ID
      return ret.strType, id, ret
    end
  end
  return 0
end

function ModsLibSelectorMgr:PublicSetCellIcon(SelectorType, cellicon, id, def, extraData)
  if SelectorType == self.define.SelectorType.Block or SelectorType == self.define.SelectorType.Item or SelectorType == self.define.SelectorType.BlockSurface then
    SetItemIcon(cellicon, id)
  elseif SelectorType == self.define.SelectorType.Actor then
    def = def or MonsterCsv:get(id)
    if def then
      if tonumber(def.ModelType) == 3 then
        local model = string.sub(def.Model, 2, string.len(def.Model))
        if isMapMod then
          AvatarSetIconByID(def, cellicon)
        else
          AvatarSetIconByIDEx(model, cellicon)
        end
      elseif tonumber(def.ModelType) == MONSTER_CUSTOM_MODEL then
        SetModelIcon(cellicon, def.Model, ACTOR_MODEL)
      elseif tonumber(def.ModelType) == MONSTER_FULLY_CUSTOM_MODEL then
        SetModelIcon(cellicon, def.Model, FULLY_ACTOR_MODEL)
      elseif tonumber(def.ModelType) == MONSTER_IMPORT_MODEL then
        SetModelIcon(cellicon, def.Model, IMPORT_ACTOR_MODEL)
      else
        SetActorIcon(cellicon, def.ID)
      end
    end
  elseif SelectorType == self.define.SelectorType.Recipe then
    def = def or DefMgr:getCraftingDef(id)
    if def then
      SetItemIcon(cellicon, def.ResultID)
    end
  elseif SelectorType == self.define.SelectorType.Smelt then
    def = def or DefMgr:getFurnaceDef(id)
    if def then
      SetItemIcon(cellicon, def.MaterialID)
    end
  elseif SelectorType == self.define.SelectorType.Plot then
    def = def or DefMgr:getNpcPlotDef(id)
    if def then
      NpcPlot_SetPlotIcon(cellicon, def.Icon)
    end
  elseif SelectorType == self.define.SelectorType.Status then
    local path = GetInst("ModsLibDataManager"):GetStatusIconPath(id)
    if path ~= "" then
      cellicon:SetTexture(path, true)
    end
  elseif SelectorType == self.define.SelectorType.CustomStatus then
    local path = GetInst("ModsLibDataManager"):GetStatusIconPath(id)
    if path ~= "" then
      cellicon:SetTexture(path, true)
    else
      def = def or DefMgr:getBuffDef(id)
      if def and def.Status and def.Status.IconID then
        local configNode = self.define.SelectorCfg[self.define.SelectorType.StateIcon]
        local iconDef = DefMgr:getIconLibDef(def.Status.IconID)
        if iconDef and iconDef.Type then
          cellicon:SetTexture("ui/" .. configNode.filePath[iconDef.Type] .. "/" .. iconDef.IconName .. ".png", true)
        end
      end
    end
  elseif SelectorType == self.define.SelectorType.Effect then
    def = def or DefMgr:getBuffEffectDef(id)
    if def then
      cellicon:SetTexture("ui/bufficons/" .. def.IconName .. ".png", true)
    end
  elseif SelectorType == self.define.SelectorType.ItemModel then
    if id and 0 < id then
      SetItemIcon(cellicon, id)
    elseif extraData and extraData.custommodel and extraData.modelType then
      if extraData.modelType == "custommodel" then
        SetModelIcon(cellicon, extraData.custommodel, WEAPON_MODEL)
      elseif extraData.modelType == "fullycustommodel" then
        SetModelIcon(cellicon, extraData.custommodel, FULLY_ITEM_MODEL)
      elseif extraData.modelType == "importcustommodel" then
        SetModelIcon(cellicon, extraData.custommodel, IMPORT_ACTOR_MODEL)
      end
    end
  elseif SelectorType == self.define.SelectorType.StateIcon then
    local configNode = self.define.SelectorCfg[SelectorType]
    def = def or DefMgr:getIconLibDef(id)
    if def and def.Type then
      cellicon:SetTexture("ui/" .. configNode.filePath[def.Type] .. "/" .. def.IconName .. ".png", true)
    end
  elseif SelectorType == self.define.SelectorType.SoundEffect then
    if 0 < id then
      local def = DefMgr:getSoundDef(id)
      if def then
        local prePath = "ui/sounds/"
        local iconPath = prePath .. def.IconName .. ".png"
        cellicon:SetTexture(iconPath, true)
      end
    end
  elseif SelectorType == self.define.SelectorType.SpecialEffect then
    if 0 < id then
      local def = DefMgr:getParticleDef(id)
      local path
      if def then
        path = "ui/particlesicons/" .. def.IconName .. ".png"
      end
      if path then
        cellicon:SetTexture(path, true)
      end
    end
  else
    if SelectorType == self.define.SelectorType.ImageLib and id then
      local _pGLoader = GLoader:create()
      GetInst("UIEditorPicSelectorMgr"):setCellIconById(id, _pGLoader)
      CustomPicMgr:SetTextureFromGLoader(tolua.cast(_pGLoader, "fairygui::GLoader"), cellicon:GetName())
    else
    end
  end
end

function ModsLibSelectorMgr:MiniUIPublicSetCellIcon(SelectorType, cellicon, id, def, extraData)
  if SelectorType == self.define.SelectorType.Block or SelectorType == self.define.SelectorType.Item or SelectorType == self.define.SelectorType.BlockSurface then
    MiniuiSetItemIcon(id, cellicon, true)
  elseif SelectorType == self.define.SelectorType.Actor then
    def = def or MonsterCsv:get(id)
    if def then
      if tonumber(def.ModelType) == 3 then
        local model = string.sub(def.Model, 2, string.len(def.Model))
        if isMapMod then
          MiniuiAvatarSetIconByID(def, cellicon)
        else
          MiniuiAvatarSetIconByIDEx(model, cellicon)
        end
      elseif tonumber(def.ModelType) == MONSTER_CUSTOM_MODEL then
        MiniuiSetModelIcon(cellicon, def.Model, ACTOR_MODEL)
      elseif tonumber(def.ModelType) == MONSTER_FULLY_CUSTOM_MODEL then
        MiniuiSetModelIcon(cellicon, def.Model, FULLY_ACTOR_MODEL)
      elseif tonumber(def.ModelType) == MONSTER_IMPORT_MODEL then
        MiniuiSetModelIcon(cellicon, def.Model, IMPORT_ACTOR_MODEL)
      else
        MiniuiSetActorIcon(cellicon, def.ID)
      end
    end
  elseif SelectorType == self.define.SelectorType.Recipe then
    def = def or DefMgr:getCraftingDef(id)
    if def then
      MiniuiSetItemIcon(def.ResultID, cellicon)
    end
  elseif SelectorType == self.define.SelectorType.Smelt then
    def = def or DefMgr:getFurnaceDef(id)
    if def then
      MiniuiSetItemIcon(def.MaterialID, cellicon)
    end
  elseif SelectorType == self.define.SelectorType.Plot then
    def = def or DefMgr:getNpcPlotDef(id)
    if def then
      MiniuiNpcPlotSetPlotIcon(cellicon, def.Icon)
    end
  elseif SelectorType == self.define.SelectorType.Status then
    local path = GetInst("ModsLibDataManager"):GetStatusIconPath(id)
    if path ~= "" then
      cellicon:setIcon(path)
    end
  elseif SelectorType == self.define.SelectorType.CustomStatus then
    local path = GetInst("ModsLibDataManager"):GetStatusIconPath(id)
    if path ~= "" then
      cellicon:setIcon(path)
    else
      def = def or DefMgr:getBuffDef(id)
      if def and def.Status and def.Status.IconID then
        local configNode = self.define.SelectorCfg[self.define.SelectorType.StateIcon]
        local iconDef = DefMgr:getIconLibDef(def.Status.IconID)
        if iconDef and iconDef.Type then
          cellicon:setIcon("ui/" .. configNode.filePath[iconDef.Type] .. "/" .. iconDef.IconName .. ".png")
        end
      end
    end
  elseif SelectorType == self.define.SelectorType.Effect then
    def = def or DefMgr:getBuffEffectDef(id)
    if def then
      cellicon:setIcon("ui/bufficons/" .. def.IconName .. ".png")
    end
  elseif SelectorType == self.define.SelectorType.ItemModel then
    if id and 0 < id then
      MiniuiSetItemIcon(id, cellicon)
    elseif extraData and extraData.custommodel and extraData.modelType then
      if extraData.modelType == "custommodel" then
        MiniuiSetModelIcon(cellicon, extraData.custommodel, WEAPON_MODEL)
      elseif extraData.modelType == "fullycustommodel" then
        MiniuiSetModelIcon(cellicon, extraData.custommodel, FULLY_ITEM_MODEL)
      elseif extraData.modelType == "importcustommodel" then
        MiniuiSetModelIcon(cellicon, extraData.custommodel, IMPORT_ACTOR_MODEL)
      end
    end
  elseif SelectorType == self.define.SelectorType.StateIcon then
    local configNode = self.define.SelectorCfg[SelectorType]
    def = def or DefMgr:getIconLibDef(id)
    if def and def.Type then
      cellicon:setIcon("ui/" .. configNode.filePath[def.Type] .. "/" .. def.IconName .. ".png")
    end
  elseif SelectorType == self.define.SelectorType.SoundEffect then
    if 0 < id then
      local def = DefMgr:getSoundDef(id)
      if def then
        local prePath = "ui/sounds/"
        local iconPath = prePath .. def.IconName .. ".png"
        cellicon:setIcon(iconPath)
      end
    end
  elseif SelectorType == self.define.SelectorType.SpecialEffect then
    if 0 < id then
      local def = DefMgr:getParticleDef(id)
      local path
      if def then
        path = "ui/particlesicons/" .. def.IconName .. ".png"
      end
      if path then
        cellicon:setIcon(path)
      end
    end
  else
    if SelectorType == self.define.SelectorType.ImageLib and id then
      GetInst("UIEditorPicSelectorMgr"):setCellIconById(id, cellicon)
    else
    end
  end
end

function ModsLibSelectorMgr:GetParamByType(SelectorType)
  repeat
    do break end -- pseudo-goto
    if self.data.paramList[SelectorType] then
      return self.data.paramList[SelectorType]
  until true
  else
    local param = self:OrganizeParamByType(SelectorType)
    if param and param.titlename and param.SetIcon and param.tablist then
      self.data.paramList[SelectorType] = param
      return param
    end
  end
  return nil
end

function ModsLibSelectorMgr:OrganizeParamByType(SelectorType)
  local param = {}
  local configNode = self.define.SelectorCfg[SelectorType]
  if configNode.funcLoadOriginalDef then
    param.tablist = configNode.funcLoadOriginalDef()
  elseif configNode.getConfigList then
    param.tablist = self:LoadOriginalDef_Common(SelectorType)
  end
  param.titlename = configNode.titlename
  
  function param.SetIcon(cellicon, tabIndex, cellIndex)
    self:SetMiniUICellIcon(cellicon, tabIndex, cellIndex)
  end
  
  if configNode.SetSelectorInfoIcon then
    param.SetSelectorInfoIcon = configNode.SetSelectorInfoIcon
  end
  if self.data.isTemp then
    param.titlename = GetS(3640)
  end
  if configNode.viewType then
    param.viewType = configNode.viewType
  else
    local num = param.tablist and #param.tablist
    param.viewType = 1 < num and 1 or 0
  end
  return param
end

function ModsLibSelectorMgr:SetCellIcon(cellicon, tabIndex, cellIndex, SelectorType)
  if cellicon and 0 < cellIndex then
    SelectorType = SelectorType or self.data.curSelectorType
    local info = {}
    if self.data.openType == 1 then
      local tablist = self.curShowTabList
      if tablist and tablist[tabIndex] and tablist[tabIndex].datalist then
        info = tablist[tabIndex].datalist[cellIndex]
      end
    elseif self.data.openType == 2 then
      local celldatalist = self.data.curShowCellDataList
      if celldatalist then
        info = celldatalist[cellIndex]
      end
    end
    if info and info.ID and info.def then
      local id = info.ID
      local iconFile = info.iconFile
      self:PublicSetCellIcon(SelectorType, cellicon, id, info.def)
    end
  end
end

function ModsLibSelectorMgr:SetMiniUICellIcon(cellicon, tabIndex, cellIndex, SelectorType)
  if cellicon and 0 < cellIndex then
    SelectorType = SelectorType or self.data.curSelectorType
    local info = {}
    if self.data.openType == 1 then
      local tablist = self.curShowTabList
      if tablist and tablist[tabIndex] and tablist[tabIndex].datalist then
        info = tablist[tabIndex].datalist[cellIndex]
      end
    elseif self.data.openType == 2 then
      local celldatalist = self.data.curShowCellDataList
      if celldatalist then
        info = celldatalist[cellIndex]
      end
    end
    if info and info.ID and info.def then
      local id = info.ID
      self:MiniUIPublicSetCellIcon(SelectorType, cellicon, id, info.def)
    end
  end
end

function ModsLibSelectorMgr:FormatOriginalInfo(OriginalDefList, SelectorType)
  print("FormatOriginalInfo:")
  local formatDataList = {}
  
  local function setFormatDataList(def, nEditType)
    local IsTemplate = def.IsTemplate
    if self.data.isTemp and IsTemplate then
      nEditType = 4
    end
    if 0 < nEditType then
      if nil == formatDataList[nEditType] then
        formatDataList[nEditType] = {}
      end
      local node = {}
      node.def = def
      node.ID = def.ID
      node.Name = ""
      if SelectorType == self.define.SelectorType.Recipe then
        local itemDef = ModEditorMgr:getItemDefById(def.ResultID)
        itemDef = itemDef or ItemDefCsv:get(def.ResultID)
        if itemDef then
          node.Name = itemDef.Name
        end
      elseif SelectorType == self.define.SelectorType.Smelt then
        local itemDef = ModEditorMgr:getItemDefById(def.MaterialID)
        itemDef = itemDef or ItemDefCsv:get(def.MaterialID)
        if itemDef then
          node.Name = itemDef.Name
        end
      elseif SelectorType == self.define.SelectorType.Plot then
        node.Name = ConvertDialogueStr(def.Name)
      else
        node.Name = def.Name
      end
      table.insert(formatDataList[nEditType], node)
    end
  end
  
  if OriginalDefList then
    for i = 1, #OriginalDefList do
      local def = OriginalDefList[i]
      local editTypeNum = 0
      if def.getEditTypeNum and def.getEditTypeByIndex then
        editTypeNum = def:getEditTypeNum()
        if 0 < editTypeNum then
          for index = 1, editTypeNum do
            local nEditType = def:getEditTypeByIndex(index - 1)
            setFormatDataList(def, nEditType)
          end
        end
      else
        local nEditType = def.EditType or 1
        if type(nEditType) == "number" then
          setFormatDataList(def, nEditType)
        end
      end
    end
  end
  return formatDataList
end

function ModsLibSelectorMgr:FormatTabList(tabbtnnameList, formatDataList)
  local tablist = {}
  if tabbtnnameList and formatDataList then
    local tabIndex = 1
    for i = 1, #tabbtnnameList do
      if formatDataList[i] then
        tablist[tabIndex] = {}
        tablist[tabIndex].btnname = GetS(tabbtnnameList[i])
        tablist[tabIndex].datalist = formatDataList[i]
        tabIndex = tabIndex + 1
      end
    end
  end
  return tablist
end

function ModsLibSelectorMgr:LoadOriginalDef_Common(SelectorType)
  print("LoadOriginalDef_Common:")
  local configNode = self.define.SelectorCfg[SelectorType]
  local tablist = {}
  if configNode then
    local OriginalDefList = {}
    local configlist = configNode.getConfigList(self.data.isTemp)
    if configlist and 0 < #configlist then
      for i = 1, #configlist do
        table.insert(OriginalDefList, configlist[i])
      end
    end
    local tabbtnnameIDList = configNode.tabbtnnameIDList
    local formatDataList = self:FormatOriginalInfo(OriginalDefList, SelectorType)
    tablist = self:FormatTabList(tabbtnnameIDList, formatDataList)
  end
  return tablist
end

function ModsLibSelectorMgr:LoadOriginalDef_Block()
  print("LoadOriginalDef_Block:")
  self.data.OriginalInfo.block = {}
  local configlist = GetInst("ModsLibDataManager"):GetBlockConfList(self.data.isTemp)
  if configlist and 0 < #configlist then
    for i = 1, #configlist do
      table.insert(self.data.OriginalInfo.block, configlist[i])
    end
  end
  local configNode = self.define.SelectorCfg[self.define.SelectorType.Block]
  local tabbtnnameIDList = configNode.tabbtnnameIDList
  local formatDataList = self:FormatOriginalInfo(self.data.OriginalInfo.block, self.define.SelectorType.Block)
  local tablist = self:FormatTabList(tabbtnnameIDList, formatDataList)
  self.data.OriginalInfo.block = tablist
  return tablist
end

function ModsLibSelectorMgr:LoadOriginalDef_BlockSurface()
  print("LoadOriginalDef_BlockSurface:")
  self.data.OriginalInfo.blocksurface = {}
  local configlist = GetInst("ModsLibDataManager"):GetBlockConfList(self.data.isTemp)
  if configlist and 0 < #configlist then
    for i = 1, #configlist do
      table.insert(self.data.OriginalInfo.blocksurface, configlist[i])
    end
  end
  local configNode = self.define.SelectorCfg[self.define.SelectorType.BlockSurface]
  local tabbtnnameIDList = configNode.tabbtnnameIDList
  local formatDataList = self:FormatOriginalInfo(self.data.OriginalInfo.blocksurface, self.define.SelectorType.BlockSurface)
  local tablist = self:FormatTabList(tabbtnnameIDList, formatDataList)
  self.data.OriginalInfo.blocksurface = tablist
  return tablist
end

function ModsLibSelectorMgr:LoadOriginalDef_ItemModel()
  self.data.OriginalInfo.itemmodel = {}
  local num = ModEditorMgr:getModModelDefCount()
  local def
  for i = 1, num do
    def = ModEditorMgr:getModModelDefByIndex(i - 1)
    if def and def.Type == 1 then
      local nEditType = def.Class
      if 0 < nEditType then
        local itemDef = ItemDefCsv:get(def.RelevantID, false)
        if itemDef and 0 < itemDef.EditType then
          table.insert(self.data.OriginalInfo.itemmodel, itemDef)
        end
      end
    end
  end
  local configNode = self.define.SelectorCfg[self.define.SelectorType.ItemModel]
  local tabbtnnameIDList = configNode.tabbtnnameIDList
  local formatDataList = self:FormatOriginalInfo(self.data.OriginalInfo.itemmodel, self.define.SelectorType.ItemModel)
  local tablist = self:FormatTabList(tabbtnnameIDList, formatDataList)
  self.data.OriginalInfo.item = tablist
  local num = #tablist
  tablist[num + 1] = {}
  tablist[num + 1].btnname = GetS(3627)
  tablist[num + 1].datalist = {}
  return tablist
end

function ModsLibSelectorMgr:OpenSelectorTemp(SelectorType)
  local thread_event_temp = "ModsLibSelector_Temp"
  self.data.curSelectorType = SelectorType
  self.data.openType = 2
  
  local function OnClose(strType, curCellIndex)
    local ret = {tabIndex = 0, cellIndex = 0}
    if "ok" == strType then
      ret.cellIndex = curCellIndex
    elseif "selecttemplate" == strType then
    else
      if "new" == strType then
      else
      end
    end
    ret.strType = strType
    threadpool:notify(thread_event_temp, ErrorCode.OK, ret)
  end
  
  local param = self:GetSelectorTempParamByType(SelectorType)
  local id = 0
  local strType = "cancel"
  if param then
    self.data.curShowCellDataList = param.celldatalist
    param.OnClose = OnClose
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common_comp"
    })
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/ugc_common"
    })
    GetInst("MiniUIManager"):OpenUI("SelectorTempFrame", "miniui/miniworld/ugc_selectortemp", "SelectorTempFrameAutoGen", param)
    local code, ret = threadpool:wait(thread_event_temp, 10000000)
    if ErrorCode.OK == code then
      strType = ret.strType
      if ret and 0 < ret.cellIndex then
        id = param.celldatalist[ret.cellIndex].ID
      end
    end
  end
  print("OpenSelectorTemp:strType = ", strType, ", id = ", id)
  return strType, id
end

function ModsLibSelectorMgr:OpenSelectorTempWithTriggerType(SelectorType, TriggerType)
  local thread_event_temp = "ModsLibSelector_Temp"
  self.data.curSelectorType = SelectorType
  self.data.openType = 2
  
  local function OnClose(strType, curCellIndex)
    local ret = {tabIndex = 0, cellIndex = 0}
    if "ok" == strType then
      ret.cellIndex = curCellIndex
    elseif "selecttemplate" == strType then
    else
      if "new" == strType then
      else
      end
    end
    ret.strType = strType
    threadpool:notify(thread_event_temp, ErrorCode.OK, ret)
  end
  
  local param = self:GetSelectorTempParamByTypeAndTriggerType(SelectorType, TriggerType)
  local id = 0
  local strType = "cancel"
  if param then
    self.data.curShowCellDataList = param.celldatalist
    param.OnClose = OnClose
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common_comp"
    })
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/ugc_common"
    })
    GetInst("MiniUIManager"):OpenUI("SelectorTempFrame", "miniui/miniworld/ugc_selectortemp", "SelectorTempFrameAutoGen", param)
    local code, ret = threadpool:wait(thread_event_temp, 10000000)
    if ErrorCode.OK == code then
      strType = ret.strType
      if ret and 0 < ret.cellIndex then
        id = param.celldatalist[ret.cellIndex].ID
      end
    end
  end
  print("OpenSelectorTemp:strType = ", strType, ", id = ", id)
  return strType, id
end

function ModsLibSelectorMgr:GetSelectorTempParamByType(SelectorType)
  local param = {}
  local configNode = self.define.SelectorCfg[SelectorType]
  local datalist = configNode.getModDataList()
  param.tempbtnName = configNode.tempbtnName
  param.celldatalist = self:OriginalModDataList(SelectorType, datalist)
  param.hasNewBtn = configNode.hasNewBtn
  
  function param.SetIcon(cellicon, index)
    self:SetMiniUICellIcon(cellicon, 1, index, SelectorType)
  end
  
  return param
end

function ModsLibSelectorMgr:GetSelectorTempParamByTypeAndTriggerType(SelectorType, TriggerType)
  local param = {}
  local configNode = self.define.SelectorCfg[SelectorType]
  local datalistSelector = configNode.getModDataList()
  local dataListTrigger = {}
  local idx = 1
  if TriggerType then
    for i = 1, #datalistSelector do
      if datalistSelector[i].TriggerType == TriggerType then
        dataListTrigger[idx] = datalistSelector[i]
        idx = idx + 1
      end
    end
  end
  param.tempbtnName = configNode.tempbtnName
  param.celldatalist = self:OriginalModDataList(SelectorType, dataListTrigger)
  param.hasNewBtn = configNode.hasNewBtn
  
  function param.SetIcon(cellicon, index)
    self:SetCellIcon(cellicon, 1, index, SelectorType)
  end
  
  return param
end

function ModsLibSelectorMgr:OriginalModDataList(SelectorType, datalist)
  local celldatalist = {}
  if datalist and 0 < #datalist then
    if SelectorType == self.define.SelectorType.Block or SelectorType == self.define.SelectorType.Actor or SelectorType == self.define.SelectorType.Item or SelectorType == self.define.SelectorType.Status then
      if datalist and 0 < #datalist then
        for i = 1, #datalist do
          table.insert(celldatalist, {
            ID = datalist[i].ID,
            Name = datalist[i].Name,
            def = datalist[i]
          })
        end
      end
    elseif SelectorType == self.define.SelectorType.Recipe then
    elseif SelectorType == self.define.SelectorType.Smelt then
    else
      if SelectorType == self.define.SelectorType.Plat then
      else
      end
    end
  end
  return celldatalist
end

function parseModLogicFile(mod)
  if not mod then
    return
  end
  local path = mod:getModDir()
  if not path then
    return
  end
  local md5keys = {}
  local name = "11cef4c3-5465-479b-b43f-9d38c3a5762b"
  md5keys[name] = "data/mods/WildManComing_0.9_11cef4c3-5465-479b-b43f-9d38c3a5762b"
  name = "6f028e22-f8b1-11e6-bc64-92361f002671"
  md5keys[name] = "data/mods/upsidedown_0.8_6f028e22-f8b1-11e6-bc64-92361f002671"
  name = "83d894b6-f354-11e6-bc64-92361f002671"
  md5keys[name] = "data/mods/dangerousworld_0.8_83d894b6-f354-11e6-bc64-92361f002671"
  
  local function parsefile(filename)
    local wscpath = path .. "/logical/" .. filename .. ".lua"
    if gFunc_isStdioFileExist(wscpath) then
      if filename == "wsc" then
        wscpath = LuaInterface:getStdioRoot() .. md5keys["11cef4c3-5465-479b-b43f-9d38c3a5762b"] .. "/logical/" .. filename .. ".lua"
      else
        local uuid = mod:getUUID()
        if md5keys[uuid] then
          wscpath = LuaInterface:getStdioRoot() .. md5keys[uuid] .. "/logical/" .. filename .. ".lua"
        else
          return
        end
      end
      local content = ""
      local file = io.open(wscpath, "r")
      if file then
        content = file:read("*a")
        file:close()
      else
        ShowGameTips("not find file " .. filename, 3)
      end
      mod:setLogicContent(filename ~= "wsc", content)
    end
  end
  
  parsefile("wsc")
  parsefile("mobs")
end
