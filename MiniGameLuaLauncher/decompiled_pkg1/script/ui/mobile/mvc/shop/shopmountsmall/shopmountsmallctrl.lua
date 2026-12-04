local ShopMountsMallCtrl = Class("ShopMountsMallCtrl", ClassList.UIBaseCtrl)

function ShopMountsMallCtrl:Create(param)
  return ClassList.ShopMountsMallCtrl.new(param)
end

function ShopMountsMallCtrl:Init(param)
  self.define.OPENTYPE = {}
  self.define.OPENTYPE.TEN = 10
  self.define.OPENTYPE.ONE = 1
  self.define.openType = self.define.OPENTYPE.ONE
  self.define.prizeList = {}
  self.define.previewFrame = {}
  self.define.previewFrame.maxGridNum = 50
  self.define.previewFrame.column = 4
  self.define.previewFrame.gridW = 150
  self.define.previewFrame.gridH = 200
  self.define.previewFrame.offsetY = 20
  self.define.previewFrameEffectdef = {
    [GOLDENFRUIT_ENUM.PRIZE_RANK.HIGH] = {
      path = "ui/mobile/effect/plant_item_lv33.png"
    },
    [GOLDENFRUIT_ENUM.PRIZE_RANK.MIDDLE] = {
      path = "ui/mobile/effect/plant_item_lv22.png"
    },
    [GOLDENFRUIT_ENUM.PRIZE_RANK.NORMAL] = {
      path = "ui/mobile/effect/plant_item_lv11.png"
    }
  }
end

function ShopMountsMallCtrl:Start()
  self:AddGameEvent()
end

function ShopMountsMallCtrl:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.PokedexChange, function(context)
    NewEventBridgeOldEvent(GameEventType.PokedexChange, context)
    arg1 = GameEventType.PokedexChange
    self:ShopMountsMall_OnEvent()
  end)
end

function ShopMountsMallCtrl:Refresh()
  self:LoadShopMounts()
  self.view:SetBkgScale(false)
  self:LoadRideHorseIdList()
  self:SelectRide()
  self.view:showCouponsPrice()
end

function ShopMountsMallCtrl:Show()
  self.view:SetBkgScale(false)
  self:LoadRideHorseIdList()
  self:SelectRide()
  self.view:showCouponsPrice()
end

function ShopMountsMallCtrl:Hide()
  local curhorseId = self.model:GetCurSelectRideBaseId()
  GetInst("MiniUIManager"):CloseUI("shopMountsSelectAutoGen")
  self.view:DetachRideView(curhorseId)
  GetMusicManager():PlayStoreSound2D("")
end

function ShopMountsMallCtrl:ShopMountsMall_OnEvent()
  if arg1 == "GIE_POKEDEX_CHANGE" and getglobal("ShopMountsMall"):IsShown() then
    self.view:showCouponsPrice()
  end
end

function ShopMountsMallCtrl:CloseShopMallBtnClicked()
  ShopJumpTabView(14)
end

function ShopMountsMallCtrl:LoadShopMounts()
  if not GetInst("UIManager"):GetCtrl("ShopMounts") then
    GetInst("UIManager"):Open("ShopMounts")
    GetInst("UIManager"):Close("ShopMounts")
    local ShopMountsCtr = GetInst("UIManager"):GetCtrl("ShopMounts")
    if ShopMountsCtr and ShopMountsCtr.Hide then
      ShopMountsCtr:Hide()
    end
  end
end

function ShopMountsMallCtrl:LoadRideHorseIdList()
  local ShopMountsCtr = GetInst("UIManager"):GetCtrl("ShopMounts")
  local horseIdList = ShopMountsCtr.model:GetRideHorseIdList()
  local rRideHorseIdList = {}
  for i = 1, #horseIdList do
    local unlockHorseId = self:GetHorseListByMall(horseIdList[i])
    if unlockHorseId then
      table.insert(rRideHorseIdList, unlockHorseId)
    end
  end
  self.model:SetRideHorseIdList(rRideHorseIdList)
end

function ShopMountsMallCtrl:GetHorseListByMall(horseId)
  local mountsId
  local ShopMountsCtr = GetInst("UIManager"):GetCtrl("ShopMounts")
  local level = AccountManager:getAccountData():getHorseLevel(horseId)
  level = level == -1 and 0 or level
  local storeHorseDef = DefMgr:getStoreHorseByID(horseId + level + 1)
  local hasProbabilityInfo = false
  if storeHorseDef then
    hasProbabilityInfo = self.model:UpdateMountsGiftData(horseId + level + 1)
    if storeHorseDef.BuyTipsType == 6 and hasProbabilityInfo then
      mountsId = horseId
    end
  else
    local horseDef = DefMgr:getStoreHorseByID(horseId + level)
    hasProbabilityInfo = self.model:UpdateMountsGiftData(horseId + level)
    if horseDef and horseDef.BuyTipsType == 6 and hasProbabilityInfo then
      mountsId = horseId
    end
  end
  return mountsId
end

function ShopMountsMallCtrl:setSelectRideView(horseId)
  local curhorseId = self.model:GetCurSelectRideBaseId()
  self.view:DetachRideView(curhorseId)
  self.view:SetMountsItemNumList(horseId)
  self.view:UpdateRideLeftUI(horseId)
  self.model:SetCurSelectRideBaseId(horseId)
end

function ShopMountsMallCtrl:SelectRide()
  local uin = AccountManager and AccountManager:getUin() or 0
  local storageHorseId = getkv("player_mounts_mall_select" .. uin) or 1
  local baseHorseId = 1 < storageHorseId and storageHorseId or self.model:GetRideHorseId()
  setkv("player_mounts_mall_select" .. uin, baseHorseId)
  local level = AccountManager:getAccountData():getHorseLevel(baseHorseId)
  local horseId = 0
  if level == -1 then
    horseId = baseHorseId + 1
  else
    local horseDef = DefMgr:getStoreHorseByID(baseHorseId + level + 1)
    horseId = horseDef and baseHorseId + level + 1 or baseHorseId + level
  end
  self:showMountView(horseId)
  if horseId and 0 < horseId then
    self:setSelectRideView(baseHorseId)
  end
  self.model:SetCurSelectRideId(horseId)
end

function ShopMountsMallCtrl:showMountView(curhorseId)
  local LeftRotateView = self.view:GetLeftRotateView()
  LeftRotateView:setCameraWidthFov(30)
  local scale = 1
  local horseDef = DefMgr:getHorseDef(curhorseId)
  if horseDef and horseDef.ShopUIScale > 0 then
    scale = horseDef.ShopUIScale
  end
  LeftRotateView:setCameraLookAt(0, 220, -1300, 0, 128, 0)
  LeftRotateView:setActorPosition(0, 0, -320)
end

function ShopMountsMallCtrl:RideRotateBtnMouseDown()
  self.rotateAngle = self.view:GetLeftRotateView():getRotateAngle()
end

function ShopMountsMallCtrl:RideRotateBtnMouseMove()
  local posX = self.view:GetLeftRotateView():getActorPosX()
  local posY = self.view:GetLeftRotateView():getActorPosY()
  if arg1 > posX - 170 and arg1 < posX + 170 and arg2 > posY - 410 and arg2 < posY + 30 then
    local angle = (arg1 - arg3) * 1
    if 360 < angle then
      angle = angle - 360
    end
    if angle < -360 then
      angle = angle + 360
    end
    angle = angle + self.rotateAngle
    self.view:GetLeftRotateView():setRotateAngle(angle)
  end
end

function ShopMountsMallCtrl:ChangeHorseBtnClicked()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/common_comp",
    "miniui/miniworld/c_shop",
    "miniui/miniworld/UIEditor"
  })
  GetInst("MiniUIManager"):OpenUI("shopMountsSelect", "miniui/miniworld/shopMounts", "shopMountsSelectAutoGen", {})
  self.view:SetBkgScale(true)
end

function ShopMountsMallCtrl:GetStarCouponsBtnClicked(buyNum)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/common_comp",
    "miniui/miniworld/c_shop"
  })
  GetInst("MiniUIManager"):OpenUI("buyActivityTicket", "miniui/miniworld/shopMounts", "buyActivityTicketAutoGen", {
    buyTimes = buyNum or 1
  })
end

function ShopMountsMallCtrl:OpenMountsOneBtnOnClick()
  local openType = 1
  if not self:CheckCanOpenFruit(openType) then
    return
  end
  self:OpenFruitRequire(openType)
end

function ShopMountsMallCtrl:OpenMountsTenBtnOnClick()
  local openType = 10
  if not self:CheckCanOpenFruit(openType) then
    return
  end
  self:OpenFruitRequire(openType)
end

function ShopMountsMallCtrl:CheckCanOpenFruit(openType)
  print("ShopMountsMallCtrl:CheckCanOpenFruit: openType = ", openType)
  local state = self:CheckFruitLottery(openType) or 2
  if state == 0 then
    local hasNum = self.model:GetFruitLotteryCount() or 0
    local needNum = openType - hasNum
    self:GetStarCouponsBtnClicked(needNum)
    return false
  elseif 1 < state then
    return false
  end
  if AccountManager.is_iteminfo_full and AccountManager:is_iteminfo_full() then
    StashIsFullTips_Homechest()
    return false
  end
  return true
end

function ShopMountsMallCtrl:CheckFruitLottery(needNum)
  local hasNum = self.model:GetFruitLotteryCount()
  if needNum <= hasNum then
    return 1
  end
  if getkv("autoBuyfirework_fruit") == 1 then
    return self:AutoBuyFireworkFruit(needNum - hasNum, needNum)
  else
    return 0
  end
end

function ShopMountsMallCtrl:AutoBuyFireworkFruit(needNum, openNum)
  local minicoinNum = AccountManager:getAccountData():getMiniCoin()
  local price = 20
  local itemid = 12752
  local needMini = needNum * price
  if minicoinNum >= needMini then
    local function callback(ret)
      ActivityTriggerReportEvent(3002, needNum)
      
      HideNoTransparentLoadLoop()
      if ret and ret.ret == 0 then
        self:OpenFruitRequire(openNum)
      else
        ShowGameTipsWithoutFilter(GetS(70771), 3)
      end
    end
    
    local url = g_http_root .. "miniw/welfare?"
    local reqParams = {
      act = "buy_mount_lotterites",
      buy_times = needNum
    }
    local paramStr, md5 = http_getParamMD5(reqParams)
    url = table.concat({
      url,
      paramStr,
      "&md5=",
      md5
    })
    ShowNoTransparentLoadLoop()
    ns_http.func.rpc(url, callback, nil, nil, true, true)
  else
    local lackNum = needMini - minicoinNum
    local cost, buyNum = GetPayRealCost(lackNum)
    local text = GetS(453, cost, buyNum)
    StoreMsgBox(6, text, GetS(456), -3, lackNum, needMini, nil, NotEnoughMiniCoinCharge, cost)
    return 2
  end
end

function ShopMountsMallCtrl:OpenFruitRequire(openType)
  self.define.openType = openType
  self.define.prizeList = {}
  local horseId = self.model:GetCurSelectRideId()
  
  local function callback(ret)
    print("OpenFruitBtnOnClick:callback:")
    print(ret)
    local ctrl = GetInst("UIManager"):GetCtrl("ShopMountsMall")
    local horseBaseId = ctrl.model:GetCurSelectRideBaseId()
    if horseId and 1 < horseId then
      local oID = openType == ctrl.define.OPENTYPE.TEN and "Buy_10" or "Buy_1"
      local event = ret and ret.ret == 0 and "purchase_succeed" or "purchase_failed"
      standReportEvent(607, "MINI_MY_HOMELAND_NEWCHOICE", oID, event, {standby1 = horseId})
    end
    if ret and ret.ret == 0 then
      threadpool:work(function()
        if openType == ctrl.define.OPENTYPE.TEN then
          ActivityTriggerReportEvent(3009, 1)
        end
        ActivityTriggerReportEvent(3001, openType)
        if openType == self.define.OPENTYPE.ONE then
          local taskMgr = GetInst("UserTaskTriggerManager")
          print("\230\137\167\232\161\140\229\141\149\230\138\189\228\187\187\229\138\161\232\167\166\229\143\145")
          taskMgr:TriggerUserTask(UserTaskReportType.UserTaskReportType_LotteryMountOnce, nil, 1)
        elseif openType == self.define.OPENTYPE.TEN then
          local taskMgr = GetInst("UserTaskTriggerManager")
          print("\230\137\167\232\161\140\229\141\129\232\191\158\230\138\189\229\165\150\228\187\187\229\138\161\232\167\166\229\143\145")
          taskMgr:TriggerUserTask(UserTaskReportType.UserTaskReportType_LotteryMountTen, nil, 1)
        end
        local rewards = ret.data.items or {}
        self.define.prizeList = rewards
        threadpool:wait(1)
        HideNoTransparentLoadLoop()
        self.view:SetRewardDisplayFrameVisible(true, rewards)
        self.view:setHoresCostTxt(horseBaseId)
      end)
    else
      ShowGameTipsWithoutFilter(GetS(70771), 3)
    end
  end
  
  print("OpenFruitBtnOnClick:")
  local url = g_http_root .. "miniw/welfare?"
  local giftData = self.model:GetMountsGiftData(horseId)
  local reqParams = {
    act = "welfare_gift_buy_mount",
    buy_id = giftData.giftitem_id,
    buy_times = tonumber(openType)
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = table.concat({
    url,
    paramStr,
    "&md5=",
    md5
  })
  print("url_ = ", url)
  ShowNoTransparentLoadLoop()
  ns_http.func.rpc(url, callback, nil, nil, true, true)
  local horseId = self.model:GetCurSelectRideId()
  if horseId and 1 < horseId then
    local oID = openType == self.define.OPENTYPE.TEN and "Buy_10" or "Buy_1"
    standReportEvent(607, "MINI_MY_HOMELAND_NEWCHOICE", oID, "click", {standby1 = horseId})
  end
end

function ShopMountsMallCtrl:RewardDisplayConfirm_OnClicked(cell)
  self.view:SetRewardDisplayFrameVisible(false)
  self:showMountsProgressTips()
end

function ShopMountsMallCtrl:showMountsProgressTips()
  local horseId, horseNum, targetHoresAddNum = self:JudgeMaximumMountsNum()
  if horseId == 0 then
    return
  end
  local horseBaseId = self.model:GetCurSelectRideBaseId()
  local level = AccountManager:getAccountData():getHorseLevel(horseBaseId)
  level = level == -1 and 1 or level + 1
  local horseDef = DefMgr:getStoreHorseByID(horseId + level)
  if horseDef ~= nil then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common",
      "miniui/miniworld/common_comp",
      "miniui/miniworld/c_shop"
    })
    GetInst("MiniUIManager"):OpenUI("shopMountsProgressTips", "miniui/miniworld/shopMounts", "shopMountsProgressTipsAutoGen", {
      mountsId = horseId,
      mountsNum = horseNum,
      mountsAddNum = targetHoresAddNum
    })
  end
end

function ShopMountsMallCtrl:JudgeMaximumMountsNum()
  local targetHoresId = 0
  local targetHoresAddNum = 0
  local items = {}
  for k, v in ipairs(self.define.prizeList) do
    for id, num in pairs(v) do
      items[id] = (items[id] or 0) + num
    end
  end
  local horseNum = 0
  for ItemID, ItemNum in pairs(items) do
    local horseId = self:GetBaseHorseIdByItemId(ItemID)
    if horseId then
      local hasNum = self.view:GetMountsItemNum(ItemID)
      if horseNum < hasNum then
        targetHoresId = horseId
        targetHoresAddNum = ItemNum
        horseNum = hasNum
      end
    end
  end
  return targetHoresId, horseNum, targetHoresAddNum
end

function ShopMountsMallCtrl:GetBaseHorseIdByItemId(ItemID)
  local baseHorseId
  local num = DefMgr:getStoreHorseNum()
  for i = 1, num do
    local storeHorseDef = DefMgr:getStoreHorseByIndex(i - 1)
    if storeHorseDef and storeHorseDef.Show ~= 1 and ItemID == storeHorseDef.UnlockItemID then
      baseHorseId = storeHorseDef.BaseHorseID
      break
    end
  end
  if ItemID == 25009 then
    local uin = AccountManager and AccountManager:getUin() or 0
    baseHorseId = getkv("player_mounts_mall_select" .. uin) or 0
  end
  return baseHorseId
end

function ShopMountsMallCtrl:OpenPreviewFrame()
  local horseId = self.model:GetCurSelectRideId()
  local previewPrizeList = self.model:GetPrizeList(horseId)
  local needShowProbability, _ = self.model:GetProbabilityInfo(horseId)
  self.view:OpenPreviewFrame(previewPrizeList, needShowProbability)
end

function ShopMountsMallCtrl:ClosePreviewFrame()
  self.view:ClosePreviewFrame()
end

function ShopMountsMallCtrl:ProbabilityOnClick()
  local horseId = self.model:GetCurSelectRideId()
  local _, probabilityList, probabilityRule = self.model:GetProbabilityInfo(horseId)
  self.view:changeProbabilityFrameRule(probabilityRule)
  self.view:OpenProbabilityFrame(probabilityList)
end

function ShopMountsMallCtrl:CloseProbabilityBtnOnClick()
  self.view:CloseProbabilityFrame()
end

function ShopMountsMallCtrl:JumpToShopMounts()
  local mountsId = self.model:GetCurSelectRideBaseId()
  ShopJumpTabView(4)
  GetInst("UIManager"):GetCtrl("ShopMounts"):SetSelectHorse(mountsId, nil, nil, nil, true)
end
