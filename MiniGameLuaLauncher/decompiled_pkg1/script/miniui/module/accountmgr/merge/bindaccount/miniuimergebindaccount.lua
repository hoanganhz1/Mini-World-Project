local MiniUIMergeBindAccount = Class("MiniUIMergeBindAccount", ClassList.MiniUICommonNodeClass)
F12_RELOAD("MiniUIMergeBindAccount")

function MiniUIMergeBindAccount:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.model = ClassList.MiniUIMergeBindAccountModel:new()
  self.view = ClassList.MiniUIMergeBindAccountView:new()
  self.view.rootNode = self.rootNode
  self.view.owner = self
  self.view:onLoad()
  self.click_interval = 5
  self.last_click_time = 0
end

function MiniUIMergeBindAccount:init(param)
  if not self.rootNode then
    return
  end
  self.model:init(param)
  self.view:init(self.model:getIncomingParam())
  self:updateDisplay()
end

function MiniUIMergeBindAccount:onShow()
end

function MiniUIMergeBindAccount:onHide()
end

function MiniUIMergeBindAccount:onRemove()
end

function MiniUIMergeBindAccount:onClosePanel(obj, context)
  GetInst("MergeAccountMgr"):CloseMergeUI(EMergeAccountUIType.MergeBindAccount)
end

function MiniUIMergeBindAccount:onMobileBinding()
  local param = {
    keep = true,
    is_goto_bind = true,
    cur_bind_mobile = ""
  }
  local binding_dict = self.model:getAccountBindingDict()
  local bind_info = binding_dict[EBindAccountType.Mobile]
  DebugMergePrint("[MiniUIMergeBindAccount:onMobileBinding]bind_info=", bind_info)
  if bind_info then
    if bind_info.isBind then
      param.is_goto_bind = false
      param.cur_bind_mobile = bind_info.detail
    else
      param.is_goto_bind = true
    end
  end
  
  local function callback_func()
    GetInst("MergeAccountMgr"):OpenMergeAccountUI(EMergeAccountUIType.MergeMobileBinding, param)
  end
  
  self:checkLastUnbinding(param.is_goto_bind, callback_func)
end

function MiniUIMergeBindAccount:onEmailBinding()
  local param = {
    keep = true,
    is_goto_bind = true,
    cur_bind_email = ""
  }
  local binding_dict = self.model:getAccountBindingDict()
  local bind_info = binding_dict[EBindAccountType.Email]
  DebugMergePrint("[MiniUIMergeBindAccount:onEmailBinding]bind_info=", bind_info, ",param=", param)
  if bind_info then
    if bind_info.isBind then
      param.is_goto_bind = false
      param.cur_bind_email = bind_info.detail
    else
      param.is_goto_bind = true
    end
  end
  
  local function callback_func()
    GetInst("MergeAccountMgr"):OpenMergeAccountUI(EMergeAccountUIType.MergeEmailBinding, param)
  end
  
  self:checkLastUnbinding(param.is_goto_bind, callback_func)
end

function MiniUIMergeBindAccount:onThirdAppBinding(type)
  local param = {
    keep = true,
    is_goto_bind = true,
    cur_bind_email = ""
  }
  local binding_dict = self.model:getAccountBindingDict()
  if binding_dict[type] and binding_dict[type].isBind then
    param.is_goto_bind = false
  end
  DebugMergePrint("type=", type, "binding_dict=", binding_dict, ",param=", param)
  
  local function callback_func()
    local merge_service = LoginManager:GetMergeService()
    if merge_service then
      merge_service:AddBindOperation(type, param.is_goto_bind)
      if param.is_goto_bind then
        merge_service:MergeBindAccount(type)
      else
        merge_service:MergeUnBindAccount(type)
      end
    end
  end
  
  self:checkLastUnbinding(param.is_goto_bind, callback_func)
end

function MiniUIMergeBindAccount:displayBinding(binding_dict)
  self.model.account_bindings = binding_dict
  self.view:displayBinding(binding_dict)
end

function MiniUIMergeBindAccount:checkLastUnbinding(is_goto_bind, callback_func)
  local binding_dict = self.model:getAccountBindingDict()
  local now_bind_cnt = 0
  for k, v in pairs(EBindAccountType) do
    if binding_dict[k] then
      now_bind_cnt = now_bind_cnt + 1
    end
  end
  if false == is_goto_bind and now_bind_cnt <= 1 then
    local merge_service = LoginManager:GetMergeService()
    if not merge_service:HasSetPassword() then
      ShowGameTips(GetTextByID(50414, "\228\184\186\228\186\134\233\152\178\230\173\162\229\184\144\229\143\183\228\184\162\229\164\177\239\188\140\232\175\183\229\133\136\231\187\153\229\184\144\229\143\183\232\174\190\231\189\174\229\175\134\231\160\129\229\144\142\239\188\140\230\137\141\232\131\189\232\167\163\233\153\164\232\175\165\231\187\145\229\174\154"), 3)
    else
      local param = {}
      param.keep = true
      param.onConfirmCallFunc = callback_func
      GetInst("MergeAccountMgr"):OpenMergeAccountUI(EMergeAccountUIType.MergeUnbindTips, param)
    end
  else
    callback_func()
  end
end

function MiniUIMergeBindAccount:clearSelf()
  self.last_click_time = 0
  self.model:clearData()
  self.view:clearData()
end

function MiniUIMergeBindAccount:setSafeEmailAth(enable)
  local ret = true
  local time = os.time()
  if time - self.last_click_time > self.click_interval then
    self.last_click_time = time
  else
    ShowGameTipsWithoutFilter(GetS(31028))
    ret = false
  end
  local merge_service = LoginManager:GetMergeService()
  if not merge_service:HasSetPassword() then
    ShowGameTips(GetS(100202))
    ret = false
  end
  if not merge_service:IsBindEmail() then
    ShowGameTips(GetS(100203))
    ret = false
  end
  if ret then
    OpenLoginSafetyPanel("Safety")
  else
    self:updateDisplay()
  end
end

function MiniUIMergeBindAccount:updateDisplay()
  if self.view then
    local ui_info = {}
    ui_info.safe_email_ath_info = {}
    ui_info.safe_email_ath_info.enable = self.model:enableLoginSafeEmailAth()
    ui_info.safe_email_ath_info.select = self.model:getLoginSafeEmailAthStatus()
    self.view:updateDisplay(ui_info)
  end
end
