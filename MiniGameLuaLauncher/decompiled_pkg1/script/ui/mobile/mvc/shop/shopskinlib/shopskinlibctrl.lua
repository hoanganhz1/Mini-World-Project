local ShopSkinLibCtrl = Class("ShopSkinLibCtrl", ClassList.UIBaseCtrl)

function ShopSkinLibCtrl:Create(param)
  return ClassList.ShopSkinLibCtrl.new(param)
end

function ShopSkinLibCtrl:Init(param)
  self.define.tabType = {
    none = 0,
    skinLib = 1,
    ownedSkinLib = 2
  }
  self.define.tabs = {
    {
      index = 1,
      nameID = 8016,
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
  self.define.skinListView = {
    width = 1100,
    height = 600,
    titleHeight = 46,
    itemHeight = 300,
    cellCountOfRow = 5,
    titleStartOffsetX = 0,
    titleStartOffsetY = 0,
    itemStartOffsetX = 15,
    itemStartOffsetY = 10,
    offsetX = 147,
    offsetY = 10,
    sortBase1 = 10000,
    sortBase2 = 100,
    listType = {
      all = 1,
      unOwned = 2,
      owned = 3
    }
  }
  self.define.actorView = {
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
    actorScale = 1.9,
    actorScale1 = 1.6
  }
  self.define.dayTimeBase = 86400
  self.define.useBtn = {cancel = 3018, use = 186}
  self.checkNoviceWelfare = false
end

function ShopSkinLibCtrl:Start()
  self.view:UpdateBtnARFactory(not SdkManager:isCollapsableDevice())
  self.view.root:setUpdateTime(1)
end

function ShopSkinLibCtrl:Refresh()
  self.model:OrganizeSkinListData()
  self:CheckFreeBag()
  local incomingParam = self.model:GetIncomingParam()
  local tabType = self.model:GetCurTabType()
  if incomingParam and incomingParam.tabType then
    tabType = incomingParam.tabType
  end
  self:ChangeTab(tabType)
  self:ReportSkinLibViewEvent()
end

function ShopSkinLibCtrl:Reset()
  self.checkNoviceWelfare = false
end

function ShopSkinLibCtrl:ClearCache()
  self.model:ClearTabOpenList()
  self.model:SetCurTabType(self.define.tabType.skinLib)
  self.model:SetIsShowAll(true)
  self.model:SetCurSkinIndex(0, 0)
  self.view:ClearAllActor()
  self.view:ClearAllSwitchState()
end

function ShopSkinLibCtrl:Show()
  self.model:OrganizeSkinListData()
  self.view:AttachAllActor()
  local lastTabType = self.model:GetCurTabType()
  if lastTabType ~= self.define.tabType.none then
    self.model:SetCurTabType(self.define.tabType.none)
    self:ChangeTab(lastTabType)
  end
  self:ReportSkinLibViewEvent()
end

function ShopSkinLibCtrl:Hide()
  self.view:DetachAllActor()
end

function ShopSkinLibCtrl:ChangeTab(tabType)
  local tabOpenList = self.model:GetTabOpenList()
  local curTabType = self.model:GetCurTabType()
  if curTabType ~= self.define.tabType.none then
    self.view:HidePage(curTabType)
  end
  self.view:HidePage(self.define.tabType.skinLib)
  self.view:HidePage(self.define.tabType.ownedSkinLib)
  self.model:SetCurTabType(tabType)
  self.view:UpdateTab(tabType)
  if self.model:CheckIsDataDirty() then
    self.model:OrganizeSkinListData()
  end
  if tabType ~= self.define.tabType.none then
    if tabType == self.define.tabType.skinLib then
      local isShowAll = self.model:GetIsShowAll()
      if isShowAll then
        self.model:SetListType(self.define.skinListView.listType.all)
      else
        self.model:SetListType(self.define.skinListView.listType.unOwned)
      end
    elseif tabType == self.define.tabType.ownedSkinLib then
      self.model:SetListType(self.define.skinListView.listType.owned)
    end
    self.view:UpdateSkinListView()
    if not tabOpenList[tabType] then
      self.view:InitPage(tabType)
      self.view:ShowPage(tabType)
      self.model:AddTabToOpenList(tabType)
    else
      self.view:ShowPage(tabType)
    end
    if tabType == 2 then
      local cellCount = self:GetSkinCellCount()
      if 0 < cellCount then
        self.view:ShowNullPage(false)
      else
        self.view:ShowNullPage(true)
      end
    end
  end
end

function ShopSkinLibCtrl:SkinLibTabBtnClicked()
  self:TabBtnClicked()
  standReportEvent("22", "SHOP_SKIN_FRAME", "DressHouse", "click")
end

function ShopSkinLibCtrl:SkinOwnLibTabBtnClicked()
  self:TabBtnClicked()
  standReportEvent("22", "SHOP_SKIN_FRAME", "OwnedHouse", "click")
end

function ShopSkinLibCtrl:TabBtnClicked()
  local tabType = this:GetClientID()
  local curTabType = self.model:GetCurTabType()
  if tabType ~= curTabType then
    self:ChangeTab(tabType)
  end
end

function ShopSkinLibCtrl:SwitchBtnClicked()
  local isShowAll = not self.model:GetIsShowAll()
  self.model:SetIsShowAll(isShowAll)
  if isShowAll then
    self.model:SetListType(self.define.skinListView.listType.all)
    standReportEvent("22", "SHOP_SKIN_FRAME", "ShowNotOwned", "click", {standBy1 = "\230\156\170\229\139\190\233\128\137"})
  else
    self.model:SetListType(self.define.skinListView.listType.unOwned)
    standReportEvent("22", "SHOP_SKIN_FRAME", "ShowNotOwned", "click", {standBy1 = "\229\139\190\233\128\137"})
  end
  if self.model:CheckIsDataDirty() then
    self.model:OrganizeSkinListData()
  end
  self.view:UpdateSkinListView()
  self.view:UpdateSwitchBtn(isShowAll)
  self.view:UpdateSkinLib(isShowAll)
end

function ShopSkinLibCtrl:UpdateSkinCell(index)
  local listType = self.model:GetListType()
  local skinListData = self.model:GetSkinListData(listType)
  local pointNum = self.model:GetMiniPoint()
  local pointSkinCfg = GetInst("ShopConfig"):GetPointSkinCfg()
  return self.view:UpdateSkinCell(index, skinListData, pointSkinCfg, pointNum)
end

function ShopSkinLibCtrl:GetSkinCellCount()
  local listType = self.model:GetListType()
  local skinListData = self.model:GetSkinListData(listType)
  return #skinListData
end

function ShopSkinLibCtrl:GetSkinCellSize(index)
  local listType = self.model:GetListType()
  local skinListData = self.model:GetSkinListData(listType)
  local def = self.define.skinListView
  local index = index + 1
  local width = self.view:GetSkinListView():GetRealWidth2()
  local offset_x = math.floor((width - def.width) / 2)
  if type(skinListData[index]) ~= "table" then
    return offset_x + def.titleStartOffsetX, def.titleStartOffsetY, def.width, def.titleHeight
  else
    return offset_x + def.itemStartOffsetX, def.itemStartOffsetY, def.width, def.itemHeight
  end
end

function ShopSkinLibCtrl:DisplaySkin(cellIndex, itemIndex)
  local listType = self.model:GetListType()
  local skinListData = self.model:GetSkinListData(listType)
  local skinDef = skinListData[cellIndex][itemIndex]
  GetInst("UIManager"):Open("ShopSkinDisplay", {
    skinId = skinDef.ID,
    tabType = 2
  })
  return skinDef.ID
end

function ShopSkinLibCtrl:SkinJumpPageBtnClicked(cellIndex, itemIndex)
  local listType = self.model:GetListType()
  local skinListData = self.model:GetSkinListData(listType)
  local skinDef = skinListData[cellIndex][itemIndex]
  local eventMgr = GetInst("eventMgr")
  eventMgr:dispatch(EnumGameEvent.ShopJump_OnJumpClick, skinDef.ID, ShopJumpCfgType.Skin)
end

function ShopSkinLibCtrl:UseSkin(cellIndex, itemIndex)
  local listType = self.model:GetListType()
  local skinListData = self.model:GetSkinListData(listType)
  local skinDef = skinListData[cellIndex][itemIndex]
  self.model:SetCurSkinIndex(cellIndex, itemIndex)
  local shopCtrl = self.model:GetIncomingParam().shopCtrl
  local curUseSkinId = AccountManager:getRoleSkinModel()
  if curUseSkinId == skinDef.ID then
    shopCtrl:UseSkin(1, {isUsed = true, skinDef = skinDef})
    standReportEvent("22", "SHOP_SKIN_OWENEDHOUSE", "SkinButton", "click", {
      slot = itemIndex,
      standby1 = skinDef.ID,
      standby2 = "\229\143\150\230\182\136\228\189\191\231\148\168"
    })
  else
    shopCtrl:UseSkin(1, {isUsed = false, skinDef = skinDef})
    standReportEvent("22", "SHOP_SKIN_OWENEDHOUSE", "SkinButton", "click", {
      slot = itemIndex,
      standby1 = skinDef.ID,
      standby2 = "\228\189\191\231\148\168"
    })
  end
end

function ShopSkinLibCtrl:RefreshForUseSkin()
  local skinDisplayCtrl = GetInst("UIManager"):GetCtrl("ShopSkinDisplay", "uiCtrlOpenList")
  if skinDisplayCtrl then
    GetInst("UIManager"):GetCtrl("ShopSkinDisplay"):RefreshForUseSkin()
  end
  self.view:UpdateSkinListView(true)
end

function ShopSkinLibCtrl:BuySkin(cellIndex, itemIndex, isPointBuy)
  local listType = self.model:GetListType()
  local skinListData = self.model:GetSkinListData(listType)
  local skinDef = skinListData[cellIndex][itemIndex]
  self.model:SetCurSkinIndex(cellIndex, itemIndex)
  local shopCtrl = self.model:GetIncomingParam().shopCtrl
  standReportEvent("22", "SHOP_SKIN_DRESSHOUSE", "SkinButton", "click", {
    slot = itemIndex,
    standby1 = skinDef.ID,
    standby2 = self:GetSeriesTitleBySkinID(skinDef.ID),
    standby3 = "\232\180\173\228\185\176"
  })
  local discount = 0
  if MiniLobby_FindLimitSkinDiscount then
    discount = MiniLobby_FindLimitSkinDiscount(skinDef.ID)
  end
  if discount ~= 0 then
    self:LimitDisCountBuySkin(discount, skinDef.ID)
  else
    if isPointBuy then
      shopCtrl:PointBuySkin(skinDef.ID, 44, 1)
      return
    end
    shopCtrl:BuySkin(1, skinDef.ID, shopCtrl.define.buySkinType.forever, {tabType = 2, uploadType = 1})
  end
end

function ShopSkinLibCtrl:RefreshForBuySkin()
  local skinDisplayCtrl = GetInst("UIManager"):GetCtrl("ShopSkinDisplay", "uiCtrlOpenList")
  if skinDisplayCtrl then
    GetInst("UIManager"):GetCtrl("ShopSkinDisplay"):RefreshForBuySkin()
    self.view:UpdateSkinListView(true)
    self.model:OrganizeSkinListData()
  else
    local cellIndex, itemIndex = self.model:GetCurSkinIndex()
    local skinListView = self.view:GetSkinListView()
    local cell = skinListView:cellAtIndex(cellIndex - 1)
    local listType = self.model:GetListType()
    local skinListData = self.model:GetSkinListData(listType)
    local skinGroupDef = skinListData[cellIndex]
    self.view:UpdateSkinGroupItem(cell, skinGroupDef)
    self.model:SetDataDirty(true)
  end
end

function ShopSkinLibCtrl:JumpSkinUrl(cellIndex, itemIndex)
  local listType = self.model:GetListType()
  local skinListData = self.model:GetSkinListData(listType)
  local skinDef = skinListData[cellIndex][itemIndex]
  if ns_version.skinIDJumpUrlist and skinDef.ID ~= nil and ns_version.skinIDJumpUrlist[skinDef.ID] and ns_version.skinIDJumpUrlist[skinDef.ID].url then
    open_http_link(ns_version.skinIDJumpUrlist[skinDef.ID].url)
  end
end

function ShopSkinLibCtrl:ARFactoryBtnClicked()
  standReportEvent("22", "SHOP_SKIN_FRAME", "MiniStarWorkShop", "click")
  if not if_open_ar_factory() then
    ShowGameTips(GetS(100264))
    return
  end
  local shopCtrl = GetInst("UIManager"):GetCtrl("Shop")
  shopCtrl:ChangeTab(shopCtrl.define.tabType.customSkinLib)
  local customSkinLibCtrl = GetInst("UIManager"):GetCtrl("ShopCustomSkinLib")
  customSkinLibCtrl:ARFactoryBtnClicked()
  statisticsGameEventNew(50010, 1)
end

function ShopSkinLibCtrl:CheckFreeBag()
  local isShowButton, isShowRedTag = GetInst("ShopConfig"):CheckFreeBagConfig(ns_ma.skin_freegift, "skin_freegift")
  if isShowButton then
    self.view.freeBagBtnRedTag:Show()
  else
    self.view.freeBagBtnRedTag:Hide()
  end
  if isShowRedTag then
    self.view.freeBagBtn:Show()
  else
    self.view.freeBagBtn:Hide()
  end
end

function ShopSkinLibCtrl:OnFreeBagClicked()
  standReportEvent("22", "SHOP_SKIN_FRAME", "FreeGiftPack", "click")
  local task_id = ns_ma.skin_freegift.id
  if ns_ma.reward_list[task_id] and ns_ma.reward_list[task_id].stat == 2 then
    ShowGameTips(GetS(3029))
    return
  end
  ns_ma.func.requestAward(ns_ma.skin_freegift.id)
  if ns_ma.reward_list[task_id] and ns_ma.reward_list[task_id].stat then
    ns_ma.reward_list[task_id].stat = 2
  end
  NewRedDotMgr:CancelRedDotItem(NewRedDotConst.E_DataType.ShopSkinFreeBag)
  NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.ShopSkinFreeBag)
  self.view.freeBagBtn:Hide()
end

function ShopSkinLibCtrl:LimitDisCountBuySkin(discount, skinId)
  local skinTime = AccountManager:getAccountData():getSkinTime(skinId)
  if skinTime == 0 then
    local hasNum = AccountManager:getAccountData():getMiniCoin()
    local needNum = discount
    if hasNum >= needNum then
      local skinDef = RoleSkinCsv:get(skinId)
      if skinDef ~= nil then
        local text = GetS(3801, GetS(74), needNum, skinDef.Name)
        
        local function callBack(btnName, param)
          self:MiniCoinBuySkin(btnName, param)
        end
        
        StoreMsgBox(5, text, GetS(3802), -4, needNum, needNum, 10002, callBack, skinId)
      end
    else
      local lackNum = needNum - hasNum
      local cost, buyNum = GetPayRealCost(lackNum)
      local text = GetS(453, cost, buyNum)
      StoreMsgBox(6, text, GetS(456), -1, lackNum, needNum, nil, NotEnoughMiniCoinCharge, cost)
    end
  end
end

function ShopSkinLibCtrl:MiniCoinBuySkin(btnName, skinId)
  if btnName == "right" and skinId then
    local function call_back(ret)
      ShowLoadLoopFrame(false)
      
      if ret and ret.ret == 0 then
        threadpool:delay(1, function()
          self:RefreshForBuySkin()
          GetInst("UIManager"):Open("ShopGain", {gainType = 3, id = skinId})
        end)
      else
        ns_error_msg.show(ret, 3, true)
      end
    end
    
    local url = g_http_common .. "miniw/php_cmd?act=buy_newbie_welfare&itype=skin_discount&itemid=" .. skinId .. "&" .. http_getS1()
    threadpool:work(function()
      ShowLoadLoopFrame(true, "file:ShopSkinLibCtrl-func:MiniCoinBuySkin")
      ns_http.func.rpc(url, call_back, nil, nil, true)
    end)
  end
end

function ShopSkinLibCtrl:OnUpdate()
  self:CheckNoviceWelfareIsExpire()
end

function ShopSkinLibCtrl:CheckNoviceWelfareIsExpire()
  if not self.checkNoviceWelfare and ns_shop_config2 and ns_shop_config2.newplay_welfare then
    local createTime = AccountManager.get_account_create_time and AccountManager:get_account_create_time() or 0
    local now = getServerTime()
    local start_time = 0
    local end_time = 0
    local cDateCurrectTime = 0
    if createTime < MiniLobby_NoviceWelfare_GetStartTime() then
      cDateCurrectTime = os.date("*t", MiniLobby_NoviceWelfare_GetStartTime())
    elseif createTime >= MiniLobby_NoviceWelfare_GetStartTime() then
      cDateCurrectTime = os.date("*t", createTime)
    end
    start_time = os.time({
      year = cDateCurrectTime.year,
      month = cDateCurrectTime.month,
      day = cDateCurrectTime.day,
      hour = 0,
      min = 0,
      sec = 0
    })
    end_time = start_time + MiniLobby_NoviceWelfare_GetDays() * 86400
    if now > end_time then
      self.checkNoviceWelfare = true
      GetInst("ShopConfig"):ResetSkinData_NoviceWelfareExpire()
      self.model:OrganizeSkinListData()
      self.view:UpdateSkinListView()
      if getglobal("StoreMsgboxFrame"):IsShown() then
        getglobal("StoreMsgboxFrame"):Hide()
      end
    end
  end
end

function ShopSkinLibCtrl:GetSeriesTitleBySkinID(skinId)
  return self.model:GetSeriesTitleBySkinID(skinId) or ""
end

function ShopSkinLibCtrl:ReportSkinLibViewEvent()
  standReportEvent("22", "SHOP_SKIN_FRAME", "-", "view")
  standReportEvent("22", "SHOP_SKIN_FRAME", "DressHouse", "view")
  standReportEvent("22", "SHOP_SKIN_FRAME", "OwnedHouse", "view")
  standReportEvent("22", "SHOP_SKIN_FRAME", "ShowNotOwned", "view")
  if getglobal("ShopSkinLibBtnARFactory"):IsShown() then
    standReportEvent("22", "SHOP_SKIN_FRAME", "MiniStarWorkShop", "view")
  end
end

function ShopSkinLibCtrl:JumpToSkinDisplay(skinID)
  local listType = self.model:GetListType()
  local skinListData = self.model:GetSkinListData(listType)
  for k, v in pairs(skinListData) do
    if type(v) == "table" then
      for j = 1, #v do
        if v[j].ID == skinID then
          GetInst("UIManager"):Open("ShopSkinDisplay", {skinId = skinID, tabType = 2})
        end
      end
    end
  end
end
