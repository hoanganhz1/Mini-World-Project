local MiniUINewAccountVerifyMain = Class("MiniUINewAccountVerifyMain", ClassList.MiniUICommonNodeClass)
F12_RELOAD("MiniUINewAccountVerifyMain")

function MiniUINewAccountVerifyMain:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.model = ClassList.MiniUINewAccountVerifyModel:new()
  self.view = ClassList.MiniUINewAccountVerifyView:new()
  self.view.rootNode = self.rootNode
  self.view:onLoad()
end

function MiniUINewAccountVerifyMain:init(param)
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
    param.subFeature = NewAccountHelper.FEATURE_SUB_UNBIND
  end
  if not param.numbers then
    param.numbers = {}
  end
  if not param.numberEncrypts then
    param.numberEncrypts = {}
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
  if not param.status then
    param.status = {}
  end
  self.model:init(param, self.define)
  self.view:init(self.model:getIncomingParam())
  self:registerEventCallbacks()
end

function MiniUINewAccountVerifyMain:Refresh(param)
end

function MiniUINewAccountVerifyMain:onShow()
  self:setOperateUI(true)
  self:reportVerifyStandData("-", "view")
end

function MiniUINewAccountVerifyMain:onHide()
  self:setOperateUI(false)
end

function MiniUINewAccountVerifyMain:onRemove()
  self:setOperateUI(false)
  NewAccountHelper:RemoveCoolTimer()
  NewAccountHelper:RemoveAllViewEventListener(self.className)
end

function MiniUINewAccountVerifyMain:registerEventCallbacks()
  NewAccountHelper:RemoveAllViewEventListener(self.className)
  NewAccountHelper:addViewEventListener(self.className, self.view.closeBtn, UIEventType_Click, function(obj, context)
    self:onClickButtonClose()
    self:reportVerifyStandData("Close", "click")
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.btn_return, UIEventType_Click, function(obj, context)
    self:onClickButtonReturn()
    self:reportVerifyStandData("Return", "click")
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.input_code, UIEventType_GainFocus, function(obj, context)
    self:reportVerifyStandData("VeriCodeInput", "click")
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.bt_send_code, UIEventType_Click, function(obj, context)
    self:onClickButtonSendVerifyCode()
    self:reportVerifyStandData("VeriCodeSend", "click")
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.bt_sure, UIEventType_Click, function(obj, context)
    self:onClickButtonVerify()
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.bt_complain, UIEventType_Click, function(obj, context)
    LoginManager:NotifyCustomEvent(LoginManager.EVENT_FLOATLOGIN_DLG_RECOVER, {})
    self:reportVerifyStandData("AccountAppeal", "click")
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.bt_switch, UIEventType_Click, function(obj, context)
    self:onClickButtonSwitch()
  end)
  NewAccountHelper:RegisterCoolTimeFunc(function(time, isCoolFinish)
    self:countCoolTime(time, isCoolFinish)
  end)
end

function MiniUINewAccountVerifyMain:onClickButtonSendVerifyCode()
  local type = self.model:getVerifyType()
  local feature = self.model:getVerifyFeature()
  local subFeature = self.model:getVerifySubFeature()
  local verifyNumber = self.model:getVerifyNumber(type) or ""
  local checkResult, checkStringID = NewAccountHelper:CheckPhoneEmailValid(type, verifyNumber)
  if checkResult then
    LoginManager:RunnInThread(function()
      ShowNoTransparentLoadLoop()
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
  else
    ShowGameTipsWithoutFilter(GetS(checkStringID))
  end
end

function MiniUINewAccountVerifyMain:onClickButtonVerify()
  local type = self.model:getVerifyType()
  local feature = self.model:getVerifyFeature()
  local subFeature = self.model:getVerifySubFeature()
  local verifyNumber = self.model:getVerifyNumber(type) or ""
  local verifyCode = self.view:getVerifyCode() or ""
  local checkResult, checkStringID = NewAccountHelper:CheckPhoneEmailValid(type, verifyNumber)
  if checkResult then
    if CheckVCValid(verifyCode) then
      LoginManager:RunnInThread(function()
        ShowNoTransparentLoadLoop()
        local code = NewAccountService:StartVerify(type, feature, subFeature, verifyNumber, verifyCode)
        if code then
          if code == ErrorCode.OK then
            self:verifySuccess(verifyNumber, verifyCode)
          elseif not NewAccountHelper:ShowCommonRespTips(code) then
            ShowGameTipsWithoutFilter(GetS(771))
          end
        else
          ShowGameTipsWithoutFilter(GetS(771))
        end
        HideNoTransparentLoadLoop()
      end)
    else
      ShowGameTipsWithoutFilter(GetS(3421))
    end
  else
    ShowGameTipsWithoutFilter(GetS(checkStringID))
  end
end

function MiniUINewAccountVerifyMain:countCoolTime(time, isCoolFinish)
  self.view:setCoolDownTime(time)
  if isCoolFinish then
    self.view:setBtnCoolDownStatus(false)
  end
end

function MiniUINewAccountVerifyMain:verifySuccess(verifyNumber, verifyCode)
  local nextOp = self.model:getIncomingParam().next
  local bNeedPush = nextOp and nextOp.bNeedPush
  local bNeedJump = nextOp and nextOp.event and nextOp.bNeedJump
  nextOp = nextOp or {}
  nextOp.params = nextOp.params or {}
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

function MiniUINewAccountVerifyMain:onClickButtonSwitch()
  local curType = self.model:getVerifyType()
  local nextType = curType
  local emailNumber = self.model:getVerifyNumber(NewAccountHelper.ACCOUNT_TAG_EMAIL) or ""
  local phoneNumber = self.model:getVerifyNumber(NewAccountHelper.ACCOUNT_TAG_PHONE) or ""
  if curType == NewAccountHelper.ACCOUNT_TAG_PHONE then
    self:reportVerifyStandData("SwitchEmailVer", "click")
  else
    self:reportVerifyStandData("SwitchPhoneVer", "click")
  end
  if curType == NewAccountHelper.ACCOUNT_TAG_PHONE and NewAccountHelper:CheckPhoneEmailValid(NewAccountHelper.ACCOUNT_TAG_EMAIL, emailNumber) then
    nextType = NewAccountHelper.ACCOUNT_TAG_EMAIL
  elseif curType == NewAccountHelper.ACCOUNT_TAG_EMAIL and NewAccountHelper:CheckPhoneEmailValid(NewAccountHelper.ACCOUNT_TAG_PHONE, phoneNumber) then
    nextType = NewAccountHelper.ACCOUNT_TAG_PHONE
  else
    ShowGameTipsWithoutFilter(GetS(curType == NewAccountHelper.ACCOUNT_TAG_PHONE and 1112021 or 1112020))
    return
  end
  self.model:setVerifyType(nextType)
  self.view:updateVerifyView(self.model:getIncomingParam())
  NewAccountHelper:StopCoolTimer()
  self:registerEventCallbacks()
end

function MiniUINewAccountVerifyMain:onClickButtonClose(obj, context)
  local subFeature = self.model:getVerifySubFeature()
  if subFeature == NewAccountHelper.FEATURE_SUB_VERIFY then
    self:closeHanldExit()
  else
    local cancleOp = self.model:getIncomingParam().cancle
    NewAccountHelper:HandleCloseViewEvent(cancleOp)
    NewAccountHelper:RemoveDlgOrder(self.className)
    NewAccountHelper:PopDlgToRoot()
  end
end

function MiniUINewAccountVerifyMain:onClickButtonReturn(obj, context)
  local subFeature = self.model:getVerifySubFeature()
  if subFeature == NewAccountHelper.FEATURE_SUB_VERIFY then
    self:closeHanldExit()
  else
    local backOp = self.model:getIncomingParam().back
    NewAccountHelper:HandleCloseViewEvent(backOp)
    NewAccountHelper:RemoveDlgOrder(self.className)
    NewAccountHelper:PopDlgOrder()
  end
end

function MiniUINewAccountVerifyMain:reportVerifyStandData(oID, evCode)
  local curType = self.model:getVerifyType()
  local feature = self.model:getVerifyFeature()
  local subFeature = self.model:getVerifySubFeature()
  local cID = "PHONE_VERIFY"
  local evTable = {}
  if subFeature == NewAccountHelper.FEATURE_SUB_UNBIND then
    if curType == NewAccountHelper.ACCOUNT_TAG_PHONE then
      cID = "PHONE_UNBIND"
    else
      cID = "EMAIL_UNBIND"
    end
    evTable.standby1 = 1
    if feature == NewAccountHelper.FEATURE_CHANGE then
      evTable.standby1 = 2
    end
  elseif curType == NewAccountHelper.ACCOUNT_TAG_EMAIL then
    cID = "EMAIL_VERIFY"
  end
  NewAccountHelper:ReportNewAccountStandData(cID, oID, evCode, evTable)
end

function MiniUINewAccountVerifyMain:closeHanldExit()
  if GetClientInfo():isApple() then
    g_returnToLoginFrame()
  else
    GetClientInfo():gameExit(true)
  end
end
