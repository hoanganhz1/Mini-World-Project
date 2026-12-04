local MiniUIMergeMobileBinding = Class("MiniUIMergeMobileBinding", ClassList.MiniUICommonNodeClass)
F12_RELOAD("MiniUIMergeMobileBinding")

function MiniUIMergeMobileBinding:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.model = ClassList.MiniUIMergeMobileBindingModel:new()
  self.view = ClassList.MiniUIMergeMobileBindingView:new()
  self.view.rootNode = self.rootNode
  self.view.owner = self
  self.view:onLoad()
  MergeMobileSupportCsv:getCount()
end

function MiniUIMergeMobileBinding:init(param)
  if not self.rootNode then
    return
  end
  self.coolTimerGid = 0
  self.countDownTime = 60
  self.model:init(param)
  self.view:init(self.model:getIncomingParam())
end

function MiniUIMergeMobileBinding:onShow()
  self:setOperateUI(true)
end

function MiniUIMergeMobileBinding:onHide()
  self:setOperateUI(false)
end

function MiniUIMergeMobileBinding:onRemove()
  self:closeCoolTimer()
  self:setOperateUI(false)
end

function MiniUIMergeMobileBinding:onClickButtonClose(obj, context)
  LoginManager:ClearReturnEvent()
  GetInst("MiniUIManager"):CloseUI("MiniUIMergeMobileBinding")
end

function MiniUIMergeMobileBinding:onBtnReturnClick(obj, context)
  LoginManager:PopEventHandle()
  GetInst("MiniUIManager"):CloseUI("MiniUIMergeMobileBinding")
end

function MiniUIMergeMobileBinding:onClickGetCode()
  local mobile_str = self.model:getMobileNumber() or ""
  local mobile = tonumber(mobile_str)
  if mobile and 7 <= #mobile_str then
    local merge_service = LoginManager:GetMergeService()
    if merge_service then
      local account_bindings = merge_service:GetAccountBindingDict()
      local isBind = true
      if account_bindings.Mobile and account_bindings.Mobile.isBind then
        isBind = false
      end
      merge_service:SendMobileBindingVerCode(isBind, tostring(mobile_str), tostring(self.model:getAreaCode()))
    end
  else
    ShowGameTips(GetS(3419), 3)
  end
end

function MiniUIMergeMobileBinding:closeCoolTimer()
  if self.coolTimerGid > 0 then
    threadpool:kick(self.coolTimerGid)
    self.coolTimerGid = 0
  end
end

function MiniUIMergeMobileBinding:onSendIdentifyCode(isOk, msg)
  if isOk then
    self:coolTimeUpdate()
  end
end

function MiniUIMergeMobileBinding:coolTimeUpdate()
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

function MiniUIMergeMobileBinding:onConfirm()
  local is_goto_bind = self.model:IsGotoBind()
  local merge_service = LoginManager:GetMergeService()
  if merge_service then
    merge_service:AddBindOperation(EBindAccountType.Mobile, is_goto_bind)
    if is_goto_bind then
      merge_service:MergeBindAccount(EBindAccountType.Mobile, self.model:getVerCode())
    else
      merge_service:MergeUnBindAccount(EBindAccountType.Mobile, self.model:getVerCode())
    end
  end
end

function MiniUIMergeMobileBinding:reportMobileStandData(oID, evCode)
end

function MiniUIMergeMobileBinding:inputArea(areaCode)
  self.model:setAreaCode(areaCode)
end

function MiniUIMergeMobileBinding:inputMobileNumber(number)
  g_ASLog("hanwo>>\232\190\147\229\133\165\230\137\139\230\156\186\229\143\183 number=", number)
  self.model:setMobileNumber(number)
end

function MiniUIMergeMobileBinding:inputVerCode(number)
  g_ASLog("hanwo>>\232\190\147\229\133\165\233\170\140\232\175\129\231\160\129 number=", number)
  self.model:setVerCode(number)
end

function MiniUIMergeMobileBinding:getAreaInfoArr()
  return self.model.area_arr
end

function MiniUIMergeMobileBinding:onClosePanel(obj, context)
  GetInst("MergeAccountMgr"):CloseMergeUI(EMergeAccountUIType.MergeMobileBinding)
end

function MiniUIMergeMobileBinding:onPrevStep()
  local is_goto_bind = self.model:IsGotoBind()
  if is_goto_bind then
    self.model:setPrevStep()
    local step = self.model:getBindStep()
    if step < 0 then
      self:onClosePanel()
    else
      self.view:displayByStep(step)
    end
  else
    self:onClosePanel()
  end
end

function MiniUIMergeMobileBinding:onNextStep()
  local is_goto_bind = self.model:IsGotoBind()
  if is_goto_bind then
    local mobile = self.model:getMobileNumber()
    if not mobile or mobile == "" then
      ShowGameTips(GetS(50603), 3)
      return
    end
    self.model:setNextStep()
    local step = self.model:getBindStep()
    self.view:displayByStep(step)
  end
end
