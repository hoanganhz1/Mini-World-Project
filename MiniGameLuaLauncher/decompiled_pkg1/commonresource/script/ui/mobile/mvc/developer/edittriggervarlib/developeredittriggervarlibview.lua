local DeveloperEditTriggerVarLibView = Class("DeveloperEditTriggerVarLibView", ClassList.UIBaseView)

function DeveloperEditTriggerVarLibView:Create(param)
  return ClassList.DeveloperEditTriggerVarLibView.new(param)
end

function DeveloperEditTriggerVarLibView:Init()
  self.emptyTip = getglobal("DeveloperEditTriggerVarLibCenterEmptyText")
  self.tabInfo = {
    {
      uiName = "DeveloperEditTriggerVarLibTopTypeBtn1",
      nameID = 3449
    },
    {
      uiName = "DeveloperEditTriggerVarLibTopTypeBtn2",
      nameID = 3451
    }
  }
  self.tabsList = {
    getglobal("DeveloperEditTriggerVarLibCenterType1List"),
    getglobal("DeveloperEditTriggerVarLibCenterType2List")
  }
  self.uiPlaneMaxHeight = 530
  self.uiPlaneHeight = self.uiPlaneMaxHeight
  self.newvarBox = getglobal("DeveloperTriggerNewVarBox")
  self.varSetMenu = getglobal("DevTriggerVarLibSetupMenu")
  self.cellList = {}
  for i = 1, #self.tabsList do
    local typeCellList = {}
    self.cellList[i] = typeCellList
  end
  self.setupMenuFrameList = getglobal("DevTriggerVarLibSetupMenuList")
  self.setupMenuGroupMenu = getglobal("DevTriggerVarLibSetupMenuGroupMenu")
  self.setupMenuFrameBkg = getglobal("DevTriggerVarLibSetupMenuListBkg")
  self.setupMenuFrameCloud = getglobal("DevTriggerVarLibSetupMenuCloudTips")
  self.varTypeListBox = getglobal("DeveloperTriggerVarListBox")
  self.varTypeListTitleName = getglobal("DeveloperTriggerVarListBoxTitleName")
  self.varEidtFrameBasic = getglobal("DeveloperTriggerVarEditBasic")
  self.varEidtFrameInputSlide = getglobal("DeveloperTriggerVarEditInputSlide")
  self.openVarInfo = {}
end

function DeveloperEditTriggerVarLibView:UpdateTabName(isEditModPacket)
  if isEditModPacket then
    getglobal("DeveloperEditTriggerVarLibTopTypeBtn1Name"):SetText(GetS(16616))
  else
    getglobal("DeveloperEditTriggerVarLibTopTypeBtn1Name"):SetText(GetS(15000))
  end
  getglobal("DeveloperEditTriggerVarLibTopTypeBtn2Name"):SetText(GetS(15001))
end

function DeveloperEditTriggerVarLibView:UpdateTab(selTab, isEmpty)
  if selTab == 1 then
    getglobal("DeveloperEditTriggerVarLibTopTypeBtn1OnBkg"):Show()
    getglobal("DeveloperEditTriggerVarLibTopTypeBtn1OffBkg"):Hide()
    getglobal("DeveloperEditTriggerVarLibTopTypeBtn2OnBkg"):Hide()
    getglobal("DeveloperEditTriggerVarLibTopTypeBtn2OffBkg"):Show()
    getglobal("DeveloperEditTriggerVarLibTopTypeBtn1Name"):SetTextColor(255, 135, 26)
    getglobal("DeveloperEditTriggerVarLibTopTypeBtn2Name"):SetTextColor(142, 135, 120)
  else
    getglobal("DeveloperEditTriggerVarLibTopTypeBtn1OnBkg"):Hide()
    getglobal("DeveloperEditTriggerVarLibTopTypeBtn1OffBkg"):Show()
    getglobal("DeveloperEditTriggerVarLibTopTypeBtn2OnBkg"):Show()
    getglobal("DeveloperEditTriggerVarLibTopTypeBtn2OffBkg"):Hide()
    getglobal("DeveloperEditTriggerVarLibTopTypeBtn1Name"):SetTextColor(142, 135, 120)
    getglobal("DeveloperEditTriggerVarLibTopTypeBtn2Name"):SetTextColor(255, 135, 26)
  end
end

function DeveloperEditTriggerVarLibView:UpdateList(config, selTab, dataList, typeList, clickId)
  print("UpdateList=====>>>", selTab, dataList, typeList, clickId)
  local yPos = 0
  local groupParent = self.tabsList[selTab]
  local parentName = self.tabsList[selTab]:GetName()
  local template_name = "DevTriggerVarLibGroupTemplate"
  local typename = "Button"
  self:resetAllItems(selTab)
  local hasvalue = false
  for idx = 1, 26 do
    if typeList[idx] then
      hasvalue = true
      local typeId = typeList[idx].typeId
      local groupItemName = parentName .. "Group" .. typeId
      local groupItem
      local groupItemData = {}
      if not HasUIFrame(groupItemName) then
        groupItem = UIFrameMgr:CreateFrameByTemplate(typename, groupItemName, template_name, parentName)
        groupItemData.isOpen = 0
        groupItemData.uiItem = groupItem
        groupItemData.subItems = {}
        table.insert(self.cellList[selTab], groupItemData)
      else
        groupItem = getglobal(groupItemName)
        for f_index = 1, #self.cellList[selTab] do
          local tmpGroup = self.cellList[selTab][f_index]
          local c_id = tmpGroup.uiItem:GetClientID()
          if c_id == typeId then
            groupItemData = tmpGroup
            break
          end
        end
      end
      if clickId == typeId then
        local itemIcon = self:GetChild("Icon", groupItem)
        local curAngle = itemIcon:GetAngle()
        if curAngle == -90 then
          itemIcon:SetAngle(0)
          groupItemData.isOpen = 1
        else
          itemIcon:SetAngle(-90)
          groupItemData.isOpen = 0
        end
      end
      local scrollPanelName = parentName .. "Plane"
      groupItem:SetPoint("topleft", scrollPanelName, "topleft", config.offsetX, yPos)
      self:GetChild("Name", groupItem):SetText(typeList[idx].typeName)
      groupItem:SetClientID(typeId)
      groupItem:Show()
      yPos = yPos + config.itemHeight
      local item_parent = groupItemData.uiItem
      local item_parentName = item_parent:GetName()
      local item_template_name = "DevTriggerVarLibItemTemplate"
      local item_typename = "Button"
      local items_table = dataList[typeList[idx].typeId] or {}
      local chrild_y = config.itemHeight
      print("----typeList[idx].typeId---" .. typeList[idx].typeId)
      if groupItemData.isOpen == 1 then
        for item_idx = 1, #items_table do
          local valueItemName = groupItemName .. "Item" .. item_idx
          local valueItem
          local valueItemData = {}
          if not HasUIFrame(valueItemName) then
            valueItem = UIFrameMgr:CreateFrameByTemplate(item_typename, valueItemName, item_template_name, item_parentName)
            valueItemData.uiItem = valueItem
            table.insert(groupItemData.subItems, valueItemData)
          else
            valueItem = getglobal(valueItemName)
          end
          local isCloudVar = items_table[item_idx].iscloud
          if isCloudVar then
            self:GetChild("CloudTag", valueItem):Show()
          else
            self:GetChild("CloudTag", valueItem):Hide()
          end
          valueItem:SetPoint("topleft", item_parentName, "topleft", config.offsetX, chrild_y)
          self:GetChild("Name", valueItem):SetText(items_table[item_idx].name)
          valueItem:SetClientID(item_idx)
          valueItem:Show()
          chrild_y = chrild_y + config.sItemHeight
        end
        yPos = yPos + chrild_y
        yPos = yPos - config.itemHeight
      else
        for item_idx = 1, #items_table do
          local valueItemName = groupItemName .. "Item" .. item_idx
          local valueItem
          if HasUIFrame(valueItemName) then
            valueItem = getglobal(valueItemName)
            if valueItem:IsShown() then
              valueItem:Hide()
            end
          end
        end
      end
    end
  end
  if not hasvalue then
    self.emptyTip:Show()
    self.tabsList[selTab]:Hide()
  else
    self.emptyTip:Hide()
    self.tabsList[selTab]:Show()
  end
  local ui_plane = getglobal(parentName .. "Plane")
  self.uiPlaneHeight = yPos
  ui_plane:SetHeight(math.max(self.uiPlaneMaxHeight, yPos))
end

function DeveloperEditTriggerVarLibView:resetAllItems(curTab)
  for g_idx = 1, #self.cellList[curTab] do
    local group_item = self.cellList[curTab][g_idx]
    for i_idx = 1, #group_item.subItems do
      local i_item = group_item.subItems[i_idx]
      i_item.uiItem:Hide()
    end
    group_item.uiItem:Hide()
  end
end

function DeveloperEditTriggerVarLibView:ShowFuncTips(selTab, selType, selIdx, optType)
  optType = optType or "open"
  local tabItem = self.tabsList[selTab]
  local btnObj = self:GetChild("Item" .. selType, tabItem)
  if btnObj ~= nil then
    local itemObj = self:GetChild("Child" .. selIdx, btnObj)
    if itemObj ~= nil then
      local funcTips = self:GetChild("FuncTips", itemObj)
      if funcTips ~= nil then
        local isShown = funcTips:IsShown()
        if isShown then
          funcTips:Hide()
        else
          funcTips:Show()
        end
      end
    end
  end
end

function DeveloperEditTriggerVarLibView:ShowNewVarBox(isNewVar)
  local isShown = self.newvarBox:IsShown()
  if isShown then
    self.newvarBox:Hide()
  else
    local textNo = isNewVar and 15003 or 15011
    local title = self:GetChild("Title", self.newvarBox)
    if title ~= nil then
      title:SetText(GetS(textNo))
    end
    self.newvarBox:Show()
  end
end

function DeveloperEditTriggerVarLibView:SetNewVarBoxValueFrameEff(type)
end

function DeveloperEditTriggerVarLibView:ShowVarListBox(typeInfo, scope, modpacketid)
  self.varTypeListTitleName:SetText(GetS(15007))
  local varBtnInfo = typeInfo
  for i = 1, #varBtnInfo do
    local btnObj = getglobal("DeveloperTriggerVarListBoxListTypeBtn" .. i)
    if varBtnInfo[i].IsShow and (varBtnInfo[i].IsShow == 1 or varBtnInfo[i].IsShow == 2 and scope == 1 and (not modpacketid or modpacketid == "")) then
      btnObj:SetPoint("top", "DeveloperTriggerVarListBoxListPlane", "top", 0, 60 * (varBtnInfo[i].Posid - 1))
      local nameObj = self:GetChild("Name", btnObj)
      nameObj:SetText(DefMgr:getTriggerParamDef(varBtnInfo[i].NameID).Desc)
      btnObj:Show()
      btnObj:SetClientID(varBtnInfo[i].ID)
    else
      btnObj:Hide()
    end
  end
  self.varTypeListBox:Show()
end

function DeveloperEditTriggerVarLibView:ShowVarTypeList()
  local dropFrame = self:GetChild("DropDownFrame", self.newvarBox)
  if dropFrame ~= nil then
    local isShown = dropFrame:IsShown()
    if isShown then
      dropFrame:Hide()
    else
      dropFrame:Show()
    end
  end
end

function DeveloperEditTriggerVarLibView:changePanelStateByTab(tabIndex)
  for i = 1, #self.tabsList do
    if tabIndex == i then
      self.tabsList[i]:Show()
    else
      self.tabsList[i]:Hide()
    end
  end
end

function DeveloperEditTriggerVarLibView:CloseSetupMenuFrame()
  self.varSetMenu:Hide()
end

function DeveloperEditTriggerVarLibView:SetMenuFrameDialogPosition(parentName, curTab)
  self.setupMenuFrameBkg:SetPoint("right", parentName, "right", -67, 0)
  self.varSetMenu:Show()
  self.setupMenuFrameList:Show()
  self.setupMenuFrameCloud:Hide()
  self.setupMenuGroupMenu:Hide()
end

function DeveloperEditTriggerVarLibView:ShowValueSelectFrame(frame, show)
  for curTab = 1, #self.cellList do
    for g_idx = 1, #self.cellList[curTab] do
      local group_item = self.cellList[curTab][g_idx]
      for i_idx = 1, #group_item.subItems do
        local i_item = group_item.subItems[i_idx]
        local selectframe = self:GetChild("Select", i_item.uiItem)
        if selectframe then
          selectframe:Hide()
        end
      end
    end
  end
  if show then
    local selectframe = self:GetChild("Select", frame)
    if selectframe then
      selectframe:Show()
    end
  end
end

function DeveloperEditTriggerVarLibView:UpdateCloudVarTitle(tabType)
  local cloudVar = self:GetChild("CloudVar", self.varEidtFrameBasic)
  if tabType == 1 then
    cloudVar:Hide()
  elseif IsPlayerArchiveEditable() and GetCurWorldRuleOptionVal(48) == 1 then
    cloudVar:Show()
    self:GetChild("Text", cloudVar):SetText(self.define.cloudVarTitle, 0, 0, 0)
    self:GetChild("BtnTick", cloudVar):Hide()
  else
    cloudVar:Hide()
  end
end

function DeveloperEditTriggerVarLibView:UpdateCloudSwitch(farame, canNewCVar)
  local tick = self:GetChild("Tick", farame)
  if tick:IsShown() then
    tick:Hide()
  elseif canNewCVar then
    tick:Show()
  else
    ShowGameTips(self.define.maxCloudVarNumTips)
    tick:Hide()
  end
end

function DeveloperEditTriggerVarLibView:ShowCloudTips(hide)
  if hide then
    self.varSetMenu:Hide()
  elseif self.setupMenuFrameCloud:IsShown() then
    self.varSetMenu:Hide()
  else
    self.varSetMenu:Show()
    self.setupMenuFrameList:Hide()
    self.setupMenuGroupMenu:Hide()
    self.setupMenuFrameCloud:Show()
  end
end

function DeveloperEditTriggerVarLibView:GetCurrShownVarEditFrame()
  if self.varEidtFrameBasic:IsShown() then
    return self.varEidtFrameBasic
  end
  if self.varEidtFrameInputSlide:IsShown() then
    return self.varEidtFrameInputSlide
  end
  return nil
end

function DeveloperEditTriggerVarLibView:CloseVarEditFrame()
  self.openVarInfo = {}
  self:ShowCloudTips(true)
  local curFrame = self:GetCurrShownVarEditFrame()
  if curFrame then
    curFrame:Hide()
    return true
  end
  return false
end

function DeveloperEditTriggerVarLibView:updateInputSlideListCell(cell, clientId, shwoClub, cellname)
  if clientId == 1 then
    local varValSelectBtn = self:GetChild("ValSelectBtn", cell)
    varValSelectBtn:Disable()
    local typename = self:GetChild("Name", varValSelectBtn)
    typename:SetText(self.openVarInfo.type)
    local typetitle = self:GetChild("Key", cell)
    typetitle:SetText(GetS(15004))
  elseif clientId == 2 then
    local nametitle = self:GetChild("Key", cell)
    nametitle:SetText(GetS(15005))
    local namevalue = self:GetChild("NameEdit", cell)
    namevalue:SetText(self.openVarInfo.name or "")
  elseif clientId == 3 and shwoClub then
    self:GetChild("Text", cell):SetText(self.define.cloudVarTitle, 0, 0, 0)
    local ticks = self:GetChild("BtnTick", cell)
    if self.openVarInfo.iscloud then
      ticks:Show()
    else
      ticks:Hide()
    end
  else
    local title = self:GetChild("Key", cell)
    if title then
      clientId = clientId - (shwoClub and 3 or 2)
      local str = GetS(13071)
      str = string.gsub(str, "@1", tostring(clientId))
      title:SetText(str)
    end
    local MenuBtn = self:GetChild("MenuBtn", cell)
    MenuBtn:Show()
    MenuBtn:SetClientID(clientId)
    if cellname == "EditItemInputResetTemplate" then
      self:EditItemInputItemFrameReset(cell, self.openVarInfo.value[clientId], self.openVarInfo.vartype)
      self:GetChild("ValueReset", cell):Hide()
    elseif cellname == "EditItemGroupCellTemplate" then
      local itemname, typename = GetInst("UIManager"):GetCtrl("DeveloperEditTriggerVarLib"):GetSelectItemName(self.openVarInfo.value[clientId], self.openVarInfo.vartype)
      self:EditSelectItemInputFrameReset(cell, self.openVarInfo.value[clientId], itemname, typename)
      self:GetChild("ValueReset", cell):Hide()
    elseif cellname == "EditItemGroupBoolCellTemplate" then
      self:EditBoolenItemFrameReset(cell, self.openVarInfo.value[clientId])
    end
  end
end

function DeveloperEditTriggerVarLibView:OpenVarEditFrame(varInfo)
  self:CloseVarEditFrame()
  self:OpenVarEditFrameBasic(varInfo)
end

function DeveloperEditTriggerVarLibView:OpenVarEditFrameBasic(varInfo)
  self.varEidtFrameBasic:Show()
  self.openVarInfo = varInfo
  local varTypeFrame = self:GetChild("VarType", self.varEidtFrameBasic)
  local varValSelectBtn = self:GetChild("ValSelectBtn", varTypeFrame)
  varValSelectBtn:Disable()
  local typename = self:GetChild("Name", varValSelectBtn)
  typename:SetText(varInfo.type)
  if varInfo.vartype == 25 or varInfo.vartype == 26 then
    self:GetChild("InterduceTag", varTypeFrame):Show()
  else
    self:GetChild("InterduceTag", varTypeFrame):Hide()
  end
  local typetitle = self:GetChild("Key", varTypeFrame)
  typetitle:SetText(GetS(15004))
  local varNameFrame = self:GetChild("VarNameLabel", self.varEidtFrameBasic)
  local nametitle = self:GetChild("Key", varNameFrame)
  nametitle:SetText(GetS(15005))
  local namevalue = self:GetChild("NameEdit", varNameFrame)
  namevalue:SetText(varInfo.name)
  namevalue:SetEditMethod(15)
  local cloudVar = self:GetChild("CloudVar", self.varEidtFrameBasic)
  if varInfo.showcloud then
    cloudVar:Show()
    self:GetChild("Text", cloudVar):SetText(self.define.cloudVarTitle, 0, 0, 0)
    if varInfo.iscloud then
      self:GetChild("BtnTick", cloudVar):Show()
    else
      self:GetChild("BtnTick", cloudVar):Hide()
    end
  else
    cloudVar:Hide()
  end
  local varValueFrame = self:GetChild("VarValue", self.varEidtFrameBasic)
  local itemValueFrame = self:GetChild("ItemValue", self.varEidtFrameBasic)
  local boolValueFrame = self:GetChild("BoolenValue", self.varEidtFrameBasic)
  varValueFrame:Hide()
  itemValueFrame:Hide()
  boolValueFrame:Hide()
  if varInfo.fun then
    local valuetitle = self:GetChild("Key", itemValueFrame)
    valuetitle:SetText(GetS(15006))
    itemValueFrame:Show()
    itemValueFrame:SetPoint("top", "DeveloperTriggerVarEditBasic", "top", 0, varInfo.showcloud and 298 or 232)
    self:EditSelectItemInputFrameReset(itemValueFrame, varInfo.value, varInfo.itemname, varInfo.itemtype)
    self:GetChild("MenuBtn", itemValueFrame):Hide()
    self:GetChild("ValueReset", itemValueFrame):Show()
  elseif type(varInfo.value) == "boolean" then
    local valuetitle = self:GetChild("Key", boolValueFrame)
    valuetitle:SetText(GetS(15006))
    boolValueFrame:Show()
    boolValueFrame:SetPoint("top", "DeveloperTriggerVarEditBasic", "top", 0, varInfo.showcloud and 298 or 232)
    self:GetChild("MenuBtn", boolValueFrame):Hide()
    self:EditBoolenItemFrameReset(boolValueFrame, varInfo.value)
  else
    varValueFrame:Show()
    varValueFrame:SetPoint("top", "DeveloperTriggerVarEditBasic", "top", 0, varInfo.showcloud and 298 or 232)
    local valuetitle = self:GetChild("Key", varValueFrame)
    valuetitle:SetText(GetS(15006))
    self:GetChild("MenuBtn", varValueFrame):Hide()
    self:GetChild("RankInfo", varValueFrame):Hide()
    if not varInfo.value or varInfo.vartype == 25 or varInfo.vartype == 26 then
      self:GetChild("ValueReset", varValueFrame):Hide()
      if varInfo.vartype == 25 or varInfo.vartype == 26 then
        valuetitle:SetText(GetS(15021))
        self:GetChild("RankInfo", varValueFrame):Show()
      end
    else
      self:GetChild("ValueReset", varValueFrame):Show()
    end
    self:EditItemInputItemFrameReset(varValueFrame, varInfo.value, varInfo.vartype)
  end
end

function DeveloperEditTriggerVarLibView:OpenVarEditFrameInputSlide(varInfo, scrolldown, scrollix)
  self:CloseVarEditFrame()
  self.openVarInfo = varInfo
  self.varEidtFrameInputSlide:Show()
  local listview = self:GetChild("List", self.varEidtFrameInputSlide)
  local w, h = listview:GetRealWidth2(), listview:GetRealHeight2()
  if scrollix then
    listview:initData(w, h, 11, 1, true)
    local offesty = listview:getCurOffsetY()
    listview:setCurOffsetY(offesty)
  elseif scrolldown then
    listview:initData(w, h, 11, 1, true)
    listview:scrollToBottom()
  else
    listview:initData(w, h, 11, 1)
  end
  local addframe = self:GetChild("EditAddItem", self.varEidtFrameInputSlide)
  if addframe then
    if self.openVarInfo.vartype >= 17 and self.openVarInfo.vartype <= 22 or self.openVarInfo.vartype == 24 then
      local y = self.openVarInfo.showcloud and -390 or -450
      if self.openVarInfo.value then
        y = y + #self.openVarInfo.value * 60
        y = y < -14 and y or -14
      end
      addframe:Show()
      addframe:SetPoint("bottom", "DeveloperTriggerVarEditInputSlide", "bottom", 0, y)
    else
      addframe:Hide()
    end
  end
end

local shownoval = {
  [3] = true,
  [4] = true,
  [17] = true,
  [18] = true,
  [25] = true,
  [26] = true
}

function DeveloperEditTriggerVarLibView:EditItemInputItemFrameReset(frame, value, vartype)
  local valuestring = self:GetChild("NameEdit", frame)
  local NoDefaultVal = self:GetChild("NoVal", frame)
  if valuestring and NoDefaultVal then
    if not shownoval[vartype] then
      NoDefaultVal:SetText(GetS(15014))
      valuestring:Hide()
      NoDefaultVal:Show()
    else
      valuestring:Show()
      NoDefaultVal:Hide()
      valuestring:SetEditMethod(15)
      valuestring:SetText(value and tostring(value) or "")
    end
  end
end

function DeveloperEditTriggerVarLibView:EditSelectItemInputFrameReset(frame, item, vname, type)
  local btn = self:GetChild("ValSelectBtn", frame)
  local icon = self:GetChild("Icon", btn)
  local valstr = self:GetChild("Name", btn)
  if not tonumber(item) or item == 0 then
    btn:SetClientID(0)
    icon:Hide()
    valstr:SetText(GetS(15013))
  else
    btn:SetClientID(item)
    icon:Show()
    valstr:SetText(vname)
    if type == "actor" then
      SetActorIcon(icon, item)
    elseif type == "block" then
      SetItemIcon(icon, item)
    elseif type == "item" then
      SetItemIcon(icon, item)
    else
      icon:Hide()
    end
  end
end

function DeveloperEditTriggerVarLibView:EditBoolenItemFrameReset(frame, value)
  local btn = self:GetChild("BoolSelectBtn", frame)
  local point = self:GetChild("Point", btn)
  local desc = self:GetChild("Desc", btn)
  local open = self:GetChild("Bkg", btn)
  local off = self:GetChild("BkgOff", btn)
  if value == true then
    desc:SetText(GetS(13072))
    point:SetAnchorOffset(30, 0)
    desc:SetAnchorOffset(0, 0)
    open:Show()
    off:Hide()
  else
    point:SetAnchorOffset(0, 0)
    desc:SetText(GetS(13073))
    desc:SetAnchorOffset(0, 0)
    off:Show()
    open:Hide()
  end
end

function DeveloperEditTriggerVarLibView:ShowGroupItemMenu(itemname)
  self.varSetMenu:Show()
  self.setupMenuFrameList:Hide()
  self.setupMenuFrameCloud:Hide()
  self.setupMenuGroupMenu:Show()
  local frame = self:GetChild("List", self.setupMenuGroupMenu)
  frame:SetPoint("right", itemname, "right", -67, 0)
  frame:Show()
end

function DeveloperEditTriggerVarLibView:HideGroupItemMenu()
  self.varSetMenu:Hide()
end

function DeveloperEditTriggerVarLibView:GetEditValue()
  local newinfo = {}
  if self.varEidtFrameBasic:IsShown() then
    local varNameFrame = self:GetChild("VarNameLabel", self.varEidtFrameBasic)
    local namevalue = self:GetChild("NameEdit", varNameFrame)
    newinfo.name = namevalue:GetText()
    local varNameFrame = self:GetChild("VarNameLabel", self.varEidtFrameBasic)
    local namevalue = self:GetChild("NameEdit", varNameFrame)
    newinfo.name = namevalue:GetText()
    local varValueFrame = self:GetChild("VarValue", self.varEidtFrameBasic)
    local itemValueFrame = self:GetChild("ItemValue", self.varEidtFrameBasic)
    local boolValueFrame = self:GetChild("BoolenValue", self.varEidtFrameBasic)
    if varValueFrame:IsShown() then
      local valuestring = self:GetChild("NameEdit", varValueFrame)
      local NoDefaultVal = self:GetChild("NoVal", varValueFrame)
      if NoDefaultVal:IsShown() then
        newinfo.value = nil
      else
        newinfo.value = valuestring:GetText()
      end
    elseif boolValueFrame:IsShown() then
      local btn = self:GetChild("BoolSelectBtn", boolValueFrame)
      local point = self:GetChild("Point", btn)
      local posx = point:GetAnchorOffsetX()
      if posx < 10 then
        newinfo.value = false
      else
        newinfo.value = true
      end
    elseif itemValueFrame:IsShown() then
      local btn = self:GetChild("ValSelectBtn", itemValueFrame)
      newinfo.value = btn:GetClientID()
    end
  else
    local varNameFrame = self:GetChild("ListCell2", self.varEidtFrameInputSlide)
    if varNameFrame then
      local namevalue = self:GetChild("NameEdit", varNameFrame)
      newinfo.name = namevalue:GetText()
    end
    newinfo.value = {}
  end
  return newinfo
end

function DeveloperEditTriggerVarLibView:ShowEditFrameCloseBtn(type)
  local btn1 = self:GetChild("CloseBtn", self.varEidtFrameBasic)
  local btn2 = self:GetChild("CloseBtn2", self.varEidtFrameBasic)
  local btn3 = self:GetChild("CloseBtn", self.varEidtFrameInputSlide)
  local btn4 = self:GetChild("CloseBtn2", self.varEidtFrameInputSlide)
  if type == 2 then
    btn1:Hide()
    btn3:Hide()
    btn2:Show()
    btn4:Show()
  else
    btn1:Show()
    btn3:Show()
    btn2:Hide()
    btn4:Hide()
  end
end

function DeveloperEditTriggerVarLibView:SetIsExpanMenu(config, selTab, dataList, typeList, typeId, isExpan)
  local group_item
  for f_index = 1, #self.cellList[selTab] do
    local tmpGroup = self.cellList[selTab][f_index]
    local c_id = tmpGroup.uiItem:GetClientID()
    if c_id == typeId then
      group_item = tmpGroup
      break
    end
  end
  if isExpan == true then
    isExpan = 1
  else
    isExpan = 0
  end
  if group_item and isExpan ~= group_item.isOpen then
    self:UpdateList(config, selTab, dataList, typeList, typeId)
  end
end

function DeveloperEditTriggerVarLibView:SetSelectFrameById(curTab, typeId, varIdx, dataList, config)
  local groupItemData
  local index = 1
  local itemIndex = 1
  local topItemNum = 0
  for f_index = 1, #self.cellList[curTab] do
    local tmpGroup = self.cellList[curTab][f_index]
    local c_id = tmpGroup.uiItem:GetClientID()
    if c_id == typeId then
      index = f_index
      groupItemData = tmpGroup
      break
    elseif tmpGroup.isOpen == 1 then
      topItemNum = topItemNum + #tmpGroup.subItems
    end
  end
  if groupItemData then
    local items_table = dataList[typeId]
    local itemFrame
    for item_idx = 1, #items_table do
      if items_table[item_idx].id == varIdx then
        itemIndex = item_idx
        itemFrame = groupItemData.subItems[item_idx].uiItem
        break
      end
    end
    self:ShowValueSelectFrame(itemFrame, true)
    local height = config.sItemHeight * (itemIndex - 1 + topItemNum) + config.itemHeight * (index - 1)
    if self.uiPlaneHeight > self.uiPlaneMaxHeight then
      self.tabsList[curTab]:setCurOffsetY(-height)
    end
  end
end
