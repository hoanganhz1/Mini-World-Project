local BasicSettingItemSettingView = Class("BasicSettingItemSettingView", ClassList.UIBaseView)

function BasicSettingItemSettingView:Create(param)
  return ClassList.BasicSettingItemSettingView.new(param)
end

function BasicSettingItemSettingView:Init()
end

function BasicSettingItemSettingView:InitItemSettingList(Type)
  local titleName = getglobal("BasicSettingItemSettingItemSettingTitleName")
  local tabs = getglobal("BasicSettingItemSettingItemSettingBodyTabs")
  for i = 1, 5 do
    local tab = getglobal(tabs:GetName() .. "Tab" .. i)
    local name = getglobal(tab:GetName() .. "Name")
    local normal = getglobal(tab:GetName() .. "Normal")
    local CheckedTex = getglobal(tab:GetName() .. "Checked")
    name:SetText(self.define.TabsName[i])
    if i == 1 then
      normal:Hide()
      CheckedTex:Show()
    end
  end
  self:UpdateItemSettingList(1)
  if Type == self.define.itemType.backpack then
    getglobal("BasicSettingItemSettingItemSettingBodyBackItems"):Show()
    getglobal("BasicSettingItemSettingItemSettingBodyPlayerItem"):Hide()
    titleName:SetText(GetS(34220))
    self:InitBackpackList()
  else
    getglobal("BasicSettingItemSettingItemSettingBodyBackItems"):Hide()
    getglobal("BasicSettingItemSettingItemSettingBodyPlayerItem"):Show()
    titleName:SetText(GetS(34218))
    self:InitShortcutBarList()
  end
end

function BasicSettingItemSettingView:InitShortcutBarList()
  local playerItems = getglobal("BasicSettingItemSettingItemSettingBodyPlayerItem")
  for i = 1, 8 do
    local item = getglobal(playerItems:GetName() .. "Item" .. i)
    local num = getglobal(item:GetName() .. "Num")
    local count = getglobal(item:GetName() .. "ItemCount")
    item:SetClientID(i)
    num:SetText(i)
    num:Show()
    local icon = getglobal(item:GetName() .. "ItemIcon")
    local cancelBtn = getglobal(item:GetName() .. "Cancel")
    local index = SHORTCUT_START_INDEX + i - 1
    local itemDef = self.define.BaseSettingMgr:getPlayerBaseItem(index, self.define.TeamID)
    if itemDef and itemDef:getID() ~= 0 then
      local itemid = itemDef:getID()
      SetItemIcon(icon, itemDef.ID)
      local num = itemDef:getNum()
      if 1 < num then
        count:SetText(num)
        count:Show()
      end
      icon:Show()
      cancelBtn:Show()
    else
      count:Hide()
      icon:Hide()
      cancelBtn:Hide()
      count:SetText(1)
    end
  end
end

function BasicSettingItemSettingView:InitBackpackList()
  local items = getglobal("BasicSettingItemSettingItemSettingBodyBackItemsList")
  local plane = getglobal(items:GetName() .. "Plane")
  items:initData(418, 348, 0, 4)
  for i = 1, self.define.BackpackItemMaxCount do
    local cell = UIFrameMgr:CreateFrameByTemplate("Frame", items:GetName() .. "item" .. i, "GirdBoxTemplate", items:GetName())
    local x = math.modf((i - 1) / 4)
    local y = math.fmod(i - 1, 4)
    cell:SetPoint("topleft", items:GetName() .. "Plane", "topleft", y * 85, x * 85)
    cell:SetClientID(i)
    height = (x + 1) * 85
    local icon = getglobal(cell:GetName() .. "ItemIcon")
    local cancelBtn = getglobal(cell:GetName() .. "Cancel")
    local count = getglobal(cell:GetName() .. "ItemCount")
    local index = BACKPACK_START_INDEX + i - 1
    local itemDef = self.define.BaseSettingMgr:getPlayerBaseItem(index, self.define.TeamID)
    if itemDef and itemDef:getID() ~= 0 then
      icon:Show()
      SetItemIcon(icon, itemDef.ID)
      cancelBtn:Show()
      local num = itemDef:getNum()
      if 1 < num then
        count:SetText(num)
        count:Show()
      else
        count:SetText(1)
        count:Hide()
      end
    else
      icon:Hide()
      cancelBtn:Hide()
      count:Hide()
      count:SetText(1)
    end
  end
  plane:SetSize(333, height)
end

function BasicSettingItemSettingView:UpdateItemSettingList(index)
  local tabs = getglobal("BasicSettingItemSettingItemSettingBodyTabs")
  local items = getglobal("BasicSettingItemSettingItemSettingBodySelectItemList")
  local plane = getglobal(items:GetName() .. "Plane")
  local bar = getglobal(items:GetName() .. "Bar")
  local height = 0
  for i = 1, 5 do
    local tab = getglobal(tabs:GetName() .. "Tab" .. i)
    local normal = getglobal(tab:GetName() .. "Normal")
    local CheckedTex = getglobal(tab:GetName() .. "Checked")
    if i == index then
      CheckedTex:Show()
      normal:Hide()
    else
      normal:Show()
      CheckedTex:Hide()
    end
  end
  local itemDef = self.define.itemDef[index]
  if self.define.ItemListMaxCount < #itemDef then
    self.define.ItemListMaxCount = #itemDef
  end
  items:initData(427, 348, 0, 5)
  for i = 1, self.define.ItemListMaxCount do
    local cell = UIFrameMgr:CreateFrameByTemplate("Button", items:GetName() .. "item" .. i, "GirdBoxBtnTemplate", items:GetName())
    local icon = getglobal(cell:GetName() .. "Icon")
    local x = math.modf((i - 1) / 5)
    local y = math.fmod(i - 1, 5)
    if i > #itemDef then
      cell:Hide()
    else
      cell:SetPoint("topleft", items:GetName() .. "Plane", "topleft", y * 85, x * 85)
      local clientId = i + BACKPACK_START_INDEX - 1
      cell:SetClientID(i)
      cell:SetClientUserData(0, itemDef[i].ID)
      cell:Show()
      height = (x + 1) * 85
      SetItemIcon(icon, itemDef[i].ID)
    end
  end
  plane:SetSize(427, height)
end

function BasicSettingItemSettingView:ShowItemCancelBtn(id, itemId, parentName)
  local icon = getglobal(parentName .. "ItemIcon")
  local cancelBtn = getglobal(parentName .. "Cancel")
  cancelBtn:Show()
  icon:Show()
  SetItemIcon(icon, itemId)
end

function BasicSettingItemSettingView:CancelItem(id, parentName)
  local icon = getglobal(parentName .. "ItemIcon")
  local cancelBtn = getglobal(parentName .. "Cancel")
  local count = getglobal(parentName .. "ItemCount")
  count:Hide()
  count:SetText(1)
  cancelBtn:Hide()
  icon:Hide()
end

function BasicSettingItemSettingView:UpdateSliderBar(id, parentName, num)
  local bar = getglobal("BasicSettingItemSettingCountBar")
  local count = getglobal(parentName .. "ItemCount")
  count:SetText(num)
  local value = tonumber(num)
  bar:SetValue(value)
  getglobal("BasicSettingItemSettingCount"):Show()
end

function BasicSettingItemSettingView:UpdateItemCount(parentName)
  getglobal("BasicSettingItemSettingCount"):Hide()
  local id = self.define.curItemIndex
  local count = getglobal(parentName .. id .. "ItemCount")
  local bar = getglobal("BasicSettingItemSettingCountBar")
  local value = bar:GetValue()
  if value == 1 then
    count:SetText(1)
    count:Hide()
    return
  end
  count:Show()
  count:SetText(value)
end

function BasicSettingItemSettingView:UpdateGird_OnMobile(id)
  local items = getglobal("BasicSettingItemSettingItemSettingBodySelectItemList")
  for i = 1, self.define.ItemListMaxCount do
    local cell = getglobal(items:GetName() .. "item" .. i)
    local check = getglobal(cell:GetName() .. "Check")
    if i == id then
      check:Show()
    else
      check:Hide()
    end
  end
end
