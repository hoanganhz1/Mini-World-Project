local HomelandClosetView = Class("HomelandClosetView", ClassList.UIBaseView)

function HomelandClosetView:Create(param)
  return ClassList.HomelandClosetView.new(param)
end

function HomelandClosetView:Init()
  self.titleName = getglobal("HomelandClosetTitleName")
  self.leftPanel = getglobal("HomelandClosetLeftPanel")
  self.centerPanel = getglobal("HomelandClosetCenterPanel")
  self.actorPanel = getglobal("HomelandClosetCenterPanelActorPanel")
  self.rightPanel = getglobal("HomelandClosetRightPanel")
  self.bottomPanel = getglobal("HomelandClosetCenterPanelBottomPanel")
  self.tabBtn1 = getglobal("HomelandClosetLeftPanelBtn1")
  self.tabBtn2 = getglobal("HomelandClosetLeftPanelBtn2")
  self.colorBlocks = getglobal("HomelandClosetRightPanelPage1ColorBlock")
  self.colorPanel = getglobal("HomelandClosetRightPanelPage1ColorPanel")
  self.saveBtn = getglobal("HomelandClosetCenterPanelBottomPanelSaveBtn")
end

function HomelandClosetView:UpdateTab(curTabType)
  for i = 1, #self.define.tabs do
    local btn, name, normal, checked, icon
    btn = self:GetChild("Btn" .. i, self.leftPanel)
    name = self:GetChild("Name", btn)
    normal = self:GetChild("Normal", btn)
    checked = self:GetChild("Checked", btn)
    icon = self:GetChild("Icon", btn)
    icon:SetTextureHuiresXml("ui/mobile/texture2/shop.xml")
    icon:SetTexUV(self.define.tabs[i].icon)
    if i == curTabType then
      normal:Hide()
      checked:Show()
      name:SetTextColor(self.define.tabs[i].cColor[1], self.define.tabs[i].cColor[2], self.define.tabs[i].cColor[3])
    else
      normal:Show()
      checked:Hide()
      name:SetTextColor(self.define.tabs[i].nColor[1], self.define.tabs[i].nColor[2], self.define.tabs[i].nColor[3])
    end
  end
end

function HomelandClosetView:UpdatePartTab(curPartTabType)
  for i = 1, #self.define.custom.partTypes do
    local aPartType = self.define.custom.partTypes[i]
    local aPartBtn = self:GetChild("Btn" .. i, self.dressTypeSliding)
    local aPartName = self:GetChild("Name", aPartBtn)
    local aPartIcon = self:GetChild("Icon", aPartBtn)
    local aPartCheckedIcon = self:GetChild("CheckedIcon", aPartBtn)
    local aPartNormal = self:GetChild("Normal", aPartBtn)
    local aPartChecked = self:GetChild("Checked", aPartBtn)
    if i == curPartTabType then
      aPartName:Show()
      aPartIcon:Hide()
      aPartCheckedIcon:Show()
      aPartNormal:Hide()
      aPartChecked:Show()
    else
      aPartName:Hide()
      aPartIcon:Show()
      aPartCheckedIcon:Hide()
      aPartNormal:Show()
      aPartChecked:Hide()
    end
  end
end

function HomelandClosetView:InitLeftPanel()
  for i = 1, #self.define.tabs do
    TemplateTabBtn_Init("HomelandClosetLeftPanelBtn", self.define.tabs, "HomelandClosetTitle", "topleft", self.define.tabsOffset + 56)
  end
end

function HomelandClosetView:HidePage(tabType)
  self:GetChild("Page" .. tabType, self.rightPanel):Hide()
end

function HomelandClosetView:InitPage(tabType)
  if tabType == self.define.tabType.custom then
    self:InitCustomPage(tabType)
  elseif tabType == self.define.tabType.dress then
  end
end

function HomelandClosetView:InitCustomPage(tabType)
  self.dressTypeSliding = self:GetChild("Page" .. tabType .. "TypeSliding", self.rightPanel)
  local y = self.define.custom.offsetY
  for i = 1, #self.define.custom.partTypes do
    local aPartType = self.define.custom.partTypes[i]
    local aPartBtn = self:GetChild("Btn" .. i, self.dressTypeSliding)
    if aPartType.index == 2 and (editType == self.define.editType.ar or editType == self.define.editType.arFactory) then
      aPartBtn:Hide()
    else
      aPartBtn:Show()
      local aPartName = self:GetChild("Name", aPartBtn)
      local aPartIcon = self:GetChild("Icon", aPartBtn)
      local aPartCheckedIcon = self:GetChild("CheckedIcon", aPartBtn)
      aPartName:SetText(GetS(aPartType.nameID))
      aPartIcon:SetTexUV(aPartType.icon)
      aPartCheckedIcon:SetTexUV(aPartType.icon)
      aPartBtn:SetPoint("topright", "HomelandClosetRightPanelPage" .. tabType .. "TypeSlidingPlane", "topright", self.define.custom.offsetX, y)
      y = y + self.define.custom.tabHeight
    end
  end
end

function HomelandClosetView:ShowPage(tabType)
  self:GetChild("Page" .. tabType, self.rightPanel):Show()
end

function HomelandClosetView:UpdatePartListView()
  self.dressPartListView = self:GetChild("Page1PartListView", self.rightPanel)
  local partListViewDef = self.define.custom.partListView
  self.dressPartListView:initData(partListViewDef.width, partListViewDef.height, 0, partListViewDef.cellCountOfRow)
end

function HomelandClosetView:ShowColorBlockBtns(skinPart)
  self.colorBlocks:Show()
  if skinPart and skinPart.cfg and skinPart.cfg.RGBA then
    for i = 1, self.define.colorBlock.blockNum do
      local blockBtn = self:GetChild("Btn" .. i, self.colorBlocks)
      local partColor = loadstring("return " .. skinPart.cfg.RGBA)()
      if partColor and 0 < #partColor and partColor[i] then
        blockBtn:Show()
        if skinPart.skin and skinPart.skin.Data and skinPart.skin.Data.DyeInfo and 0 < #skinPart.skin.Data.DyeInfo and skinPart.skin.Data.DyeInfo[i] and #skinPart.skin.Data.DyeInfo[i] == 4 then
          local dyeInfo = skinPart.skin.Data.DyeInfo
          local useSingleColor = {}
          useSingleColor[1] = math.floor(dyeInfo[i][2] * 255)
          useSingleColor[2] = math.floor(dyeInfo[i][3] * 255)
          useSingleColor[3] = math.floor(dyeInfo[i][4] * 255)
          self:GetChild("Icon", blockBtn):SetColor(useSingleColor[1], useSingleColor[2], useSingleColor[3])
        else
          local useSingleColor = {}
          if #partColor[i] == 4 then
            useSingleColor[1] = partColor[i][2]
            useSingleColor[2] = partColor[i][3]
            useSingleColor[3] = partColor[i][4]
          else
            useSingleColor[1] = 255
            useSingleColor[2] = 255
            useSingleColor[3] = 255
          end
          self:GetChild("Icon", blockBtn):SetColor(useSingleColor[1], useSingleColor[2], useSingleColor[3])
        end
      else
        blockBtn:Hide()
      end
    end
  end
end

function HomelandClosetView:HideColorBlockBtns()
  self.colorBlocks:Hide()
end

function HomelandClosetView:ResetActorView()
  local actorView = self:GetChild("Role", self.actorPanel)
  local actorBody = actorView:getActorBody(0)
  if actorBody then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      actorView:detachActorBody(actorBody)
    else
      actorBody:detachUIModelView(actorView)
    end
  end
end

function HomelandClosetView:ShowActor(editType, seatInfo)
  local actorView = self:GetChild("Role", self.actorPanel)
  local cameraWidthFov = self.define.actorView.cameraWidthFov
  local cameraLookAt = self.define.actorView.cameraLookAt
  local actorPosition = self.define.actorView.actorPosition
  actorView:setCameraWidthFov(cameraWidthFov)
  actorView:setCameraLookAt(cameraLookAt[1], cameraLookAt[2], cameraLookAt[3], cameraLookAt[4], cameraLookAt[5], cameraLookAt[6])
  actorView:setActorPosition(actorPosition[1], actorPosition[2], actorPosition[3])
  local actor = self:GetActor()
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    actorView:attachActorBody(actor, 0, false)
  else
    actor:attachUIModelView(actorView, 0, false)
  end
  actor:addAnimModel(self.define.actorView.actorAnim)
  actor:setBodyType(self.define.actorView.actorBodyType[editType])
  actor:setScale(self.define.actorView.actorScale * 0.85)
  self:ApplyActorSkinInfo(actor, seatInfo)
  if seatInfo.texture then
    actor:setARTexPaht(seatInfo.texture.Path)
  else
    actor:setARTexPaht(self.define.actorView.actorDefaultTexPath)
  end
  actor:resetAcotorTexture()
end

function HomelandClosetView:GetActor()
  return UIActorBodyManager:getAvatarBody(self.define.actorView.actorId, false)
end

function HomelandClosetView:GetActorView()
  return self:GetChild("Role", self.actorPanel)
end

function HomelandClosetView:UpdatePartCell(index, skinPartDefs, tryOnSkinParts, others)
  local index = index + 1
  local cell, uiIndex = self.dressPartListView:dequeueCell(0)
  if not cell then
    local typeName = "Button"
    local itemName = self.dressPartListView:GetName() .. "Item" .. uiIndex
    local templateName = "HomelandClosetPartBtn"
    local tableViewName = self.dressPartListView:GetName()
    cell = UIFrameMgr:CreateFrameByTemplate(typeName, itemName, templateName, tableViewName)
  end
  cell:Show()
  self:UpdatePartCellUI(index, skinPartDefs, tryOnSkinParts, cell, others)
  return cell
end

function HomelandClosetView:UpdatePartCellUI(index, skinPartDefs, tryOnSkinParts, cell, others)
  local partDef = skinPartDefs[index]
  if partDef then
    self:UpdatePartCellIcon(cell, partDef)
    self:UpdatePartCellExperienceState(cell, partDef)
    self:UpdatePartCellTag(cell, partDef, others)
    self:UpdatePartCellCost(cell, partDef, others)
    self:UpdatePartCellCheckState(cell, partDef, tryOnSkinParts)
  end
end

function HomelandClosetView:UpdatePartCellIcon(cell, partDef)
  local icon = self:GetChild("Icon", cell)
  if GetInst("ShopService"):CheckSkinPartRes(partDef.ModelID, nil, icon) == 0 then
    icon:SetTexture(string.format(self.define.custom.part.iconPath, partDef.ModelID))
  else
    icon:SetTexture(self.define.custom.part.defaultIconPath)
  end
end

function HomelandClosetView:UpdatePartCellExperienceState(cell, partDef)
  if partDef.serverTag == GetInst("ShopDataManager").define.skinPartExperienceTag then
    local leftTime = partDef.ownedTime - AccountManager:getSvrTime()
    if partDef.ownedTime > 0 and 0 < leftTime then
      self:GetChild("ExperienceLimit", cell):Show()
    else
      self:GetChild("ExperienceLimit", cell):Hide()
    end
  else
    self:GetChild("ExperienceLimit", cell):Hide()
  end
end

function HomelandClosetView:UpdatePartCellTag(cell, partDef, others)
  local tag = self:GetChild("Tag", cell)
  if partDef.Tag == GetInst("ShopDataManager").define.skinPartLimitSaleTag then
    if GetInst("ShopDataManager"):GetSkinPartIsInLimitSale(partDef.ModelID) and not others then
      local leftTime = partDef.EndTime - AccountManager:getSvrTime()
      local day = math.floor(leftTime / self.define.dayTimeBase)
      self:GetChild("Bg", tag):SetTexUV("label_shop_time")
      self:GetChild("Name", tag):SetText(GetS(self.define.leftDayTips, day))
      tag:Show()
    else
      tag:Hide()
    end
  elseif partDef.Tag == GetInst("ShopDataManager").define.skinPartSpecialPriceTag and not others then
    self:GetChild("Bg", tag):SetTexUV("label_shop_sale")
    self:GetChild("Name", tag):SetText(GetS(self.define.specialPriceTips))
    tag:Show()
  elseif partDef.Tag == GetInst("ShopDataManager").define.skinPartHotSaleTag and not others then
    self:GetChild("Bg", tag):SetTexUV("label_shop_hot")
    self:GetChild("Name", tag):SetText(GetS(self.define.hotSaleTips))
    tag:Show()
  else
    tag:Hide()
  end
end

function HomelandClosetView:UpdatePartCellCost(cell, partDef, others)
  local cost = self:GetChild("Cost", cell)
  
  local function showCost()
    local icon = self:GetChild("Icon", cost)
    icon:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
    if partDef.CostType == self.define.costType.bean then
      icon:SetTexUV("icon_bean")
    else
      icon:SetTexUV("icon_coin")
    end
    local text = self:GetChild("Text", cost)
    text:SetText(partDef.Num)
  end
  
  if others then
    cost:Hide()
    return
  end
  if partDef.ownedTime ~= 0 then
    if GetInst("ShopDataManager"):GetSkinPartIsPassLimitTime(partDef.ModelID) == 0 then
      cost:Hide()
    else
      cost:Show()
      showCost()
    end
  else
    cost:Show()
    showCost()
  end
end

function HomelandClosetView:UpdatePartCellCheckState(cell, partDef, tryOnSkinParts)
  local check = self:GetChild("Check", cell)
  if tryOnSkinParts and tryOnSkinParts[partDef.Part] and tryOnSkinParts[partDef.Part].cfg and tryOnSkinParts[partDef.Part].cfg.ModelID and tryOnSkinParts[partDef.Part].cfg.ModelID == partDef.ModelID then
    check:Show()
  else
    check:Hide()
  end
end

function HomelandClosetView:ApplyActorSkinInfo(actor, seatInfo)
  local style = seatInfo.texture
  local color = {}
  local id = {}
  for k, v in pairs(seatInfo.skin) do
    local partId = v.cfg.ModelID
    if v.skin and v.skin.Data and v.skin.Data.DyeInfo then
      local colorInfo = {}
      colorInfo.color = v.skin.Data.DyeInfo
      colorInfo.partId = v.skin.ModelID
      colorInfo.partType = v.skin.Part
      table.insert(color, colorInfo)
    end
    table.insert(id, partId)
  end
  local styleParam
  if style then
    local param = {}
    param.styleInfo = style
    param.body = actor
    param.isAsyn = true
    param.asynInterval = 0.05
    styleParam = param
  end
  local colorParam
  if color then
    local param = {}
    param.colorInfo = color
    param.body = actor
    param.isAsyn = true
    param.asynInterval = 0.05
    colorParam = param
  end
  local seatID = seatInfo.seatid
  local uin = AccountManager:getUin()
  local seatType = GetInst("ShopDataManager"):GetSeatTypeById(seatID)
  local code, texPath
  local texInfo = GetInst("ShopService"):GetTextureInfo(uin, seatID)
  if seatType == 2 and seatInfo.texture and seatInfo.texture.Path then
    local checked = -1
    if texInfo then
      checked = GetInst("ShopService"):GetARTexCheckResult(texInfo, seatInfo.texture.Path)
    end
    if checked == -1 then
      code = 1
      texPath = seatInfo.texture.Path
    else
      code, texPath = GetInst("ShopService"):VerifyARTexture(uin, seatID)
    end
    GetInst("AvatarBodyManager"):SetARTexPaht({
      body = actor,
      code = code,
      uin = uin,
      path = texPath
    })
  end
  if seatType == 2 then
    code = -1
    if texInfo then
      code = GetInst("ShopService"):GetARTexCheckResult(texInfo, seatInfo.texture and seatInfo.texture.Path or "")
    end
    if GetInst("ShopService"):IsAllDefaultPart(seatInfo, texInfo, code) then
      GetInst("AvatarBodyManager"):DelSkinPart({body = actor, isAll = true})
    else
      GetInst("AvatarBodyManager"):DelSkinPart({body = actor, isAllEmpty = true})
    end
  else
    GetInst("AvatarBodyManager"):DelSkinPart({isAll = true, body = actor})
  end
  print(" id s", #id, seatType)
  if #id ~= 0 then
    if seatType == 2 then
      code = -1
      if texInfo then
        code = GetInst("ShopService"):GetARTexCheckResult(texInfo, seatInfo.texture and seatInfo.texture.Path or "")
      end
      if GetInst("ShopService"):IsAllDefaultPart(seatInfo, texInfo, code) then
        GetInst("AvatarBodyManager"):AddSkinPart({
          id = id,
          body = actor,
          actorView = self:GetActorView(),
          isAsyn = true,
          asynInterval = 0.5,
          style = styleParam,
          color = colorParam
        })
      else
        GetInst("AvatarBodyManager"):AddSkinPart({
          id = id,
          body = actor,
          actorView = self:GetActorView(),
          isAsyn = true,
          asynInterval = 0.5,
          style = styleParam,
          color = colorParam,
          isClearEmpty = true
        })
      end
    else
      GetInst("AvatarBodyManager"):AddSkinPart({
        id = id,
        body = actor,
        actorView = self:GetActorView(),
        isAsyn = true,
        asynInterval = 0.5,
        style = styleParam,
        color = colorParam
      })
    end
  else
    if seatType == 2 then
      code = -1
      if texInfo then
        code = GetInst("ShopService"):GetARTexCheckResult(texInfo, seatInfo.texture and seatInfo.texture.Path or "")
      end
      if GetInst("ShopService"):IsAllDefaultPart(seatInfo, texInfo, code) then
        GetInst("AvatarBodyManager"):DelSkinPart({body = actor, isAll = true})
      else
        GetInst("AvatarBodyManager"):DelSkinPart({body = actor, isAllEmpty = true})
      end
    end
    if styleParam then
      GetInst("AvatarBodyManager"):SetSkinStyle(styleParam)
    end
  end
end

function HomelandClosetView:GetPartListView()
  return self.dressPartListView
end

function HomelandClosetView:UpdateColorBlockBtnState(blockIndex)
  for i = 1, self.define.colorBlock.blockNum do
    local blockBtn = self:GetChild("Btn" .. i, self.colorBlocks)
    if blockIndex == i then
      self:GetChild("Check", blockBtn):Show()
    else
      self:GetChild("Check", blockBtn):Hide()
    end
  end
end

function HomelandClosetView:ShowColorPanel(blockIndex, blockHSB)
  self:GetChild("ModulationHueBar", self.colorPanel):SetValue(blockHSB[1] * 100)
  self:GetChild("ModulationSaturabilityBar", self.colorPanel):SetValue(blockHSB[2] * 100)
  self:GetChild("ModulationLuminanceBar", self.colorPanel):SetValue(blockHSB[3] * 100)
  local blockBtn = self:GetChild("Btn" .. blockIndex, self.colorBlocks)
  self.colorPanel:SetPoint("topleft", blockBtn:GetName(), "topleft", self.define.colorPanel.offsetX, self.define.colorPanel.offsetY)
  self.colorPanel:Show()
end

function HomelandClosetView:HideColorPanel()
  self.colorPanel:Hide()
end

function HomelandClosetView:SetActorPartColor(hsb, partId, partType, colorBlockIndex)
  local param = {}
  param.colorInfo = {}
  param.colorInfo[1] = {}
  param.colorInfo[1].color = {}
  param.colorInfo[1].color[colorBlockIndex] = {}
  param.colorInfo[1].color[colorBlockIndex][1] = colorBlockIndex
  param.colorInfo[1].color[colorBlockIndex][2] = hsb[1]
  param.colorInfo[1].color[colorBlockIndex][3] = hsb[2]
  param.colorInfo[1].color[colorBlockIndex][4] = hsb[3]
  param.colorInfo[1].partId = partId
  param.colorInfo[1].partType = partType
  param.body = self:GetActor()
  param.isAsyn = false
  GetInst("AvatarBodyManager"):SetSkinPartColor(param)
end

function HomelandClosetView:PlayAnim(animId)
  local actor = self:GetActor()
  actor:playAnimBySeqId(animId)
end

function HomelandClosetView:UpdateSkinListView()
  self.dressSkinListView = self:GetChild("Page2SkinListView", self.rightPanel)
  local partListViewDef = self.define.skin.ListView
  self.dressSkinListView:initData(partListViewDef.width, partListViewDef.height, 0, partListViewDef.cellCountOfRow)
end

function HomelandClosetView:UpdateSkinCell(index, skinDef, selectIndex, count)
  local index = index + 1
  local cell, uiIndex = self.dressSkinListView:dequeueCell(0)
  if not cell then
    local typeName = "Button"
    local itemName = self.dressSkinListView:GetName() .. "Item" .. uiIndex
    local templateName = "HomelandClosetListItemTemplate"
    local tableViewName = self.dressSkinListView:GetName()
    cell = UIFrameMgr:CreateFrameByTemplate(typeName, itemName, templateName, tableViewName)
  end
  cell:Show()
  local icon = self:GetChild("Icon", cell)
  icon:SetTexture("ui/roleicons/" .. skinDef.Head .. ".png")
  if selectIndex and selectIndex ~= index then
    self:GetChild("Check", cell):Hide()
  elseif selectIndex and selectIndex == index then
    self:GetChild("Check", cell):Show()
  end
  return cell
end

function HomelandClosetView:ShowSkinRole(skinDef)
  if not skinDef then
    return
  end
  local player = UIActorBodyManager:getSkinBody(skinDef.ID, false)
  local actorView = self:GetChild("Role", self.actorPanel)
  local actorBody = actorView:getActorBody(0)
  if actorBody then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      actorView:detachActorBody(actorBody)
    else
      actorBody:detachUIModelView(actorView)
    end
  end
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    actorView:attachActorBody(player, 0, false)
  else
    player:attachUIModelView(actorView, 0, false)
  end
end

function HomelandClosetView:UpdateSkinRoleSelected(selectID, count, btn)
  for i = 1, count do
    local obj = self:GetChild("Item" .. i, self.dressSkinListView)
    if obj then
      local clientID = obj:GetClientID()
      if clientID == selectID then
        self:GetChild("Check", obj):Show()
      else
        self:GetChild("Check", obj):Hide()
      end
    end
  end
  if btn then
    self:GetChild("Check", btn):Show()
  end
end
