local NpcShopCtrl = ClassEx("NpcShopCtrl", ClassList.UIBaseCtrl)

function NpcShopCtrl:Create(param)
  return ClassList.NpcShopCtrl.new(param)
end

function NpcShopCtrl:GetNpcShopInfo()
  return CurMainPlayer and CurMainPlayer:getCurShopInfo()
end

function NpcShopCtrl:Init(param)
  self.gCurrentClickSkuId = -1
  self.gNeedRefreshList = {}
  self.gListData = {}
  self.gSelectNum = 1
  self.gMaxNum = 1
  self.gMaxCanBuyNum = 0
  self.gCurBuyItemNum = 0
  self.gEndTime = 0
  self.gCurCostList = {}
  self.gIsNormalClose = false
end

function NpcShopCtrl:Start()
  if ClientCurGame and ClientCurGame.setOperateUI then
    ClientCurGame:setOperateUI(true)
  end
  self.updateTimer = GetInst("MiniUIScheduler"):regPrivate(self.view.root, function(dt)
    for k, v in pairs(self.gNeedRefreshList) do
      if v then
        self:manageCountDown(k, v)
      end
    end
    self:NpcShopBuyFrame_OnUpdate()
  end, 1, -1, 0, false)
end

function NpcShopCtrl:RegisterUIEvents()
  local miniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  if miniUIEventDispatcher then
    miniUIEventDispatcher:addEventListener(self.view.closeBtn, UIEventType_Click, function(obj, context)
      self:CloseBtnClicked()
    end)
    GetInst("MiniUIComponents"):setCallback(self.view.list, "GList.itemRenderer", function(comp, idx, obj)
      self:UpdateItem(idx + 1, obj)
    end)
    miniUIEventDispatcher:addEventListener(self.view.list, UIEventType_ClickItem, function(obj, context)
      local index = self.view.list:getSelectedIndex() + 1
      self:ItemClicked(index, obj)
    end)
    miniUIEventDispatcher:addEventListener(self.view.closeBtnBuy, UIEventType_Click, function(obj, context)
      self:NpcShopBuyFrameCloseBtn_OnClick()
    end)
    miniUIEventDispatcher:addEventListener(self.view.leftBtn, UIEventType_Click, function(obj, context)
      self:NpcShopBuyFrameMinusBtn_OnClick()
    end)
    miniUIEventDispatcher:addEventListener(self.view.rightBtn, UIEventType_Click, function(obj, context)
      self:NpcShopBuyFramePlusBtn_OnClick()
    end)
    miniUIEventDispatcher:addEventListener(self.view.MaxBtn, UIEventType_Click, function(obj, context)
      self:NpcShopBuyFrameMaxBtn_OnClick()
    end)
    miniUIEventDispatcher:addEventListener(self.view.BuyBtn, UIEventType_Click, function(obj, context)
      self:NpcShopBuyFrameBuyBtn_OnClick()
    end)
    miniUIEventDispatcher:addEventListener(self.view.BuyBtn1, UIEventType_Click, function(obj, context)
      self:NpcShopBuyFrameBuyBtn_OnClick()
    end)
    miniUIEventDispatcher:addEventListener(self.view.ADBtn, UIEventType_Click, function(obj, context)
    end)
  end
end

function NpcShopCtrl:Refresh()
  local curNpcShopInfo = self:GetNpcShopInfo()
  if not curNpcShopInfo then
    return
  end
  self.view.content:setText(curNpcShopInfo.sShopDesc)
  local temdef = DefMgr:getNpcShopDef(curNpcShopInfo.iShopID)
  if temdef then
    self.view.title:setText(temdef.sShopName)
    self.view.content:setText(temdef.sShopDesc)
  else
    self.view.title:setText(curNpcShopInfo.sShopName)
    self.view.content:setText(curNpcShopInfo.sShopDesc)
  end
  self:updateList()
  local npcid = math.floor(curNpcShopInfo.iShopID / 100)
  local def = MonsterCsv:get(DefMgr:getNpcShopNpcInnerId(curNpcShopInfo.sInnerKey, npcid, npcid))
  if not def then
    return
  end
  if tonumber(def.Icon) and tonumber(def.Icon) > 0 then
    self.view.headIcon:setURL("ui/roleicons/" .. def.Icon .. ".png")
  else
    self.view.headIcon:setURL("ui/roleicons/" .. def.ID .. ".png")
  end
  if type(def.Icon) == "string" and string.sub(def.Icon, 1, 1) == "a" then
    MiniuiAvatarSetIconByID(def, self.view.headIcon)
  end
end

function NpcShopCtrl:updateList()
  local curNpcShopInfo = self:GetNpcShopInfo()
  if not curNpcShopInfo then
    return
  end
  self.gListData = {}
  local idx, size = 1, curNpcShopInfo:getSkuSize()
  for i = 1, size do
    local skuinfo = curNpcShopInfo:getNpcShopSkuDefByIdx(i - 1)
    if skuinfo.iLeftCount > 0 then
      table.insert(self.gListData, skuinfo)
    else
      table.insert(self.gListData, idx, skuinfo)
      idx = idx + 1
    end
  end
  self.view.list:setNumItems(#self.gListData)
end

function NpcShopCtrl:Reset(param)
  if ClientCurGame and ClientCurGame.setOperateUI then
    ClientCurGame:setOperateUI(false)
  end
end

function NpcShopCtrl:OnRemove()
  if self.updateTimer then
    GetInst("MiniUIScheduler"):unreg(self.updateTimer)
    self.updateTimer = nil
  end
end

function NpcShopCtrl:FGUIHandleEvent(eventName)
end

function NpcShopCtrl:CloseBtnClicked()
  GetInst("MiniUIManager"):CloseUI("NpcShopAutoGen")
end

function NpcShopCtrl:UpdateItem(idx, obj)
  local data = self.gListData[idx]
  local itemDef = ItemDefCsv:getAutoUseForeignID(data.iItemID)
  itemDef = itemDef or ItemDefCsv:getAutoUseForeignID(101)
  local isGray = data.iLeftCount == 0
  local bg = obj:getChild("bg")
  bg:setGrayed(isGray)
  local iconBg = obj:getChild("IconBg")
  iconBg:setGrayed(isGray)
  local saleIcon = obj:getChild("Icon")
  MiniuiSetItemIcon(itemDef.ID, saleIcon)
  saleIcon:setGrayed(isGray)
  local itemName = obj:getChild("Name")
  local itemDesc = obj:getChild("Content")
  itemName:setText(itemDef.Name .. "*" .. tostring(data.iOnceBuyNum))
  local str = ParseItemDescString(itemDef.Desc) .. "\n" .. ParseItemDescString(itemDef.GetWay)
  itemDesc:setText(GenerateUBBStr(str))
  itemDesc:setColor({
    r = 152,
    g = 108,
    b = 85
  })
  local saleOutFlag = obj:getChild("SaleOut")
  local refreshCountDown = obj:getChild("CountDown")
  local saleLeftNumLab = obj:getChild("Num")
  local noBuyLimit = data.iLeftCount > 300
  if noBuyLimit then
    saleLeftNumLab:setVisible(false)
  else
    saleLeftNumLab:setVisible(true)
    saleLeftNumLab:setText(GetS(21719, data.iLeftCount))
  end
  saleOutFlag:setVisible(false)
  refreshCountDown:setVisible(false)
  local gNeedRefreshList = self.gNeedRefreshList
  local nowTime = getServerTime()
  if isGray then
    if data.iRefreshDuration == 0 then
      saleOutFlag:setVisible(true)
    elseif 0 < data.iRefreshDuration and nowTime < data.iEndTime and not noBuyLimit then
      local v = {
        endTime = data.iEndTime,
        item = obj
      }
      gNeedRefreshList[data.iSkuID] = v
      refreshCountDown:setVisible(true)
      self:manageCountDown(data.iSkuID, v)
    end
    saleLeftNumLab:setColor({
      r = 230,
      g = 47,
      b = 47
    })
  else
    if 0 < data.iRefreshDuration and nowTime < data.iEndTime and not noBuyLimit then
      local v = {
        endTime = data.iEndTime,
        item = obj
      }
      gNeedRefreshList[data.iSkuID] = v
      refreshCountDown:setVisible(true)
      self:manageCountDown(data.iSkuID, v)
    end
    saleLeftNumLab:setColor({
      r = 21,
      g = 168,
      b = 21
    })
  end
  local costItem
  local costnum = 0
  local costlist = {}
  if 0 < data.iStarNum then
    costnum = costnum + 1
    table.insert(costlist, {
      itemid = 0,
      itemnum = data.iStarNum
    })
  end
  if 0 < data.iCostItemInfo1 then
    costnum = costnum + 1
    table.insert(costlist, {
      itemid = math.floor(data.iCostItemInfo1 / 1000),
      itemnum = data.iCostItemInfo1 % 1000
    })
  end
  if 0 < data.iCostItemInfo2 then
    costnum = costnum + 1
    table.insert(costlist, {
      itemid = math.floor(data.iCostItemInfo2 / 1000),
      itemnum = data.iCostItemInfo2 % 1000
    })
  end
  local costidx = 1
  local width = 0
  local offsetx = -10
  for i = 1, costnum do
    local costItem = obj:getChild("CostItem" .. i)
    self:setCostItemInfo(costItem, costlist[i].itemid, costlist[i].itemnum, 1)
  end
  for i = costnum + 1, 3 do
    local costItem = obj:getChild("CostItem" .. i)
    costItem:setVisible(false)
  end
end

function NpcShopCtrl:ItemClicked(idx, obj)
  self.gCurrentClickSkuId = idx
  local bg = obj:getChild("bg")
  if bg and bg:isGrayed() then
    ShowGameTips(GetS(21720), 3)
    return
  end
  self:ShowBuyFrame()
end

function NpcShopCtrl:setCostItemInfo(costItem, itemid, itemnum, selectnum)
  if tolua.isnull(costItem) then
    return
  end
  local ownnum = 0
  local neednum = itemnum
  selectnum = selectnum == nil and 1 or selectnum
  local itemIcon = costItem:getChild("icon")
  if itemid == 0 then
    ownnum = math.floor(MainPlayerAttrib:getExp() / EXP_STAR_RATIO)
    itemIcon:setURL("items/icon14001.png")
  else
    local def = ItemDefCsv:getAutoUseForeignID(itemid)
    itemid = def and def.ID or 101
    ownnum = ClientBackpack:getItemCountInNormalPack(itemid)
    MiniuiSetItemIcon(itemid, itemIcon)
  end
  local maxcanbuynum = 0
  local color = "#c15a815"
  if neednum > ownnum then
    color = "#ce62f2f"
  elseif itemnum ~= 0 then
    maxcanbuynum = math.floor(ownnum / itemnum)
  end
  neednum = selectnum * neednum
  if 999 < ownnum then
    ownnum = "999+"
  end
  if 999 < neednum then
    neednum = "999+"
  end
  local numLab = costItem:getChild("title")
  local str = color .. ownnum .. "#n" .. "/" .. neednum
  numLab:setText(GenerateUBBStr(str))
  numLab:setColor({
    r = 152,
    g = 108,
    b = 85
  })
  costItem:setVisible(true)
  return maxcanbuynum
end

function NpcShopCtrl:getCountDown(endTime)
  local leftTime = endTime - getServerTime()
  if leftTime <= 0 then
    return true, "00:00:00"
  end
  local countdown = ""
  local hour = math.floor(leftTime / 3600)
  if hour < 10 then
    countdown = countdown .. "0" .. hour
  else
    countdown = countdown .. hour
  end
  leftTime = leftTime - hour * 3600
  if leftTime == 0 then
    return false, countdown .. ":00:00"
  end
  local minute = math.floor(leftTime / 60)
  if minute < 10 then
    countdown = countdown .. ":0" .. minute
  else
    countdown = countdown .. ":" .. minute
  end
  local seconds = leftTime - minute * 60
  if seconds == 0 then
    return false, countdown .. ":00"
  end
  if seconds < 10 then
    countdown = countdown .. ":0" .. seconds
  else
    countdown = countdown .. ":" .. seconds
  end
  return false, countdown
end

function NpcShopCtrl:manageCountDown(skuid, data)
  local nowTime = getServerTime()
  if data == nil or nowTime > data.endTime then
    return
  end
  local isEnd, countdown = self:getCountDown(data.endTime)
  if not tolua.isnull(data.item) then
    local countDownLabel = data.item:getChildByPath("CountDown.title")
    countDownLabel:setText(countdown)
    if isEnd then
      self:recoverShopSku(skuid, 1, data.item)
    end
  end
end

function NpcShopCtrl:recoverShopSku(skuid, addnum, item)
  local curNpcShopInfo = self:GetNpcShopInfo()
  if not curNpcShopInfo then
    return
  end
  local skuinfo = curNpcShopInfo:getNpcShopSkuDef(skuid)
  if not skuinfo then
    return
  end
  local bNeedRefresh = skuinfo.iLeftCount == 0
  if skuinfo.iLeftCount + addnum > skuinfo.iMaxCanBuyCount then
    skuinfo.iLeftCount = skuinfo.iMaxCanBuyCount
    skuinfo.iEndTime = 0
  else
    if self:IsNpcShopBuyFrameShown() then
    else
      skuinfo.iLeftCount = skuinfo.iLeftCount + addnum
    end
    skuinfo.iEndTime = getServerTime() + skuinfo.iRefreshDuration
  end
  local gNeedRefreshList = self.gNeedRefreshList
  if gNeedRefreshList[skuid] ~= nil then
    if skuinfo.iEndTime == 0 then
      gNeedRefreshList[skuid] = nil
    else
      gNeedRefreshList[skuid].endTime = skuinfo.iEndTime
    end
  end
  local saleLeftNumLab = item:getChild("Num")
  saleLeftNumLab:setText(GetS(21719, skuinfo.iLeftCount))
  saleLeftNumLab:setColor({
    r = 21,
    g = 168,
    b = 21
  })
  local countdownLab = item:getChildByPath("CountDown.title")
  if 0 < skuinfo.iEndTime then
    countdownLab:Show()
  else
    countdownLab:Hide()
  end
  local bg = item:getChild("bg")
  bg:setGrayed(false)
  local iconBg = item:getChild("IconBg")
  iconBg:setGrayed(false)
  local saleIcon = item:getChild("Icon")
  saleIcon:setGrayed(false)
  if bNeedRefresh then
    self:updateList()
  end
  return skuinfo.iEndTime
end

function NpcShopCtrl:notifyBuyResult(ret)
  local curNpcShopInfo = self:GetNpcShopInfo()
  if not curNpcShopInfo then
    return
  end
  if ret == 0 then
    local skuinfo = curNpcShopInfo:getNpcShopSkuDef(self.gCurrentClickSkuId)
    if not skuinfo then
      return
    end
    local itemDef = ItemDefCsv:getAutoUseForeignID(skuinfo.iItemID)
    if not itemDef then
      return
    end
    if self.gCurBuyItemNum == skuinfo.iOnceBuyNum * self.gSelectNum then
      ShowGameTips(GetS(21732, itemDef.Name, self.gCurBuyItemNum), 3)
    else
      ShowGameTips(GetS(21731, itemDef.Name, self.gCurBuyItemNum), 3)
    end
    self:onBuyFrameClose()
  else
    self:loadInfo(false)
    ShowGameTips(GetS(9286), 3)
  end
end

function NpcShopCtrl:ShowBuyFrame()
  self.view.buyFrame:setVisible(true)
  self.view.titleBuy:setText(GetS(21712))
  self.view.refreshTitle:setText(GetS(578) .. ":")
  self.gSelectNum = 1
  self:loadInfo(true)
end

function NpcShopCtrl:loadInfo(b_show)
  local curNpcShopInfo = self:GetNpcShopInfo()
  if not curNpcShopInfo then
    return
  end
  local skuinfo = curNpcShopInfo:getNpcShopSkuDef(self.gCurrentClickSkuId)
  if not skuinfo then
    return
  end
  local itemDef = ItemDefCsv:getAutoUseForeignID(skuinfo.iItemID)
  itemDef = itemDef or ItemDefCsv:getAutoUseForeignID(101)
  MiniuiSetItemIcon(itemDef.ID, self.view.headIconBuy)
  self.view.name:setText(itemDef.Name .. "*" .. tostring(skuinfo.iOnceBuyNum))
  self.view.desc:setText(GenerateUBBStr(ParseItemDescString(itemDef.Desc)))
  local noBuyLimit = skuinfo.iLeftCount > 300
  local leftNumLab = self.view.leftNum
  if noBuyLimit then
    leftNumLab:setVisible(false)
  else
    local str = "#c15a815" .. skuinfo.iLeftCount .. "#n"
    str = GetS(21719, str)
    leftNumLab:setText(GenerateUBBStr(str))
    leftNumLab:setColor({
      r = 152,
      g = 108,
      b = 85
    })
    leftNumLab:setVisible(true)
  end
  self.view.num:setText(self.gSelectNum)
  self.gEndTime = skuinfo.iEndTime
  local nowTime = getServerTime()
  if nowTime < self.gEndTime and not noBuyLimit then
    self.view.count:setVisible(true)
    self.view.refreshTitle:setVisible(true)
    self:NpcShopBuyFrame_OnUpdate()
  else
    self.view.count:setVisible(false)
    self.view.refreshTitle:setVisible(false)
  end
  self.gCurCostList = {}
  if skuinfo.iStarNum > 0 then
    table.insert(self.gCurCostList, {
      itemid = 0,
      itemnum = skuinfo.iStarNum
    })
  end
  if 0 < skuinfo.iCostItemInfo1 then
    table.insert(self.gCurCostList, {
      itemid = math.floor(skuinfo.iCostItemInfo1 / 1000),
      itemnum = skuinfo.iCostItemInfo1 % 1000
    })
  end
  if 0 < skuinfo.iCostItemInfo2 then
    table.insert(self.gCurCostList, {
      itemid = math.floor(skuinfo.iCostItemInfo2 / 1000),
      itemnum = skuinfo.iCostItemInfo2 % 1000
    })
  end
  self.gMaxCanBuyNum = 1
  local maxcanbuynum = 0
  local numcost = #self.gCurCostList
  if numcost == 1 then
    local v = self.gCurCostList[1]
    local costItem = self.view.root:getChildByPath("Buy.CostItem" .. 2)
    local maxcanbuynum = self:setCostItemInfo(costItem, v.itemid, v.itemnum, self.gSelectNum)
    self.gMaxCanBuyNum = maxcanbuynum
    costItem = self.view.root:getChildByPath("Buy.CostItem1")
    costItem:setVisible(false)
    costItem = self.view.root:getChildByPath("Buy.CostItem3")
    costItem:setVisible(false)
  else
    for i, v in ipairs(self.gCurCostList) do
      local costItem = self.view.root:getChildByPath("Buy.CostItem" .. i)
      local maxcanbuynum = self:setCostItemInfo(costItem, v.itemid, v.itemnum, self.gSelectNum)
      if i == 1 then
        self.gMaxCanBuyNum = maxcanbuynum
      elseif maxcanbuynum < self.gMaxCanBuyNum then
        self.gMaxCanBuyNum = maxcanbuynum
      end
    end
    for i = #self.gCurCostList + 1, 3 do
      local costItem = self.view.root:getChildByPath("Buy.CostItem" .. i)
      costItem:setVisible(false)
    end
  end
  if self:isBuyItemSame() then
    local ownnum = ClientBackpack:getItemCountInNormalPack(self.gCurCostList[1].itemid)
    local num1 = self:getCurCostListNum(1)
    local num2 = self:getCurCostListNum(2)
    local itemnum = num1 * self.gSelectNum + num2 * self.gSelectNum
    self.gMaxCanBuyNum = math.floor(ownnum / itemnum)
  end
  local leftCount = skuinfo.iLeftCount
  if #self.gCurCostList == 0 then
    local num = skuinfo.iOnceBuyNum
    if noBuyLimit then
      if num == 0 then
        num = 1
      end
      maxcanbuynum = ClientBackpack:enoughGridForItemMaxNum(itemDef.ID, itemDef.StackMax * 38)
      self.gMaxCanBuyNum = math.floor(maxcanbuynum / num)
      leftCount = self.gMaxCanBuyNum
    else
      local maxnum = 0 >= skuinfo.iMaxCanBuyCount and 1 or skuinfo.iMaxCanBuyCount
      maxcanbuynum = ClientBackpack:enoughGridForItemMaxNum(itemDef.ID, itemDef.StackMax * 38)
      self.gMaxCanBuyNum = math.min(maxnum, math.floor(maxcanbuynum / num))
    end
  end
  if leftCount <= 0 then
    leftCount = 1
  end
  self.gMaxCanBuyNum = math.max(self.gMaxCanBuyNum, 1)
  self.gMaxNum = math.min(leftCount, self.gMaxCanBuyNum)
  self.gEndTime = noBuyLimit and 0 or skuinfo.iEndTime
  local isShowAD = false
  if skuinfo.iShowAD and skuinfo.iShowAD == 1 then
    isShowAD = true
  end
  if isShowAD and check_apiid_ver_conditions(ns_version.npcShopShowSwitch) and GetClientInfo():getApiId() ~= 110 then
    self.view.ADBtn:setVisible(true)
    self.view.BuyBtn1:setVisible(true)
    self.view.BuyBtn:setVisible(false)
  else
    self.view.ADBtn:setVisible(false)
    self.view.BuyBtn1:setVisible(false)
    self.view.BuyBtn:setVisible(true)
  end
  if b_show then
    local worldDesc = AccountManager:getCurWorldDesc()
    local mapId = G_GetFromMapid()
    local param
    local isOwnMap = 2
    if (AccountManager:getMultiPlayer() == 0 or IsRoomOwner()) and worldDesc and worldDesc.realowneruin == AccountManager:getUin() then
      isOwnMap = 1
    end
    local s1 = tostring(isOwnMap)
    local stanby1_2 = 0
    if AccountManager:getMultiPlayer() == 0 then
      stanby1_2 = 1
    elseif IsArchiveMapCollaborationMode() then
      stanby1_2 = 3
    else
      stanby1_2 = 2
    end
    standReportEvent("1011", "PROP_DETAILS", "-", "view", {
      standby1 = s1 .. tostring(stanby1_2)
    })
    standReportEvent("1011", "PROP_DETAILS", "Close", "view", {
      cid = tostring(mapId)
    })
    standReportEvent("1011", "PROP_DETAILS", "PurchaseButton", "view", {
      cid = tostring(mapId),
      standby1 = self.gSelectNum,
      standby2 = self.gSelectNum
    })
    if isShowAD then
      standReportEvent("1011", "PROP_DETAILS", "AdPurchaseButton", "view", {
        cid = tostring(mapId),
        standby1 = 109
      })
      StatisticsAD("show", 109)
    end
  end
end

function NpcShopCtrl:NpcShopBuyFrame_OnUpdate()
  if self:IsNpcShopBuyFrameShown() then
    local nowTime = getServerTime()
    if nowTime > self.gEndTime then
      return
    end
    local isEnd, countdown = self:getCountDown(self.gEndTime)
    self.view.count:setText(countdown)
    if isEnd then
      self:recoverSku(1)
    end
  end
end

function NpcShopCtrl:recoverSku(addnum)
  local curNpcShopInfo = self:GetNpcShopInfo()
  if not curNpcShopInfo then
    return
  end
  local skuinfo = curNpcShopInfo:getNpcShopSkuDef(self.gCurrentClickSkuId)
  if not skuinfo then
    return
  end
  if skuinfo.iLeftCount + addnum > skuinfo.iMaxCanBuyCount then
    skuinfo.iLeftCount = skuinfo.iMaxCanBuyCount
    skuinfo.iEndTime = 0
  else
    skuinfo.iLeftCount = skuinfo.iLeftCount + addnum
    skuinfo.iEndTime = getServerTime() + skuinfo.iRefreshDuration
  end
  self.gMaxNum = math.min(skuinfo.iLeftCount, self.gMaxCanBuyNum)
  self.gEndTime = skuinfo.iEndTime
  local str = "#c15a815" .. skuinfo.iLeftCount .. "#n"
  str = GetS(21719, str)
  self.view.leftNum:setText(GenerateUBBStr(str))
  self.view.leftNum:setColor({
    r = 152,
    g = 108,
    b = 85
  })
  if 0 < self.gEndTime then
    self.view.count:setVisible(true)
    self.view.refreshTitle:setVisible(true)
  else
    self.view.count:setVisible(false)
    self.view.refreshTitle:setVisible(false)
  end
end

function NpcShopCtrl:isBuyItemSame()
  if #self.gCurCostList > 1 and self.gCurCostList[1].itemid == self.gCurCostList[2].itemid and self.gCurCostList[1].itemid > 0 then
    return true
  end
  return false
end

function NpcShopCtrl:getCurCostListNum(index)
  if index <= #self.gCurCostList then
    local itemid = self.gCurCostList[index].itemid
    local def = ItemDefCsv:getAutoUseForeignID(itemid)
    itemid = def and def.ID or 101
    return self.gCurCostList[index].itemnum
  end
  return 0
end

function NpcShopCtrl:checkIfCanBuySku(selectnum)
  local isCanBuy = true
  local ownnum = 0
  for i, v in ipairs(self.gCurCostList) do
    if v.itemid == 0 then
      ownnum = math.floor(MainPlayerAttrib:getExp() / EXP_STAR_RATIO)
    else
      local itemid = v.itemid
      local def = ItemDefCsv:getAutoUseForeignID(itemid)
      itemid = def and def.ID or 101
      ownnum = ClientBackpack:getItemCountInNormalPack(itemid)
    end
    if ownnum < v.itemnum * selectnum then
      isCanBuy = false
      break
    end
  end
  if #self.gCurCostList > 1 and self:isBuyItemSame() and isCanBuy then
    ownnum = ClientBackpack:getItemCountInNormalPack(self.gCurCostList[1].itemid)
    local num1 = self:getCurCostListNum(1)
    local num2 = self:getCurCostListNum(2)
    if ownnum < num1 * selectnum + num2 * selectnum then
      isCanBuy = false
    end
  end
  return isCanBuy
end

function NpcShopCtrl:NpcShopBuyFrameBuyBtn_OnClick()
  local pSucceed = false
  if self:checkIfCanBuySku(self.gSelectNum) then
    local curNpcShopInfo = self:GetNpcShopInfo()
    if not curNpcShopInfo then
      return
    end
    local skuinfo = curNpcShopInfo:getNpcShopSkuDef(self.gCurrentClickSkuId)
    if not skuinfo then
      return
    end
    self.gCurBuyItemNum = skuinfo.iOnceBuyNum * self.gSelectNum
    local itemid = skuinfo.iItemID
    local def = ItemDefCsv:getAutoUseForeignID(itemid)
    itemid = def and def.ID or 101
    local maxnum = ClientBackpack:enoughGridForItemMaxNum(itemid, self.gCurBuyItemNum)
    if 0 < maxnum then
      if maxnum < skuinfo.iOnceBuyNum * self.gSelectNum then
        self.gCurBuyItemNum = maxnum
      end
      CurMainPlayer:reqBuyNpcShopSku(curNpcShopInfo.iShopID, self.gCurrentClickSkuId, math.floor(self.gCurBuyItemNum / skuinfo.iOnceBuyNum))
      pSucceed = true
    else
      ShowGameTips(GetS(21733), 3)
    end
  else
    ShowGameTips(GetS(21723), 3)
  end
  local s2
  local index = 0
  for i, v in ipairs(self.gCurCostList) do
    local itemid = v.itemid
    local def = ItemDefCsv:getAutoUseForeignID(itemid)
    itemid = def and def.ID or 101
    if 0 == index then
      s2 = tostring(itemid)
    else
      s2 = "_" .. tostring(itemid)
    end
  end
  local mapId = G_GetFromMapid()
  standReportEvent("1011", "PROP_DETAILS", "PurchaseButton", "click", {
    cid = tostring(mapId),
    standby1 = tostring(self.gSelectNum),
    standby2 = s2
  })
  if pSucceed then
    standReportEvent("1011", "PROP_DETAILS", "PurchaseButton", "purchase_succeed", {
      cid = tostring(mapId),
      standby1 = tostring(self.gSelectNum),
      standby2 = s2
    })
  else
    standReportEvent("1011", "PROP_DETAILS", "PurchaseButton", "purchase_failed", {
      cid = tostring(mapId),
      standby1 = tostring(self.gSelectNum),
      standby2 = s2
    })
  end
end

function NpcShopCtrl:NpcShopBuyFrameMinusBtn_OnClick()
  if self.gSelectNum <= 1 then
    return
  end
  self.gSelectNum = self.gSelectNum - 1
  self:loadInfo(false)
end

function NpcShopCtrl:NpcShopBuyFramePlusBtn_OnClick()
  if self.gSelectNum >= self.gMaxNum then
    return
  end
  self.gSelectNum = self.gSelectNum + 1
  self:loadInfo(false)
end

function NpcShopCtrl:NpcShopBuyFrameMaxBtn_OnClick()
  self.gSelectNum = self.gMaxNum
  self:loadInfo(false)
end

function NpcShopCtrl:NpcShopBuyFrameADBtn_OnClick()
  local mapId = G_GetFromMapid()
  StatisticsAD("onclick", 109)
  standReportEvent("1011", "PROP_DETAILS", "AdPurchaseButton", "click", {
    cid = tostring(mapId),
    standby1 = 109
  })
  if GetClientInfo():getApiId() == 5 then
    ShowGameTips(GetS(100512), 3)
    return
  end
  local curNpcShopInfo = self:GetNpcShopInfo()
  if not curNpcShopInfo then
    return
  end
  local skuinfo = curNpcShopInfo:getNpcShopSkuDef(self.gCurrentClickSkuId)
  if not skuinfo then
    return
  end
  local isShowAD = false
  if skuinfo.iShowAD and skuinfo.iShowAD == 1 then
    isShowAD = true
  end
  if isShowAD and check_apiid_ver_conditions(ns_version.npcShopShowSwitch) and GetClientInfo():getApiId() ~= 110 then
  else
    return
  end
  if WatchADNetworkTips(OnReqWatchADNpcShop) then
    OnReqWatchADNpcShop(nil, nil)
  end
end

function NpcShopCtrl:NpcShopBuyFrameCloseBtn_OnClick()
  self.gIsNormalClose = true
  self.gCurrentClickSkuId = -1
  self:onBuyFrameClose()
end

function NpcShopCtrl:onBuyFrameClose()
  self.view.buyFrame:setVisible(false)
  self.gEndTime = 0
  if not self.gIsNormalClose then
    self:updateList()
  end
  self.gIsNormalClose = false
  local mapId = G_GetFromMapid()
  standReportEvent("1011", "PROP_DETAILS", "Close", "click", {
    cid = tostring(mapId)
  })
end

function NpcShopCtrl:NpcShopAdGetItem()
  local curNpcShopInfo = self:GetNpcShopInfo()
  if not curNpcShopInfo then
    self:onBuyFrameClose()
    return
  end
  local skuinfo = curNpcShopInfo:getNpcShopSkuDef(self.gCurrentClickSkuId)
  if not skuinfo then
    return
  end
  local isShowAD = false
  if skuinfo.iShowAD and skuinfo.iShowAD == 1 then
    isShowAD = true
  end
  if isShowAD and check_apiid_ver_conditions(ns_version.npcShopShowSwitch) and GetClientInfo():getApiId() ~= 110 then
  else
    self:onBuyFrameClose()
    return
  end
  local itemID = skuinfo.iItemID
  local itemNum = skuinfo.iOnceBuyNum * self.gSelectNum
  local itemDef = ItemDefCsv:getAutoUseForeignID(itemID)
  local mapId = 0
  local authorUin = 0
  local mapversion = 0
  if AccountManager:getMultiPlayer() == 0 or IsRoomOwner() then
    if CurMainPlayer and ClientCurGame and ClientCurGame:isInGame() then
      CurMainPlayer:gainItems(itemID, itemNum)
      if not itemDef then
        return
      end
      ShowGameTips(GetS(21732, itemDef.Name, itemNum), 3)
    end
    local wdesc = AccountManager:getCurWorldDesc()
    mapId = wdesc.fromowid
    authorUin = getFromOwid(wdesc.fromowid)
    mapversion = wdesc.shareVersion
    if wdesc.fromowid == 0 then
      mapId = wdesc.worldid
      authorUin = AccountManager:getUin()
    end
  else
    if CurMainPlayer and ClientCurGame and ClientCurGame:isInGame() then
      local playerid = CurMainPlayer and CurMainPlayer:getUin()
      DoSSTaskNpcShopGoodsGet(playerid, itemID)
      if not itemDef then
        return
      end
      ShowGameTips(GetS(21732, itemDef.Name, itemNum), 3)
    end
    mapId = DeveloperFromOwid
    authorUin = getFromOwid(mapId)
  end
  StatisticsAD("finish", 109, nil, authorUin, mapId, itemID)
  local finish_info = {
    map_Id = mapId,
    map_version = mapversion,
    item_Id = itemID,
    item_name = itemDef.Name,
    item_num = itemNum,
    auth_uin = authorUin
  }
  threadpool:work(function()
    AccountManager:ad_finish(109, finish_info)
  end)
  self:onBuyFrameClose()
end

function NpcShopCtrl:IsNpcShopBuyFrameShown()
  self.view.buyFrame:isVisible()
end
