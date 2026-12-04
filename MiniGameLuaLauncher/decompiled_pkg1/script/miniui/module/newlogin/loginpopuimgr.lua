local LoginPopUIMgr = Class("LoginPopUIMgr")
local instance
_G.LoginPopUIMgr = nil
local ReturnEventList = {}
LoginPopUIMgr.ReturnEventName = {
  AccountManager = "MiniUIAccount",
  PasswdManager = "MiniUIPaswdManage",
  BindInfo = "MiniUIAccountBind",
  AccountSafe = "MiniUIAccountSecurity",
  RetrieveAccount = "MiniUIRetrieveAccount",
  ModifyPaswd = "MiniUIModifyPassword",
  cancellation = "MiniUIAccountCancellation",
  Login = "MiniUILogin",
  AccountLogin = "MiniUIAccountLogin"
}
LoginPopUIMgr.FuiFileName = {
  MiniUIAccount = "main_account_management",
  MiniUIPaswdManage = "main_password_manager",
  MiniUIAccountBind = "main_binding_information",
  MiniUIAccountSecurity = "main_account_security",
  MiniUIRetrieveAccount = "main_retrieving_account",
  MiniUIModifyPassword = "main_change_password",
  MiniUIAccountCancellation = "main_account_cancellation",
  MiniUILogin = "main_register",
  MiniUIAccountLogin = "main_account_login"
}

function LoginPopUIMgr:GetInst()
  if not _G.LoginPopUIMgr or not instance then
    instance = ClassList.LoginPopUIMgr.instance()
    _G.LoginPopUIMgr = instance
  end
  return _G.LoginPopUIMgr
end

function LoginPopUIMgr:PushReturnEvent(panelName, param)
  table.insert(ReturnEventList, 1, {panelName = panelName, param = param})
end

function LoginPopUIMgr:ClearReturnEvent()
  ReturnEventList = {}
end

function LoginPopUIMgr:PopEventHandle()
  if ReturnEventList[1] then
    local event = ReturnEventList[1]
    table.remove(ReturnEventList, 1)
    self:ShowEventHandlePanel(event)
  end
end

function LoginPopUIMgr:OpenAccountManager()
end

function LoginPopUIMgr:ShowEventHandlePanel(event)
  if not event or not next(event) then
    return
  end
  local panelName = event.panelName
  local param = event.param or {}
  local fgui = LoginPopUIMgr.FuiFileName[panelName]
  if panelName and fgui then
    GetInst("MiniUIManager"):OpenUI(fgui, "miniui/miniworld/AccountMgr_new", panelName .. "AutoGen", param)
  end
end

LoginPopUIMgr:GetInst()
