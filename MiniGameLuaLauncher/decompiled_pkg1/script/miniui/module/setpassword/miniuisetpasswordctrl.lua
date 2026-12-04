local MiniUISetPasswordCtrl = Class("MiniUISetPasswordCtrl", ClassList.UIBaseCtrl)
local InputType = {
  Passwd = 1,
  Question_1 = 2,
  Question_2 = 3
}

function MiniUISetPasswordCtrl:Create(param)
  return ClassList[self.className].new(param)
end

function MiniUISetPasswordCtrl:Init(param)
  self.super.Init(self, param)
  self.define.ActivateType = {
    Activate = "Activate",
    Email = "Email",
    Mobile = "Mobile"
  }
  self.enableEscapeClose = true
  self.bOpenQuestion = true
  self.question1_select_id = -1
  self.question2_select_id = -1
end

function MiniUISetPasswordCtrl:RegisterUIEvents()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_close, UIEventType_Click, self.OnBtnCloseClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_back, UIEventType_Click, self.OnBtnCloseClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_select_question_1, UIEventType_Click, self.OnBtnSelectQuestion1, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_select_question_2, UIEventType_Click, self.OnBtnSelectQuestion2, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_switch, UIEventType_Click, self.OnBtnSwitchClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_confirm, UIEventType_Click, self.OnBtnConfirmClick, self)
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
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.input_paswd, UIEventType_LostFocus, function(obj, context)
    if obj:getText() ~= "" then
      local result = self:PasswordEdit_OnFocusLost(obj, context, 1)
      if result == 0 then
        self:ShowInputView(InputType.Passwd, true)
      end
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.input_paswd_confirm, UIEventType_LostFocus, function(obj, context)
    self:PasswordEdit_OnFocusLost(obj, context, 2)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.input_question_answer_1, UIEventType_LostFocus, function(obj, context)
    if obj:getText() ~= "" then
      self:AnswerEdit_OnFocusLost(obj, context, 1)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.input_question_answer_2, UIEventType_LostFocus, function(obj, context)
    if obj:getText() ~= "" then
      self:AnswerEdit_OnFocusLost(obj, context, 2)
    end
  end)
end

function MiniUISetPasswordCtrl:OnBtnConfirmClick()
  if threadpool.running then
    self:DealSetPassword()
  else
    threadpool:work(function()
      self:DealSetPassword()
    end)
  end
end

function MiniUISetPasswordCtrl:DealSetPassword()
  local netState = GetClientInfo():getNetworkState()
  if netState == 0 then
    ShowGameTips(GetS(161), 3)
    return
  end
  local password = self.model:GetPassWord()
  local IDList = GetQuestionIDList()
  local result, tipId = self:CheckPasswordStandard(password)
  if result ~= 0 then
    return
  end
  local uin = self.model:GetCurUin()
  local result, bindNickName, saveData
  local activateCode = self.model:GetVCCode()
  local bShow = self.model:GetQuestionSwitch()
  if bShow then
    local question1 = self.model:GetQuePassWordQue(1)
    local question2 = self.model:GetQuePassWordQue(2)
    local answer1 = self.model:GetQuePassWordPW(1)
    local answer2 = self.model:GetQuePassWordPW(2)
    if question1 == 0 or question2 == 0 then
      return
    end
    if answer1 == "" or answer2 == "" then
      return
    end
    saveData = {
      Question1 = GetS(IDList[question1]),
      Question2 = GetS(IDList[question2]),
      Answer1 = answer1,
      Answer2 = answer2,
      Password = password
    }
    local question1ID = question1
    local question2ID = question2
    if activateCode and activateCode ~= "" then
      result, bindNickName = AccountManager:reset_passwd_by_email(uin, password, activateCode, {
        {
          1,
          tostring(question1ID),
          tostring(answer1)
        },
        {
          2,
          tostring(question2ID),
          tostring(answer2)
        }
      })
    elseif AccountManager.auth_set and question1ID ~= 0 and question2ID ~= 0 then
      result = AccountManager:auth_set({
        {0, password},
        {
          1,
          tostring(question1ID),
          tostring(answer1)
        },
        {
          2,
          tostring(question2ID),
          tostring(answer2)
        }
      })
      Log("q1" .. tostring(question1ID) .. "   " .. tostring(question2ID))
      getglobal("LobbyFrameAccountBtn"):Hide()
    end
  else
    saveData = {Password = password}
    if activateCode and activateCode ~= "" then
      result, bindNickName = AccountManager:reset_passwd_by_email(uin, password, activateCode)
    elseif AccountManager.auth_set and question1ID ~= 0 and question2ID ~= 0 then
      result = AccountManager:auth_set({
        {0, password}
      })
      getglobal("LobbyFrameAccountBtn"):Hide()
    end
  end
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
    text = GetS(t_ErrorCodeToString[result])
    if GetClientInfo():GetAppId() == 110 and AccountManager:isBindAccount() then
      text = GetS(3103)
      self:finish(true)
    end
  end
  ShowGameTips(text, 3)
  
  local function checkNewLoginFunc()
    if not IsEnableNewLogin or IsEnableNewLogin() then
    end
  end
  
  if 0 == result then
    self.model:SetSaveData(saveData)
    local keyName = "GuideMap_" .. tostring(uin)
    setkv(keyName, 1)
    if GetClientInfo():isPC() then
      self:finish(true)
      print(" reset  passwd ok  111")
      
      local function callback(btnName)
        if btnName == "right" then
          self:SavePassword2File(uin, bindNickName, saveData)
          if uin ~= AccountManager:getUin() then
            ShowGameTipsWithoutFilter(GetS(32128))
          end
          local save_profile_dir = GetClientInfo():getDataDir() .. "data/account"
          if save_profile_dir then
            local fileName = "micro_account"
            local content = uin .. "\n"
            local path = save_profile_dir .. "/" .. fileName .. ".txt"
            Log("path = " .. path .. ", content = " .. content)
            local mf = io.open(path, "a")
            if mf then
              Log("----OK----")
              mf:write(content)
              mf:close()
            end
          end
        else
          self:finish(true)
        end
        checkNewLoginFunc()
      end
      
      MessageBox(24, GetS(9163), callback)
    else
      if not MINIW__CheckHasPermission(DevicePermission_WriteExternalStorage) then
        MessageBox(24, GetS(50213))
      else
        MessageBox(24, GetS(9164), function()
          checkNewLoginFunc()
        end)
      end
      getglobal("MessageBoxFrame"):SetClientString("\228\191\157\229\173\152\229\175\134\231\160\129\229\136\176\230\156\172\229\156\176v2")
    end
  end
  ShowPhtoneBindingAwardFrame()
end

function MiniUISetPasswordCtrl:SavePassword2File(uin, bindNickName, saveData, saveType)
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
      Log("path = " .. path .. ", content = " .. content)
      local ff = io.open(path, "w+")
      if ff then
        Log("OK")
        ff:write(content)
        ff:close()
        MessageBox(4, GetS(9165))
      end
    end
    self:finish(true)
  elseif not MINIW__CheckHasPermission(DevicePermission_WriteExternalStorage) then
    local content = self:GetSaveFileContent(uin, nickName, saveData)
    GetClientInfo():clickCopy(content)
    ShowGameTips(GetS(50626))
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

function MiniUISetPasswordCtrl:GetSaveFileContent(uin, nickName, saveData)
  local digital_pw = GetS(3073)
  local str_q1 = GetS(9027) .. "1"
  local str_q2 = GetS(9027) .. "2"
  local str_a = GetS(9026)
  local Password = saveData and saveData.Password or ""
  local question1 = saveData and saveData.Question1 or ""
  local question2 = saveData and saveData.Question2 or ""
  local answer1 = saveData and saveData.Answer1 or ""
  local answer2 = saveData and saveData.Answer2 or ""
  local title = nickName .. GetS(9167)
  local content = title .. "\n" .. GetS(4484) .. ": " .. uin .. "\n" .. digital_pw .. ": " .. Password .. "\n"
  local isUseQuestion = self.model:GetQuestionSwitch()
  if isUseQuestion then
    content = content .. str_q1 .. ": " .. question1 .. "\n" .. str_a .. ": " .. answer1 .. "\n" .. str_q2 .. ": " .. question2 .. "\n" .. str_a .. ": " .. answer2
  end
  print("GetSaveFileContent content = ", content)
  return content
end

function MiniUISetPasswordCtrl:ShowInputView(showType, bShow)
  bShow = bShow or true
  if showType == InputType.Passwd then
    self.view.widgets.img_passwd_bg:setVisible(bShow)
    self.view.widgets.input_paswd_confirm:setVisible(bShow)
  elseif showType == InputType.Question_1 then
    self.view.widgets.img_answer_bg_1:setVisible(bShow)
    self.view.widgets.input_question_answer_1:setVisible(bShow)
  elseif showType == InputType.Question_2 then
    self.view.widgets.img_answer_bg_2:setVisible(bShow)
    self.view.widgets.input_question_answer_2:setVisible(bShow)
  end
end

function MiniUISetPasswordCtrl:AnswerEdit_OnFocusLost(obj, context, answerType)
  local text = obj:getText()
  if 8 <= #text then
    self.model:SetQuePassWordPW(answerType, text)
    self.view:SetQuestionRuleText(answerType)
    self:CheckIsShowOkBtn()
  else
    self.view:SetQuestionRuleText(answerType, 32120)
    self.view:SetOkBtnStatus(false)
  end
end

function MiniUISetPasswordCtrl:PasswordEdit_OnFocusLost(obj, context, passwdType)
  local pw = self.view:GetPasswordText()
  pw = string.gsub(pw, "\r\n", "")
  local result, rule = self:CheckPasswordStandard(pw, 8, 12)
  self.view:SetPasswordRuleText(1, rule)
  if result == 0 then
    if passwdType == 1 then
      self.view:SetOkBtnStatus(false)
      self.model:SetPassWord("")
    else
      local pw2 = self.view:GetConfirmPasswordText()
      if #pw2 < 8 then
        self.view:SetOkBtnStatus(false)
        self.view:SetPasswordRuleText(2, 32120)
        self.model:SetPassWord("")
      elseif pw2 ~= pw then
        self.view:SetOkBtnStatus(false)
        self.view:SetPasswordRuleText(2, 3102)
        self.model:SetPassWord("")
      elseif pw == pw2 then
        self.model:SetPassWord(pw)
        self.view:SetPasswordRuleText(2)
        self:CheckIsShowOkBtn()
      end
    end
  else
    self.model:SetPassWord("")
    self.view:SetOkBtnStatus(false)
  end
  return result
end

function MiniUISetPasswordCtrl:CheckIsShowOkBtn()
  local password = self.view:GetPasswordText()
  local repassword = self.view:GetConfirmPasswordText()
  local result, tipId = self:CheckPasswordStandard(password)
  if result ~= 0 then
    self.view:SetOkBtnStatus(false)
    return
  end
  result, tipId = self:CheckPasswordStandard(repassword)
  if result ~= 0 then
    self.view:SetOkBtnStatus(false)
    return
  end
  local isUseQuestion = self.model:GetQuestionSwitch()
  if isUseQuestion then
    local question1 = self.model:GetQuePassWordQue(1)
    local question2 = self.model:GetQuePassWordQue(2)
    if question1 == 0 or question2 == 0 then
      self.view:SetOkBtnStatus(false)
      return
    end
    local answer1 = self.view:GetQuestionPassword(1)
    if #answer1 < 8 or 15 < #answer1 then
      self.view:SetOkBtnStatus(false)
      return
    end
    local answer2 = self.view:GetQuestionPassword(2)
    if #answer2 < 8 or 15 < #answer2 then
      self.view:SetOkBtnStatus(false)
      return
    end
  end
  self.view:SetOkBtnStatus(true)
end

function MiniUISetPasswordCtrl:CheckPasswordStandard(password, minLen, maxLen)
  minLen = minLen or 8
  maxLen = maxLen or 12
  local havenum = false
  local haveyinwenb = false
  local haveyinwend = false
  local havefuhao = false
  local havecount = 0
  for i = 1, #password do
    local charcode = tonumber(string.byte(password, i, i))
    if 48 <= charcode and charcode <= 57 then
      havenum = true
    elseif 65 <= charcode and charcode <= 90 then
      haveyinwenb = true
    elseif 97 <= charcode and charcode <= 122 then
      haveyinwend = true
    elseif charcode ~= 32 and charcode < 127 then
      havefuhao = true
    else
      havecount = -5
      break
    end
  end
  if havenum then
    havecount = havecount + 1
  end
  if haveyinwenb then
    havecount = havecount + 1
  end
  if haveyinwend then
    havecount = havecount + 1
  end
  if havefuhao then
    havecount = havecount + 1
  end
  if #password <= 0 then
    return 1, 32116
  end
  if havecount < 3 and haveyinwenb and haveyinwend or havecount < 2 then
    return 2, 32117
  end
  if minLen > #password then
    return 3, 32117
  end
  if password and minLen <= #password and maxLen >= #password and 2 <= havecount then
    if havecount == 2 then
      return 0, 32118
    else
      return 0, 32119
    end
  else
    return 1, 32117
  end
end

function MiniUISetPasswordCtrl:RenderQuestion1ListItem(comp, idx, cell)
  local IDList = GetQuestionIDList()
  local item = tolua.cast(cell, "miniui.GButton")
  local txt = item:getChild("n1")
  txt:setText(GetS(IDList[idx + 1]))
  if idx ~= self.question1_select_id - 1 and idx ~= self.question2_select_id - 1 then
    item:setVisible(true)
  else
    item:setVisible(false)
  end
end

function MiniUISetPasswordCtrl:OnQuestion1ListItemClick(idx)
  local IDList = GetQuestionIDList()
  local str = GetS(IDList[idx])
  self.view.widgets.input_question_1:setText(str)
  self:ShowSelectPanel(0)
  self:ShowInputView(InputType.Question_1)
  self.model:SetQuePassWordQue(1, IDList[idx])
  self:CheckIsShowOkBtn()
  self.question1_select_id = idx
  self.view:InitQuestionList()
  self:UpdateListBkgHeight()
end

function MiniUISetPasswordCtrl:OnQuestion2ListItemClick(idx)
  local IDList = GetQuestionIDList()
  local str = GetS(IDList[idx])
  self.view.widgets.input_question_2:setText(str)
  self:ShowSelectPanel(0)
  self:ShowInputView(InputType.Question_2)
  self.model:SetQuePassWordQue(2, IDList[idx])
  self:CheckIsShowOkBtn()
  self.question2_select_id = idx
  self.view:InitQuestionList()
  self:UpdateListBkgHeight()
end

function MiniUISetPasswordCtrl:UpdateListBkgHeight()
  local hideCount = 0
  if self.question1_select_id ~= -1 then
    hideCount = hideCount + 1
  end
  if self.question2_select_id ~= -1 then
    hideCount = hideCount + 1
  end
  self.view:UpdateListBkgHeight(hideCount)
end

function MiniUISetPasswordCtrl:OnBtnSelectQuestion1()
  self:ShowSelectPanel(1)
end

function MiniUISetPasswordCtrl:OnBtnSelectQuestion2()
  self:ShowSelectPanel(2)
end

function MiniUISetPasswordCtrl:ShowSelectPanel(idx)
  local curControllerIdx = self.view:GetControllerIndex()
  if curControllerIdx == 0 then
    self.view:SetControllerIndex(idx)
  else
    self.view:SetControllerIndex(0)
  end
end

function MiniUISetPasswordCtrl:OnBtnSwitchClick()
  self.bOpenQuestion = not self.bOpenQuestion
  self.view.widgets.input_question_1:setVisible(self.bOpenQuestion)
  self.view.widgets.btn_select_question_1:setVisible(self.bOpenQuestion)
  self.view.widgets.txt_input_tips_question_1:setVisible(self.bOpenQuestion)
  self.view.widgets.txt_input_tips_answer_1:setVisible(self.bOpenQuestion)
  self.view.widgets.img_question_bg_2:setVisible(self.bOpenQuestion)
  self.view.widgets.img_question_bg_1:setVisible(self.bOpenQuestion)
  self.view.widgets.img_answer_bg_2:setVisible(self.bOpenQuestion)
  self.view.widgets.img_answer_bg_1:setVisible(self.bOpenQuestion)
  self.view.widgets.input_question_2:setVisible(self.bOpenQuestion)
  self.view.widgets.btn_select_question_2:setVisible(self.bOpenQuestion)
  self.view.widgets.txt_input_tips_question_2:setVisible(self.bOpenQuestion)
  self.view.widgets.txt_input_tips_answer_2:setVisible(self.bOpenQuestion)
  self.view.widgets.input_question_answer_1:setVisible(self.bOpenQuestion)
  self.view.widgets.input_question_answer_2:setVisible(self.bOpenQuestion)
  self.view.widgets.txt_question_desc_1:setVisible(self.bOpenQuestion)
  self.view.widgets.txt_question_desc_2:setVisible(self.bOpenQuestion)
  self.model:SetQuestionSwitch(self.bOpenQuestion)
  self:CheckIsShowOkBtn()
end

function MiniUISetPasswordCtrl:OnBtnUnameBackClick()
  self.view:SetControllerIndex(1)
end

function MiniUISetPasswordCtrl:OnShow()
  self.view:OnShow()
  standReportEvent("27", "PASSWORD_SETTING_POPUP_TOP", "-", "view")
  local code = self.model.incommingParam and self.model.incommingParam.code
  if code then
    self.model:SetVCCode(code)
  end
  local uin = self.model:GetCurUin()
  if self.model.incommingParam and self.model.incommingParam.ShowType then
    self.model:SetActivateType(self.model.incommingParam.ShowType)
    self.view.widgets.txt_uname:setVisible(false)
    self.view.widgets.txt_uname_title:setVisible(false)
  end
  if self.model.incommingParam and self.model.incommingParam.uin then
    uin = self.model.incommingParam.uin
    self.model:SetCurUin(uin)
  end
  self.model:SetCloseCallbackFunc()
  self.view:SetCurUinUI(uin)
  self.view:InitQuestionList()
  self:OnBtnSwitchClick()
  self:ShowQuestionSwitch(uin)
end

function MiniUISetPasswordCtrl:ShowQuestionSwitch(uin)
  local function reqQuestionStatus()
    local code, info = AccountManager:question_check(uin)
    
    print("question_check code,info = ", uin, code, info)
    if code == ErrorCode.OK then
      self.view.widgets.btn_switch:setVisible(false)
      self.view.widgets.txt_switch_tips:setVisible(false)
    else
      self.view.widgets.btn_switch:setVisible(true)
      self.view.widgets.txt_switch_tips:setVisible(true)
    end
  end
  
  if threadpool.running then
    reqQuestionStatus()
  else
    threadpool:work(function()
      reqQuestionStatus()
    end)
  end
end

function MiniUISetPasswordCtrl:Refresh()
end

function MiniUISetPasswordCtrl:OnRemove()
end

function MiniUISetPasswordCtrl:OnBtnCloseClick()
  GetInst("MiniUIManager"):CloseUI("MiniUISetPasswordAutoGen")
end

function MiniUISetPasswordCtrl:finish(bNeedRefreshParent)
  local cbfunc = self.model:GetCloseCallbackFunc()
  if cbfunc then
    cbfunc(bNeedRefreshParent)
  end
  self:OnBtnCloseClick()
end
