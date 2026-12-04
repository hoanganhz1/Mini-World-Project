local ShopMountsMallView = Class("ShopMountsMallView", ClassList.UIBaseView)

function ShopMountsMallView:Create(param)
  return ClassList.ShopMountsMallView.new(param)
end

function ShopMountsMallView:Init()
  getglobal("ShopMountsMall"):SetClipState(true)
  self.shopMountsMallLeftRoleView = getglobal("ShopMountsMallLeftRoleView")
  self.MountsProgress = getglobal("ShopMountsMallProgressPanel")
  self.MountsName = getglobal("ShopMountsMallLeftName")
  self.MountsNameDi = getglobal("ShopMountsMallLeftNameDi")
  self.MountsPatch = getglobal("ShopMountsMallLeftMountsPatch")
  self.MountsProgress:SetClipByParentState(true)
  self.MountsProgress:SetClipState(true)
  self.ProgressLength = 306
  self.widget = {}
  self.widget.previewFrameUI = "MountsMallPrizePreview"
  self.widget.previewFrame = getglobal(self.widget.previewFrameUI)
  self.widget.probabilityRichtext = getglobal(self.widget.previewFrameUI .. "Probability")
  self.widget.probabilityRichtext:SetText(GetS(100600), 233, 21, 21)
  self.widget.previewFrameBox = getglobal(self.widget.previewFrameUI .. "Box")
  self.widget.previewFramePlaneUI = self.widget.previewFrameUI .. "BoxPlane"
  self.widget.previewFramePlane = getglobal(self.widget.previewFramePlaneUI)
  self.widget.previewGridList = {}
  self:PreviewFrameCreateGird()
  self.widget.probabilityFrameUI = "MountsProbabilityFrame"
  self.widget.probabilityFrame = getglobal(self.widget.probabilityFrameUI)
  self.widget.probabilityFrameBox = getglobal(self.widget.probabilityFrameUI .. "Box")
  self.widget.probabilityFrameBoxPlane = getglobal(self.widget.probabilityFrameUI .. "BoxPlane")
  getglobal(self.widget.probabilityFrameUI .. "HeadName"):SetText(GetS(100606))
  getglobal(self.widget.probabilityFrameUI .. "HeadValue"):SetText(GetS(100607))
  self.widget.probabilityFrameRule = getglobal(self.widget.probabilityFrameUI .. "BoxRule")
  self.widget.probabilityItemList = {}
  self:probabilityFrameCreateItem()
  getglobal("ShopMountsMallLeftEffect"):SetUVAnimation(120, true)
  getglobal("parentOpenOneEffect"):SetUVAnimation(70, true)
  getglobal("parentOpenTenEffect"):SetUVAnimation(70, true)
  self.mountsItemNum = {}
end

function ShopMountsMallView:showCouponsPrice()
  local numLotteryFruit = AccountManager:getAccountData():getAccountItemNum(10012)
  getglobal("ShopMountsMallStarCouponsPrice"):SetText(numLotteryFruit)
end

function ShopMountsMallView:changeProbabilityFrameRule(ruleText)
  self.widget.probabilityFrameRule:SetText(ruleText)
  local oneLineHeight = 18
  local nameobjRectWidth = self.widget.probabilityFrameRule:GetWidth()
  local resultText = string.gsub(ruleText, "\n", "")
  local nameTxtWidth = self.widget.probabilityFrameRule:GetTextExtentWidth(resultText)
  local lineCount = math.ceil(nameTxtWidth / nameobjRectWidth) + 5
  local nameTxtHeight = nameobjRectWidth < nameTxtWidth and oneLineHeight * lineCount + 6 or oneLineHeight
  self.widget.probabilityFrameRule:SetHeight(nameTxtHeight)
end

function ShopMountsMallView:setHoresCostTxt(horseId)
  local level = AccountManager:getAccountData():getHorseLevel(horseId)
  level = level == -1 and 1 or level + 1
  local curHorseDef = DefMgr:getStoreHorseByID(horseId + level)
  if curHorseDef ~= nil then
    local needNum = curHorseDef.UnlockNum
    local ItemID = curHorseDef.UnlockItemID
    local hasNum = self:GetMountsItemNum(ItemID)
    if needNum <= hasNum then
      hasNum = needNum
      self:ShowMountsCompose(true)
    else
      self:ShowMountsCompose(false)
    end
    self.MountsPatch:SetText(hasNum .. "/" .. needNum)
    self.MountsPatch:SetTextColor(255, 255, 255)
    self.MountsProgress:SetSize(self.ProgressLength * (hasNum / needNum), 29)
  else
    self.MountsPatch:SetText(GetS(8008))
    self.MountsPatch:SetTextColor(186, 252, 231)
    getglobal("ShopMountsMallLeftGotoShopMounts"):Hide()
    getglobal("ShopMountsMallLeftProgressDi"):Hide()
    self.MountsPatch:Show()
    self.MountsProgress:Hide()
  end
end

function ShopMountsMallView:UpdateRideLeftUI(horseId)
  local isSwitchSuccess = false
  if not horseId then
    return isSwitchSuccess
  end
  local level = AccountManager:getAccountData():getHorseLevel(horseId)
  level = level == -1 and 1 or level + 1
  local horseDef = DefMgr:getStoreHorseByID(horseId + level)
  level = horseDef and level or level - 1
  local storeHorseDef = DefMgr:getStoreHorseByID(horseId + level)
  if storeHorseDef then
    repeat
      print("OK!!!")
      isSwitchSuccess = true
      local horse = UIActorBodyManager:getHorseBody(horseId + level, false)
      local StoreFrameRoleView = self.shopMountsMallLeftRoleView
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        StoreFrameRoleView:attachActorBody(horse, 0, false)
      else
        horse:attachUIModelView(StoreFrameRoleView, 0, false)
      end
      StoreFrameRoleView:setRotateAngle(40)
      local monsterDef = MonsterCsv:get(horseId + level)
      if monsterDef ~= nil and monsterDef.Effect ~= nil and monsterDef.Effect ~= "" then
        StoreFrameRoleView:playEffect(monsterDef.Effect, 0)
      else
        StoreFrameRoleView:playEffect(1038, 0)
      end
      StoreFrameRoleView:setActorPosition(0, -70, 0)
      if horseId == 3478 then
        StoreFrameRoleView:setActorPosition(0, -170, 0)
      elseif horseId == 4549 then
        StoreFrameRoleView:setActorPosition(0, -120, 0)
      elseif horseId == SANTA_SLEIGH0 or horseId == SANTA_SLEIGH1 or horseId == SANTA_SLEIGH2 then
        StoreFrameRoleView:setActorPosition(0, -60, 0)
      end
      local def_scale = 0.9
      local horseDef = DefMgr:getHorseDef(horseId + level)
      if horseDef and 0 < horseDef.ShopUIScale then
        def_scale = horseDef.ShopUIScale
      end
      horse:setScale(def_scale)
      local text = monsterDef.Name
      self.MountsName:SetText(text)
      self.MountsNameDi:SetText(text)
      self:setHoresCostTxt(horseId)
      do
        local interval = 4
        local nowtime = AccountManager:getSvrTime()
        self.lastTime = self.lastTime or nowtime
        threadpool:work(function()
          self.lastTime = nowtime
          GetMusicManager():SetMusicPause(true)
          StoreFrameRoleView:playActorAnim(100108, 0)
          GetMusicManager():PlayStoreSound2D("sounds/storehorse/" .. storeHorseDef.Sound .. ".ogg")
          threadpool:wait(interval)
          if nowtime > self.lastTime + interval or self.lastTime == nowtime then
            GetMusicManager():SetMusicPause(false)
          end
        end)
      end
      do break end -- pseudo-goto
      StoreFrameRoleView:playActorAnim(100100, 0)
    until true
  end
  return isSwitchSuccess
end

function ShopMountsMallView:DetachRideView(horseId)
  print("ShopMountsMallView:DetachRideView: index = ", horseId)
  if not horseId then
    return
  end
  local level = AccountManager:getAccountData():getHorseLevel(horseId)
  level = level == -1 and 0 or level
  local storeHorseDef = DefMgr:getStoreHorseByID(horseId + level + 1)
  storeHorseDef = storeHorseDef and storeHorseDef or DefMgr:getStoreHorseByID(horseId + level)
  if storeHorseDef then
    local horse = UIActorBodyManager:getHorseBody(horseId + level, false)
    local StoreFrameRoleView = self.shopMountsMallLeftRoleView
    if horse then
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        StoreFrameRoleView:detachActorBody(horse)
      else
        horse:detachUIModelView(StoreFrameRoleView)
      end
    end
  end
end

function ShopMountsMallView:GetLeftRotateView()
  return self.shopMountsMallLeftRoleView
end

function ShopMountsMallView:SetBkgScale(bScale)
  if bScale then
    getglobal("ShopMountsMallBkg"):SetSize(1362, 850)
    getglobal("ShopMountsMallBkg"):SetPoint("center", "ShopMountsMall", "center", -8, 35)
    getglobal("ShopMountsMallLeft"):SetPoint("topleft", "ShopMountsMallBkg", "topleft", 193, 245)
    getglobal("ShopMountsMallStarCoupons"):SetPoint("topleft", "ShopMountsMallBkg", "topleft", 208, 55)
    getglobal("ShopMountsMallLeftNamebg"):SetPoint("topleft", "ShopMountsMallLeft", "topleft", 95, -85)
    getglobal("ShopMountsMallMountsChange"):Hide()
    getglobal("ShopMountsMallTitle"):Hide()
    getglobal("ShopMountsMallLeftGotoShopMounts"):Hide()
    getglobal("ShopMountsMallRight"):Hide()
  else
    getglobal("ShopMountsMallBkg"):SetSize(1048, 654)
    getglobal("ShopMountsMallBkg"):SetPoint("center", "ShopMountsMall", "center", 0, 4)
    getglobal("ShopMountsMallLeft"):SetPoint("topleft", "ShopMountsMallBkg", "topleft", 100, 120)
    getglobal("ShopMountsMallStarCoupons"):SetPoint("topleft", "ShopMountsMallBkg", "topleft", 119, 40)
    getglobal("ShopMountsMallLeftNamebg"):SetPoint("topleft", "ShopMountsMallLeft", "topleft", 95, 12)
    getglobal("ShopMountsMallMountsChange"):Show()
    getglobal("ShopMountsMallTitle"):Show()
    getglobal("ShopMountsMallLeftGotoShopMounts"):Show()
    getglobal("ShopMountsMallRight"):Show()
  end
end

function ShopMountsMallView:ShowMountsCompose(bVisible)
  if bVisible then
    getglobal("ShopMountsMallLeftGotoShopMounts"):Show()
    getglobal("ShopMountsMallLeftProgressDi"):Hide()
    self.MountsPatch:Hide()
    self.MountsProgress:Hide()
  else
    getglobal("ShopMountsMallLeftGotoShopMounts"):Hide()
    getglobal("ShopMountsMallLeftProgressDi"):Show()
    self.MountsPatch:Show()
    self.MountsProgress:Show()
  end
end

function ShopMountsMallView:SetRewardDisplayFrameVisible(bView, awardList)
  local frame = getglobal("ShopMountsMallRewardItemFrame")
  if not frame then
    return
  end
  if bView then
    frame:Show()
  else
    frame:Hide()
    return
  end
  local itemTotalNum = #awardList
  local xOffset = -340
  local yOffset = -140
  local MAX_AWARD_NUM = 10
  for i = 1, MAX_AWARD_NUM do
    local item = self:GetChild("RewardItem" .. i, frame)
    if awardList[i] then
      for awardId, awardNum in pairs(awardList[i]) do
        local icon = self:GetChild("Icon", item)
        local iconBg = self:GetChild("IconBg", item)
        local itemName = self:GetChild("Name", item)
        local itemNum = self:GetChild("Num", item)
        local effect = self:GetChild("Effect", item)
        if itemTotalNum == 1 then
          if i == 1 then
            item:SetPoint("center", "ShopMountsMallRewardItemFrameBkg", "center", 0, 0)
          else
            item:Hide()
          end
        elseif itemTotalNum == 10 then
          item:SetPoint("center", "ShopMountsMallRewardItemFrameBkg", "center", xOffset + math.mod(i - 1, 5) * 170, yOffset + math.floor((i - 1) / 5) * 210)
        end
        item:Show()
        effect:Show()
        effect:SetUVAnimation(70, false)
        SetItemIcon(icon, awardId)
        itemName:SetText(ItemDefCsv:get(awardId).Name .. "x" .. awardNum)
        self:UpdateMountsItemNum(awardId, awardNum)
      end
    else
      item:Hide()
    end
  end
end

function ShopMountsMallView:PreviewFrameCreateGird()
  self.widget.previewGridList = {}
  local maxNum = self.define.previewFrame.maxGridNum
  local template = "GoldenFruitDetail_PrizeGridTemp"
  local parent = self.widget.previewFrameUI .. "Box"
  for i = 1, maxNum do
    local node = {}
    local gridName = parent .. "Grid" .. i
    local grid = UIFrameMgr:CreateFrameByTemplate("Button", gridName, template, parent)
    if grid then
      grid:SetClientID(i)
      node.grid = grid
      node.name = getglobal(gridName .. "Name")
      node.icon = getglobal(gridName .. "Icon")
      node.effect = getglobal(gridName .. "Effect")
      node.effect:SetUVAnimation(80, true)
      table.insert(self.widget.previewGridList, node)
    end
  end
end

function ShopMountsMallView:probabilityFrameCreateItem()
  self.widget.probabilityItemList = {}
  local maxNum = self.define.previewFrame.maxGridNum
  local template = "GoldenFruitDetail_ProbabilityItemTemp"
  local parent = self.widget.probabilityFrameUI .. "Box"
  for i = 1, maxNum do
    local node = {}
    local itemName = parent .. "Item" .. i
    local item = UIFrameMgr:CreateFrameByTemplate("Button", itemName, template, parent)
    if item then
      item:SetClientID(i)
      node.item = item
      node.name = getglobal(itemName .. "Name")
      node.value = getglobal(itemName .. "Value")
      node.checked = getglobal(itemName .. "Checked")
      table.insert(self.widget.probabilityItemList, node)
    end
  end
end

function ShopMountsMallView:UpdateGridInfo(gridNode, prizeInfo, param)
  if prizeInfo and prizeInfo.itemId and prizeInfo.itemNum then
    local itemDef = ItemDefCsv:get(prizeInfo.itemId)
    if itemDef then
      SetItemIcon(gridNode.icon, prizeInfo.itemId)
      local nameTxt = itemDef.Name
      if param and param.bShowQuantity then
        nameTxt = nameTxt .. "x" .. prizeInfo.itemNum
      end
      gridNode.name:SetText(nameTxt)
      gridNode.effect:Show()
      if prizeInfo.rank and param and param.effectSize and param.effectSize[prizeInfo.rank] then
        local size = param.effectSize[prizeInfo.rank]
        gridNode.effect:SetSize(size.w, size.h)
      end
      if param.effectdefList and param.effectdefList[prizeInfo.rank] then
        local effectdef = param.effectdefList[prizeInfo.rank]
        if effectdef then
          gridNode.effect:SetTexture(effectdef.path)
        else
          gridNode.effect:Hide()
        end
      else
        gridNode.effect:Hide()
      end
    end
  end
end

function ShopMountsMallView:OpenPreviewFrame(prizeList, needShowProbability)
  self.widget.previewFrame:Show()
  local num = prizeList and #prizeList or 0
  for i = 1, #self.widget.previewGridList do
    local node = self.widget.previewGridList[i]
    if i <= num then
      node.grid:Show()
      local param = {}
      param.bShowQuantity = true
      param.effectdefList = self.define.previewFrameEffectdef
      param.effectSize = {
        [GOLDENFRUIT_ENUM.PRIZE_RANK.HIGH] = {w = 130, h = 130},
        [GOLDENFRUIT_ENUM.PRIZE_RANK.MIDDLE] = {w = 130, h = 130},
        [GOLDENFRUIT_ENUM.PRIZE_RANK.NORMAL] = {w = 130, h = 130}
      }
      self:UpdateGridInfo(node, prizeList[i], param)
    else
      node.grid:Hide()
    end
  end
  if needShowProbability then
    self.widget.probabilityRichtext:Show()
  else
    self.widget.probabilityRichtext:Hide()
  end
  self.widget.previewFrameBox:TileLayout(5, 49, 20)
end

function ShopMountsMallView:ClosePreviewFrame()
  self.widget.previewFrame:Hide()
end

function ShopMountsMallView:OpenProbabilityFrame(prizeList)
  if self.widget.probabilityFrame:IsShown() then
    self.widget.probabilityFrame:Hide()
    return
  end
  local y = 0
  self.widget.probabilityFrame:Show()
  local num = prizeList and #prizeList or 0
  for i = 1, #self.widget.probabilityItemList do
    local node = self.widget.probabilityItemList[i]
    if i <= num then
      node.item:Show()
      node.checked:Hide()
      if prizeList[i] then
        local nameTxt = prizeList[i].title
        node.name:SetText(nameTxt)
        local textH = node.name:GetTextExtentHeight(nameTxt)
        local itemH = textH + 10
        node.name:SetHeight(textH)
        node.value:SetText(prizeList[i].value)
        node.item:SetHeight(itemH)
        node.item:SetPoint("top", self.widget.probabilityFrameUI .. "BoxPlane", "top", 0, y)
        y = y + itemH
        if i % 2 == 1 then
          node.checked:Show()
        end
      end
    else
      node.item:Hide()
    end
  end
  y = y + 10
  local ruleHeight = self.widget.probabilityFrameRule:GetHeight()
  self.widget.probabilityFrameRule:SetPoint("top", self.widget.probabilityFrameUI .. "BoxPlane", "top", 0, y)
  y = y + ruleHeight
  y = 370 < y and y or 370
  self.widget.probabilityFrameBoxPlane:SetHeight(y)
end

function ShopMountsMallView:CloseProbabilityFrame()
  if self.widget.probabilityFrame:IsShown() then
    self.widget.probabilityFrame:Hide()
  end
end

function ShopMountsMallView:SetMountsItemNumList(horseId)
  local level = AccountManager:getAccountData():getHorseLevel(horseId)
  level = level == -1 and 1 or level + 1
  local curHorseDef = DefMgr:getStoreHorseByID(horseId + level)
  if curHorseDef ~= nil then
    local needNum = curHorseDef.UnlockNum
    local ItemID = curHorseDef.UnlockItemID
    local hasNum = GetInst("ShopMountsManager"):GetMountsFragmentNum(ItemID)
    local mountId = horseId + level
    self.mountsItemNum[ItemID] = hasNum or 0
  end
end

function ShopMountsMallView:GetMountsItemNum(ItemID)
  return self.mountsItemNum[ItemID] or 0
end

function ShopMountsMallView:UpdateMountsItemNum(ItemID, itemNum)
  self.mountsItemNum[ItemID] = (self.mountsItemNum[ItemID] or 0) + itemNum
end
