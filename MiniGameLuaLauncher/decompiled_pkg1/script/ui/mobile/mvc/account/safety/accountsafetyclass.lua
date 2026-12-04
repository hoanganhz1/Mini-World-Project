AccountSafetyUIManage = {
  CheckType = 1,
  SwitchLastClickTime = 0,
  SwitchClickInterval = 5
}
LoginSafetyCheck = {
  State = {
    Show = 0,
    Succeed = 1,
    Failure = 2,
    Hide = 3
  }
}
AccountSafetyManage = {}

function AccountSafetyManage:RemoveMobileBinding(mobile, vc)
  return AccountManager:requestUnBindingMobile(mobile, vc)
end

function AccountSafetyManage:RemoveEmailBinding(email, vc)
  return AccountManager:requestUnBindingEmail(email, vc)
end

function AccountSafetyManage:GetBindingPhone()
  local phone = AccountManager.account and AccountManager.account.Account and AccountManager.account.Account.Phone or 0
  return phone
end

function AccountSafetyManage:GetBindPhoneState()
  return AccountManager:hasBindedPhone() or 0
end

function AccountSafetyManage:GetBindingEmail()
  local phone = AccountManager.account and AccountManager.account.Account and AccountManager.account.Account.Email or 0
  return phone
end

function AccountSafetyManage:GetBindEmailState()
  return AccountManager:hasBindedEmail() or 0
end

AccountSafetyCheck = {
  FunType = {
    MAP_SHARE = 1,
    FRIEND_CHAR = 2,
    GROUPS_CHAR = 3,
    INMAP_CHAR = 4,
    MAP_COMMENT = 5,
    DYNAMIC_PUBLISH = 6,
    DYNAMIC_COMMENT = 7,
    MAP_RECOMMEND = 8,
    MOOD_PUBLISH = 9,
    RENTSEV_NOTICE = 10,
    AR_PIC_UPLOAD = 11,
    RENTSEV_NAME = 12,
    RENTSEV_MEMO = 13,
    DEVELOP_EDITBOX = 14
  },
  CheckFun = {
    IDENTITY_AUTH = 1,
    BINDED_PHONE = 2,
    PHONE_VERIFY_CODE = 3
  },
  SwitchState = false,
  VCCheckState = 0
}

function AccountSafetyCheck:IsOpenCertificationCheck()
end

function AccountSafetyCheck:GetSwitchState()
  AccountSafetyCheck.SwitchState = false
  if AccountManager.getloginsafeverify then
    AccountSafetyCheck.SwitchState = AccountManager:getloginsafeverify()
  end
  return AccountSafetyCheck.SwitchState
end

function AccountSafetyCheck:SetSwitchState(state)
  local code, state = AccountManager:setloginsafeverify(state)
  if code == 0 then
    AccountSafetyCheck.SwitchState = state
    return true
  end
  return false
end

function AccountSafetyCheck:AutonymCheckState()
  local idcard_info = AccountManager:idcard_info()
  if idcard_info then
    if AccountManager:realname_state() == 1 then
      return true
    end
  else
    if GetClientInfo():isPC() and GetClientInfo():getAudit() ~= 2 then
      return true
    else
    end
  end
  return false
end

function AccountSafetyCheck:MiniAutonymCheckState()
  local idcard_info = AccountManager:idcard_info()
  if AccountManager:realname_state() == 1 then
    return true, idcard_info.age or 0
  end
  return false
end

function AccountSafetyCheck:GetIdCardType()
  local idcard_info = AccountManager:idcard_info()
  if AccountManager:realname_state() == 1 then
    return idcard_info.idcardtype or 0
  end
  return 0
end

function AccountSafetyCheck:GetAuthTime()
  local idcard_info = AccountManager:idcard_info()
  if AccountManager:realname_state() == 1 then
    return idcard_info.authtime or 0
  end
  return 0
end

function AccountSafetyCheck:GetVCCheckState()
  return self.VCCheckState
end

function AccountSafetyCheck:ShowSafetyBindCheck()
  if IsOverseasVer() or isAbroadEvn() then
    if 0 == AccountSafetyManage:GetBindEmailState() then
      if NewAccountSwitchCfg and NewAccountSwitchCfg:IsOpen() then
        NewAccountManager:NotifyEvent(NewAccountManager.DLG_ACCOUNT_BF, {
          type = NewAccountHelper.ACCOUNT_TAG_EMAIL,
          feature = NewAccountHelper.FEATURE_NORMAL,
          subFeature = NewAccountHelper.FEATURE_SUB_BIND
        })
      elseif _G.IsEnableNewAccountSystem and IsEnableNewAccountSystem() then
        GetInst("MiniUIManager"):OpenUI("main_mailbox_verification", "miniui/miniworld/AccountMgr_new", "MiniUIAccountVerifyAutoGen", {ShowType = "bind"})
      else
        AccountFrameBindingEmailAcountBtn_OnClick()
      end
      return false
    end
  elseif 0 == AccountSafetyManage:GetBindPhoneState() then
    ShowPhtoneBindingAwardFrame(false)
    return false
  end
  return true
end

function AccountSafetyCheck:CheckFunSwitch(vctype, cfun)
  local state = true
  if IsOverseasVer() or isAbroadEvn() then
    state = false
  end
  local nscnfig = ns_version.safety_funcheck
  if nscnfig then
    local vcswitch = {
      [self.FunType.MAP_SHARE] = nscnfig.map_share,
      [self.FunType.FRIEND_CHAR] = nscnfig.friend_chat,
      [self.FunType.GROUPS_CHAR] = nscnfig.groups_chat,
      [self.FunType.INMAP_CHAR] = nscnfig.in_map_chat,
      [self.FunType.MAP_COMMENT] = nscnfig.map_comment,
      [self.FunType.DYNAMIC_PUBLISH] = nscnfig.posting,
      [self.FunType.DYNAMIC_COMMENT] = nscnfig.posting_comment,
      [self.FunType.MAP_RECOMMEND] = nscnfig.map_recommend,
      [self.FunType.MOOD_PUBLISH] = nscnfig.mood_publish,
      [self.FunType.RENTSEV_NOTICE] = nscnfig.rent_notice,
      [self.FunType.AR_PIC_UPLOAD] = nscnfig.custom_skin,
      [self.FunType.RENTSEV_NAME] = nscnfig.rent_name,
      [self.FunType.RENTSEV_MEMO] = nscnfig.rent_memo,
      [self.FunType.DEVELOP_EDITBOX] = nscnfig.in_map_chat
    }
    local cfswitch = {
      [self.CheckFun.IDENTITY_AUTH] = "card",
      [self.CheckFun.BINDED_PHONE] = "mobile",
      [self.CheckFun.PHONE_VERIFY_CODE] = "mobile"
    }
    if vcswitch[vctype] then
      for i = 1, #vcswitch[vctype] do
        local config = vcswitch[vctype][i]
        local st = check_apiid_ver_conditions(config, true)
        print("AccountSafetyCheck:CheckFunSwitch", st, config)
        if st then
          if config.flags and string.find("," .. config.flags .. ",", "," .. cfswitch[cfun] .. ",") then
            state = true
          else
            state = false
          end
          print("AccountSafetyCheck:CheckFunSwitch2", state)
          break
        end
      end
    end
  end
  return state
end

function AccountSafetyCheck:FunCheck(vctype, callback, isNotShowBox)
  print("AccountSafetyCheck:FunCheck", vctype, callback)
  if (false == AccountSafetyCheck:MiniAutonymCheckState() or g_enum_comm.identityauth.idtype.idcard ~= AccountSafetyCheck:GetIdCardType() and 0 ~= AccountSafetyCheck:GetIdCardType()) and self:CheckFunSwitch(vctype, self.CheckFun.IDENTITY_AUTH) then
    if isNotShowBox == true then
      return false
    end
    print("AccountSafetyCheck:FunCheck1")
    standReportEvent("9904", "MINI_REALNAME_ADS_D", "TextPopup", "view")
    standReportEvent("9904", "MINI_REALNAME_ADS_D", "Authorized", "view")
    standReportEvent("9904", "MINI_REALNAME_ADS_D", "Cancel", "view")
    MessageBox(40, GetS(22036), function(btn)
      local adsType = RealNameFunc and RealNameFunc.isShowIdentityNameAuth and RealNameFunc:isShowIdentityNameAuth(8)
      if btn == "left" then
        standReportEvent("9904", "MINI_REALNAME_ADS_D", "Authorized", "click")
        if adsType then
          ShowIdentityNameAuthFrame(true, nil, false, callback, nil, adsType, true)
        else
          ShowIdentityNameAuthFrame(true, nil, false, callback)
        end
      else
        standReportEvent("9904", "MINI_REALNAME_ADS_D", "Authorized", "click")
      end
      IdentityNameAuthClass:IdentityNameAuthStatistics(3, {
        playSelect = btn == "left" and 1 or 2
      })
    end)
    IdentityNameAuthClass:SPSceneByASCFunType(vctype)
    return false
  elseif 1 ~= AccountManager:hasBindedPhone() and self:CheckFunSwitch(vctype, self.CheckFun.BINDED_PHONE) then
    if isNotShowBox == true then
      return false
    end
    print("AccountSafetyCheck:FunCheck2")
    MessageBox(39, GetS(3639) .. "#r#n#r#n#c01C210" .. GetS(10643), function(btn)
      if btn == "left" then
        ShowPhtoneBindingAwardFrame(false, callback)
      end
    end)
    return false
  elseif 1 == AccountManager:hasBindedPhone() and AccountManager.get_uploadmap_flag and AccountManager:get_uploadmap_flag() and self:CheckFunSwitch(vctype, self.CheckFun.PHONE_VERIFY_CODE) then
    if isNotShowBox == true then
      return false
    end
    print("AccountSafetyCheck:FunCheck3")
    MessageBox(41, GetS(3639) .. "#r#n#r#n#c01C210" .. GetS(10644), function(btn)
      if btn == "left" then
        PhoneVerifyCodeCheckFrame(callback)
      end
    end)
    return false
  end
  return true
end
