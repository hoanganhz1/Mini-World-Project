local MiniUIModifyPasswordCtrl = Class("MiniUIModifyPasswordCtrl", ClassList.UIBaseCtrl)
local edit_passwd_state = true
local edit_passwd_again_state = true
local time = 0
local InputType = {
  Passwd = 1,
  Question_1 = 2,
  Question_2 = 3
}
local PageType = {Passwd = 0, Question = 1}

function MiniUIModifyPasswordCtrl:Create(param)
  return ClassList[self.className].new(param)
end

function MiniUIModifyPasswordCtrl:Init(param)
  self.super.Init(self, param)
  self.define.ShowType = {Phone = "Phone", Email = "Email"}
  self.define.ValidateType = {
    Forget = "Forget",
    Modify = "Modify",
    Verify = "Verify"
  }
  self.question1_select_id = -1
  self.question2_select_id = -1
end

function MiniUIModifyPasswordCtrl:RegisterUIEvents()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_close, UIEventType_Click, self.OnBtnCloseClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_back, UIEventType_Click, self.OnBtnBackClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_send, UIEventType_Click, self.OnBtnSendClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_watch_passwd, UIEventType_Click, self.OnBtnWatchPasswdClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_watch_passwd_again, UIEventType_Click, self.OnBtnWatchPasswdAgainClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_confirm, UIEventType_Click, self.OnBtnConfirmClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_switch, UIEventType_Click, self.OnBtnSwitchClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_question1, UIEventType_Click, self.OnBtnQuestion1Click, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_question2, UIEventType_Click, self.OnBtnQuestion2Click, self)
  MiniUIEventDispatcher:addEventListener(self.view.widgets.listview_question1, UIEventType_ClickItem, function(obj, context)
    local itemNode = tolua.cast(context:getData(), "miniui.GComponent")
    local gird_index = self.view.widgets.listview_question1:getChildIndex(itemNode) + 1
    local itemIndex = self.view.widgets.listview_question1:childIndexToItemIndex(gird_index) or 1
    self:OnQuestion1ListItemClick(itemIndex)
  end)
  GetInst("MiniUIComponents"):setCallbackWithCaller(self.view.widgets.listview_question1, "GList.itemRenderer", self.RenderQuestion1ListItem, self)
  MiniUIEventDispatcher:addEventListener(self.view.widgets.listview_question2, UIEventType_ClickItem, function(obj, context)
    local itemNode = tolua.cast(context:getData(), "miniui.GComponent")
    local gird_index = self.view.widgets.listview_question2:getChildIndex(itemNode) + 1
    local itemIndex = self.view.widgets.listview_question2:childIndexToItemIndex(gird_index) or 1
    self:OnQuestion2ListItemClick(itemIndex)
  end)
  GetInst("MiniUIComponents"):setCallbackWithCaller(self.view.widgets.listview_question2, "GList.itemRenderer", self.RenderQuestion1ListItem, self)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.edit_passwd, UIEventType_LostFocus, function(obj, context)
    if obj:getText() ~= "" then
      local result = self:PasswordEdit_OnFocusLost(1)
      if result == 0 and self.view:GetPasswordAgainText() ~= "" then
        self:PasswordEdit_OnFocusLost(2)
      end
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.edit_passwd_again, UIEventType_LostFocus, function(obj, context)
    self:PasswordEdit_OnFocusLost(2)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.edit_question1, UIEventType_LostFocus, function(obj, context)
    if obj:getText() ~= "" then
      self:AnswerEdit_OnFocusLost(obj, context, 1)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.edit_question2, UIEventType_LostFocus, function(obj, context)
    if obj:getText() ~= "" then
      self:AnswerEdit_OnFocusLost(obj, context, 2)
    end
  end)
end

function MiniUIModifyPasswordCtrl:RenderQuestion1ListItem(comp, idx, cell)
  local IDList = GetQuestionIDList()
  local item = tolua.cast(cell, "miniui.GButton")
  local txt = item:getChild("n77")
  txt:setText(GetS(IDList[idx + 1]))
  if idx ~= self.question1_select_id - 1 and idx ~= self.question2_select_id - 1 then
    item:setVisible(true)
  else
    item:setVisible(false)
  end
end

function MiniUIModifyPasswordCtrl:OnQuestion1ListItemClick(idx)
  local IDList = GetQuestionIDList()
  local str = GetS(IDList[idx])
  self.view.widgets.input_question_1:setText(str)
  self.view:SetQuestionType(0)
  self.model:SetQuePassWordQue(1, IDList[idx])
  self.question1_select_id = idx
  self.view:InitQuestionList()
  self:UpdateListBkgHeight(1)
end

function MiniUIModifyPasswordCtrl:OnQuestion2ListItemClick(idx)
  local IDList = GetQuestionIDList()
  local str = GetS(IDList[idx])
  self.view.widgets.input_question_2:setText(str)
  self.view:SetQuestionType(0)
  self.model:SetQuePassWordQue(2, IDList[idx])
  self.question2_select_id = idx
  self.view:InitQuestionList()
  self:UpdateListBkgHeight(2)
end

function MiniUIModifyPasswordCtrl:UpdateListBkgHeight(type)
  local hideCount = 0
  if self.question1_select_id ~= -1 then
    hideCount = hideCount + 1
  end
  if self.question2_select_id ~= -1 then
    hideCount = hideCount + 1
  end
  self.view:UpdateListBkgHeight(type, hideCount)
end

function MiniUIModifyPasswordCtrl:OnBtnQuestion1Click()
  self.view:SetQuestionType(1)
end

function MiniUIModifyPasswordCtrl:OnBtnQuestion2Click()
  self.view:SetQuestionType(2)
end

function MiniUIModifyPasswordCtrl:OnBtnSwitchClick()
  if self.model:GetQuestionSwitch() then
    self.model:SetQuestionSwitch(false)
    self.view:ShowBtnStatus(false)
  else
    self.view:SwitchController()
  end
end

function MiniUIModifyPasswordCtrl:OnBtnSendClick()
  self:RunnInThread(function()
    self:SendVerifyCode()
  end)
end

function MiniUIModifyPasswordCtrl:OnShow()
  local incommingParam = self.model:GetIncomingParam()
  self.model:SetShowType(incommingParam.showType)
  self.model:SetValidateType(incommingParam.validateType)
  local bindEmail = self.model:GetEmail() or ""
  self.view:UpdateUI(bindEmail)
  self.view:InitQuestionList()
  self:ShowQuestionSwitch()
end

function MiniUIModifyPasswordCtrl:ShowQuestionSwitch()
  self:RunnInThread(function()
    local uin = AccountManager:getUin()
    local code, info = AccountManager:question_check(uin)
    print("question_check code,info = ", uin, code, info)
    if code == ErrorCode.OK then
      self.view.widgets.group_switch:setVisible(false)
    else
      self.view.widgets.group_switch:setVisible(true)
    end
  end)
end

function MiniUIModifyPasswordCtrl:Refresh()
end

function MiniUIModifyPasswordCtrl:OnRemove()
  time = 0
  edit_passwd_state = true
  edit_passwd_again_state = true
end

function MiniUIModifyPasswordCtrl:OnBtnBackClick()
  local pageType = self.view:GetSelectedPageType()
  if pageType == 1 then
    self.view:SwitchController()
    if not self:CheckReturnPaswdPage() then
      self.view:ShowBtnStatus(false)
      self.model:SetQuestionSwitch(false)
    end
  else
    GetInst("MiniUIManager"):CloseUI("MiniUIModifyPasswordAutoGen")
    LoginPopUIMgr:PopEventHandle()
  end
end

function MiniUIModifyPasswordCtrl:OnBtnCloseClick()
  GetInst("MiniUIManager"):CloseUI("MiniUIModifyPasswordAutoGen")
  LoginPopUIMgr:ClearReturnEvent()
end

function MiniUIModifyPasswordCtrl:RunnInThread(func)
  if not func or type(func) ~= "function" then
    return
  end
  if threadpool.running then
    func()
  else
    local isCallFnc = false
    threadpool:work(function()
      if not isCallFnc then
        isCallFnc = true
        func()
      end
    end)
  end
end

function MiniUIModifyPasswordCtrl:SendVerifyCode()
  ShowNoTransparentLoadLoop()
  local email = self.model:GetEmail() or ""
  if CheckEmailValid(email) then
    local result, uin = 0, 0
    result = AccountManager:email_bind_send_code(email, 5)
    HideNoTransparentLoadLoop()
    if result == ErrorCode.OK then
      self.view:SetVCCodeBtnEnable(false)
      ShowLoginTips(GetS(3431))
      self:CoolTimeUpdate()
    else
      ShowLoginTips(GetS(t_ErrorCodeToString[result], result))
    end
  else
    ShowLoginTips(GetS(3420))
  end
end

function MiniUIModifyPasswordCtrl:CoolTimeUpdate()
  time = 60
  threadpool:work(function()
    while 0 < time do
      time = time - 1
      self.view:SetCountDownTime(time)
      threadpool:wait(1)
    end
    self.view:SetVCCodeBtnEnable(true)
    self.view:SetCountDownTime(-1)
  end)
end

function MiniUIModifyPasswordCtrl:OnBtnWatchPasswdClick()
  edit_passwd_state = not edit_passwd_state
  if self.view.widgets.edit_passwd.setPassword then
    self.view.widgets.edit_passwd:setPassword(edit_passwd_state)
  end
end

function MiniUIModifyPasswordCtrl:OnBtnWatchPasswdAgainClick()
  edit_passwd_again_state = not edit_passwd_again_state
  if self.view.widgets.edit_passwd_again.setPassword then
    self.view.widgets.edit_passwd_again:setPassword(edit_passwd_again_state)
  end
end

function MiniUIModifyPasswordCtrl:OnBtnConfirmClick()
  local curPageIdx = self.view:GetSelectedPageType()
  if curPageIdx == PageType.Passwd then
    self:RunnInThread(function()
      self:ResetPassword()
    end)
  elseif curPageIdx == PageType.Question then
    self:CheckQuestionInputInvalid()
  end
end

function MiniUIModifyPasswordCtrl:CheckReturnPaswdPage()
  local question1 = self.model:GetQuePassWordQue(1)
  local question2 = self.model:GetQuePassWordQue(2)
  if question1 == 0 or question2 == 0 then
    return false
  end
  local bResult = self:CheckQuestionAnswerValid()
  return bResult
end

function MiniUIModifyPasswordCtrl:CheckQuestionInputInvalid()
  local question1 = self.model:GetQuePassWordQue(1)
  local question2 = self.model:GetQuePassWordQue(2)
  if question1 == 0 or question2 == 0 then
    ShowLoginTips(GetS(9016))
    return
  end
  local bResult = self:CheckQuestionAnswerValid()
  if bResult then
    self.view:SwitchController()
    self.view:ShowBtnStatus(true)
    self.model:SetQuestionSwitch(true)
  else
    self.view:ShowBtnStatus(false)
    self.model:SetQuestionSwitch(false)
  end
end

function MiniUIModifyPasswordCtrl:CheckQuestionAnswerValid()
  local bPass = true
  local answer1 = self.view:GetQuestionPassword(1)
  local answer2 = self.view:GetQuestionPassword(2)
  local tips1
  if #answer1 < 8 then
    tips1 = 32120
    bPass = false
  end
  self.view:SetQuestionRuleText(1, tips1)
  local tips2
  if #answer2 < 8 then
    tips2 = 32120
    bPass = false
  end
  self.view:SetQuestionRuleText(2, tips2)
  return bPass
end

function MiniUIModifyPasswordCtrl:CheckInputInvalid()
  local activateCode = self.view:GetVCCodeText()
  if not activateCode or activateCode == "" then
    ShowLoginTips(GetS(3570))
    return
  end
  local password = self.view:GetPasswordText()
  local code, tipId = CheckV2PasswordInvalid(password, 8, 16)
  if code ~= 0 then
    self.view:SetPasswordRuleText(1, tipId)
    return
  end
  local passwd2 = self.view:GetPasswordAgainText()
  if passwd2 ~= password then
    self.view:SetPasswordRuleText(2, 1126)
    return
  end
  local email = self.model:GetEmail()
  if not email then
    ShowLoginTips(GetS(6087))
    return
  end
  local isUseQuestion = self.model:GetQuestionSwitch()
  if isUseQuestion then
    local question1 = self.model:GetQuePassWordQue(1)
    local question2 = self.model:GetQuePassWordQue(2)
    if question1 == 0 or question2 == 0 then
      ShowLoginTips(GetS(9016))
      return
    end
    local answer1 = self.view:GetQuestionPassword(1)
    local answer2 = self.view:GetQuestionPassword(2)
    if #answer1 < 8 or #answer2 < 8 then
      ShowLoginTips(GetS(32117))
      return
    end
  end
  return true
end

function MiniUIModifyPasswordCtrl:GetQuestionParam()
  local isUseQuestion = self.model:GetQuestionSwitch()
  local params
  if isUseQuestion then
    local answer1 = self.view:GetQuestionPassword(1)
    local answer2 = self.view:GetQuestionPassword(2)
    local answer1_md5 = g_recharge_md5_related.md5sum(answer1, #answer1)
    local answer2_md5 = g_recharge_md5_related.md5sum(answer2, #answer2)
    params = {
      {
        1,
        tostring(self.model:GetQuePassWordQue(1)),
        tostring(answer1_md5)
      },
      {
        2,
        tostring(self.model:GetQuePassWordQue(2)),
        tostring(answer2_md5)
      }
    }
  end
  print("GetQuestionParam params - ", params)
  return params
end

function MiniUIModifyPasswordCtrl:ResetPassword()
  local netState = GetClientInfo():getNetworkState()
  if netState == 0 then
    ShowLoginTips(GetS(161))
    return
  end
  local email = self.model:GetEmail()
  local password = self.view:GetPasswordText()
  local activateCode = self.view:GetVCCodeText()
  if not self:CheckInputInvalid() then
    print("MiniUIModifyPasswordCtrl:ResetPassword CheckInputInvalid return false")
    return
  end
  local questions = self:GetQuestionParam()
  local beforeLogin = true
  if AccountManager.account and AccountManager.account.islogin then
    beforeLogin = false
  end
  ShowNoTransparentLoadLoop()
  local result, uin, bindNickName, uname = AccountManager:email_set_password_v2(email, activateCode, password, questions, beforeLogin)
  local saveData = {
    Password = password,
    Uin = uin,
    NickName = bindNickName,
    Uname = uname
  }
  if self.model:GetQuestionSwitch() then
    saveData.question1 = self.view:GetQuestionText(1)
    saveData.question2 = self.view:GetQuestionText(2)
    saveData.answer1 = self.view:GetQuestionPassword(1)
    saveData.answer2 = self.view:GetQuestionPassword(2)
  end
  print("reset_passwd_by_email result,bindNickName = ", result, bindNickName)
  HideNoTransparentLoadLoop()
  local TextIDList = {
    3103,
    3107,
    3108,
    3109,
    3110,
    3111,
    3112,
    3113
  }
  local text = ""
  if result == -1 then
    return
  elseif 0 <= result and result <= 7 then
    text = GetS(TextIDList[result + 1])
  else
    text = GetS(t_ErrorCodeToString[result], result)
    if GetClientInfo():GetAppId() == 110 and AccountManager:isBindAccount() then
      text = GetS(3103)
      self:finish(true)
    end
  end
  
  local function checkNewLoginFunc()
    if not IsEnableNewLogin or IsEnableNewLogin() then
    end
  end
  
  if ErrorCode.OK == result then
    self.model:SetSaveData(saveData)
    local keyName = "GuideMap_" .. tostring(uin)
    setkv(keyName, 1)
    local params = {
      NickName = AccountManager:getNickName(),
      uin = AccountManager:getUin(),
      Uname = uname,
      passwd = password,
      showType = "modifyPaswd",
      question1 = saveData.question1,
      answer1 = saveData.answer1,
      question2 = saveData.question2,
      answer2 = saveData.answer2
    }
    self:OnBtnCloseClick()
    GetInst("MiniUIManager"):OpenUI("main_password_changed_successfully", "miniui/miniworld/AccountMgr_new", "MiniUILoginResultAutoGen", params)
  else
    ShowLoginTips(text)
  end
  ShowPhtoneBindingAwardFrame()
end

function MiniUIModifyPasswordCtrl:SavePassword2File(uin, bindNickName, saveData, saveType)
  local uin = uin or GetMyUin()
  local nickName = bindNickName or AccountManager:getNickName() or ""
  if nickName ~= "" then
    nickName = nickName .. " "
  end
  local saveData = saveData or self.model:GetSaveData()
  if GetClientInfo():isPC() then
    local prefix = GetClientInfo():GetPCDesktopDir()
    if prefix then
      local fileName = "MiniPassword"
      local path = prefix .. "/" .. fileName .. ".txt"
      local content = self:GetSaveFileContent(uin, nickName, saveData)
      print("path = " .. path .. ", content = " .. content)
      local ff = io.open(path, "w+")
      if ff then
        print("OK")
        ff:write(content)
        ff:close()
        MessageBox(4, GetS(9165))
      end
    end
    self:finish(true)
  elseif not MINIW__CheckHasPermission(DevicePermission_WriteExternalStorage) then
    local content = self:GetSaveFileContent(uin, nickName, saveData)
    GetClientInfo():clickCopy(content)
    ShowLoginTips(GetS(50626))
    self:finish(true)
  else
    SetSnapshottypeValue(100)
    SnapshotForShare:requestSaveSnapshot()
    local i = 1
    while i < 10 do
      if SnapshotForShare:isSnapshotFinished() then
        self:finish(true)
        return
      end
      i = i + 1
      threadpool:wait(0.1)
    end
  end
end

function MiniUIModifyPasswordCtrl:GetSaveFileContent(uin, nickName, saveData)
  local digital_pw = GetS(3073)
  local Password = saveData and saveData.Password or ""
  local title = nickName .. GetS(9167)
  local content = title .. "\n" .. GetS(4484) .. ": " .. uin .. "\n" .. digital_pw .. ": " .. Password .. "\n"
  print("GetSaveFileContent content = ", content)
  return content
end

function MiniUIModifyPasswordCtrl:finish(bNeedRefreshParent)
  self:OnBtnCloseClick()
end

function MiniUIModifyPasswordCtrl:PasswordEdit_OnFocusLost(passwdType)
  local pw = self.view:GetPasswordText()
  pw = string.gsub(pw, "\r\n", "")
  local result, rule = CheckV2PasswordInvalid(pw, 8, 16)
  self.view:SetPasswordRuleText(1, rule)
  if result == 0 then
    if passwdType == 1 then
      self.model:SetPassWord("")
    else
      local pw2 = self.view:GetPasswordAgainText()
      if pw2 ~= pw then
        self.view:SetPasswordRuleText(2, 1126)
        self.model:SetPassWord("")
      elseif pw == pw2 then
        self.model:SetPassWord(pw)
        self.view:SetPasswordRuleText(2)
      end
    end
  else
    self.model:SetPassWord("")
  end
  return result
end

function MiniUIModifyPasswordCtrl:AnswerEdit_OnFocusLost(obj, context, answerType)
  local text = obj:getText()
  if 8 <= #text then
    self.model:SetQuePassWordPW(answerType, text)
    self.view:SetQuestionRuleText(answerType)
  else
    self.view:SetQuestionRuleText(answerType, 32120)
  end
end
