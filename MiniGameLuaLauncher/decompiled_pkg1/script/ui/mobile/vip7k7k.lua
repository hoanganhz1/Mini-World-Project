vip7k7k = {
  vip_daily_reward = 23001,
  vip_year_daily_reward = 23002,
  vip_new_reward = 23003
}

function ShowVip7k7kFrame()
  getglobal("Vip7k7kFrame"):Show()
end

function Vip7k7kFrame_OnLoad()
end

function Vip7k7kFrame_OnShow()
  getglobal("Vip7k7kBtnTipsPC"):Hide()
  getglobal("Vip7k7kFrameContRightPanelPartA7k7kVipWebLink"):SetText(GetS(5214), 106, 73, 44)
  getglobal("Vip7k7kFrameContTitleBarText2"):SetText(GetS(5210), 98, 65, 48)
  Update7k7kVipRewards()
end

function Vip7k7kFrame_OnHide()
end

function Vip7k7kFrame_OnUpdate()
end

function Vip7k7kFrameCloseBtn_OnClick()
  getglobal("Vip7k7kFrame"):Hide()
end

function Vip7k7kFrameChargeBtn_OnClick()
  SdkManager:BrowserShowWebpage(ClientUrl:GetUrlString("HttpGZHY7k7k", ""))
end

function Vip7k7kFrameQuestionMarkBtn_OnClick()
  getglobal("Vip7k7kHelpTips"):Show()
end

function Vip7k7kHelpTips_OnClick()
  getglobal("Vip7k7kHelpTips"):Hide()
end

function Vip7k7kBtnTipsPC_OnShow()
  if IsMiniLobbyShown() then
    LayoutMiniLobby7k7kTips()
  elseif getglobal("GongNengFrame"):IsShown() then
    getglobal("Vip7k7kBtnTipsPC"):SetPoint("topright", "GongNengFrame7k7kBlueVipBtn", "center", 0, 0)
  end
end

function Update7k7kVipRewards()
  local DailyRewardsState = 0
  local YearRewardsState = 0
  local NewRewardsState = 0
  if GetClientInfo().is7k7kVip and GetClientInfo():is7k7kVip() then
    DailyRewardsState = getVipRewardStat(vip7k7k.vip_daily_reward)
    YearRewardsState = 0
    NewRewardsState = getVipRewardStat(vip7k7k.vip_new_reward)
    Log("7k7k:(Update7k7kVipRewards)Vip:" .. "DailyState=" .. DailyRewardsState .. ";YearState=" .. YearRewardsState .. ";NewState=" .. NewRewardsState)
  elseif GetClientInfo().is7k7kYearVip and GetClientInfo():is7k7kYearVip() then
    DailyRewardsState = getVipRewardStat(vip7k7k.vip_daily_reward)
    YearRewardsState = getVipRewardStat(vip7k7k.vip_year_daily_reward)
    NewRewardsState = getVipRewardStat(vip7k7k.vip_new_reward)
    Log("7k7k:(Update7k7kVipRewards)YearVip:" .. "DailyState=" .. DailyRewardsState .. ";YearState=" .. YearRewardsState .. ";NewState=" .. NewRewardsState)
  else
    DailyRewardsState = 0
    YearRewardsState = 0
    NewRewardsState = 0
    Log("7k7k:(Update7k7kVipRewards)Not Vip:" .. "DailyState=" .. DailyRewardsState .. ";YearState=" .. YearRewardsState .. ";NewState=" .. NewRewardsState)
  end
  Update7k7kDailyRewards(DailyRewardsState)
  Update7k7kYearRewards(YearRewardsState)
  if DailyRewardsState == 1 or YearRewardsState == 1 then
    getglobal("Vip7k7kFrameContLeftPanelTakeAllBtn"):Enable()
    getglobal("Vip7k7kFrameContLeftPanelTakeAllBtnNormal"):SetGray(false)
    getglobal("Vip7k7kFrameContLeftPanelTakeAllBtnIcon"):SetGray(false)
    getglobal("Vip7k7kFrameContLeftPanelTakeAllBtnText"):SetText(GetS(3708))
  else
    getglobal("Vip7k7kFrameContLeftPanelTakeAllBtn"):Disable()
    getglobal("Vip7k7kFrameContLeftPanelTakeAllBtnNormal"):SetGray(true)
    getglobal("Vip7k7kFrameContLeftPanelTakeAllBtnIcon"):SetGray(true)
    if DailyRewardsState == 2 or YearRewardsState == 2 then
      getglobal("Vip7k7kFrameContLeftPanelTakeAllBtnText"):SetText(GetS(3720))
    else
      getglobal("Vip7k7kFrameContLeftPanelTakeAllBtnText"):SetText(GetS(3703))
    end
  end
  update7k7kNewVipRewards(NewRewardsState)
end

function Update7k7kDailyRewards(bCanTake)
  local row = getglobal("Vip7k7kFrameContLeftPanelPartARow1")
  local reward_id = vip7k7k.vip_daily_reward
  Update7k7kVipRewardItems(row, reward_id)
  getglobal(row:GetName() .. "VipIcon"):SetTexUV("gztq_7k7k_vip01")
  local tipbtn = getglobal(row:GetName() .. "TipBtn")
  if nil ~= tipbtn and not GetClientInfo():is7k7kYearVip() then
    tipbtn:Show()
  end
  getglobal(row:GetName() .. "Bkg"):Hide()
  if bCanTake == 1 then
    getglobal(row:GetName() .. "CanTakeStr"):Show()
    getglobal(row:GetName() .. "CannotTakeStr"):Hide()
  elseif bCanTake == 2 then
    getglobal(row:GetName() .. "CanTakeStr"):Show()
    getglobal(row:GetName() .. "CannotTakeStr"):Hide()
    getglobal(row:GetName() .. "CanTakeStr"):SetText(GetS(3720))
  else
    getglobal(row:GetName() .. "CannotTakeStr"):Show()
    getglobal(row:GetName() .. "CanTakeStr"):Hide()
  end
end

function Update7k7kYearRewards(bCanTake)
  local row = getglobal("Vip7k7kFrameContLeftPanelPartBRow1")
  local reward_id = vip7k7k.vip_year_daily_reward
  Update7k7kVipRewardItems(row, reward_id)
  getglobal(row:GetName() .. "VipIcon"):SetTexUV("gztq_7k7k_vip02")
  getglobal(row:GetName() .. "Bkg"):Hide()
  if bCanTake == 1 then
    getglobal(row:GetName() .. "CanTakeStr"):Show()
    getglobal(row:GetName() .. "CannotTakeStr"):Hide()
  elseif bCanTake == 2 then
    getglobal(row:GetName() .. "CanTakeStr"):Show()
    getglobal(row:GetName() .. "CannotTakeStr"):Hide()
    getglobal(row:GetName() .. "CanTakeStr"):SetText(GetS(3720))
  else
    getglobal(row:GetName() .. "CanTakeStr"):Hide()
    getglobal(row:GetName() .. "CannotTakeStr"):Show()
  end
end

function update7k7kNewVipRewards(bCanTake)
  local row = getglobal("Vip7k7kFrameContRightPanelPartARow1")
  local reward_id = vip7k7k.vip_new_reward
  Update7k7kVipRewardItems(row, reward_id)
  getglobal(row:GetName() .. "TakeRewardBtn" .. "Text"):SetText(GetS(3710))
  if bCanTake == 1 then
    getglobal(row:GetName() .. "TakeRewardBtn"):Enable()
  else
    getglobal(row:GetName() .. "TakeRewardBtn"):Disable()
    getglobal(row:GetName() .. "TakeRewardBtn" .. "Normal"):SetGray(true)
  end
end

function Update7k7kVipRewardItems(rowUI, reward_id)
  local maxItems = 3
  local detail = get7k7kVipRewardDetail(reward_id)
  if detail == nil then
    return
  end
  for i = 1, maxItems do
    local border = getglobal(rowUI:GetName() .. "Item" .. i .. "IconBorder")
    local icon = getglobal(rowUI:GetName() .. "Item" .. i .. "Icon")
    local text = getglobal(rowUI:GetName() .. "Item" .. i .. "Text")
    if detail.gift ~= nil and detail.gift[i] ~= nil then
      g_SetItemTexture(icon, detail.gift[i].id)
      text:SetText("X" .. detail.gift[i].num)
      border:Show()
      icon:Show()
      text:Show()
    else
      border:Hide()
      icon:Hide()
      text:Hide()
    end
  end
end

function get7k7kVipRewardDetail(reward_id)
  if reward_id == nil then
    return nil
  end
  local node
  node = ns_ma.server_7k7k[1]
  if node == nil then
    Log("7k7k:(reward_id=" .. reward_id .. ")node\228\184\186nil:get7k7kVipRewardDetail")
    return nil
  end
  for k, v in pairs(node) do
    if v ~= nil and v.id == reward_id then
      return v
    end
  end
  Log("7k7k:(get7k7kVipRewardDetail)node.id != reward_id")
  return nil
end

function Vip7k7kFrame7k7kVipWebLink_OnClick()
  if GetClientInfo():GetAppId() == 122 or GetClientInfo():GetAppId() == 999 then
    SdkManager:BrowserShowWebpage(ClientUrl:GetUrlString("HttpGZHY7k7kVip", ""))
  end
end

function Vip7k7kFrameLeftPanelTakeAllBtn_OnClick()
  Log("(Vip7k7kFrameLeftPanelTakeAllBtn_OnClick)7k7k:take all rewards")
  local total_reward_items = {}
  if GetClientInfo().is7k7kVip and GetClientInfo():is7k7kVip() then
    if getVipRewardStat(vip7k7k.vip_daily_reward) == 1 then
      if AccountManager.itemlist_can_add and not AccountManager:itemlist_can_add({
        vip7k7k.vip_daily_reward
      }) then
        StashIsFullTips()
        return
      end
      if takeVipReward(vip7k7k.vip_daily_reward, total_reward_items) then
      end
    end
  elseif GetClientInfo().is7k7kYearVip and GetClientInfo():is7k7kYearVip() then
    if getVipRewardStat(vip7k7k.vip_daily_reward) == 1 then
      if AccountManager.itemlist_can_add and not AccountManager:itemlist_can_add({
        vip7k7k.vip_daily_reward
      }) then
        StashIsFullTips()
        return
      end
      if takeVipReward(vip7k7k.vip_daily_reward, total_reward_items) then
      end
    end
    if getVipRewardStat(vip7k7k.vip_year_daily_reward) == 1 then
      if AccountManager.itemlist_can_add and not AccountManager:itemlist_can_add({
        vip7k7k.vip_year_daily_reward
      }) then
        StashIsFullTips()
        return
      end
      if takeVipReward(vip7k7k.vip_year_daily_reward, total_reward_items) then
      else
      end
    end
  end
  SetGameRewardFrameInfo(GetS(5215), total_reward_items, GetS(3688))
  Update7k7kVipRewards()
  Update7k7kvipbtn_redtag()
end

function Vip7k7kFrameRightPanelTakeRewardBtn_OnClick()
  Log("(Vip7k7kFrameRightPanelTakeRewardBtn_OnClick)7k7k:take daily rewards")
  local total_reward_items = {}
  if (GetClientInfo().is7k7kVip and GetClientInfo():is7k7kVip() or GetClientInfo().is7k7kYearVip and GetClientInfo():is7k7kYearVip()) and getVipRewardStat(vip7k7k.vip_new_reward) == 1 then
    if AccountManager.itemlist_can_add and not AccountManager:itemlist_can_add({
      vip7k7k.vip_new_reward
    }) then
      StashIsFullTips()
      return
    end
    if takeVipReward(vip7k7k.vip_new_reward, total_reward_items) then
    end
  end
  SetGameRewardFrameInfo(GetS(5215), total_reward_items, GetS(3688))
  Update7k7kVipRewards()
  Update7k7kvipbtn_redtag()
end

function IsShowVip7k7kBtn(vip7k7kbtn)
  if GetClientInfo():GetAppId() == 122 then
    local node = ns_ma.server_7k7k
    if nil == vip7k7kbtn then
      return
    end
    if not vip7k7kbtn:IsShown() and nil ~= node and nil ~= node.show then
      Log("(IsShowVip7k7kBtn)7k7k:node.show == " .. node.show)
      if node.show == 1 then
        vip7k7kbtn:Show()
      end
    end
    Update7k7kvipbtn_redtag()
  end
end

function Update7k7kvipbtn_redtag()
  if GetClientInfo().is7k7kVip == nil then
    return
  end
  local redtag
  local DailyRewardsState = getVipRewardStat(vip7k7k.vip_daily_reward)
  local YearRewardsState = getVipRewardStat(vip7k7k.vip_year_daily_reward)
  local NewRewardsState = getVipRewardStat(vip7k7k.vip_new_reward)
  if ClientCurGame and ClientCurGame:isInGame() then
    redtag = getglobal("GongNengFrame7k7kBlueVipBtnRedTag")
  else
    redtag = GetMiniLobby7k7kBlueBipBtnRedTag()
  end
  if nil ~= redtag and (GetClientInfo():GetAppId() == 122 or GetClientInfo():GetAppId() == 999) and (GetClientInfo():is7k7kVip() or GetClientInfo():is7k7kYearVip()) then
    if DailyRewardsState == 1 or YearRewardsState == 1 or NewRewardsState == 1 then
      redtag:Show()
    else
      redtag:Hide()
    end
  end
end

function Vip7k7kFrameContLeftPanelTipBtn_OnMouseEnter()
  local tipframe = getglobal("VipQQHelpTipsContentText")
  if tipframe == nil then
    return
  end
  tipframe:SetText(GetS(5216))
  getglobal("VipQQHelpTips"):Show()
end

function Vip7k7kFrameContLeftPanelTipBtn_OnMouseLeave()
  getglobal("VipQQHelpTips"):Hide()
end

function Set7k7kVipIconBeforName(rich_text, name, r, g, b)
  if GetClientInfo().is7k7kVip == nil then
    return
  end
  if nil ~= rich_text and (GetClientInfo():GetAppId() == 122 or GetClientInfo():GetAppId() == 999) then
    if GetClientInfo():is7k7kVip() then
      rich_text:SetText("#A211" .. name, r, g, b)
    elseif GetClientInfo():is7k7kYearVip() then
      rich_text:SetText("#A212" .. name, r, g, b)
    else
      rich_text:SetText(name, r, g, b)
    end
  end
end
