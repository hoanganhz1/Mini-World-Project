local ShopWeaponCtrl = Class("ShopWeaponCtrl", ClassList.UIBaseCtrl)

function ShopWeaponCtrl:Create(param)
  return ClassList.ShopWeaponCtrl.new(param)
end

function ShopWeaponCtrl:Init(param)
  self.define.tabType = {
    none = 0,
    weaponSkinLib = 1,
    ownedWeaponSkinLib = 2
  }
  self.define.tabs = {
    {
      index = 1,
      nameID = 120201,
      nColor = {
        191,
        228,
        227
      },
      cColor = {
        76,
        76,
        76
      }
    },
    {
      index = 2,
      nameID = 8008,
      nColor = {
        191,
        228,
        227
      },
      cColor = {
        76,
        76,
        76
      }
    }
  }
  self.define.weapon = {
    weaponTypes = {
      {
        index = 1,
        weaponType = 10,
        nameID = 9277,
        icon = "icon_custom_all.png"
      },
      {
        index = 2,
        weaponType = 2,
        nameID = 4576,
        icon = "icon_custom_gun_s.png"
      },
      {
        index = 3,
        weaponType = 3,
        nameID = 4578,
        icon = "icon_custom_gun_hm.png"
      },
      {
        index = 4,
        weaponType = 4,
        nameID = 4577,
        icon = "icon_custom_gun_sn.png"
      },
      {
        index = 5,
        weaponType = 1,
        nameID = 4575,
        icon = "icon_custom_pistol.png"
      },
      {
        index = 6,
        weaponType = 5,
        nameID = 120233,
        icon = "icon_custom_knife.png"
      },
      {
        index = 7,
        weaponType = 6,
        nameID = 120284,
        icon = "icon_custom_gun_ld.png"
      },
      {
        index = 8,
        weaponType = 7,
        nameID = 120285,
        icon = "icon_custom_gun_ft.png"
      },
      {
        index = 9,
        weaponType = 8,
        nameID = 120286,
        icon = "icon_custom_gun_tc.png"
      }
    },
    offsetX = -15,
    offsetY = 12,
    tabHeight = 68
  }
  self.define.weaponSort = {
    text = {
      [1] = GetS(30031),
      [2] = GetS(30032),
      [3] = GetS(30033),
      [4] = GetS(30034)
    },
    iconPath = "ui/gunicons/%d.png",
    defaultIconPath = "ui/gunicons/weapon_default.png",
    sortBase1 = 1000000,
    sortBase2 = 10000,
    costType = {coin = 1, prop = 2},
    coinType = {bean = 0, coin = 2},
    sortType = {
      default = 1,
      time = 2,
      priceDrop = 3,
      priceRise = 4
    }
  }
  self.define.searchWeaponType = 11
  self.define.dayTimeBase = 86400
  self.define.leftDayTips = 9009
  self.define.specialPriceTips = 950
  self.define.hotSaleTips = 9285
  self.define.weaponTag = {
    default = 0,
    limit = 1,
    special = 2,
    hot = 3
  }
  self.define.weaponListView = {
    width = 450,
    height = 543,
    cellCountOfRow = 3,
    startOffsetX = 5,
    offsetX = 147,
    offsetY = 10,
    cellWidth = 132,
    cellHeight = 180
  }
  self.define.ownedWeaponListView = {
    cellCountOfRow = 5,
    offsetX = 15,
    offsetY = 10,
    cellWidth = 170,
    cellHeight = 230
  }
  self.define.curWeaponIndex = 0
  self.define.dayStr = GetS(3118)
  self.define.foreverStr = GetS(611)
  self.define.buyTips1 = 3801
  self.define.lackBean = 4775
  self.define.lackCoin1 = 453
  self.define.lackCoin2 = 456
  self.define.lackProp = 609
  self.define.buyWeaponSkinType = {
    oneDay = 1,
    threeDay = 2,
    sevenDay = 3,
    thirtyDay = 4,
    forever = 5
  }
  self.define.weaponDays = {
    1,
    3,
    7,
    30
  }
  self.define.weaponCostName = {
    coin = GetS(74),
    bean = GetS(372)
  }
  self.define.weaponCostId = {coin = 10002, bean = 10000}
  self.define.MessageBoxType = {
    8,
    17,
    15,
    16
  }
  self.define.jumpType = {
    fruit = 1,
    gacha = 2,
    gift = 3,
    lottery = 4,
    detail = 5
  }
  self.define.weaponCellBg = {
    "img_icon_custom",
    "img_icon_custom_zs",
    "img_icon_custom_hs",
    "img_icon_custom_cs"
  }
  self.define.weaponTitleID = 120273
  self.define.useWeaponSuccess = 615
  self.define.cancelUseWeapon = 614
  self.define.weaponView = {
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
      400
    },
    actorRotateAngle = 155,
    actorScale = 1,
    actorComparePos1 = 170,
    actorComparePos2 = 410,
    actorComparePos3 = 30,
    actorCompareAngle = 360
  }
  self.define.weaponSkinSwitchOpenTip = 120248
  self.define.weaponSkinSwitchCloseTip = 120247
  self.define.autoRotate = true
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
  self.define.ShopServiceInst = GetInst("ShopService")
  self.define.weaponUseType = {
    [1] = 120276,
    [2] = 120277,
    [3] = 120279,
    [4] = 120278,
    [5] = 120280,
    [6] = 120281,
    [7] = 120282,
    [8] = 120283
  }
end

function ShopWeaponCtrl:Start()
  self.view.actorRoleRotateBtn:setUpdateTime(0.02)
end

function ShopWeaponCtrl:Refresh()
  self.model:OrganizeSkinWeaponDefs()
  local curWeaponSortType = self.model:GetCurWeaponSortType()
  self.view:SetWeaponSortText(curWeaponSortType)
  standReportEvent("22", "SHOP_GUN_SORT", "-", "view")
  self.model:OrganizeOwnedWeaponInfo()
  local incomingParam = self.model:GetIncomingParam()
  local tabType = self.model:GetCurTabType()
  if incomingParam and incomingParam.tabType then
    tabType = incomingParam.tabType
  end
  self:ChangeTab(tabType)
  self:CheckWeaponResIsLoading()
end

function ShopWeaponCtrl:Reset()
end

function ShopWeaponCtrl:ClearCache()
  self.model:ClearTabOpenList()
  self.model:SetCurTabType(self.define.tabType.weaponSkinLib)
  self.model:SetCurWeaponType(self.define.weapon.weaponTypes[1].weaponType)
  self.view:DetachWeaponModle()
end

function ShopWeaponCtrl:Show()
  self:CheckWeaponResIsLoading()
  local weaponDef = self.model:GetCurSelectWeapon()
  if weaponDef then
    self.view:ShowWeaponModel(weaponDef)
  end
end

function ShopWeaponCtrl:Hide()
end

function ShopWeaponCtrl:CheckWeaponResIsLoading()
  local isFinish = self.define.ShopServiceInst:IsFinishDownLoadWeaponRes()
  if isFinish then
    self.view:ShowWeaponResLoading(false)
  else
    self.view:ShowWeaponResLoading(true)
  end
end

function ShopWeaponCtrl:TabBtnClicked(tab)
  local tabType = tab or this:GetClientID()
  local curTabType = self.model:GetCurTabType()
  if tabType ~= curTabType then
    self:ChangeTab(tabType)
  end
  self:RefreshShowEmptyTips()
end

function ShopWeaponCtrl:ChangeTab(tabType)
  local tabOpenList = self.model:GetTabOpenList()
  self.view:HidePage(self.define.tabType.weaponSkinLib)
  self.view:HidePage(self.define.tabType.ownedWeaponSkinLib)
  self.model:SetCurTabType(tabType)
  self.view:UpdateTab(tabType)
  if tabType ~= self.define.tabType.none then
    if not tabOpenList[tabType] then
      self.view:InitPage(tabType)
      self.view:ShowPage(tabType)
      self.model:AddTabToOpenList(tabType)
      if tabType == self.define.tabType.weaponSkinLib then
        self:ChangeWeaponType(self.define.weapon.weaponTypes[1].weaponType)
      elseif tabType == self.define.tabType.ownedWeaponSkinLib then
        self:ChangeOwnedWeaponType(self.define.weapon.weaponTypes[1].weaponType)
        self.view:ShowWeaponSkinDisplaySwitchState()
      end
    else
      self.view:ShowPage(tabType)
      if tabType == self.define.tabType.weaponSkinLib then
        local weaponDef = self.model:GetCurSelectWeapon()
        if weaponDef then
          self.view:ShowWeaponModel(weaponDef)
        end
      end
    end
  end
end

function ShopWeaponCtrl:WeaponTypeIndexToType(index)
  local weaponTypesDef = self.define.weapon.weaponTypes
  return weaponTypesDef[index].weaponType
end

function ShopWeaponCtrl:WeaponTypeToTypeIndex(weaponType)
  local weaponTypesDef = self.define.weapon.weaponTypes
  for i = 1, #weaponTypesDef do
    local aWeaponTypeDef = weaponTypesDef[i]
    if aWeaponTypeDef.weaponType == weaponType then
      return aWeaponTypeDef.index
    end
  end
end

function ShopWeaponCtrl:ChangeWeaponType(weaponType, isBtnClick)
  if not getkv("show_weapon_guide") then
    self:OpenWeaponUseDesc()
    setkv("show_weapon_guide", true)
  end
  self.model:SetCurWeaponType(weaponType)
  local index = self:WeaponTypeToTypeIndex(weaponType)
  local tabType = self.model:GetCurTabType()
  self.view:UpdateWeaponTypeTab(index, tabType)
  local sortType = self.define.weaponSort.sortType.default
  self.model:SetCurWeaponSortType(sortType)
  self.model:SortWeaponDefs(sortType)
  self.view:SetWeaponSortText(sortType)
  self.define.curWeaponIndex = 1
  local skinWeaponTypeDefs = self.model:GetWeaponSkinTypeDefs(weaponType)
  if next(skinWeaponTypeDefs) then
    self:UpdateWeaponDisplayInfo(skinWeaponTypeDefs[self.define.curWeaponIndex])
  end
  self.view:UpdateWeaponListView()
  self.model:SetCurSelectWeapon(self.define.curWeaponIndex)
  local cellCount = self:GetWeaponCellCount()
  if 0 < cellCount then
    self.view:ShowWeaponNullTip(false)
    self.view:ShowActorDetailBtn(true)
  else
    self.view:ShowWeaponNullTip(true)
    self.view:ShowActorDetailBtn(false)
  end
  if isBtnClick then
    if weaponType == 10 then
      standReportEvent("22", "SHOP_GUN_CATION", "CollectionTab", "click")
    elseif weaponType == 2 then
      standReportEvent("22", "SHOP_GUN_CATION", "SubmachineGunTab", "click")
    elseif weaponType == 3 then
      standReportEvent("22", "SHOP_GUN_CATION", "HeavyMachineGunTab", "click")
    elseif weaponType == 4 then
      standReportEvent("22", "SHOP_GUN_CATION", "SniperRifleTab", "click")
    elseif weaponType == 1 then
      standReportEvent("22", "SHOP_GUN_CATION", "PistolTab", "click")
    elseif weaponType == 5 then
      standReportEvent("22", "SHOP_GUN_CATION", "SwordTab", "click")
    end
  end
end

function ShopWeaponCtrl:ChangeOwnedWeaponType(weaponType)
  self.model:SetCurOwnerWeaponType(weaponType)
  local index = self:WeaponTypeToTypeIndex(weaponType)
  local tabType = self.model:GetCurTabType()
  self.view:UpdateWeaponTypeTab(index, tabType)
  self.view:UpdateOwndeWeaponListView()
  standReportEvent("22", "SHOP_GUN_HAVE", "Exhibition", "view")
  local weaponType = self.model:GetCurOwnerWeaponType()
  local weaponData = self.model:GetOwnerWeaponSkinTypeDefs(weaponType)
  if weaponData and 0 < #weaponData then
    standReportEvent("22", "SHOP_GUN_HAVE", "Icon", "view")
    self.view:ShowEmptyTips(false)
  else
    self.view:ShowEmptyTips(true)
  end
end

function ShopWeaponCtrl:WeaponTypeBtnClicked()
  local index = this:GetClientID()
  local weaponType = self:WeaponTypeIndexToType(index)
  local curWeaponType = self.model:GetCurWeaponType()
  if weaponType ~= curWeaponType then
    self:ChangeWeaponType(weaponType, true)
  end
end

function ShopWeaponCtrl:UpdateWeaponCell(index)
  local curWeaponType = self.model:GetCurWeaponType()
  local skinWeaponTypeDefs = self.model:GetWeaponSkinTypeDefs(curWeaponType)
  return self.view:UpdateWeaponCell(index, skinWeaponTypeDefs)
end

function ShopWeaponCtrl:GetWeaponCellCount()
  local curWeaponType = self.model:GetCurWeaponType()
  local skinWeaponTypeDefs = self.model:GetWeaponSkinTypeDefs(curWeaponType)
  return #skinWeaponTypeDefs
end

function ShopWeaponCtrl:GetWeaponCellSize(index)
  local def = self.define.weaponListView
  local cellIndex = math.mod(index, def.cellCountOfRow)
  def.width = self.view:GetWeaponListView():GetRealWidth2()
  def.offsetX = math.modf(def.width / def.cellCountOfRow)
  def.startOffsetX = math.modf((def.width + def.offsetX - def.cellWidth - def.offsetX * def.cellCountOfRow) / 2)
  return def.startOffsetX + def.offsetX * cellIndex, def.offsetY, def.cellWidth, def.cellHeight
end

function ShopWeaponCtrl:UpdateOwnedWeaponCell(index)
  local weaponType = self.model:GetCurOwnerWeaponType()
  local weaponData = self.model:GetOwnerWeaponSkinTypeDefs(weaponType)
  return self.view:UpdateOwnedWeaponCell(index, weaponData)
end

function ShopWeaponCtrl:GetOwnedWeaponCellCount()
  local weaponType = self.model:GetCurOwnerWeaponType()
  local weaponData = self.model:GetOwnerWeaponSkinTypeDefs(weaponType)
  return #weaponData
end

function ShopWeaponCtrl:GetOwnedWeaponCellSize(index)
  local def = self.define.ownedWeaponListView
  local cellIndex = math.mod(index, def.cellCountOfRow)
  local x = cellIndex * (def.cellWidth + def.offsetX)
  return x, def.offsetY, def.cellWidth, def.cellHeight
end

function ShopWeaponCtrl:WeaponSortBtnClicked()
  local sortType = self.model:GetCurWeaponSortType()
  self.view:ShowWeaponSortTypePanel(sortType)
end

function ShopWeaponCtrl:WeaponSortTypeBtnClicked()
  local sortType = this:GetClientID()
  local curSortType = self.model:GetCurWeaponSortType()
  if sortType ~= curSortType then
    self.model:SetCurWeaponSortType(sortType)
    self.model:SortWeaponDefs(sortType)
    self.view:UpdateWeaponListView()
    self.view:ShowWeaponSortTypePanel(sortType)
    local curWenponSortType = self.model:GetCurWeaponSortType()
    self.view:SetWeaponSortText(curWenponSortType)
    local sortTbl = {
      "PositiveSort",
      "NegativeSort",
      "HighPrice",
      "LowPrice"
    }
    standReportEvent("22", "SHOP_GUN_SORT", sortTbl[sortType], "click")
  else
    self.view:ShowWeaponSortTypePanel()
  end
end

function ShopWeaponCtrl:WeaponSearchBtnClicked()
  local isShow = self.view:GetWeaponSearchPanelIsShow()
  if not isShow then
    self.view:ShowWeaponSearchPanel()
  else
    self:WeaponSearch()
  end
end

function ShopWeaponCtrl:WeaponSearch()
  local keyText = self.view:GetWeaponSearchKeyText()
  self.model:SetWeaponSearchKey(keyText)
  local curWeaponType = self.define.searchWeaponType
  self:ChangeWeaponType(curWeaponType)
end

function ShopWeaponCtrl:WeaponSearchCancelBtnClicked()
  self.view:HideWeaponSearchPanel()
  self:ChangeWeaponType(self.define.weapon.weaponTypes[1].weaponType)
end

function ShopWeaponCtrl:WeaponSearchFocusLost()
  if GetClientInfo():isMobile() then
    self:WeaponSearch()
  end
end

function ShopWeaponCtrl:WeaponSearchEnterPressed()
  UIFrameMgr:setCurEditBox(nil)
  self:WeaponSearch()
end

function ShopWeaponCtrl:SelectWeapon(weaponIndex)
  self.define.curWeaponIndex = weaponIndex
  self.model:SetCurSelectWeapon(weaponIndex)
  local curWeaponDef = self.model:GetCurSelectWeapon()
  local weaponCount = self:GetWeaponCellCount()
  if next(curWeaponDef) then
    self.view:UpdateWeaponSelectCheck(weaponIndex, weaponCount)
    self.view:UpdateWeaponSelectInfo(curWeaponDef)
    self:UpdateWeaponDisplayInfo(curWeaponDef)
  end
end

function ShopWeaponCtrl:SelectWeaponBySkinID(SkinID)
  local weaponIndex = self.model:GetWeaponIndex(SkinID)
  self:SelectWeapon(weaponIndex)
end

function ShopWeaponCtrl:WeaponSkinDetailBtnClicked()
  local weaponDef = self.model:GetCurSelectWeapon()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/common_comp",
    "miniui/miniworld/c_shop"
  })
  GetInst("MiniUIManager"):OpenUI("weaponSkinDetail", "miniui/miniworld/weaponskinDetail", "weaponSkinDetailAutoGen", {weaponDef = weaponDef})
  standReportEvent("22", "SHOP_GUN_NEW", "DetailButton", "click")
end

function ShopWeaponCtrl:GetBuyWeaponData(weaponDef)
  local hasNum = 0
  local needNum = 0
  local costId = 0
  local costName = ""
  if weaponDef.CostType == self.define.weaponSort.costType.coin then
    needNum = weaponDef.Cost
    if weaponDef.CostID == self.define.weaponSort.coinType.bean then
      hasNum = AccountManager:getAccountData():getMiniBean()
      costName = self.define.weaponCostName.bean
      costId = self.define.weaponCostId.bean
    elseif weaponDef.CostID == self.define.weaponSort.coinType.coin then
      hasNum = AccountManager:getAccountData():getMiniCoin()
      costName = self.define.weaponCostName.coin
      costId = self.define.weaponCostId.coin
    end
  elseif weaponDef.CostType == self.define.weaponSort.costType.prop then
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

function ShopWeaponCtrl:ShowBuyWeaponMsgBox(weaponDef, costName, needNum, costId)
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
        self:ShowWeaponModelAfterPurchase(weaponDef)
        
        self:UseWeapon(1, weaponDef)
        self:RefreshShowEmptyTips()
        local curWeaponDef = self.model:GetCurSelectWeapon()
        if curWeaponDef and curWeaponDef.SkinID == weaponDef.SkinID then
          self:UpdateWeaponDisplayInfo(weaponDef)
        end
      end
      
      local buytype = 0
      if weaponDef.CostType == self.define.weaponSort.costType.coin then
        buytype = 1
      elseif weaponDef.CostType == self.define.weaponSort.costType.prop then
        buytype = 2
      end
      GetInst("ShopService"):ReqBuyWeaponSkin(buytype, weaponDef.ShopID, weaponDef.SkinID, call_back)
    else
      standReportEvent("22", "SHOP_GUN_BUTTON", "Cancel", "click", {
        standby1 = weaponDef.ShopID
      })
    end
  end
  
  StoreMsgBox(5, content, GetS(3802), -4, needNum, needNum, costId, callback, nil)
end

function ShopWeaponCtrl:ShowJumpMsgBox(weaponDef, hasNum, needNum, costId)
  local lackNum = needNum - hasNum
  local text = weaponDef.BuyTips
  local boxType = self.define.MessageBoxType[weaponDef.BuyTipsType] or 9
  
  local function callback(btnName)
    if btnName == "right" then
      if weaponDef.BuyTipsType == self.define.jumpType.fruit then
        global_jump_ui(6)
        standReportEvent("22", "SHOP_GUN_BUTTON", "Jump", "click", {
          standby1 = weaponDef.ShopID,
          standby2 = 1
        })
      elseif weaponDef.BuyTipsType == self.define.jumpType.gacha then
        global_jump_ui(32)
        standReportEvent("22", "SHOP_GUN_BUTTON", "Jump", "click", {
          standby1 = weaponDef.ShopID,
          standby2 = 2
        })
      elseif weaponDef.BuyTipsType == self.define.jumpType.gift then
        global_jump_ui(31)
        standReportEvent("22", "SHOP_GUN_BUTTON", "Jump", "click", {
          standby1 = weaponDef.ShopID,
          standby2 = 3
        })
      elseif weaponDef.BuyTipsType == self.define.jumpType.lottery then
        global_jump_ui(37)
        standReportEvent("22", "SHOP_GUN_BUTTON", "Jump", "click", {
          standby1 = weaponDef.ShopID,
          standby2 = 4
        })
      end
    end
  end
  
  StoreMsgBox(boxType, text, GetS(self.define.lackProp), costId, lackNum, needNum, nil, callback)
end

function ShopWeaponCtrl:ShowBuyCoinMsgBox(weaponDef, hasNum, needNum)
  if weaponDef.CostID == self.define.weaponSort.coinType.bean then
    getglobal("BeanConvertFrame"):Show()
    ShowGameTips(GetS(self.define.lackBean))
  elseif weaponDef.CostID == self.define.weaponSort.coinType.coin then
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

function ShopWeaponCtrl:BuyWeaponSkin(weaponIndex)
  local curWeaponType = self.model:GetCurWeaponType()
  local skinWeaponTypeDefs = self.model:GetWeaponSkinTypeDefs(curWeaponType)
  local curWeaponDef = skinWeaponTypeDefs[weaponIndex]
  if curWeaponDef then
    local hasNum = 0
    local needNum = 0
    local costId = 0
    local costName = ""
    hasNum, needNum, costId, costName = self:GetBuyWeaponData(curWeaponDef)
    if hasNum >= needNum then
      standReportEvent("22", "SHOP_GUN_NEW", "BuyButton", "click")
      self:ShowBuyWeaponMsgBox(curWeaponDef, costName, needNum, costId)
    elseif curWeaponDef.CostType == self.define.weaponSort.costType.coin then
      self:ShowBuyCoinMsgBox(curWeaponDef, hasNum, needNum)
      standReportEvent("22", "SHOP_GUN_BUTTON", "Jump", "click", {
        standby1 = curWeaponDef.ShopID,
        standby2 = 0
      })
    elseif curWeaponDef.CostType == self.define.weaponSort.costType.prop then
      self:ShowJumpMsgBox(curWeaponDef, hasNum, needNum, costId)
    end
    standReportEvent("22", "SHOP_GUN_BUTTON", "-", "view", {
      standby1 = curWeaponDef.ShopID
    })
  end
end

function ShopWeaponCtrl:WeaponDetailBtnClicked(weaponIndex)
  local curWeaponType = self.model:GetCurWeaponType()
  local skinWeaponTypeDefs = self.model:GetWeaponSkinTypeDefs(curWeaponType)
  local curWeaponDef = skinWeaponTypeDefs[weaponIndex]
  if curWeaponDef then
    StoreMsgBox(9, curWeaponDef.BuyTips, GetS(120259), -4)
    standReportEvent("22", "SHOP_GUN_BUTTON", "Jump", "click", {
      standby1 = curWeaponDef.ShopID,
      standby2 = 5
    })
  end
end

function ShopWeaponCtrl:WeaponUseBtnClicked(useType, weaponIndex)
  local curWeaponType = self.model:GetCurWeaponType()
  local skinWeaponTypeDefs = self.model:GetWeaponSkinTypeDefs(curWeaponType)
  local curWeaponDef = skinWeaponTypeDefs[weaponIndex]
  if curWeaponDef then
    self:UseWeapon(useType, curWeaponDef)
  end
end

function ShopWeaponCtrl:UseWeapon(useType, curWeaponDef)
  if curWeaponDef then
    local function call_back()
      if useType == 2 then
        ShowGameTipsWithoutFilter(GetS(self.define.cancelUseWeapon))
      elseif useType == 1 then
        ShowGameTipsWithoutFilter(GetS(self.define.useWeaponSuccess, curWeaponDef.Name))
      end
      self.model:OrganizeOwnedWeaponInfo()
      self.view:UpdateOwndeWeaponListView(true)
      self.view:UpdateWeaponListView(true)
    end
    
    GetInst("ShopService"):ReqUseWeaponSkin(useType, curWeaponDef.SkinID, curWeaponDef.EffectType, call_back)
  end
end

function ShopWeaponCtrl:OwnerWeaponSortTypeBtnClicked(index)
  local sortType = self:WeaponTypeIndexToType(index)
  local curSortType = self.model:GetCurOwnerWeaponType()
  if sortType ~= curSortType then
    self.model:SetCurOwnerWeaponType(sortType)
    self.model:OrganizeOwnedWeaponInfo()
    self.view:UpdateOwndeWeaponListView(true)
  end
end

function ShopWeaponCtrl:OwnerWeaponUseBtnClicked(useType)
  local index = this:GetParentFrame():GetClientID() + 1
  local weaponType = self.model:GetCurOwnerWeaponType()
  local weaponData = self.model:GetOwnerWeaponSkinTypeDefs(weaponType)
  local curWeaponDef = weaponData[index]
  if curWeaponDef then
    self:UseWeapon(useType, curWeaponDef)
  end
end

function ShopWeaponCtrl:UpdateWeaponListView()
  self.view:UpdateWeaponListView(true)
  self.model:OrganizeOwnedWeaponInfo()
  self.view:UpdateOwndeWeaponListView(true)
end

function ShopWeaponCtrl:OwnedWeaponTypeBtnClicked()
  local index = this:GetClientID()
  local weaponType = self:WeaponTypeIndexToType(index)
  local curOwnedWeaponType = self.model:GetCurOwnerWeaponType()
  if weaponType ~= curOwnedWeaponType then
    self:ChangeOwnedWeaponType(weaponType)
  end
end

function ShopWeaponCtrl:OpenWeaponUseDesc()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/c_shop"
  })
  GetInst("MiniUIManager"):OpenUI("weaponUseDesc", "miniui/miniworld/weaponUseDesc", "weaponUseDescAutoGen", {})
end

function ShopWeaponCtrl:ShowWeaponModelAfterPurchase(weaponDef)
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

function ShopWeaponCtrl:WeaponRotateBtnMouseDown()
  self.weaponRotateAngle = self.view:GetWeaponView():getRotateAngle()
  self.define.autoRotate = false
end

function ShopWeaponCtrl:WeaponRotateBtnMouseUp()
  self.define.autoRotate = true
end

function ShopWeaponCtrl:WeaponRotateBtnUpdate()
  local angle = self.view:GetWeaponView():getRotateAngle() - 1
  local actorView = self.view:GetWeaponView()
  actorView:setRotateAngle(angle)
end

function ShopWeaponCtrl:WeaponRotateBtnMouseMove()
  local actorView = self.view:GetWeaponView()
  local actorViewDef = self.define.weaponView
  local posX = actorView:getActorPosX()
  local posY = actorView:getActorPosY() + 200
  if arg1 > posX - actorViewDef.actorComparePos1 and arg1 < posX + actorViewDef.actorComparePos1 and arg2 > posY - actorViewDef.actorComparePos2 and arg2 < posY + actorViewDef.actorComparePos3 then
    local angle = arg1 - arg3
    if angle > actorViewDef.actorCompareAngle then
      angle = angle - actorViewDef.actorCompareAngle
    end
    if angle < -actorViewDef.actorCompareAngle then
      angle = angle + actorViewDef.actorCompareAngle
    end
    angle = angle + self.weaponRotateAngle
    actorView:setRotateAngle(angle)
  end
end

function ShopWeaponCtrl:OwnerWeaponSkinDisplaySwitch()
  local cell = self.view:GetWeaponSkinSwitch()
  if cell then
    local switchName = this:GetName()
    local state = 0
    local bkg = getglobal(this:GetName() .. "Bkg")
    local point = getglobal(switchName .. "Point")
    if point:GetRealLeft() - bkg:GetRealLeft() > 20 then
      state = 0
    else
      state = 1
    end
    local point = getglobal(switchName .. "Point")
    local uiName = cell:GetName() .. "Name"
    if state == 1 then
      point:SetPoint("right", switchName, "right", 0, 0)
      getglobal(uiName):SetText(GetS(21742))
      ShowGameTips(GetS(self.define.weaponSkinSwitchOpenTip))
    else
      point:SetPoint("left", switchName, "left", 0, 0)
      getglobal(uiName):SetText(GetS(21743))
      ShowGameTips(GetS(self.define.weaponSkinSwitchCloseTip))
    end
    getglobal(uiName):SetPoint("center", switchName .. "Point", "center", 0, 0)
    setkv("weaponskinswitch", state)
    if WeaponSkin_HelperModule then
      WeaponSkin_HelperModule:RefreshWeaponSkin(AccountManager:getUin())
    end
    standReportEvent("22", "SHOP_GUN_HAVE", "Exhibition", "click", {standby1 = state})
  end
end

function ShopWeaponCtrl:OwnerWeaponCellBtnClicked()
  local index = this:GetClientID() + 1
  local weaponType = self.model:GetCurOwnerWeaponType()
  local weaponData = self.model:GetOwnerWeaponSkinTypeDefs(weaponType)
  local weaponDef = weaponData[index]
  if weaponDef then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common",
      "miniui/miniworld/common_comp",
      "miniui/miniworld/c_shop"
    })
    GetInst("MiniUIManager"):OpenUI("weaponSkinDetail", "miniui/miniworld/weaponskinDetail", "weaponSkinDetailAutoGen", {weaponDef = weaponDef})
  end
  standReportEvent("22", "SHOP_GUN_HAVE", "Icon", "click")
end

function ShopWeaponCtrl:FriendGiftBtnClicked()
  if not AccountSafetyCheck:ShowSafetyBindCheck() then
    ShowGameTipsWithoutFilter(GetS(30174))
    return
  end
  local weaponDef = self.model:GetCurSelectWeapon()
  if weaponDef then
    local weaponSkinTime = GetInst("ShopDataManager"):GetWeaponSkinTime(weaponDef.SkinID)
    local data = {
      weaponDef = weaponDef,
      weaponView = self.define.weaponView
    }
    GetInst("UIManager"):Open("ShopFriendGift", {
      Data = data,
      giftType = g_enum_comm.FriendGiftType.WEAPON_SKIN,
      frameType = 1,
      HideEditNum = true,
      HideWantTab = weaponSkinTime == -1
    })
  end
end

function ShopWeaponCtrl:HandheldBtnClicked()
  local weaponDef = self.model:GetCurSelectWeapon()
  if weaponDef then
    self.view:ShowWeaponModel(weaponDef)
  end
end

function ShopWeaponCtrl:WeaponFrameUpdate()
  local weapon = self.view:GetWeaponView():getActorBody(0)
  local player = self.view:GetWeaponView():getActorBody(1)
  if weapon and player and self.view:GetHandHeldSwitchState() then
    local posX, posY, posZ = player:getBindPointPos(101, 0, 0, 0)
    local offsetX = 0
    local offsetY = 0
    local offsetZ = 0
    self.view:GetWeaponView():setActorPosition(posX + offsetX, posY + offsetY, posZ + offsetZ, 0)
  end
end

function ShopWeaponCtrl:UpdateWeaponDisplayInfo(weaponDef)
  local config = ns_shop_all_skinid_weaponskin_config[weaponDef.SkinID] and ns_shop_all_skinid_weaponskin_config[weaponDef.SkinID][1] or {}
  if not config.EffectName or config.EffectName == "" then
    getglobal("ShopWeaponPage1PartWeaponEffectsBtn"):Hide()
  else
    getglobal("ShopWeaponPage1PartWeaponEffectsBtn"):Show()
  end
  self.view:UpdateWeaponDisplayInfo(weaponDef)
end

function ShopWeaponCtrl:WeaponEffectsBtnClicked()
  local curWeaponDef = self.model:GetCurSelectWeapon()
  local config = ns_shop_all_skinid_weaponskin_config[curWeaponDef.SkinID] and ns_shop_all_skinid_weaponskin_config[curWeaponDef.SkinID][1] or {}
  if get_game_env() == 1 then
    config.EffectName = "chunjie"
  end
  assert(config.EffectName)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/zhongzhongyiji"
  })
  GetInst("MiniUIManager"):OpenUI("ShopKillEffect", "miniui/miniworld/zhongzhongyiji", "ShopKillEffectAutoGen", {
    effectName = config.EffectName
  })
end

function ShopWeaponCtrl:RefreshShowEmptyTips()
  local weaponType = self.model:GetCurOwnerWeaponType()
  local weaponData = self.model:GetOwnerWeaponSkinTypeDefs(weaponType)
  if weaponData and 0 < #weaponData then
    self.view:ShowEmptyTips(false)
  else
    self.view:ShowEmptyTips(true)
  end
end
