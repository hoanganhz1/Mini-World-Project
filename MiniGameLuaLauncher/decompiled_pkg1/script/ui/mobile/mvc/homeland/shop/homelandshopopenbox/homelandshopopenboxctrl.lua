local HomelandShopOpenBoxCtrl = Class("HomelandShopOpenBoxCtrl", ClassList.UIBaseCtrl)

function HomelandShopOpenBoxCtrl:Create(param)
  return ClassList.HomelandShopOpenBoxCtrl.new(param)
end

function HomelandShopOpenBoxCtrl:Init(param)
  self.param = param
  self.define = {}
  self.define.uiName = string.gsub(self.className, "Ctrl", "")
  self.event = {}
end

function HomelandShopOpenBoxCtrl:Start()
  self.model:SetIncomingParam(self.param)
end

function HomelandShopOpenBoxCtrl:Refresh()
  self.view:Refresh(self.model:IsDrawPet(), self:GetBuyAgainData())
  self.view:SetRewardTypeDesc(self.model:IsDrawPet())
end

function HomelandShopOpenBoxCtrl:UpdateTips(times, AddUpNum, isPet)
  self.view:UpdateTips(times, AddUpNum, isPet)
end

function HomelandShopOpenBoxCtrl:Reset()
end

function HomelandShopOpenBoxCtrl:RegisterEvent(eventName)
end

function HomelandShopOpenBoxCtrl:UnRegisterEvent(eventName)
end

function HomelandShopOpenBoxCtrl:HandleEvent()
end

function HomelandShopOpenBoxCtrl:CloseBtn_OnClick()
  self:CloseShopOpenBox()
end

function HomelandShopOpenBoxCtrl:Next()
  self:OpenDetailPage()
end

function HomelandShopOpenBoxCtrl:OpenBoxBtn_OnClick()
  self.view:PlayBeginPage(self.model:GetByKey("BestQuality"))
  self:OpenDetailPage()
  self.model:SetCurResultPage(1)
end

function HomelandShopOpenBoxCtrl:OpenDetailPage()
  self.model:SetDetailList()
  self.view:ShowDetailPage()
  self.define.curShowIndex = 0
  self:Detail_OnClick()
  self.view:RotateDetailItem()
  local data = self.model:GetIncomingParam()
  local reward_str = ""
  for k, v in pairs(self.model:GetRewards()) do
    for key, value in pairs(v) do
      if 0 < #value then
        reward_str = reward_str .. value[1].ItemID .. "_" .. value[1].ItemNum .. ";"
      end
    end
  end
  reward_str = string.sub(reward_str, 1, -2)
  standReportEvent("615", data.viewData.name, "GetIitem", "view", {
    standby1 = tostring(data.viewData.id),
    standby2 = tostring(data.viewData.tag),
    standby3 = reward_str
  })
  standReportEvent("615", data.viewData.name, "Makesure", "view")
  standReportEvent("615", data.viewData.name, "OneMoreDraw", "view")
end

function HomelandShopOpenBoxCtrl:Detail_OnClick()
  print("HomelandShopOpenBoxCtrl:Detail_OnClick")
  self.define.curShowIndex = self.define.curShowIndex + 1
  if self.define.curShowIndex <= #self.model:GetDetailList() then
    self.view:SetDetailItem(self.model:GetDetailList()[self.define.curShowIndex])
  else
    self.view:ShowResultPage(self.model:GetRewards(), self.model:GetRewardNum())
  end
end

function HomelandShopOpenBoxCtrl:Jump_OnClick()
  self.view:ShowResultPage(self.model:GetRewards(), self.model:GetRewardNum())
end

function HomelandShopOpenBoxCtrl:ResultConfirm_OnClick()
  local data = self.model:GetIncomingParam()
  standReportEvent("615", data.viewData.name, "Makesure", "click")
  self:CloseShopOpenBox()
end

function HomelandShopOpenBoxCtrl:BuyBtn_OnClick()
  local data = self.model:GetIncomingParam()
  standReportEvent("615", data.viewData.name, "OneMoreDraw", "click")
  self:CloseShopOpenBox()
  local buyData, idx = self:GetBuyAgainData()
  if buyData then
    local ctrl
    if self.model:IsDrawPet() then
      ctrl = GetInst("UIManager"):GetCtrl("HomelandShopPet")
    elseif self.model:IsDunHuang() then
      ctrl = GetInst("UIManager"):GetCtrl("HomelandShopDunHuang")
    else
      ctrl = GetInst("UIManager"):GetCtrl("HomelandShopSeriesFurniture")
    end
    if ctrl and ctrl.BuyBtn_OnClick then
      ctrl:BuyBtn_OnClick(idx)
    end
  end
end

function HomelandShopOpenBoxCtrl:CloseShopOpenBox()
  self.view:ResetPages()
  GetInst("UIManager"):Close("HomelandShopOpenBox")
end

function HomelandShopOpenBoxCtrl:ShowItemInfo(tag)
  if tag == 1 then
    local cellIndex = this:GetClientID()
    local posX = this:GetLeft()
    if 520 < posX then
      posX = posX - 500
    else
      posX = posX + 120
    end
    local posY = this:GetTop()
    if 290 < posY then
      posY = posY - 280
    else
      posY = posY + 120
    end
    self.view:OpenItemInfo(cellIndex, posX, posY)
  else
    self.view:CloseItemInfo()
  end
end

function HomelandShopOpenBoxCtrl:ResultPageBtn_OnClick(pageNum)
  if self.model:GetCurResultPage() ~= pageNum then
    self.model:SetCurResultPage(pageNum)
    self.view:SelectResultPage(self.model:GetRewardNum(), pageNum)
  end
end

function HomelandShopOpenBoxCtrl:GetBuyAgainData()
  local showData, curSelectIdx, ctrl
  if self.model:IsDrawPet() then
    ctrl = GetInst("UIManager"):GetCtrl("HomelandShopPet")
  elseif self.model:IsDunHuang() then
    ctrl = GetInst("UIManager"):GetCtrl("HomelandShopDunHuang")
  else
    ctrl = GetInst("UIManager"):GetCtrl("HomelandShopSeriesFurniture")
  end
  if ctrl then
    local data = ctrl.model:GetByKey("curShowDetailData") or {}
    local idx = ctrl.curClickIdx
    curSelectIdx = idx
    if data and idx then
      local btnAginData = data
      showData = {
        buyNum = btnAginData["Seat" .. idx .. "_BuyNum"],
        costId = btnAginData["Seat" .. idx .. "_ItemID"],
        costNum = btnAginData["Seat" .. idx .. "_CostNum"],
        costType = btnAginData["Seat" .. idx .. "_CostType"]
      }
    end
  end
  return showData, curSelectIdx
end
