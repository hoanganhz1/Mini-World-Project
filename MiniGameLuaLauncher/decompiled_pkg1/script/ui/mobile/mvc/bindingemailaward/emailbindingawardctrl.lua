local EmailBindingAwardCtrl = Class("EmailBindingAwardCtrl", ClassList.UIBaseCtrl)

function EmailBindingAwardCtrl:Create(param)
  return ClassList.EmailBindingAwardCtrl.new(param)
end

function EmailBindingAwardCtrl:Init(param)
  self.define.ActivityCfg = nil
end

function EmailBindingAwardCtrl:Start()
end

function EmailBindingAwardCtrl:Refresh()
  self.view:Refresh()
  self:ShowCreateUserName()
end

function EmailBindingAwardCtrl:CheckBtnClicked()
  local bindingState = EmailBindingAwardGetBindingState()
  local awardState = EmailBindingAwardGetAwardState()
  if awardState == 4 then
    local rewardList = ns_ma.reward_list[EmailBindingAwardClass.maid]
    if rewardList and rewardList.stat and rewardList.stat == 1 then
      ActivityMainCtrl:RequestWelfareRewardData()
      MAFRewardsGet(EmailBindingAwardClass.maid, IDGetAllMarketActivity(EmailBindingAwardClass.maid))
      HideEmailBindingAwardFrame()
      if EmailBindingAwardClass then
        EmailBindingAwardClass:UpdateEmailBindingRedTag()
      end
      local ctrl = GetMainV2LobbyCtrl()
      if ctrl and ctrl.activityBarCtrl then
        ctrl.activityBarCtrl:onUpdateEmailBinding()
      end
    end
    self.view.bindingCheckBtn:Hide()
    standReportEvent("9999", "MINI_HOMEPAGE_ACCSAFE_1", "Link", "click")
  elseif awardState == 6 then
    if AccountManager.getOldBindedReward then
      local code, msg = AccountManager:getOldBindedReward(AccountManager:getUin() or 0)
      if code == ErrorCode.OK then
        ActivityMainCtrl:RequestWelfareRewardData()
        MAFRewardsGet(EmailBindingAwardClass.maid, IDGetAllMarketActivity(EmailBindingAwardClass.maid))
      end
      print("EmailBindingAwardCtrl:getOldBindedReward ", code)
    end
    HideEmailBindingAwardFrame()
    if EmailBindingAwardClass then
      EmailBindingAwardClass:UpdateEmailBindingRedTag()
    end
    local ctrl = GetMainV2LobbyCtrl()
    if ctrl then
      ctrl.activityBarCtrl:onUpdateEmailBinding()
      return
    end
    self.view.bindingCheckBtn:Hide()
    standReportEvent("9999", "MINI_HOMEPAGE_ACCSAFE_1", "Link", "click")
  elseif bindingState == 3 or bindingState == 1 then
  else
    local emailEdit = self.view.FunEmailStrEdit
    local emailAddr = emailEdit:GetText()
    if emailEdit.IsCoderEditMethod and emailEdit:IsCoderEditMethod() then
      emailAddr = emailEdit:GetPassWord()
    end
    if CheckEmailValid(emailAddr) then
      local vcEdit = self.view.FunCodeEdit
      local vc = vcEdit:GetText()
      if vcEdit.IsCoderEditMethod and vcEdit:IsCoderEditMethod() then
        vc = vcEdit:GetPassWord()
      end
      if CheckVCValid(vc) then
        local code = AccountManager:bind_email_new(emailAddr, vc)
        if code == ErrorCode.OK then
          HideEmailBindingAwardFrame()
          ShowGameTips(GetS(3428), 3)
          EmailBindingAwardReportBindedResult(1, 1)
        elseif t_ErrorCodeToString then
          ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
          EmailBindingAwardReportBindedResult(1, 2, code)
        else
          ShowGameTips(GetS(3421), 3)
          EmailBindingAwardReportBindedResult(1, 2, 2)
        end
      else
        ShowGameTips(GetS(3421), 3)
        EmailBindingAwardReportBindedResult(1, 2, 2)
      end
      self.view:Refresh()
      if EmailBindingAwardClass then
        EmailBindingAwardClass:UpdateEmailBindingRedTag()
        local ctrl = GetMainV2LobbyCtrl()
        if ctrl then
          ctrl.activityBarCtrl:onUpdateEmailBinding()
          return
        end
      end
    else
      ShowGameTips(GetS(3420), 3)
      EmailBindingAwardReportBindedResult(1, 2, 3)
    end
  end
  if AccountManager.data_update then
    AccountManager:data_update()
  end
end

function EmailBindingAwardCtrl:ToEmailBindingBtnClicked()
  HideEmailBindingAwardFrame()
  OpenNewAlertPhoneBindPanel("Email", "Bind")
end

function EmailBindingAwardCtrl:IdentityNameAuthFrameNameEdit_OnTabPressed()
  SetCurEditBox("EmailBindingAwardFunCertificateEdit")
end

function EmailBindingAwardCtrl:IdentityNameAuthCertificateEdit_OnTabPressed()
  SetCurEditBox("EmailBindingAwardFunNameEdit")
end

function EmailBindingAwardCtrl:SendCodeBtnClicked()
  local bindingState = EmailBindingAwardGetBindingState()
  if bindingState == 3 or bindingState == 1 then
  else
    local emailEdit = self.view.FunEmailStrEdit
    local emailAddr = emailEdit:GetText()
    if emailEdit.IsCoderEditMethod and emailEdit:IsCoderEditMethod() then
      emailAddr = emailEdit:GetPassWord()
    end
    if CheckEmailValid(emailAddr) then
      local result = AccountManager:change_email_send_verify_code_bind_new(emailAddr)
      if result == ErrorCode.OK then
        self.view.FunSendCodeBtn:Disable()
        self.view.FunSendCodeBtnNor:SetGray(true)
        ShowGameTips(GetS(3431), 3)
        self:CoolTimeUpdate()
      else
        ShowGameTips(GetS(t_ErrorCodeToString[result]), 3)
      end
    else
      ShowGameTips(GetS(3420), 3)
    end
  end
end

function EmailBindingAwardCtrl:ShowCreateUserName()
  local uName = AccountManager:getUserName()
  if uName then
    self.view.ExplainUnameBtn:Hide()
  else
    self.view.ExplainUnameBtn:Show()
  end
end

function EmailBindingAwardCtrl:CoolTimeUpdate()
  local time = 60
  threadpool:work(function()
    while 0 < time do
      time = time - 1
      self.view.FunSendCodeBtnName:SetText(GetS(3430) .. "(" .. time .. ")")
      threadpool:wait(1)
    end
    self.view.FunSendCodeBtnName:SetText(GetS(3430))
    self.view.FunSendCodeBtn:Enable()
    self.view.FunSendCodeBtnNor:SetGray(false)
  end)
end

function EmailBindingAwardCtrl:EmailBindingAwardEmailEdit_OnTabPressed()
  SetCurEditBox("EmailBindingAwardFunCodeEdit")
end

function EmailBindingAwardCtrl:EmailBindingAwardCertificateEdit_OnTabPressed()
  SetCurEditBox("EmailBindingAwardFunPhoneNumEdit")
end

function EmailBindingAwardCtrl:SelectedBindingEmailClicked()
  if AccountManager.hasBindedEmail and AccountManager:hasBindedEmail() == 1 then
    self.view.bindingSelectPanel:Show()
    self.view.bindingEmailPanel:Hide()
    local awardState = EmailBindingAwardGetAwardState()
    if EmailBindingAwardGetAwardState() ~= 4 and EmailBindingAwardGetAwardState() ~= 6 then
      self.view.bindingCheckBtn:Hide()
    end
    ShowGameTips(GetS(3416), 3)
  else
    self.view.bindingSelectPanel:Hide()
    self.view.bindingEmailPanel:Show()
    self.view.bindingCheckBtn:Show()
    self.view.bindingCheckBtnTxt:SetText(GetS(3423))
    self.view.FunEmailStrEdit:SetText("")
    self.view.FunEmailStrEdit:enableEdit(true)
    standReportEvent("9999", "MINI_HOMEPAGE_ACCSAFE_1", "Mail", "click")
  end
end

function EmailBindingAwardCtrl:SelectedBindingFaceBookClicked()
  if AccountManager.hasBindedFacebook and AccountManager:hasBindedFacebook() == 1 then
    ShowGameTips(GetS(3416), 3)
  elseif GetClientInfo():getApiId() == 303 or GetClientInfo():getApiId() == 310 or GetClientInfo():getApiId() == 346 then
    ConstructorFacebookAccountInfo(1)
    SdkManager:sdkAccountBinding(1)
    HideEmailBindingAwardFrame()
    EmailBindingAwardClass.enterBindFaceBookFlag = true
    standReportEvent("9999", "MINI_HOMEPAGE_ACCSAFE_1", "Facebook", "click")
  end
end

function EmailBindingAwardCtrl:createUserNameClick()
  getglobal("EmailBindingAward"):Hide()
  GetInst("MiniUIManager"):OpenUI("main_create_user_name", "miniui/miniworld/AccountMgr_new", "MiniUICreateUnameAutoGen", {
    showType = "emailBindingAward"
  })
  GetInst("MiniUIManager"):CloseUI("MiniUIAccountAutoGen")
end

function EmailBindingAwardCtrl:switchSelectOrInputItem()
  if self.view.bindingEmailPanel:IsShown() then
    self.view.bindingEmailPanel:Hide()
    self.view.bindingSelectPanel:Show()
    self.view.bindingCheckBtn:Hide()
  end
end
