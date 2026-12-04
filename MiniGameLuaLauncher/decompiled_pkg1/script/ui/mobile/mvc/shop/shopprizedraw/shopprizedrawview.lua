local ShopPrizeDrawView = Class("ShopPrizeDrawView", ClassList.UIBaseView)

function ShopPrizeDrawView:Create(param)
  return ClassList.ShopPrizeDrawView.new(param)
end

function ShopPrizeDrawView:UpdateTabBtSelected(selected, oldSelected, config, groupConfig)
  print("UpdateTabBtSelected", config)
  if not config.itemList[selected] then
    return
  end
  if selected ~= oldSelected and oldSelected then
    self:GetChild("LeftPannelBt" .. oldSelected .. "Selected"):Hide()
  end
  self:GetChild("LeftPannelBt" .. selected .. "Selected"):Show()
  if config.itemList[selected].itemType == self.define.prizeType.SKIN or config.itemList[selected].skinid then
    getglobal("ShopPrizeDrawSkinAreaDetailBtn"):Hide()
    self:SetSkinDisplay(config.itemList[selected].itemId)
    standReportEvent(22, "SHOP_GASHAPON", "Prize", "click", {
      slot = selected,
      standby1 = config.itemList[selected].itemId
    })
  elseif config.itemList[selected].groupId and groupConfig[config.itemList[selected].groupId] then
    getglobal("ShopPrizeDrawSkinAreaDetailBtn"):Show()
    self:SetAvatarDisplay(groupConfig[config.itemList[selected].groupId])
    local group = groupConfig[config.itemList[selected].groupId]
    local itemList = group[1].itemId
    for i = 2, #group do
      itemList = itemList .. "," .. group[i].itemId
    end
    standReportEvent(22, "SHOP_GASHAPON", "Prize", "click", {slot = selected, standby1 = itemList})
  end
end

function ShopPrizeDrawView:UpdatePrizeWinnerListItem(index, cellId, data)
  if data == nil then
    return
  end
  if self._listShow == false then
    return
  end
  getglobal("ShopPrizeDrawPrizeWinnerAreaPlaneList" .. index .. "Show" .. cellId .. "Prize"):SetText(GetS(30080, data.name, DefMgr:getItemDef(data.itemId).Name))
end

function ShopPrizeDrawView:UpdateSkinDisplayRotate(arg1, arg2, arg3, arg4, rotateAngle)
  local actorView = self:GetActorView()
  local actorViewDef = self.define.selectActorView
  local posX = actorView:getActorPosX()
  local posY = actorView:getActorPosY()
  if arg1 > posX - actorViewDef.actorComparePos1 and arg1 < posX + actorViewDef.actorComparePos1 and arg2 > posY - actorViewDef.actorComparePos2 and arg2 < posY + actorViewDef.actorComparePos3 then
    local angle = arg1 - arg3
    if angle > actorViewDef.actorCompareAngle then
      angle = angle - actorViewDef.actorCompareAngle
    end
    if angle < -actorViewDef.actorCompareAngle then
      angle = angle + actorViewDef.actorCompareAngle
    end
    angle = angle + rotateAngle
    actorView:setRotateAngle(angle)
  end
end

function ShopPrizeDrawView:UpdateUnlockBtState(userClipCount, id, ItemId, convertMap)
  if convertMap == nil or convertMap.show == nil or convertMap.show == false then
    self._unlockBt:Hide()
    return
  else
    self._unlockBt:Show()
  end
  local skinId = self:GetSkinIDByItemID(ItemId)
  local skinTime = AccountManager:getAccountData():getSkinTime(skinId)
  local cost = convertMap.cost
  if 0 <= skinTime then
    self._unlockBtBottom:Show()
    self._unlockMask:Hide()
    self._skinCost:SetText(userClipCount .. "/" .. cost)
    if userClipCount < cost then
      self._unlockBt:Disable()
      self._skinCost:SetTextColor(55, 54, 50)
    else
      self._unlockBt:Enable()
      self._skinCost:SetTextColor(51, 55, 55)
    end
  else
    self._unlockBt:Disable()
    self._unlockBtBottom:Hide()
    self._unlockMask:Show()
  end
end

function ShopPrizeDrawView:UpdateAvatarBtState(UserClipCount, cost, group, isFresh)
  print("UpdateAvatarBtState", group)
  if not group then
    return
  end
  local avatarList = _G.ItemUseSkinDef
  local skinTime = false
  for i = 1, #group do
    if group[i] and group[i].itemId and avatarList[group[i].itemId] then
      local partID = avatarList[group[i].itemId].ModelID
      local partDes = GetInst("ShopDataManager"):GetSkinPartDefById(partID)
      if partDes.ownedTime == -1 then
        skinTime = true
      else
        skinTime = false
        break
      end
    end
  end
  if isFresh then
    skinTime = true
  end
  if not skinTime then
    self._unlockBtBottom:Show()
    self._unlockMask:Hide()
    self._skinCost:SetText(UserClipCount .. "/" .. cost)
    if UserClipCount < cost or cost == 0 then
      self._unlockBt:Disable()
      self._skinCost:SetTextColor(55, 54, 50)
    else
      self._unlockBt:Enable()
      self._skinCost:SetTextColor(51, 55, 55)
    end
  else
    self._unlockBt:Disable()
    self._unlockBtBottom:Hide()
    self._unlockMask:Show()
  end
end

function ShopPrizeDrawView:SetUserSkinClipCount(count)
  self._clipCount:SetText(count)
end

function ShopPrizeDrawView:SetPrizeWinnerListPos(index, pos)
  local list = getglobal("ShopPrizeDrawPrizeWinnerAreaPlaneList" .. index)
  if list:IsShown() then
    list:SetPoint("topleft", "ShopPrizeDrawPrizeWinnerArea", "bottomleft", 0, pos)
  end
end

function ShopPrizeDrawView:SetActorView(actorView)
  self:DetachView(actorView)
  local actorViewDef = self.define.selectActorView
  local cameraWidthFov, cameraLookAt, actorPosition
  cameraWidthFov = actorViewDef.cameraWidthFov
  cameraLookAt = actorViewDef.cameraLookAt
  actorPosition = actorViewDef.actorPosition
  actorView:setCameraWidthFov(cameraWidthFov)
  actorView:setCameraLookAt(cameraLookAt[1], cameraLookAt[2], cameraLookAt[3], cameraLookAt[4], cameraLookAt[5], cameraLookAt[6])
  actorView:setActorPosition(actorPosition[1], actorPosition[2], actorPosition[3])
end

function ShopPrizeDrawView:SetSkinDisplay(id)
  local skinDef = DefMgr:getRoleSkinDef(self:GetSkinIDByItemID(id))
  if skinDef then
    local actorView = self._actorView
    self:SetActorView(actorView)
    local actor
    if skinDef.ID == 74 or skinDef.ID == 75 or skinDef.ID == 76 then
      local skinDef = DefMgr:getRoleSkinDef(skinDef.ID)
      if skinDef and skinDef.ChangeContact and skinDef.ChangeContact[0] then
        actor = UIActorBodyManager:getHorseBody(skinDef.ChangeContact[0], false)
      end
    else
      actor = UIActorBodyManager:getSkinBody(skinDef.ID, false)
    end
    if actor then
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        actorView:attachActorBody(actor, 0, false)
      else
        actor:attachUIModelView(actorView, 0, false)
      end
      actor:setScale(1.6)
    end
  end
end

function ShopPrizeDrawView:SetAvatarDisplay(group)
  if not group then
    return
  end
  local actorView = self._actorView
  self:SetActorView(actorView)
  local avatarList = _G.ItemUseSkinDef
  local avatarBody = UIActorBodyManager:getAvatarBody(self.define.avatarModelID, false)
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    self._actorView:attachActorBody(avatarBody, 0, false)
  else
    avatarBody:attachUIModelView(self._actorView, 0, false)
  end
  avatarBody:setScale(1.6)
  local shopCtrl = GetInst("UIManager"):GetCtrl("Shop")
  shopCtrl:UseSkin(2, {
    isAll = true,
    body = avatarBody,
    isUse = false
  })
  for i = 1, #group do
    if group[i] and group[i].itemId and avatarList[group[i].itemId] then
      local skinDef = avatarList[group[i].itemId]
      local avatarID = skinDef.ModelID
      shopCtrl:UseSkin(2, {
        id = avatarID,
        body = avatarBody,
        actorView = self._actorView,
        isAsyn = true,
        asynInterval = 0.15,
        isUse = true
      })
    end
  end
end

function ShopPrizeDrawView:SetCapsulePrizeListItem(item, config, data)
  local itemStr = "CapsulePrizeListItem" .. item
  SetItemIcon(self:GetChild(itemStr .. "Icon"), config.id)
  local labelBg = self:GetChild(itemStr .. "LabelBg")
  local index = config.id .. "&" .. config.num
  local labelText = self:GetChild(itemStr .. "LabelText")
  local item = self:GetChild(itemStr)
  if data[index] == nil then
    labelBg:Hide()
    labelText:Hide()
    self:GetChild(itemStr .. "Titile"):SetText(GetS(30093))
  else
    labelBg:Show()
    self:GetChild(itemStr .. "LabelText"):Show()
    labelBg:SetTextureHuiresXml("ui/mobile/texture0/room.xml")
    labelBg:SetTexUV(self.define.listConfig.pic[data[index].tagColorId])
    local text = self.define.listConfig.textIds[data[index].tagTitleId]
    labelText:SetText(text)
    local textWidth = labelText:GetTextExtentWidth(text)
    if textWidth > self.define.prizeLabeMinlWidth then
      labelText:SetWidth(textWidth + 5)
      labelBg:SetWidth(textWidth + 5)
    end
    local text = DefMgr:getItemDef(config.id).Name
    if config.num > 1 then
      text = text .. " *" .. config.num
    end
    self:GetChild(itemStr .. "Titile"):SetText(text)
    item:SetClientUserData(0, config.id)
  end
  item:Show()
  self:GetChild(itemStr .. "Titile"):Hide()
end

function ShopPrizeDrawView:GetActorView()
  return self._actorView
end

function ShopPrizeDrawView:GetSkinIDByItemID(itemId)
  itemId = tonumber(itemId)
  local element = _G.ItemUseSkinDef[itemId]
  if not element then
    return nil
  end
  if type(element.SkinID) == "string" and #element.SkinID <= 0 then
    return nil
  end
  return element.SkinID
end

function ShopPrizeDrawView:PlayCapsuleToysAnimation(callback)
  if self._casulePlay == true then
    return
  end
  self._capsule:addBackgroundEffect("particles/niudanji.ent", 0, 105, -152)
  self._casulePlay = true
  self:GetChild("RightAreaBg"):Hide()
  local node = self
  threadpool:work(function()
    threadpool:wait(4)
    node:GetChild("RightAreaBg"):Show()
    node._casulePlay = false
    node._capsule:deleteBackgroundEffect("particles/niudanji.ent")
    node:GetChild("CapsulePrize"):Show()
    callback()
  end)
end

function ShopPrizeDrawView:DetachView(actorView)
  local actor = actorView:getActorBody()
  if actor then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      actorView:detachActorBody(actor)
    else
      actor:detachUIModelView(actorView)
    end
  end
end

function ShopPrizeDrawView:NameListIsShown()
  return self._listShow
end

function ShopPrizeDrawView:CapsulePrizeIsShown()
  return self._capsulePrize:IsShown()
end

function ShopPrizeDrawView:CapsulePrizeClose()
  self._capsulePrize:Hide()
  self:CapsulePrizeListItemHide()
end

function ShopPrizeDrawView:CapsulePrizeListItemHide()
  for i = 1, self.define.capsuleListNum do
    self:GetChild("CapsulePrizeListItem" .. i):Hide()
  end
end

function ShopPrizeDrawView:ClearListText(index)
  for i = 1, self.define.listItemMax do
    local text = self:GetChild("PrizeWinnerAreaPlaneList" .. index .. "Show" .. i .. "Prize")
    text:SetText("")
  end
end

function ShopPrizeDrawView:HelpBtHide()
  getglobal("ShopPrizeDrawProbabilityFrame"):Hide()
end

function ShopPrizeDrawView:MaskHide()
  getglobal("ShopPrizeDrawMask"):Hide()
end

function ShopPrizeDrawView:MaskShow()
  getglobal("ShopPrizeDrawMask"):Show()
  getglobal("ShopPrizeDrawMaskBkg"):SetBlendAlpha(0)
end

function ShopPrizeDrawView:InitTabBtIcon(config)
  local k
  local itemList = config.itemList
  if itemList and 0 < #itemList then
    for k = 1, self.define.leftTabBtNum do
      local icon = self:GetChild("LeftPannelBt" .. k .. "Icon")
      SetItemIcon(icon, itemList[k].itemId)
    end
  else
    print("overseas ShopPrizeDrawView InitTabBtIcon() itemList error!")
  end
end

function ShopPrizeDrawView:InitCapsuleToysBt(config)
  function setBtCostState(id, num)
    getglobal("ShopPrizeDrawRightAreaButtonArea" .. id .. "BtBottomGoldNeed"):SetText(num)
    
    getglobal("ShopPrizeDrawCapsulePrizeButtonArea" .. id .. "BtBottomGoldNeed"):SetText(num)
  end
  
  getglobal("ShopPrizeDrawRightAreaButtonArea1BtName"):SetText(GetS(30071))
  getglobal("ShopPrizeDrawCapsulePrizeButtonArea1BtName"):SetText(GetS(30077))
  getglobal("ShopPrizeDrawRightAreaButtonArea2BtName"):SetText(GetS(30072))
  getglobal("ShopPrizeDrawCapsulePrizeButtonArea2BtName"):SetText(GetS(30078))
  for _, v in ipairs(config.cost) do
    setBtCostState(v.id, v.num)
  end
end

function ShopPrizeDrawView:SetGamblingCount(count)
end

function ShopPrizeDrawView:InitWinnerList(config)
  if config.isPublic == 1 then
    getglobal("ShopPrizeDrawPrizeWinnerAreaPlaneList1"):Show()
    getglobal("ShopPrizeDrawPrizeWinnerAreaPlaneList2"):Show()
    self._listShow = true
  end
end

function ShopPrizeDrawView:Inittext()
  if get_game_lang() == 17 then
    getglobal("ShopPrizeDrawRightTitleUserSkinClipPreText"):SetFontType("BlackFont20")
  end
  getglobal("ShopPrizeDrawRightTitleUserSkinClipPreText"):SetText(GetS(30081))
  getglobal("ShopPrizeDrawPrizeWinnerAreaBg"):SetBlendAlpha(0.4)
  self._skinCost:SetTextColor(51, 55, 55)
  getglobal("ShopPrizeDrawSkinAreaUnlockBtMaskText"):SetTextColor(55, 54, 50)
  getglobal("ShopPrizeDrawProbabilityFrameHeadValue"):SetPoint("left", "ShopPrizeDrawProbabilityFrameHead", "left", 180, 0)
  getglobal("ShopPrizeDrawProbabilityFrameHeadName"):SetText(GetS(100606), 224, 220, 202)
end

function ShopPrizeDrawView:Init(param)
  self._capsule = self:GetChild("RightAreaCapsuleToys")
  self._actorView = self:GetChild("SkinAreaSkinDisplay")
  self._skinCost = getglobal("ShopPrizeDrawSkinAreaUnlockBtBottomSkinFragmentCount")
  self._clipCount = getglobal("ShopPrizeDrawRightTitleUserSkinClipCount")
  self._unlockBt = getglobal("ShopPrizeDrawSkinAreaUnlockBt")
  self._unlockBtBottom = getglobal("ShopPrizeDrawSkinAreaUnlockBtBottom")
  self._unlockBtText = getglobal("ShopPrizeDrawSkinAreaUnlockBtName")
  self._unlockMask = getglobal("ShopPrizeDrawSkinAreaUnlockBtMask")
  self._capsulePrize = self:GetChild("CapsulePrize")
  self._listShow = false
  self.actors = {}
  self.group = {}
  self.groupConvert = {}
  self.prizeDraw = {}
  self.widget = {}
  self.widget.probabilityItemList = {}
  self.probability = getglobal("ShopPrizeDrawProbabilityFrame")
  self.ShopPrizeDrawProbabilityFrameBox = "ShopPrizeDrawProbabilityFrameBox"
  self.planeUI = getglobal("ShopPrizeDrawProbabilityFrameBoxPlane")
  local env = GetIWorldConfig():getGameData("game_env")
  local textId
  if 10 <= env then
    textId = 30096
  else
    textId = 30085
  end
  local rule = getglobal("ShopPrizeDrawProbabilityFrameBoxRule")
  rule:SetText(GetS(textId), 224, 220, 202)
  local lang = get_game_lang()
  local height = rule:GetTotalHeight()
  rule:SetHeight(height)
  self.ShopAwardPreview = getglobal("ShopAwardPreview")
  self.ShopAwardPreviewListView = getglobal("ShopAwardPreviewListView")
  getglobal("ShopAwardPreviewTitleFrameName"):SetText(GetS(30074))
  self._unlockBtText:Hide()
end

function ShopPrizeDrawView:Show(fragmentConfig, prizeDrawConfig, LeftTabConfig)
  self:InitTabBtIcon(LeftTabConfig)
  self:InitCapsuleToysBt(prizeDrawConfig)
  self:InitWinnerList(prizeDrawConfig)
  self:Inittext()
  self:SetprizeDrawConfig(prizeDrawConfig)
  self.root:Show()
end

function ShopPrizeDrawView:SetprizeDrawConfig(prizeDrawConfig)
  self.prizeDraw = prizeDrawConfig
  self:InitPrizeDraw()
end

function ShopPrizeDrawView:CellBtnClicked(prizeDrawConfig)
  if self.probability:IsShown() then
    self.probability:Hide()
    return
  end
  self.probability:Show()
  self:ProbabilityCreat()
  self:ProbabilityUpdatePartCell()
  local num = #self.widget.probabilityItemList
  if 1 <= num then
    getglobal("ShopPrizeDrawProbabilityFrameBoxRule"):SetPoint("topleft", self.widget.probabilityItemList[num].item:GetName(), "bottomleft", 11, 21)
  end
end

function ShopPrizeDrawView:ProbabilityCreat()
  self.widget.probabilityItemList = {}
  local probability = {}
  probability = self.prizeDraw.probability
  local cell = {}
  local itemName, item
  for i = 1, #probability.itemList do
    cell = {}
    itemName = "ShopPrizeDrawProbabilityFrameBox" .. "Item" .. i
    item = UIFrameMgr:CreateFrameByTemplate("Frame", itemName, "ShopFragMent_ProbabilityItemTemp", self.ShopPrizeDrawProbabilityFrameBox)
    if item then
      cell.item = item
      cell.name = self:GetChild("Name", item)
      cell.value = self:GetChild("Value", item)
      cell.checked = self:GetChild("Checked", item)
      table.insert(self.widget.probabilityItemList, cell)
    end
  end
end

function ShopPrizeDrawView:ProbabilityUpdatePartCell()
  local y = 0
  for i = 1, #self.widget.probabilityItemList do
    local node = self.widget.probabilityItemList[i]
    node.item:Show()
    node.checked:Hide()
    resetLangText(self.prizeDraw.probability.itemList[i], "title")
    node.name:SetText(tostring(self.prizeDraw.probability.itemList[i].title or self.prizeDraw.probability.itemList[i].title_0), 224, 220, 202)
    local textH = node.name:GetTotalHeight()
    node.name:SetHeight(textH)
    node.value:SetText(self.prizeDraw.probability.itemList[i].value .. "%")
    node.item:SetHeight(textH + 10)
    node.item:SetPoint("top", "ShopPrizeDrawProbabilityFrameBoxPlane", "top", 0, y)
    y = y + textH + 10
    if i % 2 == 1 then
      node.checked:Show()
    end
  end
  y = y + getglobal("ShopPrizeDrawProbabilityFrameBoxRule"):GetTotalHeight() + 22
  self.planeUI:SetHeight(y)
end

function ShopPrizeDrawView:ShopAwardPreviewClose()
  self.ShopAwardPreview:Hide()
end

function ShopPrizeDrawView:ShopAwardPreviewOpen(prizeDrawConfig)
  self.ShopAwardPreview:Show()
  self.ShopAwardPreviewListView:initData(779, 325, 3, 5)
end

function ShopPrizeDrawView:InitPrizeDraw()
  self.itemCache = {}
  for i = 1, #self.prizeDraw.itemList do
    self.itemCache[i] = DefMgr:getItemDef(self.prizeDraw.itemList[i].itemId)
  end
end

function ShopPrizeDrawView:GetCellHight(index)
  local cellname = getglobal("ShopAwardPreviewMeasure")
  local itemDef = self.itemCache[index + 1]
  local name = itemDef.Name
  if 1 < self.prizeDraw.itemList[index + 1].num then
    name = name .. "*" .. self.prizeDraw.itemList[index + 1].num
  end
  local textH = cellname:GetTextExtentWidth(name)
  local h = math.ceil(textH / 92) * 20
  return 92 + h + 8, h
end

function ShopPrizeDrawView:ResetCellData(cellItem, index)
  local itemId = self.prizeDraw.itemList[index + 1].itemId
  if 0 < itemId then
    cellItem:SetClientUserData(0, itemId)
  end
  local cellname = cellItem:GetName()
  local cellicon = self:GetChild("Icon", cellItem)
  local cellname = self:GetChild("Name", cellItem)
  local celltagbg = self:GetChild("TagBkg", cellItem)
  local celltagname = self:GetChild("TagName", cellItem)
  local itemDef = self.itemCache[index + 1]
  SetItemIcon(cellicon, itemId)
  local height, textHeight = self:GetCellHight(index)
  cellItem:SetHeight(height)
  cellname:SetHeight(60)
  local name = itemDef.Name
  if 1 < self.prizeDraw.itemList[index + 1].num then
    name = name .. "*" .. self.prizeDraw.itemList[index + 1].num
  end
  cellname:SetText(name)
  cellname:Hide()
  if self.prizeDraw.itemList[index + 1] ~= nil then
    local text = self.define.listConfig.textIds[self.prizeDraw.itemList[index + 1].tagTitleId]
    local textWidth = celltagname:GetTextExtentWidth(text)
    if textWidth > self.define.labelMinWidth then
      text = self:TailorString(text, celltagname, 40)
      text = text .. "..."
    end
    celltagname:SetText(text)
    celltagname:Show()
    celltagbg:SetTexUV(self.define.listConfig.pic[self.prizeDraw.itemList[index + 1].tagColorId])
    celltagbg:Show()
  end
end

function ShopPrizeDrawView:tableCellAtIndex(tableView, index)
  local cell, uiidx = tableView:dequeueCell(0)
  if not cell then
    local cell_name = "ShopAwardPreviewListView" .. "Item" .. uiidx
    cell = UIFrameMgr:CreateFrameByTemplate("Button", cell_name, "AwardPreviewCellTemplate", tableView:GetName())
  else
    cell:Show()
  end
  self:ResetCellData(cell, index)
  return cell
end

function ShopPrizeDrawView:numberOfCellsInTableView(tableView)
  return #self.prizeDraw.itemList
end

function ShopPrizeDrawView:tableCellSizeForIndex(tableView, index)
  local colidx = math.mod(index, 5)
  local height = self:GetCellHight(index)
  local height_2 = height - 30
  if height_2 <= 10 then
    height_2 = 10
  end
  return 119 + colidx * 113, 21, 92, height_2
end

function ShopPrizeDrawView:UpdateCountDown(endTime)
  if self.root:IsShown() then
    local HOUR24 = 86400
    local HOUR8 = 28800
    if endTime and 0 <= endTime then
      local curTime = AccountManager:getSvrTime()
      local remainingTime = endTime - curTime
      local day = 0
      if remainingTime <= 0 then
        self:StopPrize()
        return
      end
      if getglobal("ShopPrizeDrawRightAreaButtonsMask"):IsShown() then
        getglobal("ShopPrizeDrawRightAreaButtonsMask"):Hide()
      end
      if HOUR24 < remainingTime then
        day = math.floor(remainingTime / HOUR24)
      end
      remainingTime = remainingTime - day * HOUR24
      remainingTime = remainingTime - HOUR8
      if remainingTime < 0 then
        remainingTime = remainingTime + HOUR24
      end
      local formatTime = os.date("%H:%M:%S", remainingTime)
      local showTxt = GetS(9009, day) .. " " .. formatTime
      getglobal("ShopPrizeDrawTimeTitleTime"):SetText(showTxt)
    end
  end
end

function ShopPrizeDrawView:StopPrize()
  getglobal("ShopPrizeDrawTimeTitleTime"):SetText(GetS(4037))
  getglobal("ShopPrizeDrawRightAreaButtonsMask"):Show()
end

function ShopPrizeDrawView:ActivityHasClosed()
  return getglobal("ShopPrizeDrawRightAreaButtonsMask"):IsShown()
end

local function bit_and(a, b)
  local p, c, k = 1, 0, 0
  while true do
    if not (0 <= a and 0 <= b) or a == 0 and b == 0 then
      break
    end
    local ra, rb = a % 2, b % 2
    if 1 < ra + rb then
      c = c + 1 * math.pow(2, k)
    else
      c = c + 0 * math.pow(2, k)
    end
    a = (a - ra) / 2
    b = (b - rb) / 2
    k = k + 1
  end
  return c
end

function ShopPrizeDrawView:TailorString(convertStr, item, width)
  if type(convertStr) ~= "string" then
    return convertStr
  end
  local num1 = string.byte(convertStr, i)
  local ret = ""
  local j = 1
  local curWidth = 0
  while num1 ~= nil do
    if 0 <= num1 and num1 <= 127 then
      local str = string.sub(convertStr, j, j)
      curWidth = curWidth + item:GetTextExtentWidth(str)
      if width < curWidth then
        break
      end
      ret = ret .. str
      j = j + 1
    elseif bit_and(num1, 224) == 192 then
      local str = string.sub(convertStr, j, j + 1)
      curWidth = curWidth + item:GetTextExtentWidth(str)
      if width < curWidth then
        break
      end
      ret = ret .. str
      j = j + 2
    elseif bit_and(num1, 240) == 224 then
      local str = string.sub(convertStr, j, j + 2)
      curWidth = curWidth + item:GetTextExtentWidth(str)
      if width < curWidth then
        break
      end
      ret = ret .. str
      j = j + 3
    end
    num1 = string.byte(convertStr, j)
  end
  return ret
end

function ShopPrizeDrawView:UpdateAcatarDesc(group, groupConvert)
  if not group then
    return
  end
  self.group = group
  self.groupConvert = groupConvert
  getglobal("ShopPrizeDrawAvatarDescFrame"):Show()
  getglobal("ShopPrizeDrawAvatarDescFrameList"):initData(530, 240, 5, 1)
end

function ShopPrizeDrawView:UpdateAvatarCell(tableview, idx)
  local cell, uiidx = tableview:dequeueCell(0)
  if not cell then
    local cellName = "ShopPrizeDrawAvatarDescFrameListDesc" .. uiidx
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", cellName, "PartDescTemplate", "ShopPrizeDrawAvatarDescFrameList")
  else
    cell:Show()
  end
  self:ResetAvatarCellData(cell, idx + 1)
  return cell
end

function ShopPrizeDrawView:ResetAvatarCellData(cell, idx)
  local icon = self:GetChild("Icon", cell)
  local name = self:GetChild("Name", cell)
  local desc = self:GetChild("Desc", cell)
  local avatarList = _G.ItemUseSkinDef
  local group = self.group
  if group[idx] and group[idx].itemId and avatarList[group[idx].itemId] then
    local partID = avatarList[group[idx].itemId].ModelID
    local partDes = GetInst("ShopDataManager"):GetSkinPartDefById(partID)
    local itemDef = DefMgr:getItemDef(group[idx].itemId)
    local convertMap = self.groupConvert[group[idx].itemId .. "&" .. group[idx].num]
    SetItemIcon(icon, itemDef.ID)
    if partDes.ownedTime == -1 then
      name:SetText(itemDef.Name)
      name:SetTextColor(61, 69, 70)
      desc:SetText(GetS(8008))
      desc:SetTextColor(61, 69, 70)
    else
      name:SetText(itemDef.Name)
      name:SetTextColor(250, 122, 16)
      desc:SetText(GetS(30228))
      desc:SetTextColor(250, 122, 16)
      if not convertMap then
        desc:SetText(GetS(30226))
      end
    end
  end
end

function ShopPrizeDrawView:GetAvatarCellCount()
  return #self.group
end

function ShopPrizeDrawView:GatAvatarCellSize(index)
  return 0, 7, 530, 48
end
