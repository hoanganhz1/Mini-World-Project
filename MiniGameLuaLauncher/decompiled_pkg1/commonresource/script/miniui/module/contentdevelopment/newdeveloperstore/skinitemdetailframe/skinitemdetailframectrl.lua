local SkinItemDetailFrameCtrl = Class("SkinItemDetailFrameCtrl", ClassList.UIBaseCtrl)

function SkinItemDetailFrameCtrl:Create(param)
  return ClassList.SkinItemDetailFrameCtrl.new(param)
end

function SkinItemDetailFrameCtrl:Init(param)
  self.super:Init(param)
  self.define.SALE_TYPE = GetInst("NewDeveloperStoreSkinDataHelper").define.SALE_TYPE
  self.define.SALE_STRING = GetInst("NewDeveloperStoreSkinDataHelper").define.SALE_STRING
  self.define.CENSOR_STATE = GetInst("NewDeveloperStoreSkinDataHelper").define.CENSOR_STATE
  self.define.BUTTON_OWNED_STATE = {TEMP = 0, FOREVER = 1}
end

function SkinItemDetailFrameCtrl:Start()
  self.super:Start()
  self.view:InitView()
  g_LuaEvent:addEvent(ET.DEVELOPER_STORE_USE_SKIN_SUCC, handler(self, self.OnUseSkinSucc))
  g_LuaEvent:addEvent(ET.DEVELOPER_STORE_BUY_SKIN_SUCC, handler(self, self.OnBuySkinSucc))
end

function SkinItemDetailFrameCtrl:Refresh()
  self.super:Refresh()
  local param = self.model:GetIncomingParam()
  self.curSkinData = param.itemData
  self.view:RefreshView(param.itemData)
  if IsDeveloperStoreModePlay() then
    standReportEvent("6001", "PROP_AVATAT_DETAILS", "-", "view", {
      cid = GetMapIdAndUin() or 0
    })
  end
  local Acts_Icon = GetInst("NewDeveloperStoreSkinUIHelper").Acts_Icon
  self.view.widgets.listview_act:setNumItems(#Acts_Icon)
  self.view:ClickActItem(1)
end

function SkinItemDetailFrameCtrl:Reset()
  self.super:Reset()
end

function SkinItemDetailFrameCtrl:Remove()
  self.super:Reset()
  g_LuaEvent:removeEvent(ET.DEVELOPER_STORE_USE_SKIN_SUCC)
  g_LuaEvent:removeEvent(ET.DEVELOPER_STORE_BUY_SKIN_SUCC)
end

function SkinItemDetailFrameCtrl:FGUIHandleEvent(eventName)
end

function SkinItemDetailFrameCtrl:Btn_closeClick()
  GetInst("MiniUIManager"):CloseUI("SkinItemDetailFrameAutoGen")
end

function SkinItemDetailFrameCtrl:Listview_actClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local listview = tolua.cast(obj, "miniui.GList")
  local viewIndex = listview:getChildIndex(item) + 1
  local itemIndex = listview:childIndexToItemIndex(viewIndex)
  self.view:ClickActItem(itemIndex)
end

function SkinItemDetailFrameCtrl:Listview_actItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GComponent")
  self.view:UpdateActItem(item, idx + 1)
end

function SkinItemDetailFrameCtrl:Btn_buy_foreverClick()
  local itemData = self.curSkinData
  local id = itemData.product_id or ""
  local name = itemData.name or ""
  local costType = itemData.currency_type2_client or ""
  local needNum = itemData.prize2_ or ""
  if GetInst("NewDeveloperStoreSkinDataHelper"):IsOnDiscount(itemData) then
    needNum = itemData.prize_discount or ""
  end
  local standby1 = id .. "-" .. name .. "-" .. costType .. "-" .. needNum
  local standby2 = gOpenDeveloperStoreFrom
  local standby3 = GetInst("NewDeveloperStoreSkinDataHelper"):GetMyLeftMoneyReport(2)
  local reportParam = {
    cid = GetMapIdAndUin() or 0,
    standby1 = standby1,
    standby2 = standby2,
    standby3 = standby3
  }
  GetInst("NewDeveloperStoreSkinDataHelper"):BuySkin(self.curSkinData, true, function(statusCode)
    local event = "purchase_succeed"
    if statusCode ~= ErrorCode.OK then
      event = "purchase_failed"
    end
    
    local function runCall()
      reportParam.standby3 = GetInst("NewDeveloperStoreSkinDataHelper"):GetMyLeftMoneyReport(2)
      standReportEvent("6001", "PROP_AVATAT_DETAILS", "PurchaseButton", event, reportParam)
    end
    
    if event == "purchase_succeed" then
      threadpool:work(function()
        threadpool:wait(2)
        runCall()
      end)
    else
      runCall()
    end
  end)
  standReportEvent("6001", "PROP_AVATAT_DETAILS", "PurchaseButton", "click", reportParam)
end

function SkinItemDetailFrameCtrl:Btn_buy_tempClick()
  local itemData = self.curSkinData
  local id = itemData.product_id or ""
  local name = itemData.name or ""
  local costType = itemData.currency_type2_client or ""
  local needNum = itemData.prize2_ or ""
  if GetInst("NewDeveloperStoreSkinDataHelper"):IsOnDiscount(itemData) then
    needNum = itemData.prize_discount or ""
  end
  local standby1 = id .. "-" .. name .. "-" .. costType .. "-" .. needNum
  local standby2 = gOpenDeveloperStoreFrom
  local standby3 = GetInst("NewDeveloperStoreSkinDataHelper"):GetMyLeftMoneyReport(2)
  local reportParam = {
    cid = GetMapIdAndUin() or 0,
    standby1 = standby1,
    standby2 = standby2,
    standby3 = standby3
  }
  GetInst("NewDeveloperStoreSkinDataHelper"):BuySkin(self.curSkinData, false, function(statusCode)
    local event = "purchase_succeed"
    if statusCode ~= ErrorCode.OK then
      event = "purchase_failed"
    end
    
    local function runCall()
      reportParam.standby3 = GetInst("NewDeveloperStoreSkinDataHelper"):GetMyLeftMoneyReport(2)
      standReportEvent("6001", "PROP_AVATAT_DETAILS", "ByTheDayButton", event, reportParam)
    end
    
    if event == "purchase_succeed" then
      threadpool:work(function()
        threadpool:wait(2)
        runCall()
      end)
    else
      runCall()
    end
  end)
  standReportEvent("6001", "PROP_AVATAT_DETAILS", "ByTheDayButton", "click", reportParam)
end

function SkinItemDetailFrameCtrl:Btn_useClick()
  GetInst("NewDeveloperStoreSkinDataHelper"):UseSkin(AccountManager:getUin(), self.curSkinData)
  standReportEvent("6001", "PROP_AVATAT_DETAILS", "UseButton", "click", {
    cid = GetMapIdAndUin() or 0,
    standby1 = self.curSkinData and self.curSkinData.product_id
  })
end

function SkinItemDetailFrameCtrl:Btn_scaleMaxClick()
  GetInst("NewDeveloperStoreSkinUIHelper"):ScaleMaxClick(self.view.widgets.modelview)
end

function SkinItemDetailFrameCtrl:Btn_scaleMinClick()
  GetInst("NewDeveloperStoreSkinUIHelper"):ScaleMinClick(self.view.widgets.modelview)
end

function SkinItemDetailFrameCtrl:Model3DTouchBegin(obj, context)
  GetInst("NewDeveloperStoreSkinUIHelper"):Model3DTouchBegin(context, self.view.widgets.modelview)
  standReportEvent("6001", "PROP_AVATAT_DETAILS", "3Dpreview", "click", {
    cid = GetMapIdAndUin() or 0
  })
end

function SkinItemDetailFrameCtrl:Model3DTouchMove(obj, context)
  GetInst("NewDeveloperStoreSkinUIHelper"):Model3DTouchMove(context, self.view.widgets.modelview)
end

function SkinItemDetailFrameCtrl:OnUseSkinSucc()
  self.view:SetUseSkinSucc()
end

function SkinItemDetailFrameCtrl:OnBuySkinSucc()
  self.view:SetBuySkinSucc()
end

function SkinItemDetailFrameCtrl:SetWidgetVisible(nodeName, visible)
  self.view.widgets[nodeName]:setVisible(visible)
end
