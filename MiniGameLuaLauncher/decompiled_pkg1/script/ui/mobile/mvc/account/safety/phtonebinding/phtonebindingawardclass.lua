PhtoneBindingAwardClass = {
  maid = 88881111,
  IsAutoAward = false,
  AdultAge = 18,
  IsShow = true
}

function PhtoneBindingAwardClass:SetIsShow(isShow)
  self.IsShow = isShow
end

function PhtoneBindingAwardClass:UpdatePhtoneBindingRedTag()
  local AccountSetBtn = getglobal("SetMenuFrameAccountSetBtnRedTag")
  local SecuritySetBtn = getglobal("AccountSecuritySettingsBtnRedTag")
  local BindingBtn = getglobal("SecuritySettingContentBindingMobileBtnRedTag")
  local citem = getglobal("SecuritySettingContentItem")
  local pecbin = getglobal("PlayerExhibitionCenterRoleInfoPhoneBindingIcon")
  AccountSetBtn:Hide()
  SecuritySetBtn:Hide()
  BindingBtn:Hide()
  citem:Hide()
  pecbin:Hide()
  do return end
  local hasBindedPhone = AccountManager:hasBindedPhone()
  print("PhtoneBindingAwardClass:UpdatePhtoneBindingRedTag1", hasBindedPhone)
  if hasBindedPhone == 1 then
    SetButRed:Hide()
    AccountSetBtn:Hide()
    SecuritySetBtn:Hide()
    BindingBtn:Hide()
    return
  end
  if IsOverseasVer() or isAbroadEvn() then
    pecbin:Hide()
    citem:Hide()
    return
  end
  local oldTiem = getkv("PhtoneBindingRedHintTime")
  print("PhtoneBindingAwardClass:UpdatePhtoneBindingRedTag2", oldTiem)
  if not oldTiem or type(oldTiem) ~= "number" or oldTiem < 0 then
    oldTiem = 0
  end
  print("PhtoneBindingAwardClass:UpdatePhtoneBindingRedTag3", oldTiem)
  local time = os.time()
  if 2592000 <= time - oldTiem then
    SetButRed:Show()
    AccountSetBtn:Show()
    SecuritySetBtn:Show()
    BindingBtn:Show()
  else
    SetButRed:Hide()
    AccountSetBtn:Hide()
    SecuritySetBtn:Hide()
    BindingBtn:Hide()
  end
  pecbin:Show()
  citem:Hide()
end

function ShowPhtoneBindingAwardFrame(isCheck, callback)
  if gIsSingleGame then
    return
  end
  print("ShowPhtoneBindingAwardFrame")
  do return end
  local hasBindedPhone = AccountManager:hasBindedPhone()
  if hasBindedPhone == 1 then
    return
  end
  PhtoneBindingAwardClass.IsAutoAward = false
  threadpool:work(function()
    local maInfo = IDGetAllMarketActivity(PhtoneBindingAwardClass.maid)
    if isCheck ~= false and maInfo and (not check_apiid_ver_conditions(maInfo) or not check_apiid_ver_conditions(maInfo.conditions, true)) then
      return
    end
    PhtoneBindingAwardClass.CallBack = callback
    if maInfo and maInfo.isNew == 0 then
      if maInfo then
        ns_ma.reward_map[PhtoneBindingAwardClass.maid] = copy_table(maInfo.gift)
        PhtoneBindingAwardClass.IsAutoAward = true
        if PhtoneBindingAwardFrameIsShow() ~= 1 then
          local param = {}
          param.disableOperateUI = true
          GetInst("UIManager"):Open("PhtoneBindingAward", param)
          if ClientCurGame and ClientCurGame:isInGame() then
            ClientCurGame:setOperateUI(true)
          end
        end
        GetInst("UIManager"):GetCtrl("PhtoneBindingAward").define.ActivityCfg = maInfo
        GetInst("UIManager"):GetCtrl("PhtoneBindingAward"):Refresh()
        if getglobal("AccountLoginFrame"):IsShown() then
          AccountLoginFrameCloseBtn_OnClick()
        end
      else
        OpenNewAlertPhoneBindPanel("Phone", "Bind")
      end
    else
      OpenNewAlertPhoneBindPanel("Phone", "Bind")
    end
  end)
end

function HidePhtoneBindingAwardFrame()
  if getglobal("PhtoneBindingAward"):IsShown() then
    GetInst("UIManager"):Close("PhtoneBindingAward")
  elseif getglobal("BindingPhoneEmailFrame"):IsShown() then
    getglobal("BindingPhoneEmailFrame"):Hide()
  end
  if ClientCurGame and ClientCurGame:isInGame() then
    ClientCurGame:setOperateUI(false)
  end
  if PhtoneBindingAwardClass.CallBack and 1 == AccountManager:hasBindedPhone() then
    PhtoneBindingAwardClass.CallBack()
  end
  PhtoneBindingAwardClass.CallBack = nil
end

function PhtoneBindingAwardFrameIsShow()
  local isShow
  if getglobal("PhtoneBindingAward"):IsShown() then
    isShow = 1
  elseif getglobal("BindingPhoneEmailFrame"):IsShown() then
    isShow = 2
  end
  return isShow
end
