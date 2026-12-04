local MergeAccountMgr = Class("MergeAccountMgr")
local instance
EMergeAccountUIType = {
  MergeAccountMain = "MergeAccountMain",
  MergeResetPassword = "MergeResetPassword",
  MergeRecoverAccount = "MergeRecoverAccount",
  MergeBindAccount = "MergeBindAccount",
  MergeEmailAthOfPwd = "MergeEmailAthOfPwd",
  MergeMobileBinding = "MergeMobileBinding",
  MergeEmailBinding = "MergeEmailBinding",
  MergeUnbindTips = "MergeUnbindTips",
  MergeSetPwdTips = "MergeSetPwdTips"
}

function MergeAccountMgr:GetInst()
  if instance == nil then
    instance = ClassList.MergeAccountMgr.instance()
    instance:InitMergeAccountUIInfo()
  end
  return instance
end

function MergeAccountMgr:InitMergeAccountUIInfo()
  DebugMergePrint("[InitMergeAccountUIInfo]")
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/c_login"
  })
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/c_accountmgr"
  })
  self.uiMapper = {
    MergeAccountMain = {
      ResName = "main_accountmgr",
      UIName = "MiniUIMergeAccountMain"
    },
    MergeResetPassword = {
      ResName = "main_resetpassword",
      UIName = "MiniUIMergeResetPassword"
    },
    MergeRecoverAccount = {
      ResName = "main_accountreturn",
      UIName = "MiniUIMergeRecoverAccount"
    },
    MergeBindAccount = {
      ResName = "main_accountbind",
      UIName = "MiniUIMergeBindAccount"
    },
    MergeEmailAthOfPwd = {
      ResName = "main_email_verify",
      UIName = "MiniUIMergeEmailAthOfPwd"
    },
    MergeMobileBinding = {
      ResName = "main_mobile_bind",
      UIName = "MiniUIMergeMobileBinding"
    },
    MergeEmailBinding = {
      ResName = "main_email_bind",
      UIName = "MiniUIMergeEmailBinding"
    },
    MergeUnbindTips = {
      ResName = "main_mobile_bind_tips",
      UIName = "MiniUIMergeUnbindTips"
    },
    MergeSetPwdTips = {
      ResName = "main_setsuccess",
      UIName = "MiniUIMergeSetPwdTips"
    }
  }
  self.is_in_game = false
  self.cur_open_ui_dict = {}
end

function MergeAccountMgr:OpenAccountMain()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/c_login"
  })
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/c_accountmgr"
  })
  self:OpenMergeAccountUI(EMergeAccountUIType.MergeAccountMain)
end

function MergeAccountMgr:GetMergeAccountUIInfo(name)
  if self.uiMapper[name] then
    return self.uiMapper[name]
  end
  return nil
end

function MergeAccountMgr:SetLoginUIInfo(name, info)
  self.uiMapper[name] = info
end

function MergeAccountMgr:GetMergeAccountUI(name)
  local uiInfo = self:GetMergeAccountUIInfo(name)
  if uiInfo then
    local uiName = uiInfo.UIName
    local ui = GetInst("MiniUIManager"):GetUI(uiName)
    return ui
  end
  return nil
end

function MergeAccountMgr:OpenMergeAccountUI(name, param)
  local uiInfo = self:GetMergeAccountUIInfo(name)
  print("[MergeAccountMgr:OpenMergeAccountUI]uiInfo=", uiInfo)
  if uiInfo then
    GetInst("MiniUIManager"):OpenUI(uiInfo.ResName, uiInfo.ResPath or "miniui/miniworld/accountmgr", uiInfo.UIName, param)
    local ui = self:GetMergeAccountUI(uiInfo.UIName)
    self.cur_open_ui_dict[name] = ui
    return true
  end
  return false
end

function MergeAccountMgr:RefreshMergeAccountBinding()
  local uiInfo = self:GetMergeAccountUIInfo(EMergeAccountUIType.MergeBindAccount)
  if not uiInfo then
    return
  end
  DebugMergePrint("\229\136\183\230\150\176\231\187\145\229\174\154\233\161\181\233\157\162 uiInfo=", uiInfo)
  if GetInst("MiniUIManager"):IsShown(uiInfo.UIName) then
    DebugMergePrint("\231\187\145\229\174\154\233\161\181\233\157\162\229\183\178\230\152\190\231\164\186")
    local merge_service = LoginManager:GetMergeService()
    local binding_dict = merge_service:GetAccountBindingDict()
    local ui = self:GetMergeAccountUI(EMergeAccountUIType.MergeBindAccount)
    local merge_service = LoginManager:GetMergeService()
    if merge_service then
      ui:displayBinding(binding_dict)
    end
    DebugMergePrint("\231\187\145\229\174\154\233\161\181\233\157\162\229\183\178\229\136\183\230\150\176")
  else
    DebugMergePrint("\231\187\145\229\174\154\233\161\181\233\157\162\230\156\170\230\152\190\231\164\186")
  end
end

function MergeAccountMgr:OnBindAccountSuccess(isBind, bindType)
  if bindType == EBindAccountType.Email then
    self:CloseMergeUI(EMergeAccountUIType.MergeEmailBinding)
  elseif bindType == EBindAccountType.Mobile then
    self:CloseMergeUI(EMergeAccountUIType.MergeMobileBinding)
  elseif bindType == EBindAccountType.Google then
  elseif bindType == EBindAccountType.FaceBook then
  end
  if not isBind then
    self.cache_need_clear_bind_type = bindType
  else
    self.cache_need_clear_bind_type = nil
  end
end

function MergeAccountMgr:OnConfirmEmailResetPwdResult(isSuccess, code, ret)
  if not isSuccess then
    return
  end
  local ui = self:GetMergeAccountUI(EMergeAccountUIType.MergeEmailAthOfPwd)
  local param = {}
  param.keep = true
  if ui then
    param.cur_bind_email = ui.model:getEmail()
    param.is_in_game = self:IsInGame()
  end
  self:CloseMergeUI(EMergeAccountUIType.MergeEmailAthOfPwd)
  local merge_service = LoginManager:GetMergeService()
  if merge_service then
    local account_bindings = merge_service:GetAccountBindingDict()
    if account_bindings and account_bindings[EBindAccountType.Email] then
      param.cur_bind_email = account_bindings[EBindAccountType.Email].detail
    end
  end
  DebugMergePrint("\230\137\147\229\188\128\233\135\141\231\189\174\229\175\134\231\160\129\233\161\181\233\157\162 param=", param)
  self:OpenMergeAccountUI(EMergeAccountUIType.MergeResetPassword, param)
end

function MergeAccountMgr:OnMergeResetPasswordResult(isSuccess, code, ret)
  DebugMergePrint("[OnMergeResetPasswordResult]\232\174\190\231\189\174\229\175\134\231\160\129\230\136\144\229\138\159")
  if not isSuccess then
    return
  end
  local uiInfo = self:GetMergeAccountUIInfo(EMergeAccountUIType.MergeResetPassword)
  if not uiInfo then
    DebugMergePrint("[OnMergeResetPasswordResult]uiInfo is nil")
    return
  end
  local is_shown = GetInst("MiniUIManager"):IsShown(uiInfo.UIName)
  if not is_shown then
    DebugMergePrint("[OnMergeResetPasswordResult]ui is not shown")
    return
  end
  local ui = self:GetMergeAccountUI(EMergeAccountUIType.MergeResetPassword)
  if not ui then
    DebugMergePrint("[OnMergeResetPasswordResult]ui is null")
    return
  end
  local param = {}
  param.keep = true
  param.cur_bind_email = ui.model:getBindEmail() or ""
  param.uin = getShortUin(AccountManager:getUin())
  param.password = ui.model:getPassword()
  param.is_in_game = self:IsInGame()
  self:OpenMergeAccountUI(EMergeAccountUIType.MergeSetPwdTips, param)
  self:CloseMergeUI(EMergeAccountUIType.MergeResetPassword)
end

function MergeAccountMgr:OnSafeEmailAthResult(ret, type)
  local uiInfo = self:GetMergeAccountUIInfo(EMergeAccountUIType.MergeBindAccount)
  if uiInfo and GetInst("MiniUIManager"):IsShown(uiInfo.UIName) then
    local ui = self:GetMergeAccountUI(EMergeAccountUIType.MergeBindAccount)
    ui:updateDisplay()
  end
  if ret and type == 3 then
    local merge_service = LoginManager:GetMergeService()
    if merge_service then
      local account_info = merge_service:GetAccountInfo()
      DebugMergePrint("OnSafeEmailAthResult account_info=", account_info)
    end
  end
end

function MergeAccountMgr:OnSendVerCodeResult(isSuccess, code, ret)
  local mobileUI = LoginManager:GetLoginUI(LoginManager.ELoginUIType.Mobile_Login)
  if mobileUI then
    mobileUI:onSendIdentifyCode(isSuccess, ret)
  end
  local uiInfo = self:GetMergeAccountUIInfo(EMergeAccountUIType.MergeMobileBinding)
  if uiInfo and GetInst("MiniUIManager"):IsShown(uiInfo.UIName) then
    local ui = self:GetMergeAccountUI(EMergeAccountUIType.MergeMobileBinding)
    ui:onSendIdentifyCode(isSuccess, ret)
  end
  local uiInfo = self:GetMergeAccountUIInfo(EMergeAccountUIType.MergeEmailBinding)
  if uiInfo and GetInst("MiniUIManager"):IsShown(uiInfo.UIName) then
    local ui = self:GetMergeAccountUI(EMergeAccountUIType.MergeEmailBinding)
    ui:onSendIdentifyCode(isSuccess, ret)
  end
  local uiInfo = self:GetMergeAccountUIInfo(EMergeAccountUIType.MergeEmailAthOfPwd)
  if uiInfo and GetInst("MiniUIManager"):IsShown(uiInfo.UIName) then
    local ui = self:GetMergeAccountUI(EMergeAccountUIType.MergeEmailAthOfPwd)
    ui:onSendIdentifyCode(isSuccess, ret)
  end
end

function MergeAccountMgr:IsInGame()
  return self.is_in_game
end

function MergeAccountMgr:SetInGame(ret)
  DebugMergePrint("[MergeAccountMgr:SetInGame]ret=", ret)
  self.is_in_game = ret
end

function MergeAccountMgr:ClearData()
  DebugMergePrint("[MergeAccountMgr:ClearData]")
  if self.cur_open_ui_dict then
    for k, v in pairs(self.cur_open_ui_dict) do
      DebugMergePrint("uiType=", k, ",ui=", v)
      self:CloseMergeUI(k)
    end
  end
  self.cur_open_ui_dict = {}
  self:SetInGame(false)
  self:CloseSafeEmailAthCDTimer()
end

function MergeAccountMgr:ClearAccountRecord(uin)
  self.cache_need_clear_uin = -1
  local bindType = self.cache_need_clear_bind_type
  if bindType then
    local merge_service = LoginManager:GetMergeService()
    local current = merge_service:GetCurrent()
    if current.authinfo and current.authinfo.accountType then
      local accountType = current.authinfo.accountType
      DebugMergePrint("[ClearAccountRecord] uin=", uin, ",accountType=", accountType)
      if accountType == LoginManager.EAccountType.Merge or accountType == LoginManager.EAccountType.MiniUin then
        DebugMergePrint("\232\180\166\229\143\183+\229\175\134\231\160\129\231\153\187\229\189\149\231\154\132\231\148\168\230\136\183\230\151\160\233\156\128\230\184\133\231\144\134")
        self.cache_need_clear_bind_type = nil
        return
      end
    end
    local binding_dict = merge_service:GetAccountBindingDict()
    if not binding_dict[bindType] then
      LoginManager:ClearRecordByUin(uin)
      DebugMergePrint("\233\156\128\232\166\129\229\142\187\233\153\164\231\153\187\229\189\149\233\161\181\232\180\166\229\143\183 uin=", uin)
      AccountManager:del_uin_history(uin)
      AccountManager:del_uin_history(getShortUin(uin))
      AccountManager:del_uin_history(getLongUin(uin))
      local history = AccountManager:load_from_file("history")
      DebugMergePrint("\229\189\147\229\137\141\229\173\152\229\130\168\229\142\134\229\143\178\232\180\166\229\143\183 history=", history)
    end
  end
  self.cache_need_clear_bind_type = nil
end

function MergeAccountMgr:CloseMergeUI(name)
  local ui = self:GetMergeAccountUI(name)
  if ui and ui.clearSelf then
    ui:clearSelf()
  end
  local uiInfo
  uiInfo = self:GetMergeAccountUIInfo(name)
  if uiInfo and GetInst("MiniUIManager"):IsShown(uiInfo.UIName) then
    LoginManager:ClearReturnEvent()
    GetInst("MiniUIManager"):CloseUI(uiInfo.UIName)
  end
  self.cur_open_ui_dict[name] = nil
end

function MergeAccountMgr:SaveMergeAccount2File(uin, bindNickName, password)
  local uin = uin or AccountManager:getUin()
  local nickName = bindNickName or AccountManager:getNickName() or ""
  local digital_pw = GetS(3073)
  DebugMergePrint("SaveMergeAccount2File: Password = " .. password)
  if GetClientInfo():isPC() then
    local prefix = GetClientInfo():GetPCDesktopDir()
    if prefix then
      local fileName = "MiniPassword"
      local title = nickName .. GetS(9167)
      local path = prefix .. "/" .. fileName .. ".txt"
      local content = title .. "\n" .. GetS(4484) .. ": " .. uin .. "\n" .. digital_pw .. ": " .. password .. "\n"
      DebugMergePrint("path = " .. path .. ", content = " .. content)
      local ff = io.open(path, "w+")
      if ff then
        DebugMergePrint("OK")
        ff:write(content)
        ff:close()
        MessageBox(4, GetS(9165))
      end
    end
    local save_profile_dir = GetClientInfo():getDataDir() .. "data/account"
    if save_profile_dir then
      local fileName = "micro_account"
      local content = uin .. "\n"
      local path = save_profile_dir .. "/" .. fileName .. ".txt"
      DebugMergePrint("path = " .. path .. ", content = " .. content)
      local mf = io.open(path, "a")
      if mf then
        DebugMergePrint("----OK----")
        mf:write(content)
        mf:close()
      end
    end
  elseif not MINIW__CheckHasPermission(DevicePermission_WriteExternalStorage) then
    local title = nickName .. GetS(9167)
    local content = title .. "\n" .. GetS(4484) .. ": " .. uin .. "\n" .. digital_pw .. ": " .. password .. "\n"
    GetClientInfo():clickCopy(content)
    ShowGameTips(GetTextByID(50626, "\229\183\178\228\191\157\229\173\152\229\136\176\229\137\170\232\180\180\230\157\191"))
  else
    SetSnapshottypeValue(100)
    SnapshotForShare:requestSaveSnapshot()
  end
end

function MergeAccountMgr:GetSafeEmailAthTime()
  return self.safe_email_ath_cdtime
end

function MergeAccountMgr:DoSafeEmailAthTimer()
  if self.safe_email_ath_cdtime <= 0 then
    self.safe_email_ath_cdtime = 60
  end
  local time = self.safe_email_ath_cdtime
  self.safe_email_ath_timer_id = threadpool:timer(self.safe_email_ath_cdtime, 1, function()
    time = time - 1
    self.safe_email_ath_cdtime = time
    if time <= 0 then
      self:CloseSafeEmailAthCDTimer(true)
    end
  end, nil)
end

function MergeAccountMgr:CloseSafeEmailAthCDTimer()
  if not self.safe_email_ath_timer_id then
    self.safe_email_ath_timer_id = 0
  end
  if self.safe_email_ath_timer_id > 0 then
    threadpool:kick(self.safe_email_ath_timer_id)
    self.safe_email_ath_timer_id = 0
  end
  self.safe_email_ath_cdtime = 0
end
