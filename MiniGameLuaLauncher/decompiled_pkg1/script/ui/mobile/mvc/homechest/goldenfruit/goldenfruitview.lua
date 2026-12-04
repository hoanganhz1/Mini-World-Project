local GoldenFruitDetailView = Class("GoldenFruitDetailView", ClassList.UIBaseView)

function GoldenFruitDetailView:Create(param)
  return ClassList.GoldenFruitDetailView.new(param)
end

function GoldenFruitDetailView:Init()
  self.widget = {}
  self.widget.frameUI = "GoldenFruitDetail"
  self.widget.title = getglobal("GoldenFruitDetailTitleFrameName")
  self.widget.title:SetText("\230\180\187\229\138\168\230\158\156\229\174\158")
  self.widget.time = getglobal("GoldenFruitDetailTitleFrameTime")
  self.widget.fruitIcon = getglobal("GoldenFruitDetailPreviewIcon")
  self.widget.titleFriutIcon = getglobal("GoldenFruitDetailTitleFrameIcon")
  self.widget.fruitName = getglobal("GoldenFruitDetailPreviewName")
  self.widget.fruitDesc = getglobal("GoldenFruitDetailDescTxt")
  self.widget.fruitTip = getglobal("GoldenFruitDetailDescTip")
  self.widget.probabilityRichtext = getglobal("GoldenFruitDetailProbability")
  self.widget.probabilityRichtext:SetText(GetS(100600), 233, 21, 21)
  getglobal("GoldenFruitDetailOpenTenName"):SetText(GetS(365))
  getglobal("GoldenFruitDetailOpenOneName"):SetText(GetS(364))
  self.widget.fruitPrice10 = getglobal("GoldenFruitDetailOpenTenPrice")
  self.widget.fruitPrice1 = getglobal("GoldenFruitDetailOpenOnePrice")
  self.widget.modelFrame = getglobal("GoldenFruitDetailModel")
  self.widget.modelview = getglobal("GoldenFruitDetailModelView")
  self.widget.modelview:setActorPosition(0, 0, 0)
  self.widget.previewFrameUI = "GoldenFruitPrizePreview"
  self.widget.previewFrame = getglobal(self.widget.previewFrameUI)
  getglobal(self.widget.previewFrameUI .. "TitleFrameName"):SetText(GetS(100604))
  self.widget.previewFrameBox = getglobal(self.widget.previewFrameUI .. "Box")
  self.widget.previewFramePlaneUI = self.widget.previewFrameUI .. "BoxPlane"
  self.widget.previewFramePlane = getglobal(self.widget.previewFramePlaneUI)
  self.widget.previewGridList = {}
  self:PreviewFrameCreateGird()
  self.widget.probabilityFrameUI = "GoldenFruitDetailProbabilityFrame"
  self.widget.probabilityFrame = getglobal(self.widget.probabilityFrameUI)
  self.widget.probabilityFrameBox = getglobal(self.widget.probabilityFrameUI .. "Box")
  getglobal(self.widget.probabilityFrameUI .. "HeadName"):SetText(GetS(100606))
  getglobal(self.widget.probabilityFrameUI .. "HeadValue"):SetText(GetS(100607))
  getglobal(self.widget.probabilityFrameUI .. "BoxRule"):SetText(GetS(100608), 224, 220, 202)
  self.widget.probabilityItemList = {}
  self:probabilityFrameCreateItem()
  self.widget.effectFrameUI = "GoldenFruitEffectFrame"
  self.widget.effectFrame = getglobal("GoldenFruitEffectFrame")
  self.widget.effectFrameView = getglobal("GoldenFruitEffectFrameView")
  self.widget.effectFrameStepBtn = getglobal("GoldenFruitEffectFrameStepBtn")
  self.widget.ffectFrameOpenBtnIcon = getglobal("GoldenFruitEffectFrameOpenBtnIcon")
  self.widget.effectFrameOpenBtn = getglobal("GoldenFruitEffectFrameOpenBtn")
  self.widget.prizeFrameUI = "GoldenFruitPrizeFrame"
  self.widget.prizeFrame = getglobal("GoldenFruitPrizeFrame")
  self.widget.prizeFrameBox = getglobal(self.widget.prizeFrameUI .. "Box")
  self.widget.prizeFrameItemList = {}
  self:prizeFrameCreateItem()
  self.data = {}
  self.data.curEffectPath = ""
  self.data.effectIcon = {}
  self.data.effectIcon.originalY = 0
  self.data.effectIcon.maxOffsetY = 12
  self.data.effectIcon.OffsetYStep = 2
  self.data.effectIcon.curOffsetY = 0
  self.data.effectIcon.OffsetAngleStep = 4
  self.data.effectIcon.maxAngle = 12
  self.data.effectIcon.curOffsetAngle = 0
  self.data.effectIcon.OffsetSizeStep = 10
  self.data.effectIcon.originalSize = 150
  self.data.effectIcon.maxSize = 180
  self.data.effectIcon.curSize = 150
end

function GoldenFruitDetailView:PreviewFrameCreateGird()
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

function GoldenFruitDetailView:probabilityFrameCreateItem()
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

function GoldenFruitDetailView:prizeFrameCreateItem()
  self.widget.prizeFrameItemList = {}
  local maxNum = 30
  local template = "GoldenFruitPrizeFrame_ItemTemp"
  local parent = self.widget.prizeFrameUI .. "Box"
  for i = 1, maxNum do
    local node = {}
    local itemName = parent .. "Item" .. i
    local item = UIFrameMgr:CreateFrameByTemplate("Button", itemName, template, parent)
    if item then
      item:SetClientID(i)
      node.item = item
      node.name = getglobal(itemName .. "Name")
      node.icon = getglobal(itemName .. "Icon")
      node.effect = getglobal(itemName .. "Effect")
      node.effect:SetUVAnimation(80, true)
      table.insert(self.widget.prizeFrameItemList, node)
    end
  end
end

function GoldenFruitDetailView:UpdateDetailFrame(goldenfruitConfig, needShowProbability)
  if goldenfruitConfig then
    local itemDef = ItemDefCsv:get(goldenfruitConfig.itemId)
    if itemDef then
      local price = tonumber(goldenfruitConfig.price)
      local price10 = tonumber(goldenfruitConfig.price10)
      self.widget.title:SetText(goldenfruitConfig.name)
      self.widget.fruitDesc:SetText(goldenfruitConfig.desc)
      self.widget.fruitTip:SetText(goldenfruitConfig.rewarddesc)
      self.widget.fruitPrice1:SetText(price .. " " .. GetS(74))
      self.widget.fruitPrice10:SetText(price10 .. " " .. GetS(74))
      SetItemIcon(self.widget.fruitIcon, goldenfruitConfig.itemId)
    end
    if goldenfruitConfig.IconId > 0 then
      local filename = "items/fruit_activity" .. goldenfruitConfig.IconId .. ".png"
      self.widget.titleFriutIcon:SetTexture(filename)
    end
  end
  if needShowProbability then
    self.widget.probabilityRichtext:Show()
  else
    self.widget.probabilityRichtext:Hide()
  end
end

function GoldenFruitDetailView:ShowModeView(nType, def_id, max_level)
  if 1 < nType and 0 < def_id then
    self.widget.modelFrame:Show()
    standReportEvent(607, "MINI_MY_HOMELAND_NEWCHOICE", "Exhibition", "view", {
      standby1 = def_id + max_level
    })
    local view = self.widget.modelview
    if nType == 2 then
      local actor = UIActorBodyManager:getSkinBody(def_id, false)
      local skinDef = RoleSkinCsv:get(def_id)
      if actor and skinDef then
        if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
          view:attachActorBody(actor, 0, false)
        else
          actor:attachUIModelView(view, 0, false)
        end
      end
    elseif nType == 3 then
      local horse = UIActorBodyManager:getHorseBody(def_id + max_level, false)
      local def_scale = 0.9
      local storeHorseDef = DefMgr:getHorseDef(def_id + max_level)
      if horse and storeHorseDef then
        if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
          view:detachActorBody(horse)
          view:attachActorBody(horse, 0, false)
        else
          horse:detachUIModelView(view)
          horse:attachUIModelView(view, 0, false)
        end
        if storeHorseDef.ShopUIScale and 0 < storeHorseDef.ShopUIScale then
          def_scale = storeHorseDef.ShopUIScale
        end
        horse:setScale(def_scale * 0.5)
        view:setRotateAngle(40)
      end
    end
    local effectName = 1038
    local effectPath = "particles/" .. effectName .. ".ent"
    view:deleteBackgroundEffect(effectPath)
    view:addBackgroundEffect(effectPath, 0, 0, 50)
  else
    self.widget.modelFrame:Hide()
  end
end

function GoldenFruitDetailView:DetachModelView(nType, def_id, max_level)
  if 1 < nType and 0 < def_id then
    local view = self.widget.modelview
    if nType == 2 then
      local actor = UIActorBodyManager:getSkinBody(def_id, false)
      if actor then
        if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
          view:detachActorBody(actor)
        else
          actor:detachUIModelView(view)
        end
      end
    elseif nType == 3 then
      local horse = UIActorBodyManager:getHorseBody(def_id + max_level, false)
      if horse then
        if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
          view:detachActorBody(horse)
        else
          horse:detachUIModelView(view)
        end
      end
    end
  end
end

function GoldenFruitDetailView:UpdateCountDown(endTime)
  if self.root:IsShown() then
    local HOUR24 = 86400
    local HOUR8 = 28800
    if endTime and 0 < endTime then
      local curTime = AccountManager:getSvrTime()
      local remainingTime = endTime - curTime
      local day = 0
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
      print("showTxt = ", showTxt)
      self.widget.time:SetText(showTxt)
    end
  end
end

function GoldenFruitDetailView:UpdateGridInfo(gridNode, prizeInfo, param)
  if prizeInfo and prizeInfo.itemId and prizeInfo.itemNum then
    local itemDef = ItemDefCsv:get(prizeInfo.itemId)
    if itemDef then
      SetItemIcon(gridNode.icon, prizeInfo.itemId)
      local nameTxt = itemDef.Name
      if param and param.bShowQuantity then
        if gridNode.item then
          nameTxt = "x" .. prizeInfo.itemNum
        else
          nameTxt = nameTxt .. "x" .. prizeInfo.itemNum
        end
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
      if gridNode.item then
        gridNode.item:SetClientUserData(0, prizeInfo.itemId)
      end
    end
  end
end

function GoldenFruitDetailView:OpenPreviewFrame(prizeList)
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
  self.widget.previewFrameBox:TileLayout(5, 49, 20)
end

function GoldenFruitDetailView:ClosePreviewFrame()
  self.widget.previewFrame:Hide()
end

function GoldenFruitDetailView:OpenProbabilityFrame(prizeList)
  if self.widget.probabilityFrame:IsShown() then
    self.widget.probabilityFrame:Hide()
    return
  end
  local boxUI = "GoldenFruitDetailProbabilityFrameBox"
  local planeUI = "GoldenFruitDetailProbabilityFrameBoxPlane"
  local box = getglobal(boxUI)
  local plane = getglobal(planeUI)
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
        node.value:SetText(prizeList[i].value * 100 .. "%")
        node.item:SetHeight(itemH)
        node.item:SetPoint("top", planeUI, "top", 0, y)
        y = y + itemH
        if i % 2 == 1 then
          node.checked:Show()
        end
      end
    else
      node.item:Hide()
    end
  end
  y = y + 220
  y = 370 < y and y or 370
  plane:SetHeight(y)
end

function GoldenFruitDetailView:CloseProbabilityFrame()
  if self.widget.probabilityFrame:IsShown() then
    self.widget.probabilityFrame:Hide()
  end
end

function GoldenFruitDetailView:OpenEffectFrame()
  self.widget.effectFrame:Show()
  self.widget.effectFrameOpenBtn:Show()
end

function GoldenFruitDetailView:CloseEffectFrame()
  self:DeleteEffectFrame()
  self.widget.effectFrame:Hide()
end

function GoldenFruitDetailView:DeleteEffectFrame()
  if self.data.curEffectPath and self.data.curEffectPath ~= "" then
    self.widget.effectFrameView:deleteBackgroundEffect(self.data.curEffectPath)
  end
end

function GoldenFruitDetailView:PlayEffect()
  self:DeleteEffectFrame()
  local effectdef = self.define.OpenEffectDef_Real
  self.widget.effectFrameView:deleteBackgroundEffect(effectdef.path)
  self.widget.effectFrameOpenBtn:Hide()
  self.data.curEffectPath = effectdef.path
  self.widget.effectFrameView:addBackgroundEffect(effectdef.path, effectdef.posX, effectdef.posY, effectdef.posZ)
end

function GoldenFruitDetailView:PlayRankEffect(data)
  if data and data.itemId and data.rank then
    self:DeleteEffectFrame()
    local itemId = data.itemId
    local rank = data.rank <= GOLDENFRUIT_ENUM.PRIZE_RANK.NORMAL and data.rank or GOLDENFRUIT_ENUM.PRIZE_RANK.NORMAL
    local effectdef = self.define.effectdef[rank]
    local effectpath = effectdef.path
    self.data.curEffectPath = effectpath
    self.widget.effectFrameView:addBackgroundEffect(effectdef.path, effectdef.posX, effectdef.posY, effectdef.posZ)
  end
end

function GoldenFruitDetailView:EffectFrameUpdate()
  if self.widget.effectFrame:IsShown() then
    self.data.effectIcon.curOffsetY = self.data.effectIcon.curOffsetY + self.data.effectIcon.OffsetYStep
    if self.data.effectIcon.curOffsetY >= self.data.effectIcon.maxOffsetY then
      self.data.effectIcon.OffsetYStep = -self.data.effectIcon.OffsetYStep
    end
    if self.data.effectIcon.curOffsetY <= 0 then
      self.data.effectIcon.OffsetYStep = -self.data.effectIcon.OffsetYStep
    end
    self.data.effectIcon.curOffsetAngle = self.data.effectIcon.curOffsetAngle + self.data.effectIcon.OffsetAngleStep
    if self.data.effectIcon.curOffsetAngle >= self.data.effectIcon.maxAngle then
      self.data.effectIcon.OffsetAngleStep = -self.data.effectIcon.OffsetAngleStep
    end
    if self.data.effectIcon.curOffsetAngle <= -self.data.effectIcon.maxAngle then
      self.data.effectIcon.OffsetAngleStep = -self.data.effectIcon.OffsetAngleStep
    end
    self.data.effectIcon.curSize = self.data.effectIcon.curSize + self.data.effectIcon.OffsetSizeStep
    if self.data.effectIcon.curSize >= self.data.effectIcon.maxSize then
      self.data.effectIcon.OffsetSizeStep = -self.data.effectIcon.OffsetSizeStep
    end
    if self.data.effectIcon.curSize <= self.data.effectIcon.originalSize then
      self.data.effectIcon.OffsetSizeStep = -self.data.effectIcon.OffsetSizeStep
    end
    self.widget.effectFrameOpenBtn:SetAnchorOffset(0, self.data.effectIcon.curOffsetY)
    self.widget.ffectFrameOpenBtnIcon:SetAngle(self.data.effectIcon.curOffsetAngle)
    self.widget.ffectFrameOpenBtnIcon:SetSize(self.data.effectIcon.curSize, self.data.effectIcon.curSize)
  end
end

function GoldenFruitDetailView:OpenPrizeFrame(param, prizeList)
  self.widget.prizeFrame:Show()
  GetMusicManager():PlaySound2D("sounds/ui/plant/plant_item_open.ogg", 1)
  local nameObj = getglobal("GoldenFruitPrizeFrameAgainBtnName")
  local priceObj = getglobal("GoldenFruitPrizeFrameAgainBtnPrice")
  local openType = param.openType
  local price = param.price
  local price10 = param.price10
  if openType == self.define.OPENTYPE.ONE then
    nameObj:SetText(GetS(370))
    priceObj:SetText(price.price .. GetS(74))
  elseif openType == self.define.OPENTYPE.TEN then
    nameObj:SetText(GetS(371))
    priceObj:SetText(price.price10 .. GetS(74))
  end
  local num = prizeList and #prizeList or 0
  for i = 1, #self.widget.prizeFrameItemList do
    local node = self.widget.prizeFrameItemList[i]
    if i <= num then
      node.item:Show()
      local param = {}
      param.bShowQuantity = true
      param.effectdefList = self.define.prizeframeEffectdef
      param.effectSize = {
        [GOLDENFRUIT_ENUM.PRIZE_RANK.HIGH] = {w = 130, h = 130},
        [GOLDENFRUIT_ENUM.PRIZE_RANK.MIDDLE] = {w = 130, h = 130},
        [GOLDENFRUIT_ENUM.PRIZE_RANK.NORMAL] = {w = 130, h = 130}
      }
      self:UpdateGridInfo(node, prizeList[i], param)
    else
      node.item:Hide()
    end
  end
  if num <= 5 then
    self.widget.prizeFrameBox:TileLayout(num, 76, 180)
  else
    self.widget.prizeFrameBox:TileLayout(5, 76, 25)
  end
end

function GoldenFruitDetailView:ClosePrizeFrame()
  self.widget.prizeFrame:Hide()
end

function GoldenFruitDetailView:PlayFruitAction()
  local plantView = getglobal("HomeChestFramePlantView")
  plantView:playActorAnim(100201, 1)
  GetMusicManager():PlaySound2D("sounds/ui/plant/plant_fruit_produce.ogg", 1)
end
