local MiniUIAccountCtrl = Class("MiniUIAccountCtrl", ClassList.UIBaseCtrl)
local INPUT_TYPE = {
  UNAME = 1,
  PASWD = 2,
  CONFIRMPASWD = 3
}
local PASSWD_TYPE = {
  NONE = 0,
  VERIFY = 1,
  SET = 2
}
local setUnameResultInfo

function MiniUIAccountCtrl:Create(param)
  return ClassList[self.className].new(param)
end

function MiniUIAccountCtrl:Init(param)
  self.super.Init(self, param)
  self.define.ShowType = {
    LoginAccountManage = "LoginAccountManage",
    MinilobbyAccountManage = "MinilobbyAccountManage",
    EmailBindingAward = "EmailBindingAward"
  }
  self.passwdType = PASSWD_TYPE.NONE
end

function MiniUIAccountCtrl:RegisterUIEvents()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  self.listenKeyList = {
    btn_close = {
      obj = self.view.widgets.btn_close
    },
    btn_setUname = {
      obj = self.view.widgets.btn_setUname
    },
    btn_safe = {
      obj = self.view.widgets.btn_safe
    },
    btn_bindInfomation = {
      obj = self.view.widgets.btn_bindInfomation
    },
    btn_switch = {
      obj = self.view.widgets.btn_switch
    },
    btn_password = {
      obj = self.view.widgets.btn_password
    }
  }
  self.listenKeyList.btn_close.value = MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_close, UIEventType_Click, self.OnBtnCloseClick, self)
  self.listenKeyList.btn_setUname.value = MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_setUname, UIEventType_Click, self.OnBtnSetUnameClick, self)
  self.listenKeyList.btn_safe.value = MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_safe, UIEventType_Click, self.OnBtnSafeClick, self)
  self.listenKeyList.btn_bindInfomation.value = MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_bindInfomation, UIEventType_Click, self.OnBtnBindInfomationClick, self)
  self.listenKeyList.btn_switch.value = MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_switch, UIEventType_Click, self.OnBtnSwitchClick, self)
  self.listenKeyList.btn_password.value = MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_password, UIEventType_Click, self.OnBtnPasswordClick, self)
end

function MiniUIAccountCtrl:OnBtnSetUnameClick()
  local function callback_agree()
    GetInst("MiniUIManager"):OpenUI("main_create_user_name", "miniui/miniworld/AccountMgr_new", "MiniUICreateUnameAutoGen")
    
    GetInst("MiniUIManager"):CloseUI("MiniUIAccountAutoGen")
    local incommingParam = self.model:GetOriginalIncomingParam() or {}
    LoginPopUIMgr:PushReturnEvent(LoginPopUIMgr.ReturnEventName.AccountManager, incommingParam)
  end
  
  ShowCustomLoginTips(GetS(55486), GetS(55483), GetS(9217), nil, callback_agree, nil, false, true)
end

function MiniUIAccountCtrl:OnShow()
  local showType = self.model:GetShowType()
  self:ShowUI(showType)
  self.view:OnShow()
  self.view.widgets.txt_title:setText(GetS(35557))
  self:SetMiniAccount()
end

function MiniUIAccountCtrl:ShowUI(showType)
  self.view:ShowAccountManageUIPlane(showType, AccountManager:isBindAccount())
  standReportEvent("10000", "ACCOUNT_MANAGEMENT_POPUP", "-", "view")
  standReportEvent("10000", "ACCOUNT_MANAGEMENT_POPUP", "Close", "view")
end

function MiniUIAccountCtrl:UpdateUI()
  local showType = self.model:GetShowType()
  print("MiniUIAccountCtrl UpdateUI showType ,isBindAccount = ", showType, AccountManager:isBindAccount())
  self.view:ShowAccountManageUIPlane(showType, AccountManager:isBindAccount())
  self:SetMiniUname()
end

function MiniUIAccountCtrl:Refresh()
  local showType = self.model:GetShowType()
  self:ShowUI(showType)
  self:SetMiniAccount()
  self:SetMiniUname()
  g_open_accountmanagerui_source = 0
  if IsUIFrameShown("LoginScreenFrame") then
    g_open_accountmanagerui_source = 3
  else
    g_open_accountmanagerui_source = 1
  end
  print("=======MiniUIAccountCtrl:Refresh g_open_accountmanagerui_source======", g_open_accountmanagerui_source)
end

function MiniUIAccountCtrl:SetMiniUname()
  local uname = AccountManager:getUserName()
  if uname and uname ~= "" then
    self.view.widgets.txt_uname:setText(uname)
    self.view.widgets.txt_unameTitle:setText(GetS(55479))
    self.view.widgets.txt_uname:setVisible(true)
    self.view.widgets.txt_unameTitle:setVisible(true)
    self.view.widgets.txt_uname:getGroup():setVisible(true)
  else
    self.view.widgets.txt_uname:getGroup():setVisible(false)
  end
end

function MiniUIAccountCtrl:SetMiniAccount()
  local Uin = AccountManager:getDisplayUin() or 0
  local current = AccountManager:load_from_file("current")
  currentUin = current and current.Uin or 0
  if IsUIFrameShown("LoginScreenFrame") then
    if current then
      Uin = current.Uin or Uin
    end
  else
    Uin = Uin or current and current.Uin
  end
  if Uin == 0 then
    self.view.widgets.txt_uin:setVisible(false)
  else
    Uin = getShortUin(Uin)
    self.view.widgets.txt_uin:setText(Uin)
    self.view.widgets.txt_uinTips:setText(GetS(32127) .. "\239\188\154")
    self.view.widgets.txt_uin:setVisible(true)
  end
end

function MiniUIAccountCtrl:OnBtnPasswordClick()
  GetInst("MiniUIManager"):CloseUI("MiniUIAccountAutoGen")
  GetInst("MiniUIManager"):OpenUI("main_password_manager", "miniui/miniworld/AccountMgr_new", "MiniUIPaswdManageAutoGen")
  local incommingParam = self.model:GetOriginalIncomingParam() or {}
  LoginPopUIMgr:PushReturnEvent(LoginPopUIMgr.ReturnEventName.AccountManager, incommingParam)
end

function MiniUIAccountCtrl:OnBtnSwitchClick()
  local user_data = {
    request_id = gen_gid()
  }
  if TechRecordUtils then
    TechRecordUtils.RecordReq("10000", ETechRecordType.Account_Switch, nil, user_data)
  end
  ShowCustomLoginTips(GetS(55581), nil, GetS(969), GetS(970), function()
    CheckLoadingResCenterToc()
    if LoginManager:IsSupportMergeSDK() then
      G_MergeLogout({
        isOldUI = true,
        uiName = self.define.uiName
      })
    else
      self:Logout()
      if TechRecordUtils then
        TechRecordUtils.RecordResp("10000", ETechRecordType.Account_Switch, ETechRecordCode.OK, nil, nil, user_data)
      end
    end
  end, nil, false, false)
end

function MiniUIAccountCtrl:Logout()
  g_DelayedTaskMgr:ClearTask()
  AccountManager:logout(true)
  if GetClientInfo() and GetClientInfo().logout then
    GetClientInfo():logout()
  end
  if data then
    if data.isOldUI then
      GetInst("UIManager"):Close(data.uiName)
    else
      GetInst("MiniUIManager"):CloseUI(data.uiName)
    end
  end
  if IsUIFrameShown("LobbyFrame") then
    getglobal("LobbyFrame"):Hide()
  end
  HideMiniLobby(true, true)
  g_returnToLoginFrame()
  AccountManager:trigger("postSetAccount", 0, "")
  AccountManager:trigger("postSetAccount", 100, "")
end

function MiniUIAccountCtrl:OnBtnBindInfomationClick()
  GetInst("MiniUIManager"):CloseUI("MiniUIAccountAutoGen")
  GetInst("MiniUIManager"):OpenUI("main_binding_information", "miniui/miniworld/AccountMgr_new", "MiniUIAccountBindAutoGen", {})
  local incommingParam = self.model:GetOriginalIncomingParam() or {}
  LoginPopUIMgr:PushReturnEvent(LoginPopUIMgr.ReturnEventName.AccountManager, incommingParam)
end

function MiniUIAccountCtrl:OnBtnSafeClick()
  GetInst("MiniUIManager"):CloseUI("MiniUIAccountAutoGen")
  GetInst("MiniUIManager"):OpenUI("main_account_security", "miniui/miniworld/AccountMgr_new", "MiniUIAccountSecurityAutoGen")
  local incommingParam = self.model:GetOriginalIncomingParam() or {}
  LoginPopUIMgr:PushReturnEvent(LoginPopUIMgr.ReturnEventName.AccountManager, incommingParam)
end

function MiniUIAccountCtrl:Reset()
  GetInst("eventMgr"):dispatch(GameEnum.eEvent.ePageClose, {
    pageName = "MiniUIAccountVerify"
  })
  self.super.Reset(self)
end

function MiniUIAccountCtrl:OnRemove()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  for k, v1 in pairs(self.listenKeyList) do
    MiniUIEventDispatcher:removeEventListener(v1.obj, v1.value)
  end
end

function MiniUIAccountCtrl:OnBtnCloseClick()
  standReportEvent("10000", "ACCOUNT_MANAGEMENT_POPUP", "Close", "click")
  GetInst("MiniUIManager"):CloseUI("MiniUIAccountAutoGen")
  LoginPopUIMgr:ClearReturnEvent()
end
