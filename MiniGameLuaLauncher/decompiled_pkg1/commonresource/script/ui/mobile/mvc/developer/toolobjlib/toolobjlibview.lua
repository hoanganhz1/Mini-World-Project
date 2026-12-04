local ToolObjLibView = Class("ToolObjLibView", ClassList.UIBaseView)

function ToolObjLibView:Create(param)
  return ClassList.ToolObjLibView.new(param)
end

function ToolObjLibView:Init()
  print("ToolObjLibView:Init:")
  self:GetChild("BodyTitleFrameName"):SetText(GetS(14505))
  self.data = {}
  self.data.curTabIndex = 1
  self.data.curLibData = {}
  self.data.curUseType = 1
  self.data.topTab = {
    {
      btnNameID = 14522,
      useType = 230001,
      btn = nil,
      btnname = nil,
      checked = nil
    },
    {
      btnNameID = 14523,
      useType = 240003,
      btn = nil
    },
    {
      btnNameID = 14524,
      useType = 300003,
      btn = nil
    },
    {
      btnNameID = 14539,
      useType = 590001,
      btn = nil
    }
  }
  self.data.CreateBtn = self:GetChild("BodyCreateBtn")
  self.data.CreateBtn_Font = self:GetChild("BodyCreateBtnName")
  self.data.CreateBtn_Font:SetFontSize(24)
  self.data.SelectBtn = self:GetChild("BodySelectBtn")
  self.data.SelectBtn_Font = self:GetChild("BodySelectBtnName")
  self.data.SelectBtn_Font:SetFontSize(24)
  self.emptyFont = getglobal("ToolObjLibBodyEmptyText")
  self.data.itemList = {}
  self.data.delete = false
  self.data.oldItemNum = {
    0,
    0,
    0
  }
  self.data.checkItemIndex = nil
  self.data.checkItemOfTab = nil
  self.data.check = nil
  self.data.openMenuItemIndex = nil
  local tapWidth = 130
  if self:GetDisplayBoardSwitch() then
    tapWidth = 106
  end
  for i = 1, #self.data.topTab do
    local tabbtn = self:GetChild("BodyTopBtn" .. i)
    local tabbtnname = self:GetChild("Name", tabbtn)
    local tabbtnchecked = self:GetChild("Checked", tabbtn)
    local node = self.data.topTab[i]
    tabbtn:SetPoint("left", "ToolObjLibBodyTop", "left", 8 + (i - 1) * tapWidth, 0)
    tabbtnname:SetText(GetS(node.btnNameID))
    node.btn = tabbtn
    node.btnname = tabbtnname
    node.checked = tabbtnchecked
  end
  getglobal("ToolObjLibBodyList1"):setPaddingY(10)
  getglobal("ToolObjLibBodyList2"):setPaddingY(10)
  getglobal("ToolObjLibBodyList3"):setPaddingY(10)
  getglobal("ToolObjLibBodyList4"):setPaddingY(10)
end

function ToolObjLibView:GetDisplayBoardSwitch()
  local on = false
  if ns_version then
    on = check_apiid_ver_conditions(ns_version.display_board_switch, false)
  end
  return on
end

function ToolObjLibView:DisplayBoardVisible()
  local on = self:GetDisplayBoardSwitch()
  local areaList = getglobal("ToolObjLibBodyList1")
  local areaListPlane = getglobal("ToolObjLibBodyList1Plane")
  local positionList = getglobal("ToolObjLibBodyList2")
  local positionListPlane = getglobal("ToolObjLibBodyList2Plane")
  local actorList = getglobal("ToolObjLibBodyList3")
  local actorListPlane = getglobal("ToolObjLibBodyList3Plane")
  local displayBoardList = getglobal("ToolObjLibBodyList4")
  local displayBoardListPlane = getglobal("ToolObjLibBodyList4Plane")
  local libBody = getglobal("ToolObjLibBody")
  local titleFrame = getglobal("ToolObjLibBodyTitleFrame")
  local top = getglobal("ToolObjLibBodyTop")
  local areaBtn = getglobal("ToolObjLibBodyTopBtn1")
  local positionBtn = getglobal("ToolObjLibBodyTopBtn2")
  local actorBtn = getglobal("ToolObjLibBodyTopBtn3")
  local displayBoardBtn = getglobal("ToolObjLibBodyTopBtn4")
  if on then
    areaList:SetWidth(442)
    areaListPlane:SetWidth(442)
    positionList:SetWidth(442)
    positionListPlane:SetWidth(442)
    actorList:SetWidth(442)
    actorListPlane:SetWidth(442)
    displayBoardList:SetWidth(442)
    displayBoardListPlane:SetWidth(442)
    libBody:SetWidth(442)
    titleFrame:SetWidth(442)
    top:SetWidth(442)
    areaBtn:SetWidth(102)
    positionBtn:SetWidth(102)
    actorBtn:SetWidth(102)
    displayBoardBtn:SetWidth(102)
    displayBoardBtn:Show()
  else
    areaList:SetWidth(436)
    areaListPlane:SetWidth(436)
    positionList:SetWidth(436)
    positionListPlane:SetWidth(436)
    actorList:SetWidth(436)
    actorListPlane:SetWidth(436)
    libBody:SetWidth(436)
    titleFrame:SetWidth(436)
    top:SetWidth(436)
    areaBtn:SetWidth(128)
    positionBtn:SetWidth(128)
    actorBtn:SetWidth(128)
    displayBoardBtn:Hide()
  end
end

function ToolObjLibView:Refresh(LibData, useType, nToolType)
  print("ToolObjLibView:Refresh:")
  self.data.curLibData = LibData
  self.data.curUseType = useType or 1
  if useType == 1 then
    self:UpdateTabBtn(nToolType)
  else
    if useType == self.data.chooseAreaID then
      nToolType = 1
    elseif useType == self.data.choosePosID then
      nToolType = 2
    elseif useType == self.data.chooseActorID then
      nToolType = 3
    elseif useType == self.data.chooseDisplayBoard then
      nToolType = 4
    end
    self:UpdateTabBtn(nToolType, useType)
  end
  self.data.topTab[2].btn:Show()
  self.data.topTab[3].btn:Show()
  if self:GetDisplayBoardSwitch() then
    self.data.topTab[4].btn:Show()
  end
  if GetInst("MiniClubInterface"):IsMiniClub() then
    self.data.topTab[2].btn:Hide()
    self.data.topTab[3].btn:Hide()
    self.data.topTab[4].btn:Hide()
  end
end

function ToolObjLibView:UpdateTabBtn(nToolType, useType)
  local oldTabIndex = self.data.curTabIndex
  self.data.oldItemNum[oldTabIndex] = self:GetNumberOfItem(oldTabIndex)
  self.data.curTabIndex = nToolType
  nToolType = nToolType or 1
  useType = useType or 1
  if 1 < useType then
    for i = 1, #self.data.topTab do
      if useType == self.data.topTab[i].useType then
        nToolType = i
      end
    end
  end
  for i = 1, #self.data.topTab do
    local tabbtn = self.data.topTab[i].btn
    local tabbtnname = self.data.topTab[i].btnname
    local tabbtnchecked = self.data.topTab[i].checked
    if useType and 1 < useType then
      tabbtn:Disable()
    else
      tabbtn:Enable()
    end
    if nToolType == i then
      tabbtnname:SetTextColor(76, 76, 76)
      tabbtnchecked:Show()
    else
      tabbtnname:SetTextColor(191, 228, 227)
      tabbtnchecked:Hide()
    end
  end
  self.data.curTabIndex = nToolType
  local listWidth = 436
  if self:GetDisplayBoardSwitch() then
    listWidth = 442
  end
  getglobal("ToolObjLibBodyList" .. self.data.curTabIndex):initData(listWidth, 485, 7, 1, true)
  if self:numberOfCellsInTableView() <= 0 then
    self.emptyFont:SetText(GetS(self.define.emptyString[nToolType]))
  else
    self.emptyFont:SetText("")
  end
  if oldTabIndex then
    getglobal("ToolObjLibBodyList" .. oldTabIndex):Hide()
  end
  getglobal("ToolObjLibBodyList" .. self.data.curTabIndex):Show()
  if nToolType == 3 then
    self.data.CreateBtn:Show()
    self.data.SelectBtn:Show()
    self.data.SelectBtn:SetPoint("bottomleft", "ToolObjLibBody", "bottomleft", 15, -6)
    self.data.CreateBtn:SetPoint("bottomright", "ToolObjLibBody", "bottomright", -15, -6)
  else
    self.data.CreateBtn:Show()
    self.data.SelectBtn:Hide()
    self.data.CreateBtn:SetPoint("bottom", "ToolObjLibBody", "bottom", 0, -6)
  end
end

function ToolObjLibView:numberOfCellsInTableView(tableView)
  if self.data.curLibData == nil then
    return 0
  end
  local num = self:GetNumberOfItem(self.data.curTabIndex)
  if self.data.delete == true then
    num = num + 1
  end
  if self.data.curTabIndex == 4 then
    num = TriggerObjLibMgr:GetDisplayBoardCount()
  end
  return num
end

function ToolObjLibView:GetNumberOfItem(nToolType)
  if self.data.curLibData == nil then
    return 0
  end
  local DataList = self.data.curLibData[nToolType]
  if DataList == nil then
    return 0
  end
  return #DataList.defList
end

function ToolObjLibView:tableCellSizeForIndex(tableview, index)
  local listWidth = 415
  if self:GetDisplayBoardSwitch() then
    listWidth = 420
  end
  return 11, 5, listWidth, 75
end

function ToolObjLibView:GetItemCell(tableview, blockIndex)
  local cell, uiIndex = tableview:dequeueCell(0)
  if not cell then
    local typeName = "Button"
    local itemName = tableview:GetName() .. "Item" .. uiIndex
    local templateName = "ToolObjLib_ItemTemplate"
    if self:GetDisplayBoardSwitch() then
      templateName = "ToolObjLib_ItemTemplate_DisplayboardShow"
    end
    local tableViewName = tableview:GetName()
    cell = UIFrameMgr:CreateFrameByTemplate(typeName, itemName, templateName, tableViewName)
  end
  cell:Show()
  return cell
end

function ToolObjLibView:tableCellAtIndex(tableview, index)
  local nToolType = self.data.curTabIndex
  local item = self:GetItemCell(tableview, index)
  if self.data.curLibData then
    local DataList = self.data.curLibData[nToolType]
    local i = index
    local checked = self:GetChild("Checked", item)
    local setbtn = self:GetChild("Set", item)
    local okbtn = self:GetChild("Ok", item)
    local name = self:GetChild("Name", item)
    local IconBkg = self:GetChild("IconBkg", item)
    local Icon = self:GetChild("Icon", item)
    local dataCount = #DataList.defList
    if nToolType == 4 then
      dataCount = TriggerObjLibMgr:GetDisplayBoardCount()
    end
    if i <= dataCount then
      item:Show()
      local def = DataList.defList[i]
      if nToolType == 4 then
        def = TriggerObjLibMgr:GetDisplayBoardByIndex(i - 1)
      end
      if self.data.curUseType == 1 then
        setbtn:Show()
        okbtn:Hide()
      else
        setbtn:Hide()
        okbtn:Show()
        if GetInst("MiniClubInterface"):IsMiniClub() and GetInst("MiniClubInterface"):isAreaBindClub(def.uuid) then
          okbtn:Hide()
        end
      end
      if i == self.data.checkItemIndex and nToolType == self.data.checkItemOfTab then
        checked:Show()
        self.data.check = checked
      else
        checked:Hide()
      end
      if def then
        print("i = ", i, ", def.name = ", def.name)
        print("uuid = ", def.uuid)
        name:SetText(def.name)
      end
      if nToolType == 3 then
        Icon:Show()
        IconBkg:Show()
        name:SetAnchorOffset(75, 0)
        if def then
          if def.monsterid == MONSTER_VEHICLE then
            SetVehicleModelIcon(Icon, def.monsterid, "", def.userdata, VEHICLE_MODEL)
          else
            local monsterdef = MonsterCsv:get(def.monsterid)
            if monsterdef then
              if monsterdef.ModelType == 3 then
                AvatarSetIconByID(monsterdef, Icon)
              elseif monsterdef.ModelType == MONSTER_CUSTOM_MODEL then
                SetModelIcon(Icon, monsterdef.Model, ACTOR_MODEL)
              elseif monsterdef.ModelType == MONSTER_FULLY_CUSTOM_MODEL then
                SetModelIcon(Icon, monsterdef.Model, FULLY_ACTOR_MODEL)
              elseif monsterdef.ModelType == MONSTER_IMPORT_MODEL then
                SetModelIcon(Icon, monsterdef.Model, IMPORT_ACTOR_MODEL)
              else
                local path = "ui/roleicons/" .. monsterdef.Icon .. ".png"
                Icon:SetTexture(path, true)
              end
            end
          end
        end
      else
        Icon:Hide()
        IconBkg:Hide()
        name:SetAnchorOffset(13, 0)
      end
    else
      item:Hide()
    end
    if DataList.defList then
      local num = #DataList.defList
      if nToolType == 4 then
        num = TriggerObjLibMgr:GetDisplayBoardCount()
      end
      local y = num * 80 + 20
      y = y < 512 and 512 or y
      getglobal("ToolObjLibBodyList" .. nToolType .. "Plane"):SetHeight(y)
    end
  else
    self.emptyFont:SetText("")
    item:Hide()
  end
  return item
end

function ToolObjLibView:GetCheck(nToolType, nItemIndex)
  local item = getglobal("ToolObjLibBodyList" .. nToolType):cellAtIndex(nItemIndex - 1)
  local checked
  if item then
    checked = self:GetChild("Checked", item)
  end
  return checked
end

function ToolObjLibView:UpdateChecked(nToolType, nItemIndex)
  if self.data.check then
    self.data.check:Hide()
  end
  self.data.checkItemOfTab = nToolType
  self.data.checkItemIndex = nItemIndex
  self.data.check = self:GetCheck(nToolType, nItemIndex)
  self.data.check:Show()
end

function ToolObjLibView:DeleteCheckItem()
  self.data.delete = true
  if self.data.openMenuItemIndex then
    self:refreshItem(self.data.openMenuItemIndex)
  end
  self.data.delete = false
end

function ToolObjLibView:refreshItem(begin)
  begin = begin or 1
  local tableview = getglobal("ToolObjLibBodyList" .. self.data.curTabIndex)
  local i = begin
  local endIndex = begin + 7
  while i <= endIndex do
    tableview:updateCellAtIndex(i - 1)
    i = i + 1
  end
end

function ToolObjLibView:RefreshCheckItem()
  if self.data.openMenuItemIndex then
    getglobal("ToolObjLibBodyList" .. self.data.curTabIndex):updateCellAtIndex(self.data.openMenuItemIndex - 1)
  end
end

function ToolObjLibView:OpenSetMenu(curTabIndex, nItemIndex)
  local item = getglobal("ToolObjLibBodyList" .. curTabIndex):cellAtIndex(nItemIndex - 1)
  if item then
    self.data.openMenuItemIndex = nItemIndex
    local menuFrame = getglobal("ToolObjLibBodyHandle")
    local menu = getglobal("ToolObjLibBodyHandleBody")
    local replaceBtn = getglobal("ToolObjLibBodyHandleBodyReplace")
    local copyBtn = getglobal("ToolObjLibBodyHandleBodyCopy")
    local itemUI = item:GetName()
    if curTabIndex == 4 then
      menu:SetHeight(240)
    elseif curTabIndex == 1 then
      menu:SetHeight(180)
    else
      menu:SetHeight(120)
    end
    menu:SetPoint("right", itemUI, "right", -50, 0)
    menuFrame:Show()
    if curTabIndex == 1 or curTabIndex == 4 then
      replaceBtn:Show()
    else
      replaceBtn:Hide()
    end
    if curTabIndex == 4 then
      copyBtn:Show()
    else
      copyBtn:Hide()
    end
    local modifyNameNode = getglobal("ToolObjLibBodyHandleBodyModifyNameName")
    if curTabIndex == 4 then
      if modifyNameNode then
        modifyNameNode:SetText(GetS(15009))
      end
    elseif modifyNameNode then
      modifyNameNode:SetText(GetS(14525))
    end
  end
end

function ToolObjLibView:CloseSetMenu()
  local menuFrame = getglobal("ToolObjLibBodyHandle")
  if menuFrame:IsShown() then
    menuFrame:Hide()
  end
end

function ToolObjLibView:UpdateItemNum()
  self.data.oldItemNum[self.data.curTabIndex] = self:GetNumberOfItem(oldTabIndex)
end

function ToolObjLibView:ScrollListEnd(tapType)
  if type(tapType) ~= "number" then
    return
  end
  if tapType < 1 or 4 < tapType then
    return
  end
  local listNode
  if tapType == 1 then
    listNode = getglobal("ToolObjLibBodyList1")
  elseif tapType == 2 then
    listNode = getglobal("ToolObjLibBodyList2")
  elseif tapType == 3 then
    listNode = getglobal("ToolObjLibBodyList3")
  else
    listNode = getglobal("ToolObjLibBodyList4")
  end
  if not listNode then
    return
  end
  listNode:scrollToBottom()
end
