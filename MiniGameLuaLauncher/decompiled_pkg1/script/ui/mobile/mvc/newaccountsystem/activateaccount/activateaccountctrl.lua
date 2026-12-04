local ActivateAccountCtrl = Class("ActivateAccountCtrl", ClassList.UIBaseCtrl)

function ActivateAccountCtrl:Create(param)
  return ClassList.ActivateAccountCtrl.new(param)
end

function ActivateAccountCtrl:Init(param)
  self.define.ActivateType = {
    Activate = "Activate",
    Email = "Email",
    Mobile = "Mobile"
  }
  self.enableEscapeClose = true
end

function ActivateAccountCtrl:Start()
end

function ActivateAccountCtrl:Refresh()
end

function ActivateAccountCtrl:Reset()
  self.model:Reset()
  self.view:Reset()
end

function ActivateAccountCtrl:ShowUI(showType, code, uin)
  standReportEvent("27", "PASSWORD_SETTING_POPUP_TOP", "-", "view")
  if code then
    self.model:SetVCCode(code)
  end
  self.model:SetActivateType(showType)
  self.model:SetCurUin(uin)
  self.view:SetCurUinUI(uin)
end

function ActivateAccountCtrl:CloseBtn_OnClick()
  standReportEvent("27", "PASSWORD_SETTING_POPUP_TOP", "close", "click")
  GetInst("UIManager"):Close(self.define.uiName)
  ClearReturnEvent()
end

function ActivateAccountCtrl:ReturnBtn_OnClick()
  standReportEvent("27", "PASSWORD_SETTING_POPUP_TOP", "close", "click")
  GetInst("UIManager"):Close(self.define.uiName)
  PopEventHandle()
end

function ActivateAccountCtrl:CheckIsShowOkBtn()
  local password = self.view:GetPasswordText()
  local repassword = self.view:GetRePasswordText()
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
  self.view:SetOkBtnStatus(true)
end

function ActivateAccountCtrl:OKBtn_OnClick()
  local netState = GetClientInfo():getNetworkState()
  if netState == 0 then
    ShowGameTips(GetS(161), 3)
    return
  end
  local password = self.model:GetPassWord()
  local IDList = GetQuestionIDList()
  local question1 = self.model:GetQuePassWordQue(1)
  local question2 = self.model:GetQuePassWordQue(2)
  local answer1 = self.model:GetQuePassWordPW(1)
  local answer2 = self.model:GetQuePassWordPW(2)
  local result, tipId = self:CheckPasswordStandard(password)
  if result ~= 0 then
    return
  end
  if question1 == 0 or question2 == 0 then
    return
  end
  if answer1 == "" or answer2 == "" then
    return
  end
  local saveData = {
    Question1 = GetS(IDList[question1]),
    Question2 = GetS(IDList[question2]),
    Answer1 = answer1,
    Answer2 = answer2,
    Password = password
  }
  local question1ID = IDList[question1]
  local question2ID = IDList[question2]
  local uin = self.model:GetCurUin()
  local activateType = self.model:GetActivateType()
  local activateCode = self.model:GetVCCode()
  if activateType == self.define.ActivateType.Activate then
    activateCode = ""
  end
  uin = getLongUin(uin)
  local result, bindNickName
  ShowNoTransparentLoadLoop()
  if activateType == self.define.ActivateType.Email then
    if question1ID ~= 0 and question2ID ~= 0 then
      print("reset_passwd_by_email0")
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
    else
      result, bindNickName = AccountManager:reset_passwd_by_email(uin, password, activateCode)
    end
  elseif activateType == self.define.ActivateType.Mobile then
    if question1ID ~= 0 and question2ID ~= 0 then
      result, bindNickName = AccountManager:bindAccount(uin, password, activateCode, {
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
    else
      result, bindNickName = AccountManager:bindAccount(uin, password, activateCode)
    end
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
    Log("q1" .. question1ID .. "   " .. question2ID)
    getglobal("LobbyFrameAccountBtn"):Hide()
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
  elseif GetClientInfo():GetAppId() == 110 and AccountManager:isBindAccount() then
    text = GetS(3103)
    self:CloseBtn_OnClick()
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
      self:CloseBtn_OnClick()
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
          self:CloseBtn_OnClick()
        end
        checkNewLoginFunc()
      end
      
      MessageBox(24, GetS(9163), callback)
    else
      print(" reset  passwd ok 222")
      if not MINIW__CheckHasPermission(DevicePermission_WriteExternalStorage) then
        MessageBox(24, GetS(50213))
      else
        MessageBox(24, GetS(9164), function()
          checkNewLoginFunc()
        end)
      end
      getglobal("MessageBoxFrame"):SetClientString("\228\191\157\229\173\152\229\175\134\231\160\129\229\136\176\230\156\172\229\156\176")
    end
  end
  ShowPhtoneBindingAwardFrame()
end

function ActivateAccountCtrl:SavePassword2File(uin, bindNickName, saveData)
  local uin = uin or GetMyUin()
  local nickName = bindNickName or AccountManager:getNickName()
  local saveData = saveData or self.model:GetSaveData()
  local digital_pw = GetS(3073)
  local str_q1 = GetS(9027) .. "1"
  local str_q2 = GetS(9027) .. "2"
  local str_a = GetS(9026)
  Log("SavePassword2File: Password = " .. saveData.Password)
  if GetClientInfo():isPC() then
    Log("111")
    local prefix = GetClientInfo():GetPCDesktopDir()
    if prefix then
      local fileName = "MiniPassword"
      local title = nickName .. GetS(9167)
      local path = prefix .. "/" .. fileName .. ".txt"
      local content = title .. "\n" .. GetS(4484) .. ": " .. uin .. "\n" .. digital_pw .. ": " .. saveData.Password .. "\n" .. str_q1 .. ": " .. saveData.Question1 .. "\n" .. str_a .. ": " .. saveData.Answer1 .. "\n" .. str_q2 .. ": " .. saveData.Question2 .. "\n" .. str_a .. ": " .. saveData.Answer2
      Log("path = " .. path .. ", content = " .. content)
      local ff = io.open(path, "w+")
      if ff then
        Log("OK")
        ff:write(content)
        ff:close()
        MessageBox(4, GetS(9165))
      end
    end
    self:CloseBtn_OnClick()
  else
    Log("222")
    if not MINIW__CheckHasPermission(DevicePermission_WriteExternalStorage) then
      local title = nickName .. GetS(9167)
      local content = title .. "\n" .. GetS(4484) .. ": " .. uin .. "\n" .. digital_pw .. ": " .. saveData.Password .. "\n" .. str_q1 .. ": " .. saveData.Question1 .. "\n" .. str_a .. ": " .. saveData.Answer1 .. "\n" .. str_q2 .. ": " .. saveData.Question2 .. "\n" .. str_a .. ": " .. saveData.Answer2
      GetClientInfo():clickCopy(content)
      ShowGameTips(GetS(50626))
    else
      SetSnapshottypeValue(100)
      SnapshotForShare:requestSaveSnapshot()
    end
  end
end

function ActivateAccountCtrl:QuestionTemplate_OnClick()
  local id = this:GetClientID()
  self.model:SetSelectQue(id)
  local curQuestion = self.model:GetCurQuestion()
  self.model:SetQuePassWordQue(curQuestion, id)
  self.view:UpdateQuestionText(curQuestion, id)
  self.view:SetOkBtnStatus(false)
end

function ActivateAccountCtrl:QuestionDropDownBtn_OnClick()
  local id = this:GetClientID()
  local fid = id == 1 and 2 or 1
  local selectQue = self.model:GetSelectQue()
  self.view:ShowOrHideQuestionPanel(id, fid, selectQue)
  self.model:SetCurQuestion(id)
end

function ActivateAccountCtrl:PasswordTips_OnShow()
  local parentName = this:GetParent()
  self.view:ShowPasswordTips(parentName)
end

function ActivateAccountCtrl:PasswordTips_OnHide()
  self.view:HidePasswordTips()
end

function ActivateAccountCtrl:PasswordEdit_OnFocusLost()
  local id = this:GetClientID()
  local pw = self.view:GetPasswordText()
  local result, rule = self:CheckPasswordStandard(pw)
  self.view:SetPasswordRuleText(1, rule)
  if result == 0 then
    if id == 1 then
      self.view:SetOkBtnStatus(false)
      self.view:ShowOrHideRePassworldEdit(true)
      self.model:SetPassWord("")
    else
      local pw2 = self.view:GetRePasswordText()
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
    self.view:ShowOrHideRePassworldEdit(false)
    self.model:SetPassWord("")
    self.view:SetOkBtnStatus(false)
  end
end

function ActivateAccountCtrl:PasswordEdit_OnEnterPressed()
  SetCurEditBox("ActivateAccountPassWordRepeatPWEdit")
end

function ActivateAccountCtrl:PasswordEdit_OnTabPressed()
  SetCurEditBox("ActivateAccountPassWordRepeatPWEdit")
end

function ActivateAccountCtrl:CheckPasswordStandard(password)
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
  if #password < 8 then
    return 3, 32117
  end
  if password and 8 <= #password and #password <= 12 and 2 <= havecount then
    if havecount == 2 then
      return 0, 32118
    else
      return 0, 32119
    end
  end
end

function ActivateAccountCtrl:QuestionEdit_OnFocusLost()
  local id = this:GetClientID()
  local pw = this:GetText()
  if 8 <= #pw then
    self.model:SetQuePassWordPW(id, pw)
    self.view:SetQuestionRuleText(id)
    self:CheckIsShowOkBtn()
  else
    self.view:SetQuestionRuleText(id, 32120)
    self.view:SetOkBtnStatus(false)
  end
end

function ActivateAccountCtrl:QuestionEdit_OnEnterPressed()
  local name = this:GetName()
  SetCurEditBox(name)
end

function ActivateAccountCtrl:QuestionEdit_OnTabPressed()
  local name = this:GetName()
  SetCurEditBox(name)
end
