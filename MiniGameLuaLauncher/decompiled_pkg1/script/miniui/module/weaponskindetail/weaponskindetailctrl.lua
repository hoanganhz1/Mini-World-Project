local weaponSkinDetailCtrl = Class("weaponSkinDetailCtrl", ClassList.UIBaseCtrl)

function weaponSkinDetailCtrl:Create(param)
  return ClassList.weaponSkinDetailCtrl.new(param)
end

function weaponSkinDetailCtrl:Init(param)
  self.super:Init(param)
  self.define.weaponDetailConf = {
    titleText = GetS(120244),
    useText = GetS(186),
    cancelText = GetS(970),
    experienceText = GetS(120204),
    effectText = GetS(120245),
    detailText = GetS(20298),
    handheldText = GetS(120288)
  }
  self.define.weaponTag = {
    default = 0,
    limit = 1,
    special = 2,
    hot = 3
  }
  self.define.featureMaxCount = 5
  self.define.featureColor = {
    [1] = {
      r = 83,
      g = 104,
      b = 107
    },
    [2] = {
      r = 83,
      g = 104,
      b = 107
    },
    [3] = {
      r = 250,
      g = 122,
      b = 15
    },
    [4] = {
      r = 250,
      g = 122,
      b = 15
    },
    [5] = {
      r = 250,
      g = 122,
      b = 15
    }
  }
  self.define.buyBtn = {foreverId = 3117, foreverId2 = 3598}
  self.define.dayStr = GetS(3118)
  self.define.foreverStr = GetS(611)
  self.define.buyTips1 = 3801
  self.define.lackBean = 4775
  self.define.lackCoin1 = 453
  self.define.lackCoin2 = 456
  self.define.lackProp = 609
  self.define.weaponDays = {
    1,
    3,
    7,
    30
  }
  self.define.buyWeaponSkinType = {
    oneDay = 1,
    threeDay = 2,
    sevenDay = 3,
    thirtyDay = 4,
    forever = 5
  }
  self.define.weaponCostName = {
    coin = GetS(74),
    bean = GetS(372)
  }
  self.define.weaponCostId = {coin = 10002, bean = 10000}
  self.define.iconPath = "ui/gunicons/%d.png"
  self.define.defaultIconPath = "ui/gunicons/weapon_default.png"
  self.define.costType = {coin = 1, prop = 2}
  self.define.coinType = {bean = 0, coin = 2}
  self.define.coinID = 10002
  self.define.beanID = 10000
  self.define.lackProp = 609
  self.define.jumpType = {
    fruit = 1,
    gacha = 2,
    gift = 3,
    lottery = 4,
    detail = 5
  }
  self.define.MessageBoxType = {
    8,
    17,
    15,
    16
  }
  self.define.weaponView = {
    yawAngle = 0,
    pitchAngle = 0,
    cameraX = 0,
    cameraY = 0,
    cameraZ = 0,
    rotateDir = "",
    viewAngle = 0,
    view_radius = 5000,
    start_pos = {x = 0, y = 0},
    cameraWidthFov = 30,
    cameraLookAt = {
      0,
      330,
      -2100,
      0,
      128,
      0
    },
    actorPosition = {
      0,
      0,
      0
    },
    actorRotateAngle = 155,
    actorScale = 1,
    actorScale1 = 1.8,
    actorPosition1 = {
      0,
      -100,
      0
    },
    actorRotateAngle1 = -30,
    shareBtnPos = {124, 525},
    friendGiftBtnPos = {124, 434}
  }
  self.define.useWeaponSuccess = 615
  self.define.cancelUseWeapon = 614
  self.define.enterType = {none = 0, playCenter = 1}
  self.define.defaultModelItemID = {
    [1] = 15000,
    [2] = 15005,
    [3] = 15004,
    [4] = 15002,
    [5] = 12005,
    [6] = 11015,
    [7] = 11005,
    [8] = 11024
  }
  self.define.weaponAnimID = {
    [1] = 100136,
    [2] = 100137,
    [3] = 100144,
    [4] = 100137,
    [5] = 100100,
    [6] = 100100,
    [7] = 100100,
    [8] = 100100
  }
end

function weaponSkinDetailCtrl:Start()
  self.super:Start()
  self.view:InitView()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.modelview, UIEventType_TouchBegin, function(obj, context)
    if self.modelviewTouchBegin then
      self:modelviewTouchBegin(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.modelview, UIEventType_TouchMove, function(obj, context)
    if self.modelviewTouchMove then
      self:modelviewTouchMove(obj, context)
    end
  end)
end

function weaponSkinDetailCtrl:Refresh()
  self.super:Refresh()
  self:registerScheduler()
  local param = self.model:GetIncomingParam()
  self.model:SetShowType(param.showType)
  self.view:UpdateShowType(param.showType)
  print("merci param ", param.weaponDef)
  self.model:SetWeaponDetail(param.weaponDef)
  self.view:ShowWeaponInfo(param.weaponDef)
  standReportEvent("22", "SHOP_GUN_DETA", "-", "view")
end

function weaponSkinDetailCtrl:Reset()
  self.super:Reset()
  self:unRegisterScheduler()
  self.view:DetachActorBody()
end

function weaponSkinDetailCtrl:FGUIHandleEvent(eventName)
end

function weaponSkinDetailCtrl:registerScheduler()
  self.schedHandler = GetInst("MiniUIScheduler"):regPrivate(self.rootNode, function()
    self.view:UpdataActorAngle()
  end, 0.05, -1, 0, false)
end

function weaponSkinDetailCtrl:unRegisterScheduler()
  if not self.schedHandler then
    return
  end
  GetInst("MiniUIScheduler"):unreg(self.schedHandler)
  self.schedHandler = nil
end

function weaponSkinDetailCtrl:Btn_closeClick()
  GetInst("MiniUIManager"):CloseUI("weaponSkinDetailAutoGen")
  self:ShowLastView(self.model:GetIncomingParam().enterType)
end

function weaponSkinDetailCtrl:ShowLastView(enterType)
  local viewName
  if enterType == self.define.enterType.playCenter then
    viewName = "PlayerExhibitionCenter"
  end
  if viewName == "PlayerExhibitionCenter" then
    getglobal("PlayerExhibitionCenter"):Show()
    ExhibitionLeftTabBtnTemplate_OnClick(t_ExhibitionCenter.define.tabDynamic)
  end
end

function weaponSkinDetailCtrl:Btn_cancelClick()
  local curWeaponDef = self.model:GetWeaponDetail()
  if curWeaponDef then
    self:UseWeapon(2, curWeaponDef)
  end
end

function weaponSkinDetailCtrl:Btn_useClick()
  local curWeaponDef = self.model:GetWeaponDetail()
  if curWeaponDef then
    standReportEvent("22", "SHOP_GUN_DETA", "UseButton", "click")
    self:UseWeapon(1, curWeaponDef)
  end
end

function weaponSkinDetailCtrl:UseWeapon(useType, curWeaponDef)
  if curWeaponDef then
    local function call_back()
      local weaponSkinTime = GetInst("ShopDataManager"):GetWeaponSkinTime(curWeaponDef.SkinID)
      
      self.view:ShowUseBtn(curWeaponDef, weaponSkinTime)
      if if_show_shop_weaponStyle() then
        if GetInst("UIManager"):GetCtrl("ShopWeapon") then
          GetInst("UIManager"):GetCtrl("ShopWeapon"):UpdateWeaponListView()
        end
      elseif GetInst("UIManager"):GetCtrl("ShopCustomSkinLib") then
        GetInst("UIManager"):GetCtrl("ShopCustomSkinLib"):UpdateWeaponListView()
      end
      if GetInst("MiniUIManager"):GetCtrl("main_weapon") then
        GetInst("MiniUIManager"):GetCtrl("main_weapon"):RefreshWeaponTypeList()
      end
      if useType == 2 then
        ShowGameTipsWithoutFilter(GetS(self.define.cancelUseWeapon))
      elseif useType == 1 then
        ShowGameTipsWithoutFilter(GetS(self.define.useWeaponSuccess, curWeaponDef.Name))
      end
    end
    
    GetInst("ShopService"):ReqUseWeaponSkin(useType, curWeaponDef.SkinID, curWeaponDef.EffectType, call_back)
  end
end

function weaponSkinDetailCtrl:Btn_shareClick()
  local param = self.model:GetIncomingParam()
  local weaponDef = param.weaponDef
  if param and weaponDef then
    standReportEvent("22", "SHOP_GUN_DETA", "ShareButton", "click")
    local skinid = weaponDef.SkinID or 0
    local desc = weaponDef.Desc or ""
    local name = weaponDef.Name or ""
    local quality = weaponDef.Level or 1
    local otherParam = {
      viewCfg = self.define.weaponView,
      defCfg = weaponDef
    }
    GetInst("UIManager"):GetCtrl("Shop"):PopShareView({
      shareType = "weapon",
      model = skinid,
      index = skinid,
      weaponDesc = desc,
      weaponName = name,
      weaponQuality = quality,
      weaponOther = otherParam
    })
  end
end

function weaponSkinDetailCtrl:Btn_detailClick()
  local curWeaponDef = self.model:GetWeaponDetail()
  if curWeaponDef then
    StoreMsgBox(9, curWeaponDef.BuyTips, GetS(120259), -4)
  end
end

function weaponSkinDetailCtrl:Btn_shopClick()
  local curWeaponDef = self.model:GetWeaponDetail()
  if curWeaponDef then
    GetInst("MiniUIManager"):CloseUI("weaponSkinDetailAutoGen")
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    ShopJumpTabView(shoptabDta.exclusive, 6, {subTabType = 17})
    if if_show_shop_weaponStyle() then
      GetInst("UIManager"):GetCtrl("ShopWeapon"):SelectWeaponBySkinID(curWeaponDef.SkinID)
    else
      GetInst("UIManager"):GetCtrl("ShopCustomSkinLib"):SelectWeaponBySkinID(curWeaponDef.SkinID)
    end
  end
end

function weaponSkinDetailCtrl:modelviewTouchBegin(obj, context)
  local viewUI = self.view:GetWeaponView()
  self.define.weaponView.yawAngle = viewUI:getCameraYaw()
  self.define.weaponView.pitchAngle = viewUI:getCameraPitch()
  local pos = viewUI:getCameraPosition()
  self.define.weaponView.cameraX, self.define.weaponView.cameraY, self.define.weaponView.cameraZ = pos.x, pos.y, pos.z
  self.define.weaponView.rotateDir = ""
  self.define.weaponView.start_pos = context:getInput():getPosition()
  context:captureTouch()
end

function weaponSkinDetailCtrl:modelviewTouchMove(obj, context)
  local cur_pos = context:getInput():getPosition()
  local viewUI = self.view:GetWeaponView()
  local deltaY = cur_pos.y - self.define.weaponView.start_pos.y
  local deltaX = cur_pos.x - self.define.weaponView.start_pos.x
  if self.define.weaponView.rotateDir == "" then
    if math.abs(deltaY) > math.abs(deltaX) then
      self.define.weaponView.rotateDir = "vertical"
    elseif math.abs(deltaY) < math.abs(deltaX) then
      self.define.weaponView.rotateDir = "horizontal"
    end
  end
  if self.define.weaponView.rotateDir == "horizontal" then
    local angleX = self.define.weaponView.yawAngle + deltaX
    viewUI:setRotateAngle(-angleX, 0)
  end
end

function weaponSkinDetailCtrl:ShowJumpMsgBox(weaponDef, hasNum, needNum, costId)
  local lackNum = needNum - hasNum
  local text = weaponDef.BuyTips
  local boxType = self.define.MessageBoxType[weaponDef.BuyTipsType] or 9
  
  local function callback(btnName)
    if btnName == "right" then
      if weaponDef.BuyTipsType == self.define.jumpType.fruit then
        global_jump_ui(6)
      elseif weaponDef.BuyTipsType == self.define.jumpType.gacha then
        global_jump_ui(32)
      elseif weaponDef.BuyTipsType == self.define.jumpType.gift then
        global_jump_ui(31)
      elseif weaponDef.BuyTipsType == self.define.jumpType.lottery then
        global_jump_ui(37)
      end
      GetInst("MiniUIManager"):CloseUI("weaponSkinDetailAutoGen")
    end
  end
  
  StoreMsgBox(boxType, text, GetS(self.define.lackProp), costId, lackNum, needNum, nil, callback)
end

function weaponSkinDetailCtrl:ShowBuyCoinMsgBox(weaponDef, hasNum, needNum)
  if weaponDef.CostID == self.define.coinType.bean then
    getglobal("BeanConvertFrame"):Show()
    ShowGameTips(GetS(self.define.lackBean))
  elseif weaponDef.CostID == self.define.coinType.coin then
    local lackNum = needNum - hasNum
    local cost, buyNum = GetPayRealCost(lackNum)
    local text = GetS(self.define.lackCoin1, cost, buyNum)
    
    local function callback(btnName, cost)
      if btnName == "right" then
        NotEnoughMiniCoinCharge(btnName, cost)
      end
    end
    
    StoreMsgBox(6, text, GetS(self.define.lackCoin2), -1, lackNum, weaponDef.Cost, nil, callback, cost)
  end
end

function weaponSkinDetailCtrl:ShowBuyWeaponMsgBox(weaponDef, costName, needNum, costId)
  local tips = ""
  if weaponDef.ExpireTimeType == self.define.buyWeaponSkinType.oneDay or weaponDef.ExpireTimeType == self.define.buyWeaponSkinType.threeDay or weaponDef.ExpireTimeType == self.define.buyWeaponSkinType.sevenDay or weaponDef.ExpireTimeType == self.define.buyWeaponSkinType.thirtyDay then
    local days = self.define.weaponDays[weaponDef.ExpireTimeType]
  elseif weaponDef.ExpireTimeType == self.define.buyWeaponSkinType.forever then
    tips = "  (" .. self.define.foreverStr .. ")  "
  end
  local weaponSkinName = weaponDef.Name .. tips
  local content = GetS(self.define.buyTips1, costName, needNum, weaponSkinName)
  
  local function callback(btnName)
    if btnName == "right" then
      local function call_back()
        self.view:ShowBuyBtn(weaponDef)
        
        local weaponSkinTime = GetInst("ShopDataManager"):GetWeaponSkinTime(weaponDef.SkinID)
        self.view:ShowExperience(weaponSkinTime)
        self:ShowWeaponModelAfterPurchase(weaponDef)
        self:UseWeapon(1, weaponDef)
        if if_show_shop_weaponStyle() then
          if GetInst("UIManager"):GetCtrl("ShopWeapon") then
            GetInst("UIManager"):GetCtrl("ShopWeapon"):UpdateWeaponDisplayInfo(weaponDef)
          end
        elseif GetInst("UIManager"):GetCtrl("ShopCustomSkinLib") then
          GetInst("UIManager"):GetCtrl("ShopCustomSkinLib"):UpdateWeaponDisplayInfo(weaponDef)
        end
      end
      
      local buytype = 0
      if weaponDef.CostType == self.define.costType.coin then
        buytype = 1
      elseif weaponDef.CostType == self.define.costType.prop then
        buytype = 2
      end
      GetInst("ShopService"):ReqBuyWeaponSkin(buytype, weaponDef.ShopID, weaponDef.SkinID, call_back)
    end
  end
  
  StoreMsgBox(5, content, GetS(3802), -4, needNum, needNum, costId, callback, nil)
end

function weaponSkinDetailCtrl:GetBuyWeaponData(weaponDef)
  local hasNum = 0
  local needNum = 0
  local costId = 0
  local costName = ""
  if weaponDef.CostType == self.define.costType.coin then
    needNum = weaponDef.Cost
    if weaponDef.CostID == self.define.coinType.bean then
      hasNum = AccountManager:getAccountData():getMiniBean()
      costName = self.define.weaponCostName.bean
      costId = self.define.weaponCostId.bean
    elseif weaponDef.CostID == self.define.coinType.coin then
      hasNum = AccountManager:getAccountData():getMiniCoin()
      costName = self.define.weaponCostName.coin
      costId = self.define.weaponCostId.coin
    end
  elseif weaponDef.CostType == self.define.costType.prop then
    needNum = weaponDef.Num
    hasNum = AccountManager:getAccountData():getAccountItemNum(weaponDef.ItemID)
    local itemDef = ItemDefCsv:get(weaponDef.ItemID)
    if itemDef == nil then
      return
    end
    costName = itemDef.Name
    costId = weaponDef.ItemID
  end
  return hasNum, needNum, costId, costName
end

function weaponSkinDetailCtrl:BuyWeapon(curWeaponDef)
  if curWeaponDef then
    standReportEvent("22", "SHOP_GUN_DETA", "BuyButton", "click")
    local hasNum = 0
    local needNum = 0
    local costId = 0
    local costName = ""
    hasNum, needNum, costId, costName = self:GetBuyWeaponData(curWeaponDef)
    print("merci hasNum ", hasNum, needNum, costId, costName)
    if hasNum >= needNum then
      self:ShowBuyWeaponMsgBox(curWeaponDef, costName, needNum, costId)
    elseif curWeaponDef.CostType == self.define.costType.coin then
      self:ShowBuyCoinMsgBox(curWeaponDef, hasNum, needNum)
    elseif curWeaponDef.CostType == self.define.costType.prop then
      self:ShowJumpMsgBox(curWeaponDef, hasNum, needNum, costId)
    end
  end
end

function weaponSkinDetailCtrl:GetBuyWeaponDef(index)
  local weaponDef = self.model:GetWeaponDetail()
  if weaponDef then
    local weaponSkinData = GetInst("ShopDataManager"):FindSameWeaponSkinData(weaponDef.SkinID)
    if next(weaponSkinData) then
      return weaponSkinData[index]
    end
  end
  return nil
end

function weaponSkinDetailCtrl:Btn_buy1Click()
  local weaponDef = self:GetBuyWeaponDef(1)
  if weaponDef then
    self:BuyWeapon(weaponDef)
  end
end

function weaponSkinDetailCtrl:Btn_buy2Click()
  local weaponDef = self:GetBuyWeaponDef(2)
  if weaponDef then
    self:BuyWeapon(weaponDef)
  end
end

function weaponSkinDetailCtrl:Btn_buy3Click()
  local weaponDef = self:GetBuyWeaponDef(3)
  if weaponDef then
    self:BuyWeapon(weaponDef)
  end
end

function weaponSkinDetailCtrl:ShowWeaponModelAfterPurchase(weaponDef)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/common_comp",
    "miniui/miniworld/UIEditor"
  })
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/c_shop"
  })
  GetInst("MiniUIManager"):OpenUI("weaponGain", "miniui/miniworld/weaponGain", "weaponGainAutoGen", {weaponDef = weaponDef})
end

function weaponSkinDetailCtrl:Btn_friendgiftClick()
  if not AccountSafetyCheck:ShowSafetyBindCheck() then
    ShowGameTipsWithoutFilter(GetS(30174))
    return
  end
  local weaponDef = self.model:GetWeaponDetail()
  if weaponDef then
    local data = {
      weaponDef = weaponDef,
      weaponView = self.define.weaponView
    }
    local weaponSkinTime = GetInst("ShopDataManager"):GetWeaponSkinTime(weaponDef.SkinID)
    GetInst("UIManager"):Open("ShopFriendGift", {
      Data = data,
      giftType = g_enum_comm.FriendGiftType.WEAPON_SKIN,
      frameType = 1,
      HideEditNum = true,
      HideWantTab = weaponSkinTime == -1
    })
  end
end
