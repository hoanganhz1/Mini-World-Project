local DeveloperEditTriggerView = Class("DeveloperEditTriggerView", ClassList.UIBaseView)

function DeveloperEditTriggerView:Create(param)
  return ClassList.DeveloperEditTriggerView.new(param)
end

function DeveloperEditTriggerView:Init()
  self.groupSlidingFrame = getglobal("DeveloperEditTriggerGroupList")
  self.itemSlidingFrame = getglobal("DeveloperEditTriggerItemList")
  self.itemTitleBox = getglobal("DeveloperEditTriggerTitleBox")
  self.itemTitleDefault = getglobal("DeveloperEditTriggerTitleBoxDefault")
  self.itemEmptyBg = getglobal("DeveloperEditTriggerEmptyBg")
  self.itemEmptyTitle = getglobal("DeveloperEditTriggerEmptyTitle")
  self.itemTitle = getglobal("DeveloperEditTriggerTitle")
  self.itemSwitchTitle = getglobal("DeveloperEditTriggerSwitchTitle")
  self.itemSwitchBtn = getglobal("DeveloperEditTriggerSwitchBtn")
  self.itemLine = getglobal("DeveloperEditTriggerLine")
  self.addGroupBtn = getglobal("DeveloperEditTriggerAddGroupBtn")
  self.exitHandleModeBtn = getglobal("DeveloperEditTriggerExitHandleModeBtn")
  self.coverBtn = getglobal("DeveloperEditTriggerCoverBtn")
  self.sortOKBtn = getglobal("DeveloperEditTriggerOkBtn")
  self.remarkBtn = getglobal("DeveloperEditTriggerRemarkBtn")
  self.remarkBtnName = getglobal("DeveloperEditTriggerRemarkBtnName")
  self.remarkBtnPic = getglobal("DeveloperEditTriggerRemarkBtnPic")
  self.remarkBtnPress = getglobal("DeveloperEditTriggerRemarkBtnPicPress")
  self.remarkReSetPanel = getglobal("RemarkReSet")
  self.remarkReSetNum = getglobal("RemarkReSetNum")
  self.remarkReSetNum:SetText("0/0")
  self.remarkBtnName:SetText(GetS(13057))
  self.maxChar = 300
  self.itemTitleBox:setMaxChar(self.maxChar)
  local debugCtrl = GetInst("MiniUIManager"):GetCtrl("DebugFrame")
  if debugCtrl then
    debugCtrl:SetSwitchTitle(GetS(15450))
  end
  self.tempData = {}
  self.grouptempData = {}
end

function DeveloperEditTriggerView:GetGroupBtnByIndex(index)
  local type_name = "Button"
  local parent_name = "DeveloperEditTriggerGroupList"
  local template_name = "DeveloperEditTriggerGroupListBtnTemplate"
  local group_name = parent_name .. "Btn" .. index
  local btnObj
  if not HasUIFrame(group_name) then
    btnObj = UIFrameMgr:CreateFrameByTemplate(type_name, group_name, template_name, parent_name)
    btnObj:SetClientID(index)
  else
    btnObj = getglobal(group_name)
  end
  return btnObj
end

function DeveloperEditTriggerView:UpdateGroup(groupDataList, openList, groupIndex, itemIndex, itemData, stateList, ItemOrderConfig)
  print("UpdateGroup:ItemOrderConfig:")
  print(ItemOrderConfig)
  self.grouptempData.m_groupDataList = groupDataList
  self.grouptempData.m_groupIndex = groupIndex
  self.grouptempData.m_itemIndex = itemIndex
  self.grouptempData.m_itemData = itemData
  self.grouptempData.m_stateList = stateList
  self.grouptempData.m_ItemOrderConfig = ItemOrderConfig
  local btnColor = self.define.groupBtnDefine.btnColor
  local offsetY = self.define.groupBtnDefine.offsetY
  local height = self.define.groupBtnDefine.height
  local count = self.define.groupBtnDefine.btnCount
  local childHeight = self.define.groupBtnDefine.childHeight
  local childCount = self.define.groupBtnDefine.childCount
  local childOffsetX = self.define.groupBtnDefine.childOffsetX
  local btnListHeight = self.define.groupBtnDefine.btnListHeight
  local btnListWidth = self.define.groupBtnDefine.btnListWidth
  local y = self.define.groupBtnDefine.startY
  local bNeedShowOkBtn = false
  for i = 1, count do
    local btnObj = self:GetChild("Btn" .. i, self.groupSlidingFrame)
    btnObj:SetPoint("top", "DeveloperEditTriggerGroupListPlane", "top", 0, y)
    if i <= #groupDataList then
      btnObj:Show()
      y = y + height
      local groupData = groupDataList[i]
      local redTagObj = self:GetChild("RedTag", btnObj)
      local sighTagObj = self:GetChild("SighTag", btnObj)
      local list = self:GetChild("List", btnObj)
      self:ShowParamTags(stateList[i], redTagObj, sighTagObj)
      local dirObj = self:GetChild("Dir", btnObj)
      local btnListH = 0
      if openList[i] and openList[i].isOpen then
        dirObj:SetAngle(self.define.openAngle)
        list:Show()
        local cell_sum = groupData and #groupData or 0
        cell_sum = cell_sum + 1
        if cell_sum <= 6 then
          btnListH = btnListH + cell_sum * childHeight
          list:SetSizeNoRecal(btnListWidth, btnListH)
        else
          btnListH = btnListH + btnListHeight
          btnListH = 350
          list:SetSizeNoRecal(btnListWidth, btnListH)
          btnListH = btnListH + offsetY
        end
        if groupData.isDirty then
          local sOffsetY = list:getCurOffsetY()
          list:initData(btnListWidth, btnListH, 8, 1, false)
          list:scrollTo(sOffsetY)
        end
        if i ~= groupIndex then
          for idx = 1, #groupData do
            local childItem = list:cellAtIndex(idx - 1)
            if childItem then
              local checked = self:GetChild("Checked", childItem)
              checked:Hide()
            end
          end
        end
      else
        list:Hide()
        dirObj:SetAngle(self.define.closeAngle)
      end
      y = y + btnListH + offsetY
      for j = 1, #groupData do
        if ItemOrderConfig and ItemOrderConfig.fucType == ItemOrderConfig.fucTypeDefine.item and ItemOrderConfig.groupIndex == i and ItemOrderConfig.itemIndex == j then
          bNeedShowOkBtn = true
        end
      end
      local upBtnObj = self:GetChild("UpBtn", btnObj)
      local downBtnObj = self:GetChild("DownBtn", btnObj)
      upBtnObj:Hide()
      downBtnObj:Hide()
      local fucBtnObj = self:GetChild("FucBtn", btnObj)
      if ItemOrderConfig and ItemOrderConfig.fucType == ItemOrderConfig.fucTypeDefine.group then
        fucBtnObj:Hide()
        if ItemOrderConfig.groupIndex == i then
          upBtnObj:Show()
          downBtnObj:Show()
          bNeedShowOkBtn = true
        end
      else
        fucBtnObj:Show()
      end
    else
      btnObj:Hide()
    end
    local nameObj = self:GetChild("Btn" .. i .. "Name", self.groupSlidingFrame)
    local groupNumber = groupDataList[i] == nil and 0 or #groupDataList[i]
    local textStr = 0 < groupNumber and " #c009788(" .. groupNumber .. ")#n" or ""
    if groupDataList[i] and groupDataList[i].groupname and groupDataList[i].groupname ~= "" then
      textStr = groupDataList[i].groupname .. textStr
    else
      textStr = self.define.groupBtnDefine.btnDefaultName .. i .. textStr
    end
    nameObj:SetText(textStr)
    nameObj:SetTextColor(55, 54, 48)
  end
  self.sortOKBtn:Hide()
  if bNeedShowOkBtn then
    self.sortOKBtn:Show()
  end
  if y > self.define.groupBtnDefine.planeBaseHeight then
    self:GetChild("Plane", self.groupSlidingFrame):SetSizeNoRecal(self.define.groupBtnDefine.planeBaseWidth, y)
  else
    self:GetChild("Plane", self.groupSlidingFrame):SetSizeNoRecal(self.define.groupBtnDefine.planeBaseWidth, self.define.groupBtnDefine.planeBaseHeight)
  end
end

function DeveloperEditTriggerView:UpdateGroupChildByIndex(curGroupIndex, curItemIndex, groupDataList, groupIndex, itemIndex, itemData, stateList, ItemOrderConfig)
  self.grouptempData.m_groupDataList = groupDataList
  self.grouptempData.m_groupIndex = groupIndex
  self.grouptempData.m_itemIndex = itemIndex
  self.grouptempData.m_itemData = itemData
  self.grouptempData.m_stateList = stateList
  self.grouptempData.m_ItemOrderConfig = ItemOrderConfig
  local btnObj = self:GetChild("Btn" .. curGroupIndex, self.groupSlidingFrame)
  local list = self:GetChild("List", btnObj)
  local cell = list:cellAtIndex(curItemIndex - 1)
  self:UpdateGroupChild(cell, curGroupIndex, curItemIndex, groupDataList, groupIndex, itemIndex, itemData, stateList, ItemOrderConfig)
end

function DeveloperEditTriggerView:scrollGroupToBottom(curGroupIndex)
  local btnObj = self:GetChild("Btn" .. curGroupIndex, self.groupSlidingFrame)
  local list = self:GetChild("List", btnObj)
  list:scrollToBottom()
end

function DeveloperEditTriggerView:UpdateGroupChild(cell, curGroupIndex, curItemIndex, groupDataList, groupIndex, itemIndex, itemData, stateList, ItemOrderConfig)
  if cell == nil then
    return
  end
  local i = curGroupIndex
  local j = curItemIndex
  local groupData = groupDataList[i]
  local childBtnObj = cell
  local childBtnChecked = self:GetChild("Checked", childBtnObj)
  local childBtnAdd = self:GetChild("Add", childBtnObj)
  local childAddIconObj = self:GetChild("IconAdd", childBtnObj)
  local childAddTextObj = self:GetChild("TextAdd", childBtnObj)
  local childNameObj = self:GetChild("Name", childBtnObj)
  local childFucBtnObj = self:GetChild("FucBtn", childBtnObj)
  local childSwitchBtnObj = self:GetChild("SwitchBtn", childBtnObj)
  local childRedTagObj = self:GetChild("RedTag", childBtnObj)
  local childSighTagObj = self:GetChild("SighTag", childBtnObj)
  local upBtnObj = self:GetChild("UpBtn", childBtnObj)
  local downBtnObj = self:GetChild("DownBtn", childBtnObj)
  upBtnObj:Hide()
  downBtnObj:Hide()
  local childCount = groupData and #groupData or 0
  childCount = childCount + 1
  print("UpdateGroupChild:childCount = ", childCount)
  if j <= #groupData then
    itemData = groupDataList[i][j]
    childNameObj:SetText(itemData.title)
    childBtnAdd:Hide()
    childAddIconObj:Hide()
    childAddTextObj:Hide()
    childNameObj:Show()
    childFucBtnObj:Show()
    local stateData = stateList[i].param[j]
    self:ShowParamTags(stateData, childRedTagObj, childSighTagObj)
    local isUse = stateList[i].param[j].isUse
    childSwitchBtnObj:Show()
    if isUse then
      self:GetChild("Check", childSwitchBtnObj):Show()
    else
      self:GetChild("Check", childSwitchBtnObj):Hide()
    end
    local fucBtnObj = self:GetChild("FucBtn", childBtnObj)
    if ItemOrderConfig and ItemOrderConfig.fucType == ItemOrderConfig.fucTypeDefine.item then
      if ItemOrderConfig.groupIndex == i then
        fucBtnObj:Hide()
        if ItemOrderConfig.itemIndex == j then
          upBtnObj:Show()
          downBtnObj:Show()
        end
      else
        fucBtnObj:Show()
      end
    end
  elseif j == childCount then
    childNameObj:SetText(self.define.groupBtnDefine.childAddBtnName)
    childBtnAdd:Show()
    childAddIconObj:Show()
    childAddTextObj:Show()
    childNameObj:Hide()
    childFucBtnObj:Hide()
    childRedTagObj:Hide()
    childSighTagObj:Hide()
    childSwitchBtnObj:Hide()
    if childBtnObj then
      if self.define.m_boldmodle == false then
        childBtnObj:Show()
      else
        childBtnObj:Hide()
      end
    else
    end
  end
  local __currentShowGroup, __currentShowItem = GetInst("UIManager"):GetCtrl("DeveloperEditTrigger"):GetCurEditInnerIndex()
  __currentShowGroup = __currentShowGroup or 0
  __currentShowItem = __currentShowItem or 0
  if __currentShowGroup == i and __currentShowItem == j then
    childBtnChecked:Show()
  else
    childBtnChecked:Hide()
  end
end

function DeveloperEditTriggerView:UpdateItemState(itemData, openData, stateData, params, triggerid, itemIndex)
  local tableView = self.itemSlidingFrame
  for idx = 1, #self.define.itemBtnDefine.btnName do
    local childData = self:GetItemChildDataByIndex(itemData, idx)
    local btnObj = self:GetChild("Btn" .. idx, tableView)
    local typeRedTagObj = self:GetChild("RedTag", btnObj)
    local typeSighTagObj = self:GetChild("SighTag", btnObj)
    self:ShowParamTags(stateData.param[idx], typeRedTagObj, typeSighTagObj)
    if openData.param[idx].isOpen then
      local list = self:GetChild("List", btnObj)
      for jdx = 1, #childData do
        local childBtnObj = list:cellAtIndex(jdx - 1)
        if childBtnObj then
          local childNameObj = self:GetChild("Name", childBtnObj)
          local childRedTagObj = self:GetChild("RedTag", childBtnObj)
          local childSighTagObj = self:GetChild("SighTag", childBtnObj)
          local childSwitchBtnObj = self:GetChild("SwitchBtn", childBtnObj)
          local childStatData = stateData.param[idx].param[jdx]
          self:ShowParamTags(childStatData, childRedTagObj, childSighTagObj)
          local isCanUse = childStatData.isUse
          if isCanUse then
            self:GetChild("Check", childSwitchBtnObj):Show()
          else
            self:GetChild("Check", childSwitchBtnObj):Hide()
          end
          local dataIndex = {
            triggerid = triggerid,
            itemIndex = itemIndex,
            typeIndex = idx,
            childIndex = jdx,
            modpacketid = self.define.modpacketid
          }
          childNameObj:SetText(self:GetItemOptionNameByID(childData[jdx], params, dataIndex))
        end
      end
    end
  end
end

function DeveloperEditTriggerView:UpdateViewState(groupList, openList, stateList, groupIdx, itemIdx, params)
  local tableView = self.groupSlidingFrame
  if groupIdx and itemIdx then
    local btnObj = self:GetChild("Btn" .. groupIdx, tableView)
    local redTagObj = self:GetChild("RedTag", btnObj)
    local sighTagObj = self:GetChild("SighTag", btnObj)
    if not stateList or not stateList[groupIdx] then
      return
    end
    self:ShowParamTags(stateList[groupIdx], redTagObj, sighTagObj)
    local list = self:GetChild("Btn" .. groupIdx .. "List", tableView)
    local childBtnObj = list:cellAtIndex(itemIdx - 1)
    if childBtnObj then
      local childRedTagObj = self:GetChild("RedTag", childBtnObj)
      local childSighTagObj = self:GetChild("SighTag", childBtnObj)
      local childSwitchBtnObj = self:GetChild("SwitchBtn", childBtnObj)
      if not stateList[groupIdx].param then
        return
      end
      local stateData = stateList[groupIdx].param[itemIdx]
      self:ShowParamTags(stateData, childRedTagObj, childSighTagObj)
      local isCanUse = stateData.isUse
      if isCanUse then
        self:GetChild("Check", childSwitchBtnObj):Show()
      else
        self:GetChild("Check", childSwitchBtnObj):Hide()
      end
      local itemData = groupList[groupIdx][itemIdx]
      local openData = openList[groupIdx].param[itemIdx]
      local triggerid = itemData.triggerid
      self:UpdateItemState(itemData, openData, stateData, params, triggerid, itemIdx)
    else
      print("ERROR childBtnObj not exist " .. itemIdx)
    end
  end
end

function DeveloperEditTriggerView:GetItemChildDataByIndex(itemData, index)
  if index == 1 then
    return itemData.event
  elseif index == 2 then
    return itemData.condition
  elseif index == 3 then
    return itemData.action
  end
end

function DeveloperEditTriggerView:UpdateItem(groupIndex, openList, itemIndex, itemData, stateList, ItemOrderConfig, itemParams, noRefreshList)
  if ItemOrderConfig then
    print("ItemOrderConfig:")
    print(ItemOrderConfig)
  end
  self.tempData.m_groupIndex = groupIndex
  self.tempData.m_itemIndex = itemIndex
  self.tempData.m_itemData = itemData
  self.tempData.m_stateList = stateList
  self.tempData.m_ItemOrderConfig = ItemOrderConfig
  self.tempData.m_itemParams = itemParams
  if not (groupIndex and itemIndex) or not itemData then
    self.itemSlidingFrame:Hide()
    self.itemTitleBox:Hide()
    self.itemTitle:Hide()
    self.remarkBtn:Hide()
    self.itemSwitchBtn:Hide()
    self.itemSwitchTitle:Hide()
    self.itemEmptyBg:Show()
    self.itemEmptyTitle:Show()
    self.itemLine:Hide()
  else
    self.itemSlidingFrame:Show()
    self.itemTitleBox:Show()
    self.itemTitle:Show()
    self.remarkBtn:Show()
    self.itemSwitchBtn:Show()
    self.itemSwitchTitle:Show()
    self.itemEmptyBg:Hide()
    self.itemEmptyTitle:Hide()
    self.itemLine:Show()
    if itemData.desc and itemData.desc ~= "" then
      self:SetTitleBoxDefaultText("")
      self:SetTitleBoxText(itemData.desc)
      self:SetIsRemark(true)
    else
      self:SetTitleBoxDefaultText()
      self:SetTitleBoxText("")
      self:SetIsRemark(false)
    end
    if not (stateList and stateList[groupIndex] and stateList[groupIndex].param) or not stateList[groupIndex].param[itemIndex] then
      return
    end
    local isUse = stateList[groupIndex].param[itemIndex].isUse
    if isUse then
      self:GetChild("Check", self.itemSwitchBtn):Show()
    else
      self:GetChild("Check", self.itemSwitchBtn):Hide()
    end
    local offsetY = self.define.itemBtnDefine.offsetY
    local height = self.define.itemBtnDefine.height
    local childHeight = self.define.itemBtnDefine.childHeight
    local childOffsetX = self.define.itemBtnDefine.childOffsetX
    local childCount = self.define.itemBtnDefine.childCount
    local btnListHeight = self.define.itemBtnDefine.btnListHeight
    local y = 0
    local btnPlaneH = 0
    local btnListH = 0
    for i = 1, #self.define.itemBtnDefine.btnName do
      local btnObj = self:GetChild("Btn" .. i, self.itemSlidingFrame)
      btnObj:SetPoint("top", "DeveloperEditTriggerItemListPlane", "top", 0, y)
      local btnNameObj = self:GetChild("Name", btnObj)
      btnNameObj:SetText(self.define.itemBtnDefine.btnName[i])
      y = y + height
      btnPlaneH = 0
      btnListH = 0
      local typeRedTagObj = self:GetChild("RedTag", btnObj)
      local typeSighTagObj = self:GetChild("SighTag", btnObj)
      local stateData = stateList[groupIndex].param[itemIndex].param[i]
      self:ShowParamTags(stateData, typeRedTagObj, typeSighTagObj)
      local dirObj = self:GetChild("Btn" .. i .. "Dir", self.itemSlidingFrame)
      local list = self:GetChild("Btn" .. i .. "List", self.itemSlidingFrame)
      local addbtn = self:GetChild("Btn" .. i .. "AddBtn", self.itemSlidingFrame)
      if addbtn then
        if self.define.m_boldmodle == false then
          addbtn:Show()
        else
          addbtn:Hide()
        end
      end
      if openList[groupIndex].param[itemIndex].param[i].isOpen then
        dirObj:SetAngle(self.define.openAngle)
        local bNeedShowOkBtn = false
        local itemChildData = self:GetItemChildDataByIndex(itemData, i)
        for j = 1, #itemChildData do
          if ItemOrderConfig and ItemOrderConfig.fucType == ItemOrderConfig.fucTypeDefine.option and ItemOrderConfig.groupIndex == groupIndex and ItemOrderConfig.itemIndex == itemIndex and ItemOrderConfig.itemType == i and ItemOrderConfig.itemInnerChildIndex == j then
            bNeedShowOkBtn = true
          end
        end
        if #itemChildData == 0 then
          y = y + offsetY
        end
        local okBtnObj = self:GetChild("Btn" .. i .. "OkBtn", self.itemSlidingFrame)
        okBtnObj:Hide()
        if bNeedShowOkBtn then
          okBtnObj:Show()
        end
        local cell_sum = itemChildData and #itemChildData or 0
        local area_refresh = false
        if 0 < cell_sum then
          list:Show()
          if cell_sum <= 4 then
            btnListH = cell_sum * childHeight
            btnPlaneH = btnListH
            list:SetHeight(btnListH)
            area_refresh = true
          else
            btnListH = btnListHeight
            btnPlaneH = btnListH
            list:SetHeight(btnListH)
            btnListH = btnListH + 8
          end
          local listWidth = list:GetRealWidth2()
          if not noRefreshList then
            local sOffsetY = list:getCurOffsetY()
            list:initData(listWidth, btnListH, 5, 1, area_refresh)
            list:scrollTo(sOffsetY)
          end
        else
          list:Hide()
        end
      else
        dirObj:SetAngle(self.define.closeAngle)
        list:Hide()
        y = y + offsetY
      end
      y = y + btnListH
    end
    if itemData.title then
      self.itemTitle:SetText(itemData.title)
    end
    if y > self.define.itemBtnDefine.planeBaseHeight then
      self:GetChild("Plane", self.itemSlidingFrame):SetSize(self.define.itemBtnDefine.planeBaseWidth, y)
    else
      self:GetChild("Plane", self.itemSlidingFrame):SetSize(self.define.itemBtnDefine.planeBaseWidth, self.define.itemBtnDefine.planeBaseHeight)
    end
  end
end

function DeveloperEditTriggerView:UpdateItemChildByIndex(groupIndex, itemIndex, itemData, stateList, ItemOrderConfig, itemParams, itemInnerIndex, itemInnerChildIndex, bNeedShowOkBtn)
  self.tempData.m_groupIndex = groupIndex
  self.tempData.m_itemIndex = itemIndex
  self.tempData.m_itemData = itemData
  self.tempData.m_stateList = stateList
  self.tempData.m_ItemOrderConfig = ItemOrderConfig
  self.tempData.m_itemParams = itemParams
  local triggerid = itemData.triggerid
  local btnObj = self:GetChild("Btn" .. itemInnerIndex, self.itemSlidingFrame)
  local list = self:GetChild("List", btnObj)
  local cell = list:cellAtIndex(itemInnerChildIndex - 1)
  local nType = DeveloperEditTriggerItemListBtnList_GetTypeByUIName(list:GetName())
  self:UpdateItemChild(cell, nType, itemInnerChildIndex, groupIndex, itemIndex, itemData, stateList, ItemOrderConfig, itemParams, triggerid)
  local okBtnObj = self:GetChild("Btn" .. itemInnerIndex .. "OkBtn", self.itemSlidingFrame)
  okBtnObj:Hide()
  if bNeedShowOkBtn then
    okBtnObj:Show()
  end
end

function DeveloperEditTriggerView:UpdateItemChild(cell, nType, idx, groupIndex, itemIndex, itemData, stateList, ItemOrderConfig, itemParams, triggerid)
  print("UpdateItemChild:nType = ", nType, ", idx = ", idx)
  if cell then
    local i = nType
    local j = idx
    local childBtnObj = cell
    local childNameObj = self:GetChild("Name", childBtnObj)
    local childFucBtnObj = self:GetChild("FucBtn", childBtnObj)
    local childRedTagObj = self:GetChild("RedTag", childBtnObj)
    local childSighTagObj = self:GetChild("SighTag", childBtnObj)
    local childSwitchBtnObj = self:GetChild("SwitchBtn", childBtnObj)
    local upBtnObj = self:GetChild("UpBtn", childBtnObj)
    local downBtnObj = self:GetChild("DownBtn", childBtnObj)
    local childTipBtnObj = self:GetChild("TipBtn", childBtnObj)
    if i == self.define.itemType.event then
      childTipBtnObj:Show()
    else
      childTipBtnObj:Hide()
    end
    local itemChildData = self:GetItemChildDataByIndex(itemData, i)
    local dataIndex = {
      triggerid = triggerid,
      itemIndex = itemIndex,
      typeIndex = nType,
      childIndex = idx,
      modpacketid = self.define.modpacketid
    }
    childNameObj:SetText(self:GetItemOptionNameByID(itemChildData[idx], itemParams, dataIndex))
    upBtnObj:Hide()
    downBtnObj:Hide()
    local fucBtnObj = self:GetChild("FucBtn", childBtnObj)
    fucBtnObj:Show()
    if ItemOrderConfig and ItemOrderConfig.fucType == ItemOrderConfig.fucTypeDefine.option and ItemOrderConfig.groupIndex == groupIndex and ItemOrderConfig.itemIndex == itemIndex and ItemOrderConfig.itemType == i then
      fucBtnObj:Hide()
      if ItemOrderConfig.itemInnerChildIndex == j then
        upBtnObj:Show()
        downBtnObj:Show()
        bNeedShowOkBtn = true
      end
    end
    local stateData = stateList[groupIndex].param[itemIndex].param[i].param[j]
    self:ShowParamTags(stateData, childRedTagObj, childSighTagObj)
    local isUse = stateList[groupIndex].param[itemIndex].param[i].param[j].isUse
    if isUse then
      self:GetChild("Check", childSwitchBtnObj):Show()
    else
      self:GetChild("Check", childSwitchBtnObj):Hide()
    end
  end
end

function DeveloperEditTriggerItemListBtnList_GetTypeByUIName(listname)
  local nType = 1
  if listname == "DeveloperEditTriggerItemListBtn1List" then
    nType = 1
  elseif listname == "DeveloperEditTriggerItemListBtn2List" then
    nType = 2
  elseif listname == "DeveloperEditTriggerItemListBtn3List" then
    nType = 3
  end
  return nType
end

function DeveloperEditTriggerItemListBtnList_tableCellAtIndex(tableview, idx)
  local self = DeveloperEditTriggerView
  local cell, uiidx = tableview:dequeueCell(0)
  local listUI = tableview:GetName()
  if not cell then
    cell = UIFrameMgr:CreateFrameByTemplate("Button", listUI .. "Child" .. uiidx, "DeveloperEditTriggerItemChildBtnTemplate", listUI)
  else
    cell:Show()
  end
  local nType = DeveloperEditTriggerItemListBtnList_GetTypeByUIName(listUI)
  local data = self.tempData
  local triggerId = data.m_itemData.triggerid
  self:UpdateItemChild(cell, nType, idx + 1, data.m_groupIndex, data.m_itemIndex, data.m_itemData, data.m_stateList, data.m_ItemOrderConfig, data.m_itemParams, triggerId)
  return cell
end

function DeveloperEditTriggerItemListBtnList_numberOfCellsInTableView(tableview)
  local self = DeveloperEditTriggerView
  local listname = tableview:GetName()
  local nType = DeveloperEditTriggerItemListBtnList_GetTypeByUIName(listname)
  local itemChildData = self:GetItemChildDataByIndex(self.tempData.m_itemData, nType)
  if itemChildData then
    print(itemChildData)
    print("listname = ", listname)
    print("number = ", #itemChildData)
    return #itemChildData
  end
  return 0
end

function DeveloperEditTriggerItemListBtnList_tableCellSizeForIndex(tableview, idx)
  return 24, 8, 751, 50
end

function DeveloperEditTriggerItemListBtnList_tableCellWillRecycle(tableview, cell)
  if cell then
    cell:Hide()
  end
end

function DeveloperEditTriggerGroupChildBtnList_tableCellAtIndex(tableview, idx)
  local self = DeveloperEditTriggerView
  local cell, uiidx = tableview:dequeueCell(0)
  local listUI = tableview:GetName()
  if not cell then
    cell = UIFrameMgr:CreateFrameByTemplate("Button", listUI .. "Child" .. uiidx, "DeveloperEditTriggerGroupListChildBtnTemplate", listUI)
  else
    cell:Show()
  end
  local curGroupIndex = tableview:GetParentFrame():GetClientID()
  local curItemIndex = idx + 1
  local data = self.grouptempData
  self:UpdateGroupChild(cell, curGroupIndex, curItemIndex, data.m_groupDataList, data.m_groupIndex, data.m_itemIndex, data.m_itemData, data.m_stateList, data.m_ItemOrderConfig)
  return cell
end

function DeveloperEditTriggerGroupChildBtnList_numberOfCellsInTableView(tableview)
  local self = DeveloperEditTriggerView
  if not self.grouptempData.m_groupDataList then
    return 0
  end
  local groupIndex = tableview:GetParentFrame():GetClientID()
  local groupDataList = self.grouptempData.m_groupDataList[groupIndex]
  local number = groupDataList and #groupDataList or 0
  number = number + 1
  print("DeveloperEditTriggerGroupChildBtnList_numberOfCellsInTableView")
  print("number = ", #groupDataList)
  return number
end

function DeveloperEditTriggerGroupChildBtnList_tableCellSizeForIndex(tableview, idx)
  return 19, 3, 231, 53
end

function DeveloperEditTriggerGroupChildBtnList_tableCellWillRecycle(tableview, cell)
  if cell then
    cell:Hide()
  end
end

function DeveloperEditTriggerView:GetTitleBoxText()
  return self.itemTitleBox:GetText()
end

function DeveloperEditTriggerView:SetTitleBoxText(text)
  self.itemTitleBox:SetText(text)
  local len = string.len(text)
  if len > self.maxChar then
    len = self.maxChar
  end
  self.remarkReSetNum:SetText(string.format("%d/%d", len, self.maxChar))
end

function DeveloperEditTriggerView:SetTitleBoxDefaultText(titleText)
  if titleText == "" then
    self.itemTitleDefault:SetText(titleText)
  else
    self.itemTitleDefault:SetText(self.define.itemBtnDefine.titleDefault)
  end
  local len = string.len(self:GetTitleBoxText())
  if len > self.maxChar then
    len = self.maxChar
  end
  self.remarkReSetNum:SetText(string.format("%d/%d", len, self.maxChar))
end

function DeveloperEditTriggerView:SetIsRemark(isRemark)
  if isRemark then
    self.remarkBtnName:SetText(GetS(100996))
    self.remarkBtnPic:SetTexUV("icon_tool_noted")
    self.remarkBtnPress:SetTexUV("icon_tool_noted")
  else
    self.remarkBtnName:SetText(GetS(13057))
    self.remarkBtnPic:SetTexUV("icon_tool_remark")
    self.remarkBtnPress:SetTexUV("icon_tool_remark")
  end
end

function DeveloperEditTriggerView:IsParamCanUse(itemParams, param)
  local exits = false
  local allParams = TriggerEventAllParams
  for idx = 1, #allParams do
    if param == allParams[idx] then
      exits = true
      break
    end
  end
  if not exits then
    return true
  end
  if type(itemParams) == "table" then
    for idx = 1, #itemParams do
      if param == itemParams[idx] then
        return true
      end
    end
  end
  return false
end

function DeveloperEditTriggerView:GetItemOptionNameByID(data, itemParams, dataIndex)
  local name = ""
  local id = data.factor
  local config = ScriptSupportFunc:getTriggerItemDef(id)
  if not config then
    return name
  end
  local desc = config.Desc
  local stringTable = StringSplit(desc, "|")
  for i = 1, #stringTable do
    local aString = stringTable[i]
    local flag = string.sub(aString, 1, 1)
    if flag == "@" then
      aString = string.gsub(aString, "%s+", "")
      local paramIndex = string.sub(aString, 2, #aString)
      local dataParam = data.param[tonumber(paramIndex)]
      local configParam = config["Param" .. paramIndex]
      local configParamStringTable = StringSplit(configParam, ",")
      local configParamSetIndex = configParamStringTable[1]
      local triggerParamDef = DefMgr:getTriggerParamDef(tonumber(configParamSetIndex))
      if dataParam ~= nil then
        if type(dataParam) == "table" then
          local id = dataParam.factor
          if id then
            if id == DeveloperEnumTypeID then
              local configName = "TriggerEnum"
              local config = ScriptSupportFunc:GetCsvConfig(dataParam.param, configName)
              local desc = config and config.EnumName or "invalid"
              local textColor = self.define.textColor.blue
              local isCanUse = self:IsParamCanUse(itemParams, dataParam.param)
              if not isCanUse then
                textColor = self.define.textColor.orange
              end
              name = name .. "#c" .. textColor .. desc .. "#n"
            elseif id == DeveloperLibraryTypeID then
              local childType = dataParam.param.factor
              local childId = dataParam.param.param
              if childType == 12 then
                local desc = ScriptSupportFunc:GetModelName(childId)
                local textColor = self.define.textColor.red
                if desc and desc ~= "" then
                  textColor = self.define.textColor.blue
                else
                  desc = "invalid"
                end
                name = name .. "#c" .. textColor .. desc .. "#n"
              else
                local configName = self.define.libraryType[childType].configName
                local param
                local isEditModLIb = false
                local CurEditMod = ModEditorMgr:getCurrentEditMod()
                if CurEditMod then
                  isEditModLIb = not CurEditMod:isExportMod()
                end
                if self.define.modpacketid ~= "" then
                  if configName == "buffdef" or configName == "itemdef" or configName == "monster" then
                    local typename = configName == "buffdef" and "status" or configName == "itemdef" and "item" or "actor"
                    if childType == 1 then
                      typename = "block"
                    end
                    local PluginAllocate = SSMgrResource:GetPluginAllocate()
                    if PluginAllocate then
                      childId = configName == "buffdef" and ScriptSupportFunc:Buff2Csvid(childId) or childId
                      childId = PluginAllocate:TransfomOrigin2Current(self.define.modpacketid, typename, childId, true)
                    end
                  end
                  param = {IsGetModDef = true}
                elseif configName == "buffdef" and isEditModLIb then
                  param = {findinall = true}
                end
                print("configName = ", configName, ", childId = ", childId)
                local config = ScriptSupportFunc:GetCsvConfig(childId, configName, param)
                local desc = config and config.Name or "invalid"
                local textColor = config and self.define.textColor.blue or self.define.textColor.red
                if configName == "sounddef" and childId < 0 then
                  local item = GetInst("ResourceDataManager"):GetCustomAudioItemById(childId)
                  if item then
                    desc = item.name
                    textColor = self.define.textColor.blue
                  end
                end
                name = name .. "#c" .. textColor .. desc .. "#n"
              end
            elseif id == DeveloperVariableTypeID then
              local childId = dataParam.param
              local info = GetInst("UIManager"):GetCtrl("DeveloperEditTriggerVarLib"):GetScopeTypeVar(childId)
              local desc = info and info.name or "invalid"
              local textColor = self.define.textColor.blue
              name = name .. "#c" .. textColor .. desc .. "#n"
            elseif id == DeveloperObjTypeID then
              local childId = dataParam.param
              local data = TriggerObjLibMgr:getAreaDataByUUID(childId)
              if not data then
                data = TriggerObjLibMgr:getPositionByUUID(childId)
                if not data then
                  data = LivingToolMgr:getLivingTool(childId)
                  data = data or TriggerObjLibMgr:GetDisplayBoardByUUID(childId)
                end
              end
              local desc = data and data.name or tostring(childId)
              local textColor = self.define.textColor.blue
              name = name .. "#c" .. textColor .. desc .. "#n"
            elseif id == DeveloperTriggerTypeID then
              local childType = dataParam.param.factor
              local childIds = dataParam.param.param
              local desc = ""
              local triggerInfo
              if tonumber(childType) == 1 then
                if childIds.title then
                  desc = childIds.title
                else
                  triggerInfo = ScriptSupportCtrl:getInfoByTriggerid(childIds[1])
                  if triggerInfo then
                    desc = triggerInfo.title
                  end
                end
              elseif childIds.groupname then
                desc = childIds.groupname
              else
                triggerInfo = ScriptSupportCtrl:getGroupByTriggerid(childIds[1])
                if triggerInfo then
                  desc = triggerInfo.groupname
                end
              end
              local textColor = self.define.textColor.blue
              name = name .. "#c" .. textColor .. desc .. "#n"
            elseif id == DeveloperScriptTypeID then
              local param = dataParam.param
              local scriptData = {}
              scriptData.content = param and param[1]
              scriptData.title = param and param[2] or ""
              local desc = scriptData.title
              local textColor = self.define.textColor.blue
              name = name .. "#c" .. textColor .. desc .. "#n"
            elseif id == DeveloperDevGoodsFactorID then
              local param = dataParam.param
              local scriptData = {}
              scriptData.itemid = param and param[1]
              scriptData.name = param and param[2] or ""
              local desc = scriptData.name
              local textColor = self.define.textColor.blue
              name = name .. "#c" .. textColor .. desc .. "#n"
            else
              local configName = "TriggerFunction"
              local config = ScriptSupportFunc:GetCsvConfig(id, configName)
              local desc = config and config.Name or "invalid"
              local textColor = self.define.textColor.green
              name = name .. "#c" .. textColor .. desc .. "#n"
            end
          else
            local desc = triggerParamDef.DefaultValue
            if desc == "" then
              desc = triggerParamDef.Desc
            end
            local textColor = self.define.textColor.red
            name = name .. "#c" .. textColor .. desc .. "#n"
          end
        else
          local desc = dataParam
          local langkey = DeveloperGetLangKey(dataIndex, paramIndex)
          desc = GetEditorLangShowText(desc, langkey)
          local textColor = self.define.textColor.blue
          name = name .. "#c" .. textColor .. desc .. "#n"
        end
      else
        local desc = triggerParamDef.DefaultValue
        if desc == "" then
          desc = triggerParamDef.Desc
        end
        local textColor = self.define.textColor.red
        name = name .. "#c" .. textColor .. desc .. "#n"
      end
    else
      local desc = aString
      local textColor = self.define.textColor.black
      name = name .. "#c" .. textColor .. desc .. "#n"
    end
  end
  return name
end

function DeveloperEditTriggerView:ShowYellowTagTagForGroup(isShow, groupIndex)
  local count = self.define.groupBtnDefine.btnCount
  for i = 1, count do
    local btnObj = self:GetChild("Btn" .. i, self.groupSlidingFrame)
    local yellowTag = self:GetChild("YellowTag", btnObj)
    local fucBtn = self:GetChild("FucBtn", btnObj)
    if isShow then
      if i == groupIndex then
        yellowTag:Show()
      else
        yellowTag:Hide()
      end
      fucBtn:Hide()
    else
      yellowTag:Hide()
      fucBtn:Show()
    end
  end
end

function DeveloperEditTriggerView:ShowYellowTagTagForItem(isShow, groupIndex, itemIndex)
  if not self.grouptempData.m_groupDataList then
    return
  end
  local groupCount = self.define.groupBtnDefine.btnCount
  local itemCount = self.define.groupBtnDefine.childCount - 1
  local groupData = self.grouptempData.m_groupDataList[groupIndex]
  local cell_sum = #groupData + 1
  for i = 1, groupCount do
    for j = 1, cell_sum do
      local list = self:GetChild("Btn" .. i .. "List", self.groupSlidingFrame)
      local cell = list:cellAtIndex(j - 1)
      if cell then
        local btnObj = cell
        local yellowTag = self:GetChild("YellowTag", btnObj)
        local fucBtn = self:GetChild("FucBtn", btnObj)
        if isShow then
          if i == groupIndex and j == itemIndex then
            yellowTag:Show()
          else
            yellowTag:Hide()
          end
          fucBtn:Hide()
        else
          yellowTag:Hide()
          fucBtn:Show()
        end
      end
    end
  end
end

function DeveloperEditTriggerView:ShowExitHandleModeBtn(isShow)
  if isShow then
    self.addGroupBtn:Hide()
    self.exitHandleModeBtn:Show()
  else
    if self.define.m_boldmodle == true then
      self.addGroupBtn:Hide()
    else
      self.addGroupBtn:Show()
    end
    self.exitHandleModeBtn:Hide()
  end
end

function DeveloperEditTriggerView:ShowCoverBtn(isShow)
  if isShow then
    self.coverBtn:Show()
  else
    self.coverBtn:Hide()
  end
end

function DeveloperEditTriggerView:ShowParamTags(stateData, redTag, sighTag)
  local isComplete = stateData.isComplete
  local isPaUseful = stateData.isPaUseful
  if isComplete == false or isPaUseful == false then
    if isComplete == false then
      redTag:Show()
      sighTag:Hide()
    else
      redTag:Hide()
      sighTag:Show()
    end
  else
    redTag:Hide()
    sighTag:Hide()
  end
end

function DeveloperEditTriggerView:UpdateDebugBtnState(state)
  local debugCtrl = GetInst("MiniUIManager"):GetCtrl("DebugFrame")
  if debugCtrl then
    debugCtrl:DebugBtnClick(state)
  end
end

function DeveloperEditTriggerView:updateOldModleView(allgroupdata)
  if self.define.m_boldmodle == true then
    self.addGroupBtn:Hide()
  else
    self.addGroupBtn:Show()
  end
  if self.itemSlidingFrame and self.itemSlidingFrame:IsShown() then
    for i = 1, #self.define.itemBtnDefine.btnName do
      local addbtn = self:GetChild("Btn" .. i .. "AddBtn", self.itemSlidingFrame)
      if addbtn then
        if self.define.m_boldmodle == false then
          addbtn:Show()
        else
          addbtn:Hide()
        end
      end
    end
  end
end

function DeveloperEditTriggerView:ShowRemarkReSet()
  self.itemSlidingFrame:setDealMsg(false)
  for i = 1, 3 do
    local btnObj = self:GetChild("Btn" .. i, self.itemSlidingFrame)
    local list = self:GetChild("List", btnObj)
    list:setDealMsg(false)
  end
  self.remarkReSetPanel:Show()
end

function DeveloperEditTriggerView:CloseRemarkReSet()
  self.itemSlidingFrame:setDealMsg(true)
  for i = 1, 3 do
    local btnObj = self:GetChild("Btn" .. i, self.itemSlidingFrame)
    local list = self:GetChild("List", btnObj)
    list:setDealMsg(true)
  end
  self.remarkReSetPanel:Hide()
end

function DeveloperEditTriggerView:GetRemarkIsShown()
  if self.remarkReSetPanel then
    return self.remarkReSetPanel:IsShown()
  end
  return false
end
