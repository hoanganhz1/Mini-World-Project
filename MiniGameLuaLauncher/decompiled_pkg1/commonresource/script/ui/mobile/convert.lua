local getglobal = _G.getglobal

function StarConvertFrameCloseBtn_OnClick()
  getglobal("StarConvertFrame"):Hide()
  GetInst("UGCCommon"):AfterHideAllUI()
end

function StarConvertFrameConvertBtn_OnClick()
  local minicoinNum = AccountManager:getAccountData():getMiniCoin()
  local starNum = 10
  local needMini = starNum / MiniCoin_Star_Ratio
  if minicoinNum >= needMini then
    local function callback(success)
      if success then
        local name = "\229\133\145\230\141\162\230\152\159\230\152\159" .. "\195\151" .. starNum
        
        StatisticsTools:expenseMiniCoin(name, 1, needMini)
        ShowGameTips(GetS(452) .. "\195\151" .. starNum, 4)
        StatisticsTools:gameEvent("ConvertStarNum")
      end
    end
    
    AccountManager:getAccountData():coinConvertStar(needMini, callback)
  else
    local lackNum = needMini - minicoinNum
    local cost, buyNum = GetPayRealCost(lackNum)
    local text = GetS(453, cost, buyNum)
    StoreMsgBox(6, text, GetS(456), -1, lackNum, needMini, nil, NotEnoughMiniCoinCharge, cost)
    SetOpenStoreMsgBoxSrc(5001, "StarConvert")
  end
end

function StarConvertFrame_OnLoad()
  getglobal("StarConvertFrameTitleName"):SetText(GetS(3161))
  StarConvertFrame_AddGameEvent()
end

function StarConvertFrame_AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.MiniCoinChange, function(context)
    NewEventBridgeOldEvent(GameEventType.MiniCoinChange, context)
    arg1 = GameEventType.MiniCoinChange
    StarConvertFrame_OnEvent()
  end)
end

function StarConvertFrame_OnEvent()
  if arg1 == "GIE_MINICOIN_CHANGE" and getglobal("StarConvertFrame"):IsShown() then
    local num = AccountManager:getAccountData():getMiniCoin()
    getglobal("StarConvertFrameHasMiniNum"):SetText(num)
  end
end

function StarConvertFrame_OnShow()
  HideAllFrame("StarConvertFrame", false)
  getglobal("StarConvertFrameHasMiniNum"):SetText(AccountManager:getAccountData():getMiniCoin())
  local starNum = math.floor(MainPlayerAttrib:getExp() / EXP_STAR_RATIO)
  getglobal("PlayerExpBarStarText"):SetText(starNum)
  if not getglobal("StarConvertFrame"):IsReshow() then
    ClientCurGame:setOperateUI(true)
  end
end

function StarConvertFrame_OnHide()
  local starNum = math.floor(MainPlayerAttrib:getExp() / EXP_STAR_RATIO)
  getglobal("PlayerExpBarStarText"):SetText(starNum)
  if 1000 <= starNum then
    getglobal("PlayerExpBarStarText"):SetText("999+")
  end
  if not getglobal("StarConvertFrame"):IsRehide() then
    ClientCurGame:setOperateUI(false)
  end
end

function BeanConvertFrameCloseBtn_OnClick()
  standReportEvent("9", "MINI_BEAN_RECHARGE_TOP", "close", "click")
  getglobal("BeanConvertFrame"):Hide()
end

function BeanConvertFrameHappyFirework_OnClick()
end

function BeanConvertFrameConvertBtn_OnClick()
  local minicoinNum = AccountManager:getAccountData():getMiniCoin()
  local beanNum = 300
  local needMini = beanNum / MiniCoin_Bean_Ratio
  if minicoinNum >= needMini then
    if AccountManager:getAccountData():notifyServerConvertMiniBean(needMini) == 0 then
      local name = "\229\133\145\230\141\162\232\191\183\228\189\160\232\177\134" .. "\195\151" .. beanNum
      StatisticsTools:expenseMiniCoin(name, 1, needMini)
      ShowGameTips(GetS(458) .. "\195\151" .. beanNum, 3)
    end
  else
    local lackNum = needMini - minicoinNum
    local cost, buyNum = GetPayRealCost(lackNum)
    local text = GetS(3597, lackNum)
    local frameType, extParam
    if IsUIFrameShown("HomelandShop") and GetInst("UIManager"):GetCtrl("HomelandShop") then
      frameType = 7
      extParam = GetInst("UIManager"):GetCtrl("HomelandShop").model:GetCurTabType()
    elseif IsUIFrameShown("HomelandBackpack") and GetInst("UIManager"):GetCtrl("HomelandBackpack") then
      frameType = 8
      extParam = GetHomeLandMode()
    end
    if frameType then
      local function callBack(btnName, extendparam)
        if btnName == "right" then
          getglobal("BeanConvertFrame"):Hide()
          
          if isAbroadEvn() then
            local shoptabDta = GetInst("ShopDataManager"):getTabData()
            ShopJumpTabView(shoptabDta.recharge, frameType, nil, extendparam)
          else
            ShopJumpTabView(7, frameType, nil, extendparam)
          end
        end
      end
      
      StoreMsgBox(1, text, GetS(456), -1, lackNum, needMini, nil, callBack, extParam)
    else
      if isAbroadEvn() and Universe_OnHookMiniCoinNotEnough and Universe_OnHookMiniCoinNotEnough() then
        return
      end
      StoreMsgBox(1, text, GetS(456), -1, lackNum, needMini)
      GetInst("UGCCommon"):DispatchStoreMsgBoxUI("\232\191\183\228\189\160\229\184\129\228\184\141\232\182\179")
    end
    if RechargeSrc ~= nil and RechargeStr ~= nil then
      SetOpenStoreMsgBoxSrc(RechargeSrc, RechargeStr)
      RechargeSrc = nil
      RechargeStr = nil
    end
    GetInst("UGCCommon"):DispatchStoreMsgBoxData(0, cost)
  end
end

function BeanConvertFrameConvertTenBtn_OnClick()
  local minicoinNum = AccountManager:getAccountData():getMiniCoin()
  local beanNum = 3000
  local needMini = beanNum / MiniCoin_Bean_Ratio
  if minicoinNum >= needMini then
    if AccountManager:getAccountData():notifyServerConvertMiniBean(needMini) == 0 then
      local name = "\229\133\145\230\141\162\232\191\183\228\189\160\232\177\134" .. "\195\151" .. beanNum
      StatisticsTools:expenseMiniCoin(name, 1, needMini)
      ShowGameTips(GetS(458) .. "\195\151" .. beanNum, 3)
    end
  else
    local lackNum = needMini - minicoinNum
    local cost, buyNum = GetPayRealCost(lackNum)
    local text = GetS(3597, lackNum)
    local frameType, extParam
    if IsUIFrameShown("HomelandShop") and GetInst("UIManager"):GetCtrl("HomelandShop") then
      frameType = 7
      extParam = GetInst("UIManager"):GetCtrl("HomelandShop").model:GetCurTabType()
    elseif IsUIFrameShown("HomelandBackpack") and GetInst("UIManager"):GetCtrl("HomelandBackpack") then
      frameType = 8
      extParam = GetHomeLandMode()
    end
    if frameType then
      local function callBack(btnName, extendparam)
        if btnName == "right" then
          getglobal("BeanConvertFrame"):Hide()
          
          if isAbroadEvn() then
            local shoptabDta = GetInst("ShopDataManager"):getTabData()
            ShopJumpTabView(shoptabDta.recharge, frameType, nil, extendparam)
          else
            ShopJumpTabView(7, frameType, nil, extendparam)
          end
        end
      end
      
      StoreMsgBox(1, text, GetS(456), -1, lackNum, needMini, nil, callBack, extParam)
    else
      if isAbroadEvn() and Universe_OnHookMiniCoinNotEnough and Universe_OnHookMiniCoinNotEnough() then
        return
      end
      StoreMsgBox(1, text, GetS(456), -1, lackNum, needMini)
      GetInst("UGCCommon"):DispatchStoreMsgBoxUI("\232\191\183\228\189\160\229\184\129\228\184\141\232\182\179")
    end
    if RechargeSrc ~= nil and RechargeStr ~= nil then
      SetOpenStoreMsgBoxSrc(RechargeSrc, RechargeStr)
      RechargeSrc = nil
      RechargeStr = nil
    end
    GetInst("UGCCommon"):DispatchStoreMsgBoxData(0, cost)
  end
end

local t_BeanConvertShowFrame = {
  {
    panel = "OpenFruitFrame",
    fgui = false,
    clearRes = false
  },
  {
    panel = "PurchaseItem",
    fgui = false,
    clearRes = false
  },
  {
    panel = "PlayerExhibitionCenter",
    fgui = false,
    clearRes = false
  },
  {
    panel = "Specialty_main",
    fgui = true,
    clearRes = true
  }
}

function JumpByConvert()
  getglobal("BeanConvertFrame"):Hide()
  for k, v in pairs(t_BeanConvertShowFrame) do
    if v.fgui then
      GetInst("MiniUIManager"):CloseUI(v.panel .. "AutoGen", v.clearRes)
    else
      local frame = getglobal(v.panel)
      if frame and frame:IsShown() then
        frame:Hide()
      end
    end
  end
end

function BeanConvertFrameHomeChestBtn_OnClick()
  if isAbroadEvn() then
    JumpByConvert()
    if getglobal("HomeChestFrame") and not getglobal("HomeChestFrame"):IsShown() then
      HomeChestMgr:requestChestTreeReq(AccountManager:getUin())
    end
    return
  end
  JumpByConvert()
  if getglobal("ResourceShop"):IsShown() and GetInst("UIManager"):GetCtrl("ResourceShop") then
    GetInst("UIManager"):GetCtrl("ResourceShop"):CloseBtnClicked()
  end
  if not GetInst("FruitManager"):IsShow() then
    JumpToHomeChest()
  end
end

function BeanConvertFramePokedexBtn_OnClick()
  if isAbroadEvn() then
    if not GetInst("UIManager"):CheckUINeedPkg("HomeChestFrame") or not getglobal("HomeChestFrame") then
      return
    end
    if GetInst("UIManager"):CheckUINeedPkg("HomeChestFrame") then
      JumpByConvert()
      if not getglobal("HomeChestFrame"):IsShown() then
        HomeChestMgr:requestChestTreeReq(AccountManager:getUin())
      end
      HomeChestFramePokedexBtn_OnClick()
    end
    return
  end
  JumpByConvert()
  if getglobal("ResourceShop"):IsShown() and GetInst("UIManager"):GetCtrl("ResourceShop") then
    GetInst("UIManager"):GetCtrl("ResourceShop"):CloseBtnClicked()
  end
  if not GetInst("FruitManager"):IsShow() then
    JumpToHomeChest()
  end
  GetInst("FruitManager"):openPokedexFrame()
end

function BeanConvertFrame_OnLoad()
  BeanConvertFrame_AddGameEvent()
  local tick = getglobal("AutoUseCoinSwitchTick")
  if getkv("autousecoin") == 1 then
    tick:Show()
  else
    tick:Hide()
  end
  getglobal("BeanConvertFrameHappyFireworkMiniIcon"):SetTexture("items/icon12750.png")
  getglobal("BeanConvertFrameHappyFireworkName"):SetText(GetS(1215))
  getglobal("BeanConvertFrameHappyFireworkTips"):SetText(GetS(1216, "#c46D00A"))
  getglobal("BeanConvertFrameHappyFireworkDesc1"):SetText(GetS(1217), 255, 253, 233)
  getglobal("BeanConvertFrameHappyFireworkName"):SetPoint("topleft", "BeanConvertFrameHappyFirework", "top", -195, 20)
  getglobal("BeanConvertFrameHappyFireworkIcon"):Hide()
  getglobal("BeanConvertFrameHappyFireworkTag"):Hide()
  getglobal("BeanConvertFrameHappyFireworkTagName"):Hide()
  getglobal("BeanConvertFrameHappyFireworkCurrencyIcon"):Hide()
  getglobal("BeanConvertFrameHappyFireworkCost"):Hide()
end

function BeanConvertFrame_AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.MiniCoinChange, function(context)
    NewEventBridgeOldEvent(GameEventType.MiniCoinChange, context)
    arg1 = GameEventType.MiniCoinChange
    BeanConvertFrame_OnEvent()
  end)
end

function BeanConvertFrame_OnEvent()
  if arg1 == "GIE_MINICOIN_CHANGE" and getglobal("BeanConvertFrame"):IsShown() then
    local num = AccountManager:getAccountData():getMiniCoin()
    getglobal("BeanConvertFrameHasMiniNum"):SetText("\195\151" .. num)
  end
end

function CheckMiniBean(needNum)
  local hasNum = AccountManager:getAccountData():getMiniBean()
  if needNum <= hasNum then
    return 1
  end
  return 0
end

function CheckMiniCoin(needNum)
  local hasNum = AccountManager:getAccountData():getMiniCoin()
  if needNum <= hasNum then
    return 1
  else
    return 0
  end
end

function AutoConverBean(beanNum)
  local minicoinNum = AccountManager:getAccountData():getMiniCoin()
  beanNum = math.ceil(beanNum / 300) * 300
  local needMini = beanNum / MiniCoin_Bean_Ratio
  if minicoinNum >= needMini then
    if AccountManager:getAccountData():notifyServerConvertMiniBean(needMini) ~= 0 then
      return 2
    end
    local name = "\229\133\145\230\141\162\232\191\183\228\189\160\232\177\134" .. "\195\151" .. beanNum
    StatisticsTools:expenseMiniCoin(name, 1, needMini)
    return 1
  else
    local lackNum = needMini - minicoinNum
    local cost, buyNum = GetPayRealCost(lackNum)
    local text = GetS(453, cost, buyNum)
    StoreMsgBox(6, text, GetS(456), -3, lackNum, needMini, nil, NotEnoughMiniCoinCharge, cost)
    return 2
  end
end

function BeanConvertFrame_OnShow()
  standReportEvent("9", "MINI_BEAN_RECHARGE_TOP", "-", "view")
  standReportEvent("9", "MINI_BEAN_RECHARGE_TOP", "close", "view")
  local getglobal = getglobal
  getglobal("BeanConvertFrameHasMiniNum"):SetText("\195\151" .. AccountManager:getAccountData():getMiniCoin())
  if ClientCurGame:isInGame() then
    getglobal("BeanConvertFrameTips"):Hide()
    getglobal("BeanConvertFrameHomeChestBtn"):Hide()
    getglobal("BeanConvertFramePokedexBtn"):Hide()
  else
    getglobal("BeanConvertFrameTips"):Show()
    getglobal("BeanConvertFrameHomeChestBtn"):Show()
    getglobal("BeanConvertFramePokedexBtn"):Show()
  end
end

function BeanConvertFrame_OnHide()
  if HasUIFrame("ArchiveRewardFrame") and getglobal("ArchiveRewardFrame"):IsShown() then
    getglobal("ArchiveRewardFrame"):Hide()
    GetInst("UIManager"):GetCtrl("MapReward"):RewardSelectFrameConfirmBtnClicked()
  end
end

function CheckMiniPoint(needNum)
  local hasNum = AccountManager:getAccountData():getADPoint()
  if needNum <= hasNum then
    return 1
  else
    return 0
  end
end
