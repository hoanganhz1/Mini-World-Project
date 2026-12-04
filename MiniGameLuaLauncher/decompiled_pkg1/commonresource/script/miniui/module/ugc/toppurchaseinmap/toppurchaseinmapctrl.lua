local TopPurchaseInMapCtrl = Class("TopPurchaseInMapCtrl", ClassList.UIBaseCtrl)

function TopPurchaseInMapCtrl:Create(param)
  return ClassList.TopPurchaseInMapCtrl.new(param)
end

function TopPurchaseInMapCtrl:Init(param)
  self.define.timeOut = 15
  self.define.itemIndex = 0
  self.define.intervalTime = 2
  self.define.lastFromOwid = 0
  self.define.itemType = 0
  self.define.isStudio = false
  self.define.goodsNum = 0
  if WorldMgr and WorldMgr.getFromWorldID then
    self.define.lastFromOwid = WorldMgr:getFromWorldID()
  end
  if not isGetDeveloperPropList(self.define.lastFromOwid) then
    LoadDeveloperPropList()
  end
end

function TopPurchaseInMapCtrl:Start()
end

function TopPurchaseInMapCtrl:ResetGoodInfo(param)
  self.model:SetIncomingParam(param)
  self:Refresh()
end

function TopPurchaseInMapCtrl:Refresh()
  self.define.timeOut = 15
  local param = self.model:GetIncomingParam()
  if param.itemId then
    if not isGetDeveloperPropList(self.define.lastFromOwid) then
      LoadDeveloperPropList()
    end
  elseif param.skin then
  elseif not (param.product_id >= 530001) or param.product_id <= 540000 then
  end
  if WorldMgr and WorldMgr.getFromWorldID then
    self.define.lastFromOwid = WorldMgr:getFromWorldID()
  end
  local propData
  if type(param.itemId) == "number" and param.itemId > 0 then
    self.define.itemType = 0
    self.define.itemIndex = param.itemId
    propData = GetInst("DevelopStoreDataManager"):GetDeveloperStoreSkuByItemId(param.itemId)
  elseif type(param.skin) == "string" and param.skin ~= "" then
    self.define.itemType = 1
    propData = GetInst("NewDeveloperStoreSkinDataHelper"):GetSkininfoBymodelID(param.skin)
    self.define.itemIndex = param.skin
  elseif type(param.product_id) == "number" and param.product_id >= 530001 and param.product_id <= 540000 then
    self.define.itemType = 2
    propData = GetInst("NewDeveloperStoreSkinDataHelper"):GetStudioProductInfoByID(param.product_id)
    MiniLog("Studio TopPurchaseInMapCtrl Refresh..itemType=2...propData=", TableToStr(propData))
    self.define.itemIndex = param.product_id
    if param.isStudio ~= nil and param.goodsNum ~= nil then
      self.define.isStudio = param.isStudio
      self.define.goodsNum = param.goodsNum
      propData.isStudio = param.isStudio
      propData.goodsNum = param.goodsNum
    end
  end
  local recommend = param.recommend
  if not self:CheckItemIsValid(propData) then
    self:DoClose()
    if type(param.itemId) == "number" and param.itemId > 0 then
      self:StandReportEvent("FAST_PURCHASE_POPUP", "Close", "click")
      self:StandReportEvent2("STORE_POPUP", "-", "view")
    elseif type(param.skin) == "string" and param.skin ~= "" then
      self:StandReportEvent2("STORE_POPUP_AVATAT", "Close", "click")
    elseif type(param.product_id) == "number" and param.product_id >= 530001 and param.product_id <= 540000 then
      self:StandReportEvent2("STORE_POPUP_AVATAT", "Close", "click")
      authorUin = AccountManager:getUin()
      StudioBuyStudioGoodResultEmit(1003, "Goods query failed!", param.product_id, authorUin, param.goodsNum)
    end
    return
  end
  self.view:RefreshUI(propData, recommend, param.fromid)
  self:RegisterTimeUpdate()
  if type(param.itemId) == "number" and param.itemId > 0 then
    self:StandReportEvent2("STORE_POPUP", "-", "view")
  elseif type(param.skin) == "string" and param.skin ~= "" then
    self:StandReportEvent2("STORE_POPUP_AVATAT", "-", "view")
  end
  if self.view.m_adBtn:isVisible() then
    self:StandReportEvent2("STORE_POPUP", "AdPurchaseButton", "view")
  end
end

function TopPurchaseInMapCtrl:Reset()
  self:UnRegisterTimeUpdate()
  self.view:SetControllerIndex(0)
end

function TopPurchaseInMapCtrl:ClickIntervalTips()
  if self.m_lastClickTime == nil then
    self.m_lastClickTime = 0
  end
  local nowTime = AccountManager:getSvrTime()
  local time = nowTime - self.m_lastClickTime
  if time < self.define.intervalTime then
    local leftTime = self.define.intervalTime - time
    ShowGameTips(GetS(16350, leftTime))
    return true
  end
  self.m_lastClickTime = nowTime
  return false
end

function TopPurchaseInMapCtrl:CloseBtnClicked()
  self:DoClose()
  self:StandReportEvent2("STORE_POPUP", "Close", "click")
  self:StandReportEvent("FAST_PURCHASE_POPUP", "Close", "click")
  if self.define.itemType == 2 then
    authorUin = AccountManager:getUin()
    local param = self.model:GetIncomingParam()
    StudioBuyStudioGoodResultEmit(1002, "User cancels purchase!", param.product_id, authorUin, param.goodsNum)
  end
end

function TopPurchaseInMapCtrl:DoClose()
  GetInst("MiniUIManager"):CloseUI("TopPurchaseInMapAutoGen")
end

function TopPurchaseInMapCtrl:CheckItemIsValid(itemData)
  if not itemData then
    return false
  end
  if itemData.modelInfo and itemData.modelInfo.modelID then
    if itemData.state == 0 then
      return false
    end
    local saleType, leftday = GetInst("NewDeveloperStoreSkinDataHelper"):GetTimeLimitProductLeftTime(itemData)
    if saleType == 6 then
      return 0 < leftday
    end
  else
    if itemData.Updown == 0 then
      return false
    end
    if itemData.Tag == g_DeveloperConfig.Developer.TagType.Timelimit then
      itemData.PropCurTime = itemData.LimitEnd - utils.ts2day(getServerNow())
      if 0 >= itemData.PropCurTime then
        return false
      end
    end
  end
  return true
end

function TopPurchaseInMapCtrl:ADBtnClicked()
  if self:ClickIntervalTips() then
    return
  end
  if IsRoomOwner() or AccountManager:getMultiPlayer() == 0 then
    local mapId = 0
    local authorUin = 0
    local wdesc = AccountManager:getCurWorldDesc()
    if wdesc then
      mapId = wdesc.fromowid
      authorUin = getFromOwid(wdesc.fromowid)
      if wdesc.fromowid == 0 then
        mapId = wdesc.worldid
        authorUin = AccountManager:getUin()
      end
      if mapId ~= 0 and authorUin ~= 0 then
        local param = self.model:GetIncomingParam()
        if param.itemId and 0 < param.itemId then
          setCurItemSimpleInfos(authorUin, mapId, param.itemId)
        end
      end
    end
  end
  self:StandReportEvent("FAST_PURCHASE_POPUP", "AdPurchaseButton", "click")
  self:StandReportEvent2("STORE_POPUP", "AdPurchaseButton", "click")
  threadpool:work(function()
    local param = {
      propId = self.define.itemIndex,
      isExtract = true,
      entryType = self:GetUIString()
    }
    DeveloperStoreItemOrder(false, true, param)
  end)
  self:DoClose()
end

function TopPurchaseInMapCtrl:MiniPointBtnClicked()
  if self:ClickIntervalTips() then
    return
  end
  self:StandReportEvent2("STORE_POPUP", "PurchaseButton", "click")
  threadpool:work(function()
    local param = {
      propId = self.define.itemIndex,
      tid = 3,
      isExtract = true,
      entryType = self:GetUIString()
    }
    DeveloperStoreBuyItemFrameBuyBtn(false, param)
  end)
  self:DoClose()
end

function TopPurchaseInMapCtrl:BuyBtnClicked()
  if self:ClickIntervalTips() then
    return
  end
  if self.define.itemType == 2 then
    local propData = GetInst("NewDeveloperStoreSkinDataHelper"):GetStudioProductInfoByID(self.define.itemIndex)
    propData.isStudio = self.define.isStudio
    propData.goodsNum = self.define.goodsNum
    self:StandReportEvent2("STORE_POPUP_AVATAT", "PurchaseButton", "Click")
    GetInst("NewDeveloperStoreSkinDataHelper"):BuyStudioProduct(propData, true, function(ret)
      local event = "purchase_succeed"
      if ret ~= ErrorCode.OK then
        event = "purchase_failed"
      end
      self:StandReportEvent2("STORE_POPUP_AVATAT", "PurchaseButton", event)
    end)
  else
    local propData = GetInst("NewDeveloperStoreSkinDataHelper"):GetSkininfoBymodelID(self.define.itemIndex)
    if propData then
      self:StandReportEvent2("STORE_POPUP_AVATAT", "PurchaseButton", "Click")
      GetInst("NewDeveloperStoreSkinDataHelper"):BuySkin(propData, true, function(ret)
        local event = "purchase_succeed"
        if ret ~= ErrorCode.OK then
          event = "purchase_failed"
        end
        self:StandReportEvent2("STORE_POPUP_AVATAT", "PurchaseButton", event)
      end)
    else
      self:StandReportEvent("FAST_PURCHASE_POPUP", "PurchaseButton", "click")
      self:StandReportEvent2("STORE_POPUP", "PurchaseButton", "click")
      threadpool:work(function()
        local param = {
          propId = self.define.itemIndex,
          tid = 2,
          isExtract = true,
          entryType = self:GetUIString()
        }
        DeveloperStoreBuyItemFrameBuyBtn(false, param)
      end)
    end
  end
  self:DoClose()
end

function TopPurchaseInMapCtrl:BuyTmpBtnClicked()
  if self:ClickIntervalTips() then
    return
  end
  local propData = GetInst("NewDeveloperStoreSkinDataHelper"):GetSkininfoBymodelID(self.define.itemIndex)
  if propData then
    self:StandReportEvent2("STORE_POPUP_AVATAT", "ByTheDayButton", "Click")
    GetInst("NewDeveloperStoreSkinDataHelper"):BuySkin(propData, false, function(ret)
      local event = "purchase_succeed"
      if ret ~= ErrorCode.OK then
        event = "purchase_failed"
      end
      self:StandReportEvent2("STORE_POPUP_AVATAT", "ByTheDayButton", event)
    end)
  end
  self:DoClose()
end

function TopPurchaseInMapCtrl:UnRegisterTimeUpdate()
  if self.timeUpdateHandle then
    GetInst("MiniUIScheduler"):unreg(self.timeUpdateHandle)
    self.timeUpdateHandle = nil
  end
end

function TopPurchaseInMapCtrl:RegisterTimeUpdate()
  self:UnRegisterTimeUpdate()
  self.define.timeOut = 15
  self.timeUpdateHandle = GetInst("MiniUIScheduler"):regPrivate(self.view.root, function()
    self.define.timeOut = self.define.timeOut - 1
    if self.define.timeOut <= 0 then
      self.define.timeOut = 15
      self:UnRegisterTimeUpdate()
      self:DoClose()
      if self.define.itemType == 2 then
        authorUin = AccountManager:getUin()
        local param = self.model:GetIncomingParam()
        StudioBuyStudioGoodResultEmit(1002, "User cancels purchase!", param.product_id, authorUin, param.goodsNum)
      end
    else
      self.view:SetTimeTxt(self.define.timeOut)
    end
  end, 1, self.define.timeOut, 0, false)
end

function TopPurchaseInMapCtrl:StandReportEvent(cID, oID, event)
  local sceneID = ""
  if IsRoomOwner() or AccountManager:getMultiPlayer() == 0 then
    sceneID = "1003"
  else
    sceneID = "1001"
  end
  local eventTb = {}
  local param = self.model:GetIncomingParam()
  if param and param.fromid then
    eventTb.standby1 = param.fromid
  end
  eventTb.cid = tostring(G_GetFromMapid())
  eventTb.standby3 = 101
  standReportEvent(sceneID, cID, oID, event, eventTb)
end

function TopPurchaseInMapCtrl:GetUIString()
  local uistr = "TopPurchaseInMap"
  if IsRoomOwner() or AccountManager:getMultiPlayer() == 0 then
    uistr = "TopPurchaseInMap"
  else
    uistr = "TopPurchaseInMapOnline"
  end
  return uistr
end

function TopPurchaseInMapCtrl:StandReportEvent2(cID, oID, event)
  local id = ""
  local name = ""
  local costType = ""
  local needNum = ""
  local param = self.model:GetIncomingParam()
  if type(param.itemId) == "number" and param.itemId > 0 then
    local idx, propDef = GetDeveloperStorePropByItemID(param.itemId)
    if propDef then
      id = propDef.ItemID or ""
      name = propDef.Name or ""
      costType = propDef.CostType or ""
      needNum = propDef.CostNum or ""
    end
  elseif type(param.skin) == "string" and param.skin ~= "" then
    local propData = GetInst("NewDeveloperStoreSkinDataHelper"):GetSkininfoBymodelID(param.skin)
    if propData then
      local itemData = propData
      id = itemData.product_id or ""
      name = itemData.name or ""
      costType = itemData.currency_type2_client or ""
      needNum = itemData.prize2_ or ""
      if GetInst("NewDeveloperStoreSkinDataHelper"):IsOnDiscount(itemData) then
        needNum = itemData.prize_discount or ""
      end
    end
  end
  
  local function runCall()
    local standby1 = id .. "-" .. name .. "-" .. costType .. "-" .. needNum
    local standby2 = gOpenDeveloperStoreFrom
    local standby3 = GetInst("NewDeveloperStoreSkinDataHelper"):GetMyLeftMoneyReport(2)
    local reportParam = {
      cid = GetMapIdAndUin() or 0,
      standby1 = standby1,
      standby2 = standby2,
      standby3 = standby3
    }
    standReportEvent("6001", cID, oID, event, reportParam)
  end
  
  if event == "purchase_succeed" then
    threadpool:work(function()
      threadpool:wait(2)
      runCall()
    end)
  else
    runCall()
  end
end

function TopPurchaseInMapCtrl:OnPressedN()
  if not tolua.isnull(self.view.m_adBtn) and self.view.m_adBtn:isVisible() then
    self:ADBtnClicked()
  end
  if not tolua.isnull(self.view.m_miniPointBtn) and self.view.m_miniPointBtn:isVisible() then
    self:MiniPointBtnClicked()
  end
end

function TopPurchaseInMapCtrl:OnPressedY()
  if not tolua.isnull(self.view.m_buyBtn) and self.view.m_buyBtn:isVisible() then
    local param = self.model:GetIncomingParam()
    if param and param.skin then
      return
    end
    self:BuyBtnClicked()
  end
end
