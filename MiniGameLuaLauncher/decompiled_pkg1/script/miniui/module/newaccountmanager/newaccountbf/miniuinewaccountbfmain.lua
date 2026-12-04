local MiniUINewAccountBFMain = Class("MiniUINewAccountBFMain", ClassList.MiniUICommonNodeClass)
F12_RELOAD("MiniUINewAccountBFMain")

function MiniUINewAccountBFMain:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.model = ClassList.MiniUINewAccountBFModel:new()
  self.view = ClassList.MiniUINewAccountBFView:new()
  self.view.rootNode = self.rootNode
  self.view:onLoad()
end

function MiniUINewAccountBFMain:init(param)
  if not self.rootNode then
    return
  end
  param = param or {}
  if not param.type then
    param.type = NewAccountHelper.ACCOUNT_TAG_PHONE
  end
  if not param.feature then
    param.feature = NewAccountHelper.FEATURE_NORMAL
  end
  if not param.subFeature then
    param.subFeature = NewAccountHelper.FEATURE_SUB_BIND
  end
  if not param.status then
    param.status = {}
  end
  if not param.result then
    param.result = {}
  end
  if not param.next then
    param.next = {}
  end
  if not param.cancle then
    param.cancle = {}
  end
  if not param.contents then
    param.contents = {}
  end
  self.model:init(param, self.define)
  self.view:init(self.model:getIncomingParam())
  self:registerEventCallbacks()
end

function MiniUINewAccountBFMain:Refresh(param)
end

function MiniUINewAccountBFMain:onShow()
  self:setOperateUI(true)
  self:reportBFStandData("-", "view")
end

function MiniUINewAccountBFMain:onHide()
  self:setOperateUI(false)
end

function MiniUINewAccountBFMain:onRemove()
  self:setOperateUI(false)
  NewAccountHelper:RemoveCoolTimer()
  NewAccountHelper:RemoveAllViewEventListener(self.className)
end

function MiniUINewAccountBFMain:registerEventCallbacks()
  NewAccountHelper:RemoveAllViewEventListener(self.className)
  NewAccountHelper:addViewEventListener(self.className, self.view.closeBtn, UIEventType_Click, function(obj, context)
    self:onClickButtonClose()
    self:reportBFStandData("Close", "click")
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.btn_return, UIEventType_Click, function(obj, context)
    self:onClickButtonReturn()
    self:reportBFStandData("Return", "click")
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.input_number, UIEventType_GainFocus, function(obj, context)
    local curType = self.model:getBFType()
    if curType == NewAccountHelper.ACCOUNT_TAG_PHONE then
      self:reportBFStandData("PhoneNumInput", "click")
    else
      self:reportBFStandData("EmailNumInput", "click")
    end
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.input_code, UIEventType_GainFocus, function(obj, context)
    self:reportBFStandData("VeriCodeSput", "click")
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.bt_send_code, UIEventType_Click, function(obj, context)
    self:onClickButtonSendVerifyCode()
    self:reportBFStandData("VeriCodeInSend", "click")
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.bt_next, UIEventType_Click, function(obj, context)
    self:onClickButtonStartNext()
    self:reportBFStandData("Next", "click")
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.bt_complain, UIEventType_Click, function(obj, context)
    LoginManager:NotifyCustomEvent(LoginManager.EVENT_FLOATLOGIN_DLG_RECOVER, {})
    self:reportBFStandData("AccountAppeal", "click")
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.bt_switch, UIEventType_Click, function(obj, context)
    self:onClickButtonSwitch()
  end)
  NewAccountHelper:RegisterCoolTimeFunc(function(time, isCoolFinish)
    self:countCoolTime(time, isCoolFinish)
  end)
end

function MiniUINewAccountBFMain:onClickButtonSendVerifyCode()
  local type = self.model:getBFType()
  local feature = self.model:getBFFeature()
  local subFeature = self.model:getBFSubFeature()
  local verifyNumber = self.view:getBFVerifyNumber() or ""
  local checkResult, checkStringID = NewAccountHelper:CheckPhoneEmailValid(type, verifyNumber)
  if checkResult then
    LoginManager:RunnInThread(function()
      ShowNoTransparentLoadLoop()
      if feature == NewAccountHelper.FEATURE_CHANGE and subFeature == NewAccountHelper.FEATURE_SUB_BIND then
        self:checkNewPhoneEmailBindStatus(type, verifyNumber, function()
          self:sendVerifyCode(type, feature, subFeature, verifyNumber)
        end)
      else
        self:sendVerifyCode(type, feature, subFeature, verifyNumber)
      end
    end)
  else
    ShowGameTipsWithoutFilter(GetS(checkStringID))
  end
end

function MiniUINewAccountBFMain:checkNewPhoneEmailBindStatus(type, number, sucFunc)
  if self.model:getSureContinueFlag() then
    if sucFunc then
      sucFunc()
    end
    return
  end
  local code, msg = NewAccountService:CheckChangeBindStatus(type, number)
  local isCheckPhone = type == NewAccountHelper.ACCOUNT_TAG_PHONE
  local isCheckEmail = type == NewAccountHelper.ACCOUNT_TAG_EMAIL
  if code then
    if isCheckPhone then
      if code == ErrorCode.OK then
        if sucFunc then
          sucFunc()
        end
        return
      elseif code == ErrorCode.PRECHECK_SMS_PHONENUM_HAS_ALREADY_BEAN_BOUND then
        self:popUnbinWarnDlg(type, number, sucFunc)
      else
        NewAccountHelper:ShowCommonRespTips(code, msg)
      end
    elseif isCheckEmail then
      if code == ErrorCode.PRECHECK_EMAIL_NOT_BOUND then
        if sucFunc then
          sucFunc()
        end
        return
      elseif code == ErrorCode.OK then
        ShowGameTipsWithoutFilter(GetS(120142), 3)
      elseif code == ErrorCode.PRECHECK_EMAIL_HAS_ALREADY_BEAN_BOUND then
        self:popUnbinWarnDlg(type, number, sucFunc)
      else
        NewAccountHelper:ShowCommonRespTips(code, msg)
      end
    end
  else
    NewAccountHelper:ShowCommonRespTips(code, msg)
  end
  HideNoTransparentLoadLoop()
end

function MiniUINewAccountBFMain:popUnbinWarnDlg(type, number, sucFunc)
  local tips, content = NewAccountHelper:GetChangBindWarnTip(type)
  NewAccountManager:NotifyEvent(NewAccountManager.DLG_ACCOUNT_COMMON_TIPS, {
    title = GetS(15385),
    content = {normal = tips, warn = content},
    next = {
      func = function()
        if not self.model:getSureContinueFlag() then
          self.model:setSureContinueFlag(true)
        end
        if sucFunc then
          sucFunc()
        end
      end,
      title = GetS(3010),
      params = {}
    },
    cancle = {
      event = nil,
      title = GetS(3018),
      params = {}
    }
  })
end

function MiniUINewAccountBFMain:sendVerifyCode(type, feature, subFeature, verifyNumber)
  LoginManager:RunnInThread(function()
    local code = NewAccountService:SendVerifyCode(type, feature, subFeature, verifyNumber)
    if code then
      if code == ErrorCode.OK then
        ShowGameTipsWithoutFilter(GetS(3427))
        self.view:setBtnCoolDownStatus(true)
        NewAccountHelper:StartCoolTimer()
      elseif not NewAccountHelper:ShowCommonRespTips(code) then
        ShowGameTipsWithoutFilter(GetS(771))
      end
    else
      ShowGameTipsWithoutFilter(GetS(771))
    end
    HideNoTransparentLoadLoop()
  end)
end

function MiniUINewAccountBFMain:onClickButtonStartNext()
  local type = self.model:getBFType()
  local feature = self.model:getBFFeature()
  local subFeature = self.model:getBFSubFeature()
  local verifyNumber = self.view:getBFVerifyNumber() or ""
  local verifyCode = self.view:getBFVerifyCode() or ""
  local oldVerifyCode = self.model:getBFPreResult().verifyCode
  local checkResult, checkStringID = NewAccountHelper:CheckPhoneEmailValid(type, verifyNumber)
  if checkResult then
    if CheckVCValid(verifyCode) then
      LoginManager:RunnInThread(function()
        ShowNoTransparentLoadLoop()
        if feature == NewAccountHelper.FEATURE_CHANGE and subFeature == NewAccountHelper.FEATURE_SUB_BIND then
          self:checkNewPhoneEmailBindStatus(type, verifyNumber, function()
            self:StartVerify(type, feature, subFeature, verifyNumber, verifyCode, oldVerifyCode)
          end)
        else
          self:StartVerify(type, feature, subFeature, verifyNumber, verifyCode, oldVerifyCode)
        end
      end)
    else
      ShowGameTipsWithoutFilter(GetS(3421))
    end
  else
    ShowGameTipsWithoutFilter(GetS(checkStringID))
  end
end

function MiniUINewAccountBFMain:StartVerify(type, feature, subFeature, verifyNumber, verifyCode, oldVerifyCode)
  LoginManager:RunnInThread(function()
    local code, uin = NewAccountService:StartVerify(type, feature, subFeature, verifyNumber, verifyCode, oldVerifyCode)
    if code then
      if code == ErrorCode.OK then
        self:opSuccess(verifyNumber, verifyCode, uin)
        local tips = NewAccountHelper:GetBindSuccessTips(type, feature, subFeature, oldVerifyCode)
        ShowGameTipsWithoutFilter(tips)
      elseif not NewAccountHelper:ShowCommonRespTips(code) then
        ShowGameTipsWithoutFilter(GetS(771))
      end
    else
      ShowGameTipsWithoutFilter(GetS(771))
    end
    HideNoTransparentLoadLoop()
  end)
end

function MiniUINewAccountBFMain:countCoolTime(time, isCoolFinish)
  self.view:setCoolDownTime(time)
  if isCoolFinish then
    self.view:setBtnCoolDownStatus(false)
  end
end

function MiniUINewAccountBFMain:opSuccess(verifyNumber, verifyCode, uin)
  local nextOp = self.model:getIncomingParam().next
  local bNeedPush = nextOp and nextOp.bNeedPush
  local bNeedJump = nextOp and nextOp.event and nextOp.bNeedJump
  nextOp = nextOp or {}
  nextOp.params = nextOp.params or {}
  nextOp.params.uin = uin
  nextOp.params.result = {verifyNumber = verifyNumber, verifyCode = verifyCode}
  NewAccountHelper:HandleCloseViewEvent(nextOp)
  if bNeedJump then
    NewAccountHelper:RemoveDlgOrder(self.className)
    NewAccountHelper:PopDlgToRoot(NewAccountManager:GetClassLuaWithEventName(nextOp.event))
  elseif bNeedPush then
    NewAccountHelper:PushDlgOrder(self.className)
  else
    NewAccountHelper:RemoveDlgOrder(self.className)
    NewAccountHelper:PopDlgOrder()
  end
end

function MiniUINewAccountBFMain:onClickButtonSwitch()
  local curType = self.model:getBFType()
  local nextType = curType
  local bFindFeature = self.model:getBFSubFeature() == NewAccountHelper.FEATURE_SUB_FIND
  if curType == NewAccountHelper.ACCOUNT_TAG_PHONE then
    self:reportBFStandData("SwitchPhone", "click")
  else
    self:reportBFStandData("SwitchEmail", "click")
  end
  if not bFindFeature then
    if curType == NewAccountHelper.ACCOUNT_TAG_PHONE and not self.model:getFindNumberStatus(NewAccountHelper.ACCOUNT_TAG_EMAIL) then
      nextType = NewAccountHelper.ACCOUNT_TAG_EMAIL
    elseif curType == NewAccountHelper.ACCOUNT_TAG_EMAIL and not self.model:getFindNumberStatus(NewAccountHelper.ACCOUNT_TAG_PHONE) then
      nextType = NewAccountHelper.ACCOUNT_TAG_PHONE
    else
      ShowGameTipsWithoutFilter(GetS(curType == NewAccountHelper.ACCOUNT_TAG_PHONE and 1112040 or 1112039))
      return
    end
  else
    nextType = curType == NewAccountHelper.ACCOUNT_TAG_PHONE and NewAccountHelper.ACCOUNT_TAG_EMAIL or NewAccountHelper.ACCOUNT_TAG_PHONE
  end
  self.model:setBFType(nextType)
  self.model:switchTitleBtDesc()
  self.view:updateFindView(self.model:getIncomingParam())
  NewAccountHelper:StopCoolTimer()
  self:registerEventCallbacks()
end

function MiniUINewAccountBFMain:onClickButtonClose()
  local cancleOp = self.model:getIncomingParam().cancle
  NewAccountHelper:HandleCloseViewEvent(cancleOp)
  NewAccountHelper:RemoveDlgOrder(self.className)
  NewAccountHelper:PopDlgToRoot()
end

function MiniUINewAccountBFMain:onClickButtonReturn()
  local backOp = self.model:getIncomingParam().back
  NewAccountHelper:HandleCloseViewEvent(backOp)
  NewAccountHelper:RemoveDlgOrder(self.className)
  NewAccountHelper:PopDlgOrder()
end

function MiniUINewAccountBFMain:reportBFStandData(oID, evCode)
  local curType = self.model:getBFType()
  local feature = self.model:getBFFeature()
  local subFeature = self.model:getBFSubFeature()
  local cID = "PHONE_BIND"
  local evTable = {}
  if feature == NewAccountHelper.FEATURE_FIND then
    if curType == NewAccountHelper.ACCOUNT_TAG_PHONE then
      cID = "PHONE_FIND"
    else
      cID = "EMAIL_FIND"
    end
  elseif subFeature == NewAccountHelper.FEATURE_SUB_BIND then
    if curType == NewAccountHelper.ACCOUNT_TAG_PHONE then
      cID = "PHONE_BIND"
    else
      cID = "EMAIL_BIND"
    end
    evTable.standby1 = 1
    if feature == NewAccountHelper.FEATURE_CHANGE then
      evTable.standby1 = 2
    end
  end
  NewAccountHelper:ReportNewAccountStandData(cID, oID, evCode, evTable)
end
