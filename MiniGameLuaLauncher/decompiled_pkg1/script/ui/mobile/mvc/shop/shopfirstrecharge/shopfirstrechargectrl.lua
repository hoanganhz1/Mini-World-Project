local ShopFirstRechargeCtrl = Class("ShopFirstRechargeCtrl", ClassList.UIBaseCtrl)

function ShopFirstRechargeCtrl:Create(param)
  return ClassList.ShopFirstRechargeCtrl.new(param)
end

function ShopFirstRechargeCtrl:Init(param)
  self.define.actorView = {
    actorComparePos1 = 170,
    actorComparePos2 = 410,
    actorComparePos3 = 30,
    actorCompareAngle = 360,
    cameraWidthFov = 30,
    cameraLookAt = {
      0,
      220,
      -1200,
      0,
      128,
      0
    },
    actorPosition = {
      0,
      0,
      -320
    },
    actorScale = 1.8,
    actorScale1 = 1.2,
    actorAngle = 330,
    actorBodyType = 3,
    actorBodyID = 4001
  }
  self.define.showtype = {
    awardCount = 4,
    first = {
      id = 0,
      itemColor = {
        195,
        242,
        255
      },
      texturePath = "ui/mobile/texture0/bigtex/img_bd_recharge_1.png",
      awardItemBg = "ui/mobile/texture0/bigtex/img_frame_recharge.png"
    },
    second = {
      id = 1,
      itemColor = {
        207,
        244,
        192
      },
      texturePath = "ui/mobile/texture0/bigtex/img_bd_recharge_2.png",
      awardItemBg = "ui/mobile/texture0/bigtex/img_frame_recharge_2.png"
    }
  }
  self.define.renewAmountlimit = 0
  self.define.renewAmountNum = 3
  self.define.buyItemTag = {
    default = 0,
    recommand = 1,
    discount = 2
  }
end

function ShopFirstRechargeCtrl:Start()
end

function ShopFirstRechargeCtrl:Refresh()
  GetInst("ShopService"):ReqFirstRechargeStatus(function(ret)
    if ret and ret.ret == ErrorCode.OK then
      local charge_status = {
        rechargeType = ret.type,
        first_charge_status = ret.first_charge_status,
        second_charge_status = ret.second_charge_status,
        amount = ret.amount,
        isShowRenew = true
      }
      newfirstrecharge_status = charge_status
      local showType, awardData, charge_status = self:GetAwardItme()
      self.model:SetShowType(showType)
      self.model:SetAwardData(awardData)
      self.view:ShowView(showType, awardData, charge_status)
    end
  end)
end

function ShopFirstRechargeCtrl:Reset()
end

function ShopFirstRechargeCtrl:GetAwardItme()
  local charge_status = newfirstrecharge_status or {}
  local awardData = {}
  local showType = charge_status.rechargeType or 0
  if charge_status.rechargeType == 0 and charge_status.first_charge_status == 2 then
    showType = 1
  end
  if showType == self.define.showtype.first.id then
    if ns_shop_config2.recharge_reward and ns_shop_config2.recharge_reward.first then
      awardData = ns_shop_config2.recharge_reward.first
    end
  elseif showType == self.define.showtype.second.id and ns_shop_config2.recharge_reward and ns_shop_config2.recharge_reward.second then
    awardData = ns_shop_config2.recharge_reward.second
  end
  if ns_shop_config2.recharge_reward and ns_shop_config2.recharge_reward.second and ns_shop_config2.recharge_reward.second.limit then
    self.define.renewAmountlimit = ns_shop_config2.recharge_reward.second.limit
  end
  return showType, awardData, charge_status
end

function ShopFirstRechargeCtrl:CloseBtn_OnClick()
  GetInst("UIManager"):Close(self.define.uiName)
  local showType = self.model:GetShowType()
  if showType == self.define.showtype.first.id then
    standReportEvent("9908", "FIRSTPAYREWARD_TOP", "Close", "click")
  elseif showType == self.define.showtype.second.id then
    standReportEvent("9909", "PAYREWARDAGAIN_TOP", "Close", "click")
  end
end

function ShopFirstRechargeCtrl:RotateBtnMouseDown()
  self.actorViewAngle = self.view:GetActorView():getRotateAngle()
end

function ShopFirstRechargeCtrl:RotateBtnMouseMove()
  local posX = self.view:GetActorView():getActorPosX()
  local posY = self.view:GetActorView():getActorPosY()
  local def = self.define.actorView
  if arg1 > posX - def.actorComparePos1 and arg1 < posX + def.actorComparePos1 and arg2 > posY - def.actorComparePos2 and arg2 < posY + def.actorComparePos3 then
    local angle = arg1 - arg3
    if angle > def.actorCompareAngle then
      angle = angle - def.actorCompareAngle
    end
    if angle < -def.actorCompareAngle then
      angle = angle + def.actorCompareAngle
    end
    angle = angle + self.actorViewAngle
    self.view:GetActorView():setRotateAngle(angle)
  end
end

function ShopFirstRechargeCtrl:OnMouseEnter_PCShow()
  local itemID = this:GetClientID()
  if itemID then
    SetMTipsInfo(-1, this:GetName(), true, itemID)
  end
end

function ShopFirstRechargeCtrl:OnMouseLeave_PCShow()
  HideMTipsInfo()
end

function ShopFirstRechargeCtrl:ShowMobile_OnClick()
  local itemID = this:GetClientID()
  if itemID then
    local itemDef = DefMgr:getItemDef(itemID)
    if itemDef then
      UpdateTipsFrame(itemDef.Name, 1, itemID, itemID, this:GetName())
    end
    selectCreateItemId = itemID
  end
end

function ShopFirstRechargeCtrl:GetAward_Onclick()
  local showType = self.model:GetShowType()
  GetInst("ShopService"):ReqGetrecharge_reward(showType, function(ret)
    ShowLoadLoopFrame2(false)
    if ret and ret.ret == ErrorCode.OK then
      local charge_status = {
        rechargeType = ret.type,
        first_charge_status = ret.first_charge_status,
        second_charge_status = ret.second_charge_status,
        amount = ret.amount,
        isShowRenew = false
      }
      newfirstrecharge_status = charge_status
      self.view:UpdateBtnStatus(showType, charge_status)
      MiniLobbyFrame_HideFirstRechargeBtn()
      local shopRechargeCtrl = GetInst("UIManager"):GetCtrl("ShopRecharge")
      if shopRechargeCtrl then
        shopRechargeCtrl:HideNewRecharge()
      end
      local reportdata, awardItems, showSkinData
      if showType == self.define.showtype.first.id then
        if ns_shop_config2.recharge_reward and ns_shop_config2.recharge_reward.first then
          awardItems = ns_shop_config2.recharge_reward.first.items
          showSkinData = ns_shop_config2.recharge_reward.first.ShowItem
        end
      elseif showType == self.define.showtype.second.id and ns_shop_config2.recharge_reward and ns_shop_config2.recharge_reward.second then
        awardItems = ns_shop_config2.recharge_reward.second.items
        showSkinData = ns_shop_config2.recharge_reward.second.ShowItem
      end
      if awardItems and type(awardItems) == "table" then
        local val = ""
        for key, value in pairs(awardItems) do
          val = val .. key .. ","
        end
        reportdata = val
      elseif type(awardItems) == "number" then
        reportdata = awardItems
      end
      if showSkinData ~= nil then
        if type(showSkinData) == "table" then
          GetInst("UIManager"):Open("ShopGain", {gainType = 4, id = showSkinData})
        elseif type(showSkinData) == "number" then
          GetInst("UIManager"):Open("ShopGain", {gainType = 3, id = showSkinData})
        end
      end
      if showType == self.define.showtype.first.id then
        standReportEvent("9908", "FIRSTPAYREWARD_TOP", "ReceiveReward", "click", {standby1 = reportdata})
      elseif showType == self.define.showtype.second.id then
        standReportEvent("9909", "PAYREWARDAGAIN_TOP", "ReceiveReward", "click", {standby1 = reportdata})
      end
    elseif not (ret and ret.ret) or not TipsByHttpTimeCheckError(ret.ret) then
      ShowGameTips(GetS(3402), 3)
    end
  end)
end

function ShopFirstRechargeCtrl:GetFirstRechargeMinCoin(minicoinList)
  local miniCoinTab
  local index = 0
  for k, j in pairs(minicoinList) do
    if j.Tag == self.define.buyItemTag.recommand or j.Tag == self.define.buyItemTag.discount or j.Tag == self.define.buyItemTag.default then
      if miniCoinTab == nil then
        miniCoinTab = j
        index = k
      end
      if j.Cost < miniCoinTab.Cost then
        miniCoinTab = j
        index = k
      end
    end
  end
  return index, miniCoinTab
end

function ShopFirstRechargeCtrl:Recharge_Onclick()
  local index = 0
  local showType = self.model:GetShowType()
  local charge_status = newfirstrecharge_status or {}
  if showType == self.define.showtype.first.id and charge_status.first_charge_status ~= 2 then
    local minicoinList, miniCoinTab
    if GetInst("UIManager"):GetCtrl("ShopRecharge") then
      minicoinList = GetInst("UIManager"):GetCtrl("ShopRecharge"):GetMiniCoinList()
    else
      GetInst("UIManager"):Open("ShopRecharge")
      GetInst("UIManager"):Close("ShopRecharge")
      minicoinList = GetInst("UIManager"):GetCtrl("ShopRecharge"):GetMiniCoinList()
    end
    index, miniCoinTab = self:GetFirstRechargeMinCoin(minicoinList)
    local apiId = GetClientInfo():getApiId()
    if apiId ~= 1 and not FunctionLimitCtrl:IsNormalBtnClick(FunctionType.PAY) then
      return
    end
    if index == 0 then
      return
    end
    if apiId == 5 then
      return
    end
    if 0 < index and GetInst("UIManager"):GetCtrl("ShopRecharge") then
      GetInst("UIManager"):GetCtrl("ShopRecharge"):BuyMiniCoin(index)
    end
    if miniCoinTab and miniCoinTab.Cost then
      standReportEvent("9908", "FIRSTPAYREWARD_TOP", "RechargeImmediately", "click", {
        standby1 = miniCoinTab.Num
      })
    end
  elseif showType == self.define.showtype.first.id and charge_status.first_charge_status == 2 or showType == self.define.showtype.second.id and charge_status.second_charge_status ~= 2 then
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    ShopJumpTabView(shoptabDta.recharge)
    GetInst("UIManager"):Close(self.define.uiName)
    standReportEvent("9909", "PAYREWARDAGAIN_TOP", "RechargeImmediately", "click")
  end
end
