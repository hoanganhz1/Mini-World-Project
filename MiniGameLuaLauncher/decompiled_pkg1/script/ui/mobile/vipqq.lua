vip = {
  blue_daily_reward = 21001,
  bluedeluxe_daily_reward = 21010,
  blueyear_daily_reward = 21011,
  blue_newcomer_reward = 21012,
  yellow_daily_reward = 22001,
  yellowdeluxe_daily_reward = 22010,
  yellowyear_daily_reward = 22011,
  yellow_newcomer_reward = 22012,
  vipqqframeHaveShowed = false,
  isRequestingRewardList = false,
  loadLoopFrameCountdown = 5,
  hasFetchedRewardList = false,
  lastReportTime = -1,
  queuedEventReports = {},
  qqvip_daily_reward = 24001,
  qqvip_newcomer_reward = 24010,
  QQUserInfo = {},
  isQQVip = false,
  isRemindOpenVip = false
}

function ShowVipQQFrame()
  if IsShouQChannel(GetClientInfo():GetAppId()) then
    getglobal("SuperVipQQFrame"):Show()
  else
    getglobal("VipQQFrame"):Show()
  end
  local firstTimeShowFrame = not vip.vipqqframeHaveShowed
  vip.vipqqframeHaveShowed = true
  if not vip.hasFetchedRewardList and not vip.isRequestingRewardList then
    Log("request get reward_list")
    ActivityMainCtrl:RequestWelfareRewardData()
    vip.isRequestingRewardList = true
    ShowLoadLoopFrame(true, "file:vipqq -- func:ShowVipQQFrame")
  end
  if firstTimeShowFrame then
    local uin = AccountManager:getUin()
    if uin and 1000 <= uin then
      local k = "Vip_OpenVipQQFrame"
      local v = "1"
      local http_req_url = g_http_root .. "miniw/php_cmd?act=report&" .. http_getS1() .. "&k=" .. k .. "&v=" .. v
      ns_http.func.rpc(http_req_url)
    else
      Log("can not get uin=" .. (uin or "nil"))
    end
  end
end

function isBlueVip(vipinfo)
  return vipinfo.vipType == VIP_QQ_BLUE or vipinfo.vipType == VIP_QQ_BLUEDELUXE or vipinfo.vipType == VIP_QQ_BLUE_YEARLY or vipinfo.vipType == VIP_QQ_BLUEDELUXE_YEARLY
end

function isBlueYearVip(vipinfo)
  return vipinfo.vipType == VIP_QQ_BLUE_YEARLY or vipinfo.vipType == VIP_QQ_BLUEDELUXE_YEARLY
end

function isBlueDeluxeVip(vipinfo)
  return vipinfo.vipType == VIP_QQ_BLUEDELUXE or vipinfo.vipType == VIP_QQ_BLUEDELUXE_YEARLY
end

function isYellowVip(vipinfo)
  return vipinfo.vipType == VIP_QQ_YELLOW or vipinfo.vipType == VIP_QQ_YELLOWDELUXE or vipinfo.vipType == VIP_QQ_YELLOW_YEARLY or vipinfo.vipType == VIP_QQ_YELLOWDELUXE_YEARLY
end

function isYellowYearVip(vipinfo)
  return vipinfo.vipType == VIP_QQ_YELLOW_YEARLY or vipinfo.vipType == VIP_QQ_YELLOWDELUXE_YEARLY
end

function isYellowDeluxeVip(vipinfo)
  return vipinfo.vipType == VIP_QQ_YELLOWDELUXE or vipinfo.vipType == VIP_QQ_YELLOWDELUXE_YEARLY
end

function getVipRewardStat(reward_id)
  local r = ns_ma.reward_list[reward_id]
  if r ~= nil and r.stat ~= nil then
    Log("reward state[" .. reward_id .. "] = " .. r.stat)
    return r.stat
  else
    return 0
  end
end

function takeVipReward(reward_id, total_reward_items)
  Log("takeVipReward: " .. tostring(reward_id) .. "  state=" .. tostring(getVipRewardStat(reward_id)))
  if reward_id == nil or reward_id <= 0 then
    Log("takeVipReward failed! reward_id invalid")
    return false
  end
  local detail = getVipRewardDetail(reward_id)
  if detail == nil then
    Log("takeVipReward failed! reward detail not found")
    return false
  end
  if getVipRewardStat(reward_id) == 1 then
    local result = AccountManager:getAccountData():notifyServerReceiveAward(reward_id)
    if result == 0 then
      GetMusicManager():PlaySound2D("sounds/ui/info/book_seriesunlock.ogg", 1)
      ns_ma.reward_list[reward_id].stat = 2
      if detail.gift ~= nil then
        for k, v in pairs(detail.gift) do
          table.insert(total_reward_items, {
            id = v.id,
            num = v.num
          })
        end
      end
      return true
    else
      Log("takeVipReward failed! ret=" .. (result or "nil"))
      return false
    end
  else
    Log("takeVipReward failed! reward state invalid")
    return false
  end
  return false
end

function getVipRewardDetail(reward_id)
  Log("call getVipRewardDetail")
  if reward_id == nil then
    Log("reward_id = nil")
    return nil
  end
  local node
  local apiId = GetClientInfo():GetAppId()
  if isQQGame() then
    if reward_id >= vip.blue_daily_reward and reward_id < vip.blue_daily_reward + 7 then
      node = ns_ma.server_qq_blue[1]
    else
      node = ns_ma.server_qq_blue[2]
    end
  elseif apiId == 109 then
    if reward_id >= vip.yellow_daily_reward and reward_id < vip.yellow_daily_reward + 7 then
      node = ns_ma.server_qq_yellow[1]
    else
      node = ns_ma.server_qq_yellow[2]
    end
  elseif apiId == 122 then
    Log("getVipRewardDetail : (7k7k)")
    node = ns_ma.server_7k7k[1]
  elseif IsShouQChannel(apiId) then
    Log("getVipRewardDetail : (ShouQ)")
    node = ns_ma.server_qq_member[1]
  end
  if node == nil then
    return nil
  end
  for k, v in pairs(node) do
    if v ~= nil and v.id == reward_id then
      return v
    end
  end
  return nil
end

function UpdateVipRewardItems(rowUI, reward_id)
  local maxItems = 3
  local detail = getVipRewardDetail(reward_id)
  if detail == nil then
    rowUI:Hide()
    return
  else
    rowUI:Show()
  end
  for i = 1, maxItems do
    if HasUIFrame(rowUI:GetName() .. "Item" .. i .. "IconBorder") then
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
end

function UpdateVipRewards()
  Log("call UpdateVipRewards")
  if vip.isRequestingRewardList then
    vip.isRequestingRewardList = false
    vip.hasFetchedRewardList = true
    ShowLoadLoopFrame(false)
  end
  local vipinfo = AccountManager:getAccountData():getVipInfo()
  if isQQGame() then
    UpdateQQBlueVipRewards(vipinfo)
  elseif GetClientInfo():GetAppId() == 109 then
    UpdateQQYellowVipRewards(vipinfo)
  elseif IsShouQChannel(GetClientInfo():GetAppId()) then
    UpdateSuperQQVipRewards()
  end
  GongNengFrameVipBtnRefresh()
end

function UpdateQQBlueVipRewards(vipinfo)
  local availableRewards = 0
  local alreadyTakenRewardsA = 0
  for i = 1, 7 do
    local row = getglobal("VipQQFrameContLeftPanelPartASlidingRow" .. i)
    local reward_id = vip.blue_daily_reward + (i - 1)
    row:SetPoint("top", "VipQQFrameContLeftPanelPartASlidingPlane", "top", 0, (i - 1) * 58)
    getglobal(row:GetName() .. "VipIcon"):SetTexUV("vip_qq_blue_" .. i .. "_x34")
    UpdateVipRewardItems(row, reward_id)
    local rewardstate = getVipRewardStat(reward_id)
    if isBlueVip(vipinfo) and vipinfo.vipLevel == i and rewardstate == 1 then
      availableRewards = availableRewards + 1
      getglobal(row:GetName() .. "Bkg"):Show()
      getglobal(row:GetName() .. "CanTakeStr"):Show()
      getglobal(row:GetName() .. "CannotTakeStr"):Hide()
    else
      if rewardstate == 2 then
        alreadyTakenRewardsA = alreadyTakenRewardsA + 1
      end
      getglobal(row:GetName() .. "Bkg"):Hide()
      getglobal(row:GetName() .. "CanTakeStr"):Hide()
      getglobal(row:GetName() .. "CannotTakeStr"):Hide()
    end
  end
  local row = getglobal("VipQQFrameContLeftPanelPartBRow1")
  local reward_id = vip.bluedeluxe_daily_reward
  UpdateVipRewardItems(row, reward_id)
  getglobal(row:GetName() .. "VipIcon"):SetTexUV("vip_qq_blue2_0_x34")
  local rewardstate = getVipRewardStat(reward_id)
  if isBlueDeluxeVip(vipinfo) and rewardstate == 1 then
    availableRewards = availableRewards + 1
    getglobal(row:GetName() .. "Bkg"):Show()
    getglobal(row:GetName() .. "CanTakeStr"):Show()
    getglobal(row:GetName() .. "CannotTakeStr"):Hide()
  else
    if rewardstate == 2 then
      alreadyTakenRewardsA = alreadyTakenRewardsA + 1
    end
    getglobal(row:GetName() .. "Bkg"):Hide()
    getglobal(row:GetName() .. "CanTakeStr"):Hide()
    getglobal(row:GetName() .. "CannotTakeStr"):Show()
  end
  local row = getglobal("VipQQFrameContLeftPanelPartCRow1")
  local reward_id = vip.blueyear_daily_reward
  UpdateVipRewardItems(row, reward_id)
  getglobal(row:GetName() .. "VipIcon"):SetTexUV("vip_qq_blue_year_x34")
  local rewardstate = getVipRewardStat(reward_id)
  if isBlueYearVip(vipinfo) and rewardstate == 1 then
    availableRewards = availableRewards + 1
    getglobal(row:GetName() .. "Bkg"):Show()
    getglobal(row:GetName() .. "CanTakeStr"):Show()
    getglobal(row:GetName() .. "CannotTakeStr"):Hide()
  else
    if rewardstate == 2 then
      alreadyTakenRewardsA = alreadyTakenRewardsA + 1
    end
    getglobal(row:GetName() .. "Bkg"):Hide()
    getglobal(row:GetName() .. "CanTakeStr"):Hide()
    getglobal(row:GetName() .. "CannotTakeStr"):Show()
  end
  if 0 < availableRewards then
    getglobal("VipQQFrameContLeftPanelTakeAllBtn"):Enable()
    getglobal("VipQQFrameContLeftPanelTakeAllBtnNormal"):SetGray(false)
    getglobal("VipQQFrameContLeftPanelTakeAllBtnText"):SetText(GetS(3708))
  else
    getglobal("VipQQFrameContLeftPanelTakeAllBtn"):Disable()
    getglobal("VipQQFrameContLeftPanelTakeAllBtnNormal"):SetGray(true)
    if 0 < alreadyTakenRewardsA then
      getglobal("VipQQFrameContLeftPanelTakeAllBtnText"):SetText(GetS(3720))
    else
      getglobal("VipQQFrameContLeftPanelTakeAllBtnText"):SetText(GetS(3708))
    end
  end
  local row = getglobal("VipQQFrameContRightPanelPartARow1")
  local reward_id = vip.blue_newcomer_reward
  UpdateVipRewardItems(row, reward_id)
  local rewardstate = getVipRewardStat(reward_id)
  if isBlueVip(vipinfo) and rewardstate == 1 then
    getglobal(row:GetName() .. "TakeRewardBtn"):Enable()
    getglobal(row:GetName() .. "TakeRewardBtnNormal"):SetGray(false)
    getglobal(row:GetName() .. "TakeRewardBtnText"):SetText(GetS(3710))
  else
    getglobal(row:GetName() .. "TakeRewardBtn"):Disable()
    getglobal(row:GetName() .. "TakeRewardBtnNormal"):SetGray(true)
    if rewardstate == 2 then
      getglobal(row:GetName() .. "TakeRewardBtnText"):SetText(GetS(3720))
    else
      getglobal(row:GetName() .. "TakeRewardBtnText"):SetText(GetS(3710))
    end
  end
  if isBlueVip(vipinfo) then
    getglobal("VipQQFrameContChargeBtnNormal"):SetTexUV("gztq_xflz")
    getglobal("VipQQFrameContChargeBtnPushedBG"):SetTexUV("gztq_xflz")
  else
    getglobal("VipQQFrameContChargeBtnNormal"):SetTexUV("gztq_xflz02")
    getglobal("VipQQFrameContChargeBtnPushedBG"):SetTexUV("gztq_xflz02")
  end
end

function UpdateQQYellowVipRewards(vipinfo)
  local availableRewards = 0
  local alreadyTakenRewardsA = 0
  for i = 1, 7 do
    local row = getglobal("VipQQFrameContLeftPanelPartASlidingRow" .. i)
    local reward_id = vip.yellow_daily_reward + (i - 1)
    row:SetPoint("topleft", "VipQQFrameContLeftPanelPartASlidingPlane", "topleft", 0, (i - 1) * 58)
    getglobal(row:GetName() .. "VipIcon"):SetTexUV("vip_qq_yellow_" .. i .. "_x34")
    UpdateVipRewardItems(row, reward_id)
    local rewardstate = getVipRewardStat(reward_id)
    if isYellowVip(vipinfo) and vipinfo.vipLevel == i and rewardstate == 1 then
      availableRewards = availableRewards + 1
      getglobal(row:GetName() .. "Bkg"):Show()
      getglobal(row:GetName() .. "CanTakeStr"):Show()
      getglobal(row:GetName() .. "CannotTakeStr"):Hide()
    else
      if rewardstate == 2 then
        alreadyTakenRewardsA = alreadyTakenRewardsA + 1
      end
      getglobal(row:GetName() .. "Bkg"):Hide()
      getglobal(row:GetName() .. "CanTakeStr"):Hide()
      getglobal(row:GetName() .. "CannotTakeStr"):Hide()
    end
  end
  local row = getglobal("VipQQFrameContLeftPanelPartBRow1")
  local reward_id = vip.yellowdeluxe_daily_reward
  UpdateVipRewardItems(row, reward_id)
  getglobal(row:GetName() .. "VipIcon"):SetTexUV("vip_qq_yellow2_0_x34")
  local rewardstate = getVipRewardStat(reward_id)
  if isYellowDeluxeVip(vipinfo) and rewardstate == 1 then
    availableRewards = availableRewards + 1
    getglobal(row:GetName() .. "Bkg"):Show()
    getglobal(row:GetName() .. "CanTakeStr"):Show()
    getglobal(row:GetName() .. "CannotTakeStr"):Hide()
  else
    if rewardstate == 2 then
      alreadyTakenRewardsA = alreadyTakenRewardsA + 1
    end
    getglobal(row:GetName() .. "Bkg"):Hide()
    getglobal(row:GetName() .. "CanTakeStr"):Hide()
    getglobal(row:GetName() .. "CannotTakeStr"):Show()
  end
  local row = getglobal("VipQQFrameContLeftPanelPartCRow1")
  local reward_id = vip.yellowyear_daily_reward
  UpdateVipRewardItems(row, reward_id)
  getglobal(row:GetName() .. "VipIcon"):SetTexUV("vip_qq_yellow_year_x34")
  local rewardstate = getVipRewardStat(reward_id)
  if isYellowYearVip(vipinfo) and rewardstate == 1 then
    availableRewards = availableRewards + 1
    getglobal(row:GetName() .. "Bkg"):Show()
    getglobal(row:GetName() .. "CanTakeStr"):Show()
    getglobal(row:GetName() .. "CannotTakeStr"):Hide()
  else
    if rewardstate == 2 then
      alreadyTakenRewardsA = alreadyTakenRewardsA + 1
    end
    getglobal(row:GetName() .. "Bkg"):Hide()
    getglobal(row:GetName() .. "CanTakeStr"):Hide()
    getglobal(row:GetName() .. "CannotTakeStr"):Show()
  end
  if 0 < availableRewards then
    getglobal("VipQQFrameContLeftPanelTakeAllBtn"):Enable()
    getglobal("VipQQFrameContLeftPanelTakeAllBtnBkg"):SetGray(false)
    getglobal("VipQQFrameContLeftPanelTakeAllBtnIcon"):SetGray(false)
    getglobal("VipQQFrameContLeftPanelTakeAllBtnText"):SetText(GetS(3708))
  else
    getglobal("VipQQFrameContLeftPanelTakeAllBtn"):Disable()
    getglobal("VipQQFrameContLeftPanelTakeAllBtnBkg"):SetGray(true)
    getglobal("VipQQFrameContLeftPanelTakeAllBtnIcon"):SetGray(true)
    if 0 < alreadyTakenRewardsA then
      getglobal("VipQQFrameContLeftPanelTakeAllBtnText"):SetText(GetS(3720))
    else
      getglobal("VipQQFrameContLeftPanelTakeAllBtnText"):SetText(GetS(3708))
    end
  end
  local row = getglobal("VipQQFrameContRightPanelPartARow1")
  local reward_id = vip.yellow_newcomer_reward
  UpdateVipRewardItems(row, reward_id)
  local rewardstate = getVipRewardStat(reward_id)
  if isYellowVip(vipinfo) and rewardstate == 1 then
    getglobal(row:GetName() .. "TakeRewardBtn"):Enable()
    getglobal(row:GetName() .. "TakeRewardBtnNormal"):SetGray(false)
    getglobal(row:GetName() .. "TakeRewardBtnText"):SetText(GetS(3710))
  else
    getglobal(row:GetName() .. "TakeRewardBtn"):Disable()
    getglobal(row:GetName() .. "TakeRewardBtnNormal"):SetGray(true)
    if rewardstate == 2 then
      getglobal(row:GetName() .. "TakeRewardBtnText"):SetText(GetS(3720))
    else
      getglobal(row:GetName() .. "TakeRewardBtnText"):SetText(GetS(3710))
    end
  end
  if isYellowVip(vipinfo) then
    getglobal("VipQQFrameContChargeBtnNormal"):SetTexUV("gztq_xfhz")
    getglobal("VipQQFrameContChargeBtnPushedBG"):SetTexUV("gztq_xfhz")
  else
    getglobal("VipQQFrameContChargeBtnNormal"):SetTexUV("gztq_xfhz02")
    getglobal("VipQQFrameContChargeBtnPushedBG"):SetTexUV("gztq_xfhz02")
  end
end

function UpdateQQVipRewards()
  local availableRewards = 0
  local alreadyTakenRewardsA = 0
  for i = 1, 7 do
    local row = getglobal("VipQQFrameContLeftPanelPartASlidingRow" .. i)
    local reward_id = vip.qqvip_daily_reward + (i - 1)
    row:SetPoint("topleft", "VipQQFrameContLeftPanelPartASlidingPlane", "topleft", 0, (i - 1) * 58)
    getglobal(row:GetName() .. "VipIcon"):SetTexUV("qq_vip")
    UpdateVipRewardItems(row, reward_id)
    local rewardstate = getVipRewardStat(reward_id)
    if vip.isQQVip and rewardstate == 1 then
      availableRewards = availableRewards + 1
      getglobal(row:GetName() .. "Bkg"):Show()
      getglobal(row:GetName() .. "CanTakeStr"):Show()
      getglobal(row:GetName() .. "CannotTakeStr"):Hide()
    else
      if rewardstate == 2 then
        alreadyTakenRewardsA = alreadyTakenRewardsA + 1
      end
      getglobal(row:GetName() .. "Bkg"):Hide()
      getglobal(row:GetName() .. "CanTakeStr"):Hide()
      if 0 < alreadyTakenRewardsA then
        getglobal(row:GetName() .. "CannotTakeStr"):Hide()
      else
        getglobal(row:GetName() .. "CannotTakeStr"):Show()
      end
    end
  end
  getglobal("VipQQFrameContLeftPanelPartB"):Hide()
  getglobal("VipQQFrameContLeftPanelPartC"):Hide()
  if 0 < availableRewards then
    getglobal("VipQQFrameContLeftPanelTakeAllBtn"):Enable()
    getglobal("VipQQFrameContLeftPanelTakeAllBtnBkg"):SetGray(false)
    getglobal("VipQQFrameContLeftPanelTakeAllBtnIcon"):SetGray(false)
    getglobal("VipQQFrameContLeftPanelTakeAllBtnText"):SetText(GetS(3708))
  else
    getglobal("VipQQFrameContLeftPanelTakeAllBtn"):Disable()
    getglobal("VipQQFrameContLeftPanelTakeAllBtnBkg"):SetGray(true)
    getglobal("VipQQFrameContLeftPanelTakeAllBtnIcon"):SetGray(true)
    if 0 < alreadyTakenRewardsA then
      getglobal("VipQQFrameContLeftPanelTakeAllBtnText"):SetText(GetS(3720))
    else
      getglobal("VipQQFrameContLeftPanelTakeAllBtnText"):SetText(GetS(3708))
    end
  end
  local row = getglobal("VipQQFrameContRightPanelPartARow1")
  local reward_id = vip.qqvip_newcomer_reward
  UpdateVipRewardItems(row, reward_id)
  local rewardstate = getVipRewardStat(reward_id)
  if vip.isQQVip and rewardstate == 1 then
    getglobal(row:GetName() .. "TakeRewardBtn"):Enable()
    getglobal(row:GetName() .. "TakeRewardBtnNormal"):SetGray(false)
    getglobal(row:GetName() .. "TakeRewardBtnText"):SetText(GetS(3710))
  else
    getglobal(row:GetName() .. "TakeRewardBtn"):Disable()
    getglobal(row:GetName() .. "TakeRewardBtnNormal"):SetGray(true)
    if rewardstate == 2 then
      getglobal(row:GetName() .. "TakeRewardBtnText"):SetText(GetS(3720))
    else
      getglobal(row:GetName() .. "TakeRewardBtnText"):SetText(GetS(3710))
    end
  end
end

function UpdateSuperQQVipRewards()
  local availableRewards = 0
  local alreadyTakenRewardsA = 0
  for i = 1, 7 do
    local row = getglobal("SuperVipQQFrameContTakeGiftPanelRightPanelPartAGiftList")
    local reward_id = vip.qqvip_daily_reward + 0
    UpdateVipRewardItems(row, reward_id)
    local rewardstate = getVipRewardStat(reward_id)
    if vip.isQQVip and rewardstate == 1 then
      availableRewards = availableRewards + 1
    elseif rewardstate == 2 then
      alreadyTakenRewardsA = alreadyTakenRewardsA + 1
    end
  end
  if 0 < availableRewards then
    getglobal("SuperVipQQFrameContTakeGiftPanelRightPanelTakeAllBtn"):Enable()
    getglobal("SuperVipQQFrameContTakeGiftPanelRightPanelTakeAllBtnNormal"):SetGray(false)
    getglobal("SuperVipQQFrameContTakeGiftPanelRightPanelTakeAllBtnText"):SetText(GetS(3028))
  else
    getglobal("SuperVipQQFrameContTakeGiftPanelRightPanelTakeAllBtn"):Disable()
    getglobal("SuperVipQQFrameContTakeGiftPanelRightPanelTakeAllBtnNormal"):SetGray(true)
    if 0 < alreadyTakenRewardsA then
      getglobal("SuperVipQQFrameContTakeGiftPanelRightPanelTakeAllBtnText"):SetText(GetS(3720))
    else
      getglobal("SuperVipQQFrameContTakeGiftPanelRightPanelTakeAllBtnText"):SetText(GetS(3028))
    end
  end
  local row = getglobal("SuperVipQQFrameContTakeGiftPanelLeftPanelPartARow1")
  local reward_id = vip.qqvip_newcomer_reward
  UpdateVipRewardItems(row, reward_id)
  local rewardstate = getVipRewardStat(reward_id)
  if vip.isQQVip and rewardstate == 1 then
    getglobal("SuperVipQQFrameContTakeGiftPanelLeftPanelTakeRewardBtn"):Enable()
    getglobal("SuperVipQQFrameContTakeGiftPanelLeftPanelTakeRewardBtnNormal"):SetGray(false)
    getglobal("SuperVipQQFrameContTakeGiftPanelLeftPanelTakeRewardBtnText"):SetText(GetS(3028))
  else
    getglobal("SuperVipQQFrameContTakeGiftPanelLeftPanelTakeRewardBtn"):Disable()
    getglobal("SuperVipQQFrameContTakeGiftPanelLeftPanelTakeRewardBtnNormal"):SetGray(true)
    if rewardstate == 2 then
      getglobal("SuperVipQQFrameContTakeGiftPanelLeftPanelTakeRewardBtnText"):SetText(GetS(3720))
    else
      getglobal("SuperVipQQFrameContTakeGiftPanelLeftPanelTakeRewardBtnText"):SetText(GetS(3028))
    end
  end
end

function VipQQFrame_OnLoad()
end

function SuperVipQQFrame_OnLoad()
  local roleview = getglobal("SuperVipQQFrameContDisplayModelRoleView")
  roleview:setCameraWidthFov(30)
  roleview:setCameraLookAt(0, 220, -1200, 0, 128, 0)
  roleview:setActorPosition(0, 50, -320)
end

function StarThreadpoolRemindOpenVip()
  local remindTime = AccountManager:getNoviceGuideStateInt("openqqvip")
  if remindTime == 0 or not AccountManager:isSameDay(remindTime, AccountManager:getSvrTime()) then
    Log("kekeke StarThreadpoolRemindOpenVip false")
    vip.isRemindOpenVip = false
  else
    Log("kekeke StarThreadpoolRemindOpenVip true")
    vip.isRemindOpenVip = true
  end
  threadpool:work(function()
    while not vip.isRemindOpenVip do
      RemindOpenVipRedTag()
      threadpool:wait(300)
    end
  end)
end

function RemindOpenVipRedTag()
  local curTime = AccountManager:getSvrTime()
  local whatDay = tonumber(os.date("%w", curTime))
  Log("kekeke StarThreadpoolRemindOpenVip whatDay:" .. whatDay)
  if whatDay == 6 then
    if vip.isQQVip then
      HideMiniLobbyQQVipBtnRedTag()
      getglobal("VipQQFrameContQQVipChargeBtnRedTag"):Hide()
    else
      Log("kekeke StarThreadpoolRemindOpenVip MiniLobbyFrameTopQQVipBtnRedTag")
      if not getglobal("VipQQFrame"):IsShown() then
        ShowMiniLobbyQQVipBtnRedTag()
      end
      getglobal("VipQQFrameContQQVipChargeBtnRedTag"):Show()
      vip.isRemindOpenVip = true
      AccountManager:setNoviceGuideStateInt("openqqvip", curTime)
    end
  end
end

function VipQQFrame_OnShow()
  SetArchiveDealMsg(false)
  getglobal("VipQQBtnTipsPC"):Hide()
  getglobal("VipQQHelpTipsMobile"):Hide()
  getglobal("VipQQFrameContChargeBtn"):Hide()
  getglobal("VipQQFrameContQQVipChargeBtn"):Hide()
  local apiId = GetClientInfo():GetAppId()
  if isQQGame() then
    getglobal("VipQQFrameContHeadTitle"):SetText(GetS(3704))
    getglobal("VipQQFrameContTips"):SetText(GetS(3700))
    getglobal("VipQQFrameContLeftPanelPartATitleText"):SetText(GetS(3705))
    getglobal("VipQQFrameContLeftPanelPartBTitleText"):SetText(GetS(3706))
    getglobal("VipQQFrameContLeftPanelPartCTitleText"):SetText(GetS(3707))
    getglobal("VipQQFrameContRightPanelPartATitleText"):SetText(GetS(3709))
    getglobal("VipQQFrameContRightPanelQQVipWebLink"):SetText(GetS(3701), 77, 112, 117)
    getglobal("VipQQFrameContLeftPanelTakeAllBtnIcon"):SetTexUV("gztq_icon02")
    getglobal("VipQQFrameContChargeBtn"):Show()
  elseif apiId == 109 then
    getglobal("VipQQFrameContHeadTitle"):SetText(GetS(4044))
    getglobal("VipQQFrameContTips"):SetText(GetS(4042))
    getglobal("VipQQFrameContLeftPanelPartATitleText"):SetText(GetS(4045))
    getglobal("VipQQFrameContLeftPanelPartBTitleText"):SetText(GetS(4046))
    getglobal("VipQQFrameContLeftPanelPartCTitleText"):SetText(GetS(4047))
    getglobal("VipQQFrameContRightPanelPartATitleText"):SetText(GetS(4048))
    getglobal("VipQQFrameContRightPanelQQVipWebLink"):SetText(GetS(4043), 77, 112, 117)
    getglobal("VipQQFrameContLeftPanelTakeAllBtnIcon"):SetTexUV("gztq_icon07")
    getglobal("VipQQFrameContChargeBtn"):Show()
  end
  UpdateVipRewards()
end

function SuperVipQQFrame_OnShow()
  SetArchiveDealMsg(false)
  local roleview = getglobal("SuperVipQQFrameContDisplayModelRoleView")
  local player = UIActorBodyManager:getSkinBody(1)
  local skinDef = RoleSkinCsv:get(1)
  if skinDef then
    local text = getglobal("SuperVipQQFrameContDisplayModelName")
    text:SetText(skinDef.Name .. GetS(3126))
  end
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    roleview:attachActorBody(player, 0, false)
  else
    player:attachUIModelView(roleview, 0, false)
  end
  player:setScale(1.2)
  roleview:playActorAnim(100100, 0)
  roleview:playEffect(1038, 0)
  getglobal("SuperVipQQFrameContHeadTitle"):SetText(GetS(1161))
  getglobal("SuperVipQQFrameContTakeGiftPanelRightPanelPartATitleText"):SetText(GetS(9054))
  getglobal("SuperVipQQFrameContTakeGiftPanelLeftPanelPartATitleText"):SetText(GetS(9051))
  getglobal("SuperVipQQFrameContTakeGiftPanelLeftPanelQQVipChargeBtn"):Show()
  UpdateVipRewards()
end

function VipQQFrame_OnHide()
  if vip.isRequestingRewardList then
    vip.isRequestingRewardList = false
    ShowLoadLoopFrame(false)
  end
  SetArchiveDealMsg(true)
  GongNengFrameVipBtnRefresh()
end

function SuperVipQQFrame_OnHide()
  if vip.isRequestingRewardList then
    vip.isRequestingRewardList = false
    ShowLoadLoopFrame(false)
  end
  local view = getglobal("SuperVipQQFrameContDisplayModelRoleView")
  view:stopEffect(1038, 0)
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    view:detachActorBody()
  else
  end
  SetArchiveDealMsg(true)
  GongNengFrameVipBtnRefresh()
end

function VipQQFrame_OnUpdate()
  if vip.isRequestingRewardList then
    vip.loadLoopFrameCountdown = vip.loadLoopFrameCountdown - arg1
    if vip.loadLoopFrameCountdown < 0 then
      vip.isRequestingRewardList = false
      ShowLoadLoopFrame(false)
      vip.loadLoopFrameCountdown = 5
    end
  end
end

function SuperVipQQFrame_OnUpdate()
  if vip.isRequestingRewardList then
    vip.loadLoopFrameCountdown = vip.loadLoopFrameCountdown - arg1
    if vip.loadLoopFrameCountdown < 0 then
      vip.isRequestingRewardList = false
      ShowLoadLoopFrame(false)
      vip.loadLoopFrameCountdown = 5
    end
  end
end

function SuperVipQQFrame_OnMouseDown()
end

function SuperVipQQFrame_OnMouseMove()
end

function VipQQFrameCloseBtn_OnClick()
  getglobal("VipQQFrame"):Hide()
end

function SuperVipQQFrameCloseBtn_OnClick()
  getglobal("SuperVipQQFrame"):Hide()
end

function VipQQHelpTipsMobile_OnClick()
  getglobal("VipQQHelpTipsMobile"):Hide()
end

function VipQQ_CanTakeAnyReward()
  local vipinfo = AccountManager:getAccountData():getVipInfo()
  if isQQGame() then
    for i = 1, 7 do
      if isBlueVip(vipinfo) and vipinfo.vipLevel == i and getVipRewardStat(vip.blue_daily_reward + (i - 1)) == 1 then
        return true
      end
    end
    if isBlueDeluxeVip(vipinfo) and getVipRewardStat(vip.bluedeluxe_daily_reward) == 1 then
      return true
    end
    if isBlueYearVip(vipinfo) and getVipRewardStat(vip.blueyear_daily_reward) == 1 then
      return true
    end
    if isBlueVip(vipinfo) and getVipRewardStat(vip.blue_newcomer_reward) == 1 then
      return true
    end
  elseif GetClientInfo():GetAppId() == 109 then
    for i = 1, 7 do
      if isYellowVip(vipinfo) and vipinfo.vipLevel == i and getVipRewardStat(vip.yellow_daily_reward + (i - 1)) == 1 then
        return true
      end
    end
    if isYellowDeluxeVip(vipinfo) and getVipRewardStat(vip.yellowdeluxe_daily_reward) == 1 then
      return true
    end
    if isYellowYearVip(vipinfo) and getVipRewardStat(vip.yellowyear_daily_reward) == 1 then
      return true
    end
    if isYellowVip(vipinfo) and getVipRewardStat(vip.yellow_newcomer_reward) == 1 then
      return true
    end
  end
  return false
end

function VipQQ_CanTakeNewComerReward()
  local vipinfo = AccountManager:getAccountData():getVipInfo()
  if isQQGame() then
    if isBlueVip(vipinfo) and getVipRewardStat(vip.blue_newcomer_reward) == 1 then
      return true
    end
  elseif GetClientInfo():GetAppId() == 109 and isYellowVip(vipinfo) and getVipRewardStat(vip.yellow_newcomer_reward) == 1 then
    return true
  end
  return false
end

function VipQQFrameLeftPanelTakeAllBtn_OnClick()
  Log("LeftPanel TakeAllBtn_OnClick")
  local vipinfo = AccountManager:getAccountData():getVipInfo()
  local total_reward_items = {}
  local apiId = GetClientInfo():GetAppId()
  if isQQGame() then
    local blueRewardList = {}
    for i = 1, 7 do
      if isBlueVip(vipinfo) and vipinfo.vipLevel == i and getVipRewardStat(vip.blue_daily_reward + (i - 1)) == 1 then
        table.insert(blueRewardList, vip.blue_daily_reward + (i - 1))
      end
    end
    if AccountManager.itemlist_can_add and not AccountManager:itemlist_can_add(blueRewardList) then
      StashIsFullTips()
      return
    end
    for i = 1, 7 do
      if isBlueVip(vipinfo) and vipinfo.vipLevel == i and getVipRewardStat(vip.blue_daily_reward + (i - 1)) == 1 and takeVipReward(vip.blue_daily_reward + (i - 1), total_reward_items) then
        StatisticsTools:gameEvent("Vip_Reward_Blue_Daily", "BlueVipLevel", tostring(vipinfo.vipLevel))
      end
    end
    if isBlueDeluxeVip(vipinfo) and getVipRewardStat(vip.bluedeluxe_daily_reward) == 1 then
      if AccountManager.itemlist_can_add and not AccountManager:itemlist_can_add({
        vip.bluedeluxe_daily_reward
      }) then
        StashIsFullTips()
        return
      end
      if takeVipReward(vip.bluedeluxe_daily_reward, total_reward_items) then
        StatisticsTools:gameEvent("Vip_Reward_BlueDeluxe_Daily")
      end
    end
    if isBlueYearVip(vipinfo) and getVipRewardStat(vip.blueyear_daily_reward) == 1 then
      if AccountManager.itemlist_can_add and not AccountManager:itemlist_can_add({
        vip.blueyear_daily_reward
      }) then
        StashIsFullTips()
        return
      end
      if takeVipReward(vip.blueyear_daily_reward, total_reward_items) then
        StatisticsTools:gameEvent("Vip_Reward_BlueYear_Daily")
      end
    end
    SetGameRewardFrameInfo(GetS(3689), total_reward_items, GetS(3688))
  elseif apiId == 109 then
    local yellowRewardList = {}
    for i = 1, 7 do
      if isYellowVip(vipinfo) and vipinfo.vipLevel == i and getVipRewardStat(vip.yellow_daily_reward + (i - 1)) == 1 then
        table.insert(yellowRewardList, vip.yellow_daily_reward + (i - 1))
      end
    end
    if AccountManager.itemlist_can_add and not AccountManager:itemlist_can_add(yellowRewardList) then
      StashIsFullTips()
      return
    end
    for i = 1, 7 do
      if isYellowVip(vipinfo) and vipinfo.vipLevel == i and getVipRewardStat(vip.yellow_daily_reward + (i - 1)) == 1 and takeVipReward(vip.yellow_daily_reward + (i - 1), total_reward_items) then
        StatisticsTools:gameEvent("Vip_Reward_Blue_Daily", "BlueVipLevel", tostring(vipinfo.vipLevel))
      end
    end
    if isYellowDeluxeVip(vipinfo) and getVipRewardStat(vip.yellowdeluxe_daily_reward) == 1 then
      if AccountManager.itemlist_can_add and not AccountManager:itemlist_can_add({
        vip.yellowdeluxe_daily_reward
      }) then
        StashIsFullTips()
        return
      end
      if takeVipReward(vip.yellowdeluxe_daily_reward, total_reward_items) then
        StatisticsTools:gameEvent("Vip_Reward_BlueDeluxe_Daily")
      end
    end
    if isYellowYearVip(vipinfo) and getVipRewardStat(vip.yellowyear_daily_reward) == 1 then
      if AccountManager.itemlist_can_add and not AccountManager:itemlist_can_add({
        vip.yellowyear_daily_reward
      }) then
        StashIsFullTips()
        return
      end
      if takeVipReward(vip.yellowyear_daily_reward, total_reward_items) then
        StatisticsTools:gameEvent("Vip_Reward_BlueYear_Daily")
      end
    end
    SetGameRewardFrameInfo(GetS(4049), total_reward_items, GetS(3688))
  elseif IsShouQChannel(apiId) then
    local vipRewardList = {}
    for i = 1, 7 do
      if vip.isQQVip and getVipRewardStat(vip.qqvip_daily_reward + (i - 1)) == 1 then
        table.insert(vipRewardList, vip.qqvip_daily_reward + (i - 1))
      end
    end
    if AccountManager.itemlist_can_add and not AccountManager:itemlist_can_add(vipRewardList) then
      StashIsFullTips()
      return
    end
    for i = 1, 7 do
      if vip.isQQVip and getVipRewardStat(vip.qqvip_daily_reward + (i - 1)) == 1 and takeVipReward(vip.qqvip_daily_reward + (i - 1), total_reward_items) then
        StatisticsTools:gameEvent("Vip_Reward_QQ_Daily")
      end
    end
    SetGameRewardFrameInfo(GetS(4049), total_reward_items, GetS(3688))
  end
  UpdateVipRewards()
end

function SuperVipQQFrameContTakeGiftPanelRightPanelTakeAllBtn_OnClick()
  Log("RightPanel TakeAllBtn_OnClick")
  local vipinfo = AccountManager:getAccountData():getVipInfo()
  local total_reward_items = {}
  local apiId = GetClientInfo():GetAppId()
  local rewardlist_ = {}
  if IsShouQChannel(apiId) then
    for i = 1, 7 do
      if vip.isQQVip and getVipRewardStat(vip.qqvip_daily_reward + (i - 1)) == 1 then
        table.insert(rewardlist_, vip.qqvip_daily_reward + (i - 1))
      end
    end
    if AccountManager.itemlist_can_add and not AccountManager:itemlist_can_add(rewardlist_) then
      StashIsFullTips()
      return
    end
    for i = 1, 7 do
      if vip.isQQVip and getVipRewardStat(vip.qqvip_daily_reward + (i - 1)) == 1 and takeVipReward(vip.qqvip_daily_reward + (i - 1), total_reward_items) then
        StatisticsTools:gameEvent("Vip_Reward_QQ_Daily")
      end
    end
    SetGameRewardFrameInfo(GetS(4049), total_reward_items, GetS(3688))
  end
  UpdateVipRewards()
end

function VipQQFrameRightPanelTakeRewardBtn_OnClick()
  Log("RightPanel TakeRewardBtn_OnClick")
  local vipinfo = AccountManager:getAccountData():getVipInfo()
  local total_reward_items = {}
  local apiId = GetClientInfo():GetAppId()
  local canTake
  if isBlueVip(vipinfo) then
    if getVipRewardStat(vip.blue_newcomer_reward) == 1 then
      if AccountManager.itemlist_can_add and not AccountManager:itemlist_can_add({
        vip.blue_newcomer_reward
      }) then
        StashIsFullTips()
        return
      end
      if takeVipReward(vip.blue_newcomer_reward, total_reward_items) then
        StatisticsTools:gameEvent("Vip_Reward_Blue_Newcomer")
      end
    end
  elseif isYellowVip(vipinfo) then
    if getVipRewardStat(vip.yellow_newcomer_reward) == 1 then
      if AccountManager.itemlist_can_add and not AccountManager:itemlist_can_add({
        vip.yellow_newcomer_reward
      }) then
        StashIsFullTips()
        return
      end
      if takeVipReward(vip.yellow_newcomer_reward, total_reward_items) then
        StatisticsTools:gameEvent("Vip_Reward_Yellow_Newcomer")
      end
    end
  elseif IsShouQChannel(apiId) and vip.isQQVip and getVipRewardStat(vip.qqvip_newcomer_reward) == 1 then
    if AccountManager.itemlist_can_add and not AccountManager:itemlist_can_add({
      vip.qqvip_newcomer_reward
    }) then
      StashIsFullTips()
      return
    end
    if takeVipReward(vip.qqvip_newcomer_reward, total_reward_items) then
      StatisticsTools:gameEvent("Vip_Reward_QQ_Newcomer")
    end
  end
  SetGameRewardFrameInfo(GetS(3689), total_reward_items, GetS(3688))
  UpdateVipRewards()
end

function SuperVipQQFrameContTakeGiftPanelLeftPanelTakeRewardBtn_OnClick()
  Log("LeftPanel TakeRewardBtn_OnClick")
  local vipinfo = AccountManager:getAccountData():getVipInfo()
  local total_reward_items = {}
  local apiId = GetClientInfo():GetAppId()
  if IsShouQChannel(apiId) and vip.isQQVip and getVipRewardStat(vip.qqvip_newcomer_reward) == 1 then
    if AccountManager.itemlist_can_add and not AccountManager:itemlist_can_add({
      vip.qqvip_newcomer_reward
    }) then
      StashIsFullTips()
      return
    end
    if takeVipReward(vip.qqvip_newcomer_reward, total_reward_items) then
      StatisticsTools:gameEvent("Vip_Reward_QQ_Newcomer")
    end
  end
  SetGameRewardFrameInfo(GetS(3689), total_reward_items, GetS(3688))
  UpdateVipRewards()
end

function VipQQFrameQuestionMarkBtn_OnClick()
  getglobal("VipQQHelpTips"):Show()
  queueEventReport("Vip_OpenVipQQHelpTips")
end

function SuperVipQQFrameQuestionMarkBtn_OnClick()
  getglobal("VipQQHelpTips"):Show()
  queueEventReport("Vip_OpenVipQQHelpTips")
end

function VipQQHelpTips_OnClick()
  getglobal("VipQQHelpTips"):Hide()
end

IsGamePause = true

function VipQQFrameChargeBtn_OnClick()
  local vipinfo = AccountManager:getAccountData():getVipInfo()
  if isQQGame() then
    if isBlueVip(vipinfo) then
      queueEventReport("Vip_BuyBlueVip_XuFei")
      if GetClientInfo():GetAppId() == 47 then
        SdkManager:BrowserShowWebpage(ClientUrl:GetUrlString("HttpMiniGameQQ", "appid=1105856612&param=openVip_0_0"))
      else
        GetClientInfo():OpenMyie("Vip_BuyBlueVip_XuFei")
      end
    else
      queueEventReport("Vip_BuyBlueVip_KaiTong")
      if GetClientInfo():GetAppId() == 47 then
        SdkManager:BrowserShowWebpage(ClientUrl:GetUrlString("HttpMiniGameQQ", "appid=1105856612&param=openVip_0_0"))
      else
        GetClientInfo():OpenMyie("Vip_BuyBlueVip_XuFei")
      end
    end
  elseif GetClientInfo():GetAppId() == 109 then
    if isYellowVip(vipinfo) then
      queueEventReport("Vip_BuyYellowVip_XuFei")
      GetClientInfo():OpenMyie("Vip_BuyYellowVip_XuFei")
    else
      queueEventReport("Vip_BuyYellowVip_KaiTong")
      GetClientInfo():OpenMyie("Vip_BuyYellowVip_XuFei")
    end
  elseif IsShouQChannel(GetClientInfo():GetAppId()) then
    getglobal("VipQQFrameContQQVipChargeBtnRedTag"):Hide()
    StarThreadWaitOpenQQVip()
  end
end

function SuperVipQQFrameContTakeGiftPanelLeftPanelQQVipChargeBtn_OnClick()
  local vipinfo = AccountManager:getAccountData():getVipInfo()
  if IsShouQChannel(GetClientInfo():GetAppId()) then
    getglobal("VipQQFrameContQQVipChargeBtnRedTag"):Hide()
    StarThreadWaitOpenQQVip()
  end
end

function StarThreadWaitOpenQQVip()
  Log("kekeke StarThreadWaitOpenQQVip")
  threadpool:work(function()
    IsGamePause = true
    SdkManager:openQQVip(1, 1)
    while IsGamePause do
      threadpool:wait(2)
    end
    local openId = GetOwnOpenId()
    Log("kekeke StarThreadWaitOpenQQVip openId:" .. openId)
    if AccountManager.mobileqq_vip_info then
      for i = 1, 10 do
        if AccountManager:mobileqq_vip_info(openId) then
          Log("kekeke mobileqq_vip_info is OK")
          if vip.isQQVip then
            ShowGameTips(GetS(1168), 3)
          else
            ShowGameTips(GetS(1167), 3)
            WWW_ma_qq_member_action(OpenId, "is_qq_member_vip", 1, OnQQVipRewardState)
          end
          vip.isQQVip = true
          break
        else
          threadpool:wait(10)
        end
      end
    end
  end)
end

function VipQQFrameQQVipWebLink_OnClick()
  if isQQGame() then
    SdkManager:BrowserShowWebpage(ClientUrl:GetUrlString("HttpMiniGameQQVip", ""))
  elseif GetClientInfo():GetAppId() == 109 then
  end
end

function queueEventReport(name)
  if vip.queuedEventReports[name] == nil then
    vip.queuedEventReports[name] = 0
  end
  vip.queuedEventReports[name] = vip.queuedEventReports[name] + 1
  Log("* queueEventReport: " .. name .. " = " .. tostring(vip.queuedEventReports[name]))
end

function forceSendEventReports()
  vip.lastReportTime = -1
  sendEventReports()
end

function sendEventReports()
  local time = os.time()
  if time - vip.lastReportTime > 120 then
    vip.lastReportTime = time
    local uin = AccountManager:getUin()
    if uin and 1000 <= uin then
      for name, value in pairs(vip.queuedEventReports) do
        local http_req_url = g_http_root .. "miniw/php_cmd?act=report&" .. http_getS1() .. "&k=" .. name .. "&v=" .. value
        ns_http.func.rpc(http_req_url)
      end
      vip.queuedEventReports = {}
    else
      Log("can not get uin=" .. (uin or "nil"))
    end
  end
end

function VipQQBtnTipsPC_OnShow()
  if IsMiniLobbyShown() then
    getglobal("VipQQBtnTipsPC"):SetPoint("topright", "MiniLobbyFrameTopQQBlueVipBtn", "center", 0, 0)
  elseif getglobal("GongNengFrame"):IsShown() then
    getglobal("VipQQBtnTipsPC"):SetPoint("topright", "GongNengFrameQQBlueVipBtn", "center", 0, 0)
  end
  if isQQGame() then
    getglobal("VipQQBtnTipsPCText0"):SetText(GetS(3711))
    getglobal("VipQQBtnTipsPCText1"):SetText(GetS(3712))
    getglobal("VipQQBtnTipsPCText2"):SetText(GetS(3713))
    getglobal("VipQQBtnTipsPCText3"):SetText(GetS(3714))
    getglobal("VipQQBtnTipsPCText4"):SetText(GetS(3715))
  elseif GetClientInfo():GetAppId() == 109 then
    getglobal("VipQQBtnTipsPCText0"):SetText(GetS(4041))
    getglobal("VipQQBtnTipsPCText1"):SetText(GetS(4050))
    getglobal("VipQQBtnTipsPCText2"):SetText(GetS(4051))
    getglobal("VipQQBtnTipsPCText3"):SetText(GetS(4052))
    getglobal("VipQQBtnTipsPCText4"):SetText(GetS(4053))
  end
end

function VipQQBtnTipsMobile_OnShow()
  if IsMiniLobbyShown() then
    LayoutMiniLobbyQQTips()
  elseif getglobal("GongNengFrame"):IsShown() then
    getglobal("VipQQHelpTipsMobileCont"):SetPoint("topright", "GongNengFrameQQBlueVipBtn", "center", 0, 0)
  end
  if isQQGame() then
    getglobal("VipQQHelpTipsMobileContText0"):SetText(GetS(3711))
    getglobal("VipQQHelpTipsMobileContText1"):SetText(GetS(3712))
    getglobal("VipQQHelpTipsMobileContText2"):SetText(GetS(3713))
    getglobal("VipQQHelpTipsMobileContText3"):SetText(GetS(3714))
    getglobal("VipQQHelpTipsMobileContText4"):SetText(GetS(3715))
  elseif GetClientInfo():GetAppId() == 109 then
    getglobal("VipQQHelpTipsMobileContText0"):SetText(GetS(4041))
    getglobal("VipQQHelpTipsMobileContText1"):SetText(GetS(4050))
    getglobal("VipQQHelpTipsMobileContText2"):SetText(GetS(4051))
    getglobal("VipQQHelpTipsMobileContText3"):SetText(GetS(4052))
    getglobal("VipQQHelpTipsMobileContText4"):SetText(GetS(4053))
  end
end
