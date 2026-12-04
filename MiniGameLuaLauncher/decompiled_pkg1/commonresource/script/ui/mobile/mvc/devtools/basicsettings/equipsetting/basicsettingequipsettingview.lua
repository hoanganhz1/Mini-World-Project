local BasicSettingEquipSettingView = Class("BasicSettingEquipSettingView", ClassList.UIBaseView)

function BasicSettingEquipSettingView:Create(param)
  return ClassList.BasicSettingEquipSettingView.new(param)
end

function BasicSettingEquipSettingView:Init()
end

function BasicSettingEquipSettingView:InitEquipSettingFrame(equipList, Type)
  local chooseType = Type
  local titleName = getglobal("BasicSettingEquipSettingTitleFrameName")
  local tabs = getglobal("BasicSettingEquipSettingTabs")
  local name = self.define.EquipName[chooseType]
  titleName:SetText(GetS(34222, name))
  for i = 1, #self.define.TabName do
    local tab = getglobal(tabs:GetName() .. i)
    local check = getglobal(tab:GetName() .. "Checked")
    local normal = getglobal(tab:GetName() .. "Normal")
    local name = getglobal(tab:GetName() .. "Name")
    name:SetText(self.define.TabName[i])
    if i == 1 then
      check:Show()
      normal:Hide()
    else
      check:Hide()
      normal:Show()
    end
  end
  self:UpdateEquipGird(equipList, Type)
end

function BasicSettingEquipSettingView:UpdateEquipGird(equipList, Type)
  local list = getglobal("BasicSettingEquipSettingList")
  local plane = getglobal(list:GetName() .. "Plane")
  if self.define.EquipMaxCount <= #equipList then
    self.define.EquipMaxCount = #equipList
  end
  local index = Type
  local equipDef = self.define.BaseSettingMgr:getPlayerBaseItem(EQUIP_START_INDEX + index - 1)
  for i = 1, self.define.EquipMaxCount do
    local cell = UIFrameMgr:CreateFrameByTemplate("Button", list:GetName() .. "Btn" .. i, "EquipSetting_CellTemplate", list:GetName())
    local icon = getglobal(cell:GetName() .. "Icon")
    local check = getglobal(cell:GetName() .. "Checked")
    if i <= #equipList then
      local equipId = equipList[i].ID
      local y = math.modf((i - 1) / 9)
      local x = math.fmod(i - 1, 9)
      cell:Show()
      cell:SetClientID(i)
      cell:SetPoint("topleft", plane:GetName(), "topleft", x * 85, y * 85)
      SetItemIcon(icon, equipId)
      if equipDef and equipDef:getID() ~= 0 and equipDef:getID() == equipList[i].ID then
        check:Show()
      else
        check:Hide()
      end
    else
      cell:Hide()
    end
  end
end

function BasicSettingEquipSettingView:UpdateGirdCell(index)
  local list = getglobal("BasicSettingEquipSettingList")
  local equipList = self.define.EquipList
  if self.define.CurChooseType == 2 then
    equipList = self.define.CustomList
  end
  local equipDef = equipList[index]
  for i = 1, #equipList do
    local cell = getglobal(list:GetName() .. "Btn" .. i)
    local check = getglobal(cell:GetName() .. "Checked")
    if i == index then
      check:Show()
    else
      check:Hide()
    end
  end
end

function BasicSettingEquipSettingView:UpdateTab(index, Type)
  local tabs = getglobal("BasicSettingEquipSettingTabs")
  for i = 1, #self.define.TabName do
    local tab = getglobal(tabs:GetName() .. i)
    local check = getglobal(tab:GetName() .. "Checked")
    local normal = getglobal(tab:GetName() .. "Normal")
    if i == index then
      check:Show()
      normal:Hide()
    else
      check:Hide()
      normal:Show()
    end
  end
  if index == 1 then
    self:UpdateEquipGird(self.define.EquipList, Type)
  else
    self:UpdateEquipGird(self.define.CustomList, Type)
  end
end
