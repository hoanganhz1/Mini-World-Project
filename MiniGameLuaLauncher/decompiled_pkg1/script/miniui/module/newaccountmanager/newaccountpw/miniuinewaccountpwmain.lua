local MiniUINewAccountPWMain = Class("MiniUINewAccountPWMain", ClassList.MiniUICommonNodeClass)
F12_RELOAD("MiniUINewAccountPWMain")

function MiniUINewAccountPWMain:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.model = ClassList.MiniUINewAccountPWModel:new()
  self.view = ClassList.MiniUINewAccountPWView:new()
  self.view.rootNode = self.rootNode
  self.view:onLoad()
end

function MiniUINewAccountPWMain:init(param)
  if not self.rootNode then
    return
  end
  param = param or {}
  if not param.type then
    param.type = NewAccountHelper.PASSWORD_TAG_NUMBER
  end
  if not param.feature then
    param.feature = NewAccountHelper.PASSWORD_MODIFY
  end
  if not param.questionList then
    param.questionList = {}
  end
  if not param.result then
    param.result = {}
  end
  self.model:init(param, self.define)
  self.view:init(self.model:getIncomingParam())
  self:registerEventCallbacks()
end

function MiniUINewAccountPWMain:Refresh(param)
end

function MiniUINewAccountPWMain:onShow()
  self:setOperateUI(true)
  self:reportPWStandData("-", "view")
end

function MiniUINewAccountPWMain:onHide()
  self:setOperateUI(false)
end

function MiniUINewAccountPWMain:onRemove()
  self:setOperateUI(false)
  NewAccountHelper:RemoveAllViewEventListener(self.className)
  self.view:onRemove()
end

function MiniUINewAccountPWMain:registerEventCallbacks()
  NewAccountHelper:RemoveAllViewEventListener(self.className)
  NewAccountHelper:addViewEventListener(self.className, self.view.closeBtn, UIEventType_Click, function(obj, context)
    self:onClickButtonClose()
    self:reportPWStandData("Close", "click")
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.btn_return, UIEventType_Click, function(obj, context)
    self:onClickButtonReturn()
    self:reportPWStandData("Return", "click")
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.bt_save, UIEventType_Click, function(obj, context)
    self:onClickButtonSave()
    self:reportPWStandData("Save", "click")
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.input_password_set, UIEventType_LostFocus, function(obj, context)
    self:onClickButtonInputReturn(obj, context, 1)
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.input_password_sure, UIEventType_LostFocus, function(obj, context)
    self:onClickButtonInputReturn(obj, context, 2)
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.bt_question_sel, UIEventType_Changed, function(obj, context)
    self:onClickButtonQuestionSel(obj, context)
  end)
end

function MiniUINewAccountPWMain:onClickButtonInputReturn(obj, context, posIndex)
  local returnText = obj:getText()
  local type = self.model:getPasswordType()
  local content = ""
  if type == NewAccountHelper.PASSWORD_TAG_NUMBER then
    content = ""
    for v in string.gmatch(returnText, "[!-~]+") do
      content = content .. v
    end
    obj:setText(content)
  else
    content = NewAccountHelper:StringStrim(returnText)
    obj:setText(content)
  end
  if type ~= NewAccountHelper.PASSWORD_TAG_NUMBER or posIndex ~= 2 then
    self:checkInputErrShow(type, obj:getText(), posIndex)
  end
  self:checkSaveBtStatus()
end

function MiniUINewAccountPWMain:checkSaveBtStatus()
  local pw1, pw2 = self.view:getInputPasswordText()
  local key = self.model:getQuestionPassword().key
  if pw1 and pw2 then
    if string.len(pw1) > 0 and string.len(pw2) > 0 then
      self.view:setSaveBtStatus(true)
    else
      self.view:setSaveBtStatus(false)
    end
  else
    pw2 = pw2 or ""
    if NewAccountHelper:CheckQuestionIdValid(key) and string.len(pw2) > 0 then
      self.view:setSaveBtStatus(true)
    else
      self.view:setSaveBtStatus(false)
    end
  end
end

function MiniUINewAccountPWMain:checkInputErrShow(type, text, posIndex)
  if not text or string.len(text) <= 0 then
    self.view:showErrorTips({})
    return
  end
  local bShowError = false
  local isRight, stringHints
  if type == NewAccountHelper.PASSWORD_TAG_NUMBER then
    isRight, stringHints, _ = NewAccountHelper:CheckNewNumberPasswordValid(text)
    self.view:showErrorTips(stringHints)
    if not isRight then
      bShowError = true
    end
  else
    isRight, stringHints, _ = NewAccountHelper:CheckNewQuestionPasswordValid(text)
    local tempStringHints = stringHints
    if #stringHints == 3 then
      tempStringHints[#tempStringHints + 1] = stringHints[1] .. "; " .. stringHints[2]
      tempStringHints[#tempStringHints + 1] = stringHints[3]
    end
    self.view:showErrorTips(tempStringHints)
    if not isRight then
      bShowError = true
    end
  end
  return bShowError
end

function MiniUINewAccountPWMain:onClickButtonQuestionSel(obj, context)
  local selected = obj:isSelected()
  if selected then
    local IDList = self.model:getQuestionList()
    local key = self.model:getQuestionPassword().key or 0
    
    local function callback(obj, context)
      local keydata = obj:getCustomData() or IDList[1]
      if keydata and keydata.key then
        self.model:setQuestionPassword(keydata.key, "")
        self.view:updateSelectKeyItem(keydata.key)
      end
      self:checkSaveBtStatus()
    end
    
    self.view:showPopupMenu(obj, context, IDList, key, callback)
  end
end

function MiniUINewAccountPWMain:onClickButtonSave()
  local type = self.model:getPasswordType()
  local pw1, pw2 = self.view:getInputPasswordText()
  pw1 = pw1 or ""
  pw2 = pw2 or ""
  local uin = self.model:getPasswordUin()
  local key = self.model:getQuestionPassword().key
  local feature = self.model:getPasswordFeature()
  local preResult = self.model:getModifyPreResult() or {}
  local number = preResult.verifyNumber
  local verifyCode = preResult.verifyCode
  local isSetPasword = feature == NewAccountHelper.PASSWORD_SET
  local password, value
  local nickName = uin == AccountManager:getUin() and AccountManager:getNickName() or nil
  local bRight, stringId = NewAccountHelper:CheckUinValid(tostring(uin))
  if not bRight then
    ShowGameTipsWithoutFilter(GetS(stringId))
    return
  end
  if type == NewAccountHelper.PASSWORD_TAG_NUMBER then
    if self:checkInputErrShow(type, pw1, 1) then
      return
    end
    if pw2 ~= pw1 then
      ShowGameTipsWithoutFilter(GetS(1126))
      return
    end
    key = nil
    password = pw1
  else
    if not NewAccountHelper:CheckQuestionIdValid(key) then
      ShowGameTipsWithoutFilter(GetS(9016))
      return
    end
    if self:checkInputErrShow(type, pw2, 2) then
      return
    end
    value = pw2
  end
  LoginManager:RunnInThread(function()
    ShowNoTransparentLoadLoop()
    local code = NewAccountService:ModifyPassword(isSetPasword, {
      uin = uin,
      phone_or_email = number,
      verify_code = verifyCode,
      passwd = password,
      key = key,
      value = value
    })
    if code == ErrorCode.OK then
      if uin == AccountManager:getUin() then
        NewAccountHelper:SetDlgCloseLock(true)
      else
        NewAccountHelper:SetDlgCloseLock(false)
      end
      NewAccountManager:NotifyEvent(NewAccountManager.DLG_ACCOUNT_SET_SUCCESS, {
        type = type,
        prefeature = feature,
        infos = {
          uin = uin,
          password = password,
          key = key,
          value = value,
          nickName = nickName
        },
        result = preResult
      })
      NewAccountHelper:RemoveDlgOrder(self.className)
    else
      NewAccountHelper:ShowCommonRespTips(code)
    end
    HideNoTransparentLoadLoop()
  end)
end

function MiniUINewAccountPWMain:onClickButtonClose()
  NewAccountHelper:RemoveDlgOrder(self.className)
  NewAccountHelper:PopDlgToRoot()
end

function MiniUINewAccountPWMain:onClickButtonReturn()
  NewAccountHelper:RemoveDlgOrder(self.className)
  NewAccountHelper:PopDlgOrder()
end

function MiniUINewAccountPWMain:reportPWStandData(oID, evCode)
  local curType = self.model:getPasswordType()
  local cID = "SET_PASSWORD_1"
  if curType == NewAccountHelper.PASSWORD_TAG_QUESTION then
    cID = "SET_PASSWORD_2"
  end
  local feature = self.model:getPasswordFeature()
  local standBy1 = 1
  if feature == NewAccountHelper.PASSWORD_RESET then
    standBy1 = 2
  elseif feature == NewAccountHelper.PASSWORD_MODIFY then
    standBy1 = 3
  end
  NewAccountHelper:ReportNewAccountStandData(cID, oID, evCode, {standby1 = standBy1})
end
