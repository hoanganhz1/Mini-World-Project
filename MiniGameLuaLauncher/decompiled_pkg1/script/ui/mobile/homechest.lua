local Dry_Water_Max = 9
local Lack_Water_Max = 60
local Full_Water_Max = 100
local DAY_RECEIVE_TIP_MAXNUM = 5
local MONTH_RECEIVE_TIP_MAXNUM = 30
local DAY_SEND_TIP_MAXNUM = 20
local RETRY_ADDNUM_MAXNUM = 5
local IsInFriendChest = false
local ShowChestFriendUin = 0
local IsChestTreeExpChange = false
local IsLoveLevelProgressChange = false
local CurPlantExp = -1
local lotteryGoldenFruitNum = 0
local ChestReqType = 0
local CurModelID = 15001
local LevelLoveDelayTime = 0.5
local IsDelayTime = false
local IsShowLevelLove = false
local EnterFriendChestPre_LevelLoveIsShow = false
local IsSetLoveRightPosition = false
local getglobal = _G.getglobal
local is_show_frame = false
local is_from_shop = -1
local stayTime = 0
IsChestTreeModelLevelUp = false
IsChestTreeLevelUp = false
RechargeSrc = nil
RechargeStr = nil
CurPlaneLv = 0
local Page_Goods_Max_Num = 50
local t_GoodsList = {}
local goodsInfo = {}
local goodsIndex = 0
local traderShowTime = 0

function AboutBusinessManFunc()
  local showTimeOut = AccountManager:get_chest_traderdef().ShowTimeOut
  local goodInfo = AccountManager:get_chest_trader_info()
  local st = AccountManager:getSvrTime()
  goodsInfo = goodInfo
  traderShowTime = showTimeOut + goodInfo.ShowTime - st
end

function SetStatisticRechargeSrc(src, str)
  RechargeSrc = src
  RechargeStr = str
end

function StashIsFullTips_Homechest()
  local strType = MessageBoxEx(2, GetS(7301), "")
  if strType and strType == "ok" then
    getglobal("HomeChestFrame"):Hide()
    Show2HomeChestFrame = true
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    ShopJumpTabView(shoptabDta.warehouse, 2)
  end
end

function HomeChestFrameBackBtn_OnClick()
  if IsInFriendChest then
    IsInFriendChest = false
    if not IsMyHomeMap() and ClientCurGame:isInGame() then
      getglobal("HomeChestFrame"):Hide()
      ShowHomeMainUI()
      getglobal("GongNengFrame"):Hide()
    else
      SetPlantLevelProcess()
      ShowChestFriendUin = 0
      local level = this:GetClientUserData(0)
      this:SetClientUserData(0, 0)
      UpdateHomeChestInfo2BackFriend(level)
      EnterFriendChestHideRoleInfo()
      ShowNextFriendChestBtn(false)
      HomeChestFrameShowNpcView()
      if EnterFriendChestPre_LevelLoveIsShow == true then
        getglobal("HomeChestFrameLove"):Show()
        EnterFriendChestPre_LevelLoveIsShow = false
      end
    end
  else
    StopCalcStayHomeChestTime()
    standReportEvent("605", "MINI_MY_HOMELAND_FRUIT_TOP", "Close", "click", {
      standby1 = tostring(stayTime)
    })
    getglobal("HomeChestFrame"):Hide()
    if not ClientCurGame:isInGame() then
      local shopCtr = GetInst("UIManager"):GetCtrl("Shop")
      if shopCtr and is_from_shop == shopCtr.define.tabType.mounts then
        ShopJumpTabView(shopCtr.define.tabType.mounts, 1)
      elseif g_lobbyOpenHomeChest then
        if g_lobbyShowParam then
          ShowLobby({
            notRefresh = true,
            selectOwid = g_lobbyShowParam.EnterWorldId
          })
        end
        g_lobbyShowParam = {}
        g_lobbyOpenHomeChest = false
      else
        ShowMiniLobby()
      end
    elseif IsInHomeLandMap() and IsInHomeLandMap() then
      ShowHomeMainUI()
      getglobal("GongNengFrame"):Hide()
    else
      getglobal("GongNengFrame"):Show()
    end
  end
  if gPCE_IsNeedReturn() then
    print("[\228\184\170\228\186\186\228\184\173\229\191\131]\229\133\179\233\151\173\229\174\182\229\155\173\230\158\156\229\174\158\239\188\140\232\183\179\232\189\172\229\155\158\229\142\187")
    JumpToPlayerCenter()
  end
end

function HomeChestFrameMiniBean_OnClick()
  if getglobal("BeanConvertFrame"):IsShown() then
    getglobal("BeanConvertFrame"):Hide()
  else
    getglobal("BeanConvertFrame"):Show()
  end
end

function HomeChestFrameMiniCoin_OnClick()
  getglobal("HomeChestFrame"):Hide()
  local shoptabDta = GetInst("ShopDataManager"):getTabData()
  ShopJumpTabView(shoptabDta.recharge, 2)
end

function HomeChestFrameStarCoupons_OnClick()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/common_comp",
    "miniui/miniworld/c_shop"
  })
  GetInst("MiniUIManager"):OpenUI("buyActivityTicket", "miniui/miniworld/shopMounts", "buyActivityTicketAutoGen", {})
end

function HomeChestFramePokedexBtn_OnClick()
  standReportEvent("605", "MINI_MY_HOMELAND_FRUITINTERFACE", "PictorialBook", "click")
  getglobal("PokedexFrame"):Show()
end

function HomeChestFrameStashBtn_OnClick()
  standReportEvent("605", "MINI_MY_HOMELAND_FRUITINTERFACE", "StoreHouse", "click")
  standReportEvent("2201", "WAREHOUSE_TOP", "-", "view")
  getglobal("HomeChestFrame"):Hide()
  Show2HomeChestFrame = true
  local shoptabDta = GetInst("ShopDataManager"):getTabData()
  ShopJumpTabView(shoptabDta.warehouse, 2)
end

function HomeChestFrameFriendBtn_OnClick()
  standReportEvent("605", "MINI_MY_HOMELAND_FRUITINTERFACE", "Fruit_Friends_List_Button", "click")
  this:Hide()
  getglobal("HomeChestFrameFriend"):Show()
  if GetInst("MiniUIManager") then
    GetInst("MiniUIManager"):PushUIViewToHistory("HomeChestFrameFriend", {enableEscapeClose = true, onAccelKey_Escape = HomeChestFrameFriendListCloseBtn_OnClick}, true, true)
  end
end

local t_InteractivePos = {
  {
    angle = 0,
    wx = 18,
    wy = 13,
    addOffset = 2,
    scale = 1,
    addScale = -0.1
  },
  {
    angle = 30,
    wx = 20,
    wy = 10,
    addOffset = 2,
    scale = 1,
    addScale = -0.1
  },
  {
    angle = 140,
    wx = 27,
    wy = 10,
    addOffset = 2,
    scale = 1,
    addScale = -0.1
  },
  {
    angle = 0,
    wx = 30,
    wy = 13,
    addOffset = 2,
    scale = 1,
    addScale = -0.1
  }
}

function HomeChestFrame_OnLoad()
  MiniLog("HomeChestFrame_OnLoad")
  local progressBar = getglobal("HomeChestFrameLoveProgressBar")
  progressBar:SetValue(0)
  local plantView = getglobal("HomeChestFramePlantView")
  plantView:setCameraWidthFov(30)
  plantView:setCameraLookAt(0, 220, -1200, 0, 128, 0)
  plantView:setActorPosition(-220, 0, -320)
  for i = 1, 4 do
    local interactive = getglobal("HomeChestFrameInteractive" .. i)
    local bkg = getglobal("HomeChestFrameInteractive" .. i .. "Bkg")
    local water = getglobal("HomeChestFrameInteractive" .. i .. "Water")
    local worms = getglobal("HomeChestFrameInteractive" .. i .. "Worms")
    bkg:SetAngle(t_InteractivePos[i].angle)
    if i == 3 then
      bkg:MirrorVertically()
    end
    if i == 4 then
      bkg:MirrorHorizontally()
    end
    water:SetPoint("topleft", interactive:GetName(), "topleft", t_InteractivePos[i].wx, t_InteractivePos[i].wy)
    worms:SetPoint("topleft", interactive:GetName(), "topleft", t_InteractivePos[i].wx, t_InteractivePos[i].wy)
  end
  getglobal("HomeChestFrameStarCouponsIcon"):SetTexture("items/icon10012.png", true)
  lotteryGoldenFruitNum = AccountManager:getAccountData():getAccountItemNum(10011)
  if 0 < lotteryGoldenFruitNum then
    getglobal("HomeChestFrameFruit1BeanIcon"):SetTexture("items/icon10011.png", true)
  end
  HomeChestFrame_AddGameEvent()
  this:setUpdateTime(0.05)
end

function HomeChestFrame_AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.MiniCoinChange, function(context)
    NewEventBridgeOldEvent(GameEventType.MiniCoinChange, context)
    arg1 = GameEventType.MiniCoinChange
    HomeChestFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.UpdateChestTree, function(context)
    NewEventBridgeOldEvent(GameEventType.UpdateChestTree, context)
    arg1 = GameEventType.UpdateChestTree
    threadpool:work(function()
      HomeChestFrame_OnEvent()
    end)
  end)
  SubscribeGameEvent(nil, GameEventType.VisitBuddyChest, function(context)
    NewEventBridgeOldEvent(GameEventType.VisitBuddyChest, context)
    arg1 = GameEventType.VisitBuddyChest
    HomeChestFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.MiniBeanChange, function(context)
    NewEventBridgeOldEvent(GameEventType.MiniBeanChange, context)
    arg1 = GameEventType.MiniBeanChange
    HomeChestFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.PokedexChange, function(context)
    NewEventBridgeOldEvent(GameEventType.PokedexChange, context)
    arg1 = GameEventType.PokedexChange
    HomeChestFrame_OnEvent()
  end)
end

function HomeChestFrame_OnEvent()
  if arg1 == "GE_UPDATE_CHEST_TREE" then
    local ges = GameEventQue:getCurEvent()
    local results = ges.body.updatechesttree.result
    
    local function canJump()
      if GetInst("UIManager"):GetCtrl("Shop", "uiCtrlOpenList") and not getglobal("ShopWareInfo"):IsShown() then
        return true
      end
      if IsMiniLobbyShown() then
        return true
      end
      if IsLobbyShown() then
        return true
      end
      if IsInHomeLandMap and IsInHomeLandMap() and (GetIWorldConfig():getGameData("hideui") == 1 or GetInst("UIManager"):GetCtrl("HomeMain", "uiCtrlOpenList")) then
        return true
      end
      local jumpFrames = {
        "MiniWorksFrame",
        "FriendFrame"
      }
      for i = 1, #jumpFrames do
        if getglobal(jumpFrames[i]):IsShown() then
          return true
        end
      end
      return false
    end
    
    local function hideFrames()
      is_from_shop = -1
      if GetInst("UIManager"):GetCtrl("Shop", "uiCtrlOpenList") then
        local shopCtr = GetInst("UIManager"):GetCtrl("Shop")
        local curTabType = shopCtr.model:GetCurTabType()
        if curTabType == shopCtr.define.tabType.mounts then
          is_from_shop = shopCtr.define.tabType.mounts
        end
        shopCtr:CloseBtnClicked()
      end
      HideMiniLobby()
      HideLobby()
      if GetInst("UIManager"):GetCtrl("HomeMain", "uiCtrlOpenList") then
        GetInst("UIManager"):Close("HomeMain")
      end
      local needHideFrames = {
        "MiniWorksFrame",
        "FriendFrame"
      }
      for i = 1, #needHideFrames do
        local frame = getglobal(needHideFrames[i])
        if frame:IsShown() then
          getglobal(needHideFrames[i]):Hide()
        end
      end
    end
    
    MiniLog("invoke can jump judge")
    local isCanJump = canJump()
    MiniLog("HomeChestFrame_OnEvent can jump is", isCanJump)
    if isCanJump then
      if getglobal("LoadLoopFrame"):IsShown() then
        ShowLoadLoopFrame(false)
      end
      local ge = GameEventQue:getCurEvent()
      local result = ge.body.updatechesttree.result
      MiniLog("ge.body.updatechesttree.result is", result)
      if result == 1 then
        if GetFcmRate() == 0 then
          ShowAntiAddictionMsg(GetS(3693))
        else
          local homeFrameObj = getglobal("HomeChestFrame")
          if not homeFrameObj:IsShown() then
            is_show_frame = true
            MiniLog("HomeChestFrame Show ")
            local ret = GetInst("UIManager"):ShowWithPkgCheck("HomeChestFrame")
            if ret then
              hideFrames()
            end
            if EnterFriendHomeLandChestUin then
              FriendChestBtnTemplate_OnClick(EnterFriendHomeLandChestUin)
              EnterFriendHomeLandChestUin = nil
            end
          end
        end
      elseif result == 0 then
        if t_ErrorCodeToString then
          ShowGameTips(GetS(t_ErrorCodeToString[result]), 3)
        else
          ShowGameTips(StringDefCsv:get(146), 3)
        end
      elseif result == 17000 then
        if t_ErrorCodeToString then
          ShowGameTips(GetS(t_ErrorCodeToString[result]), 3)
        else
          ShowGameTips(StringDefCsv:get(146), 3)
        end
      end
    elseif getglobal("HomeChestFrame"):IsShown() then
      local ge = GameEventQue:getCurEvent()
      local result = ge.body.updatechesttree.result
      if result == 1 then
        if getglobal("LoadLoopFrame"):IsShown() then
          ShowLoadLoopFrame(false)
        end
        UpdateHomeChestInfo(false)
      elseif t_ErrorCodeToString then
        ShowGameTips(GetS(t_ErrorCodeToString[result]), 3)
      else
        ShowGameTips(StringDefCsv:get(146), 3)
      end
    end
  elseif arg1 == "GE_VISIT_BUDDY_CHEST" then
    if getglobal("HomeChestFrameFriend"):IsShown() or getglobal("HomeChestFrameNextFriendBtn"):IsShown() or getglobal("HomeChestFrame"):IsShown() then
      local ge = GameEventQue:getCurEvent()
      local uin = ge.body.buddychest.uin
      if uin == 0 then
        if getglobal("LoadLoopFrame"):IsShown() then
          ShowLoadLoopFrame(false)
        end
        if not IsInFriendChest then
          ShowChestFriendUin = 0
        end
        ShowGameTips(GetS(384), 3)
      elseif uin == ShowChestFriendUin then
        if getglobal("LoadLoopFrame"):IsShown() then
          ShowLoadLoopFrame(false)
        end
        IsInFriendChest = true
        HideAllChestAttentionCheck()
        getglobal("HomeChestFrameFriend"):Hide()
        local curLevel = HomeChestMgr:getBuddyChestTreeLevel()
        getglobal("HomeChestFrameBackBtn"):SetClientUserData(0, curLevel)
        UpdateFriendHomeChestInfo(ge.body.buddychest.level, uin)
        ShowNextFriendChestBtn(true)
      end
    end
  elseif arg1 == "GIE_MINICOIN_CHANGE" then
    if getglobal("HomeChestFrame"):IsShown() then
      local num = AccountManager:getAccountData():getMiniCoin()
      local oldNum = tonumber(getglobal("HomeChestFrameMiniCoinFont"):GetText())
      getglobal("HomeChestFrameMiniCoinFont"):SetText(num)
      if num > oldNum then
        getglobal("HomeChestFrameMiniCoinUvA"):SetUVAnimation(60, false)
      end
    end
  elseif arg1 == "GIE_MINIBEAN_CHANGE" then
    if getglobal("HomeChestFrame"):IsShown() then
      local beanNum = AccountManager:getAccountData():getMiniBean()
      local oldNum = tonumber(getglobal("HomeChestFrameMiniBeanFont"):GetText())
      getglobal("HomeChestFrameMiniBeanFont"):SetText(beanNum)
      if beanNum > oldNum then
        getglobal("HomeChestFrameMiniBeanUvA"):SetUVAnimation(60, false)
      end
    end
  elseif arg1 == "GIE_POKEDEX_CHANGE" then
    local nowNum = AccountManager:getAccountData():getAccountItemNum(10011)
    local lotteryGoldenFruitChange = false
    if lotteryGoldenFruitNum ~= nowNum then
      lotteryGoldenFruitNum = nowNum
      lotteryGoldenFruitChange = true
    end
    if getglobal("HomeChestFrame"):IsShown() then
      local lotteryFruitNum = AccountManager:getAccountData():getAccountItemNum(10012)
      local oldNum = tonumber(getglobal("HomeChestFrameStarCouponsFont"):GetText())
      getglobal("HomeChestFrameStarCouponsFont"):SetText(lotteryFruitNum)
      if lotteryFruitNum > oldNum then
        getglobal("HomeChestFrameStarCouponsUvA"):SetUVAnimation(60, false)
      end
      if lotteryGoldenFruitChange then
        local fruit1BeanIcon = getglobal("HomeChestFrameFruit1BeanIcon")
        local fruit1Price = getglobal("HomeChestFrameFruit1Price")
        if 0 < lotteryGoldenFruitNum then
          fruit1BeanIcon:SetTexture("items/icon10011.png", true)
          fruit1Price:SetText(GetS(30218))
        else
          fruit1BeanIcon:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
          fruit1BeanIcon:SetTexUV("icon_bean")
          local fruitDef = DefMgr:getFruitDef(1)
          if fruitDef == nil then
            return
          end
          fruit1Price:SetText(fruitDef.OpCost)
        end
      end
    end
  end
end

function IsSelfChest()
  local isSelf = false
  if ShowChestFriendUin == 0 or AccountManager and AccountManager:getUin() == ShowChestFriendUin then
    isSelf = true
  end
  return isSelf
end

function ShowLevelLoveFrame()
  if getglobal("HomeChestFrame"):IsShown() then
    local content = getglobal("HomeChestFrameLove")
    local baoxiangInfo = AccountManager:get_chest_baoxianginfo()
    local progressBar = getglobal("HomeChestFrameLoveProgressBar")
    if baoxiangInfo.status == "weilingqu" then
      if not content:IsShown() and IsSelfChest() then
        content:Show()
      else
        EnterFriendChestPre_LevelLoveIsShow = true
      end
      local CurHomeChestDef = baoxiangInfo.def
      local progressPencent = string.format("%0.2f", baoxiangInfo.tick / CurHomeChestDef.Time)
      progressBar:SetValue(progressPencent)
    elseif baoxiangInfo.status == "kelingqu" then
      if not content:IsShown() and IsSelfChest() then
        content:Show()
      else
        EnterFriendChestPre_LevelLoveIsShow = true
      end
      progressBar:SetValue(1)
      local loveUvA = getglobal("HomeChestFrameLoveProgressBarUvA")
      if not loveUvA:IsShown() then
        loveUvA:Show()
        loveUvA:SetSize(129, 129)
        loveUvA:SetUVAnimation(30, true)
      end
    else
      content:Hide()
    end
  end
end

function UpdateHomeChestInfo2BackFriend(level)
  HeadCtrl:CurrentHeadIcon("HomeChestFrameRoleInfoHeadBtnIcon")
  HeadFrameCtrl:CurrentHeadFrame("HomeChestFrameRoleInfoHeadBtnIconFrame")
  getglobal("HomeChestFrameRoleInfoName"):SetText(ReplaceFilterString(AccountManager:getNickName()))
  getglobal("HomeChestFrameRoleInfoUin"):SetText(GetS(359) .. GetMyUin())
  local uiVipIcon1 = getglobal("HomeChestFrameRoleInfoVipIcon1")
  local uiVipIcon2 = getglobal("HomeChestFrameRoleInfoVipIcon2")
  local vipDispInfo = UpdateAccountVipIcons(uiVipIcon1, uiVipIcon2)
  getglobal("HomeChestFrameRoleInfoName"):SetPoint("topleft", "HomeChestFrameRoleInfo", "topleft", 80 + vipDispInfo.nextUiOffsetX, 16)
  getglobal("HomeChestFrameLevel"):Show()
  getglobal("HomeChestFramePlantInfo"):Show()
  local chestTreeInfo = HomeChestMgr:getSelfChestTreeInfo()
  if level ~= chestTreeInfo.level then
    local view = getglobal("HomeChestFramePlantView")
    local plantBody = view:getActorBody(1)
    if plantBody then
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        view:detachActorBody(plantBody, 1)
      else
        plantBody:detachUIModelView(view, 1)
      end
    end
    plantBody = UIActorBodyManager:getPlantBody(GetPlantModelID(chestTreeInfo.level), false)
    if plantBody then
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        view:attachActorBody(plantBody, 1)
      else
        plantBody:attachUIModelView(view, 1)
      end
      view:playActorAnim(100200, 1)
    end
  end
  local water = chestTreeInfo.water
  local waterNum = 0
  if water <= 20 then
    waterNum = 3
  elseif water <= 40 then
    waterNum = 2
  elseif water <= 60 then
    waterNum = 1
  end
  for i = 1, 4 do
    local interactive = getglobal("HomeChestFrameInteractive" .. i)
    local waterIcon = getglobal("HomeChestFrameInteractive" .. i .. "Water")
    local wormsIcon = getglobal("HomeChestFrameInteractive" .. i .. "Worms")
    if i <= waterNum then
      interactive:Show()
      waterIcon:Show()
      wormsIcon:Hide()
    else
      interactive:Hide()
      waterIcon:Hide()
      wormsIcon:Hide()
    end
  end
  for i = 1, 5 do
    local fruit = getglobal("HomeChestFrameFruit" .. i)
    if i <= chestTreeInfo.chestNum and IsSelfChest() then
      fruit:Show()
    else
      fruit:Hide()
    end
  end
  local param = {
    isMyselfHome = true,
    fruitNum = chestTreeInfo.chestNum
  }
  GoldenFruitDetailInterface:UpdateGolderFruit(param)
end

function UpdateFriendHomeChestInfo(level, uin)
  local buddyDetail = BuddyManager:getBuddyDetailByUin(uin)
  if buddyDetail ~= nil then
    HeadCtrl:CurrentHeadIcon("HomeChestFrameRoleInfoHeadBtnIcon")
    HeadFrameCtrl:CurrentHeadFrame("HomeChestFrameRoleInfoHeadBtnIconFrame")
    getglobal("HomeChestFrameRoleInfoName"):SetText(ReplaceFilterString(buddyDetail.nickname))
    getglobal("HomeChestFrameRoleInfoUin"):SetText(GetS(359) .. uin)
    local vipInfo = buddyDetail.vipinfo
    local uiVipIcon1 = getglobal("HomeChestFrameRoleInfoVipIcon1")
    local uiVipIcon2 = getglobal("HomeChestFrameRoleInfoVipIcon2")
    local vipDispInfo = UpdateVipIcons(vipInfo, uiVipIcon1, uiVipIcon2)
    getglobal("HomeChestFrameRoleInfoName"):SetPoint("topleft", "HomeChestFrameRoleInfo", "topleft", 80 + vipDispInfo.nextUiOffsetX, 16)
  end
  getglobal("HomeChestFrameLevel"):Hide()
  getglobal("HomeChestFramePlantInfo"):Hide()
  local chestTreeInfo = HomeChestMgr:getSelfChestTreeInfo()
  local curLevel = HomeChestMgr:getBuddyChestTreeLevel()
  local view = getglobal("HomeChestFramePlantView")
  if level ~= 0 and curLevel ~= level then
    local plantBody = view:getActorBody(1)
    if plantBody then
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        view:detachActorBody(plantBody, 1)
      else
        plantBody:detachUIModelView(view, 1)
      end
    end
  end
  if curLevel ~= chestTreeInfo.level then
    local plantBody = view:getActorBody(1)
    if plantBody then
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        view:detachActorBody(plantBody, 1)
      else
        plantBody:detachUIModelView(view, 1)
      end
    end
  end
  local plantBody = UIActorBodyManager:getPlantBody(GetPlantModelID(curLevel), false)
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    view:attachActorBody(plantBody, 1)
  else
    plantBody:attachUIModelView(view, 1)
  end
  view:playActorAnim(100200, 1)
  local textdata = friendservice.myfriendHomes
  local waterNum = AccountManager:getWater(uin)
  local wormsNum = AccountManager:getWorms(uin)
  for i = 1, 4 do
    local interactive = getglobal("HomeChestFrameInteractive" .. i)
    local water = getglobal("HomeChestFrameInteractive" .. i .. "Water")
    local worms = getglobal("HomeChestFrameInteractive" .. i .. "Worms")
    if AccountManager:can_water(uin) or AccountManager:can_bug(uin) then
      interactive:Show()
      if i <= waterNum then
        water:Show()
        worms:Hide()
        standReportEvent("605", "MINI_MY_HOMELAND_FRIEND", "Watering", "view")
      elseif i <= waterNum + wormsNum then
        water:Hide()
        worms:Show()
        standReportEvent("605", "MINI_MY_HOMELAND_FRIEND", "Lnsecticidal", "view")
      else
        interactive:Hide()
      end
    else
      interactive:Hide()
    end
  end
  for i = 1, 5 do
    local fruit = getglobal("HomeChestFrameFruit" .. i)
    fruit:Hide()
  end
  local param = {isMyselfHome = false}
  GoldenFruitDetailInterface:UpdateGolderFruit(param)
  EnterFriendChestShowRoleInfo()
end

local ModelLevelUpEffectTime = 1
local LevelUpUvA1Time = 1.2
local LevelLoveTime = 2
local WaitSetExpTime = 0
local t_OpenGrowUpAddOffset = {
  1,
  1,
  1,
  1,
  1
}
local t_ADTipsAddOffset = {
  1,
  1,
  1,
  1,
  1
}
local t_FruitRipeAddOffset = {
  1,
  1,
  1,
  1,
  1
}

function HomeChestFrame_OnUpdate()
  local chestInfosNum = HomeChestMgr:getChestInfosNum()
  for i = 1, chestInfosNum do
    local chestInfo = HomeChestMgr:getChestInfo(i - 1)
    if chestInfo.type ~= 1 and chestInfo.state == 1 then
      local timeFont = getglobal("HomeChestFrameFruit" .. i .. "TimeFont")
      local time = chestInfo.time - AccountManager:getSvrTime()
      if 0 < time then
        local hour = math.floor(time / 3600)
        local remain = time - hour * 3600
        local minute = math.floor(remain / 60)
        local seconds = remain - minute * 60
        if 0 < hour and hour < 10 then
          hour = "0" .. hour
        end
        if 0 <= minute and minute < 10 then
          minute = "0" .. minute
        end
        if 0 <= seconds and seconds < 10 then
          seconds = "0" .. seconds
        end
        local text = hour .. ":" .. minute
        if hour == 0 then
          text = minute .. ":" .. seconds
        else
          text = text .. ":" .. seconds
        end
        timeFont:SetText(text)
      else
        UpdateFruit2Ripe(i)
      end
    elseif chestInfo.type == 1 then
    end
    local fruit = getglobal("HomeChestFrameFruit" .. i)
    local openGrowUp = getglobal(fruit:GetName() .. "OpenGrowUp")
    if openGrowUp:IsShown() then
      local offsetY = openGrowUp:GetAnchorOffsetY() + t_OpenGrowUpAddOffset[i]
      if -5 <= offsetY then
        t_OpenGrowUpAddOffset[i] = -1
      elseif offsetY < -15 then
        t_OpenGrowUpAddOffset[i] = 2
      end
      openGrowUp:SetPoint("bottom", fruit:GetName(), "top", 0, offsetY)
    end
    local adTips = getglobal(fruit:GetName() .. "ADTips")
    if adTips:IsShown() then
      local offsetY = getglobal("HomeChestFrameFruit1ADTips"):GetAnchorOffsetY() + t_ADTipsAddOffset[i]
      if 2 < offsetY then
        t_ADTipsAddOffset[i] = -1
      elseif offsetY < -16 then
        t_ADTipsAddOffset[i] = 2
      end
      adTips:SetPoint("bottom", fruit:GetName(), "top", 0, offsetY)
    end
    if chestInfo.type ~= 1 and GetFruitRealState(chestInfo) == 2 then
      local icon = getglobal(fruit:GetName() .. "Icon")
      local offsetY = icon:GetAnchorOffsetY() + t_FruitRipeAddOffset[i]
      if 2 < offsetY + 20 then
        t_FruitRipeAddOffset[i] = -1
      elseif offsetY + 20 < -2 then
        t_FruitRipeAddOffset[i] = 1
      end
      icon:SetPoint("center", fruit:GetName(), "center", 0, offsetY)
      SetMatureFruit(fruit:GetName(), true, nil)
    end
    if chestInfo.type == 1 then
      local chestTreeInfo = HomeChestMgr:getSelfChestTreeInfo()
      if nil ~= AccountManager.check_chest_bonus and AccountManager:check_chest_bonus() then
        local icon = getglobal(fruit:GetName() .. "Icon")
        local offsetY = icon:GetAnchorOffsetY() + t_FruitRipeAddOffset[i]
        if 2 < offsetY + 20 then
          t_FruitRipeAddOffset[i] = -1
        elseif offsetY + 20 < -2 then
          t_FruitRipeAddOffset[i] = 1
        end
        icon:SetPoint("center", fruit:GetName(), "center", 0, offsetY)
      end
    end
  end
  if ModelLevelUpEffectTime < 1 then
    ModelLevelUpEffectTime = ModelLevelUpEffectTime + arg1
    if 1 <= ModelLevelUpEffectTime then
      ModelLevelUpEffectTime = 1
      if not IsInFriendChest then
        local chestTreeInfo = HomeChestMgr:getSelfChestTreeInfo()
        if chestTreeInfo ~= nil and chestTreeInfo.level <= 50 then
          local view = getglobal("HomeChestFramePlantView")
          local plantBody = view:getActorBody(1)
          if plantBody then
            if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
              view:detachActorBody(plantBody, 1)
            else
              plantBody:detachUIModelView(view, 1)
            end
          end
          CurModelID = GetPlantModelID(chestTreeInfo.level)
          plantBody = UIActorBodyManager:getPlantBody(CurModelID, false)
          if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
            view:attachActorBody(plantBody, 1)
          else
            plantBody:attachUIModelView(view, 1)
          end
          view:playActorAnim(100200, 1)
          IsDelayTime = true
          LevelLoveDelayTime = 0.5
        end
      end
    end
  end
  if 1 > ModelGetBeanEffectTime then
    ModelGetBeanEffectTime = ModelGetBeanEffectTime + arg1
    if 1 <= ModelGetBeanEffectTime then
      ModelGetBeanEffectTime = 1
      local view = getglobal("HomeChestFramePlantView")
      view:playActorAnim(100200, 1)
    end
  end
  for i = 1, 4 do
    local interactive = getglobal("HomeChestFrameInteractive" .. i)
    local icon
    local water = getglobal("HomeChestFrameInteractive" .. i .. "Water")
    local worms = getglobal("HomeChestFrameInteractive" .. i .. "Worms")
    if water:IsShown() then
      icon = getglobal("HomeChestFrameInteractive" .. i .. "Water")
    elseif worms:IsShown() then
      icon = getglobal("HomeChestFrameInteractive" .. i .. "Worms")
    end
    if icon ~= nil then
      t_InteractivePos[i].scale = t_InteractivePos[i].scale + t_InteractivePos[i].addScale
      if 1 <= t_InteractivePos[i].scale then
        t_InteractivePos[i].addScale = -0.02
      elseif t_InteractivePos[i].scale < 0.84 then
        t_InteractivePos[i].addScale = 0.04
      end
      icon:SetSize(55 * t_InteractivePos[i].scale, 70 * t_InteractivePos[i].scale)
    end
  end
  if IsChestTreeLevelUp then
    UpdatePlantLvUpReward()
  end
  if IsChestTreeModelLevelUp then
    UpdatePlant2ModelLevelUp()
  end
  if IsChestTreeExpChange and not getglobal("HomeChestFrameFruitInfo"):IsShown() and not getglobal("OpenFruitFrame"):IsShown() then
    if LevelUpUvA1Time == 1.2 then
      local process = getglobal("HomeChestFrameLevel"):GetClientUserData(0)
      local x = 248 * process / 100 - 5
      local y = math.abs(process - 50) * 55 / 100 - 50
      getglobal("HomeChestFrameLevelUvA"):SetPoint("center", "HomeChestFrameLevel", "bottomleft", x, y)
      getglobal("HomeChestFrameLevelUvA"):SetUVAnimation(80, false)
      getglobal("HomeChestFrameLevel"):SetClientUserData(0, 0)
    end
    LevelUpUvA1Time = LevelUpUvA1Time - arg1
    if LevelUpUvA1Time < 0 then
      LevelUpUvA1Time = 1.2
      SetPlantExpPercent()
      IsChestTreeExpChange = false
    end
  end
  if IsLoveLevelProgressChange and not getglobal("HomeChestFrameFruitInfo"):IsShown() and not getglobal("OpenFruitFrame"):IsShown() and getglobal("HomeChestFrameLove"):IsShown() then
    if LevelLoveTime == 2 then
      getglobal("HomeChestFrameLoveUnlockFruitUvA"):SetUVAnimation(30, true)
    end
    LevelLoveTime = LevelLoveTime - arg1
    if LevelLoveTime < 0 then
      getglobal("HomeChestFrameLoveUnlockFruitUvA"):StopUVAnim()
      LevelLoveTime = 2
      IsLoveLevelProgressChange = false
    end
  end
  if IsShowLevelLove == true then
    if LevelLoveDelayTime < 0 then
      if IsDelayTime == true then
        SetLevelLovePosition()
        IsDelayTime = false
      end
      LevelLoveDelayTime = 0.5
    end
    LevelLoveDelayTime = LevelLoveDelayTime - arg1
    if IsSetLoveRightPosition == true then
      ShowLevelLoveFrame()
      IsShowLevelLove = false
    end
  end
  AboutBusinessManFunc()
  if 0 < traderShowTime then
    local tipsTime = getglobal("HomeChestFrameNpcTraderInfoTipsTime")
    local btnTimeFont = getglobal("HomeChestFrameNpcCheckClickBtnTimeFont")
    local hour = math.floor(traderShowTime / 3600)
    local remain = traderShowTime - hour * 3600
    local minute = math.floor(remain / 60)
    local seconds = remain - minute * 60
    if 0 <= hour and hour < 10 then
      hour = "0" .. hour
    end
    if 0 <= minute and minute < 10 then
      minute = "0" .. minute
    end
    if 0 <= seconds and seconds < 10 then
      seconds = "0" .. seconds
    end
    local text = minute .. ":" .. seconds
    tipsTime:SetText(text)
    btnTimeFont:SetText(GetS(3179) .. " " .. text)
  elseif traderShowTime <= 0 then
    if getglobal("BeanConvertFrame"):IsShown() and getglobal("PurchaseItem"):IsShown() then
      getglobal("BeanConvertFrame"):Hide()
    end
    HomeChestNpcTradeFramePurchaseItem_OnHide()
    HomeChestFrameNpcTraderInfoCloseBtn_OnClick()
    if getglobal("HomeChestFrameNpcView"):IsShown() then
      HomeChestFrameNpcViewHide()
      if traderShowTime == 0 then
        ShowGameTips(GetS(262), 3)
      end
    end
  end
  UpdateUI_WaterMark("HomeChestFrameWaterMarkFrameFont")
  if ns_garden and GoldenFruitDetailInterface and GoldenFruitDetailInterface.GetHorseListControler then
    local control = GoldenFruitDetailInterface:GetHorseListControler()
    if control then
      local i = 1
      while ns_garden[i] do
        local curFruitInfo = ns_garden[i]
        if not (not check_apiid_ver_conditions(curFruitInfo) or control[i]) or not check_apiid_ver_conditions(curFruitInfo) and control[i] then
          if GoldenFruitDetailInterface.ResetHorseListControler then
            GoldenFruitDetailInterface:ResetHorseListControler()
          end
          if GoldenFruitDetailInterface.OrganizaGoldenFruitData then
            GoldenFruitDetailInterface:OrganizaGoldenFruitData()
          end
          if getglobal("GoldenFruitDetail"):IsShown() and GetInst("UIManager"):GetCtrl("GoldenFruitDetail") then
            GetInst("UIManager"):GetCtrl("GoldenFruitDetail"):Refresh()
          end
          break
        end
        i = i + 1
      end
    end
  end
end

function UpdateFruit2Ripe(index)
  if index > HomeChestMgr:getChestInfosNum() then
    return
  end
  local fruit = getglobal("HomeChestFrameFruit" .. index)
  local ripeUvA = getglobal(fruit:GetName() .. "RipeUvA")
  if ripeUvA:IsShown() or IsInFriendChest then
    return
  end
  local price = getglobal(fruit:GetName() .. "Price")
  local beanIcon = getglobal(fruit:GetName() .. "BeanIcon")
  local descBkg = getglobal(fruit:GetName() .. "DescBkg")
  local open = getglobal(fruit:GetName() .. "Open")
  local ripening = getglobal(fruit:GetName() .. "Ripening")
  local openGrowUp = getglobal(fruit:GetName() .. "OpenGrowUp")
  local time = getglobal(fruit:GetName() .. "Time")
  price:Hide()
  beanIcon:Hide()
  ripening:Hide()
  openGrowUp:Hide()
  time:Hide()
  descBkg:Show()
  open:Show()
  open:SetText(GetS(198))
  ripeUvA:SetUVAnimation(120, true)
  UpdateFruitInfo2Ripe(index)
  GetMusicManager():PlaySound2D("sounds/ui/plant/plant_fruit_ripe.ogg", 1)
  UpdateFruistRedDot(index)
end

function UpdateFruistRedDot(index)
  local num = NewRedDotMgr:GetRedDotItemNum("HomeFruit", index)
  local fruit = getglobal("HomeChestFrameFruit" .. index)
  local redDot = getglobal(fruit:GetName() .. "RedTag")
  if redDot then
    if 0 < num then
      redDot:Show()
    else
      redDot:Hide()
    end
  end
  LogRedDot("\229\174\182\229\155\173\230\158\156\229\174\158-\230\152\190\231\164\186\231\186\162\231\130\185 index=", index, ",num=", num, gDebugTraceback())
end

ModelGetBeanEffectTime = 1

function HomeChestFrame_OnShow()
  IsHomeChestFruitReported = false
  if getglobal("HomeChestFrameStashBtn"):IsShown() then
    standReportEvent("605", "MINI_MY_HOMELAND_FRUITINTERFACE", "StoreHouse", "view")
  end
  if getglobal("HomeChestFramePokedexBtn"):IsShown() then
    standReportEvent("605", "MINI_MY_HOMELAND_FRUITINTERFACE", "PictorialBook", "view")
  end
  if getglobal("HomeChestFrameFruit100"):IsShown() then
    standReportEvent("605", "MINI_MY_HOMELAND_FRUITINTERFACE", "ActivityCoupon", "view")
  end
  if GetInst("MiniUIManager") then
    GetInst("MiniUIManager"):PushUIViewToHistory("homechestframe", {enableEscapeClose = true, onAccelKey_Escape = HomeChestFrameBackBtn_OnClick}, true, true)
  end
  ModelLevelUpEffectTime = 1
  ShowChestFriendUin = 0
  IsInFriendChest = false
  getglobal("HomeChestFramePlantInfoContent"):Hide()
  InitHomeChestFrame()
  UpdateHomeChestInfo(true)
  HomeChestNoviceGuide()
  InitPokedexRedTag()
  if ClientCurGame and ClientCurGame:isInGame() and not getglobal("HomeChestFrame"):IsReshow() then
    HideAllFrame("HomeChestFrame", true)
    ClientCurGame:setOperateUI(true)
  end
  Homechest_WaterCtrl:Init()
  if if_alert_no_pass() and AccountManager:getNoviceGuideState("wlcmhomechest") then
    if _G.IsEnableNewAccountSystem and IsEnableNewAccountSystem() then
      OpenActivateAccountPanel("Activate")
    else
      SetAccountLoginFrame(1)
    end
  end
  if GoldenFruitDetailInterface and GoldenFruitDetailInterface.OrganizaGoldenFruitData then
    GoldenFruitDetailInterface:OrganizaGoldenFruitData()
  end
  AboutBusinessManFunc()
  local list = goodsInfo and goodsInfo.list or {}
  if #list ~= 0 and 0 < traderShowTime then
    HomeChestFrameNpcViewShow()
  else
    HomeChestFrameNpcViewHide()
  end
  HomeChestFrame_ShowNativeAd()
  local harvestDef = AccountManager:get_homeharvestupdef()
  local curtime = AccountManager:getSvrTime()
  if curtime >= harvestDef.StartTime and curtime <= harvestDef.EndTime and harvestDef.Open == 1 then
    getglobal("HomeChestFrameHolidayAwards"):Show()
    local content = getglobal("HomeChestFrameHolidayAwardsContent")
    content.SetText(GetS(1021))
  end
  if not AccountManager:isFreeze() then
    HomeChestMgr:requestChestTreeReq(AccountManager:getUin())
  end
  if ShowChestFriendUin == 0 or AccountManager and AccountManager:getUin() == ShowChestFriendUin then
    statisticsGameEventNew(650, "MyHomeChestFrame")
    local chestTreeInfo = HomeChestMgr:getSelfChestTreeInfo()
    local level = chestTreeInfo and chestTreeInfo.level or 0
    local exp = chestTreeInfo and chestTreeInfo.exp or 0
    local isNormal = 0
    if level == nil then
      isNormal = -2
    elseif level <= 0 then
      isNormal = -1
    elseif 25 < level then
      isNormal = 1
    end
    standReportEvent("605", "MINI_MY_HOMELAND_FRUIT_TOP", "-", "view", {
      standby1 = level,
      standby2 = exp,
      standby3 = isNormal
    })
    standReportEvent("605", "MINI_MY_HOMELAND_FRUIT_TOP", "Close", "view")
    standReportEvent("605", "MINI_MY_HOMELAND_FRUITINTERFACE", "Fruit_Friends_List_Button", "view")
  end
  HomeChestFrame_BuriedDatapoints()
  StartCalcStayHomeChestTime()
end

function HomeChestFrame_ShowNativeAd()
  if getglobal("HomeChestFrame"):IsShown() then
    local list = goodsInfo and goodsInfo.list or {}
    if #list == 0 or not (0 < traderShowTime) then
      ShowNativeAd(GetClientInfo():getApiId(), 19, getglobal("HomeChestFrameNativeAd"):GetRealWidth(), getglobal("HomeChestFrameNativeAd"):GetRealHeight(), GetScreenWidth() - getglobal("HomeChestFrameNativeAd"):GetRealWidth(), GetScreenHeight() / 2 - 76 * UIFrameMgr:GetScreenScaleY())
    end
  end
end

function HomeChestFrame_RemoveNativeAd()
  RemoveNativeAd(GetClientInfo():getApiId(), 19)
end

function HomeChestNoviceGuide()
  if not AccountManager:getNoviceGuideState("wlcmhomechest") then
    SetGuideTipsInfo(-260, 115, 1, GetS(399))
    local bean = getglobal("HomeChestGuideFrameBean")
    local finger = getglobal("GuideFingerFrame")
    local durationWidth = (bean:GetRealWidth() - finger:GetRealWidth()) / 2
    local durationHeight = (bean:GetRealHeight() - finger:GetRealHeight()) / 2
    local positionX = bean:GetRealLeft()
    local positionY = bean:GetRealTop()
    SetGuideFingerInfo(positionX + durationWidth, positionY + durationHeight, 0, 5, true, 100)
    getglobal("HomeChestGuideFrame"):Show()
    if GetInst("MiniUIManager") then
      GetInst("MiniUIManager"):PushNoMvcUIViewTemplateToHistory("HomeChestGuideFrame")
    end
  elseif not AccountManager:getNoviceGuideState("openfruit") then
  end
end

function InitHomeChestFrame()
  ModelLevelUpEffectTime = 1
  ShowChestFriendUin = 0
  IsInFriendChest = false
  IsChestTreeLevelUp = false
  IsChestTreeModelLevelUp = false
  IsChestTreeExpChange = false
  IsLoveLevelProgressChange = false
  IsSetLoveRightPosition = false
  IsShowLevelLove = false
  IsDelayTime = false
  LevelUpUvA1Time = 1.2
  LevelLoveTime = 2
  getglobal("HomeChestFrameLoveUnlockFruitUvA"):StopUVAnim()
  if getglobal("HomeChestFrameLove"):IsShown() then
    getglobal("HomeChestFrameLove"):Hide()
  end
  LevelLoveDelayTime = 0.5
  WaitSetExpTime = 0
  for i = 1, 5 do
    local fruit = getglobal("HomeChestFrameFruit" .. i)
    local openGrowUp = getglobal(fruit:GetName() .. "OpenGrowUp")
    openGrowUp:SetPoint("bottom", fruit:GetName(), "top", 0, -5)
  end
  getglobal("HomeChestFramePlantInfoContentStateRich2"):SetText(GetS(884), 223, 223, 223)
  EnterFriendChestHideRoleInfo()
  ShowNextFriendChestBtn(false)
end

function HomeChestFrame_OnHide()
  if not IsInFriendChest then
    local chestTreeInfo = HomeChestMgr:getSelfChestTreeInfo()
    if chestTreeInfo ~= nil then
      local view = getglobal("HomeChestFramePlantView")
      local plantBody = view:getActorBody(1)
      if plantBody then
        if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
          view:detachActorBody(plantBody, 1)
        else
          plantBody:detachUIModelView(view, 1)
        end
      end
    end
    local npcView = getglobal("HomeChestFrameNpcView")
    local npcBody = npcView:getActorBody(1)
    if npcBody ~= nil then
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        npcView:detachActorBody(npcBody, 1)
      else
        npcBody:detachUIModelView(npcView, 1)
      end
    end
  else
    IsInFriendChest = false
    ShowChestFriendUin = 0
    local level = HomeChestMgr:getBuddyChestTreeLevel()
    UpdateHomeChestInfo2BackFriend(level)
  end
  if getglobal("BeanConvertFrame"):IsShown() then
    getglobal("BeanConvertFrame"):Hide()
  end
  if ClientCurGame and ClientCurGame:isInGame() and not getglobal("HomeChestFrame"):IsRehide() then
    ShowMainFrame()
    ClientCurGame:setOperateUI(false)
  end
  HomeChestFrame_RemoveNativeAd()
end

function HomeChestFrame_OnMouseUp()
  local plantView = getglobal("HomeChestFramePlantView")
  local index = plantView:getActorOnScreenPoint(GetCursorPosX(), GetCursorPosY())
  if index ~= -1 then
    plantView:playActorAnim(100202, index)
    GetMusicManager():PlaySound2D("sounds/ui/plant/plant_say.ogg", 1)
  end
end

function GetGoodsList()
  local allGoodsList = AccountManager:get_chest_traderdef()
  print("luoshun get_chest_traderdef allGoodsList : ", allGoodsList)
  t_GoodsList = {}
  if goodsInfo then
    goodsInfo.list = goodsInfo.list or {}
    local num = #goodsInfo.list
    for i = 1, num do
      local homeTraderDef = allGoodsList.ByItemID[goodsInfo.list[i]]
      if homeTraderDef then
        table.insert(t_GoodsList, homeTraderDef)
      end
    end
  end
end

function LoadGoods()
  print("luoshun t_GoodsList", t_GoodsList)
  if #t_GoodsList <= 4 then
    getglobal("GoodsBoxPlane"):SetSize(1012, 344)
  elseif 4 < #t_GoodsList then
    getglobal("GoodsBoxPlane"):SetSize(1012, #t_GoodsList / 2 * 143)
  end
  for i = 1, Page_Goods_Max_Num do
    local item = getglobal("GoodsItem" .. i)
    local bkg = getglobal("GoodsItem" .. i .. "Bkg")
    local icon = getglobal("GoodsItem" .. i .. "Icon")
    local chip = getglobal("GoodsItem" .. i .. "Chip")
    local name = getglobal("GoodsItem" .. i .. "Name")
    local surplus = getglobal("GoodsItem" .. i .. "Surplus")
    local surplusNum = getglobal("GoodsItem" .. i .. "SurplusNum")
    local cost = getglobal("GoodsItem" .. i .. "Cost")
    local currencyIcon = getglobal("GoodsItem" .. i .. "CurrencyIcon")
    local sellOut = getglobal("GoodsItem" .. i .. "SellOut")
    local originalCast = getglobal("GoodsItem" .. i .. "OriginalCost")
    local originalIcon = getglobal("GoodsItem" .. i .. "OriginalIcon")
    local originalLine = getglobal("GoodsItem" .. i .. "OriginalLine")
    local discountIcon = getglobal("GoodsItem" .. i .. "DiscountIcon")
    local discount = getglobal("GoodsItem" .. i .. "Discount")
    if i <= #t_GoodsList then
      item:Show()
      local itemID = t_GoodsList[i].ItemID
      local itemDef = ItemDefCsv:get(itemID)
      local maxNum = t_GoodsList[i].MaxNum
      local goodsBuyNum = goodsInfo.history[itemID].BuyNum - 1
      if itemDef ~= nil then
        SetItemIcon(icon, itemID)
        name:SetText(itemDef.Name)
        surplusNum:SetText(maxNum - goodsBuyNum)
        local totalPrice = goodsInfo.history[itemID].Price * t_GoodsList[i].PriceAdd ^ goodsBuyNum
        totalPrice = math.ceil(totalPrice)
        cost:SetText(totalPrice)
        if itemDef.Chip == 1 then
          chip:Show()
        end
      end
      if maxNum > goodsBuyNum then
        cost:Show()
        currencyIcon:Show()
        sellOut:Hide()
      else
        cost:Hide()
        currencyIcon:Hide()
        sellOut:Show()
      end
      local origianl_cast = t_GoodsList[i].OriginalPrice
      origianl_cast = origianl_cast and tonumber(origianl_cast) or 0
      if origianl_cast and 0 < origianl_cast then
        originalCast:SetText(origianl_cast)
        originalCast:Show()
        originalIcon:Show()
        originalLine:Show()
        discountIcon:Show()
        discount:Show()
      else
        originalCast:Hide()
        originalIcon:Hide()
        originalLine:Hide()
        discountIcon:Hide()
        discount:Hide()
      end
      bkg:Show()
      icon:Show()
      name:Show()
      surplusNum:Show()
    else
      item:Hide()
    end
  end
end

function HomeChestFrameShowNpcView()
  AboutBusinessManFunc()
  local list = goodsInfo and goodsInfo.list or {}
  if #list ~= 0 and 0 < traderShowTime then
    HomeChestFrameNpcViewShow()
  else
    HomeChestFrameNpcViewHide()
  end
end

function HomeChestFrameNpcViewShow()
  GetGoodsList()
  AboutBusinessManFunc()
  local list = goodsInfo and goodsInfo.list or {}
  if #list ~= 0 and 0 < traderShowTime then
    getglobal("HomeChestFrameNpcCheckClickBtn"):Enable()
    getglobal("HomeChestFrameNpcCheckClickBtnTips"):SetText(GetS(261))
    getglobal("HomeChestFrameNpcView"):Show()
    getglobal("HomeChestFrameNpcCheckClickBtnTips"):Show()
    getglobal("HomeChestFrameNpcCheckClickBtnIcon"):Show()
    getglobal("HomeChestFrameNpcCheckClickBtnTimeFont"):Show()
    getglobal("HomeChestFrameNpcCheckClickBtnTimeFont"):SetTextColor(1, 194, 16)
  end
end

function HomeChestFrameNpcViewHide()
  getglobal("HomeChestFrameNpcCheckClickBtn"):Disable()
  getglobal("HomeChestFrameNpcView"):Hide()
  getglobal("HomeChestFrameNpcCheckClickBtnTips"):Hide()
  getglobal("HomeChestFrameNpcCheckClickBtnIcon"):Hide()
  getglobal("HomeChestFrameNpcCheckClickBtnTimeFont"):Hide()
end

function HomeChestFrameNpcCheckClickBtn_OnClick()
  print("luoshun GetMyUin : ", GetMyUin())
  if getglobal("HomeChestFrameNpcView"):IsShown() then
    GetMusicManager():PlaySound2D("sounds/ui/plant/plant_businessman_open.ogg", 1)
    getglobal("HomeChestFrameNpcTraderInfo"):Show()
    HomeChestFrameNpcTraderInfo_OnShow()
  end
end

function HomeChestFrameNpcTraderInfoCloseBtn_OnClick()
  if getglobal("HomeChestFrameNpcTraderInfo"):IsShown() then
    getglobal("HomeChestFrameNpcTraderInfo"):Hide()
  end
end

function HomeChestFrameGoodsItem_OnClick()
  goodsIndex = this:GetClientID()
  local itemID = t_GoodsList[goodsIndex].ItemID
  local icon = getglobal("PurchaseItemIcon")
  local chipIcon = getglobal("PurchaseItemChipIcon")
  local name = getglobal("PurchaseItemName")
  local desc = getglobal("PurchaseItemDesc")
  local surplusNum = getglobal("PurchaseItemSurplusNum")
  local btnName = getglobal("PurchaseItemPurchaseBtnName")
  local cost = getglobal("PurchaseItemPurchaseBtnCost")
  local currencyIcon = getglobal("PurchaseItemPurchaseBtnCurrencyIcon")
  local PurchaseBtn = getglobal("PurchaseItemPurchaseBtn")
  local btnNormal = getglobal("PurchaseItemPurchaseBtnNormal")
  local btnPushedBG = getglobal("PurchaseItemPurchaseBtnPushedBG")
  local sellOut = getglobal("PurchaseItemPurchaseBtnSellOut")
  local itemDef = ItemDefCsv:get(itemID)
  local description = itemDef.Desc
  SetItemIcon(icon, itemID)
  if itemDef.Chip == 1 then
    chipIcon:Show()
  end
  name:SetText(itemDef.Name)
  desc:SetText(description, 224, 220, 202)
  local goodsBuyNum = goodsInfo.history[itemID].BuyNum - 1
  local totalPrice = goodsInfo.history[itemID].Price * t_GoodsList[goodsIndex].PriceAdd ^ goodsBuyNum
  totalPrice = math.ceil(totalPrice)
  cost:SetText(totalPrice)
  surplusNum:SetText(t_GoodsList[goodsIndex].MaxNum - goodsBuyNum)
  icon:Show()
  name:Show()
  desc:Show()
  surplusNum:Show()
  cost:Show()
  getglobal("PurchaseItem"):Show()
  AboutBusinessManFunc()
  local maxNum = t_GoodsList[goodsIndex].MaxNum
  local surplusNum = maxNum - goodsInfo.history[itemID].BuyNum + 1
  if 0 < surplusNum then
    PurchaseBtn:Enable()
    btnNormal:SetGray(false)
    currencyIcon:Show()
    cost:Show()
    btnName:Show()
    sellOut:Hide()
  else
    btnNormal:SetGray(true)
    PurchaseBtn:Disable()
    cost:Hide()
    btnName:Hide()
    sellOut:SetText(GetS(260))
    sellOut:Show()
    currencyIcon:Hide()
  end
end

function HomeChestNpcTradeFramePurchaseItemPurchaseBtn_OnClick()
  local itemID = t_GoodsList[goodsIndex].ItemID
  local price = goodsInfo.history[itemID].Price
  local priceAdd = t_GoodsList[goodsIndex].PriceAdd
  local buyNum = goodsInfo.history[itemID].BuyNum - 1
  local needNum = price * priceAdd ^ buyNum
  local state = CheckMiniBean(needNum)
  if state == 0 then
    HomeChestFrameMiniBean_OnClick()
  elseif state == 1 then
    local code = AccountManager:chest_trader_buy(itemID)
    if code == 0 then
      ShowGameTips(GetS(627), 3)
      AboutBusinessManFunc()
      buyNum = goodsInfo.history[itemID].BuyNum - 1
      UpdateSurplusNum(buyNum)
      ActivityTriggerReportEvent(3006, needNum)
    else
      print("luoshun buyerror code : ", code)
    end
  else
    print("luoshun buyerror state : ", state)
  end
end

function UpdateSurplusNum(buyNum)
  local surplusNum1 = getglobal("GoodsItem" .. goodsIndex .. "SurplusNum")
  local surplusNum2 = getglobal("PurchaseItemSurplusNum")
  local cost1 = getglobal("GoodsItem" .. goodsIndex .. "Cost")
  local cost2 = getglobal("PurchaseItemPurchaseBtnCost")
  local btnName = getglobal("PurchaseItemPurchaseBtnName")
  local sellOut1 = getglobal("GoodsItem" .. goodsIndex .. "SellOut")
  local sellOut2 = getglobal("PurchaseItemPurchaseBtnSellOut")
  local currencyIcon1 = getglobal("GoodsItem" .. goodsIndex .. "CurrencyIcon")
  local currencyIcon2 = getglobal("PurchaseItemPurchaseBtnCurrencyIcon")
  local PurchaseBtn = getglobal("PurchaseItemPurchaseBtn")
  local btnNormal = getglobal("PurchaseItemPurchaseBtnNormal")
  local btnPushedBG = getglobal("PurchaseItemPurchaseBtnPushedBG")
  local maxNum = t_GoodsList[goodsIndex].MaxNum
  local itemID = t_GoodsList[goodsIndex].ItemID
  local price = goodsInfo.history[itemID].Price
  local priceAdd = t_GoodsList[goodsIndex].PriceAdd
  local surplusNum = maxNum - buyNum
  local totalPrice = price * priceAdd ^ buyNum
  print("luoshun totalPrice : " .. totalPrice .. ", price : " .. price .. ", priceAdd : " .. priceAdd .. ", buyNum : " .. buyNum)
  totalPrice = math.ceil(totalPrice)
  surplusNum1:SetText(surplusNum)
  surplusNum2:SetText(surplusNum)
  cost1:SetText(totalPrice)
  cost2:SetText(totalPrice)
  if 0 < surplusNum then
    PurchaseBtn:Enable()
    btnNormal:SetGray(false)
    btnName:Show()
    sellOut2:Hide()
  else
    btnNormal:SetGray(true)
    PurchaseBtn:Disable()
    btnName:Hide()
    cost1:Hide()
    cost2:Hide()
    sellOut1:Show()
    sellOut2:Show()
    currencyIcon1:Hide()
    currencyIcon2:Hide()
  end
end

function HomeChestNpcTradeFramePurchaseItemCloseBtn_OnClick()
  HomeChestNpcTradeFramePurchaseItem_OnHide()
end

function HomeChestNpcTradeFramePurchaseItem_OnClick()
  HomeChestNpcTradeFramePurchaseItem_OnHide()
end

function HomeChestNpcTradeFramePurchaseItem_OnHide()
  if getglobal("PurchaseItem"):IsShown() then
    getglobal("PurchaseItem"):Hide()
  end
end

function HomeChestFrameGoods_OnLoad()
  for i = 1, Page_Goods_Max_Num / 2 do
    for j = 1, 2 do
      local Goods = getglobal("GoodsItem" .. (i - 1) * 2 + j)
      Goods:SetPoint("topleft", "GoodsBoxPlane", "topleft", 13 + (j - 1) * 501, 12 + (i - 1) * 143)
    end
  end
end

function HomeChestFrameNpcTraderInfo_OnShow()
  print("kekeke HomeChestFrameNpcTraderInfo_OnShow")
  LoadGoods()
end

local IsOpenChest = false

function UpdateHomeChestInfo(IsAttachModel)
  getglobal("HomeChestFrameFruitInfo"):Hide()
  HeadCtrl:CurrentHeadIcon("HomeChestFrameRoleInfoHeadBtnIcon")
  HeadFrameCtrl:CurrentHeadFrame("HomeChestFrameRoleInfoHeadBtnIconFrame")
  getglobal("HomeChestFrameRoleInfoName"):SetText(ReplaceFilterString(AccountManager:getNickName()))
  getglobal("HomeChestFrameRoleInfoUin"):SetText(GetS(359) .. GetMyUin())
  local uiVipIcon1 = getglobal("HomeChestFrameRoleInfoVipIcon1")
  local uiVipIcon2 = getglobal("HomeChestFrameRoleInfoVipIcon2")
  local vipDispInfo = UpdateAccountVipIcons(uiVipIcon1, uiVipIcon2)
  getglobal("HomeChestFrameRoleInfoName"):SetPoint("topleft", "HomeChestFrameRoleInfo", "topleft", 80 + vipDispInfo.nextUiOffsetX, 16)
  local beanNum = AccountManager:getAccountData():getMiniBean()
  getglobal("HomeChestFrameMiniBeanFont"):SetText(beanNum)
  local num = AccountManager:getAccountData():getMiniCoin()
  getglobal("HomeChestFrameMiniCoinFont"):SetText(num)
  local numLotteryFruit = AccountManager:getAccountData():getAccountItemNum(10012)
  getglobal("HomeChestFrameStarCouponsFont"):SetText(numLotteryFruit)
  local chestTreeInfo = HomeChestMgr:getSelfChestTreeInfo()
  if chestTreeInfo == nil then
    return
  end
  SetPlantLevelProcess()
  local baoxiangInfo = AccountManager:get_chest_baoxianginfo()
  if baoxiangInfo ~= nil then
    local levelchestDef = baoxiangInfo.def
    if chestTreeInfo.level == levelchestDef.OpenLevel or chestTreeInfo.level > levelchestDef.OpenLevel then
      IsShowLevelLove = true
    end
  end
  local water = chestTreeInfo.water
  local text = ""
  local icon = getglobal("HomeChestFramePlantInfoContentStateIcon")
  if water > Lack_Water_Max then
    icon:SetTexUV("icon_time_h.png")
    text = GetS(200)
  elseif water > Dry_Water_Max then
    icon:SetTexUV("icon_time_h.png")
    text = GetS(201)
  else
    icon:SetTexUV("icon_time_h.png")
    text = GetS(202)
  end
  getglobal("HomeChestFramePlantInfoContentStateRich"):SetText(text, 223, 223, 223)
  text = ""
  local num = HomeChestMgr:getVisitInfosNum()
  local showVisitNum = 0
  for i = 1, num do
    local visitInfo = HomeChestMgr:getVisitInfo(i - 1)
    if visitInfo.action == 2 or visitInfo.action == 5 then
      text = text .. "#L#cffff00" .. visitInfo.nickName .. "#n\n"
      showVisitNum = showVisitNum + 1
    end
    if 4 < showVisitNum then
      break
    end
  end
  getglobal("HomeChestFramePlantInfoContentWateringRich"):SetText(text, 251, 169, 64)
  local plantDef = DefMgr:getPlantDef(chestTreeInfo.level)
  local addLevel = chestTreeInfo.level - CurPlaneLv > chestTreeInfo.addLevel and chestTreeInfo.level - CurPlaneLv or chestTreeInfo.addLevel
  if CurPlaneLv == 0 then
    addLevel = chestTreeInfo.addLevel
  end
  if 0 < addLevel then
    IsChestTreeLevelUp = true
    UpdatePlantLvUpReward()
    StatisticsTools:gameEvent("ChestPlantLvUpEvent", "\229\141\135\231\186\167\231\173\137\231\186\167", chestTreeInfo.level)
    local plantForeDef = DefMgr:getPlantDef(chestTreeInfo.level - addLevel)
    if plantForeDef ~= nil and plantDef ~= nil and plantForeDef.ModelID ~= plantDef.ModelID then
      IsChestTreeModelLevelUp = true
      UpdatePlant2ModelLevelUp()
    end
  else
    CurPlaneLv = chestTreeInfo.level
    if plantDef ~= nil then
      CurModelID = plantDef.ModelID
    end
    if chestTreeInfo.isLevelUp == 2 then
      AccountManager:getAccountData():notifyServerOpChestTreeGift(1)
    end
  end
  ArchievementGetInstance().func:checkPlaneLevel(chestTreeInfo.level)
  if IsAttachModel and not IsChestTreeModelLevelUp then
    local modelid = GetPlantModelID(chestTreeInfo.level)
    local plantBody = UIActorBodyManager:getPlantBody(GetPlantModelID(chestTreeInfo.level), false)
    local view = getglobal("HomeChestFramePlantView")
    view:bindActorToAnchor(4, 1)
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      view:attachActorBody(plantBody, 1)
    else
      plantBody:attachUIModelView(view, 1)
    end
    IsDelayTime = true
    LevelLoveDelayTime = 0.5
    local bodySize = 1
    repeat
      do break end -- pseudo-goto
      if chestTreeInfo.level < 5 then
        bodySize = 0.8 + chestTreeInfo.level % 5 * 0.1
      else
        repeat
          bodySize = 1 + chestTreeInfo.level % 5 * 0.1
          do break end -- pseudo-goto
          bodySize = 1
        until true
      end
    until true
    plantBody:setScale(bodySize)
    view:playActorAnim(100200, 1)
    AboutBusinessManFunc()
    local list = goodsInfo and goodsInfo.list or {}
    if #list ~= 0 and 0 < traderShowTime then
      local npcView = getglobal("HomeChestFrameNpcView")
      local npcBody = npcView:getActorBody(1)
      if npcBody ~= nil then
        if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
          npcView:detachActorBody(npcBody, 1)
        else
          npcBody:detachUIModelView(npcView, 1)
        end
      end
      npcBody = UIActorBodyManager:getMonsterBody(3010, false)
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        npcView:attachActorBody(npcBody, 1)
      else
        npcBody:attachUIModelView(npcView, 1)
      end
      npcView:setRotateAngle(30, 1)
      npcView:playEffect(1038, 1)
    end
  end
  if not getglobal("HomeChestFrameFriendRoleInfo"):IsShown() then
    local waterNum = 0
    if water < 20 then
      waterNum = 3
    elseif water < 40 then
      waterNum = 2
    elseif water < 60 then
      waterNum = 1
    end
    for i = 1, 4 do
      local interactive = getglobal("HomeChestFrameInteractive" .. i)
      local water = getglobal("HomeChestFrameInteractive" .. i .. "Water")
      local worms = getglobal("HomeChestFrameInteractive" .. i .. "Worms")
      if i <= waterNum then
        standReportEvent("605", "MINI_MY_HOMELAND_FRUITINTERFACE", "WaterDrop", "view")
        interactive:Show()
        water:Show()
        worms:Hide()
      else
        interactive:Hide()
      end
    end
  end
  local chestInfosNum = HomeChestMgr:getChestInfosNum()
  if 0 < chestInfosNum then
    UpdateFruitPosition(chestInfosNum)
  end
  if IsSelfChest() then
    local param = {isMyselfHome = true, fruitNum = chestInfosNum}
    GoldenFruitDetailInterface:UpdateGolderFruit(param)
    getglobal("HomeChestFrameLevel"):Show()
  end
  HomeChestMgr:initRedDotNum()
  UpdateAllFruit(chestInfosNum)
end

function SetPlantLevelProcess()
  local chestTreeInfo = HomeChestMgr:getSelfChestTreeInfo()
  if chestTreeInfo == nil then
    return
  end
  if chestTreeInfo.level + 1 > 25 then
    getglobal("HomeChestFrameLevelProcess"):Hide()
    getglobal("HomeChestFrameLevelFont"):SetText(GetS(934) .. chestTreeInfo.level)
  else
    local plantDef = DefMgr:getPlantDef(chestTreeInfo.level)
    local plantNextDef = DefMgr:getPlantDef(chestTreeInfo.level + 1)
    if plantDef ~= nil and plantNextDef ~= nil then
      local Process = (chestTreeInfo.exp - plantDef.Exp) / (plantNextDef.Exp - plantDef.Exp)
      getglobal("HomeChestFrameLevelProcess"):Show()
      if 1 < Process then
        Process = 1
      end
      getglobal("HomeChestFrameLevelProcess"):SetValue(Process)
      getglobal("HomeChestFrameLevelFont"):SetText(GetS(934) .. chestTreeInfo.level)
      getglobal("HomeChestFrameLevel"):SetClientUserData(0, Process * 100)
      if CurPlantExp == -1 then
        CurPlantExp = chestTreeInfo.exp
      elseif CurPlantExp ~= chestTreeInfo.exp then
        CurPlantExp = chestTreeInfo.exp
        IsChestTreeExpChange = true
        LevelUpUvA1Time = 1.2
        WaitSetExpTime = 0
      end
      if not IsChestTreeExpChange then
        SetPlantExpPercent()
      end
    end
  end
end

function SetPlantExpPercent()
  local chestTreeInfo = HomeChestMgr:getSelfChestTreeInfo()
  if chestTreeInfo == nil then
    return
  end
  local plantDef = DefMgr:getPlantDef(chestTreeInfo.level)
  local plantNextDef = DefMgr:getPlantDef(chestTreeInfo.level + 1)
  if plantDef ~= nil and plantNextDef ~= nil then
    local Process = (chestTreeInfo.exp - plantDef.Exp) / (plantNextDef.Exp - plantDef.Exp)
    if 1 < Process then
      Process = 1
    end
    local text = string.format("%0.2f", Process * 100) .. "%"
    if 0 <= Process then
      getglobal("HomeChestFrameLevelExp"):SetText(text)
    else
      getglobal("HomeChestFrameLevelExp"):SetText("")
    end
  end
end

function GetPlantModelID(plantLv)
  local plantDef = DefMgr:getPlantDef(plantLv)
  if plantDef ~= nil then
    return plantDef.ModelID
  end
  return 150001
end

function GetWateringUin(nickName)
  local num = HomeChestMgr:getVisitInfosNum()
  local showVisitNum = 0
  for i = 1, num do
    local visitInfo = HomeChestMgr:getVisitInfo(i - 1)
    if visitInfo.action == 2 or visitInfo.action == 5 then
      if nickName == visitInfo.nickName then
        return visitInfo.uin
      end
      showVisitNum = showVisitNum + 1
    end
    if 4 < showVisitNum then
      break
    end
  end
  return 0
end

function WateringRich_OnClick()
  if arg1 ~= "LeftButton" then
    local uin = GetWateringUin(arg1)
    if AccountManager:isFreeze() then
      ShowGameTips(GetS(762), 3)
      return
    end
    if BuddyManager:requestBuddyWatch(uin) then
      SearchWatchUin = uin
    end
  end
end

function UpdateAllFruit(num)
  for i = 1, 5 do
    local fruit = getglobal("HomeChestFrameFruit" .. i)
    if i <= num and IsSelfChest() then
      fruit:Show()
      UpdateOneFruit(i)
    else
      fruit:Hide()
    end
  end
  if not IsHomeChestFruitReported then
    IsHomeChestFruitReported = true
  end
end

function UpdateOneFruit(index)
  local chestTreeInfo = HomeChestMgr:getSelfChestTreeInfo()
  if chestTreeInfo == nil then
    return
  end
  local chestInfosNum = HomeChestMgr:getChestInfosNum()
  if index > chestInfosNum then
    return
  end
  local chestInfo = HomeChestMgr:getChestInfo(index - 1)
  local fruit = getglobal("HomeChestFrameFruit" .. index)
  local bkg = getglobal(fruit:GetName() .. "Bkg")
  local ripeUvA = getglobal(fruit:GetName() .. "RipeUvA")
  local icon = getglobal(fruit:GetName() .. "Icon")
  local price = getglobal(fruit:GetName() .. "Price")
  local beanIcon = getglobal(fruit:GetName() .. "BeanIcon")
  local descBkg = getglobal(fruit:GetName() .. "DescBkg")
  local open = getglobal(fruit:GetName() .. "Open")
  local ripening = getglobal(fruit:GetName() .. "Ripening")
  local openGrowUp = getglobal(fruit:GetName() .. "OpenGrowUp")
  local time = getglobal(fruit:GetName() .. "Time")
  local timeIcon = getglobal(fruit:GetName() .. "TimeIcon")
  local adIcon = getglobal(fruit:GetName() .. "ADIcon")
  local adTipsBkg = getglobal(fruit:GetName() .. "ADTipsBkg")
  local adTipsDesc = getglobal(fruit:GetName() .. "ADTipsDesc")
  local type = chestInfo.type
  local fruitDef = DefMgr:getFruitDef(type)
  if fruitDef == nil then
    return
  end
  ripeUvA:Hide()
  icon:SetTexture("items/" .. fruitDef.Icon .. ".png")
  if type == 1 then
    if not IsHomeChestFruitReported and fruit:IsShown() then
      standReportEvent("605", "MINI_MY_HOMELAND_FRUITINTERFACE", "Fruit_Glod", "view")
    end
    bkg:SetTexUV("img_board_garden_y")
    openGrowUp:Hide()
    time:Hide()
    price:Show()
    beanIcon:Show()
    ripening:Hide()
    open:Hide()
    adIcon:Hide()
    adTipsBkg:Hide()
    adTipsDesc:Hide()
    if not ripeUvA:IsShown() then
      ripeUvA:Show()
      ripeUvA:SetSize(250, 300)
      ripeUvA:SetUVAnimation(120, true)
    end
    price:SetText(fruitDef.OpCost)
    if 0 < lotteryGoldenFruitNum then
      beanIcon:SetTexture("items/icon10011.png", true)
      price:SetText(GetS(30218))
    else
      beanIcon:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
      beanIcon:SetTexUV("icon_bean")
    end
    if nil ~= AccountManager.check_chest_bonus and AccountManager:check_chest_bonus() then
      price:Hide()
      beanIcon:Hide()
      descBkg:Show()
      open:Show()
      open:SetText(GetS(198))
    end
  else
    local water = chestTreeInfo.water
    if water > Lack_Water_Max then
      bkg:SetTexUV("img_board_garden_green")
    elseif water > Dry_Water_Max then
      bkg:SetTexUV("img_board_garden_b")
    else
      bkg:SetTexUV("img_board_garden_o")
    end
    local state = chestInfo.state
    if state == 2 then
      openGrowUp:Hide()
      time:Hide()
      price:Hide()
      beanIcon:Hide()
      ripening:Hide()
      descBkg:Show()
      open:Show()
      open:SetText(GetS(198))
      adIcon:Hide()
      adTipsBkg:Hide()
      adTipsDesc:Hide()
      if not ripeUvA:IsShown() then
        ripeUvA:Show()
        ripeUvA:SetSize(180, 200)
        ripeUvA:SetUVAnimation(120, true)
        GetMusicManager():PlaySound2D("sounds/ui/plant/plant_fruit_ripe.ogg", 1)
      end
      SetMatureFruit(fruit:GetName(), true, chestInfo)
      NewRedDotMgr:UpdateRedDotItem(NewRedDotConst.E_DataType.HomeFruit, index)
    elseif state == 1 then
      openGrowUp:Hide()
      open:Hide()
      time:Show()
      price:Show()
      beanIcon:Show()
      ripening:Show()
      if water > Lack_Water_Max then
        timeIcon:SetTexUV("icon_time_h")
      elseif water > Dry_Water_Max then
        timeIcon:SetTexUV("icon_time_h")
      else
        timeIcon:SetTexUV("icon_time_h")
      end
      local cost = getUnlockCost(chestInfo, fruitDef)
      price:SetText(cost)
      local position_id = 5
      if IsAdUseNewLogic(position_id) then
        local function callback(result, ad_info)
          if result then
            adIcon:Show()
            
            adTipsBkg:Show()
            adTipsDesc:Show()
          else
            adIcon:Hide()
            adTipsBkg:Hide()
            adTipsDesc:Hide()
          end
        end
        
        local ad_info = ad_data_new.GetAdInfoByPosId(position_id)
        if ad_info then
          local result = ad_data_new.canShow(position_id, ad_info) or false
          callback(result, ad_info)
        else
          GetInst("AdService"):IsAdCanShow(position_id, callback)
        end
      elseif t_ad_data.canShow(5) then
        adIcon:Show()
        adTipsBkg:Show()
        adTipsDesc:Show()
      else
        adIcon:Hide()
        adTipsBkg:Hide()
        adTipsDesc:Hide()
      end
      SetMatureFruit(fruit:GetName(), false, chestInfo)
    else
      repeat
        time:Hide()
        ripening:Hide()
        openGrowUp:Show()
        bkg:SetTexUV("img_board_garden_g")
        adIcon:Hide()
        adTipsBkg:Hide()
        adTipsDesc:Hide()
        price:Hide()
        beanIcon:Hide()
        descBkg:Show()
        open:Show()
        open:SetText(GetS(362))
        do break end -- pseudo-goto
        open:Hide()
        price:Show()
        beanIcon:Show()
        price:SetText(fruitDef.OpCost)
      until true
    end
    if not IsHomeChestFruitReported and fruit:IsShown() then
      standReportEvent("605", "MINI_MY_HOMELAND_FRUITINTERFACE", "Fruit_Free", "view", {
        standby1 = chestInfo.type,
        standby2 = chestInfo.state,
        slot = index
      })
    end
  end
  UpdateFruistRedDot(index)
end

function SetMatureFruit(fruitName, isDirect, chestInfo)
  local adTips = getglobal(fruitName .. "ADTips")
  local adIcon = getglobal(fruitName .. "ADIcon")
  if isDirect then
    if adTips:IsShown() then
      adTips:Hide()
    end
    if adIcon:IsShown() then
      adIcon:Hide()
    end
  else
    adTips:Hide()
    adIcon:Hide()
    if GetFruitRealState(chestInfo) == 1 then
      local position_id = 5
      if IsAdUseNewLogic(position_id) then
        local function callback(result, ad_info)
          if result then
            if not adTips:IsShown() then
              adTips:Show()
            end
            if not adIcon:IsShown() then
              adIcon:Show()
            end
          end
        end
        
        local ad_info = ad_data_new.GetAdInfoByPosId(position_id)
        if ad_info then
          local result = ad_data_new.canShow(position_id, ad_info) or false
          callback(result, ad_info)
        else
          GetInst("AdService"):IsAdCanShow(position_id, callback)
        end
      elseif t_ad_data.canShow(5) then
        if not adTips:IsShown() then
          adTips:Show()
        end
        if not adIcon:IsShown() then
          adIcon:Show()
        end
      end
    end
  end
end

local t_FruitPositon = {
  0,
  -100,
  -194,
  -285,
  -375
}

function UpdateFruitPosition(num)
  local fruit = getglobal("HomeChestFrameFruit1")
  fruit:SetPoint("top", "HomeChestFrameFruit", "top", t_FruitPositon[num], 0)
end

function UpdatePlant2ModelLevelUp()
  if getglobal("HomeChestFrameFruitInfo"):IsShown() then
    return
  end
  if getglobal("OpenFruitFrame"):IsShown() then
    return
  end
  if getglobal("PokedexFrame"):IsShown() then
    return
  end
  if IsChestTreeLevelUp then
    return
  end
  if IsInFriendChest then
    return
  end
  IsChestTreeModelLevelUp = false
  ModelLevelUpEffectTime = 0
  local plantView = getglobal("HomeChestFramePlantView")
  plantView:playActorAnim(100204, 1)
  plantView:playEffect("plant_levelup_1", 1)
  GetMusicManager():PlaySound2D("sounds/ui/plant/plant_levelup_1.ogg", 1)
end

function UpdatePlantLvUpReward()
  if getglobal("HomeChestFrameFruitInfo"):IsShown() then
    return
  end
  if getglobal("OpenFruitFrame"):IsShown() then
    return
  end
  if getglobal("GameRewardFrame"):IsShown() then
    return
  end
  local chestTreeInfo = HomeChestMgr:getSelfChestTreeInfo()
  local lv
  if chestTreeInfo ~= nil then
    lv = chestTreeInfo.level
  else
    IsChestTreeLevelUp = false
  end
  local addLevel = lv - CurPlaneLv > chestTreeInfo.addLevel and lv - CurPlaneLv or chestTreeInfo.addLevel
  CurPlaneLv = lv
  local beginLv = lv - addLevel + 1
  local t_GetItems = {}
  for i = beginLv, lv do
    local plantDef = DefMgr:getPlantDef(i)
    if plantDef ~= nil and plantDef.RewardID[0] ~= 0 then
      for j = 1, 5 do
        if plantDef.RewardID[j - 1] > 0 then
          local itemId = plantDef.RewardID[j - 1]
          local itemNum = plantDef.RewardNum[j - 1]
          local rewardTitle = string.gsub(GetS(882), "@level", i)
          table.insert(t_GetItems, {
            id = itemId,
            num = itemNum,
            title = rewardTitle
          })
        end
      end
    end
  end
  if 0 < #t_GetItems then
    local title = string.gsub(GetS(882), "@level", lv)
    SetGameRewardFrameInfo(title, t_GetItems, "")
    AccountManager:getAccountData():notifyServerOpChestTreeGift(1)
  else
    IsChestTreeLevelUp = false
  end
  HomeChestMgr:afterGotChestTreeLevelUpBonus()
  HomelandCallModuleScript("HomelandNpcModule", "updateHomeChestNpcModel")
end

function PlantInfoSwitchBtn_OnClick()
  local content = getglobal("HomeChestFramePlantInfoContent")
  if content:IsShown() then
    content:Hide()
  else
    content:Show()
  end
end

function ChestInteractiveBtnTemplate_OnClick()
  local this = this
  local bIsOk = false
  local action = 2
  GetMusicManager():PlaySound2D("sounds/ui/plant/plant_water_click.ogg", 1)
  if not IsInFriendChest then
    action = 1
    if HomeChestMgr:requestActionReq(AccountManager:getUin(), action) then
      standReportEvent("605", "MINI_MY_HOMELAND_FRUITINTERFACE", "WaterDrop", "click")
      bIsOk = true
      ShowGameTips(GetS(398), 3)
      GetMusicManager():PlaySound2D("sounds/ui/plant/plant_water_get.ogg", 1)
      local plantView = getglobal("HomeChestFramePlantView")
      plantView:playActorAnim(100203, 1)
    end
  else
    if getglobal(this:GetName() .. "Worms"):IsShown() then
      action = 5
    end
    local bRet, info = HomeChestMgr:requestActionReq(ShowChestFriendUin, action)
    if bRet and info then
      print("requestActionReq,info = ", info)
      bIsOk = true
      this:Hide()
      if action == 2 then
        standReportEvent("605", "MINI_MY_HOMELAND_FRIEND", "Watering", "click")
        ShowGameTips(GetS(393, info.TreeExp, info.AddMinibean), 3, nil, nil, nil, true)
        if friendservice.enabled then
          local homeinfo = GetMyFriendHomeInfo(ShowChestFriendUin)
          if homeinfo and homeinfo.water > 0 then
            homeinfo.water = homeinfo.water - 1
          end
        else
          AccountManager:addWater(ShowChestFriendUin, -1)
        end
        AccountManager:getAccountData():notifyServerOpChestTreeGift(1)
        WWW_ma_water()
        Homechest_WaterCtrl:HandleWaterOrWorms("water")
        ShowNotifyFriendWindow(ShowChestFriendUin)
        if GetInst("ComeBackSysConfig"):IsNeedReportEvent(5) then
          GetInst("ComeBackSysConfig"):RequestEvent(5)
        end
      else
        standReportEvent("605", "MINI_MY_HOMELAND_FRIEND", "Lnsecticidal", "click")
        ShowGameTips(GetS(394, info.TreeExp, info.AddMinibean), 3, nil, nil, nil, true)
        if friendservice.enabled then
          local homeinfo = GetMyFriendHomeInfo(ShowChestFriendUin)
          if homeinfo and 0 < homeinfo.worms then
            homeinfo.worms = homeinfo.worms - 1
          end
        else
          AccountManager:addWorms(ShowChestFriendUin, -1)
        end
        AccountManager:getAccountData():notifyServerOpChestTreeGift(1)
        Homechest_WaterCtrl:HandleWaterOrWorms("worms")
      end
      local plantView = getglobal("HomeChestFramePlantView")
      ModelGetBeanEffectTime = 0
    end
  end
  if bIsOk then
    local nType = 5
    if action == 5 then
      nType = 1012
      ArchievementGetInstance().func:checkTotalAdd(nType, 1, 3, "homechest_monster")
      NewBattlePassEventOnTrigger("homechestworms")
    else
      nType = 1011
      ArchievementGetInstance().func:checkTotalAdd(nType, 1, 5, "homechest_water")
      NewBattlePassEventOnTrigger("homechestwater")
    end
    ActivityTriggerReportEvent(3012, 1)
  end
end

local CurSelectFruitIndex = 0

function FruitBtnTemplate_OnClick()
  print("FruitBtnTemplate_OnClick:")
  local index = this:GetClientID()
  if index and index == g_enum_comm.homechest.GolderFruitUIIndex then
    getglobal("HomeChestFrame"):Hide()
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    ShopJumpTabView(shoptabDta.gashapon, 2, {
      subTabType = shoptabDta.mountsMall
    })
    return
  end
  local chestInfo = HomeChestMgr:getChestInfo(index - 1)
  if chestInfo.type == 1 or GetFruitRealState(chestInfo) == 1 then
    UpdateFruitInfo(index)
    if chestInfo.type == 1 then
      local chestTreeInfo = HomeChestMgr:getSelfChestTreeInfo()
      if nil ~= AccountManager.check_chest_bonus and AccountManager:check_chest_bonus() then
        local code = AccountManager:chest_bonus()
        if code == ErrorCode.OK then
          UpdateHomeChestInfo(true)
          if AccountManager:check_chest_bonus() then
          end
          ArchievementGetInstance().func:checkTotalAdd(1014, 1, 5, "homechest_fruit")
        end
        return
      end
    end
    if not getglobal("HomeChestFrameFruitInfo"):IsShown() then
      getglobal("HomeChestFrameFruitInfo"):Show()
      if GetInst("MiniUIManager") then
        GetInst("MiniUIManager"):PushUIViewToHistory("HomeChestFrameFruitInfo", {enableEscapeClose = true, onAccelKey_Escape = HomeChestFrameFruitInfo_OnClick}, true, true)
      end
    end
  else
    SetCurSelectFruitIndex(index)
    if GetFruitRealState(chestInfo) == 0 then
      HomeChestFrameFruitInfoOpenGrowUpBtn_OnClick()
    elseif GetFruitRealState(chestInfo) == 2 then
      HomeChestFrameFruitInfoOpenFruitBtn_OnClick()
    end
  end
end

function HomeChestFrameLevelLove_OnClick()
  local CurHomeChestInfo = AccountManager:get_chest_baoxianginfo()
  local CurHomeChestDef = CurHomeChestInfo.def
  if CurHomeChestInfo.tick < CurHomeChestDef.Time then
    getglobal("HomeChestFrameLevelChestInfo"):Show()
  else
    AccountManager:chest_lingqu_baoxiang()
    getglobal("HomeChestFrameLevelChestInfo"):Hide()
    IsSetLoveRightPosition = false
    IsLoveLevelProgressChange = false
    local loveUvA = getglobal("HomeChestFrameLoveProgressBarUvA")
    if loveUvA:IsShown() then
      loveUvA:Hide()
    end
    getglobal("HomeChestFrameLove"):Hide()
    if CurHomeChestDef.Type == 1 then
      local t_Items = {}
      table.insert(t_Items, {
        id = CurHomeChestDef.InvolvedID,
        num = 1
      })
      SetGameRewardPropsType(CurHomeChestDef.Type)
      SetGameRewardFrameInfo(GetS(4892), t_Items, "")
      UpdatePokedexFrame(CurHomeChestDef.InvolvedID)
    elseif CurHomeChestDef.Type == 2 then
      local param = {
        shareType = "role",
        model = CurHomeChestDef.InvolvedID,
        type = 1
      }
      if not GetInst("UIManager"):GetCtrl("Shop") then
        local shoptabDta = GetInst("ShopDataManager"):getTabData()
        ShopJumpTabView(shoptabDta.commend)
        GetInst("UIManager"):GetCtrl("Shop"):CloseBtnClicked()
      end
      GetInst("UIManager"):GetCtrl("Shop"):PopGetRoleView(param)
    elseif CurHomeChestDef.Type == 3 then
      SetRoleSkinShow2UseItem(3, CurHomeChestDef.InvolvedID)
      local skinDef = RoleSkinCsv:get(CurHomeChestDef.InvolvedID)
      SetCurrentHomeChestRewardID(skinDef.ID)
    elseif CurHomeChestDef.Type == 4 then
      local param = {
        shareType = "ride",
        model = CurHomeChestDef.InvolvedID,
        type = 1
      }
      if not GetInst("UIManager"):GetCtrl("Shop") then
        local shoptabDta = GetInst("ShopDataManager"):getTabData()
        ShopJumpTabView(shoptabDta.commend)
        GetInst("UIManager"):GetCtrl("Shop"):CloseBtnClicked()
      end
      GetInst("UIManager"):GetCtrl("Shop"):PopGetMountView(param)
    else
      local t_Items = {}
      table.insert(t_Items, {
        id = CurHomeChestDef.InvolvedID,
        num = 1
      })
      SetGameRewardPropsType(CurHomeChestDef.Type)
      SetGameRewardFrameInfo(GetS(4892), t_Items, "")
    end
  end
end

function SetLevelLovePosition()
  IsSetLoveRightPosition = true
  local plantView = getglobal("HomeChestFramePlantView")
  local ScreenX = 0
  local ScreenY = 0
  local anchorID = 555
  local plantBody = plantView:getActorBody(1)
  if plantBody then
    ScreenX, ScreenY = plantView:getPointToScreen(ScreenX, ScreenY, plantBody, anchorID, 1)
    local scale = UIFrameMgr:GetScreenScale()
    ScreenX = math.ceil(ScreenX / scale)
    ScreenY = math.ceil(ScreenY / scale)
    local levelloveFrame = getglobal("HomeChestFrameLove")
    levelloveFrame:SetPoint("center", "HomeChestFrame", "topleft", ScreenX, ScreenY)
  end
end

function HomeChestFrameLevelChestInfoCloseBtn_OnClick()
  getglobal("HomeChestFrameLevelChestInfo"):Hide()
end

function RewardModelDisplay(type, id, level)
  local rewardView = getglobal("HomeChestFrameLevelChestInfoRewardView")
  if type == 2 then
    local roleDef = DefMgr:getRoleDef(id, level)
    local player = UIActorBodyManager:getRoleBody(id - 1, false)
    if roleDef ~= nil then
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        rewardView:attachActorBody(player)
      else
        player:attachUIModelView(rewardView)
      end
      rewardView:playActorAnim(100100, 0)
    end
    rewardView:stopEffect(1038, 0)
    rewardView:addBackgroundEffect("particles/shop_unlock.ent", 0, 80, 150)
    rewardView:playActorAnim(100108, 0)
    RoleViewScale = 0.8
    player:setScale(RoleViewScale)
  elseif type == 3 then
    rewardView:playActorAnim(100108, 0)
    rewardView:stopEffect(1038, 0)
    rewardView:addBackgroundEffect("particles/shop_unlock.ent", 0, 80, 150)
    SkinViewScale = 0.8
    local player = UIActorBodyManager:getSkinBody(id, false)
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      rewardView:attachActorBody(player)
    else
      player:attachUIModelView(rewardView)
    end
    player:setScale(SkinViewScale)
  else
    local monsterDef = MonsterCsv:get(id + level)
    RideViewScale = 0.6
    local horse = UIActorBodyManager:getHorseBody(id + level, false)
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      rewardView:attachActorBody(horse, 0, false)
    else
      horse:attachUIModelView(rewardView, 0, false)
    end
    rewardView:playActorAnim(100108, 0)
    rewardView:stopEffect(1038, 0)
    rewardView:addBackgroundEffect("particles/shop_unlock.ent", 0, 80, 150)
    horse:setScale(RideViewScale)
    rewardView:setRotateAngle(40)
  end
end

function HomeChestFrameLevelChestInfo_OnShow()
  if getglobal("HomeChestFrameLevelChestInfo"):IsShown() then
    local CurHomeChestInfo = AccountManager:get_chest_baoxianginfo()
    local CurHomeChestDef = CurHomeChestInfo.def
    local icon = getglobal("HomeChestFrameLevelChestInfoIcon")
    local iconName = "ui/"
    if CurHomeChestDef.Type == 1 then
      SetItemIcon(icon, CurHomeChestDef.InvolvedID)
    elseif CurHomeChestDef.Type == 2 then
      iconName = iconName .. "roleicons/" .. CurHomeChestDef.IconName .. ".png"
      icon:SetTexture(iconName, true)
      RewardModelDisplay(2, CurHomeChestDef.InvolvedID, CurHomeChestDef.Level)
    elseif CurHomeChestDef.Type == 3 then
      iconName = iconName .. "roleicons/" .. CurHomeChestDef.IconName .. ".png"
      icon:SetTexture(iconName, true)
      RewardModelDisplay(3, CurHomeChestDef.InvolvedID, CurHomeChestDef.Level)
    elseif CurHomeChestDef.Type == 4 then
      iconName = iconName .. "rideicons/" .. CurHomeChestDef.IconName .. ".png"
      icon:SetTexture(iconName, true)
      RewardModelDisplay(4, CurHomeChestDef.InvolvedID, CurHomeChestDef.Level)
    else
      SetItemIcon(icon, CurHomeChestDef.InvolvedID)
    end
    local title = getglobal("HomeChestFrameLevelChestInfoName")
    local desc = getglobal("HomeChestFrameLevelChestInfoDesc")
    title:SetText(GetS(CurHomeChestDef.NameStringID))
    desc:SetText(GetS(CurHomeChestDef.DescStringID))
    local text = getglobal("HomeChestFrameLevelChestInfoGet")
    local c = ":" .. "#c52c8ff" .. CurHomeChestInfo.tick .. "#n" .. "/" .. "#cf7e3a6" .. CurHomeChestDef.Time .. "#n"
    text:SetText(GetS(6009) .. c)
  end
end

function HomeChestFrameFruitInfoCloseBtn_OnClick()
  getglobal("HomeChestFrameFruitInfo"):Hide()
  CurSelectFruitIndex = 0
end

function HomeChestFrameFruitInfoTips_OnMouseEnter()
  if GetClientInfo():isPC() then
    SetHomeChestFrameFruitInfoTipsFrame()
  end
end

function HomeChestFrameFruitInfoTips_OnMouseLeave()
  if GetClientInfo():isPC() then
    getglobal("HomeChestFrameFruitInfoTipsFrame"):Hide()
  end
end

function HomeChestFrameFruitInfoTips_OnMouseDown()
  FruitInfoTipsBtnLongPressing = false
end

function HomeChestFrameFruitInfoTips_OnMouseUp()
  FruitInfoTipsBtnLongPressing = true
  getglobal("HomeChestFrameFruitInfoTipsFrame"):Hide()
end

function HomeChestFrameFruitInfoTips_MouseDownUpdate()
  if arg1 > 0.6 and not FruitInfoTipsBtnLongPressing then
    FruitInfoTipsBtnLongPressing = true
    SetHomeChestFrameFruitInfoTipsFrame()
  end
end

function SetHomeChestFrameFruitInfoTipsFrame()
  local chestInfosNum = HomeChestMgr:getChestInfosNum()
  if 0 < CurSelectFruitIndex and chestInfosNum >= CurSelectFruitIndex then
    local chestInfo = HomeChestMgr:getChestInfo(CurSelectFruitIndex - 1)
    if chestInfo then
      local text = ""
      if chestInfo.type == 1 or chestInfo.type == 4 then
        text = GetS(1220)
      elseif chestInfo.type == 2 then
        text = GetS(1218)
      elseif chestInfo.type == 3 then
        text = GetS(1219)
      end
      getglobal("HomeChestFrameFruitInfoTipsFrameText"):SetText(text, 224, 220, 202)
      local height = getglobal("HomeChestFrameFruitInfoTipsFrameText"):GetTotalHeight() / UIFrameMgr:GetScreenScaleY()
      print("kekeke SetHomeChestFrameFruitInfoTipsFrame height", height)
      getglobal("HomeChestFrameFruitInfoTipsFrameBkg"):SetHeight(height + 55)
      getglobal("HomeChestFrameFruitInfoTipsFrameBkg1"):SetHeight(height + 12)
      if not getglobal("HomeChestFrameFruitInfoTipsFrame"):IsShown() then
        getglobal("HomeChestFrameFruitInfoTipsFrame"):Show()
      end
    end
  end
end

function HomeChestFrameFruitInfoTipsFrame_OnClick()
  getglobal("HomeChestFrameFruitInfoTipsFrame"):Hide()
end

function HomeChestFrameFruitInfo_OnClick()
  getglobal("HomeChestFrameFruitInfo"):Hide()
  CurSelectFruitIndex = 0
end

function HomeChestFrameFruitInfo_OnLoad()
  this:setUpdateTime(1)
  local text = string.gsub(GetS(1221), "#L", "#L#ce0dcca")
  getglobal("HomeChestFrameFruitInfoTips"):SetText(text, 224, 220, 202)
end

function HomeChestFrameFruitInfo_OnUpdate()
  local chestInfosNum = HomeChestMgr:getChestInfosNum()
  if 0 < CurSelectFruitIndex and chestInfosNum >= CurSelectFruitIndex then
    local chestInfo = HomeChestMgr:getChestInfo(CurSelectFruitIndex - 1)
    local time = chestInfo.time - AccountManager:getSvrTime()
    if 0 < time then
      local timeFont = getglobal("HomeChestFrameFruitInfoUnLockTime")
      local hour = math.floor(time / 3600)
      local remain = time - hour * 3600
      local minute = math.floor(remain / 60)
      local seconds = remain - minute * 60
      if 0 < hour and hour < 10 then
        hour = "0" .. hour
      end
      if 0 < minute and minute < 10 then
        minute = "0" .. minute
      end
      if 0 < seconds and seconds < 10 then
        seconds = "0" .. seconds
      end
      local text = hour .. ":" .. minute .. ":" .. seconds
      timeFont:SetText(text)
    end
  end
end

function UpdateFruitInfo(index)
  repeat
    local chestInfosNum = HomeChestMgr:getChestInfosNum()
    if index > chestInfosNum then
      return
    end
    local chestInfo = HomeChestMgr:getChestInfo(index - 1)
    CurSelectFruitIndex = index
    local fruit = getglobal("HomeChestFrameFruit" .. index)
    local fruitCenter = (fruit:GetRealLeft() + fruit:GetRealRight()) / 2
    local chenDi = getglobal("HomeChestFrameFruitInfoChenDi")
    local chenDiLeft = chenDi:GetRealLeft()
    local chenDiRight = chenDi:GetRealRight()
    local leftArrow = getglobal("HomeChestFrameFruitInfoLeftArrow")
    local midArrow = getglobal("HomeChestFrameFruitInfoMidArrow")
    local rightArrow = getglobal("HomeChestFrameFruitInfoRightArrow")
    local scale = UIFrameMgr:GetScreenScaleY()
    if fruitCenter < chenDiLeft + 38 then
      midArrow:Hide()
      rightArrow:Hide()
      leftArrow:SetPoint("topright", chenDi:GetName(), "bottomLeft", 43, -44)
    elseif fruitCenter > chenDiRight - 38 then
      leftArrow:Hide()
      midArrow:Hide()
      rightArrow:SetPoint("topleft", chenDi:GetName(), "bottomright", -57, -52)
    else
      leftArrow:Hide()
      rightArrow:Hide()
      midArrow:SetPoint("top", chenDi:GetName(), "bottomleft", fruitCenter - chenDiLeft, -22)
    end
    local fruitDef = DefMgr:getFruitDef(chestInfo.type)
    if fruitDef == nil then
      return
    end
    getglobal("HomeChestFrameFruitInfoName"):SetText(fruitDef.Name)
    getglobal("HomeChestFrameFruitInfoIcon"):SetTexture("items/" .. fruitDef.Icon .. ".png")
    getglobal("HomeChestFrameFruitInfoGet"):SetText(fruitDef.Desc, 224, 220, 202)
    local unLock = getglobal("HomeChestFrameFruitInfoUnLock")
    local unLockTimeTitle = getglobal(unLock:GetName() .. "TimeTitle")
    local unLockTimeIcon = getglobal(unLock:GetName() .. "TimeIcon")
    local unLockTime = getglobal(unLock:GetName() .. "Time")
    local unLockBtn = getglobal(unLock:GetName() .. "Btn")
    local unLockPrice = getglobal(unLock:GetName() .. "BtnPrice")
    local unLockBeanIcon = getglobal(unLock:GetName() .. "BtnBeanIcon")
    local unLockName = getglobal(unLock:GetName() .. "BtnName")
    local unLockBtn1 = getglobal(unLock:GetName() .. "Btn1")
    local unLockPrice1 = getglobal(unLock:GetName() .. "Btn1Price")
    local unLockName1 = getglobal(unLock:GetName() .. "Btn1Name")
    local adBtn = getglobal(unLock:GetName() .. "ADBtn")
    local openGrowUp = getglobal("HomeChestFrameFruitInfoOpenGrowUp")
    local growUpBeanIcon = getglobal(openGrowUp:GetName() .. "BtnBeanIcon")
    local growUpPrice = getglobal(openGrowUp:GetName() .. "BtnPrice")
    local openFruit = getglobal("HomeChestFrameFruitInfoOpenFruit")
    unLockBtn1:Hide()
    adBtn:Hide()
    if chestInfo.type == 1 then
      standReportEvent(608, "MINI_MY_HOMELAND_GOLDFRUIT_CHOICE", "-", "view")
      openGrowUp:Hide()
      openFruit:Hide()
      unLock:Show()
      unLockTimeTitle:Hide()
      unLockTimeIcon:Hide()
      unLockTime:Hide()
      unLockBtn1:Show()
      unLockBtn:SetPoint("bottomright", "HomeChestFrameFruitInfoUnLock", "bottomright", "-28", "-16")
      local UnLockPriceCost, UnLockPriceType = 1, 1
      if 0 < lotteryGoldenFruitNum then
        unLockPrice:SetText(GetS(30218))
        unLockBeanIcon:SetTexture("items/icon10011.png", true)
      else
        unLockPrice:SetText(fruitDef.OpCost)
        UnLockPriceType = 0
        UnLockPriceCost = fruitDef.OpCost
        unLockBeanIcon:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
        unLockBeanIcon:SetTexUV("icon_bean")
      end
      unLockName:SetText(GetS(364))
      local fruitDef1 = DefMgr:getFruitDef(5)
      if fruitDef1 ~= nil then
        unLockPrice1:SetText(fruitDef1.OpCost)
        unLockName1:SetText(GetS(365))
      end
      standReportEvent(608, "MINI_MY_HOMELAND_GOLDFRUIT_CHOICE", "Buy_1", "view", {standby1 = UnLockPriceType, standby2 = UnLockPriceCost})
      standReportEvent(608, "MINI_MY_HOMELAND_GOLDFRUIT_CHOICE", "Buy_10", "view", {
        standby1 = 0,
        standby2 = fruitDef1.OpCost
      })
    elseif GetFruitRealState(chestInfo) == 0 then
      openFruit:Hide()
      unLock:Hide()
      openGrowUp:Show()
      growUpBeanIcon:Hide()
      growUpPrice:SetText(GetS(3518))
      do break end -- pseudo-goto
      growUpBeanIcon:Show()
      growUpPrice:SetText(fruitDef.OpCost)
    elseif GetFruitRealState(chestInfo) == 1 then
      openGrowUp:Hide()
      openFruit:Hide()
      unLock:Show()
      unLockTimeTitle:Show()
      unLockTimeIcon:Show()
      unLockTime:Show()
      unLockBtn:SetPoint("bottomright", "HomeChestFrameFruitInfoUnLock", "bottomright", -28, -16)
      local chestTreeInfo = HomeChestMgr:getSelfChestTreeInfo()
      if chestTreeInfo ~= nil then
        local water = chestTreeInfo.water
        if water > Lack_Water_Max then
          unLockTimeIcon:SetTexUV("icon_time_h.png")
        elseif water > Dry_Water_Max then
          unLockTimeIcon:SetTexUV("icon_time_h.png")
        else
          unLockTimeIcon:SetTexUV("icon_time_h.png")
        end
      end
      local cost = getUnlockCost(chestInfo, fruitDef)
      unLockPrice:SetText(cost)
      unLockName:SetText(GetS(205))
      unLockBeanIcon:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
      unLockBeanIcon:SetTexUV("icon_bean")
      local position_id = 5
      if IsAdUseNewLogic(position_id) then
        local function callback(result, ad_info)
          if result then
            unLockBtn:SetPoint("bottomleft", "HomeChestFrameFruitInfoUnLock", "bottomleft", 28, -16)
            
            adBtn:Show()
            AD_StandReportEventShow(0, 5)
            if AccountManager.ad_show then
              AccountManager:ad_show(position_id)
            end
            GetInst("AdService"):Ad_Show(position_id)
            StatisticsADNew("show", position_id, ad_info)
            if ad_info and ad_info.extra then
              local text = GetS(4979) .. SecondTransforDesc(ad_info.extra.value or 0)
              getglobal("HomeChestFrameFruitInfoUnLockADBtnName"):SetText(text)
            end
          else
            unLockBtn:SetPoint("bottom", "HomeChestFrameFruitInfoUnLock", "bottom", 0, -16)
            adBtn:Hide()
            local chestInfosNum = HomeChestMgr:getChestInfosNum()
            if 0 < chestInfosNum then
              for i = 1, chestInfosNum do
                SetMatureFruit("HomeChestFrameFruit" .. i, true, nil)
              end
            end
          end
        end
        
        local _, platform_id = GetInst("AdService"):GetAdTypeByAdId(position_id)
        if not platform_id then
          callback(false)
        end
        local ad_info = ad_data_new.GetAdInfoByPosId(position_id)
        if ad_info then
          local result = ad_data_new.canShow(position_id, ad_info) or false
          print("UpdateFruitInfo ad_data_new.canShow position_id = ", position_id, ", result = ", result)
          callback(result, ad_info)
        else
          GetInst("AdService"):IsAdCanShow(position_id, callback)
        end
      elseif t_ad_data.canShow(5) then
        unLockBtn:SetPoint("bottomleft", "HomeChestFrameFruitInfoUnLock", "bottomleft", 28, -16)
        adBtn:Show()
        AD_StandReportEventShow(0, 5)
        if AccountManager.ad_show then
          AccountManager:ad_show(5)
        end
        StatisticsAD("show", 5)
        local ad_info = AccountManager.ad_position_info and AccountManager:ad_position_info(5) or nil
        if ad_info and ad_info.extra then
          local text = GetS(4979) .. SecondTransforDesc(ad_info.extra.value)
          getglobal("HomeChestFrameFruitInfoUnLockADBtnName"):SetText(text)
        end
      else
        unLockBtn:SetPoint("bottom", "HomeChestFrameFruitInfoUnLock", "bottom", 0, -16)
        adBtn:Hide()
        local chestInfosNum = HomeChestMgr:getChestInfosNum()
        if 0 < chestInfosNum then
          for i = 1, chestInfosNum do
            SetMatureFruit("HomeChestFrameFruit" .. i, true, nil)
          end
        end
      end
      standReportEvent(609, "MINI_MY_HOMELAND_FREE", "-", "view")
      local now = AccountManager:getSvrTime()
      local time = chestInfo.time - now
      standReportEvent(609, "MINI_MY_HOMELAND_FREE", "MatureImmediately", "view", {standby1 = cost, standby2 = time})
    elseif GetFruitRealState(chestInfo) == 2 then
      openGrowUp:Hide()
      unLock:Hide()
      openFruit:Show()
    end
  until true
end

function GetFruitRealState(chestInfo)
  if chestInfo.state == 1 then
    local time = chestInfo.time - AccountManager:getSvrTime()
    if 0 < time then
      return 1
    else
      return 2
    end
  else
    return chestInfo.state
  end
end

function UpdateFruitInfo2Ripe(index)
  if not getglobal("HomeChestFrameFruitInfo"):IsShown() then
    return
  end
  if index ~= CurSelectFruitIndex then
    return
  end
  local unLock = getglobal("HomeChestFrameFruitInfoUnLock")
  local openGrowUp = getglobal("HomeChestFrameFruitInfoOpenGrowUp")
  local openFruit = getglobal("HomeChestFrameFruitInfoOpenFruit")
  unLock:Hide()
  openGrowUp:Hide()
  openFruit:Show()
end

function getUnlockCost(chestInfo, fruitDef)
  if chestInfo.type == 1 then
    return fruitDef.OpCost
  elseif chestInfo.state == 1 then
    local time = chestInfo.time - AccountManager:getSvrTime()
    if 0 < time then
      local ripeCost = fruitDef.RipeCost1
      local cost = math.ceil(time / 600) * ripeCost
      return cost
    end
  end
  return 0
end

function HomeChestFrameFruitInfoUnLockBtn_OnClick()
  local chestInfosNum = HomeChestMgr:getChestInfosNum()
  if CurSelectFruitIndex <= 0 or chestInfosNum < CurSelectFruitIndex then
    return
  end
  local chestInfo = HomeChestMgr:getChestInfo(CurSelectFruitIndex - 1)
  local fruitDef = DefMgr:getFruitDef(chestInfo.type)
  if fruitDef == nil then
    return
  end
  local chestInfo = HomeChestMgr:getChestInfo(CurSelectFruitIndex - 1)
  local cost = getUnlockCost(chestInfo, fruitDef)
  local price, costType = cost, 0
  if 0 < lotteryGoldenFruitNum then
    price, costType = 1, 1
  end
  if chestInfo.type == 1 then
    standReportEvent(608, "MINI_MY_HOMELAND_GOLDFRUIT_CHOICE", "Buy_1", "click", {standby1 = costType, standby2 = price})
  elseif chestInfo and chestInfo.type == 3 then
    local time = chestInfo.time - AccountManager:getSvrTime()
    standReportEvent(609, "MINI_MY_HOMELAND_FREE", "MatureImmediately", "click", {standby1 = cost, standby2 = time})
  end
  if lotteryGoldenFruitNum == 0 then
    local state = CheckMiniBean(cost)
    if state == 0 then
      getglobal("BeanConvertFrame"):Show()
      return
    elseif 1 < state then
      return
    end
  end
  local opType = 2
  if chestInfo.type == 1 then
    opType = 3
  end
  if opType == 3 and GetIWorldConfig():getGameData("againnottips2") == 0 then
    SetConfirmAgainOpenFruitInfo(3, false)
    GetInst("UserTaskInterface"):UserTaskEventReport("HarvestGoldenFruit", 1)
  elseif AccountManager.is_iteminfo_full and AccountManager:is_iteminfo_full() then
    StashIsFullTips_Homechest()
    return
  else
    local result = HomeChestMgr:requestChestReq(opType, CurSelectFruitIndex - 1)
    local event = result and "purchase_succeed" or "purchase_failed"
    if chestInfo.type == 1 then
      standReportEvent(608, "MINI_MY_HOMELAND_GOLDFRUIT_CHOICE", "Buy_1", event, {standby1 = costType, standby2 = price})
    elseif chestInfo.type == 3 then
      local time = chestInfo.time - AccountManager:getSvrTime()
      standReportEvent(609, "MINI_MY_HOMELAND_FREE", "MatureImmediately", event, {standby1 = cost, standby2 = time})
    end
    if result then
      if chestInfo.type == 1 then
        StatisticsTools:gameEvent("ChestFruitEvent", "\230\158\156\229\174\1581\232\191\158\230\138\189", "\233\135\145\230\158\156\229\174\158")
      elseif chestInfo.type == 2 then
        StatisticsTools:gameEvent("ChestFruitEvent", "\230\158\156\229\174\158\231\171\139\229\141\179\230\136\144\231\134\159", "\229\176\143\230\158\156\229\174\158")
      elseif chestInfo.type == 3 then
        StatisticsTools:gameEvent("ChestFruitEvent", "\230\158\156\229\174\158\231\171\139\229\141\179\230\136\144\231\134\159", "\229\164\167\230\158\156\229\174\158")
      elseif chestInfo.type == 4 then
        StatisticsTools:gameEvent("ChestFruitEvent", "\230\158\156\229\174\158\231\171\139\229\141\179\230\136\144\231\134\159", "\233\135\145\230\158\156\229\174\158")
      end
      if chestInfo.type == 1 then
        NewBattlePassEventOnTrigger("opengoldfruit")
        GetInst("UserTaskInterface"):UserTaskEventReport("HarvestGoldenFruit", 1)
        if costType == 1 then
          ActivityTriggerReportEvent(3003, price)
        end
      elseif chestInfo.type == 2 or chestInfo.type == 3 then
        ActivityTriggerReportEvent(3011, 1)
        ActivityTriggerReportEvent(3005, price)
      end
      NewBattlePassEventOnTrigger("openfruit")
      FruitInfoRequestChestReqResult(opType)
    end
  end
end

function HomeChestFrameFruitInfoADBtn_OnClick()
  local chestInfosNum = HomeChestMgr:getChestInfosNum()
  if CurSelectFruitIndex <= 0 or chestInfosNum < CurSelectFruitIndex then
    return
  end
  local callback_data = {
    fruitIndex = CurSelectFruitIndex - 1
  }
  if IsAdUseNewLogic(5) then
    StatisticsADNew("onclick", 5)
  else
    StatisticsAD("onclick", 5)
  end
  AD_StandReportEventShow(0, 5, true)
  if WatchADNetworkTips(OnReqWatchADShortenFruitTime, callback_data) then
    OnReqWatchADShortenFruitTime(callback_data)
  end
end

function HomeChestFrameFruitInfoUnLockBtn1_OnClick()
  if AccountManager.is_iteminfo_full and AccountManager:is_iteminfo_full() then
    StashIsFullTips_Homechest()
    return
  end
  if CurSelectFruitIndex ~= 1 then
    ShowGameTips(GetS(495), 3)
  else
    local fruitDef = DefMgr:getFruitDef(5)
    if fruitDef == nil then
      return
    end
    standReportEvent(608, "MINI_MY_HOMELAND_GOLDFRUIT_CHOICE", "Buy_10", "click", {
      standby1 = 0,
      standby2 = fruitDef.OpCost
    })
    local state = CheckMiniBean(fruitDef.OpCost)
    if state == 0 then
      getglobal("BeanConvertFrame"):Show()
      return
    elseif 1 < state then
      return
    end
    if GetIWorldConfig():getGameData("againnottips") == 0 then
      SetConfirmAgainOpenFruitInfo(4, false)
    else
      local result = HomeChestMgr:requestChestReq(4, CurSelectFruitIndex - 1)
      local event = result and "purchase_succeed" or "purchase_failed"
      standReportEvent(608, "MINI_MY_HOMELAND_GOLDFRUIT_CHOICE", "Buy_10", event, {
        standby1 = 0,
        standby2 = fruitDef.OpCost
      })
      if result then
        StatisticsTools:gameEvent("ChestFruitEvent", "\230\158\156\229\174\15810\232\191\158\230\138\189", "\233\135\145\230\158\156\229\174\158")
        FruitInfoRequestChestReqResult(4)
        NewBattlePassEventOnTrigger("opengoldfruit", 10)
        NewBattlePassEventOnTrigger("openfruit", 10)
        GetInst("UserTaskInterface"):UserTaskEventReport("HarvestGoldenFruit", 10)
        ActivityTriggerReportEvent(3013, 1)
      end
    end
  end
end

function HomeChestFrameFruitInfoOpenGrowUpBtn_OnClick()
  setkv("lobbyTextTip_fruitNearGet", 0)
  local chestInfosNum = HomeChestMgr:getChestInfosNum()
  print("kekeke1", CurSelectFruitIndex, chestInfosNum)
  if CurSelectFruitIndex <= 0 or chestInfosNum < CurSelectFruitIndex then
    return
  end
  local chestInfo = HomeChestMgr:getChestInfo(CurSelectFruitIndex - 1)
  local fruitDef = DefMgr:getFruitDef(chestInfo.type)
  print("kekeke2", chestInfo, fruitDef)
  if fruitDef == nil then
    return
  end
  local isFree = true
  if not isFree and not IsMiniBeanEnough(fruitDef.OpCost) then
    return
  end
  if AccountManager.is_iteminfo_full and AccountManager:is_iteminfo_full() and not isFree then
    StashIsFullTips_Homechest()
    return
  end
  if HomeChestMgr:requestChestReq(1, CurSelectFruitIndex - 1) then
    FruitInfoRequestChestReqResult()
    if not isFree then
      AccountManager:getAccountData():notifyServerOpChestTreeGift(1)
    end
    local name1 = "\230\158\156\229\174\158\229\188\128\229\144\175"
    if chestInfo.type == 2 then
      StatisticsTools:gameEvent("ChestFruitEvent", name1, "\229\176\143\230\158\156\229\174\158")
    elseif chestInfo.type == 3 then
      StatisticsTools:gameEvent("ChestFruitEvent", name1, "\229\164\167\230\158\156\229\174\158")
    elseif chestInfo.type == 4 then
      StatisticsTools:gameEvent("ChestFruitEvent", name1, "\233\135\145\230\158\156\229\174\158")
    end
  end
end

function HomeChestFrameFruitInfoOpenFruitBtn_OnClick()
  local chestInfosNum = HomeChestMgr:getChestInfosNum()
  if CurSelectFruitIndex <= 0 or chestInfosNum < CurSelectFruitIndex then
    return
  end
  if AccountManager.is_iteminfo_full and AccountManager:is_iteminfo_full() then
    StashIsFullTips_Homechest()
    return
  end
  if HomeChestMgr:requestChestReq(3, CurSelectFruitIndex - 1) then
    FruitInfoRequestChestReqResult(3)
    local chestInfo = HomeChestMgr:getChestInfo(CurSelectFruitIndex - 1)
    if chestInfo.type == 1 then
      NewBattlePassEventOnTrigger("opengoldfruit")
      GetInst("UserTaskInterface"):UserTaskEventReport("HarvestGoldenFruit", 1)
    elseif chestInfo.type == 2 or chestInfo.type == 3 then
      ActivityTriggerReportEvent(3011, 1)
    end
    NewBattlePassEventOnTrigger("openfruit")
  end
end

function FruitInfoRequestChestReqResult(opType)
  if getglobal("HomeChestFrameFruitInfo"):IsShown() then
    getglobal("HomeChestFrameFruitInfo"):Hide()
  end
  print("FruitInfoRequestChestReqResult:ok: opType = ", opType)
  if opType then
    if opType == 2 then
      print("harvest:\229\138\160\233\128\159\230\148\182\232\142\183\228\184\128\228\184\170111:")
      local _param = {add = 1}
      ArchievementGetInstance().func:checkTotalAdd(1014, 1, 5, "homechest_fruit")
    elseif opType == 3 then
      print("harvest:\230\138\189\228\184\128\228\184\170111:")
      local _param = {add = 1}
      ArchievementGetInstance().func:checkTotalAdd(1014, 1, 5, "homechest_fruit")
    elseif opType == 4 then
      print("harvest:\230\138\189\229\141\129\228\184\170222:")
      local _param = {add = 10}
      ArchievementGetInstance().func:checkTotalAdd(1014, 10, 5, "homechest_fruit")
    end
  end
end

local ChestAttentionMax = 120

function HideAllChestAttentionCheck()
  for i = 1, ChestAttentionMax do
    local check = getglobal("FriendChestBox" .. i .. "Checked")
    if check:IsShown() then
      local normal = getglobal("FriendChestBox" .. i .. "Normal")
      local name = getglobal("FriendChestBox" .. i .. "Name")
      local uin = getglobal("FriendChestBox" .. i .. "Uin")
      check:Hide()
      normal:Show()
    end
    if isShouQPlatform() then
      local qqChecked = getglobal("FriendChestBoxQQ" .. i .. "Checked")
      if qqChecked:IsShown() then
        local qqNormal = getglobal("FriendChestBoxQQ" .. i .. "Normal")
        qqChecked:Hide()
        qqNormal:Show()
      end
    end
  end
end

function FriendChestBtnTemplate_OnClick(curUin)
  if IsInHomeLandMap and IsInHomeLandMap() and not getglobal("HomeChestFrame"):IsShown() then
    if EnterFriendHomeMap then
      local reportName, uin
      local clientID = this:GetClientID()
      StopCalcFriendHomelandTime()
      local friendUin = GetInst("HomeLandDataManager"):GetCurVisiteHomeMapUin()
      local t = 0
      if friendUin and 0 < friendUin then
        t = GetInst("HomeLandDataManager"):GetEnterFriendHomelandTime(friendUin)
      end
      if clientID == 48 then
        reportName = "LookAround"
        local num = 0
        if friendservice.enabled then
          num = #friendservice.myfriends
        else
          num = BuddyManager:getBuddyNum()
        end
        local index = math.random(1, num)
        uin = friendservice.myfriends[index].uin
        standReportEvent("620", "MINI_MY_HOMELAND_FRIENDS_CONTAINER", "LookAround", "click", {
          standby1 = tostring(t)
        })
        setReportParamsCache("620", "MINI_MY_HOMELAND_FRIENDS_CONTAINER", "LookAround")
      else
        standReportEvent("620", "MINI_MY_HOMELAND_FRIENDS_CONTAINER", "FriendsInformationCard", "click", {
          standby1 = tostring(t)
        })
        reportName = "FriendsInformation"
        uin = tonumber(curUin) and tonumber(curUin) or tonumber(getglobal(this:GetName() .. "Uin"):GetText())
        setReportParamsCache("620", "MINI_MY_HOMELAND_FRIENDS_CONTAINER", "FriendsInformationCard")
      end
      uin = getLongUin(uin)
      EnterFriendHomeMap(uin)
      getglobal("HomeChestFrameFriend"):Hide()
      standReportEvent(6, "MINI_MY_HOMELAND_FRIENDS_LIST", reportName, "click", {standby1 = uin})
      GetInst("HomeLandDataManager"):SetNeedReportMainUIEvent(true)
    end
  else
    local getglobal = getglobal
    if getglobal("HomeChestFrameNpcView"):IsShown() then
      HomeChestFrameNpcViewHide()
    end
    if getglobal("HomeChestFrameLove"):IsShown() then
      EnterFriendChestPre_LevelLoveIsShow = true
      getglobal("HomeChestFrameLove"):Hide()
    end
    local uin = tonumber(curUin) and tonumber(curUin) or tonumber(getglobal(this:GetName() .. "Uin"):GetText())
    uin = getLongUin(uin)
    if ShowChestFriendUin == uin then
      ShowGameTips(GetS(366), 3)
      return
    end
    HideAllChestAttentionCheck()
    if not curUin then
      local checked = getglobal(this:GetName() .. "Checked")
      checked:Show()
    end
    HomeChestMgr:requestChestTreeReq(uin)
    ShowLoadLoopFrame(true, "file:homechest -- func:FriendChestBtnTemplate_OnClick")
    ShowChestFriendUin = uin
    if AccountManager and AccountManager:getUin() ~= ShowChestFriendUin then
      statisticsGameEventNew(650, "OtherHomeChestFrame")
    end
    standReportEvent("605", "MINI_MY_HOMELAND_FRIENDS_LIST_CARD", "Fruit_Friends_Card", "click", {
      standby1 = tostring(ShowChestFriendUin)
    })
    ActivityTriggerReportEvent(3014, 1)
  end
end

function EnterFriendChestShowRoleInfo()
  local getglobal = getglobal
  local num = 0
  if friendservice.enabled then
    num = #friendservice.myfriends
  else
    num = BuddyManager:getBuddyNum()
  end
  if num == 1 then
    return
  end
  local isFriend = false
  local nSelf = 1
  for i = 1, num do
    if ShowChestFriendUin == friendservice.myfriends[i].uin then
      nSelf = i
      isFriend = true
    end
  end
  local buddyDetail
  if isFriend then
    buddyDetail = friendservice.myfriends[nSelf]
  elseif IsInHomeLandMap() then
    local friendProfile
    local friendUin = GetInst("HomeLandDataManager"):GetCurVisiteHomeMapUin()
    if ShowChestFriendUin == friendUin then
      friendProfile = GetInst("HomeLandDataManager"):GetProfileByUin(friendUin)
      if friendProfile then
        local RoleInfo = friendProfile.RoleInfo
        buddyDetail = {}
        buddyDetail.uin = friendUin
        if RoleInfo and RoleInfo.NickName then
          buddyDetail.name = RoleInfo.NickName
          buddyDetail.headmodel = RoleInfo.head_id
          buddyDetail.headskin = RoleInfo.SkinID
          buddyDetail.HasAvatar = RoleInfo.HasAvatar
        end
        buddyDetail.headframe = friendProfile.head_frame_id or 1
        buddyDetail.model = 1
      end
    end
  end
  if nil ~= buddyDetail then
    local FriendFrame = getglobal("HomeChestFrameFriendRoleInfo")
    local FriendName = getglobal("HomeChestFrameFriendRoleInfo" .. "Name")
    local FriendUin = getglobal("HomeChestFrameFriendRoleInfo" .. "Uin")
    local btnHead = getglobal("HomeChestFrameFriendRoleInfo" .. "HeadBtn" .. "Icon")
    local btnHeadFrame = getglobal("HomeChestFrameFriendRoleInfo" .. "HeadBtn" .. "IconFrame")
    local FriendLevel = getglobal("HomeChestFrameFriendLevel")
    local FriendLevelExp = getglobal("HomeChestFrameFriendLevel" .. "Exp")
    local FriendLevelFont = getglobal("HomeChestFrameFriendLevel" .. "Font")
    local FriendLevelprocess = getglobal("HomeChestFrameFriendLevel" .. "Process")
    local FriendLevelExptex = getglobal("FriendExptex")
    local FriendLevelExpCursorTex = getglobal("FriendExpCursorTex")
    local buddyLevel = HomeChestMgr:getBuddyChestTreeLevel()
    FriendFrame:Show()
    if FriendFrame:IsShown() then
      FriendName:SetText(ReplaceFilterString(buddyDetail.name))
      FriendUin:SetText(GetS(359) .. buddyDetail.uin)
      if not friendservice.enabled then
        local headIndex = buddyDetail.model
        local skinModel = buddyDetail.skinid
        if 0 < skinModel then
          local skinDef = RoleSkinCsv:get(skinModel)
          if skinDef ~= nil then
            headIndex = skinDef.Head
          end
        end
        btnHead:SetTexture("ui/roleicons/" .. headIndex .. ".png")
      else
        if buddyDetail.headurl and buddyDetail.headurl ~= "" then
          HeadCtrl:SetPlayerHead(btnHead:GetName(), 1, buddyDetail.headurl)
        else
          HeadCtrl:SetPlayerHeadByUin(btnHead:GetName(), buddyDetail.uin, buddyDetail.headmodel, buddyDetail.headskin, buddyDetail.HasAvatar)
        end
        HeadFrameCtrl:SetPlayerheadFrameName(btnHeadFrame:GetName(), buddyDetail.headframe)
      end
      FriendLevel:Show()
      setBuddyPlantLevel(buddyLevel)
    end
  end
end

function setBuddyPlantLevel(buddyLevel)
  if buddyLevel + 1 > 25 then
    getglobal("HomeChestFrameFriendLevelProcess"):Hide()
    getglobal("HomeChestFrameFriendLevelFont"):SetText(GetS(934) .. buddyLevel)
    getglobal("HomeChestFrameFriendLevelExp"):SetText("")
  else
    local plantDef = DefMgr:getPlantDef(buddyLevel)
    local plantNextDef = DefMgr:getPlantDef(buddyLevel + 1)
    if plantDef ~= nil and plantNextDef ~= nil then
      local FriendExp = HomeChestMgr:getBuddyChestTreeExp()
      local process = (FriendExp - plantDef.Exp) / (plantNextDef.Exp - plantDef.Exp)
      getglobal("HomeChestFrameFriendLevelProcess"):Show()
      if 1 < process then
        process = 1
      end
      getglobal("HomeChestFrameFriendLevelProcess"):SetValue(process)
      getglobal("HomeChestFrameFriendLevelFont"):SetText(GetS(934) .. buddyLevel)
      getglobal("HomeChestFrameFriendLevel"):SetClientUserData(0, process * 100)
      local text = string.format("%0.2f", process * 100) .. "%"
      if 0 <= process then
        getglobal("HomeChestFrameFriendLevelExp"):SetText(text)
      else
        getglobal("HomeChestFrameFriendLevelExp"):SetText("")
      end
      getglobal("HomeChestFrameFriendLevelExp"):Show()
    end
  end
end

function EnterFriendChestHideRoleInfo()
  local FriendFrame = getglobal("HomeChestFrameFriendRoleInfo")
  local FriendLevel = getglobal("HomeChestFrameFriendLevel")
  FriendFrame:Hide()
  FriendLevel:Hide()
end

function ShowNextFriendChestBtn(bIsShow)
  if bIsShow then
    if IsHaveFriendNeedWater() then
      if not getglobal("HomeChestFrameNextFriendBtn"):IsShown() then
        standReportEvent("605", "MINI_MY_HOMELAND_FRUITINTERFACE", "Fruit_Friends_Watering", "view")
      end
      getglobal("HomeChestFrameNextFriendBtn"):Show()
    else
      getglobal("HomeChestFrameNextFriendBtn"):Hide()
    end
  else
    getglobal("HomeChestFrameNextFriendBtn"):Hide()
  end
end

function IsHaveFriendNeedWater()
  local num = 0
  if friendservice.enabled then
    num = #friendservice.myfriends
  else
    num = BuddyManager:getBuddyNum()
  end
  if num == 1 then
    return false
  end
  local needNum = 0
  for i = 1, num do
    local buddyDetail
    if not friendservice.enabled then
      buddyDetail = BuddyManager:getBuddyDetail(i - 1)
    else
      buddyDetail = friendservice.myfriends[i + 1]
    end
    if buddyDetail and buddyDetail.uin ~= 1000 and buddyDetail.uin ~= ShowChestFriendUin then
      local waterNum = AccountManager:getWater(buddyDetail.uin)
      local wormsNum = AccountManager:getWorms(buddyDetail.uin)
      if (AccountManager:can_water(buddyDetail.uin) or AccountManager:can_bug(buddyDetail.uin)) and (0 < waterNum or 0 < wormsNum) then
        needNum = needNum + 1
      end
    end
  end
  if needNum == 0 then
    return false
  else
    return true
  end
end

function HomeChestFrameNextFriendBtn_OnClick()
  local num = 0
  if friendservice.enabled then
    num = #friendservice.myfriends
  else
    num = BuddyManager:getBuddyNum()
  end
  if num == 1 then
    return
  end
  local nSelf = 1
  for i = 1, num do
    if ShowChestFriendUin == friendservice.myfriends[i].uin then
      nSelf = i
    end
  end
  for i = nSelf, num do
    local buddyDetail
    if not friendservice.enabled then
      buddyDetail = BuddyManager:getBuddyDetail(i - 1)
    else
      buddyDetail = friendservice.myfriends[i + 1]
    end
    if buddyDetail and buddyDetail.uin ~= 1000 and buddyDetail.uin ~= ShowChestFriendUin then
      local waterNum = AccountManager:getWater(buddyDetail.uin)
      local wormsNum = AccountManager:getWorms(buddyDetail.uin)
      if 0 < waterNum or 0 < wormsNum then
        Switch2NextFriendHome(buddyDetail.uin)
        return
      end
    end
  end
  for i = 1, nSelf do
    local buddyDetail
    if not friendservice.enabled then
      buddyDetail = BuddyManager:getBuddyDetail(i - 1)
    else
      buddyDetail = friendservice.myfriends[i + 1]
    end
    if buddyDetail and buddyDetail.uin ~= 1000 and buddyDetail.uin ~= ShowChestFriendUin then
      local waterNum = AccountManager:getWater(buddyDetail.uin)
      local wormsNum = AccountManager:getWorms(buddyDetail.uin)
      if 0 < waterNum or 0 < wormsNum then
        Switch2NextFriendHome(buddyDetail.uin)
        return
      end
    end
  end
end

function Switch2NextFriendHome(uin)
  if ShowChestFriendUin == uin then
    ShowGameTips(GetS(366), 3)
    return
  end
  HideAllChestAttentionCheck()
  HomeChestMgr:requestChestTreeReq(uin)
  ShowChestFriendUin = uin
  ShowLoadLoopFrame(true, "file:homechest -- func:Switch2NextFriendHome")
  standReportEvent("605", "MINI_MY_HOMELAND_FRUITINTERFACE", "Fruit_Friends_Watering", "click", {
    standby1 = tostring(uin)
  })
  ActivityTriggerReportEvent(3014, 1)
end

local FriendsWaterAndWormsInfo_OldAccount = 0
Homechest_WaterCtrl = {}

function Homechest_WaterCtrl:Init()
  if nil == self.inited then
    self.inited = true
    self.filename = "homechest_water"
    self.key = "water_warms"
    self.define = {}
    self.define.nWaterTime = 8640
    self.define.nWormsTime = 43200
    self.define.maxWaterNum = 10
    self.define.maxWormsNum = 2
    self:CreateWater()
    self:CreateWorms()
    self:AllocWaterAndWorms()
  end
end

function Homechest_WaterCtrl:getcache()
  local cache = getkv(self.key, self.filename)
  return cache
end

function Homechest_WaterCtrl:setcache(cache)
  setkv(self.key, cache, self.filename)
end

function Homechest_WaterCtrl:GetWaterOrWarmsNum(strType)
  if nil == strType then
    return 0
  end
  local key = strType .. "Num"
  local num = 0
  if key == "waterNum" or key == "wormsNum" then
    local cache = self:getcache() or {}
    if cache[key] then
      num = cache[key]
      num = math.ceil(num)
    else
      cache[key] = 0
      self:setcache(cache)
    end
  end
  return num
end

function Homechest_WaterCtrl:HandleWaterOrWorms(strType)
  local key = strType .. "Num"
  if key == "waterNum" or key == "wormsNum" then
    local num = 0
    local cache = self:getcache() or {}
    num = cache[key] or 0
    num = num - 1
    if num < 0 then
      num = 0
    end
    cache[key] = num
    self:setcache(cache)
  end
end

function Homechest_WaterCtrl:CreateWater()
  local addedNum = 0
  local cache = self:getcache() or {}
  local curtime = os.time()
  local lasttime_water = cache and cache.lasttime_water or 0
  local waterNum = cache and cache.waterNum or 0
  if lasttime_water == 0 then
    addedNum = 2
  else
    addedNum = (curtime - lasttime_water) / self.define.nWaterTime
  end
  local curNum = waterNum + addedNum
  if curNum > self.define.maxWaterNum then
    curNum = self.define.maxWaterNum
  end
  cache.lasttime_water = curtime
  cache.waterNum = curNum
  self:setcache(cache)
end

function Homechest_WaterCtrl:CreateWorms()
  local addedNum = 0
  local cache = self:getcache() or {}
  local curtime = os.time()
  local lasttime_worms = cache and cache.lasttime_worms or 0
  local wormsNum = cache and cache.wormsNum or 0
  if lasttime_worms == 0 then
    addedNum = 1
  else
    addedNum = (curtime - lasttime_worms) / self.define.nWormsTime
  end
  local curNum = wormsNum + addedNum
  if curNum > self.define.maxWormsNum then
    curNum = self.define.maxWormsNum
  end
  cache.lasttime_worms = curtime
  cache.wormsNum = curNum
  self:setcache(cache)
end

function Homechest_WaterCtrl:AllocWaterAndWorms()
  local waterNum = self:GetWaterOrWarmsNum("water")
  local wormsNum = self:GetWaterOrWarmsNum("worms")
  local num = 0
  if friendservice.enabled then
    num = #friendservice.myfriends - 1
  else
    num = BuddyManager:getBuddyNum()
  end
  if num <= 0 then
    return
  end
  if waterNum > num * 3 then
    waterNum = num * 3
  end
  if wormsNum > num * 1 then
    wormsNum = num * 1
  end
  math.randomseed(os.time())
  for i = 1, num do
    local buddyDetail
    if not friendservice.enabled then
      buddyDetail = BuddyManager:getBuddyDetail(i - 1)
    else
      buddyDetail = friendservice.myfriends[i + 1]
    end
    friendservice.myfriendHomes[buddyDetail.uin] = {water = 0, worms = 0}
  end
  local allocedNum = 0
  while waterNum > allocedNum do
    local nWitch = math.random(1, num)
    local buddyDetail
    if not friendservice.enabled then
      buddyDetail = BuddyManager:getBuddyDetail(nWitch - 1)
    else
      buddyDetail = friendservice.myfriends[nWitch + 1]
    end
    if buddyDetail and 3 > friendservice.myfriendHomes[buddyDetail.uin].water then
      friendservice.myfriendHomes[buddyDetail.uin].water = friendservice.myfriendHomes[buddyDetail.uin].water + 1
      allocedNum = allocedNum + 1
    end
  end
  allocedNum = 0
  while wormsNum > allocedNum do
    local nWitch = math.random(1, num)
    local buddyDetail
    if not friendservice.enabled then
      buddyDetail = BuddyManager:getBuddyDetail(nWitch - 1)
    else
      buddyDetail = friendservice.myfriends[nWitch + 1]
    end
    if buddyDetail and 1 > friendservice.myfriendHomes[buddyDetail.uin].worms then
      friendservice.myfriendHomes[buddyDetail.uin].worms = friendservice.myfriendHomes[buddyDetail.uin].worms + 1
      allocedNum = allocedNum + 1
    end
  end
end

function HomeChestFrameFriendListCloseBtn_OnClick()
  HideAllChestAttentionCheck()
  getglobal("HomeChestFrameFriend"):Hide()
end

function HomeChestFrameFriendListMiniBtn_OnClick()
  local qqBtnChecked = getglobal("HomeChestFrameFriendListQqBtnChecked")
  local miniBtnChecked = getglobal("HomeChestFrameFriendListMiniBtnChecked")
  if qqBtnChecked:IsShown() then
    qqBtnChecked:Hide()
  end
  miniBtnChecked:Show()
  local qqBtnName = getglobal("HomeChestFrameFriendListQqBtnName")
  local miniBtnName = getglobal("HomeChestFrameFriendListMiniBtnName")
  qqBtnName:SetTextColor(142, 135, 120)
  miniBtnName:SetTextColor(255, 135, 26)
  local miniFriendsChestBox = getglobal("FriendChestBox")
  local qqFriendsChestBox = getglobal("FriendChestBoxQQ")
  if qqFriendsChestBox:IsShown() then
    qqFriendsChestBox:Hide()
  end
  miniFriendsChestBox:Show()
  UpdateFriendChest()
  HomeChestFriendsRefreshUpdate()
end

function HomeChestFrameFriendListQqBtn_OnClick()
  local qqBtnChecked = getglobal("HomeChestFrameFriendListQqBtnChecked")
  local miniBtnChecked = getglobal("HomeChestFrameFriendListMiniBtnChecked")
  if miniBtnChecked:IsShown() then
    miniBtnChecked:Hide()
  end
  qqBtnChecked:Show()
  local qqBtnName = getglobal("HomeChestFrameFriendListQqBtnName")
  local miniBtnName = getglobal("HomeChestFrameFriendListMiniBtnName")
  qqBtnName:SetTextColor(255, 135, 26)
  miniBtnName:SetTextColor(142, 135, 120)
  local miniFriendsChestBox = getglobal("FriendChestBox")
  local qqFriendsChestBox = getglobal("FriendChestBoxQQ")
  if miniFriendsChestBox:IsShown() then
    miniFriendsChestBox:Hide()
  end
  qqFriendsChestBox:Show()
  UpdateQQFriendChest()
  HomeChestQQFriendsRefreshUpdate()
end

function UpdateQQFriendChest()
  local qqFriendsList = GetQQFriendList()
  if qqFriendsList then
    local num = #qqFriendsList
    local plane = getglobal("FriendChestBoxQQPlane")
    if num <= 7 then
      plane:SetHeight(795)
    else
      plane:SetHeight(89 * num)
    end
    if 0 < num then
      getglobal("HomeChestFrameFriendListTips"):Hide()
    else
      getglobal("HomeChestFrameFriendListTips"):Show()
    end
    for i = 1, ChestAttentionMax do
      local friendChest = getglobal("FriendChestBoxQQ" .. i)
      if i <= num then
        local uin = qqFriendsList[i]
        local buddyDetail = GetQQFriendDataByUin(uin)
        if buddyDetail and buddyDetail.uin ~= 1000 then
          friendChest:Show()
          local waterIcon = getglobal("FriendChestBoxQQ" .. i .. "WaterIcon")
          local head = getglobal("FriendChestBoxQQ" .. i .. "Head")
          local name = getglobal("FriendChestBoxQQ" .. i .. "Name")
          local uin = getglobal("FriendChestBoxQQ" .. i .. "Uin")
          local headFrame = getglobal("FriendChestBoxQQ" .. i .. "HeadFrame")
          local waterNum = AccountManager:getWater(buddyDetail.uin)
          local wormsNum = AccountManager:getWorms(buddyDetail.uin)
          waterIcon:Hide()
          if (AccountManager:can_water(buddyDetail.uin) or AccountManager:can_bug(buddyDetail.uin)) and (0 < waterNum or 0 < wormsNum) then
            waterIcon:Show()
          end
          uin:SetText(getShortUin(buddyDetail.uin))
          friendChest:SetClientID(buddyDetail.uin)
          if not friendservice.enabled then
            headFrame:Hide()
            local MiniNickname = ReplaceFilterString(buddyDetail.name) or ""
            local QQNickName = ReplaceFilterString(buddyDetail.QQNickName) or ""
            local MiniNicknameWidth = name:GetTextExtentWidth(MiniNickname)
            local QQNickNameWidth = name:GetTextExtentWidth(QQNickName)
            local BasicInfoNameWidth = name:GetWidth()
            if BasicInfoNameWidth < MiniNicknameWidth + QQNickNameWidth then
              local sublen = 15
              if QQNickNameWidth > BasicInfoNameWidth / 2 then
                QQNickName = string.sub(QQNickName, 1, sublen) .. "..."
              end
            end
            name:SetText(MiniNickname .. "(" .. QQNickName .. ")")
            local headIndex = buddyDetail.model
            local skinModel = buddyDetail.skinid
            if 0 < skinModel then
              local skinDef = RoleSkinCsv:get(skinModel)
              if skinDef ~= nil then
                headIndex = skinDef.Head
              end
            end
            if t_exhibition:CheckProfileBlackStat(buddyDetail.uin) then
              head:SetTextureCentrally("ui/snap_jubao.png")
            else
              head:SetTextureOriginally("ui/roleicons/" .. headIndex .. ".png")
            end
            local vipinfo = buddyDetail.vipinfo
            local uiVipIcon1 = getglobal("FriendChestBoxQQ" .. i .. "VipIcon1")
            local uiVipIcon2 = getglobal("FriendChestBoxQQ" .. i .. "VipIcon2")
            local vipDisp = UpdateVipIcons(vipinfo, uiVipIcon1, uiVipIcon2)
            name:SetPoint("topleft", "FriendChestBoxQQ" .. i, "topleft", 73 + vipDisp.nextUiOffsetX, 20)
          else
            headFrame:Show()
            local MiniNickname = ReplaceFilterString(buddyDetail.name) or ""
            local QQNickName = ReplaceFilterString(buddyDetail.QQNickName) or ""
            local MiniNicknameWidth = name:GetTextExtentWidth(MiniNickname)
            local QQNickNameWidth = name:GetTextExtentWidth(QQNickName)
            local BasicInfoNameWidth = name:GetWidth()
            if BasicInfoNameWidth < MiniNicknameWidth + QQNickNameWidth then
              local sublen = 15
              if QQNickNameWidth > BasicInfoNameWidth / 2 then
                QQNickName = string.sub(QQNickName, 1, sublen) .. "..."
              end
            end
            name:SetText(MiniNickname .. "(" .. QQNickName .. ")")
            if buddyDetail.headurl and buddyDetail.headurl ~= "" then
              HeadCtrl:SetPlayerHead(head:GetName(), 1, buddyDetail.headurl)
            else
              HeadCtrl:SetPlayerHeadByUin(head:GetName(), buddyDetail.uin, buddyDetail.headmodel, buddyDetail.headskin, buddyDetail.HasAvatar)
            end
            HeadFrameCtrl:SetPlayerheadFrameName(headFrame:GetName(), buddyDetail.headframe)
          end
        end
      else
        friendChest:Hide()
      end
    end
  end
end

function HomeChestQQFriendsRefreshUpdate()
  threadpool:work(function()
    local box = getglobal("FriendChestBoxQQ")
    while box:IsShown() do
      for i = 1, MaxFriends do
        local fridUi = getglobal("FriendChestBoxQQ" .. i)
        local top = fridUi:GetRealTop()
        local boxtop = box:GetRealTop()
        if fridUi:IsShown() and top - boxtop <= 430 then
          local uin = fridUi:GetClientID()
          local fridData = GetFriendDataByUin(uin)
          if fridData and fridData.needpull and fridData.needpull < 3 then
            fridData.needpull = fridData.needpull + 1
            local code, ret = BuddyManager:query_friend_info(fridData.uin)
            if not getglobal("FriendChestBox"):IsShown() then
              return
            end
            if code == ErrorCode.OK then
              OnFriendInfo(ret)
            else
              ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
            end
          end
        end
      end
      threadpool:wait(2)
    end
  end)
end

function HomeChestFrameFriend_OnLoad()
  for i = 1, ChestAttentionMax do
    local friendChest = getglobal("FriendChestBox" .. i)
    friendChest:SetPoint("top", "FriendChestBoxPlane", "top", 0, 7 + (i - 1) * 89)
  end
  if isShouQPlatform() then
    for i = 1, ChestAttentionMax do
      local friendChest = getglobal("FriendChestBoxQQ" .. i)
      friendChest:SetPoint("top", "FriendChestBoxQQPlane", "top", 0, 7 + (i - 1) * 89)
    end
  end
end

function FruitGiftBtnTemplate_OnItemClick()
  print("FruitGiftBtnTemplate_OnItemClick")
  local MItemTipsFrame = getglobal("MItemTipsFrame")
  if MItemTipsFrame:IsShown() then
    MItemTipsFrame:Hide()
  else
    local itemId = this:GetClientUserData(0)
    if 0 < itemId then
      SetMTipsInfo(-1, this:GetName(), false, itemId)
    end
  end
end

function HomeChestFrameFriend_OnShow()
  local guideArea = getglobal("HomeLandGuideTaskMouseArea")
  if guideArea then
    guideArea:Hide()
  end
  if IsInHomeLandMap and IsInHomeLandMap() and not getglobal("HomeChestFrame"):IsShown() then
    getglobal("FriendChestBoxQQ"):SetHeight(539)
    getglobal("HomeChestFrameFriendListGotoFriendHomeMap"):Show()
    local reportEvent = {
      "-",
      "FriendsList",
      "LookAround",
      "Close"
    }
    for i = 1, #reportEvent do
      standReportEvent(6, "MINI_MY_HOMELAND_FRIENDS_LIST", reportEvent[i], "view")
    end
    standReportEvent("620", "MINI_MY_HOMELAND_FRIENDS_CONTAINER", "LookAround", "view")
  else
    getglobal("FriendChestBoxQQ"):SetHeight(619)
    getglobal("HomeChestFrameFriendListGotoFriendHomeMap"):Hide()
  end
  if isShouQPlatform() and iOSShouQConfig(5, true) then
    getglobal("HomeChestFrameFriendListTitle"):Hide()
    getglobal("HomeChestFrameFriendListQqBtn"):Show()
    getglobal("HomeChestFrameFriendListMiniBtn"):Show()
    HomeChestFrameFriendListQqBtn_OnClick()
    return
  else
    getglobal("HomeChestFrameFriendListTitle"):Show()
    getglobal("HomeChestFrameFriendListQqBtn"):Hide()
    getglobal("HomeChestFrameFriendListMiniBtn"):Hide()
  end
  UpdateFriendChest()
  HomeChestFriendsRefreshUpdate()
  if getglobal("HomeChestFrame"):IsShown() then
    standReportEvent("605", "MINI_MY_HOMELAND_FRIENDS_LIST_CARD", "Fruit_Friends_Card", "view")
  else
    standReportEvent("620", "MINI_MY_HOMELAND_FRIENDS_CONTAINER", "-", "view")
  end
end

function HomeChestFrameFriend_OnHide()
  local guideArea = getglobal("HomeLandGuideTaskMouseArea")
  if guideArea then
    guideArea:Show()
  end
  getglobal("HomeChestFrameFriendBtn"):Show()
  if getglobal("LoadLoopFrame"):IsShown() then
    ShowLoadLoopFrame(false)
  end
end

function HomeChestFrameFriend_OnClick()
  standReportEvent(6, "MINI_MY_HOMELAND_FRIENDS_LIST", "Close", "click")
  HomeChestFrameFriendListCloseBtn_OnClick()
end

function HomeChestFriendsRefreshUpdate()
  threadpool:work(function()
    local box = getglobal("FriendChestBox")
    while box:IsShown() do
      for i = 1, MaxFriends do
        local fridUi = getglobal("FriendChestBox" .. i)
        local top = fridUi:GetRealTop()
        local boxtop = box:GetRealTop()
        if fridUi:IsShown() and top - boxtop <= 430 then
          local uin = fridUi:GetClientID()
          local fridData = GetFriendDataByUin(uin)
          if fridData and fridData.needpull and fridData.needpull < 3 then
            print("kekeke HomeChestFriendsRefreshUpdate", fridData.uin)
            fridData.needpull = fridData.needpull + 1
            local code, ret = BuddyManager:query_friend_info(fridData.uin)
            if not box:IsShown() then
              return
            end
            if code == ErrorCode.OK then
              OnFriendInfo(ret)
            else
              ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
            end
          end
        end
      end
      threadpool:wait(2)
    end
  end)
end

function UpdateFriendChest()
  local getglobal = getglobal
  local num = 0
  local t_ShowFriendList = friendservice.myfriends
  if friendservice.enabled then
    table.sort(friendservice.myfriends, MyFriendListSorter)
    EnsureHasMiniCaption()
    if isShouQPlatform() then
      t_ShowFriendList = GetFriendList()
    end
    num = #t_ShowFriendList - 1
  else
    num = BuddyManager:getBuddyNum()
  end
  local plane = getglobal("FriendChestBoxPlane")
  if num <= 7 then
    plane:SetHeight(795)
  else
    plane:SetHeight(89 * num)
  end
  if 0 < num then
    getglobal("HomeChestFrameFriendListTips"):Hide()
  else
    getglobal("HomeChestFrameFriendListTips"):Show()
  end
  local index = 0
  for i = 1, ChestAttentionMax do
    local friendChest = getglobal("FriendChestBox" .. i)
    if i <= num then
      local buddyDetail
      if not friendservice.enabled then
        buddyDetail = BuddyManager:getBuddyDetail(i - 1)
      else
        buddyDetail = t_ShowFriendList[i + 1]
      end
      if buddyDetail and buddyDetail.uin ~= 1000 then
        index = index + 1
        friendChest:Show()
        local waterIcon = getglobal("FriendChestBox" .. i .. "WaterIcon")
        local head = getglobal("FriendChestBox" .. i .. "Head")
        local name = getglobal("FriendChestBox" .. i .. "Name")
        local uin = getglobal("FriendChestBox" .. i .. "Uin")
        local headFrame = getglobal("FriendChestBox" .. i .. "HeadFrame")
        local waterNum = AccountManager:getWater(buddyDetail.uin)
        local wormsNum = AccountManager:getWorms(buddyDetail.uin)
        waterIcon:Hide()
        if (AccountManager:can_water(buddyDetail.uin) or AccountManager:can_bug(buddyDetail.uin)) and (0 < waterNum or 0 < wormsNum) then
          waterIcon:Show()
        end
        uin:SetText(getShortUin(buddyDetail.uin))
        friendChest:SetClientID(buddyDetail.uin)
        if not friendservice.enabled then
          headFrame:Hide()
          name:SetText(ReplaceFilterString(buddyDetail.nickname))
          local headIndex = buddyDetail.model
          local skinModel = buddyDetail.skinid
          if 0 < skinModel then
            local skinDef = RoleSkinCsv:get(skinModel)
            if skinDef ~= nil then
              headIndex = skinDef.Head
            end
          end
          if t_exhibition:CheckProfileBlackStat(buddyDetail.uin) then
            head:SetTextureCentrally("ui/snap_jubao.png")
          else
            head:SetTextureOriginally("ui/roleicons/" .. headIndex .. ".png")
          end
          local vipinfo = buddyDetail.vipinfo
          local uiVipIcon1 = getglobal("FriendChestBox" .. i .. "VipIcon1")
          local uiVipIcon2 = getglobal("FriendChestBox" .. i .. "VipIcon2")
          local vipDisp = UpdateVipIcons(vipinfo, uiVipIcon1, uiVipIcon2)
          name:SetPoint("topleft", "FriendChestBox" .. i, "topleft", 73 + vipDisp.nextUiOffsetX, 20)
        else
          headFrame:Show()
          name:SetText(ReplaceFilterString(buddyDetail.name))
          if buddyDetail.headurl and buddyDetail.headurl ~= "" then
            HeadCtrl:SetPlayerHead(head:GetName(), 1, buddyDetail.headurl)
          else
            HeadCtrl:SetPlayerHeadByUin(head:GetName(), buddyDetail.uin, buddyDetail.headmodel, buddyDetail.headskin, buddyDetail.HasAvatar)
          end
          HeadFrameCtrl:SetPlayerheadFrameName(headFrame:GetName(), buddyDetail.headframe)
        end
      end
    else
      friendChest:Hide()
    end
  end
end

local t_FruitGift = {}
local OpType = 3

function OpenFruitFrame_OnLoad()
  this:setUpdateTime(0.05)
  OpenFruitFrame_AddGameEvent()
  local tick = getglobal("ConfirmAgainOpenFruitFrameSwitchTick")
  if GetIWorldConfig():getGameData("againnottips") == 1 then
    tick:Show()
  else
    tick:Hide()
  end
end

function OpenFruitFrame_AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.OpenChest, function(context)
    NewEventBridgeOldEvent(GameEventType.OpenChest, context)
    arg1 = GameEventType.OpenChest
    OpenFruitFrame_OnEvent()
  end)
end

function OpenFruitFrame_OnEvent()
  if arg1 == "GE_OPEN_CHEST" then
    local ge = GameEventQue:getCurEvent()
    if not getglobal("OpenFruitFrame"):IsShown() then
      getglobal("OpenFruitFrame"):Show()
      IsLoveLevelProgressChange = true
      LevelLoveTime = 2
    end
    UpdateOpenFruitFrame()
    OpType = ge.body.openchest.optype
    if getglobal("HomeChestFrameHolidayAwards"):IsShown() then
      getglobal("OpenFruitFrameBkgTips"):SetText(GetS(6010))
    end
  end
end

local FruitGiftScale = 0.2
local IsStartScale = false
local FruitOutTime = 0.5

function OpenFruitFrame_OnUpdate()
  if IsStartScale then
    for i = 1, 4 do
      if i <= #t_FruitGift then
        local gift = getglobal("OpenFruitFrameGift" .. i)
        local bkg = getglobal(gift:GetName() .. "Bkg")
        local icon = getglobal(gift:GetName() .. "Icon")
        local icon1 = getglobal(gift:GetName() .. "Icon1")
        local chip = getglobal(gift:GetName() .. "Chip")
        bkg:SetSize(148 * FruitGiftScale, 62 * FruitGiftScale)
        icon:SetSize(85 * FruitGiftScale, 85 * FruitGiftScale)
        icon1:SetSize(85 * FruitGiftScale, 85 * FruitGiftScale)
        if chip:IsShown() then
          chip:SetSize(50 * FruitGiftScale, 50 * FruitGiftScale)
        end
        if FruitGiftScale == 1 then
          local qualityLv = 0
          if t_FruitGift[i].ItemId == -1 then
            if t_FruitGift[i].Num > 500 then
              qualityLv = 3
            elseif t_FruitGift[i].Num > 200 then
              qualityLv = 2
            elseif 50 < t_FruitGift[i].Num then
              qualityLv = 1
            end
          elseif t_FruitGift[i].ItemId == -2 then
            if t_FruitGift[i].Num > 1000 then
              qualityLv = 3
            elseif t_FruitGift[i].Num > 500 then
              qualityLv = 2
            elseif t_FruitGift[i].Num > 200 then
              qualityLv = 1
            end
          else
            local itemDef = ItemDefCsv:get(t_FruitGift[i].ItemId)
            if itemDef ~= nil then
              qualityLv = itemDef.Quality
            end
          end
          if qualityLv == 1 then
            getglobal(gift:GetName() .. "UvA1"):Show()
            getglobal(gift:GetName() .. "UvA1"):SetUVAnimation(50, true)
          elseif qualityLv == 2 then
            getglobal(gift:GetName() .. "UvA2"):Show()
            getglobal(gift:GetName() .. "UvA2"):SetUVAnimation(50, true)
          elseif qualityLv == 3 then
            getglobal(gift:GetName() .. "UvA3"):Show()
            getglobal(gift:GetName() .. "UvA3"):SetUVAnimation(50, true)
          end
          local chestGiftInfo = HomeChestMgr:getChestGiftInfo()
          if #t_FruitGift <= 4 and chestGiftInfo ~= nil and (chestGiftInfo.type == 1 or chestGiftInfo.type == 5) then
            getglobal("OpenFruitFrameConfirmBtnName"):SetText(GetS(3010))
            getglobal("OpenFruitFrameConfirmBtn"):SetPoint("bottom", "OpenFruitFrame", "bottom", -280, -160)
            local fruitDef
            if OpType == 3 then
              fruitDef = DefMgr:getFruitDef(1)
              getglobal("OpenFruitFrameAgainBtnName"):SetText(GetS(370))
            elseif OpType == 4 then
              fruitDef = DefMgr:getFruitDef(5)
              getglobal("OpenFruitFrameAgainBtnName"):SetText(GetS(371))
            end
            if fruitDef ~= nil then
              if OpType == 3 and 0 < lotteryGoldenFruitNum then
                getglobal("OpenFruitFrameAgainBtnBeanIcon"):SetTexture("items/icon10011.png", true)
                getglobal("OpenFruitFrameAgainBtnPrice"):SetText(GetS(30218))
              else
                getglobal("OpenFruitFrameAgainBtnBeanIcon"):SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
                getglobal("OpenFruitFrameAgainBtnBeanIcon"):SetTexUV("icon_bean")
                getglobal("OpenFruitFrameAgainBtnPrice"):SetText(fruitDef.OpCost)
              end
            end
            getglobal("OpenFruitFrameAgainBtn"):Show()
          elseif #t_FruitGift <= 4 then
            getglobal("OpenFruitFrameConfirmBtnName"):SetText(GetS(3010))
          else
            getglobal("OpenFruitFrameConfirmBtnName"):SetText(GetS(883))
          end
          getglobal("OpenFruitFrameConfirmBtn"):Show()
        end
      end
    end
    if FruitGiftScale == 1 then
      IsStartScale = false
      FruitGiftScale = 0.1
    else
      FruitGiftScale = FruitGiftScale + 0.2
      if 1 < FruitGiftScale then
        FruitGiftScale = 1
      end
    end
  end
end

function LoadFruitGridTable()
  t_FruitGift = {}
  local chestGiftInfo = HomeChestMgr:getChestGiftInfo()
  if chestGiftInfo == nil then
    return
  end
  if chestGiftInfo.minibean > 0 then
    table.insert(t_FruitGift, {
      ItemId = 10000,
      Num = chestGiftInfo.minibean
    })
  end
  if 0 < chestGiftInfo.exp then
    table.insert(t_FruitGift, {
      ItemId = -2,
      Num = chestGiftInfo.exp
    })
  end
  local num = HomeChestMgr:getChestGiftItemsNum()
  for i = 1, num do
    local chestGiftItem = HomeChestMgr:getChestGiftItem(i - 1)
    local itemDef = ItemDefCsv:get(chestGiftItem.itemID)
    if itemDef ~= nil then
      table.insert(t_FruitGift, {
        ItemId = chestGiftItem.itemID,
        Num = chestGiftItem.num
      })
    end
  end
end

function OpenFruitFrame_OnShow()
  HomeChestFrame_RemoveNativeAd()
end

function OpenFruitFrame_OnHide()
  local plantView = getglobal("HomeChestFramePlantView")
  plantView:playActorAnim(100201, 1)
  local chestInfo = AccountManager:get_chest_baoxianginfo()
  if chestInfo then
    local chestInfoDef = chestInfo.def
    if chestInfo.tick == chestInfoDef.Time or chestInfo.tick > chestInfoDef.Time then
      GetMusicManager():PlaySound2D("sounds/ui/plant/plant_love_full.ogg", 1)
    else
      GetMusicManager():PlaySound2D("sounds/ui/plant/plant_fruit_produce.ogg", 1)
    end
  else
    GetMusicManager():PlaySound2D("sounds/ui/plant/plant_fruit_produce.ogg", 1)
  end
  HomeChestFrame_ShowNativeAd()
end

function UpdateOpenFruitFrame()
  InitOpenFruitFrame()
  LoadFruitGridTable()
  UpdateFruitGiftFrame()
end

function InitOpenFruitFrame()
  IsStartScale = false
  FruitGiftScale = 0.2
  OpType = 3
  getglobal("OpenFruitFrameAgainBtn"):Hide()
  local chestGiftInfo = HomeChestMgr:getChestGiftInfo()
  if chestGiftInfo == nil then
    return
  end
  getglobal("OpenFruitFrameConfirmBtn"):Hide()
  getglobal("OpenFruitFrameConfirmBtn"):SetPoint("bottom", "OpenFruitFrame", "bottom", 280, -160)
  if not getglobal("OpenFruitFrameAgainBtn"):IsShown() then
    getglobal("OpenFruitFrameConfirmBtn"):SetPoint("bottom", "OpenFruitFrame", "bottom", 0, -160)
  end
end

function FruitGiftBtnTemplate_OnMouseEnter_PCShow()
  local itemId = this:GetClientUserData(0)
  if 0 < itemId then
    SetMTipsInfo(-1, this:GetName(), true, itemId)
  end
end

function FruitGiftBtnTemplate_OnMouseLeave_PCShow()
  local MItemTipsFrame = getglobal("MItemTipsFrame")
  if MItemTipsFrame:IsShown() then
    MItemTipsFrame:Hide()
  end
end

local t_FruitGiftPoint = {
  0,
  -115,
  -230,
  -345
}

function UpdateFruitGiftFrame()
  local t_FruitGiftPoint, t_FruitGift, FruitGiftScale = GetHomeChestParam()
  local gridNum = #t_FruitGift
  if 4 < gridNum then
    gridNum = 4
  end
  for i = 1, 4 do
    local gift = getglobal("OpenFruitFrameGift" .. i)
    if i <= gridNum then
      gift:Show()
      if i == 1 then
        gift:SetPoint("top", "OpenFruitFrame", "top", t_FruitGiftPoint[gridNum], 239)
      end
      local bkg = getglobal(gift:GetName() .. "Bkg")
      local icon = getglobal(gift:GetName() .. "Icon")
      local icon1 = getglobal(gift:GetName() .. "Icon1")
      local chip = getglobal(gift:GetName() .. "Chip")
      local name = getglobal(gift:GetName() .. "Name")
      local unlock = getglobal(gift:GetName() .. "Unlock")
      bkg:SetSize(150 * FruitGiftScale, 150 * FruitGiftScale)
      icon:SetSize(85 * FruitGiftScale, 85 * FruitGiftScale)
      chip:Hide()
      unlock:Hide()
      if t_FruitGift[i].ItemId == -2 then
        name:SetText("\195\151" .. t_FruitGift[i].Num)
        icon1:Hide()
        icon:Show()
        icon:SetTexture("items/plant_experience.png")
      else
        local itemDef = ItemDefCsv:get(t_FruitGift[i].ItemId)
        if itemDef ~= nil then
          if itemDef.Chip == 1 then
            chip:Show()
            chip:SetSize(25 * FruitGiftScale, 25 * FruitGiftScale)
          end
          icon:Hide()
          icon1:Show()
          name:SetText("\195\151" .. t_FruitGift[i].Num)
          SetItemIcon(icon1, t_FruitGift[i].ItemId)
          CheckItemUnlockState(unlock, t_FruitGift[i].ItemId, t_FruitGift[i].Num)
        end
      end
      getglobal(gift:GetName() .. "UvA1"):Hide()
      getglobal(gift:GetName() .. "UvA3"):Hide()
      getglobal(gift:GetName() .. "UvA2"):Hide()
      getglobal(gift:GetName() .. "OutUvA"):SetUVAnimation(40, false)
      gift:SetClientUserData(0, t_FruitGift[i].ItemId)
    else
      gift:Hide()
    end
  end
  GetMusicManager():PlaySound2D("sounds/ui/plant/plant_item_open.ogg", 1)
  SetIsStartScale(true)
end

function CheckItemUnlockState(unlock, itemId, itemNum)
  local hasNum = AccountManager:getAccountData():getAccountItemNum(itemId)
  local needNum = 0
  local recycleDef = DefMgr:getRecycleDef(itemId)
  if recycleDef == nil then
    return
  end
  if recycleDef.Type == 1 then
    local involvedDef = ItemDefCsv:get(recycleDef.InvolvedID)
    if involvedDef ~= nil and 0 < involvedDef.UnlockFlag and not isItemUnlockByItemId(involvedDef.ID) then
      unlock:Show()
      needNum = involvedDef.ChipNum
    end
  elseif recycleDef.Type == 2 then
    if 2 > AccountManager:getAccountData():getGenuisLv(recycleDef.InvolvedID) then
      local lv = AccountManager:getAccountData():getGenuisLv(recycleDef.InvolvedID)
      if lv ~= -1 then
        local nextDef = DefMgr:getRoleDef(recycleDef.InvolvedID, lv + 1)
        if nextDef ~= nil then
          needNum = nextDef.ULConsumeValue
        end
      end
    end
  elseif recycleDef.Type == 3 then
    if AccountManager:getAccountData():getSkinTime(recycleDef.InvolvedID) == 0 then
      unlock:Show()
      local skinDef = RoleSkinCsv:get(recycleDef.InvolvedID)
      if skinDef ~= nil then
        needNum = skinDef.Price[2]
      end
    end
  elseif recycleDef.Type == 4 then
    hasNum = GetInst("ShopMountsManager"):GetMountsFragmentNum(itemId)
    local level = AccountManager:getAccountData():getHorseLevel(recycleDef.InvolvedID)
    if level == -1 then
      level = 0
    end
    local nextDef = DefMgr:getStoreHorseByID(recycleDef.InvolvedID + level + 1)
    if nextDef ~= nil then
      unlock:Show()
      needNum = nextDef.UnlockNum
    end
  end
  if unlock:IsShown() then
    local pro = getglobal(unlock:GetName() .. "Pro")
    local count = getglobal(unlock:GetName() .. "Count")
    local uva = getglobal(unlock:GetName() .. "UvA")
    local radio = 1 * hasNum / needNum
    if hasNum >= needNum then
      radio = 1
      uva:SetUVAnimation(100, true)
      uva:Show()
    else
      uva:Hide()
    end
    pro:ChangeTexUVWidth(78 * radio)
    pro:SetSize(78 * radio, 13)
    count:SetText(hasNum .. "/" .. needNum)
  end
end

function OpenFruitFrameAgainBtn_OnClick()
  local apiId = GetClientInfo():getApiId()
  if OpType == 4 and GetIWorldConfig():getGameData("againnottips") == 0 or OpType == 3 and GetIWorldConfig():getGameData("againnottips2") == 0 then
    SetConfirmAgainOpenFruitInfo(OpType, true)
  else
    AgainOpenFruit()
  end
end

function AgainOpenFruit()
  local costType, cost = 1, 0
  local oID = OpType == 4 and "Buy_10" or "Buy_1"
  if lotteryGoldenFruitNum == 0 then
    costType = 0
  end
  if OpType == 4 then
    local fruitDef = DefMgr:getFruitDef(5)
    cost = fruitDef.OpCost
  elseif costType == 0 then
    local fruitDef = DefMgr:getFruitDef(1)
    cost = fruitDef.OpCost
  else
    cost = 1
  end
  standReportEvent(608, "MINI_MY_HOMELAND_GOLDFRUIT_CHOICE", oID, "click", {standby1 = costType, standby2 = cost})
  if lotteryGoldenFruitNum == 0 or OpType == 4 then
    local needBean = tonumber(getglobal("OpenFruitFrameAgainBtnPrice"):GetText())
    local state = CheckMiniBean(needBean)
    if state == 0 then
      getglobal("BeanConvertFrame"):Show()
      return
    elseif 1 < state then
      return
    end
  end
  if AccountManager.is_iteminfo_full and AccountManager:is_iteminfo_full() then
    StashIsFullTips_Homechest()
    return
  end
  local result = HomeChestMgr:requestChestReq(OpType, 0)
  local event = result and "purchase_succeed" or "purchase_failed"
  standReportEvent(608, "MINI_MY_HOMELAND_GOLDFRUIT_CHOICE", oID, event, {standby1 = costType, standby2 = cost})
  if result then
    local num = 1
    local name1 = "\230\158\156\229\174\1581\232\191\158\230\138\189"
    if OpType == 4 then
      name1 = "\233\135\145\230\158\156\229\174\15810\232\191\158\230\138\189"
      num = 10
    end
    StatisticsTools:gameEvent("ChestFruitEvent", name1, "\233\135\145\230\158\156\229\174\158")
    NewBattlePassEventOnTrigger("opengoldfruit", num)
    NewBattlePassEventOnTrigger("openfruit", num)
    FruitInfoRequestChestReqResult(OpType)
    GetInst("UserTaskInterface"):UserTaskEventReport("HarvestGoldenFruit", num)
  end
end

function OpenFruitFrameConfirmBtn_OnClick()
  if 4 < #t_FruitGift then
    for i = 1, 4 do
      table.remove(t_FruitGift, 1)
    end
    IsStartScale = false
    FruitGiftScale = 0.2
    UpdateFruitGiftFrame()
  else
    getglobal("OpenFruitFrame"):Hide()
  end
  this:Hide()
end

function FruitGiftBtnTemplate_MouseDownUpdate()
  if arg1 < 0.6 then
    return
  end
  local itemId = this:GetClientUserData(0)
  SetMTipsInfo(-1, this:GetName(), true, itemId)
end

function FruitGiftBtnTemplate_OnMouseUp()
  local MItemTipsFrame = getglobal("MItemTipsFrame")
  if MItemTipsFrame:IsShown() and IsLongPressTips then
    MItemTipsFrame:Hide()
  end
end

local ConfirmOpenFruitType, IsAgainConfirmOpen

function SetConfirmAgainOpenFruitInfo(type, isAgain)
  ConfirmOpenFruitType = type
  IsAgainConfirmOpen = isAgain
  if ConfirmOpenFruitType == 3 then
    getglobal("ConfirmAgainOpenFruitFrameDesc"):SetText(GetS(lotteryGoldenFruitNum == 0 and 3783 or 30225))
  else
    getglobal("ConfirmAgainOpenFruitFrameDesc"):SetText(GetS(3950))
  end
  getglobal("ConfirmAgainOpenFruitFrameSwitchTick"):Hide()
  getglobal("ConfirmAgainOpenFruitFrameSwitch"):SetClientID(OpType)
  getglobal("ConfirmAgainOpenFruitFrame"):Show()
end

function ConfirmAgainOpenFruitFrameCloseBtn_OnClick()
  getglobal("ConfirmAgainOpenFruitFrame"):Hide()
end

function ConfirmAgainOpenFruitFrameCancelBtn_OnClick()
  getglobal("ConfirmAgainOpenFruitFrame"):Hide()
end

function ConfirmAgainOpenFruitFrameOkBtn_OnClick()
  getglobal("ConfirmAgainOpenFruitFrame"):Hide()
  if IsAgainConfirmOpen then
    AgainOpenFruit()
  else
    if AccountManager.is_iteminfo_full and AccountManager:is_iteminfo_full() then
      StashIsFullTips_Homechest()
      return
    end
    HomeChestMgr:requestChestReq(ConfirmOpenFruitType, 0)
    FruitInfoRequestChestReqResult(ConfirmOpenFruitType)
    local num = 1
    if ConfirmOpenFruitType == 4 then
      StatisticsTools:gameEvent("ChestFruitEvent", "\230\158\156\229\174\15810\232\191\158\230\138\189", "\233\135\145\230\158\156\229\174\158")
      num = 10
    else
      StatisticsTools:gameEvent("ChestFruitEvent", "\230\158\156\229\174\1581\232\191\158\230\138\189", "\233\135\145\230\158\156\229\174\158")
    end
    NewBattlePassEventOnTrigger("opengoldfruit", num)
    NewBattlePassEventOnTrigger("openfruit", num)
    GetInst("UserTaskInterface"):UserTaskEventReport("HarvestGoldenFruit", num)
    ConfirmOpenFruitType = nil
    ConfirmOpenFruitIndex = nil
  end
end

function HomeChestGuideFrame_OnLoad()
  this:setUpdateTime(0.05)
  getglobal("HomeChestGuideFrameRuleTitleName"):SetText(GetS(395) .. GetS(169))
end

local HomeChestGuideAngleSpeed = 5
local HomeChestGuideAngle = 0
local HomeChestGuideBeanAddOffset = -1

function HomeChestGuideFrame_OnUpdate()
  if getglobal("HomeChestGuideFrameEffect"):IsShown() then
    HomeChestGuideAngle = HomeChestGuideAngle + HomeChestGuideAngleSpeed
    if 360 < HomeChestGuideAngle then
      HomeChestGuideAngle = HomeChestGuideAngle - 360
    end
    getglobal("HomeChestGuideFrameEffect"):SetAngle(HomeChestGuideAngle)
  end
  local bean = getglobal("HomeChestGuideFrameBean")
  if bean:IsShown() then
    local offsetY = bean:GetAnchorOffsetY() + HomeChestGuideBeanAddOffset
    if 2 < offsetY then
      HomeChestGuideBeanAddOffset = -1
    elseif offsetY < -2 then
      HomeChestGuideBeanAddOffset = 1
    end
    getglobal("HomeChestGuideFrameBean"):SetPoint("center", "HomeChestGuideFrame", "center", 0, offsetY)
  end
end

function HomeChestGuideFrame_OnShow()
  getglobal("HomeChestGuideFrameRule"):Hide()
  getglobal("HomeChestGuideFrameEffect"):Show()
  getglobal("HomeChestGuideFrameBean"):Show()
end

function HomeChestGuideFrameBean_OnClick()
  HideGuideFingerFrame()
  if not AccountManager:getNoviceGuideState("wlcmhomechest") then
    AccountManager:setNoviceGuideState("wlcmhomechest", true)
  end
  GetMusicManager():PlaySound2D("sounds/ui/plant/plant_guide_1.ogg", 1)
  getglobal("HomeChestGuideFrameEffect"):Hide()
  getglobal("HomeChestGuideFrameBean"):Hide()
  getglobal("HomeChestGuideFrameRule"):Show()
  getglobal("HomeChestGuideFrameRule1Icon"):SetTexture("items/minibean.png")
  getglobal("HomeChestGuideFrameRule1Title"):SetText(GetS(400))
  getglobal("HomeChestGuideFrameRule1Desc"):SetText(GetS(404), 243, 243, 242)
  getglobal("HomeChestGuideFrameRule2Icon"):SetTexture("items/fruit_big.png")
  getglobal("HomeChestGuideFrameRule2Title"):SetText(GetS(401))
  getglobal("HomeChestGuideFrameRule2Desc"):SetText(GetS(405), 243, 243, 242)
  getglobal("HomeChestGuideFrameRule3Icon"):SetTexture("items/plant_water.png")
  getglobal("HomeChestGuideFrameRule3Title"):SetText(GetS(402))
  getglobal("HomeChestGuideFrameRule3Desc"):SetText(GetS(406), 243, 243, 242)
end

function HomeChestGuideFrameRuleOkBtn_OnClick()
  getglobal("HomeChestGuideFrame"):Hide()
end

local checkdelayhomechest = true

function HomeChestFrame_BuriedDatapoints()
  if checkdelayhomechest == true then
    local playeractive = AccountManager:get_active_days()
    local playermod
    if 2 <= playeractive then
      playermod = 1
    else
      playermod = 0
    end
    statisticsGameEventNew(56104, AccountManager:getUin(), playermod)
    checkdelayhomechest = false
    threadpool:work(function()
      threadpool:wait(300)
      checkdelayhomechest = true
    end)
  end
end

function HomeChestFrameOpenTimeOut()
  is_show_frame = false
  
  local function finish_fun()
    if not getglobal("HomeChestFrame"):IsShown() and is_show_frame == false then
      ShowStandAloneTips()
    end
  end
  
  threadpool:delay(3, finish_fun)
end

function ShowNotifyFriendWindow(friendID)
  if isShouQPlatform() then
    print(friendservice.myfriends)
    local index = friendservice.getFriendIndex(friendID)
    print("friend index: " .. index)
    if 0 < index then
      local friendData = friendservice.myfriends[index]
      print("friend data: ", friendData)
      if friendData and friendData.relation.is_qq then
        function GetTipDataCallback(ret)
          print("get tip data call back")
          
          print(ret)
          local tipData = JSON:decode(ret)
          if tipData and tipData.result == 0 then
            if tipData.day_share >= DAY_SEND_TIP_MAXNUM then
              return
            end
            MessageBoxFrame2:Open(4, GetS(35213), GetS(35211), function(clickBtn)
              if clickBtn == "right" then
                local tipStr = ""
                if tipData.des_day_recv >= DAY_RECEIVE_TIP_MAXNUM or tipData.des_month_recv >= MONTH_RECEIVE_TIP_MAXNUM then
                  tipStr = GetS(35212)
                end
                if "" ~= tipStr then
                  print("tip so much")
                  MessageBoxFrame2:Open(5, GetS(35213), tipStr)
                else
                  print("call SDK")
                  local result = true
                  local shareUrl = ""
                  if ns_version.shouq_share_url then
                    print("--QQShare1--", ns_version.shouq_share_url)
                    shareUrl = ns_version.shouq_share_url
                  else
                    shareUrl = "https://www.mini1.cn/download-shareqq/download_share.html"
                  end
                  local title = GetS(9336)
                  local text = GetS(9337, AccountManager:getNickName(), AccountManager:getUin())
                  print("--QQShare3 jiaoshui--", shareUrl)
                  if isAndroidShouQ() then
                    SdkManager:startMiniwShare("fx_qq", "", shareUrl, title, text)
                  else
                    SdkManager:startOnlineShare("fx_qq", "", shareUrl, title, text)
                  end
                  if result then
                    local src_uin = AccountManager:getUin()
                    local cur_time = os.time()
                    local s2_, s2t_, pure_s2t_ = get_login_sign()
                    local token = gFunc_getmd5("" .. cur_time .. s2_ .. src_uin)
                    local url = ""
                    url = CreateFriendRequest("/server/friend"):addparam("apiid", 56):addparam("cmd", "add_water_share_times"):addparam("des_uin", friendData.uin):addparam("s2t", pure_s2t_):addparam("src_uin", src_uin):addparam("time", cur_time):addparam("token", token):addparam("uin", src_uin):finish()
                    print("add user tip data")
                    Log(url)
                    ns_http.func.rpc_string_raw(url, function(ret)
                      print(ret)
                      local resultData = JSON:decode(ret)
                      if not resultData or resultData.result == 0 then
                      else
                      end
                    end)
                  end
                end
              end
            end)
          else
            print("get tip data fail " .. (tipData.result or -1))
          end
        end
        
        local src_uin = AccountManager:getUin()
        local cur_time = os.time()
        local s2_, s2t_, pure_s2t_ = get_login_sign()
        local token = gFunc_getmd5("" .. cur_time .. s2_ .. src_uin)
        local url = ""
        url = CreateFriendRequest("/server/friend"):addparam("apiid", 56):addparam("cmd", "query_water_times"):addparam("des_uin", friendData.uin):addparam("s2t", pure_s2t_):addparam("src_uin", src_uin):addparam("time", cur_time):addparam("token", token):addparam("uin", src_uin):finish()
        print("get user tip data")
        Log(url)
        ns_http.func.rpc_string_raw(url, GetTipDataCallback)
      end
    end
  end
end

function StartCalcStayHomeChestTime()
  stayTime = 0
  threadpool:work(function()
    while true do
      local code = threadpool:wait("InHomeChest", 10)
      if code == ErrorCode.TIMEOUT then
        stayTime = stayTime + 10
      else
        break
      end
    end
  end)
end

function StopCalcStayHomeChestTime()
  if threadpool:notify("InHomeChest", ErrorCode.FAILED) == false then
    print("StopCalcStayHomeChestTime fail")
  else
    print("StopCalcStayHomeChestTime success")
  end
end

function GetCurSelectFruitIndex()
  return CurSelectFruitIndex
end

function SetCurSelectFruitIndex(value)
  CurSelectFruitIndex = value
end

function GetHomeChestParam()
  return t_FruitGiftPoint, t_FruitGift, FruitGiftScale
end

function SetIsStartScale(bValue)
  IsStartScale = bValue
end
