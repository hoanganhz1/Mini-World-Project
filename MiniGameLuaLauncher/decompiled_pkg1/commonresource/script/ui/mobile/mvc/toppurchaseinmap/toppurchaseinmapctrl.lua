local TopPurchaseInMapCtrl = Class("TopPurchaseInMapCtrl", ClassList.UIBaseCtrl)

function TopPurchaseInMapCtrl:Create(param)
  return ClassList.TopPurchaseInMapCtrl.new(param)
end

function TopPurchaseInMapCtrl:Init(param)
  self.define.timeOut = 15
  self.define.itemIndex = 0
  self.define.intervalTime = 2
  self.define.lastFromOwid = 0
  if WorldMgr and WorldMgr.getFromWorldID then
    self.define.lastFromOwid = WorldMgr:getFromWorldID()
  end
  if not isGetDeveloperPropList(self.define.lastFromOwid) then
    LoadDeveloperPropList()
  end
end

function TopPurchaseInMapCtrl:Start()
  self.view.root:setUpdateTime(1)
end

function TopPurchaseInMapCtrl:Refresh()
  self.define.timeOut = 15
  local param = self.model:GetIncomingParam()
  if not isGetDeveloperPropList(self.define.lastFromOwid) then
    LoadDeveloperPropList()
  end
  if WorldMgr and WorldMgr.getFromWorldID then
    self.define.lastFromOwid = WorldMgr:getFromWorldID()
  end
  local propData
  if type(param.itemId) == "number" and param.itemId > 0 then
    self.define.itemIndex, propData = GetDeveloperStorePropByItemID(param.itemId)
  end
  local recommend = param.recommend
  self.view:RefreshUI(propData, recommend, param.fromid)
  self:StandReportEvent2("STORE_POPUP", "-", "view")
end

function TopPurchaseInMapCtrl:Reset()
end

function TopPurchaseInMapCtrl:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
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
  self:StandReportEvent2("STORE_POPUP", "Close", "click")
  GetInst("UIManager"):FadeOut(self.define.uiName, 0.3)
  self:StandReportEvent("FAST_PURCHASE_POPUP", "Close", "click")
end

function TopPurchaseInMapCtrl:DoClose()
  GetInst("UIManager"):FadeOut(self.define.uiName, 0.3)
end

function TopPurchaseInMapCtrl:ADBtnOnShow()
  self:StandReportEvent2("STORE_POPUP", "AdPurchaseButton", "view")
end

function TopPurchaseInMapCtrl:ADBtnClicked()
  if self:ClickIntervalTips() then
    return
  end
  if IsRoomOwner() or AccountManager:getMultiPlayer() == 0 then
    local mapId = 0
    local authorUin = 0
    local wdesc = AccountManager:getCurWorldDesc()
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
  self:StandReportEvent("FAST_PURCHASE_POPUP", "AdPurchaseButton", "click")
  self:StandReportEvent2("STORE_POPUP", "AdPurchaseButton", "click")
  threadpool:work(function()
    local param = {
      propId = self.define.itemIndex,
      isExtract = true,
      entryType = self:GetUIString()
    }
    DeveloperStoreItemOrder(param)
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
  self:DoClose()
end

function TopPurchaseInMapCtrl:OnUpdate()
  self.define.timeOut = self.define.timeOut - 1
  if self.define.timeOut <= 0 then
    self:DoClose()
  else
    self.view:SetTimeTxt(self.define.timeOut)
  end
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
  local param = self.model:GetIncomingParam()
  if type(param.itemId) == "number" and param.itemId > 0 then
    local idx, propDef = GetDeveloperStorePropByItemID(param.itemId)
    if propDef then
      local id = propDef.ItemID or ""
      local name = propDef.Name or ""
      local costType = propDef.CostType or ""
      local needNum = propDef.CostNum or ""
      local standby1 = id .. "-" .. name .. "-" .. costType .. "-" .. needNum
      local standby2 = gOpenDeveloperStoreFrom
      local standby3 = GetInst("NewDeveloperStoreSkinDataHelper"):GetMyLeftMoneyReport(2)
      local reportParam = {
        cid = G_GetFromMapid() or 0,
        standby1 = standby1,
        standby2 = standby2,
        standby3 = standby3
      }
      standReportEvent("6001", cID, oID, event, reportParam)
    end
  end
end
