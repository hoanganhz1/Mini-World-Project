local MiniUIMergeEmailAthOfPwd = Class("MiniUIMergeEmailAthOfPwd", ClassList.MiniUICommonNodeClass)
F12_RELOAD("MiniUIMergeEmailAthOfPwd")

function MiniUIMergeEmailAthOfPwd:onLoad()
  if not self.rootNode then
    return
  end
  self.coolTimerGid = 0
  self.countDownTime = 30
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.model = ClassList.MiniUIMergeEmailAthOfPwdModel:new()
  self.view = ClassList.MiniUIMergeEmailAthOfPwdView:new()
  self.view.rootNode = self.rootNode
  self.view.owner = self
  self.view:onLoad()
end

function MiniUIMergeEmailAthOfPwd:init(param)
  if not self.rootNode then
    return
  end
  self.model:init(param)
  self.view:init(self.model:getIncomingParam())
  local safe_email_ath_type = self.model:getSafeEmailAthType()
  if 0 < safe_email_ath_type then
    self.view:updateDisplay({safe_email_ath_type = safe_email_ath_type})
    self.countDownTime = GetInst("MergeAccountMgr"):GetSafeEmailAthTime()
    if 0 < self.countDownTime then
      self:onSendIdentifyCode(true)
    end
  end
end

function MiniUIMergeEmailAthOfPwd:onShow()
end

function MiniUIMergeEmailAthOfPwd:onHide()
end

function MiniUIMergeEmailAthOfPwd:onRemove()
  self:closeCoolTimer()
  self:setOperateUI(false)
end

function MiniUIMergeEmailAthOfPwd:onClosePanel(obj, context)
  GetInst("MergeAccountMgr"):CloseMergeUI(EMergeAccountUIType.MergeEmailAthOfPwd)
  GetInst("MergeAccountMgr"):OnSafeEmailAthResult(nil, type)
end

function MiniUIMergeEmailAthOfPwd:onInputEmail(val)
  self.model:setEmail(val)
end

function MiniUIMergeEmailAthOfPwd:onInputVerCode(val)
  self.model:setVerCode(val)
end

function MiniUIMergeEmailAthOfPwd:onSendVerCode()
  local email = self.model:getEmail()
  DebugMergePrint("\229\143\145\233\128\129-\233\135\141\231\189\174\229\175\134\231\160\129/\230\137\190\229\155\158\232\180\166\229\143\183/\229\174\137\229\133\168\233\170\140\232\175\129-\233\130\174\231\174\177\233\170\140\232\175\129\231\160\129 email=", email)
  if not LoginManager:CheckEmailValid(email) then
    ShowGameTips(GetS(3420), 3)
    return
  end
  local safe_email_ath_type = self.model:getSafeEmailAthType()
  if 0 < safe_email_ath_type then
    threadpool:work(function()
      threadpool:wait(0)
      self:sendSafeEmailAthVerCode(safe_email_ath_type, email)
    end)
  else
    local merge_service = LoginManager:GetMergeService()
    if merge_service then
      local is_in_game = self.model:isInGame()
      DebugMergePrint("is_in_game=", is_in_game)
      merge_service:SendEmailResetPwdVerCode(email, is_in_game and AccountManager:getUin() or "")
    end
  end
end

function MiniUIMergeEmailAthOfPwd:sendSafeEmailAthVerCode(type, email)
  local result = AccountManager:requestEmailVerificationCode(email, type)
  DebugMergePrint("\229\174\137\229\133\168\233\170\140\232\175\129-\233\130\174\231\174\177\233\170\140\232\175\129\231\160\129 email=", email, ",result", result, ",type=", type)
  if result == ErrorCode.OK then
    ShowGameTipsWithoutFilter(GetS(3431), 3)
  elseif result == ErrorCode.PRECHECK_SMS_PHONENUM_BINDED_DIFF then
    ShowGameTips(GetS(3420), 3)
  else
    ShowGameTips(GetS(t_ErrorCodeToString[result]), 3)
  end
  GetInst("MergeAccountMgr"):DoSafeEmailAthTimer()
  self.countDownTime = GetInst("MergeAccountMgr"):GetSafeEmailAthTime()
  self:coolTimeUpdate()
end

function MiniUIMergeEmailAthOfPwd:onConfirm()
  DebugMergePrint("\231\161\174\232\174\164-\233\135\141\231\189\174\229\175\134\231\160\129/\230\137\190\229\155\158\232\180\166\229\143\183")
  local email = self.model:getEmail()
  if not LoginManager:CheckEmailValid(email) then
    ShowGameTips(GetS(3420), 3)
    return
  end
  local safe_email_ath_type = self.model:getSafeEmailAthType()
  local verCode = self.model:getVerCode()
  if 0 <= safe_email_ath_type then
    threadpool:work(function()
      threadpool:wait(0)
      self:onConfirmSafeEmailAth(safe_email_ath_type, email, verCode)
    end)
  else
    local merge_service = LoginManager:GetMergeService()
    if merge_service then
      merge_service:ConfirmEmailResetPwd(email, verCode)
    end
  end
end

function MiniUIMergeEmailAthOfPwd:onConfirmSafeEmailAth(type, email, verCode)
  DebugMergePrint("[onConfirmSafeEmailAth]\229\174\137\229\133\168\233\170\140\232\175\129 type=", type, ",email=", email, ",verCode=", verCode)
  local ret = true
  if not CheckEmailValid(email) then
    ShowGameTips(GetS(3420), 3)
    ret = false
  end
  if CheckNetworkErrTipsShow and CheckNetworkErrTipsShow() then
    ret = false
  end
  if CallJavaChannelLoginStatus and not CallJavaChannelLoginStatus() then
    ret = false
  end
  if ret then
    local result = AccountManager:requestVerifyEmail(email, verCode, type)
    if result == ErrorCode.OK then
      DebugMergePrint("[onConfirmSafeEmailAth]\229\174\137\229\133\168\233\170\140\232\175\129 \233\128\154\232\191\135")
      if type == 3 then
        self:onClosePanel()
      elseif type == 4 then
        self:onClosePanel()
      end
      AccountSafetyCheck.VCCheckState = LoginSafetyCheck.State.Succeed
    else
      AccountSafetyCheck.VCCheckState = LoginSafetyCheck.State.Failure
      DebugMergePrint("[onConfirmSafeEmailAth]\229\174\137\229\133\168\233\170\140\232\175\129 result=", result)
      ret = false
      if result == 3000 then
      end
    end
  end
  GetInst("MergeAccountMgr"):OnSafeEmailAthResult(ret, type)
end

function MiniUIMergeEmailAthOfPwd:closeCoolTimer()
  if self.coolTimerGid > 0 then
    threadpool:kick(self.coolTimerGid)
    self.coolTimerGid = 0
  end
end

function MiniUIMergeEmailAthOfPwd:onSendIdentifyCode(isOk, msg)
  if isOk then
    self:coolTimeUpdate()
  end
end

function MiniUIMergeEmailAthOfPwd:coolTimeUpdate()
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
