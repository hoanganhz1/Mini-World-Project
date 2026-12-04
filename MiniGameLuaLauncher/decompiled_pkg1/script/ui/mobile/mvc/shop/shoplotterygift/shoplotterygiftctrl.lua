local ShopLotteryGiftCtrl = Class("ShopLotteryGiftCtrl", ClassList.UIBaseCtrl)

function ShopLotteryGiftCtrl:Create(param)
  return ClassList.ShopLotteryGiftCtrl.new(param)
end

function ShopLotteryGiftCtrl:Init(param)
  self.define.tagCfg = {
    {
      back = "label_information_green",
      text = GetS(41005)
    },
    {
      back = "label_share_download2",
      text = GetS(41006)
    },
    {
      back = "label_share_purple2",
      text = GetS(41007)
    },
    {
      back = "label_information_share",
      text = GetS(41008)
    },
    {
      back = "label_information_purple",
      text = GetS(71047)
    },
    {
      back = "label_information_download",
      text = GetS(71048)
    },
    {
      back = "label_information_red",
      text = GetS(71046)
    }
  }
end

function ShopLotteryGiftCtrl:Start()
end

function ShopLotteryGiftCtrl:Refresh()
  local incomingParam = self.model:GetIncomingParam()
  local awardItem = incomingParam.awardData or {}
  local reportData = ""
  local num = #awardItem
  for k, value in ipairs(awardItem) do
    if k == num then
      if value.id then
        reportData = reportData .. value.id
      end
    elseif value.id then
      reportData = reportData .. value.id .. ","
    end
  end
  self.model:SetLotteryAwardData(incomingParam.awardData)
  local count = self.model:GetLotteryAwardCount()
  self.view:RefreshList(count)
  standReportEvent("22", "SHOP_PREFERENCE_DRAWGIFT_REWARD", "-", "view", {standby1 = reportData})
  standReportEvent("22", "SHOP_PREFERENCE_DRAWGIFT_REWARD", "Sure", "view")
end

function ShopLotteryGiftCtrl:AwardConfirmBtnClicked()
  self.view:ShowShopLotteryGiftAwardView(false)
  standReportEvent("22", "SHOP_PREFERENCE_DRAWGIFT_REWARD", "Sure", "click")
  local incomingParam = self.model:GetIncomingParam()
  if incomingParam.callFunc then
    incomingParam.callFunc()
  end
  GetInst("UIManager"):Close("ShopLotteryGift")
end

function ShopLotteryGiftCtrl:ShopLotteryGiftAwardUpdateCell(tableView, index)
  local awardData = self.model:GetLotteryAwardData()
  return self.view:UpdateLotteryGiftAwardCell(awardData, index)
end

function ShopLotteryGiftCtrl:ShopLotteryGiftAwardCount()
  local count = self.model:GetLotteryAwardCount()
  return count
end

function ShopLotteryGiftCtrl:ShopLotteryGiftAwardCellSize(index)
  return 147 * index, 0, 105, 135
end

function ShopLotteryGiftCtrl:OnMouseEnter_PCShow()
  local itemID = this:GetClientUserData(0)
  if itemID then
    SetMTipsInfo(-1, this:GetName(), true, itemID)
  end
end

function ShopLotteryGiftCtrl:OnMouseLeave_PCShow()
  HideMTipsInfo()
end

function ShopLotteryGiftCtrl:ShowMobile_OnClick()
  local itemID = this:GetClientUserData(0)
  if itemID then
    local itemDef = DefMgr:getItemDef(itemID)
    if itemDef then
      UpdateTipsFrame(itemDef.Name, 1, itemID, 0, this:GetName())
    end
    selectCreateItemId = itemID
  end
end
