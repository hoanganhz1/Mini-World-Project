local ModsLibView = ClassEx("ModsLibView", ClassList.UIBaseView)

function ModsLibView:Create(param)
  return ClassList.ModsLibView.new(param)
end

function ModsLibView:Init(param)
  self.super.Init(self, param)
  self.root = param.root
  if self.root then
    self.root:makeFullScreen()
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.root:SetFrameStrata(FS_MEDIUM)
    local frameLevel = param.frameLevel or 2200
    self.root:SetFrameLevel(frameLevel)
  end
end

function ModsLibView:GetHandleNodes()
  self.helpBtn = self.root:getChild("HelpBtn")
  self.closeBtn = self.root:getChild("CloseBtn")
  self.wikiBtn = self.root:getChild("WikiBtn")
  self.tableList = self.root:getChild("Tabs")
  self.titlelab = self.root:getChildByPath("Title.BkgName")
  self.listview = self.root:getChildByPath("List.List")
  self.delbtn = self.root:getChildByPath("Bottom.DeleteBtn")
  self.createPkgBtn = self.root:getChild("CreatPkgBtn")
  self.confirmdelbtn = self.root:getChildByPath("Bottom.ConfirmDelBtn")
  self.startgamebtn = self.root:getChildByPath("Bottom.StartGameBtn")
  self.confirmselectbtn = self.root:getChildByPath("Bottom.MapModsBtn")
  self.confirmaddbtn = self.root:getChildByPath("Bottom.ConfirmAddBtn")
  self.modsstateframe = self.root:getChildByPath("Bottom.MapModStateFrame")
  self.selecttips = self.root:getChildByPath("Bottom.AddComponentTip")
  self.selectmodstips = self.root:getChildByPath("Bottom.MapModStateFrame.Line1")
  self.createPage = self.root:getChild("CreateMods")
  self.newBtn = self.createPage:getChild("NewBtn")
  self.modifyBtn = self.createPage:getChild("ModifyBtn")
  self.createPageCloseBtn = self.root:getChildByPath("CreateMods.Title.CloseBtn")
  self.createPageTitle = self.root:getChildByPath("CreateMods.Title.BkgName")
  self.selectData = {}
  self.disableData = {}
end

function ModsLibView:InitTabList(enterType)
  self:SetTitle(self.define.title[enterType] or self.define.title[1])
  self.tableList:setNumItems(self.define.tabNum)
  self.tableList:setSelectedIndex(0)
end

function ModsLibView:TableListItemRenderer(index, obj)
  local def = self.define.tabs[index]
  local btn = tolua.cast(obj, "miniui.GButton")
  if not tolua.isnull(btn) then
    btn:setTitle(def.title)
  end
end

function ModsLibView:ShowCreateBkgBtn(isInGame)
  local ismodlemap = false
  if isInGame and ResourceCenterPluginPackageSwitch() and not ismodlemap then
    if CurWorld then
      self.createPkgBtn:setVisible(true)
    else
      self.createPkgBtn:setVisible(false)
    end
  else
    self.createPkgBtn:setVisible(false)
  end
end

function ModsLibView:SetTitle(title)
  self.titlelab:setText(title)
end

function ModsLibView:UpdateBottom(entertype, selectstatus)
  if entertype == self.define.enterType.normal then
    self.modsstateframe:setVisible(false)
    self.startgamebtn:setVisible(false)
  elseif entertype == self.define.enterType.game then
    self.modsstateframe:setVisible(true)
    self.startgamebtn:setVisible(true)
  else
    self.modsstateframe:setVisible(true)
    self.confirmselectbtn:setVisible(true)
    self.startgamebtn:setVisible(false)
  end
  if selectstatus == self.define.selectStatus.del then
    self.delbtn:setTitle(GetS(3969))
    self.confirmdelbtn:setVisible(true)
    self.delbtn:setVisible(true)
    self.selecttips:setVisible(false)
  elseif selectstatus == self.define.selectStatus.add then
    self.delbtn:setVisible(false)
    self.confirmdelbtn:setVisible(false)
    self.startgamebtn:setVisible(false)
    self.confirmselectbtn:setVisible(false)
    self.modsstateframe:setVisible(false)
    self.selecttips:setVisible(true)
    self.confirmaddbtn:setVisible(true)
  else
    self.delbtn:setVisible(true)
    self.confirmdelbtn:setVisible(false)
    self.confirmaddbtn:setVisible(false)
    self.selecttips:setVisible(false)
    self.delbtn:setTitle(GetS(3967))
  end
  local componentCount, modCount = 0, 0
  if self.modsstateframe:isVisible() then
    componentCount = ModEditorMgr:getCustomBlockCount() + ModEditorMgr:getCustomMonsterCount() + ModEditorMgr:getCustomItemCount() + ModEditorMgr:getCustomCraftingCount() + ModEditorMgr:getCustomFurnaceCount() + ModEditorMgr:getCustomNpcPlotCount() + ModEditorMgr:getCustomStatusCount()
    local modCount = 0
    for i = 1, #MapLoadedMods do
      local uuid = MapLoadedMods[i]
      local moddesc = ModMgr:getModDescByUUID(uuid)
      if moddesc and uuid ~= ModMgr:getUserDefaultModUUID() and uuid ~= ModMgr:getMapDefaultModUUID() and moddesc.modtype == 0 then
        modCount = modCount + 1
      end
    end
    modCount = clamp(modCount, 0, nil)
    local totalActorCount = ModEditorMgr:getCustomMonsterCount()
    local totalBlockCount = ModEditorMgr:getCustomBlockCount()
    local totalItemCount = ModEditorMgr:getCustomItemCount()
    local CustomActorCount, CustomBlockCount, CustomItemCount = 0, 0, 0
    for i = 1, totalActorCount do
      local actorDef = ModEditorMgr:getMonsterDef(i - 1)
      if actorDef and 0 < actorDef.CopyID then
        CustomActorCount = CustomActorCount + 1
      end
    end
    for i = 1, totalBlockCount do
      local blockDef = ModEditorMgr:getBlockDef(i - 1)
      if blockDef and 0 < blockDef.CopyID then
        CustomBlockCount = CustomBlockCount + 1
      end
    end
    for i = 1, totalItemCount do
      local itemDef = ModEditorMgr:getItemDef(i - 1)
      if itemDef and itemDef.Type ~= ITEM_TYPE_BLOCK and 0 < itemDef.CopyID then
        CustomItemCount = CustomItemCount + 1
      end
    end
    self.define.modsCount.CustomComponentCount = CustomItemCount + CustomBlockCount + CustomActorCount
    self.define.modsCount.modCount = modCount
    self.define.modsCount.componentCount = componentCount
    self.selectmodstips:setText(GetS(4096, tostring(componentCount), tostring(modCount)))
  end
end

function ModsLibView:UpdateListItem(cell, data, index, selectstatus, tabtype, isMapMod)
  local namelab = cell:getChild("Name")
  local icon = cell:getChild("icon")
  local addIcon = cell:getChild("AddIcon")
  local selbtn = cell:getChild("Sel")
  local checked = cell:getChild("Checked")
  if data then
    namelab:setText(data.Name)
    addIcon:setVisible(false)
    if data.CopyID and data.CopyID > 0 then
      checked:setVisible(true)
    else
      checked:setVisible(false)
    end
    if selectstatus == self.define.selectStatus.normal then
      selbtn:setVisible(false)
    else
      selbtn:setVisible(true)
      local modType = self.define.modelType[tabtype] or 1
      local modlist = self.disableData and self.disableData[modType] or nil
      local selectState = false
      if data.EnglishName and modlist and modlist[data.EnglishName] then
        selbtn:setTouchable(false)
        selbtn:setGrayed(true)
        selectState = true
      elseif self:CheckIfSelected(tabtype, index) then
        selbtn:setTouchable(true)
        selbtn:setGrayed(false)
        selectState = true
      else
        selbtn:setTouchable(true)
        selbtn:setGrayed(false)
        selectState = false
      end
      selbtn:getChild("Select"):setVisible(selectState)
      selbtn:getChild("UnSelect"):setVisible(not selectState)
    end
    icon:setVisible(true)
    if tabtype == self.define.tabType.actor then
      if tonumber(data.ModelType) == 3 then
        local model = string.sub(data.Model, 2, string.len(data.Model))
        MiniuiAvatarSetIconByIDEx(model, icon)
      elseif tonumber(data.ModelType) == MONSTER_CUSTOM_MODEL then
        MiniuiSetModelIcon(icon, data.Model, ACTOR_MODEL)
      elseif tonumber(data.ModelType) == MONSTER_FULLY_CUSTOM_MODEL then
        MiniuiSetModelIcon(icon, data.Model, FULLY_ACTOR_MODEL)
      elseif tonumber(data.ModelType) == MONSTER_IMPORT_MODEL then
        MiniuiSetModelIcon(icon, data.Model, IMPORT_ACTOR_MODEL)
      else
        MiniuiSetActorIcon(icon, data.ID)
      end
    elseif tabtype == self.define.tabType.plot then
      MiniuiNpcPlotSetPlotIcon(icon, data.Icon)
    elseif tabtype == self.define.tabType.status then
      local path = "ui/bufficons/" .. data.IconName .. ".png"
      if data.Status and data.Status.IconID then
        local def = DefMgr:getIconLibDef(tonumber(data.Status.IconID))
        if def and def.Type then
          local define = GetInst("ModsLibSelectorMgr").define
          local stateIconCfg = define.SelectorCfg[define.SelectorType.StateIcon]
          path = "ui/" .. stateIconCfg.filePath[def.Type] .. "/" .. def.IconName .. ".png"
        end
      end
      icon:setURL(path)
    else
      MiniuiSetItemIcon(data.ID, icon)
    end
  else
    if isMapMod and selectstatus == self.define.selectStatus.normal then
      namelab:setText(GetS(4094))
    else
      namelab:setText(GetS(4093))
    end
    icon:setVisible(false)
    checked:setVisible(false)
    selbtn:setVisible(false)
    addIcon:setVisible(true)
  end
end

function ModsLibView:SetSelectData(tabType, index, data)
  if not self.selectData then
    self.selectData = {}
  end
  if not self.selectData[tabType] then
    self.selectData[tabType] = {}
  end
  self.selectData[tabType][index] = data
end

function ModsLibView:GetSelectData(tabType)
  if not self.selectData then
    self.selectData = {}
  end
  return self.selectData[tabType] or {}
end

function ModsLibView:CheckIfHasSelectData()
  for i = 1, #self.define.tabs do
    local data = self:GetSelectData(self.define.tabs[i].index)
    if data and table.num_pairs(data) > 0 then
      return true
    end
  end
  return false
end

function ModsLibView:CheckIfSelected(tabType, index)
  if not self.selectData[tabType] then
    return false
  end
  return self.selectData[tabType][index] ~= nil
end

function ModsLibView:ClearSelectData()
  self.selectData = {}
end

function ModsLibView:ManageDisableMods(ismapmod)
  self.disableData = {
    block = {},
    actor = {},
    item = {},
    craft = {},
    furnace = {},
    plot = {},
    status = {}
  }
  if ismapmod then
    for i = 1, ModEditorMgr:getCustomBlockCount() do
      local def = ModEditorMgr:getBlockDef(i - 1)
      if def then
        self.disableData.block[def.EnglishName] = def.ID
      end
    end
    for i = 1, ModEditorMgr:getCustomMonsterCount() do
      local def = ModEditorMgr:getMonsterDef(i - 1)
      if def then
        self.disableData.actor[def.EnglishName] = def.ID
      end
    end
    for i = 1, ModEditorMgr:getCustomItemCount() do
      local def = ModEditorMgr:getItemDef(i - 1)
      if def then
        self.disableData.item[def.EnglishName] = def.ID
      end
    end
    for i = 1, ModEditorMgr:getCustomCraftingCount() do
      local def = ModEditorMgr:getCraftingDef(i - 1)
      if def then
        self.disableData.craft[def.EnglishName] = def.ID
      end
    end
    for i = 1, ModEditorMgr:getCustomFurnaceCount() do
      local def = ModEditorMgr:getFurnaceDef(i - 1)
      if def then
        self.disableData.furnace[def.EnglishName] = def.ID
      end
    end
    for i = 1, ModEditorMgr:getCustomNpcPlotCount() do
      local def = ModEditorMgr:getNpcPlotDef(i - 1)
      if def then
        self.disableData.plot[def.EnglishName] = def.ID
      end
    end
    for i = 1, ModEditorMgr:getCustomStatusCount() do
      local def = ModEditorMgr:getStatusDef(i - 1)
      if def then
        self.disableData.status[def.EnglishName] = def.ID
      end
    end
  end
end

function ModsLibView:ShowCreatePage(tabIndex)
  self.createPage:setVisible(true)
  self.createPageTitle:setText(GetS(3954))
  if tabIndex and 1 < tabIndex then
    local strId = self.define.tabs
    self.newBtn:setTitle(GetS(3956, GetS(self.define.tabs[tabIndex].desc)))
    self.modifyBtn:setTitle(GetS(3955, GetS(self.define.tabs[tabIndex].desc)))
  end
end

function ModsLibView:HideCreatePage()
  self.createPage:setVisible(false)
end
