local AREngineCustomSkinLibView = {
  PART_TYPES = {
    {
      index = 1,
      partType = 10,
      nameID = 9277,
      icon = "icon_custom_all.png"
    },
    {
      index = 2,
      partType = 11,
      nameID = 1051,
      icon = "icon_custom_record.png"
    },
    {
      index = 3,
      partType = 1,
      nameID = 9235,
      icon = "icon_custom_head.png"
    },
    {
      index = 4,
      partType = 2,
      nameID = 9236,
      icon = "icon_custom_Expression"
    },
    {
      index = 5,
      partType = 3,
      nameID = 9237,
      icon = "icon_custom_mask.png"
    },
    {
      index = 6,
      partType = 4,
      nameID = 9238,
      icon = "icon_custom_cloth.png"
    },
    {
      index = 7,
      partType = 5,
      nameID = 9278,
      icon = "icon_custom_hands.png"
    },
    {
      index = 8,
      partType = 6,
      nameID = 9239,
      icon = "icon_custom_pants.png"
    },
    {
      index = 9,
      partType = 7,
      nameID = 9240,
      icon = "icon_custom_shoes.png"
    },
    {
      index = 10,
      partType = 8,
      nameID = 9241,
      icon = "icon_custom_back.png"
    },
    {
      index = 11,
      partType = 9,
      nameID = 9279,
      icon = "icon_custom_foot.png"
    }
  },
  CUSTOM_SKIN_LIB_PART_LIST_VIEW_DEF = {
    width = 450,
    height = 543,
    cellCountOfRow = 3,
    startOffsetX = 5,
    offsetX = 147,
    offsetY = 10,
    cellWidth = 132,
    cellHeight = 160
  }
}
_G.AREngineCustomSkinLibView = AREngineCustomSkinLibView
ClassesCache:insertSuperClass(AREngineCustomSkinLibView, AbsAREngineModelTestingView)

function AREngineCustomSkinLibView:onARCustomSkinLibPartTypeBtnClick()
  local index = this:GetClientID()
  local partType = self:PartTypeIndexToType(index)
  local curPartType = self.mCallback:requestGetCurPartType()
  if partType ~= curPartType then
    self:ChangePartType(partType)
  end
end

function AREngineCustomSkinLibView:show()
  self:getRootFrame():Show()
  self.AREngineView:onHideOtherFragment(self)
  if self.firstTimeToShow then
    self:firstTimeToShow()
    self.firstTimeToShow = nil
  end
  self:layoutParatacticButtons(self.m_clsLayoutManager)
  self.m_clsLayoutManager:layoutAll()
  getglobal("ARTestFrameAvatarBtn"):Hide()
end

function AREngineCustomSkinLibView:hide()
  self:getRootFrame():Hide()
  getglobal("ARTestFrameAvatarBtn"):Show()
end

function AREngineCustomSkinLibView:firstTimeToShow()
  self.m_clsLayoutManager = LayoutManagerFactory:newRelativeOffsetGridLayoutManager():setOffsetX(0):setOffsetY(0):setMarginX(-4):setMarginY(4):setFromRightToLeft():setVertical():setPoint("topright"):setRelativeTo("ARTestFrameCloseBtn"):setRelativePoint("bottomright"):addRegularUIFromTo("ARTestFrameCustomSkinLibFramePartTypeBtn", 1, 5):addIrregularUI("ARTestFrameCustomSkinLibBtn"):addRegularUIFromTo("ARTestFrameCustomSkinLibFramePartTypeBtn", 6, 10):setMaxRow(16)
  for i = 1, 10 do
    getglobal("ARTestFrameCustomSkinLibFramePartTypeBtn" .. i):SetText(GetS(self.PART_TYPES[i].nameID))
  end
  threadpool:work(self.firstRequest, self)
end

function AREngineCustomSkinLibView:firstRequest()
  threadpool:wait(1)
  self.mCallback:requestOrganizeSkinPartDefs()
  self.mCallback:requestSetSkinPartTypeDefs()
  self.mCallback:requestInitTryOnSkinParts()
  self:UpdatePartListView(false)
end

function AREngineCustomSkinLibView:PartTypeIndexToType(index)
  local partTypesDef = self.PART_TYPES
  return partTypesDef[index].partType
end

function AREngineCustomSkinLibView:ChangePartType(partType)
  self.mCallback:requestSetCurPartType(partType)
  self:UpdatePartListView(false)
end

function AREngineCustomSkinLibView:onARCustomSkinLibPartBtnClick()
  local skinSaveCtrl = GetInst("UIManager"):GetCtrl("ShopCustomSkinSave", "uiCtrlOpenList")
  local wishListCtrl = GetInst("UIManager"):GetCtrl("ShopWishList", "uiCtrlOpenList")
  if not skinSaveCtrl and not wishListCtrl then
    local partListView = getglobal("ARTestFrameCustomSkinLibFramePartListView")
    local partIndex = this:GetClientID() + 1
    self.mCallback:requestSetCurPartIndex(partIndex)
    local curPartType = self.mCallback:requestGetCurPartType()
    local skinPartTypeDefs = self.mCallback:requestGetSkinPartTypeDefs(curPartType)
    local skinPartDef = skinPartTypeDefs[partIndex]
    if skinPartDef then
      local isTryOn = true
      local tryOnSkinParts = self.mCallback:requestGetTryOnSkinParts()
      for k, v in pairs(tryOnSkinParts) do
        if v.Part == skinPartDef.Part and v.ModelID == skinPartDef.ModelID then
          isTryOn = false
          break
        end
      end
      if isTryOn then
        self:TryOnSkinPart(skinPartDef)
      else
        self:TakeOffSkinPart(skinPartDef)
      end
    end
    partListView:updateCellAtIndex(partIndex - 1)
  end
end

function AREngineCustomSkinLibView:TryOnSkinPart(partDef, ingoreAnim)
  local shieldIndexs = self.mCallback:requestSetTryOnSkinPart(true, partDef.Part, partDef.ModelID)
  local partListView = getglobal("ARTestFrameCustomSkinLibFramePartListView")
  for i = 1, #shieldIndexs do
    local curPartIndex = shieldIndexs[i]
    local curPartCell = partListView:cellAtIndex(curPartIndex - 1)
    local curPartType = self.mCallback:requestGetCurPartType()
    local skinPartTypeDefs = self.mCallback:requestGetSkinPartTypeDefs(curPartType)
    local tryOnSkinParts = self.mCallback:requestGetTryOnSkinParts()
    if curPartCell then
      self:UpdatePartCellUI(curPartIndex, skinPartTypeDefs, tryOnSkinParts, curPartCell)
    end
  end
  local udActorBody = AbsAREngine:getActingAvatarActorBody(self.AREngineView.AVATAR_BODY_PATH, self.AREngineView.AVATAR_ID)
  local uiModelView = getglobal("ARTestFrameModelView")
  self:attachUIModelView("ARTestFrameModelView", udActorBody)
  local param = {
    id = partDef.ModelID,
    body = udActorBody,
    actorView = uiModelView,
    isUse = true
  }
  if param.isUse then
    GetInst("AvatarBodyManager"):AddSkinPart(param)
  else
    GetInst("AvatarBodyManager"):DelSkinPart(param)
  end
end

function AREngineCustomSkinLibView:TakeOffSkinPart(partDef)
  self.mCallback:requestSetTryOnSkinPart(false, partDef.Part, partDef.ModelID)
  local udActorBody = AbsAREngine:getActingAvatarActorBody(self.AREngineView.AVATAR_BODY_PATH, self.AREngineView.AVATAR_ID)
  local param = {
    type = partDef.Part,
    body = udActorBody,
    isUse = false
  }
  if param.isUse then
    GetInst("AvatarBodyManager"):AddSkinPart(param)
  else
    GetInst("AvatarBodyManager"):DelSkinPart(param)
  end
end

function ARTestFrameCustomSkinLibFramePartListView_tableCellAtIndex(tableView, index)
  return AREngineCustomSkinLibView:UpdatePartCell(index)
end

function ARTestFrameCustomSkinLibFramePartListView_numberOfCellsInTableView(tableView)
  local curPartType = AREngineCustomSkinLibView.mCallback:requestGetCurPartType()
  local skinPartTypeDefs = AREngineCustomSkinLibView.mCallback:requestGetSkinPartTypeDefs(curPartType)
  return #skinPartTypeDefs
end

function ARTestFrameCustomSkinLibFramePartListView_tableCellSizeForIndex(tableView, index)
  return AREngineCustomSkinLibView:GetPartCellSize(index)
end

function AREngineCustomSkinLibView:GetPartCellSize(index)
  local def = self.CUSTOM_SKIN_LIB_PART_LIST_VIEW_DEF
  local cellIndex = math.mod(index, def.cellCountOfRow)
  local partListView = getglobal("ARTestFrameCustomSkinLibFramePartListView")
  def.width = partListView:GetRealWidth2()
  def.offsetX = math.modf(def.width / def.cellCountOfRow)
  def.startOffsetX = math.modf((def.width + def.offsetX - def.cellWidth - def.offsetX * def.cellCountOfRow) / 2)
  return def.startOffsetX + def.offsetX * cellIndex, def.offsetY, def.cellWidth, def.cellHeight
end

function ARTestFrameCustomSkinLibFramePartListView_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function AREngineCustomSkinLibView:UpdatePartListView(isStatic)
  local isStatic = isStatic or false
  local partListView = getglobal("ARTestFrameCustomSkinLibFramePartListView")
  local listViewDef = self.CUSTOM_SKIN_LIB_PART_LIST_VIEW_DEF
  listViewDef.width = partListView:GetRealWidth2()
  listViewDef.height = partListView:GetRealHeight2()
  partListView:initData(listViewDef.width, listViewDef.height, 0, listViewDef.cellCountOfRow, isStatic)
end

function AREngineCustomSkinLibView:UpdatePartCell(index)
  local curPartType = self.mCallback:requestGetCurPartType()
  local skinPartDefs = self.mCallback:requestGetSkinPartTypeDefs(curPartType)
  local tryOnSkinParts = self.mCallback:requestGetTryOnSkinParts()
  index = index + 1
  local partListView = getglobal("ARTestFrameCustomSkinLibFramePartListView")
  local cell, uiIndex = partListView:dequeueCell(0)
  if not cell then
    local typeName = "Button"
    local itemName = partListView:GetName() .. "Item" .. uiIndex
    local templateName = "TemplateARCustomSkinLibPartItemBtn"
    local tableViewName = partListView:GetName()
    cell = UIFrameMgr:CreateFrameByTemplate(typeName, itemName, templateName, tableViewName)
  end
  cell:Show()
  self:UpdatePartPageIndex(skinPartDefs)
  self:UpdatePartCellUI(index, skinPartDefs, tryOnSkinParts, cell)
  return cell
end

function AREngineCustomSkinLibView:UpdatePartPageIndex()
  local partListView = getglobal("ARTestFrameCustomSkinLibFramePartListView")
  local curPageIndex = partListView:GetCurPageIndex()
  local maxPageIndex = partListView:GetTotalPageIndex()
end

function AREngineCustomSkinLibView:UpdatePartCellUI(index, skinPartDefs, tryOnSkinParts, cell)
  local partDef = skinPartDefs[index]
  if partDef then
    self:UpdatePartCellIcon(cell, partDef)
    self:UpdatePartCellCheckState(cell, partDef, tryOnSkinParts)
    local itemDef = ItemDefCsv:get(tonumber(partDef.AstringID))
    if itemDef then
      getglobal(cell:GetName() .. "Name"):SetText(itemDef.Name)
    end
  end
end

function AREngineCustomSkinLibView:UpdatePartCellCheckState(cell, partDef, tryOnSkinParts)
  local check = getglobal(cell:GetName() .. "Check")
  if tryOnSkinParts[partDef.Part] and tryOnSkinParts[partDef.Part].ModelID and tryOnSkinParts[partDef.Part].ModelID == partDef.ModelID then
    check:Show()
  else
    check:Hide()
  end
end

function AREngineCustomSkinLibView:UpdatePartCellIcon(cell, partDef)
  local icon = getglobal(cell:GetName() .. "Icon")
  if GetInst("ShopService"):CheckSkinPartRes(partDef.ModelID, nil, icon) == 0 then
    local iconPath = "ui/roleicons/avatar_icon1000_%s.png"
    icon:SetTexture(string.format(iconPath, partDef.ModelID))
  else
    local defaultIconPath = "ui/roleicons/sdjm_bd07_no.png"
    icon:SetTexture(defaultIconPath)
  end
end
