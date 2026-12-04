local ModsLibView = Class("ModsLibView", ClassList.UIBaseView)

function ModsLibView:Create(param)
  return ClassList.ModsLibView.new(param)
end

function ModsLibView:Init()
  self.titlelab = getglobal("ModsLibTitleName")
  self.listview = getglobal("ModsLibList")
  self.delnamelab = getglobal("ModsLibDelBtnName")
  self.showmymodsliblab = getglobal("ModsLibShowMyModsBtnName")
  self.createPkgBtn = getglobal("ModsLibCreatePkgBtn")
  self.delbtn = getglobal("ModsLibDelBtn")
  self.showmymodslibbtn = getglobal("ModsLibShowMyModsBtn")
  self.confirmdelbtn = getglobal("ModsLibConfirmDelBtn")
  self.startgamebtn = getglobal("ModsLibStartGameBtn")
  self.confirmselectbtn = getglobal("ModsLibConfirmMapModsBtn")
  self.confirmaddbtn = getglobal("ModsLibConfirmAddBtn")
  self.modsstateframe = getglobal("ModsLibMapModStateFrame")
  self.selecttips = getglobal("ModsLibAddComponentTip")
  self.selectmodstips = getglobal("ModsLibMapModStateFrameLine1")
  self.settingframe = getglobal("ModsLibTabSettingFrame")
  self.selectData = {}
  self.disableData = {}
  getglobal("ModsLibCreateModifyBtnNameBkg"):SetBlendAlpha(0.5)
  getglobal("ModsLibCreateNewBtnNameBkg"):SetBlendAlpha(0.5)
  getglobal("ModsLibCreatorWikiRich"):SetText("#L" .. GetS(1000404))
  if isAbroadEvn() then
    getglobal("ModsLibCreatorWiki"):Hide()
  end
end

function ModsLibView:InitTabList(enterType)
  local ismodpack = enterType == self.define.enterType.modpack
  self.listview:setPaddingY(8)
  self:SetTitle(self.define.title[enterType] or self.define.title[1])
  local y, leftpanelname, tab = 22, "ModsLibEditorTabs"
  local startIdx = ismodpack and 1 or 2
  for i = 1, #self.define.tabs do
    tab = getglobal(leftpanelname .. "Tab" .. i)
    if i < startIdx then
      tab:Hide()
    else
      self:GetChild("Name", tab):SetText(self.define.tabs[i].title)
      tab:SetPoint("topleft", leftpanelname, "topleft", 0, y)
      tab:SetClientID(self.define.tabs[i].index)
      tab:Show()
      y = y + self.define.tabHeight
      self:OnClickTab(i, i == startIdx)
    end
  end
end

function ModsLibView:ShowCreateBkgBtn(isInGame)
  local ismodlemap = false
  if isInGame and ResourceCenterPluginPackageSwitch() and not ismodlemap then
    if CurWorld then
      self.createPkgBtn:Show()
    else
      self.createPkgBtn:Hide()
    end
  else
    self.createPkgBtn:Hide()
  end
end

function ModsLibView:SetTitle(title)
  self.titlelab:SetText(title)
end

function ModsLibView:OnClickTab(selectIdx, bclick)
  if not selectIdx then
    return
  end
  local def = self.define.tabs[selectIdx]
  if not def then
    return
  end
  local normal = getglobal("ModsLibEditorTabsTab" .. selectIdx .. "Normal")
  local checked = getglobal("ModsLibEditorTabsTab" .. selectIdx .. "Checked")
  local name = getglobal("ModsLibEditorTabsTab" .. selectIdx .. "Name")
  if bclick then
    normal:Hide()
    checked:Show()
    name:SetTextColor(def.cColor[1], def.cColor[2], def.cColor[3])
  else
    normal:Show()
    checked:Hide()
    name:SetTextColor(def.nColor[1], def.nColor[2], def.nColor[3])
  end
end

function ModsLibView:UpdateContentFrame(isnormal, moddesc)
  if isnormal then
    self.listview:Show()
    self.settingframe:Hide()
  else
    self.listview:Hide()
    self.settingframe:Show()
  end
end

function ModsLibView:UpdateBottom(entertype, selectstatus)
  if entertype == self.define.enterType.normal then
    self.modsstateframe:Hide()
    self.startgamebtn:Hide()
    self.showmymodsliblab:SetText(GetS(4058))
  elseif entertype == self.define.enterType.game then
    self.modsstateframe:Show()
    self.startgamebtn:Show()
    self.showmymodsliblab:SetText(GetS(4060))
  elseif entertype == self.define.enterType.modpack then
    self.modsstateframe:Hide()
    self.startgamebtn:Hide()
  else
    self.modsstateframe:Show()
    self.confirmselectbtn:Show()
    self.startgamebtn:Hide()
    self.showmymodsliblab:SetText(GetS(4060))
  end
  if selectstatus == self.define.selectStatus.del then
    self.delnamelab:SetText(GetS(3969))
    self.confirmdelbtn:Show()
    self.delbtn:Show()
    self.showmymodslibbtn:Show()
    self.selecttips:Hide()
  elseif selectstatus == self.define.selectStatus.add then
    self.delbtn:Hide()
    self.showmymodslibbtn:Hide()
    self.confirmdelbtn:Hide()
    self.startgamebtn:Hide()
    self.confirmselectbtn:Hide()
    self.modsstateframe:Hide()
    self.selecttips:Show()
    self.confirmaddbtn:Show()
  else
    self.delbtn:Show()
    self.showmymodslibbtn:Show()
    self.confirmdelbtn:Hide()
    self.confirmaddbtn:Hide()
    self.selecttips:Hide()
    self.delnamelab:SetText(GetS(3967))
  end
  if entertype == self.define.enterType.modpack then
    self.showmymodslibbtn:Hide()
    self.confirmselectbtn:Hide()
  end
  self.showmymodslibbtn:Hide()
  if self.modsstateframe:IsShown() then
    FrameStack.cur().componentCount = ModEditorMgr:getCustomBlockCount() + ModEditorMgr:getCustomMonsterCount() + ModEditorMgr:getCustomItemCount() + ModEditorMgr:getCustomCraftingCount() + ModEditorMgr:getCustomFurnaceCount() + ModEditorMgr:getCustomNpcPlotCount() + ModEditorMgr:getCustomStatusCount()
    local modCount = 0
    for i = 1, #MapLoadedMods do
      local uuid = MapLoadedMods[i]
      local moddesc = ModMgr:getModDescByUUID(uuid)
      if moddesc and uuid ~= ModMgr:getUserDefaultModUUID() and uuid ~= ModMgr:getMapDefaultModUUID() and moddesc.modtype == 0 then
        modCount = modCount + 1
      end
    end
    FrameStack.cur().modCount = clamp(modCount, 0, nil)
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
    FrameStack.cur().CustomComponentCount = CustomItemCount + CustomBlockCount + CustomActorCount
    self.selectmodstips:SetText(GetS(4096, tostring(FrameStack.cur().componentCount), tostring(FrameStack.cur().modCount)))
  end
end

function ModsLibView:BuildList()
  local listWidth = self.listview:GetRealWidth2()
  local listHeight = self.listview:GetRealHeight2()
  self.listview:initData(listWidth, listHeight, 4, 8)
end

function ModsLibView:GetListRealSize()
  return self.listview:GetRealWidth2(), self.listview:GetRealHeight2()
end

function ModsLibView:GetListView()
  return self.listview
end

function ModsLibView:UpdateListItem(cellname, data, index, selectstatus, tabtype, isMapMod)
  if not cellname then
    return
  end
  local namelab = getglobal(cellname .. "Name")
  local icon = getglobal(cellname .. "Icon")
  local addIcon = getglobal(cellname .. "AddIcon")
  local checked = getglobal(cellname .. "Checked")
  local selbtn = getglobal(cellname .. "SelBtn")
  if data then
    namelab:SetText(data.Name)
    addIcon:Hide()
    if data.CopyID and data.CopyID > 0 then
      checked:Show()
    else
      checked:Hide()
    end
    if selectstatus == self.define.selectStatus.normal then
      selbtn:Hide()
    else
      selbtn:Show()
      local normal = getglobal(cellname .. "SelBtnNormal")
      local pushed = getglobal(cellname .. "SelBtnPushedBG")
      local modType = self.define.modelType[tabtype] or 1
      local modlist = self.disableData and self.disableData[modType] or nil
      if data.EnglishName and modlist and modlist[data.EnglishName] then
        selbtn:Disable()
        normal:SetGray(true)
        pushed:SetGray(true)
        normal:SetTexUV("btn_circle_yellow_tick")
        pushed:SetTexUV("btn_circle_yellow_tick")
      elseif self:CheckIfSelected(tabtype, index) then
        selbtn:Enable()
        normal:SetGray(false)
        pushed:SetGray(false)
        normal:SetTexUV("btn_circle_yellow_tick")
        pushed:SetTexUV("btn_circle_yellow_tick")
      else
        selbtn:Enable()
        normal:SetGray(false)
        pushed:SetGray(false)
        normal:SetTexUV("btn_circle_yellow")
        pushed:SetTexUV("btn_circle_yellow")
      end
    end
    icon:Show()
    if tabtype == self.define.tabType.actor then
      if tonumber(data.ModelType) == 3 then
        local model = string.sub(data.Model, 2, string.len(data.Model))
        AvatarSetIconByIDEx(model, icon)
      elseif tonumber(data.ModelType) == MONSTER_CUSTOM_MODEL then
        SetModelIcon(icon, data.Model, ACTOR_MODEL)
      elseif tonumber(data.ModelType) == MONSTER_FULLY_CUSTOM_MODEL then
        SetModelIcon(icon, data.Model, FULLY_ACTOR_MODEL)
      elseif tonumber(data.ModelType) == MONSTER_IMPORT_MODEL then
        SetModelIcon(icon, data.Model, IMPORT_ACTOR_MODEL)
      else
        SetActorIcon(icon, data.ID)
      end
    elseif tabtype == self.define.tabType.plot then
      NpcPlot_SetPlotIcon(icon, data.Icon)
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
      icon:SetTexture(path, true)
    else
      SetItemIcon(icon, data.ID)
    end
  else
    if isMapMod and selectstatus == self.define.selectStatus.normal then
      namelab:SetText(GetS(4094))
    else
      namelab:SetText(GetS(4093))
    end
    icon:Hide()
    checked:Hide()
    selbtn:Hide()
    addIcon:Show()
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
