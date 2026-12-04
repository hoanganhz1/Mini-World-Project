local BasicSettingPlayerAttrView = Class("BasicSettingPlayerAttrView", ClassList.UIBaseView)

function BasicSettingPlayerAttrView:Create(param)
  return ClassList.BasicSettingPlayerAttrView.new(param)
end

function BasicSettingPlayerAttrView:Init()
end

function BasicSettingPlayerAttrView:HideAllAttrWidget()
  for i = 1, #self.define.templateCfg do
    local typeName = self.define.templateCfg[i].typeName
    for j = 1, 20 do
      local widgetname = self.define.uiName .. "List" .. typeName .. j
      if not HasUIFrame(widgetname) then
        break
      end
      getglobal(widgetname):Hide()
    end
  end
end

function BasicSettingPlayerAttrView:GetWidgetByTemplateType(templateType, index)
  local typeName = self.define.templateCfg[templateType].typeName
  local templateName = self.define.templateCfg[templateType].templateName
  local listName = self.define.uiName .. "List"
  local widgetname = listName .. typeName .. index
  local widget
  if not HasUIFrame(widgetname) then
    local typeName = "Frame"
    local parentName = listName
    widget = UIFrameMgr:CreateFrameByTemplate(typeName, widgetname, templateName, parentName)
  else
    widget = getglobal(widgetname)
  end
  return widget
end

function BasicSettingPlayerAttrView:UpdateGridbtn(widget, attr)
  local BaseSettingMgr = WorldMgr:getBaseSettingManager()
  for i = 1, self.define.shortItemMaxCount do
    local btn = self:GetChild("Btn" .. i, widget)
    local btnNum = getglobal(btn:GetName() .. "Num")
    local add = getglobal(btn:GetName() .. "AddIcon")
    local icon = getglobal(btn:GetName() .. "Icon")
    local equipIcon = getglobal(btn:GetName() .. "EquipIcon")
    local count = getglobal(btn:GetName() .. "Count")
    local cancelBtn = getglobal(btn:GetName() .. "Cancel")
    btn:SetClientID(i)
    add:Hide()
    btnNum:SetText(i)
    if i == 1 then
      btn:SetPoint("left", widget:GetName() .. "LeftTitle", "right", 39, 0)
    else
      btn:SetPoint("left", widget:GetName() .. "Btn" .. i - 1, "right", 6, 0)
    end
    if attr.IconType == 2 then
      count:Hide()
      local itemDef = BaseSettingMgr:getPlayerBaseItem(EQUIP_START_INDEX + i - 1)
      local iconType = self.define.IconType[attr.IconType]
      if i <= #iconType.IconPath then
        btnNum:SetText(iconType.IconPath[i][2])
        equipIcon:SetTextureHuiresXml(iconType.UVPath)
        equipIcon:SetTexUV(iconType.IconPath[i][1])
        equipIcon:Show()
        add:Hide()
      else
        icon:Hide()
      end
      if itemDef and itemDef:getID() ~= 0 then
        SetItemIcon(icon, itemDef:getID())
        icon:Show()
        equipIcon:Hide()
        cancelBtn:Show()
      else
        icon:Hide()
        equipIcon:Show()
        cancelBtn:Hide()
      end
    else
      add:Hide()
      local index = (ClientBackpack and ClientBackpack:getShortcutStartIndex() or SHORTCUT_START_INDEX) + i - 1
      local itemDef = BaseSettingMgr:getPlayerBaseItem(index)
      if itemDef and itemDef:getID() ~= 0 then
        local num = itemDef:getNum()
        local itemId = itemDef:getID()
        SetItemIcon(icon, itemId)
        icon:Show()
        if 1 < num then
          count:SetText(num)
          count:Show()
        else
          count:SetText(1)
          count:Hide()
        end
      else
        icon:Hide()
        count:SetText(1)
        count:Hide()
      end
    end
    if i > attr.itemNum then
      btn:Hide()
    else
      btn:Show()
    end
  end
end

function BasicSettingPlayerAttrView:UpdateListview(widget, attr)
  local BaseSettingMgr = WorldMgr:getBaseSettingManager()
  local listview = self:GetChild("List", widget)
  listview:initData(678, 268, 4, 8)
  local plane = self:GetChild("Plane", listview)
  local maxItemNum = 30
  for i = 1, maxItemNum do
    local cell = UIFrameMgr:CreateFrameByTemplate("Button", listview:GetName() .. "Item" .. i, "GridButtonTempLate", listview:GetName())
    self:GetChild("Num", cell):Hide()
    local add = getglobal(cell:GetName() .. "AddIcon")
    local icon = getglobal(cell:GetName() .. "Icon")
    local count = getglobal(cell:GetName() .. "Count")
    local x = math.modf((i - 1) / 8)
    local y = math.fmod(i - 1, 8)
    cell:SetPoint("topleft", listview:GetName() .. "Plane", "topleft", y * 84, x * 84)
    add:Hide()
    local index = BACKPACK_START_INDEX + i - 1
    local itemDef = BaseSettingMgr:getPlayerBaseItem(index)
    if itemDef and itemDef:getID() ~= 0 then
      local num = itemDef:getNum()
      local itemId = itemDef:getID()
      SetItemIcon(icon, itemId)
      icon:Show()
      if 1 < num then
        count:Show()
        count:SetText(num)
      else
        count:SetText(1)
        count:Hide()
      end
    else
      icon:Hide()
      count:SetText(1)
      count:Hide()
    end
  end
  plane:SetSize(678, 330)
end

function BasicSettingPlayerAttrView:UpdateShortCutBarItem()
  local BaseSettingMgr = WorldMgr:getBaseSettingManager()
  for i = 1, self.define.shortItemMaxCount do
    local btn = getglobal("BasicSettingPlayerAttrListGirdButton1Btn" .. i)
    local icon = getglobal(btn:GetName() .. "Icon")
    local count = getglobal(btn:GetName() .. "Count")
    local index = (ClientBackpack and ClientBackpack:getShortcutStartIndex() or SHORTCUT_START_INDEX) + i - 1
    local itemDef = BaseSettingMgr:getPlayerBaseItem(index)
    if itemDef and itemDef:getID() ~= 0 then
      local num = itemDef:getNum()
      local itemId = itemDef:getID()
      icon:Show()
      SetItemIcon(icon, itemId)
      if 1 < num then
        count:SetText(num)
        count:Show()
      else
        count:SetText(1)
        count:Hide()
      end
    else
      count:SetText(1)
      icon:Hide()
      count:Hide()
    end
  end
end

function BasicSettingPlayerAttrView:UpdateBackpackItem()
  local BaseSettingMgr = WorldMgr:getBaseSettingManager()
  for i = 1, self.define.BackpackItemMaxCount do
    local cell = getglobal("BasicSettingPlayerAttrListListView1ListItem" .. i)
    self:GetChild("Num", cell):Hide()
    local icon = getglobal(cell:GetName() .. "Icon")
    local count = getglobal(cell:GetName() .. "Count")
    local index = BACKPACK_START_INDEX + i - 1
    local itemDef = BaseSettingMgr:getPlayerBaseItem(index)
    if itemDef and itemDef:getID() ~= 0 then
      local num = itemDef:getNum()
      local itemId = itemDef:getID()
      icon:Show()
      SetItemIcon(icon, itemId)
      if 1 < num then
        count:SetText(num)
        count:Show()
      else
        count:SetText(1)
        count:Hide()
      end
    else
      count:SetText(1)
      icon:Hide()
      count:Hide()
    end
  end
end

function BasicSettingPlayerAttrView:UpdateEquipList()
  local iconType = self.define.IconType[2]
  local BaseSettingMgr = WorldMgr:getBaseSettingManager()
  for i = 1, self.define.EquipCount do
    local btn = getglobal("BasicSettingPlayerAttrListGirdButton2Btn" .. i)
    local icon = getglobal(btn:GetName() .. "Icon")
    local equipIcon = getglobal(btn:GetName() .. "EquipIcon")
    local cancelBtn = getglobal(btn:GetName() .. "Cancel")
    local itemDef = BaseSettingMgr:getPlayerBaseItem(EQUIP_START_INDEX + i - 1)
    if itemDef and itemDef:getID() ~= 0 then
      local itemId = itemDef:getID()
      SetItemIcon(icon, itemId)
      icon:Show()
      equipIcon:Hide()
      cancelBtn:Show()
    else
      equipIcon:SetTextureHuiresXml(iconType.UVPath)
      equipIcon:SetTexUV(iconType.IconPath[i][1])
      equipIcon:Show()
      icon:Hide()
      equipIcon:Show()
      cancelBtn:Hide()
    end
  end
end
