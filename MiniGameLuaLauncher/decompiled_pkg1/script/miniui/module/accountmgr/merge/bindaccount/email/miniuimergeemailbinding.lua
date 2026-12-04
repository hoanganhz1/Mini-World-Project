local MiniUIMergeEmailBinding = Class("MiniUIMergeEmailBinding", ClassList.MiniUICommonNodeClass)
F12_RELOAD("MiniUIMergeEmailBinding")

function MiniUIMergeEmailBinding:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.model = ClassList.MiniUIMergeEmailBindingModel:new()
  self.view = ClassList.MiniUIMergeEmailBindingView:new()
  self.view.rootNode = self.rootNode
  self.view.owner = self
  self.view:onLoad()
end

function MiniUIMergeEmailBinding:init(param)
  if not self.rootNode then
    return
  end
  self.coolTimerGid = 0
  self.countDownTime = 30
  self.model:init(param)
  self.view:init(self.model:getIncomingParam())
end

function MiniUIMergeEmailBinding:onShow()
  self:setOperateUI(true)
end

function MiniUIMergeEmailBinding:onHide()
  self:setOperateUI(false)
end

function MiniUIMergeEmailBinding:onRemove()
  self:closeCoolTimer()
  self:setOperateUI(false)
end

function MiniUIMergeEmailBinding:onClickButtonClose(obj, context)
  LoginManager:ClearReturnEvent()
  GetInst("MiniUIManager"):CloseUI("MiniUIMergeEmailBinding")
end

function MiniUIMergeEmailBinding:onBtnReturnClick(obj, context)
  LoginManager:PopEventHandle()
  GetInst("MiniUIManager"):CloseUI("MiniUIMergeEmailBinding")
end

function MiniUIMergeEmailBinding:onClickGetCode()
  local email = self.model:getEmail() or ""
  if LoginManager:CheckEmailValid(email) then
    local merge_service = LoginManager:GetMergeService()
    if merge_service then
      local account_bindings = merge_service:GetAccountBindingDict()
      local isBind = true
      local type = EBindAccountType.Email
      if account_bindings[type] and account_bindings[type].isBind then
        isBind = false
      end
      local verCode = self.model:getVerCode()
      merge_service:SendEmailBindingVerCode(isBind, tostring(email))
    end
  else
    ShowGameTips(GetS(3420), 3)
  end
end

function MiniUIMergeEmailBinding:closeCoolTimer()
  if self.coolTimerGid > 0 then
    threadpool:kick(self.coolTimerGid)
    self.coolTimerGid = 0
  end
end

function MiniUIMergeEmailBinding:onSendIdentifyCode(isOk, msg)
  if isOk then
    self:coolTimeUpdate()
  end
end

function MiniUIMergeEmailBinding:coolTimeUpdate()
  local time = self.countDownTime
  self.view:setBtnCoolDown(true)
  self:closeCoolTimer()
  self.coolTimerGid = threadpool:timer(self.countDownTime, 1, function()
    time = time - 1
    self.view:setCoolDownTime(time)
    if time <= 0 then
      self:closeCoolTimer()
      self.view:setBtnCoolDown(false)
    end
  end, nil)
end

function MiniUIMergeEmailBinding:onConfirm()
  DebugMergePrint("\231\161\174\232\174\164-\231\187\145\229\174\154\233\130\174\231\174\177")
  local email = self.model:getEmail()
  if not LoginManager:CheckEmailValid(email) then
    ShowGameTips(GetS(3420), 3)
    return
  end
  local is_goto_bind = self.model:IsGotoBind()
  local merge_service = LoginManager:GetMergeService()
  if merge_service then
    merge_service:AddBindOperation(EBindAccountType.Email, is_goto_bind)
    if is_goto_bind then
      merge_service:MergeBindAccount(EBindAccountType.Email, self.model:getVerCode())
    else
      merge_service:MergeUnBindAccount(EBindAccountType.Email, self.model:getVerCode())
    end
  end
end

function MiniUIMergeEmailBinding:inputEmail(number)
  g_ASLog("hanwo>>\232\190\147\229\133\165\233\130\174\231\174\177 number=", number)
  self.model:setEmail(number)
end

function MiniUIMergeEmailBinding:inputVerCode(number)
  g_ASLog("hanwo>>\232\190\147\229\133\165\233\170\140\232\175\129\231\160\129 number=", number)
  self.model:setVerCode(number)
end

function MiniUIMergeEmailBinding:onClosePanel(obj, context)
  GetInst("MergeAccountMgr"):CloseMergeUI(EMergeAccountUIType.MergeEmailBinding)
end
