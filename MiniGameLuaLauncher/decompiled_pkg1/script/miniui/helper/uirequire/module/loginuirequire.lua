local LoginUIRequire = Class("LoginUIRequire")

function LoginUIRequire:Init()
end

function LoginUIRequire:GetStartUpRequires()
  local list = {
    "miniui/module/login/LoginCfgMgr.lua",
    "miniui/module/login/LoginManager.lua",
    "miniui/module/login/LoginService.lua",
    "miniui/module/newLogin/LoginPopUIMgr.lua",
    "miniui/module/NewAccountManager/NewAccountBase.lua",
    "miniui/module/NewAccountManager/NewAccountHelper.lua",
    "miniui/module/NewAccountManager/NewAccountSwitchCfg.lua",
    "miniui/module/NewAccountManager/NewAccountService.lua",
    "miniui/module/NewAccountManager/NewAccountManager.lua",
    "miniui/module/login/merge/MergeLoginService.lua",
    "miniui/module/login/merge/platform/BaseMergeSDKAdapter.lua",
    "miniui/module/login/merge/platform/AndroidMergeSDKIns.lua",
    "miniui/module/login/merge/platform/AppleMergeSDKIns.lua",
    "miniui/module/login/merge/platform/PCMergeSDKIns.lua",
    "miniui/module/accountmgr/merge/MergeAccountMgr.lua",
    "miniui/module/login/LoginUploadMgr.lua"
  }
  return list
end

function LoginUIRequire:GetStartLoadingRequires()
  local list = {
    "miniui/module/main_guard/MainGuardManager.lua"
  }
  return list
end

function LoginUIRequire:GetEnterLobbyRequires()
  return nil
end

function LoginUIRequire:GetMapLoadingRequires()
  return nil
end

function LoginUIRequire:GetUIModuleRequires()
  local list = {
    MiniUILogin = "miniui/module/newLogin/login",
    MiniUIAccountLogin = "miniui/module/newLogin/login",
    MiniUILoginTips = "miniui/module/newLogin/tips",
    MiniUICreateUname = "miniui/module/newLogin/uname",
    main_guard = "miniui/module/main_guard",
    main_guard_rules = "miniui/module/main_guard_rules",
    CreateRoleAge = "miniui/module/createroleAge",
    MiniUIAccountManage = "miniui/module/AccountManage",
    MiniUISetPassword = "miniui/module/SetPassword",
    MiniUIAccount = "miniui/module/newLogin/account",
    MiniUIAccountBind = "miniui/module/newLogin/bind",
    MiniUIAccountVerify = "miniui/module/newLogin/verify",
    MiniUIPaswdManage = "miniui/module/newLogin/password",
    MiniUIAccountSecurity = "miniui/module/newLogin/security",
    MiniUIRetrieveAccount = "miniui/module/newLogin/RetrieveAccount",
    MiniUIModifyPassword = "miniui/module/newLogin/password",
    MiniUILoginResult = "miniui/module/newLogin/uname",
    MiniUIRegisterResult = "miniui/module/newLogin/uname",
    MiniUIAccountCancellation = "miniui/module/newLogin/cancellation"
  }
  return list
end

function LoginUIRequire:GetUIModuleExtraRequires()
  local list = {
    CreateRoleWithSkinMain = {
      "miniui/module/createrole_v2/CreateRoleWithSkinModel.lua",
      "miniui/module/createrole_v2/CreateRoleWithSkinView.lua",
      "miniui/module/createrole_v2/CreateRoleWithSkinMain.lua"
    },
    MiniUIHomepageMain = {
      "miniui/module/login/homepage/MiniUIHomepageMain.lua",
      "miniui/module/login/homepage/MiniUIHomepageModel.lua",
      "miniui/module/login/homepage/MiniUIHomepageView.lua"
    },
    MiniUIActivateAccountMain = {
      "miniui/module/login/activate/MiniUIActivateAccountMain.lua",
      "miniui/module/login/activate/MiniUIActivateAccountModel.lua",
      "miniui/module/login/activate/MiniUIActivateAccountView.lua"
    },
    MiniUIAgreementMain = {
      "miniui/module/login/agreement/MiniUIAgreementMain.lua",
      "miniui/module/login/agreement/MiniUIAgreementModel.lua",
      "miniui/module/login/agreement/MiniUIAgreementView.lua"
    },
    MiniUIChannelMain = {
      "miniui/module/login/channel/MiniUIChannelMain.lua",
      "miniui/module/login/channel/MiniUIChannelModel.lua",
      "miniui/module/login/channel/MiniUIChannelView.lua"
    },
    MiniUIMobileMain = {
      "miniui/module/login/mobile/MiniUIMobileMain.lua",
      "miniui/module/login/mobile/MiniUIMobileModel.lua",
      "miniui/module/login/mobile/MiniUIMobileView.lua"
    },
    MiniUIPwdLoginMain = {
      "miniui/module/login/pwd/MiniUIPwdLoginMain.lua",
      "miniui/module/login/pwd/MiniUIPwdLoginModel.lua",
      "miniui/module/login/pwd/MiniUIPwdLoginView.lua"
    },
    MiniUIUpgradeMain = {
      "miniui/module/login/upgrade/MiniUIUpgradeMain.lua",
      "miniui/module/login/upgrade/MiniUIUpgradeModel.lua",
      "miniui/module/login/upgrade/MiniUIUpgradeView.lua"
    },
    MiniUIConfirmMain = {
      "miniui/module/login/confirm/MiniUIConfirmMain.lua",
      "miniui/module/login/confirm/MiniUIConfirmModel.lua",
      "miniui/module/login/confirm/MiniUIConfirmView.lua"
    },
    MiniUITipsMain = {
      "miniui/module/login/tips/MiniUITipsMain.lua",
      "miniui/module/login/tips/MiniUITipsModel.lua",
      "miniui/module/login/tips/MiniUITipsView.lua"
    },
    MiniUIMobileBindMain = {
      "miniui/module/login/bind/MiniUIMobileBindMain.lua",
      "miniui/module/login/bind/MiniUIMobileBindModel.lua",
      "miniui/module/login/bind/MiniUIMobileBindView.lua"
    },
    MiniUIChannelBindMain = {
      "miniui/module/login/LoginSwitchCfg.lua",
      "miniui/module/login/LoginChannelBindMgr.lua",
      "miniui/module/login/channelBind/MiniUIChannelBindMain.lua",
      "miniui/module/login/channelBind/MiniUIChannelBindModel.lua",
      "miniui/module/login/channelBind/MiniUIChannelBindView.lua"
    },
    MiniUIMobileQuickMain = {
      "miniui/module/login/LoginSwitchCfg.lua",
      "miniui/module/login/LoginChannelBindMgr.lua",
      "miniui/module/login/mobileQuick/MiniUIMobileQuickMain.lua",
      "miniui/module/login/mobileQuick/MiniUIMobileQuickModel.lua",
      "miniui/module/login/mobileQuick/MiniUIMobileQuickView.lua"
    },
    MiniUINewAccountBFMain = {
      "miniui/module/NewAccountManager/NewAccountBF/MiniUINewAccountBFMain.lua",
      "miniui/module/NewAccountManager/NewAccountBF/MiniUINewAccountBFModel.lua",
      "miniui/module/NewAccountManager/NewAccountBF/MiniUINewAccountBFView.lua"
    },
    MiniUINewAccountBindSelMain = {
      "miniui/module/NewAccountManager/NewAccountBindSel/MiniUINewAccountBindSelMain.lua",
      "miniui/module/NewAccountManager/NewAccountBindSel/MiniUINewAccountBindSelModel.lua",
      "miniui/module/NewAccountManager/NewAccountBindSel/MiniUINewAccountBindSelView.lua"
    },
    MiniUINewAccountFindSelMain = {
      "miniui/module/NewAccountManager/NewAccountFindSel/MiniUINewAccountFindSelMain.lua",
      "miniui/module/NewAccountManager/NewAccountFindSel/MiniUINewAccountFindSelModel.lua",
      "miniui/module/NewAccountManager/NewAccountFindSel/MiniUINewAccountFindSelView.lua"
    },
    MiniUINewAccountLoginMoreMain = {
      "miniui/module/NewAccountManager/NewAccountLoginMore/MiniUINewAccountLoginMoreMain.lua",
      "miniui/module/NewAccountManager/NewAccountLoginMore/MiniUINewAccountLoginMoreModel.lua",
      "miniui/module/NewAccountManager/NewAccountLoginMore/MiniUINewAccountLoginMoreView.lua"
    },
    MiniUINewAccountLoginOffMain = {
      "miniui/module/NewAccountManager/NewAccountLoginOff/MiniUINewAccountLoginOffMain.lua",
      "miniui/module/NewAccountManager/NewAccountLoginOff/MiniUINewAccountLoginOffModel.lua",
      "miniui/module/NewAccountManager/NewAccountLoginOff/MiniUINewAccountLoginOffView.lua"
    },
    MiniUINewAccountLoginSwitchMain = {
      "miniui/module/NewAccountManager/NewAccountLoginSwitch/MiniUINewAccountLoginSwitchMain.lua",
      "miniui/module/NewAccountManager/NewAccountLoginSwitch/MiniUINewAccountLoginSwitchModel.lua",
      "miniui/module/NewAccountManager/NewAccountLoginSwitch/MiniUINewAccountLoginSwitchView.lua"
    },
    MiniUINewAccountMain = {
      "miniui/module/NewAccountManager/NewAccountMain/MiniUINewAccountMain.lua",
      "miniui/module/NewAccountManager/NewAccountMain/MiniUINewAccountModel.lua",
      "miniui/module/NewAccountManager/NewAccountMain/MiniUINewAccountView.lua"
    },
    MiniUINewAccountPWMain = {
      "miniui/module/NewAccountManager/NewAccountPW/MiniUINewAccountPWMain.lua",
      "miniui/module/NewAccountManager/NewAccountPW/MiniUINewAccountPWModel.lua",
      "miniui/module/NewAccountManager/NewAccountPW/MiniUINewAccountPWView.lua"
    },
    MiniUINewAccountPWSucMain = {
      "miniui/module/NewAccountManager/NewAccountPWSuc/MiniUINewAccountPWSucMain.lua",
      "miniui/module/NewAccountManager/NewAccountPWSuc/MiniUINewAccountPWSucModel.lua",
      "miniui/module/NewAccountManager/NewAccountPWSuc/MiniUINewAccountPWSucView.lua"
    },
    MiniUINewAccountSafeMain = {
      "miniui/module/NewAccountManager/NewAccountSafe/MiniUINewAccountSafeMain.lua",
      "miniui/module/NewAccountManager/NewAccountSafe/MiniUINewAccountSafeModel.lua",
      "miniui/module/NewAccountManager/NewAccountSafe/MiniUINewAccountSafeView.lua"
    },
    MiniUINewAccountTipsMain = {
      "miniui/module/NewAccountManager/NewAccountTips/MiniUINewAccountTipsMain.lua",
      "miniui/module/NewAccountManager/NewAccountTips/MiniUINewAccountTipsModel.lua",
      "miniui/module/NewAccountManager/NewAccountTips/MiniUINewAccountTipsView.lua"
    },
    MiniUINewAccountVerifyMain = {
      "miniui/module/NewAccountManager/NewAccountVerify/MiniUINewAccountVerifyMain.lua",
      "miniui/module/NewAccountManager/NewAccountVerify/MiniUINewAccountVerifyModel.lua",
      "miniui/module/NewAccountManager/NewAccountVerify/MiniUINewAccountVerifyView.lua"
    },
    MiniUINewAccountVerifySelMain = {
      "miniui/module/NewAccountManager/NewAccountVerifySel/MiniUINewAccountVerifySelMain.lua",
      "miniui/module/NewAccountManager/NewAccountVerifySel/MiniUINewAccountVerifySelModel.lua",
      "miniui/module/NewAccountManager/NewAccountVerifySel/MiniUINewAccountVerifySelView.lua"
    },
    MiniUIMergeRegister = {
      "miniui/module/login/merge/register/MiniUIMergeRegister.lua",
      "miniui/module/login/merge/register/MiniUIMergeRegisterModel.lua",
      "miniui/module/login/merge/register/MiniUIMergeRegisterView.lua"
    },
    MiniUIMergeChannel = {
      "miniui/module/login/merge/channel/MiniUIMergeChannel.lua",
      "miniui/module/login/merge/channel/MiniUIMergeChannelModel.lua",
      "miniui/module/login/merge/channel/MiniUIMergeChannelView.lua"
    },
    MiniUIMergeMobile = {
      "miniui/module/login/merge/mobile/MiniUIMergeMobile.lua",
      "miniui/module/login/merge/mobile/MiniUIMergeMobileModel.lua",
      "miniui/module/login/merge/mobile/MiniUIMergeMobileView.lua"
    },
    MiniUIMergePwdLogin = {
      "miniui/module/login/merge/pwd/MiniUIMergePwdLogin.lua",
      "miniui/module/login/merge/pwd/MiniUIMergePwdLoginModel.lua",
      "miniui/module/login/merge/pwd/MiniUIMergePwdLoginView.lua"
    },
    GoogleAgreementMain = {
      "miniui/module/login/agreement_v2/GoogleAgreementMain.lua",
      "miniui/module/login/agreement_v2/GoogleAgreementModel.lua",
      "miniui/module/login/agreement_v2/GoogleAgreementView.lua"
    },
    MiniUIMergeAccountMain = {
      "miniui/module/accountmgr/merge/MiniUIMergeAccountMain.lua",
      "miniui/module/accountmgr/merge/MiniUIMergeAccountMainModel.lua",
      "miniui/module/accountmgr/merge/MiniUIMergeAccountMainView.lua"
    },
    MiniUIMergeBindAccount = {
      "miniui/module/accountmgr/merge/bindaccount/MiniUIMergeBindAccount.lua",
      "miniui/module/accountmgr/merge/bindaccount/MiniUIMergeBindAccountModel.lua",
      "miniui/module/accountmgr/merge/bindaccount/MiniUIMergeBindAccountView.lua"
    },
    MiniUIMergeUnbindTips = {
      "miniui/module/accountmgr/merge/bindaccount/MiniUIMergeUnbindTips.lua",
      "miniui/module/accountmgr/merge/bindaccount/MiniUIMergeUnbindTipsModel.lua",
      "miniui/module/accountmgr/merge/bindaccount/MiniUIMergeUnbindTipsView.lua"
    },
    MiniUIMergeMobileBinding = {
      "miniui/module/accountmgr/merge/bindaccount/mobile/MiniUIMergeMobileBinding.lua",
      "miniui/module/accountmgr/merge/bindaccount/mobile/MiniUIMergeMobileBindingModel.lua",
      "miniui/module/accountmgr/merge/bindaccount/mobile/MiniUIMergeMobileBindingView.lua"
    },
    MiniUIMergeEmailBinding = {
      "miniui/module/accountmgr/merge/bindaccount/email/MiniUIMergeEmailBinding.lua",
      "miniui/module/accountmgr/merge/bindaccount/email/MiniUIMergeEmailBindingModel.lua",
      "miniui/module/accountmgr/merge/bindaccount/email/MiniUIMergeEmailBindingView.lua"
    },
    MiniUIMergeEmailAthOfPwd = {
      "miniui/module/accountmgr/merge/authentication/MiniUIMergeEmailAthOfPwd.lua",
      "miniui/module/accountmgr/merge/authentication/MiniUIMergeEmailAthOfPwdModel.lua",
      "miniui/module/accountmgr/merge/authentication/MiniUIMergeEmailAthOfPwdView.lua"
    },
    MiniUIMergeResetPassword = {
      "miniui/module/accountmgr/merge/resetpassword/MiniUIMergeResetPassword.lua",
      "miniui/module/accountmgr/merge/resetpassword/MiniUIMergeResetPasswordModel.lua",
      "miniui/module/accountmgr/merge/resetpassword/MiniUIMergeResetPasswordView.lua"
    },
    MiniUIMergeSetPwdTips = {
      "miniui/module/accountmgr/merge/resetpassword/MiniUIMergeSetPwdTips.lua",
      "miniui/module/accountmgr/merge/resetpassword/MiniUIMergeSetPwdTipsModel.lua",
      "miniui/module/accountmgr/merge/resetpassword/MiniUIMergeSetPwdTipsView.lua"
    }
  }
  return list
end
