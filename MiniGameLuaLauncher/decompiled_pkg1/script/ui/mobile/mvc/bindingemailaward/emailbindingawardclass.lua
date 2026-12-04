EmailBindingAwardClass = {
  maid = 666666,
  IsAutoAward = true,
  isFirstEnter = true,
  IsShow = true,
  enterBindFaceBookFlag = false,
  maConfigs = nil
}

function EmailBindingAwardClass:SetMaConfig(config)
  self.maConfigs = config
end

function EmailBindingAwardClass:SetIsShow(isShow)
  self.IsShow = isShow
end

function EmailBindingAwardClass:UpdateEmailBindingRedTag()
  local function checkRedCondition()
    local configs = EmailBindingAwardClass.maConfigs and EmailBindingAwardClass.maConfigs.red_spot_conditions or nil
    
    if configs then
      if check_apiid_ver_conditions(configs) then
        if configs.register_day then
          if EmailBindingAwardCheckCondition6(configs.register_day) then
            return true
          else
            return false
          end
        end
        return true
      else
        return false
      end
    end
    return true
  end
  
  local red = getglobal("MiniLobbyFrameBottomBindEmailRewardRedTag")
  if EmailBindingAwardGetBottomRedState() == 1 then
    if checkRedCondition() then
      red:Show()
    else
      red:Hide()
    end
  else
    red:Hide()
  end
end

function ShowEmailBindingAwardFrame(isCheck, callback)
  if gIsSingleGame then
    return
  end
  MiniLog("ShowEmailBindingAwardFrame")
  if not IsOverseasVer() and not isAbroadEvn() then
    return
  end
  local maInfo = EmailBindingAwardClass.maConfigs
  DebugV2LobbyLog("maInfo is ", maInfo)
  if not maInfo then
    return
  end
  EmailBindingAwardClass.CallBack = callback
  if (maInfo and maInfo.task_conditions and maInfo.task_conditions.binded_email == 1 or maInfo.task_conditions.binded_facebook == 1) and maInfo then
    ns_ma.reward_map[EmailBindingAwardClass.maid] = copy_table(maInfo.gift)
    if EmailBindingAwardFrameIsShow() ~= 1 then
      local param = {}
      param.disableOperateUI = true
      GetInst("UIManager"):Open("EmailBindingAward", param)
      if ClientCurGame and ClientCurGame:isInGame() then
        ClientCurGame:setOperateUI(true)
      end
    end
    GetInst("UIManager"):GetCtrl("EmailBindingAward").define.ActivityCfg = maInfo
    GetInst("UIManager"):GetCtrl("EmailBindingAward"):Refresh()
    EmailBindingAwardClass.isFirstEnter = false
    EmailBindingAwardClass:UpdateEmailBindingRedTag()
  end
end

function HideEmailBindingAwardFrame()
  if getglobal("EmailBindingAward"):IsShown() then
    GetInst("UIManager"):Close("EmailBindingAward")
  end
  if ClientCurGame and ClientCurGame:isInGame() then
    ClientCurGame:setOperateUI(false)
  end
  if EmailBindingAwardClass.CallBack and (1 == AccountManager:hasBindedEmail() or 1 == AccountManager:hasBindedFacebook()) then
    EmailBindingAwardClass.CallBack()
  end
  EmailBindingAwardClass.CallBack = nil
end

function EmailBindingAwardFrameIsShow()
  local isShow
  if getglobal("EmailBindingAward"):IsShown() then
    isShow = 1
  end
  return isShow
end

function EmailBindingAwardGetBindingState()
  local result = -2
  if AccountManager.hasBindedEmail and AccountManager:hasBindedEmail() == 1 then
    result = 1
  end
  if AccountManager.hasBindedFacebook and AccountManager:hasBindedFacebook() == 1 then
    if result == 1 then
      result = 3
    else
      result = 2
    end
  end
  return result
end

function EmailBindingAwardGetAwardState()
  local result = -2
  local rewardList = ns_ma.reward_list[EmailBindingAwardClass.maid]
  if rewardList and rewardList.stat then
    print("EmailBindingAward rewardlist exists 666666 state: ", rewardList.stat)
    if rewardList.stat == 1 then
      result = 4
    elseif rewardList.stat == 2 then
      result = 5
    end
  else
    print("EmailBindingAward rewardlist no 666666")
    local bindedState = EmailBindingAwardGetBindingState()
    if bindedState == 1 or bindedState == 2 or bindedState == 3 then
      result = 6
    end
  end
  return result
end

function EmailBindingAwardGetBottomRedState()
  local state = 0
  local config = IDGetAllMarketActivity(EmailBindingAwardClass.maid)
  if config and config.red_spot and config.red_spot == 1 and (EmailBindingAwardGetBindingState() == -2 or EmailBindingAwardGetAwardState() == 4 or EmailBindingAwardGetAwardState() == 6) and EmailBindingAwardClass.isFirstEnter == true then
    state = 1
  end
  return state
end

function EmailBindingAwardReportBindedResult(typee, result, errCode)
  if typee == 2 and EmailBindingAwardClass.enterBindFaceBookFlag == false then
    return
  end
  if result == 1 then
    standReportEvent("9999", "MINI_HOMEPAGE_ACCSAFE_1", "Success", "success", {standby1 = typee})
  else
    standReportEvent("9999", "MINI_HOMEPAGE_ACCSAFE_1", "Failed", "failed", {standby1 = typee, standby2 = errCode})
  end
end
