local ModsLibPkgPluginEditView = Class("ModsLibPkgPluginEditView", ClassList.UIBaseView)

function ModsLibPkgPluginEditView:Create(param)
  return ClassList.ModsLibPkgPluginEditView.new(param)
end

function ModsLibPkgPluginEditView:Init()
  self.title = self:GetChild("TitleName", self.root)
  self.tabs = self:GetChild("Tabs", self.root)
  self.list = self:GetChild("List", self.root)
  self.bottomBtns = self:GetChild("BottomBtns", self.root)
end

function ModsLibPkgPluginEditView:InitTabs()
  local function createTab(index)
    local typeName = "Button"
    
    local widgetName = self.tabs:GetName() .. "Tab" .. index
    local templateName = "ModsLibPkgPluginEditTabBtnTemp"
    local parentName = self.tabs:GetName()
    local widget = self:GetChild("Tab" .. index, self.tabs)
    widget = widget or UIFrameMgr:CreateFrameByTemplate(typeName, widgetName, templateName, parentName)
    return widget
  end
  
  local clickEventId = 4
  for i = 1, #self.define.tabs do
    local aTabDef = self.define.tabs[i]
    local aTab = createTab(i)
    aTab:SetClientID(self.define.tabs[i].index)
    aTab:addScriptFunc(clickEventId, "GetInst('UIManager'):GetCtrl('ModsLibPkgPluginEdit'):ChangeTab()")
    self:GetChild("Name", aTab):SetText(self.define.tabs[i].title)
  end
end

function ModsLibPkgPluginEditView:UpdateTitle(enterType)
  self.title:SetText(self.define.titles[enterType])
end

function ModsLibPkgPluginEditView:UpdateTabs(enterType, selectTabType)
  local tabStartPosY = 22
  local tabHeight = 64
  for i = 1, #self.define.tabs do
    local aTabDef = self.define.tabs[i]
    local aTab = self:GetChild("Tab" .. i, self.tabs)
    local aTabIsShow = false
    if enterType == self.define.enterType.sel then
      if i == 1 then
        aTabIsShow = false
      else
        aTabIsShow = true
      end
    else
      aTabIsShow = true
    end
    if aTabIsShow then
      aTab:Show()
      aTab:SetPoint("topleft", self.tabs:GetName(), "topleft", 0, tabStartPosY)
      if selectTabType == i then
        self:GetChild("Normal", aTab):Hide()
        self:GetChild("Checked", aTab):Show()
        self:GetChild("Name", aTab):SetTextColor(aTabDef.cColor[1], aTabDef.cColor[2], aTabDef.cColor[3])
      else
        self:GetChild("Normal", aTab):Show()
        self:GetChild("Checked", aTab):Hide()
        self:GetChild("Name", aTab):SetTextColor(aTabDef.nColor[1], aTabDef.nColor[2], aTabDef.nColor[3])
      end
      tabStartPosY = tabStartPosY + tabHeight
    else
      aTab:Hide()
    end
  end
end

function ModsLibPkgPluginEditView:UpdateBottomBtns(enterType, isManaging, selectTabPluginIndexs, isTotal, isReadOnly)
  local function isSelectedPlugin()
    local isSelected = false
    
    for k, v in pairs(selectTabPluginIndexs) do
      for k2, v2 in pairs(v) do
        if v2 then
          isSelected = true
        end
      end
    end
    return isSelected
  end
  
  local opentype = GetInst("ResourceDataManager"):GetIsFromLobby()
  for i = 1, #self.define.titles do
    local aGroup = self:GetChild("Group" .. i, self.bottomBtns)
    if enterType == i then
      if enterType == self.define.enterType.editAfterCreate then
        if isTotal then
          self:GetChild("ManagerBtn", aGroup):Hide()
        else
          self:GetChild("ManagerBtn", aGroup):Show()
        end
        if isManaging then
          self:GetChild("ManagerBtnName", aGroup):SetText(GetS(33158))
          self:GetChild("ManagerBg", aGroup):Show()
          if not isSelectedPlugin() then
            self:GetChild("ManagerTips", aGroup):Show()
            self:GetChild("EnableBtn", aGroup):Hide()
            self:GetChild("DisableBtn", aGroup):Hide()
          else
            self:GetChild("ManagerTips", aGroup):Hide()
            self:GetChild("EnableBtn", aGroup):Show()
            self:GetChild("DisableBtn", aGroup):Show()
          end
        else
          self:GetChild("ManagerBtnName", aGroup):SetText(GetS(3461))
          self:GetChild("ManagerBg", aGroup):Hide()
          self:GetChild("ManagerTips", aGroup):Hide()
          self:GetChild("EnableBtn", aGroup):Hide()
          self:GetChild("DisableBtn", aGroup):Hide()
        end
        if isReadOnly then
          self:GetChild("SaveBtnNormal", aGroup):SetGray(true)
          self:GetChild("SaveBtnPushedBG", aGroup):SetGray(true)
        else
          self:GetChild("SaveBtnNormal", aGroup):SetGray(false)
          self:GetChild("SaveBtnPushedBG", aGroup):SetGray(false)
        end
      end
      aGroup:Show()
    else
      aGroup:Hide()
    end
  end
end

function ModsLibPkgPluginEditView:GetListRealSize()
  return self.list:GetRealWidth2(), self.list:GetRealHeight2()
end

function ModsLibPkgPluginEditView:UpdatePluginList()
  local listWidth, listHeight = self:GetListRealSize()
  self.list:setPaddingY(8)
  self.list:initData(listWidth, listHeight, 4, 8)
end

function ModsLibPkgPluginEditView:GetPluginList()
  return self.list
end

function ModsLibPkgPluginEditView:UpdatePluginCell(index, tabPluginInfo, selectTabPluginIndexs, handleType, tabType, enableStates, paketuuid, enterType, disablelist)
  local cell, uiIndex = self.list:dequeueCell(0)
  if not cell then
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", "ModsLibPkgPluginEditListItem" .. uiIndex, "ModsLibItemTemplate", "ModsLibPkgPluginEditList")
    local clickEventId = 4
    cell:addScriptFunc(clickEventId, "GetInst('UIManager'):GetCtrl('ModsLibPkgPluginEdit'):PluginBtnClicked()")
    self:GetChild("SelBtn", cell):addScriptFunc(clickEventId, "GetInst('UIManager'):GetCtrl('ModsLibPkgPluginEdit'):PluginSelBtnClicked()")
  else
    cell:Show()
  end
  self:UpdatePluginCellInfo(cell, index, tabPluginInfo, selectTabPluginIndexs, handleType, tabType, enableStates, paketuuid, enterType, disablelist)
  return cell
end

function ModsLibPkgPluginEditView:UpdatePluginCellInfo(cell, index, tabPluginInfo, selectTabPluginIndexs, handleType, tabType, enableStates, paketuuid, enterType, disablelist)
  local index = index + 1
  local pluginInfo = tabPluginInfo[index]
  if pluginInfo then
    self:GetChild("Name", cell):SetText(pluginInfo.Name)
    self:GetChild("AddIcon", cell):Hide()
    if pluginInfo.CopyID and pluginInfo.CopyID > 0 then
      self:GetChild("Checked", cell):Show()
    else
      self:GetChild("Checked", cell):Hide()
    end
    local selectState = false
    if selectTabPluginIndexs and selectTabPluginIndexs[index] then
      selectState = true
    end
    self:UpdatePluginSelectState(cell, selectState, handleType, disablelist[index] or false)
    local enableState = true
    if enableStates and enableStates[index] == false then
      enableState = false
    end
    self:UpdatePluginEnableState(cell, enableState)
    local icon = self:GetChild("Icon", cell)
    icon:Show()
    if tabType == self.define.tabType.actor then
      if tonumber(pluginInfo.ModelType) == 3 then
        local model = string.sub(pluginInfo.Model, 2, string.len(pluginInfo.Model))
        local id = pluginInfo.ID
        local def = ModEditorMgr:getMonsterDefById(id)
        if def and def.gamemod then
          local avatarJson = def.gamemod:getModAvatarInfo(def.ID)
          avatarJson = JSON:decode(avatarJson)
          HeadCtrl:SetAvatarHeadIcon(icon, avatarJson, id)
        else
          AvatarSetIconByIDEx(model, icon)
        end
      elseif tonumber(pluginInfo.ModelType) == MONSTER_CUSTOM_MODEL then
        SetModelIcon(icon, pluginInfo.Model, ACTOR_MODEL)
      elseif tonumber(pluginInfo.ModelType) == MONSTER_FULLY_CUSTOM_MODEL then
        SetModelIcon(icon, pluginInfo.Model, FULLY_ACTOR_MODEL)
      elseif tonumber(pluginInfo.ModelType) == MONSTER_IMPORT_MODEL then
        SetModelIcon(icon, pluginInfo.Model, IMPORT_ACTOR_MODEL)
      else
        SetActorIcon(icon, pluginInfo.ID)
      end
    elseif tabType == self.define.tabType.plot then
      NpcPlot_SetPlotIcon(icon, pluginInfo.Icon)
    elseif tabType == self.define.tabType.status then
      local path = "ui/bufficons/" .. pluginInfo.IconName .. ".png"
      if pluginInfo.Status ~= nil and pluginInfo.Status.IconID ~= nil then
        local def = DefMgr:getIconLibDef(tonumber(pluginInfo.Status.IconID))
        if def and def.Type then
          local define = GetInst("ModsLibSelectorMgr").define
          local stateIconCfg = define.SelectorCfg[define.SelectorType.StateIcon]
          path = "ui/" .. stateIconCfg.filePath[def.Type] .. "/" .. def.IconName .. ".png"
        end
      end
      icon:SetTexture(path, true)
    else
      SetItemIcon(icon, pluginInfo.ID)
    end
    local pluginId = pluginInfo.ID
    if pluginInfo.sType == 4 or pluginInfo.sType == 5 then
      pluginId = pluginInfo.realID
    end
    self:RefreshCellTag(cell, tabType, index, paketuuid, enterType, pluginId)
  end
end

function ModsLibPkgPluginEditView:UpdatePluginSelectState(cell, selectState, handleType, disable)
  if handleType == self.define.handleType.preview then
    self:GetChild("SelBtn", cell):Hide()
  elseif disable == true then
    self:GetChild("SelBtn", cell):Show()
    self:GetChild("SelBtn", cell):Enable()
    self:GetChild("SelBtnNormal", cell):SetGray(true)
    self:GetChild("SelBtnPushedBG", cell):SetGray(true)
  else
    self:GetChild("SelBtn", cell):Show()
    if selectState then
      self:GetChild("SelBtn", cell):Enable()
      self:GetChild("SelBtnNormal", cell):SetGray(false)
      self:GetChild("SelBtnPushedBG", cell):SetGray(false)
      self:GetChild("SelBtnNormal", cell):SetTexUV("btn_circle_yellow_tick")
      self:GetChild("SelBtnPushedBG", cell):SetTexUV("btn_circle_yellow_tick")
    else
      self:GetChild("SelBtn", cell):Enable()
      self:GetChild("SelBtnNormal", cell):SetGray(false)
      self:GetChild("SelBtnPushedBG", cell):SetGray(false)
      self:GetChild("SelBtnNormal", cell):SetTexUV("btn_circle_yellow")
      self:GetChild("SelBtnPushedBG", cell):SetTexUV("btn_circle_yellow")
    end
  end
end

function ModsLibPkgPluginEditView:UpdatePluginEnableState(cell, enableState)
  if enableState == nil or enableState == true then
    self:GetChild("Forbidden", cell):Hide()
  else
    self:GetChild("Forbidden", cell):Show()
  end
end

function ModsLibPkgPluginEditView:RefreshTabTag(pluginInfo, tabType, uuid, enterType)
  self.tabs:SetFrameLevel(2203)
  local parentUI = self:GetChild("Tab" .. tabType, self.tabs)
  local redtag = self:GetChild("RedTag", parentUI)
  local sightag = self:GetChild("SighTag", parentUI)
  if enterType == self.define.enterType.sel or enterType == self.define.enterType.none then
    GetInst("ModsLibPkgManager"):ShowPkgPluginTag(false, redtag)
    GetInst("ModsLibPkgManager"):ShowPkgPluginTag(false, sightag)
    return
  end
  if enterType == self.define.enterType.editAfterCreate then
    local currMod = ModEditorMgr:getCurrentEditMod()
    if currMod and currMod:getIsCCModType(CCModType_LibPool) then
      GetInst("ModsLibPkgManager"):ShowPkgPluginTag(false, redtag)
      GetInst("ModsLibPkgManager"):ShowPkgPluginTag(false, sightag)
      return
    end
  end
  local checkSigh, checkRedPt = false, false
  if enterType == self.define.enterType.editAfterCreate then
    local modtype = self.define.keyType[tabType]
    checkRedPt = GetInst("ModsLibPkgRedPoint"):GetModRedSignCheck(uuid, modtype, "tab")
    checkSigh = GetInst("ModsLibPkgRedPoint"):CheckModelRedPoint(tabType - 1, ID, nil)
  else
    checkRedPt = GetInst("ModsLibPkgRedPoint"):GetIsShowRedSign(tabType)
    checkSigh = GetInst("ModsLibPkgRedPoint"):CheckModelRedPoint(tabType - 1, ID, nil)
  end
  GetInst("ModsLibPkgManager"):ShowPkgPluginTag(checkRedPt, redtag)
  GetInst("ModsLibPkgManager"):ShowPkgPluginTag(checkSigh, sightag)
  self:SortPluginTag(redtag, sightag, parentUI:GetName())
end

function ModsLibPkgPluginEditView:RefreshCellTag(cell, tabType, index, uuid, enterType, ID)
  local checkRed, checkTan = false, false
  local isEditMapmod = GetInst("ModsLibPkgManager"):GetIsEditPluginInMapModPkg()
  if enterType ~= self.define.enterType.sel and isEditMapmod then
    if not uuid then
      checkRed = GetInst("ModsLibPkgRedPoint"):GetIsShowRedSign(tabType, ID)
    else
      local modtype = self.define.keyType[tabType]
      checkRed = GetInst("ModsLibPkgRedPoint"):GetModRedSignCheck(uuid, modtype, "cell", ID)
    end
    checkTan = GetInst("ModsLibPkgRedPoint"):CheckModelRedPoint(tabType - 1, ID, nil)
  end
  self:ShowCellSignTag(cell, checkRed, checkTan)
end

function ModsLibPkgPluginEditView:ShowCellSignTag(parentUI, redSign, tanSign)
  local redTag = self:GetChild("RedTag", parentUI)
  local tanTag = self:GetChild("SighTag", parentUI)
  if not redTag or not tanTag then
    return
  end
  GetInst("ModsLibPkgManager"):ShowPkgPluginTag(redSign, redTag)
  GetInst("ModsLibPkgManager"):ShowPkgPluginTag(tanSign, tanTag)
  self:SortPluginTag(redTag, tanTag, parentUI:GetName())
end

function ModsLibPkgPluginEditView:SortPluginTag(tag1, tag2, parentName)
  if not tag1 or not tag2 then
    return
  end
  if tag1:IsShown() and tag2:IsShown() then
    tag2:SetPoint("center", tag1:GetName(), "center", -25, 0)
  else
    tag2:SetPoint("center", parentName, "topright", 0, 0)
  end
end

function ModsLibPkgPluginEditView:HasRedPoint()
  for i = 1, #self.define.tabs do
    local redtag = self:GetChild("Tab" .. i .. "RedTag", self.tabs)
    if redtag:IsShown() then
      return true
    end
  end
  return false
end
