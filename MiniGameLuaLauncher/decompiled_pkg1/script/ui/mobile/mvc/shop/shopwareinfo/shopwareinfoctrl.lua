local ShopWareInfoCtrl = Class("ShopWareInfoCtrl", ClassList.UIBaseCtrl)

function ShopWareInfoCtrl:Create(param)
  return ClassList.ShopWareInfoCtrl.new(param)
end

function ShopWareInfoCtrl:Init(param)
  self.define.btnConfig = {
    [1] = {
      nameTxt = GetS(381),
      OnClick = self.ConfirmBtnClick,
      reportEventName = "Sure"
    },
    [2] = {
      nameTxt = GetS(387),
      OnClick = self.AllRecycleBtnClick,
      reportEventName = "AllRecovery"
    },
    [3] = {
      nameTxt = GetS(186),
      OnClick = self.UseBtnClick,
      reportEventName = "Use"
    },
    [4] = {
      nameTxt = GetS(4839),
      OnClick = self.ExtractBtnClick,
      reportEventName = "Extract"
    },
    [5] = {
      nameTxt = GetS(3820) .. GetS(186),
      OnClick = self.AllUseBtnClick,
      reportEventName = "AllUse"
    },
    [6] = {
      nameTxt = GetS(3033),
      OnClick = self.UnlockBtnClick,
      reportEventName = "Unlocking"
    },
    [7] = {
      nameTxt = GetS(30707),
      OnClick = self.ConvertBtnClick,
      reportEventName = "convert"
    },
    [8] = {
      nameTxt = GetS(111348),
      OnClick = self.AllConvertBtnClick,
      reportEventName = "AllConvert"
    },
    [9] = {
      nameTxt = GetS(9697),
      OnClick = self.JumpToMountBtnClick,
      reportEventName = "JumpToMount"
    },
    [10] = {
      nameTxt = GetS(4772),
      OnClick = self.JumpToMountBtnClick,
      reportEventName = "JumpToMount"
    }
  }
  self.define.btnTypeDef = {
    confirm = {1},
    allrecycle = {2},
    use = {3},
    extract = {4},
    alluse_use = {5, 3},
    allrecycle_unlock = {2, 6},
    allrecycle_convert = {2, 7},
    convert = {7},
    allrecycle_genius = {2, 3},
    allrecycle_allconvert = {2, 8},
    jumpToMount = {9},
    allrecycle_jumpToMount = {2, 10}
  }
  self.curBtnType = "confirm"
  self.itemData = {
    accountItem = {},
    itemDef = {},
    involvedDef = {},
    recycleDef = {}
  }
  self.param = {}
  self.enableEscapeClose = true
end

function ShopWareInfoCtrl:Start()
end

function ShopWareInfoCtrl:Refresh()
  local param = self.model:GetIncomingParam()
  local btnType, data = self.model:GetBtnType()
  local btnTypeDef = self.define.btnTypeDef[btnType]
  self.param = param
  self.curBtnType = btnType
  self.itemData = data
  self.view:UpdateInfo(data, btnTypeDef)
end

function ShopWareInfoCtrl:CloseBtnClicked(isClicked)
  if isClicked then
    standReportEvent(22, "SHOP_STOREHOUSE_USEPRON", "Close", "click")
  end
  GetInst("UIManager"):Close(self.define.uiName)
end

function ShopWareInfoCtrl:FuncBtnClick()
  local id = this:GetClientID()
  print("ShopWareInfoCtrl:FuncBtnClick:")
  print("id = ", id)
  local btnConfig = self.define.btnConfig[id]
  local itemInfo = self.itemData.accountItem
  local involvedDef = self.itemData.involvedDef
  if id == 6 and involvedDef and itemInfo.num and involvedDef.ChipNum then
    local standby3 = itemInfo.num .. "/" .. involvedDef.ChipNum
    standReportEvent(22, "SHOP_STOREHOUSE_USEPRON", btnConfig.reportEventName, "click", {
      standby1 = itemInfo.itemId,
      standby2 = itemInfo.num,
      standby3 = standby3
    })
  else
    standReportEvent(22, "SHOP_STOREHOUSE_USEPRON", btnConfig.reportEventName, "click", {
      standby1 = itemInfo.itemId,
      standby2 = id == 3 and 1 or itemInfo.num
    })
  end
  btnConfig.OnClick(self)
end

function ShopWareInfoCtrl:ConfirmBtnClick()
  print("ConfirmBtnClick:")
  self:CloseBtnClicked()
end

function ShopWareInfoCtrl:AllRecycleBtnClick()
  print("AllRecycleBtnClick:")
  self:RecycleFrame_Update()
  self:RecycleFrame_Show(true)
  if GetInst("MiniUIManager") then
    GetInst("MiniUIManager"):PushUIViewToHistory("ShopWareInfoCtrlRecycleFrame", {
      enableEscapeClose = true,
      onAccelKey_Escape = function()
        TemplateCloseBtn_OnClick()
      end
    }, true, true)
  end
end

function ShopWareInfoCtrl:UseBtnClick()
  print("UseBtnClick:")
  self:UseItem(false)
  self:CloseBtnClicked()
end

function ShopWareInfoCtrl:AllUseBtnClick()
  print("AllUseBtnClick:")
  self:UseItem(true)
  self:CloseBtnClicked()
end

function ShopWareInfoCtrl:UnlockBtnClick()
  print("UnlockBtnClick:")
  self:UnLockItem()
  self:CloseBtnClicked()
end

function ShopWareInfoCtrl:ExtractBtnClick()
  print("ExtractBtnClick:")
  self:ExtractItem()
  self:CloseBtnClicked()
end

function ShopWareInfoCtrl:SelectBtnClick()
  GetInst("UIManager"):Open("ShopGetReward")
end

function ShopWareInfoCtrl:ConvertBtnClick()
  local fragmentType = self.param and self.param.itemData.fragmentType or 1
  local fragmentId = self.param and self.param.itemData.accountItem.itemId or 1
  fragmentType = fragmentId == 10031 and 2 or fragmentType
  self:CloseBtnClicked()
  GetInst("MiniUIManager"):CloseUI("shopMountsWarehouseAutoGen")
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/c_miniwork",
    "miniui/miniworld/c_minilobby",
    "miniui/miniworld/c_shop",
    "miniui/miniworld/c_ingame",
    "miniui/miniworld/UIEditor"
  })
  GetInst("MiniUIManager"):OpenUI("shopMountsConvert", "miniui/miniworld/shopMounts", "shopMountsConvertAutoGen", {
    type = fragmentType or 1,
    itemId = fragmentId
  })
end

function ShopWareInfoCtrl:AllConvertBtnClick()
  local tab = {}
  local accountItem = self.itemData.accountItem
  table.insert(tab, {
    id = accountItem.itemId,
    num = accountItem.num
  })
  GetInst("GeniusMgr"):OpenGeniusChipsConvert({materialList = tab, from = 1})
  self:CloseBtnClicked()
end

function ShopWareInfoCtrl:JumpToMountBtnClick()
  local itemDef = self.itemData.itemDef
  local storeHorseDef = DefMgr:getStoreHorseByID(itemDef.ShowId)
  local horseBaseId = storeHorseDef and storeHorseDef.BaseHorseID or nil
  local jumpToLevel = 1
  if itemDef.Chip == 1 and itemDef.ShowType == 5 and itemDef.ShowId then
    local storeHorseDef = DefMgr:getStoreHorseByID(itemDef.ShowId)
    local horseBaseId = storeHorseDef and storeHorseDef.BaseHorseID or nil
    if horseBaseId then
      local level = AccountManager:getAccountData():getHorseLevel(horseBaseId)
      for i = 1, 4 do
        storeHorseDef = DefMgr:getStoreHorseByID(horseBaseId + i)
        if storeHorseDef and storeHorseDef.UnlockItemID == itemDef.ID and i > level then
          jumpToLevel = i
          break
        end
      end
    end
    self:CloseBtnClicked()
    GetInst("MiniUIManager"):CloseUI("shopMountsWarehouseAutoGen")
    if GetInst("UIManager"):GetCtrl("ShopMounts") then
      GetInst("UIManager"):GetCtrl("ShopMounts"):SetSelectHorse(horseBaseId, nil, nil, true, jumpToLevel)
    end
  elseif itemDef.ShowType == 2 and itemDef.ShowId then
    jumpToLevel = itemDef.ShowId - horseBaseId
    self:CloseBtnClicked()
    ShopJumpTabView(4)
    if GetInst("UIManager"):GetCtrl("ShopMounts") then
      GetInst("UIManager"):GetCtrl("ShopMounts"):SetSelectHorse(horseBaseId, nil, nil, true, jumpToLevel)
    end
  end
end

function ShopWareInfoCtrl:RecycleFrame_Show(isShow)
  self.view:RecycleFrame_Show(isShow)
  if not isShow then
    standReportEvent(22, "SHOP_STOREHOUSE_RECOVERY", "Close", "click")
  end
end

function ShopWareInfoCtrl:RecycleFrame_Update()
  print("ShopWareInfoCtrl:RecycleFrame_Update:")
  local recycleDef = self.itemData.recycleDef
  if recycleDef then
    self.view:RecycleFrame_Update(self.itemData)
  else
    print("recycleDef == nil:")
  end
end

function ShopWareInfoCtrl:RecycleFrame_CancelBtnClick()
  self:RecycleFrame_Show(false)
  self:CloseBtnClicked()
  local itemID = self.itemData.itemDef.ID
  local hasNum = self.itemData.accountItem.num
  standReportEvent(22, "SHOP_STOREHOUSE_RECOVERY", "Cancel", "click", {standby1 = itemID, standby2 = hasNum})
end

function ShopWareInfoCtrl:RecycleFrame_ConfirmBtnClick()
  print("RecycleFrame_ConfirmBtnClick:")
  local itemDef = self.itemData.itemDef
  local accountItem = self.itemData.accountItem
  local recycleDef = self.itemData.recycleDef
  local itemID = itemDef.ID
  local hasNum = accountItem.num
  standReportEvent(22, "SHOP_STOREHOUSE_RECOVERY", "Recovery", "click", {standby1 = itemID, standby2 = hasNum})
  if recycleDef then
    if itemDef and itemDef.Quality == 3 then
      print("Quality == 3:")
      local desc1 = GetS(886)
      local desc2 = GetS(3805, itemDef.Name)
      local strType = MessageBoxEx(1, desc1, desc2)
      if strType and strType == "ok" then
        self:RecycleItem(itemID)
        self:OnUpdateUI()
      end
      print("RecycleFrame_ConfirmBtnClick:over:")
    else
      print("Quality < 3")
      self:RecycleItem(itemID)
      self:OnUpdateUI()
    end
  end
  self:RecycleFrame_Show(false)
  self:CloseBtnClicked()
end

function ShopWareInfoCtrl:GetLotteryTicketItemID()
  local itemId = 0
  if ns_minidian_lottery_config and ns_minidian_lottery_config.shop_lottery_cfg then
    itemId = ns_minidian_lottery_config.shop_lottery_cfg.lottery_ticket_id or 0
  end
  return itemId
end

function ShopWareInfoCtrl:UseItem(isUseAll)
  local itemDef = self.itemData.itemDef
  local accountItem = self.itemData.accountItem
  local itemID = itemDef.ID
  local itemNum = isUseAll and accountItem.num or 1
  if itemDef.Chip == 6 then
    GetInst("UIManager"):GetCtrl("Shop"):OpenDealGiftFrame({
      ID = itemDef.ID,
      num = isUseAll and accountItem.num or 1
    })
    return 1
  end
  ShowNoTransparentLoadLoop()
  if itemDef.Icon and string.sub(itemDef.Icon, 1, 2) == "hf" then
    local function cb_(ret_)
      if AccountManager:data_update() == 0 then
        IdentityNameAuthClass:SetStatisticsPopupScene(IdentityNameAuthClass.StatisticsPopupScene.useHeadFrame)
        
        if ret_.ret == 0 then
          ShowGameTips(GetS(5296), 3)
        elseif ret_.ret == 2 then
          ShowGameTips(GetS(5295, ret_.add or 1), 3)
        elseif ret_.ret == 5 then
          ShowGameTips(GetS(5346), 3)
        else
          ShowGameTips(GetS(3474), 3)
          num = 0
        end
        if not g_heads_frame_config_map then
          g_heads_frame_config_map = loadwwwcache("res.HeadFrameDef")
        end
        if g_heads_frame_config_map[itemID] then
          local timeType = 2
          if itemDef then
            if g_heads_frame_config_map[itemID].ExpireTimeType == 3 then
              timeType = 1
            end
            statisticsGameEvent(62004, "%d", itemID, "%lls", itemDef.Name, "%d", timeType, "%d", 1)
          end
        end
        self:OnUpdateUI()
      else
        ShowGameTips(GetS(3474), 3)
      end
    end
    
    ns_playercenter.func.WWW_try_open_head_frames(itemDef, cb_, isUseAll)
  elseif itemID == 12856 then
    local function callback(ret)
      local code, list, cfg = AccountManager:getAccountData():notifyServerUseAccountItem(itemID, 1)
      
      if code == ErrorCode.OK then
        self:OnUpdateUI()
      else
        ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
      end
    end
    
    if AccountManager:getUin() > 0 then
      if ClientCurGame and ClientCurGame:isInGame() then
        ShowGameTips(GetS(125), 3)
      else
        g_ChangeNameCard.callback = callback
        if checkModifyHeadNameSignatureOpened() then
          getglobal("NickModifyFrame"):Show()
        end
      end
    end
  elseif itemID == self:GetLotteryTicketItemID() then
    global_jump_ui(33)
    GetInst("UIManager"):GetCtrl("ShopAdvert"):ChangeTab(2)
  elseif 10010 <= itemID and itemID <= 10012 then
    if itemID == 10010 then
      GetInst("UIManager"):GetCtrl("Shop"):ChangeTab(10)
    else
      JumpToHomeChest()
    end
  elseif accountItem.isSKinDiscount then
    ShopJumpTabView(2)
  elseif itemDef.Chip == 5 then
    if ns_shop_config2 and ns_shop_config2.ItemSelect then
      local configData = ns_shop_config2.ItemSelect
      for i = 1, #configData do
        if itemID == configData[i].ItemID then
          local ItemSelectConfig = configData[i]
          local checkversion = 0
          if ItemSelectConfig.version_min then
            checkversion = GetClientInfo():clientVersionFromStr(ItemSelectConfig.version_min)
          end
          local localversion = GetClientInfo():clientVersionFromStr(GetClientInfo():GetClientVersion())
          if checkversion > localversion then
            ShowGameTipsWithoutFilter(GetS(70074))
            break
          end
          local num = isUseAll and accountItem.num or 1
          local param = {
            ItemID = itemID,
            ItemNum = num,
            ItemData = ItemSelectConfig.GenItems or {}
          }
          GetInst("UIManager"):Open("ShopGetReward", param)
          break
        end
      end
    end
  elseif itemDef.Chip == 7 then
    local function callBack(ret)
      if not ret or ret.ret == -1 then
        Log("use_integral_card Use BPItem error")
        
        ShowGameTipsWithoutFilter(GetS(35206))
      elseif ret.ret == 0 then
        ShowGameTipsWithoutFilter(GetS(70501, 300))
      elseif ret.ret == 1 then
      elseif ret.ret == 23 then
      elseif ret.ret == 24 then
      else
        Log("use_integral_card Use BPItem error")
        ShowGameTipsWithoutFilter(GetS(35206))
      end
      threadpool:wait(2)
      ShowLoadLoopFrame(false)
      self:OnUpdateUI()
    end
    
    local num = isUseAll and accountItem.num or 1
    if accountItem.itemId == 10051 then
      local function welfareCallBack(ret)
        if ret.ret == 0 then
          ShowGameTips(GetS(70722))
        else
          Log("miniw/welfare?act error")
          ShowGameTipsWithoutFilter(GetS(ret.ret))
        end
        threadpool:wait(1)
        ShowLoadLoopFrame(false)
        self:OnUpdateUI()
      end
      
      local temp_url = g_http_root .. "miniw/welfare?"
      local reqParams = {
        act = "lucky_block_add_energy",
        num = num
      }
      local paramStr, md5 = http_getParamMD5(reqParams)
      temp_url = temp_url .. paramStr .. "&md5=" .. md5
      ns_http.func.rpc(temp_url, welfareCallBack, nil, nil, false, true)
    else
      local url = g_http_common .. "/miniw/battlepass?act=use_integral_card&" .. http_getS1() .. "&itemid=" .. itemID .. "&num=" .. num
      ns_http.func.rpc(url, callBack, nil, nil, true)
      ShowLoadLoopFrame(true, "ShopWareInfoCtrl:UseItem " .. itemID)
    end
  elseif itemDef.Chip == 8 or itemDef.Chip == 3 then
    local url = g_http_common .. "/miniw/business?act=business_open_gift&" .. http_getS1(true) .. "&item_id=" .. itemID .. "&num=" .. itemNum
    ns_http.func.rpc(url, function(ret)
      if not ret or ret.ret == -1 then
        Log("use_integral_card Use BPItem error")
        ShowGameTipsWithoutFilter(GetS(35206))
      elseif ret.ret == 0 then
        SetGameRewardFrameInfo(GetS(3160), {
          {id = itemID, num = itemNum}
        }, GetS(70655))
      elseif ret.ret == 1 then
      elseif ret.ret == 23 then
      elseif ret.ret == 24 then
      elseif not TipsByHttpTimeCheckError(ret.ret) then
        Log("use_integral_card Use BPItem error")
        ShowGameTipsWithoutFilter(GetS(35206))
      end
      ShowLoadLoopFrame(false)
      threadpool:wait(2)
      self:OnUpdateUI()
      if IsInHomeLandMap and IsInHomeLandMap() then
        GetInst("HomeLandService"):ProcessNetworkRespData(ret)
      end
    end, nil, nil, true)
    ShowLoadLoopFrame(true, "ShopWareInfoCtrl:UseItem " .. itemID)
  elseif itemDef.Type == 19 then
    local function callback(ret)
      if ret and ret.ret == 0 then
        ret.data.spray_id = ret.spray_id
        
        GetInst("ShopPaintDataManager"):addOwnedPaint(ret.data)
        GetInst("UIManager"):Open("ShopGain", {
          gainType = 7,
          id = itemDef.ID
        })
      elseif ret and ret.ret == 30610 then
        SetGameRewardFrameInfo(GetS(3160), {
          {
            id = ret.id,
            num = ret.num
          }
        })
      else
        Log("miniw/welfare?act error")
        if ret then
          ShowGameTipsWithoutFilter(GetS(ret.ret))
        end
      end
      threadpool:wait(1)
      ShowLoadLoopFrame(false)
      self:OnUpdateUI()
    end
    
    local num = isUseAll and accountItem.num or 1
    local temp_url = g_http_root .. "miniw/business?"
    local reqParams = {
      act = "painting_use_item",
      param_id = accountItem.itemId,
      param_num = num
    }
    local paramStr, md5 = http_getParamMD5(reqParams)
    temp_url = temp_url .. paramStr .. "&md5=" .. md5
    ns_http.func.rpc(temp_url, callback, nil, nil, false, true)
  elseif itemDef.Type == 21 then
    local function reqCallBack(ret)
      HideNoTransparentLoadLoop()
      
      print("merci use_skin_item ", ret)
      if ret and ret.ret then
        if ret.ret == 0 then
          if ret.data and next(ret.data) then
            local weaponSkinData = ret.data.weponskin
            if weaponSkinData and next(weaponSkinData) then
              local index = 1
              for key, value in pairs(weaponSkinData) do
                local skinID = key or 0
                local expired = value.expired or 0
                GetInst("ShopDataManager"):UpdateWeaponSkin(skinID, expired)
                if index == 1 then
                  local weaponDef = GetInst("ShopDataManager"):FindCurrentWeaponDef(skinID)
                  if weaponDef then
                    local _weaponDef = deep_copy_table(weaponDef)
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
                end
                index = index + 1
              end
            end
            local awardData = ret.data.items
            if awardData and next(awardData) then
              local awardItem = {}
              for key, value in pairs(awardData) do
                table.insert(awardItem, {id = key, num = value})
              end
              SetGameRewardFrameInfo(GetS(3160), awardItem, "")
            end
            if if_show_shop_weaponStyle() then
              if GetInst("UIManager"):GetCtrl("ShopWeapon") then
                GetInst("UIManager"):GetCtrl("ShopWeapon"):UpdateWeaponListView()
              end
            elseif GetInst("UIManager"):GetCtrl("ShopCustomSkinLib") then
              GetInst("UIManager"):GetCtrl("ShopCustomSkinLib"):UpdateWeaponListView()
            end
            threadpool:wait(1)
            self:OnUpdateUI()
          end
        else
          ShowGameTipsWithoutFilter(GetS(ret.ret))
        end
      end
    end
    
    local num = isUseAll and accountItem.num or 1
    GetInst("ShopService"):ReqWarehouseUseWeaponSkin(itemID, num, reqCallBack)
  else
    local num = isUseAll and accountItem.num or 1
    local code, list, cfg = AccountManager:getAccountData():notifyServerUseAccountItem(itemID, num)
    if code == ErrorCode.OK then
      if list and next(list) ~= nil then
        SetGameRewardFrameInfo(GetS(3160), list, "")
      elseif cfg and next(cfg) ~= nil then
        if cfg.Tag and cfg.Tag == 5 then
          ShowGameTips(GetS(9252), 3)
          local unlockSeatIndex = GetInst("ShopDataManager"):GetUnlockSeatIndex()
          GetInst("ShopDataManager"):UnlockSeat(1, unlockSeatIndex)
          local customSkinLibCtrl = GetInst("UIManager"):GetCtrl("ShopCustomSkinLib")
          if customSkinLibCtrl then
            customSkinLibCtrl:RefreshForUseItemUnlock()
          end
        elseif cfg.Tag and cfg.Tag == 8 then
          local param = {}
          param.gainType = 2
          param.shareType = "ride"
          param.type = 2
          param.model = cfg.RiderID
          param.lv = cfg.RiderLv
          local level = AccountManager:getAccountData():getHorseLevel(tonumber(cfg.RiderID))
          if level == -1 then
            param.type = 1
          end
          GetInst("UIManager"):GetCtrl("Shop"):PopGetMountView(param)
        else
          local param = {}
          param.gainType = 3
          param.days = cfg.ExpireTimeType
          param.skinId = cfg.SkinID
          param.num = num
          GetInst("UIManager"):GetCtrl("Shop"):PopGetNormalSkinView(param)
        end
      end
      self:OnUpdateUI()
    else
      ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
    end
  end
  HideNoTransparentLoadLoop()
end

function ShopWareInfoCtrl:RecycleItem(itemID)
  local recycleDef = self.itemData.recycleDef
  local hasNum = AccountManager:getAccountData():getAccountItemNum(itemID)
  if recycleDef then
    local code = AccountManager:getAccountData():notifyServerOpItemReclaim(itemID, hasNum)
    if code == ErrorCode.OK then
      local getText = ""
      local hasGetExp = false
      for i = 1, Max_Recycle_Get do
        local GetItemDef = ItemDefCsv:get(recycleDef.GetID[i - 1])
        if GetItemDef ~= nil and recycleDef.GetID[i - 1] > 0 then
          local num = recycleDef.GetNum[i - 1] * hasNum
          ShowGameTips(GetS(3800, GetItemDef.Name, num), 3)
          getText = getText .. GetItemDef.Name .. "\195\151" .. num .. "  "
          if recycleDef.GetID[i - 1] == 10001 then
            hasGetExp = true
          end
        end
      end
      local itemDef = ItemDefCsv:get(itemID)
      if itemDef then
        StatisticsTools:gameEvent("ItemRecycleEvent", "\233\129\147\229\133\183\229\155\158\230\148\182", itemDef.Name, "\229\155\158\230\148\182\232\142\183\229\190\151", getText)
      end
    else
      ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
    end
  end
end

function ShopWareInfoCtrl:UnLockItem()
  local itemID = self.itemData.itemDef.ID
  local itemDef = ItemDefCsv:get(itemID)
  local hasNum = AccountManager:getAccountData():getAccountItemNum(itemID)
  local involvedDef = ItemDefCsv:get(itemDef.InvolvedID)
  if hasNum < involvedDef.ChipNum then
    local needNum = involvedDef.ChipNum
    local lackNum = (needNum - hasNum) * involvedDef.ChipPrice
    local text = GetS(670)
    local replaceDef = ItemDefCsv:get(involvedDef.ReplaceID)
    if replaceDef ~= nil then
      local lackItemNum = needNum - hasNum
      local text = GetS(670, itemDef.Name, lackItemNum, replaceDef.Name)
      local result = StoreMessageBoxCtrl:Open(7, text, GetS(609), involvedDef.InvolvedID, lackNum, needNum, involvedDef.ReplaceID ~= 10000 and involvedDef.ReplaceID or nil)
      if result == "ok" then
        print("unlock item by blend item")
        local hasReplace = AccountManager:getAccountData():getAccountItemNum(involvedDef.ReplaceID)
        if involvedDef.ReplaceID == 10000 then
          hasReplace = AccountManager:getAccountData():getMiniBean()
          local canUnlock = false
          if lackNum <= hasReplace then
            canUnlock = true
          elseif involvedDef.ReplaceID == 10000 then
            local state = CheckMiniBean(lackNum)
            if state == 1 then
              canUnlock = true
            elseif 1 < state then
              return
            end
          end
          if canUnlock then
            print("new notifyServerUnlockItem", involvedDef.InvolvedID, involvedDef.ID)
            if AccountManager.itemlist_can_add and not AccountManager:itemlist_can_add({
              itemDef.ID
            }) then
              self:StashIsFullTips()
              return
            end
            
            local function sucUnlockItemCallback(ret, userdata)
              local t_GetItems = {
                {
                  id = involvedDef.ID
                }
              }
              SetGameRewardFrameInfo(GetS(4892), t_GetItems, GetS(4891))
              GetMusicManager():PlaySound2D("sounds/ui/info/book_unlock.ogg", 1)
              self:OnUpdateUI()
              local costName = "\233\129\147\229\133\183\229\138\160" .. replaceDef.Name
              StatisticsTools:gameEvent("ItemUnlockEvent", "\229\155\190\233\137\180\232\167\163\233\148\129", involvedDef.Name, "\232\167\163\233\148\129\230\182\136\232\128\151", costName)
            end
            
            if IsEnableHomeLand and IsEnableHomeLand() then
              local id = involvedDef.ID
              local isMiniBean = true
              local itemplace = 1
              local costItemList = {}
              if 0 < hasNum then
                table.insert(costItemList, {
                  sid = 0,
                  itemId = involvedDef.InvolvedID,
                  num = hasNum
                })
              end
              table.insert(costItemList, {
                sid = 0,
                itemId = involvedDef.ReplaceID,
                num = lackNum
              })
              resetLogIdAndSceneId()
              GetInst("HomeLandService"):ReqBuildingBagUnlock(id, isMiniBean, itemplace, costItemList, sucUnlockItemCallback)
            else
              ShowNoTransparentLoadLoop()
              local code = AccountManager:getAccountData():notifyServerUnlockItem(involvedDef.InvolvedID, involvedDef.ID)
              if code == ErrorCode.OK then
                sucUnlockItemCallback()
              else
                ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
              end
              HideNoTransparentLoadLoop()
            end
          else
            local text = string.gsub(GetS(702), "@ItemName", replaceDef.Name)
            ShowGameTips(text, 3)
            if involvedDef.ReplaceID == 10000 then
              getglobal("BeanConvertFrame"):Show()
            end
          end
        end
      end
    end
  else
    if AccountManager.itemlist_can_add and not AccountManager:itemlist_can_add({
      itemDef.ID
    }) then
      self:StashIsFullTips()
      return
    end
    
    local function sucUnlockItemCallback(ret, userdata)
      local t_GetItems = {
        {
          id = involvedDef.ID
        }
      }
      GetMusicManager():PlaySound2D("sounds/ui/info/book_unlock.ogg", 1)
      SetGameRewardFrameInfo(GetS(4892), t_GetItems, GetS(4891))
      if AccountManager.data_update then
        AccountManager:data_update()
      end
      self:OnUpdateUI()
      StatisticsTools:gameEvent("ItemUnlockEvent", "\229\155\190\233\137\180\232\167\163\233\148\129", itemDef.Name, "\232\167\163\233\148\129\230\182\136\232\128\151", "\233\129\147\229\133\183")
    end
    
    if IsEnableHomeLand and IsEnableHomeLand() then
      local id = involvedDef.ID
      local isMiniBean = false
      local itemplace = 1
      local costItemList = {}
      table.insert(costItemList, {
        sid = 0,
        itemId = involvedDef.InvolvedID,
        num = involvedDef.ChipNum
      })
      resetLogIdAndSceneId()
      GetInst("HomeLandService"):ReqBuildingBagUnlock(id, isMiniBean, itemplace, costItemList, sucUnlockItemCallback)
    else
      ShowNoTransparentLoadLoop()
      local code = AccountManager:getAccountData():notifyServerUnlockItem(itemDef.ID)
      if code == ErrorCode.OK then
        sucUnlockItemCallback()
      else
        ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
      end
      HideNoTransparentLoadLoop()
    end
  end
end

function ShopWareInfoCtrl:ExtractItem()
  local itemID = self.itemData.itemDef.ID
  local hasNum = AccountManager:getAccountData():getAccountItemNum(itemID)
  if AccountManager:getAccountData():getAccountItemNum(itemID) > 0 and ClientBackpack:enoughGridForItem(itemID, 1) then
    ShowNoTransparentLoadLoop()
    local code
    local isHomeLandMap = IsInHomeLandMap and IsInHomeLandMap()
    local data
    
    local function ExtractItem_callback(code, data, isDoGainItem)
      if code and code == ErrorCode.OK then
        if isDoGainItem and CurMainPlayer and ClientCurGame and ClientCurGame:isInGame() then
          CurMainPlayer:gainItems(itemID, 1)
        end
        ShowGameTips(GetS(132), 3)
        if GetInst("UIManager"):GetCtrl("ShopWareInfo") then
          GetInst("UIManager"):GetCtrl("ShopWareInfo"):OnUpdateUI()
        end
        if GetInst("HomeLandDataManager") and data then
          GetInst("HomeLandDataManager"):UpdateBackpackByExtractItem(data)
        end
      elseif code then
        ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
      else
        ShowGameTips("csv config error or func not exist", 3)
      end
    end
    
    if isHomeLandMap and (self.itemData.itemDef.Chip == 4 or self.itemData.itemDef.Chip == 3) then
      if AccountManager:getAccountData().notifyServerConsumeItem_manor then
        code, data = AccountManager:getAccountData():notifyServerConsumeItem_manor(itemID, 1)
      end
      ExtractItem_callback(code, data, true)
    elseif not isHomeLandMap and (self.itemData.itemDef.Chip == 4 or self.itemData.itemDef.Chip == 2) then
      if AccountManager:getMultiPlayer() == 0 or IsRoomOwner() then
        code = AccountManager:getAccountData():notifyServerConsumeItem(itemID, 1)
        ExtractItem_callback(code, nil, true)
      elseif ns_shop_config2 and ns_shop_config2.Shop_ExtractItem_Switch and check_apiid_ver_conditions(ns_shop_config2.Shop_ExtractItem_Switch) then
        local function callback(ret)
          ShowLoadLoopFrame(false)
          
          print("ShopWareInfoCtrl:ExtractItem callback, ret = ", ret)
          if ret and ret.ret == 0 and ret.data and ret.data.token then
            SandboxLuaMsg.sendToHost(_G.SANDBOX_LUAMSG_NAME.GLOBAL.SHOP_EXTRASTOREITEM_TOHOST, {
              order_id = ret.data.token
            })
            threadpool:work(function()
              threadpool:wait(1)
              ExtractItem_callback(0)
            end)
          end
        end
        
        local url = g_http_root .. "miniw/mall?"
        local reqParams = {
          act = "extract_bag_item",
          item_id = itemID,
          item_num = 1
        }
        local paramStr, md5 = http_getParamMD5(reqParams)
        url = table.concat({
          url,
          paramStr,
          "&md5=",
          md5
        })
        ShowLoadLoopFrame(true, "ShopAdNpcCtrl:RefreshGoodListLogicHandle business?act=refresh_goods")
        ns_http.func.rpc(url, callback, nil, nil, true, true)
      else
        code = AccountManager:getAccountData():notifyServerConsumeItem(itemID, 1)
        if code then
          CurMainPlayer:ExtraStoreItem(2, itemID, 1)
        end
        threadpool:work(function()
          threadpool:wait(1)
          ExtractItem_callback(code)
        end)
      end
    end
    HideNoTransparentLoadLoop()
  elseif not ClientBackpack:enoughGridForItem(itemID, 1) then
    ShowGameTips(GetS(3678), 3)
  end
end

function ShopWareInfoCtrl:OnUpdateUI()
  if UpdateMiniBeanChange then
    UpdateMiniBeanChange()
  end
  if self.param and self.param.callback then
    self.param.callback()
  end
end

function ShopWareInfoCtrl:StashIsFullTips()
  MessageBox(22, GetS(7301))
  getglobal("MessageBoxFrame"):SetClientString("\228\187\147\229\186\147\229\183\178\230\187\161")
end
