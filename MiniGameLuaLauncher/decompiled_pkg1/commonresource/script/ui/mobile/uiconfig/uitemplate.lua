local function inheritClone(basedata, selfdata)
  print("inheritClone:begin:")
  
  if not basedata or "table" ~= type(basedata) then
    print("error:")
    return
  end
  local temp = table.clone(basedata)
  if selfdata and "table" == type(selfdata) then
    table.merge(temp, selfdata)
  end
  return temp
end

UITemplateBaseFuncMgr = {
  func_map = {},
  registerFunc = function(self, btnname, func, userdata)
    print("registerFunc:", btnname, func, userdata)
    if btnname and func and "function" == type(func) then
      self.func_map[btnname] = {func, userdata}
    end
  end,
  getFunc = function(self, btnname)
    print("getFunc:", btnname)
    if self.func_map[btnname] then
      return unpack(self.func_map[btnname])
    else
      return nil
    end
  end
}

function TemplateCloseBtn_OnClick(name)
  if not this then
    return
  end
  local btnname = name or this:GetName()
  local func, userdata = UITemplateBaseFuncMgr:getFunc(btnname)
  if func and "function" == type(func) then
    print("userself handle:")
    func(userdata)
  else
    print("common handle:")
    local parent = this:GetParentFrame()
    if parent then
      local parentname = parent:GetName()
      if GetInst("UIManager") and GetInst("UIManager"):GetCtrl(parentname) then
        GetInst("UIManager"):Close(parentname)
      else
        parent:Hide()
      end
    end
  end
end

function TemplateHelpBtnBtn_OnClick()
  print("TemplateHelpBtnBtn_OnClick:")
  local btnname = this:GetName()
  local func, userdata = UITemplateBaseFuncMgr:getFunc(btnname)
  if func and "function" == type(func) then
    print("userself handle:")
    func(userdata)
  else
    print("common handle:")
    local frameUI = this:GetParentFrame():GetName() .. "HelpFrame"
    if frameUI and HasUIFrame(frameUI) then
      getglobal(frameUI):Show()
    end
  end
end

function SetFontStringBaseColorIndex(UIName, bIsChecked)
  if UIName and bIsChecked and HasUIFrame(UIName) then
    local fontstring = getglobal(UIName)
    local curIndex = fontstring:GetBaseColor()
    if 0 < curIndex then
    end
  end
end

function TemplateSwitchBtn_OnClick(switchName, bShowBtnName)
  print("TemplateSwitchBtn_OnClick:")
  local state = 0
  local bkg = getglobal(switchName .. "Bkg")
  local point = getglobal(switchName .. "Point")
  print("switchName = ", switchName)
  if point:GetRealLeft() - bkg:GetRealLeft() > 33 then
    TemplateSwitchBtn_SetState(switchName, 0, bShowBtnName)
    state = 0
  else
    TemplateSwitchBtn_SetState(switchName, 1, bShowBtnName)
    state = 1
  end
  print("state = ", state)
  return state
end

function TemplateSwitchBtn_SetState(switchName, bIsOpen, bShowBtnName)
  local bkg = getglobal(switchName .. "Bkg")
  local point = getglobal(switchName .. "Point")
  local name = getglobal(switchName .. "Name")
  if bIsOpen == 1 then
    point:SetPoint("right", switchName, "right", 0, 0)
    if bkg then
      bkg:Show()
    end
    if bShowBtnName then
      name:SetPoint("center", switchName .. "Point", "center", 0, 0)
      getglobal(switchName .. "Name"):SetText(GetS(21742))
    end
  else
    point:SetPoint("left", switchName, "left", -2, 0)
    if bkg then
      bkg:Hide()
    end
    if bShowBtnName then
      name:SetPoint("center", switchName .. "Point", "center", 0, 0)
      getglobal(switchName .. "Name"):SetText(GetS(21743))
    end
  end
end

function TemplateSwitchBtn_GetState(switchName)
  local state = 0
  local bkg = getglobal(switchName .. "Bkg")
  local point = getglobal(switchName .. "Point")
  if point:GetRealLeft() - bkg:GetRealLeft() > 20 then
    state = 1
  else
    state = 0
  end
  return state
end

function TemplateTickBtn_Init(infoList)
  if infoList and "table" == type(infoList) and infoList.preUIName then
    print("ok:")
    local preUIName = infoList.preUIName
    for i = 1, #infoList do
      local btnUI = preUIName .. i
      if not HasUIFrame(btnUI) then
        break
      end
      local name = getglobal(btnUI .. "Name")
      name:SetText(GetS(infoList[i].nameID))
      if infoList[i].descID then
        local descID = infoList[i].descID
        if infoList[i].descID_mobile and GetClientInfo():isMobile() then
          descID = infoList[i].descID_mobile
        end
      else
      end
    end
  end
end

function TemplateTickBtn_SingleSelect(infoList, curIndex)
  print("TemplateTickBtn_SingleSelect:", curIndex)
  if infoList and "table" == type(infoList) and infoList.preUIName then
    print("ok:")
    local preUIName = infoList.preUIName
    for i = 1, #infoList do
      local btnUI = preUIName .. i
      if not HasUIFrame(btnUI) then
        break
      end
      local tick = getglobal(btnUI .. "Tick")
      if curIndex == i then
        tick:Show()
      else
        tick:Hide()
      end
    end
  end
end

function TemplateTabBtn_Init(preUIName, infoList, relativeTo, relativePoint, topOffset, bHasIcon)
  if bHasIcon == nil then
    bHasIcon = true
  end
  if preUIName and infoList and "table" == type(infoList) then
    local y = topOffset or 0
    for i = 1, #infoList do
      local btnUI = preUIName .. i
      if not HasUIFrame(btnUI) then
        break
      end
      local btn = getglobal(btnUI)
      local name = getglobal(btnUI .. "Name")
      if infoList[i].bHide then
        btn:Hide()
        if infoList[i].cfgName then
          name:SetText(infoList[i].cfgName)
        else
          name:SetText(GetS(infoList[i].nameID))
        end
      else
        btn:Show()
        if infoList[i].cfgName then
          name:SetText(infoList[i].cfgName)
        else
          name:SetText(GetS(infoList[i].nameID))
        end
        if bHasIcon then
          local icon = getglobal(btnUI .. "Icon")
          if infoList[i].iconW and infoList[i].iconH then
            icon:SetSize(infoList[i].iconW, infoList[i].iconH)
          end
        elseif HasUIFrame(btnUI .. "Icon") then
          local icon = getglobal(btnUI .. "Icon")
          icon:Hide()
        end
      end
    end
    TemplateTabBtn_UpdateLayout(preUIName, infoList, relativeTo, relativePoint, topOffset)
  end
end

function TemplateTabBtn_UpdateLayout(preUIName, infoList, relativeTo, relativePoint, topOffset)
  if preUIName and infoList and "table" == type(infoList) then
    local y = topOffset or 0
    for i = 1, #infoList do
      local btnUI = preUIName .. i
      if not HasUIFrame(btnUI) then
        break
      end
      local btn = getglobal(btnUI)
      if btn:IsShownSelf() and relativeTo and HasUIFrame(relativeTo) then
        btn:SetPoint(relativePoint, relativeTo, relativePoint, 0, y)
        if preUIName == "ShopLeftPanelBtn" then
          y = y + 72
        else
          y = y + 65
        end
      end
    end
  end
end

function TemplateTabBtn2_SetState(infoList, curIndex)
  print("TemplateTabBtn2_OnClick:", curIndex)
  if infoList and "table" == type(infoList) then
    print("ok:")
    local preUIName = infoList.preUIName
    for i = 1, #infoList do
      local btnUI = ""
      if preUIName and 0 < #preUIName then
        btnUI = preUIName .. i
      else
        btnUI = infoList[i].uiName
      end
      print("btnUI = ", btnUI)
      if not HasUIFrame(btnUI) then
        break
      end
      local btn = getglobal(btnUI)
      local name = getglobal(btnUI .. "Name")
      local checkedName = getglobal(btnUI .. "CheckedName")
      local checkedBkg = getglobal(btnUI .. "CheckedBG")
      name:SetText(GetS(infoList[i].nameID))
      checkedName:SetText(GetS(infoList[i].nameID))
      if curIndex == i then
        print("checked:")
        name:Hide()
        checkedName:Show()
        checkedBkg:Show()
      else
        print("not checked:")
        name:Show()
        checkedName:Hide()
        checkedBkg:Hide()
      end
    end
  end
end

function TemplateTabBtn3_SetState(infoList, curIndex)
  print("TemplateTabBtn3_SetState:", curIndex)
  if infoList and "table" == type(infoList) then
    print("ok:")
    local preUIName = infoList.preUIName
    for i = 1, #infoList do
      local btnUI = ""
      if preUIName and 0 < #preUIName then
        btnUI = preUIName .. i
      else
        btnUI = infoList[i].uiName
      end
      print("btnUI = ", btnUI)
      if not HasUIFrame(btnUI) then
        break
      end
      local name = getglobal(btnUI .. "Name")
      local checked = getglobal(btnUI .. "Checked")
      name:SetText(infoList[i].txtName)
      if curIndex == i then
        print("checked:")
        checked:Show()
        if infoList.checkedColor and "table" == type(infoList.checkedColor) then
          name:SetTextColor(infoList.checkedColor[1], infoList.checkedColor[2], infoList.checkedColor[3])
        end
      else
        print("not checked:")
        checked:Hide()
        if infoList.normalColor and "table" == type(infoList.normalColor) then
          name:SetTextColor(infoList.normalColor[1], infoList.normalColor[2], infoList.normalColor[3])
        end
        if getglobal("ModsLibEditorItemPart"):IsShown() then
          name:SetTextColor(191, 228, 227)
        end
      end
    end
  end
end

function CommonHelpFrame1_OnLoad()
  getglobal("CommonHelpFrame1TitleName"):SetText(GetS(4765))
end

function TemplateEditBoxCoderBtn_OnClick(editBox, coderBtn)
  if editBox then
    if editBox.ChangeCoderEditMethod then
      editBox:ChangeCoderEditMethod()
    end
    TemplateEditBoxCoderBtn_OnShow(editBox, coderBtn)
  end
end

function TemplateEditBoxCoderBtn_OnShow(editBox, coderBtn)
  if editBox and coderBtn and editBox.IsCoderEditMethod then
    if editBox:IsCoderEditMethod() then
      getglobal(coderBtn:GetName() .. "ShowIcon"):Hide()
      getglobal(coderBtn:GetName() .. "HideIcon"):Show()
    else
      getglobal(coderBtn:GetName() .. "ShowIcon"):Show()
      getglobal(coderBtn:GetName() .. "HideIcon"):Hide()
    end
  end
end
