local MiniUIActivateAccountMain = Class("MiniUIActivateAccountMain", ClassList.MiniUICommonNodeClass)
local ENUM_INPUT_TYPE = {
  USERNAME = 1,
  PASSWORD = 2,
  CONFIRM_PASSWORD = 3
}
F12_RELOAD("MiniUIActivateAccountMain")

function MiniUIActivateAccountMain:onLoad()
  if not self.rootNode then
    return
  end
  self.enableEscapeClose = true
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.model = ClassList.MiniUIActivateAccountModel:new()
  self.view = ClassList.MiniUIActivateAccountView:new()
  self.view.rootNode = self.rootNode
  self.view:onLoad()
  self:registerEventCallbacks()
end

function MiniUIActivateAccountMain:init(param)
  if not self.rootNode then
    return
  end
  self.define = {}
  self.define.ShowType = {
    MinilobbyRegister = "MinilobbyRegister",
    MinilobbySetting = "MinilobbySetting"
  }
  self.define.SucessText = GetS(1000100)
  if LoginService:UseLoginV2() then
    self.view:setSelectIndex(4)
  else
    self.view:setSelectIndex(0)
  end
  self.model:init(param)
  self.view:init()
  self:updateUIType()
end

function MiniUIActivateAccountMain:onShow()
  self:setOperateUI(true)
end

function MiniUIActivateAccountMain:onHide()
  self:setOperateUI(false)
end

function MiniUIActivateAccountMain:onRemove()
  self:setOperateUI(false)
end

function MiniUIActivateAccountMain:unRegister()
end

function MiniUIActivateAccountMain:registerEventCallbacks()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_returnTop, UIEventType_Click, function(obj, context)
    self:onClickButtonClose(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_closeTop, UIEventType_Click, function(obj, context)
    self:onClickButtonClose(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.closeBtn, UIEventType_Click, function(obj, context)
    self:onClickButtonClose(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_return, UIEventType_Click, function(obj, context)
    self:onBtnReturnClick(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.closeBtn2, UIEventType_Click, function(obj, context)
    self:onClickButtonClose(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_return2, UIEventType_Click, function(obj, context)
    self:onBtnReturnClick(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.closeBtn3, UIEventType_Click, function(obj, context)
    self:onClickButtonClose(obj, context)
    self:CallSubmitCallback()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_return3, UIEventType_Click, function(obj, context)
    self:onBtnReturnClick(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_ok_Step1, UIEventType_Click, function(obj, context)
    self:onBtnNextClick(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_ok_Step2, UIEventType_Click, function(obj, context)
    self:onBtnSubmitClick(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_question_1, UIEventType_Changed, function(obj, context)
    self:onCheckButtonChanged(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_question_2, UIEventType_Changed, function(obj, context)
    self:onSecCheckButtonChanged(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.input_answer_1, UIEventType_GainFocus, function(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.input_answer_1, UIEventType_KeyReturn, function(obj, context)
    self:onInputAnswerPWD(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.input_answer_2, UIEventType_GainFocus, function(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.input_answer_2, UIEventType_KeyReturn, function(obj, context)
    self:onInputAnswerPWD2(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_w, UIEventType_Click, function(obj, context)
    self:onBtnWClick(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_o2, UIEventType_Click, function(obj, context)
    self:onBtnO2Click(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_bindMail, UIEventType_Click, function(obj, context)
    self:onBtnBindMailClick(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_saveAlbum, UIEventType_Click, function(obj, context)
    self:onBtnSaveAlbumClick()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_username_close, UIEventType_Click, function(obj, context)
    self:onClickButtonClose(obj, context)
    self:CallSubmitCallback()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.input_username, UIEventType_LostFocus, function(obj, context)
    local text = obj:getText()
    text = ChangeLegalUserName(text)
    obj:setText(text)
    self:checkUserName(text)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.input_username, UIEventType_GainFocus, function(obj, context)
    self:showInputErrorTips(false, ENUM_INPUT_TYPE.USERNAME)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.input_account, UIEventType_LostFocus, function(obj, context)
    self:OnInputAccountFoucsLostListerer()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.input_account, UIEventType_GainFocus, function(obj, context)
    self:showInputErrorTips(false, ENUM_INPUT_TYPE.PASSWORD)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.input_password, UIEventType_LostFocus, function(obj, context)
    self:OnInputPasswdFoucsLostListerer()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.input_password, UIEventType_GainFocus, function(obj, context)
    self:showInputErrorTips(false, ENUM_INPUT_TYPE.CONFIRM_PASSWORD)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_username_submit, UIEventType_Click, function(obj, context)
    self:onBtnUserNameSubmitClick(obj, context)
  end)
end

function MiniUIActivateAccountMain:OnInputAccountFoucsLostListerer()
  local text = self.view.input_account:getText()
  local result, tips = self:checkInputIllegal(text, ENUM_INPUT_TYPE.PASSWORD)
  if text and text ~= "" and result then
    self:showInputErrorTips(true, ENUM_INPUT_TYPE.PASSWORD, tips)
  else
    self:showInputErrorTips(false, ENUM_INPUT_TYPE.PASSWORD, "")
  end
  self:OnInputPasswdFoucsLostListerer()
end

function MiniUIActivateAccountMain:OnInputPasswdFoucsLostListerer()
  local text = self.view.input_password:getText()
  local result, tips = self:checkInputIllegal(text, ENUM_INPUT_TYPE.CONFIRM_PASSWORD)
  if text and text ~= "" and result then
    self:showInputErrorTips(true, ENUM_INPUT_TYPE.CONFIRM_PASSWORD, tips)
  else
    self:showInputErrorTips(false, ENUM_INPUT_TYPE.CONFIRM_PASSWORD, "")
  end
end

function MiniUIActivateAccountMain:onBtnSaveAlbumClick()
  standReportEvent("10000", "REGISTER_PAGE", "Save", "click")
  self:SaveUserName2File(uin, bindNickName, saveData)
  if GetClientInfo():isAndroid() or GetClientInfo():isApple() then
    threadpool:delay(3, function()
      self:onClickButtonClose()
      self:CallSubmitCallback()
    end)
  else
    self:onClickButtonClose()
    self:CallSubmitCallback()
  end
end

function MiniUIActivateAccountMain:SaveUserName2File(uin, bindNickName, passwd)
  local uin = uin or GetMyUin()
  local nickName = bindNickName or AccountManager:getNickName() or ""
  local password = passwd or self.model:getPassWord()
  local username = self.model:getUserName()
  local digital_pw = GetS(3073)
  local str_uname = GetS(55479)
  if nickName ~= "" then
    nickName = nickName .. " "
  end
  if GetClientInfo():isPC() then
    local prefix = GetClientInfo():GetPCDesktopDir()
    if prefix then
      local fileName = "MiniPassword"
      local title = nickName .. GetS(9167)
      local path = prefix .. "/" .. fileName .. ".txt"
      local content = title .. "\n" .. GetS(4484) .. ": " .. uin .. "\n" .. digital_pw .. ": " .. password .. "\n" .. str_uname .. " " .. username .. "\n"
      print("MiniUIActivateAccountMain:title = ", title)
      print("MiniUIActivateAccountMain:content = ", content)
      print("MiniUIActivateAccountMain:path = ", path)
      Log("path = " .. path .. ", content = " .. content)
      local ff = io.open(path, "w+")
      if ff then
        Log("OK")
        ff:write(content)
        ff:close()
        MessageBox(4, GetS(9165))
      end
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
  elseif GetClientInfo():isApple() then
    if not MINIW__CheckHasPermission(DevicePermission_WriteExternalStorage) then
      local title = nickName .. GetS(9167)
      local content = title .. "\n" .. GetS(4484) .. ": " .. uin .. "\n" .. digital_pw .. ": " .. password .. "\n" .. str_uname .. ": " .. username .. "\n"
      GetClientInfo():clickCopy(content)
      ShowGameTips(GetS(50626))
    else
      self:SaveSnapshot()
    end
  else
    self:SaveSnapshot()
  end
end

function MiniUIActivateAccountMain:SaveSnapshot()
  SetSnapshottypeValue(100)
  SnapshotForShare:requestSaveSnapshot(1)
  threadpool:work(function()
    local i = 1
    while 1 < 10 do
      if SnapshotForShare:isSnapshotFinished() then
        ShowLoginTips(GetS(9166), function()
          self:OnBtnCloseClick()
        end)
        return
      end
      threadpool:wait(0.1)
      i = i + 1
    end
  end)
end

function MiniUIActivateAccountMain:onBtnUserNameSubmitClick(obj, context)
  local userNameTxt = self.view:getUserNameText()
  local accountTxt = self.view:getAccountText()
  local passwordTxt = self.view:getPasswordText()
  local isNil = false
  if userNameTxt == "" then
    self:showInputErrorTips(true, ENUM_INPUT_TYPE.USERNAME, "")
    isNil = true
  end
  if accountTxt == "" then
    self:showInputErrorTips(true, ENUM_INPUT_TYPE.PASSWORD, "")
    isNil = true
  end
  if passwordTxt == "" then
    self:showInputErrorTips(true, ENUM_INPUT_TYPE.CONFIRM_PASSWORD, "")
    isNil = true
  end
  if isNil then
    return
  end
  if not self:checkUserName(userNameTxt) then
    return
  end
  if accountTxt then
    local pw = accountTxt
    local result, tipId = CheckPasswordStandard(pw)
    if result == 0 then
      local pw2 = passwordTxt
      if pw ~= pw2 then
        self.model:setPassWord("")
      elseif pw == pw2 then
        self.model:setPassWord(pw)
        self.model:setSelectdIndex(1)
        local username = userNameTxt
        LoginService:doRegister({
          regType = LoginService.RegisterType.Uname,
          uname = username,
          passwd = pw
        })
      end
    end
  else
    self.model:setPassWord("")
    return
  end
end

function MiniUIActivateAccountMain:onBtnBindMailClick(obj, context)
  local function callback(type)
    print("onBtnBindMailClick callback type = ", type)
    
    LoginService:EnterCreateRole()
  end
  
  OpenNewAlertPhoneBindPanel("Email", "Bind", 2, nil, callback)
  self:onClickButtonClose()
end

function MiniUIActivateAccountMain:checkUserName(text)
  if not text or text == "" then
    return false
  end
  local result, tips = self:checkInputIllegal(text, ENUM_INPUT_TYPE.USERNAME)
  if result then
    self:showInputErrorTips(true, ENUM_INPUT_TYPE.USERNAME, tips)
    return false
  else
    self:showInputErrorTips(false, ENUM_INPUT_TYPE.USERNAME, "")
  end
  threadpool:work(function()
    if not self:serverCheckUserNameOnly(text) then
      print("showCheckUserNameTips ", os.time())
      self:showInputErrorTips(true, ENUM_INPUT_TYPE.USERNAME, GetS(1000111))
      return false
    else
      self.model:setUserName(text)
      return true
    end
  end)
  return true
end

function MiniUIActivateAccountMain:serverCheckUserNameOnly(text)
  local result = LoginService:CheckUserNameLegal(text)
  print("serverCheckUserNameOnly result = ", result)
  return result
end

function MiniUIActivateAccountMain:checkInputIllegal(text, inputType)
  print("checkInputIllegal text = ", text, inputType)
  if not text or text == "" then
    return
  end
  if inputType == ENUM_INPUT_TYPE.USERNAME then
    if not CheckUserNameInput(text) then
      return true, GetS(55501)
    end
  else
    if inputType == ENUM_INPUT_TYPE.CONFIRM_PASSWORD then
      local password = self.view.input_account:getText()
      local confirmPassword = self.view.input_password:getText()
      if password ~= confirmPassword then
        return true, GetS(1000105)
      end
    end
    if #text < 8 or 16 < #text then
      return true, GetS(1000090)
    end
    return CheckPasswordStandardV2(text)
  end
  return false
end

function MiniUIActivateAccountMain:showInputErrorTips(bShow, showType, text)
  if showType == ENUM_INPUT_TYPE.USERNAME then
    self.view.img_errtips_username:setVisible(bShow)
    self.view.txt_errtips_username:setVisible(bShow)
    if text then
      self.view.txt_errtips_username:setText(text)
    end
  elseif showType == ENUM_INPUT_TYPE.PASSWORD then
    self.view.img_errtips_account:setVisible(bShow)
    self.view.txt_errtips_account:setVisible(bShow)
    if text then
      self.view.txt_errtips_account:setText(text)
    end
  elseif showType == ENUM_INPUT_TYPE.CONFIRM_PASSWORD then
    self.view.img_errtips_password:setVisible(bShow)
    self.view.txt_errtips_password:setVisible(bShow)
    if text then
      self.view.txt_errtips_password:setText(text)
    end
  end
end

function MiniUIActivateAccountMain:onCheckButtonChanged(obj, context)
  local selected = obj:isSelected()
  if selected then
    local IDList = GetQuestionIDList()
    local question = self.model:getQuePassWordQue(2)
    
    local function callback(obj, context)
      local question = obj:getText()
      self.model:setQuePassWordQue(1, question)
      self.view.btn_question_1:setText(question)
      self.view.btn_question_1:setTitleColor({
        r = 70,
        g = 71,
        b = 80
      })
    end
    
    self.view:showPopupMenu(obj, context, IDList, question, callback)
  end
end

function MiniUIActivateAccountMain:onSecCheckButtonChanged(obj, context)
  local selected = obj:isSelected()
  if selected then
    local IDList = GetQuestionIDList()
    local question = self.model:getQuePassWordQue(1)
    
    local function callback(obj, context)
      local question = obj:getText()
      self.model:setQuePassWordQue(2, question)
      self.view.btn_question_2:setText(question)
      self.view.btn_question_2:setTitleColor({
        r = 70,
        g = 71,
        b = 80
      })
    end
    
    self.view:showSecPopupMenu(obj, context, IDList, question, callback)
  end
end

function MiniUIActivateAccountMain:onClickButtonClose(obj, context)
  LoginManager:ClearReturnEvent()
  GetInst("MiniUIManager"):CloseUI("MiniUIActivateAccountMain")
  LoginManager:PopHideUI()
end

function MiniUIActivateAccountMain:onBtnReturnClick(obj, context)
  local select_index = self.view:getSelectdIndex()
  print("testSelectedIndex onBtnReturnClick index = ", select_index)
  if 1 <= select_index and select_index < 3 then
    select_index = select_index - 1
    self.view:updateSelectdIndex(select_index)
  else
    LoginManager:PopEventHandle()
    GetInst("MiniUIManager"):CloseUI("MiniUIActivateAccountMain")
  end
  LoginManager:PopHideUI()
end

function MiniUIActivateAccountMain:CheckQuestionAnswer(text)
  text = text or ""
  if 8 <= #text then
    return true
  end
  return false, 32120
end

function MiniUIActivateAccountMain:onInputAnswerPWD(obj, context)
  local pw = self.view:getInputAnswerText(1)
  local result, tipId = self:CheckQuestionAnswer(pw)
  if result then
    self.model:setQuePassWordPW(1, pw)
  else
    self.model:setQuePassWordPW(1, "")
    self.view:showTips(1, tipId)
  end
end

function MiniUIActivateAccountMain:onInputAnswerPWD2(obj, context)
  local pw = self.view:getInputAnswerText(2)
  local result, tipId = self:CheckQuestionAnswer(pw)
  if result then
    self.model:setQuePassWordPW(2, pw)
  else
    self.model:setQuePassWordPW(2, "")
    self.view:showTips(2, tipId)
  end
end

function MiniUIActivateAccountMain:onBtnNextClick(obj, context)
  standReportEvent("10000", "REGISTER_PAGE", "Next", "click")
  if self.view:getAccountText() then
    local pw = self.view:getPaswdAccText()
    local result, tipId = CheckPasswordStandard(pw)
    if result == 0 then
      local pw2 = self.view:getPaswdPwText()
      if pw ~= pw2 then
        self.model:setPassWord("")
        self.view:showTips(2, 1126)
      elseif pw == pw2 then
        self.model:setPassWord(pw)
        self.view:showTips(2)
        self.model:setSelectdIndex(1)
        self.view:updateSelectdIndex(1)
      end
    else
      self.view:showTips(2, tipId)
    end
  else
    self.model:setPassWord("")
    self.view:showTips(1, tipId)
    return
  end
end

function MiniUIActivateAccountMain:onUserNameRegisterCallback(data, code)
  print("MiniUIActivateAccountMain:dealUserNameRegister ret,code = ", data, code)
  local ok, ret = pcall(JSON.decode, JSON, data)
  if ret.code == 0 then
    LoginManager:OnUserNameRegisterResult(ret.code, ret.data)
  end
end

function MiniUIActivateAccountMain:onBtnSubmitClick(obj, context)
  local password = self.model:getPassWord()
  local question1 = self.model:getQuePassWordQue(1)
  local question2 = self.model:getQuePassWordQue(2)
  local answer1 = self.view.input_answer_1:getText()
  local answer2 = self.view.input_answer_2:getText()
  self.model:setQuePassWordPW(1, answer1)
  self.model:setQuePassWordPW(2, answer2)
  local result, tipId = CheckPasswordStandard(password)
  if result ~= 0 then
    self.view:showTips(1, tipId)
    return
  end
  if question1 == "" or question2 == "" then
    return
  end
  local result, tipId = self:CheckQuestionAnswer(answer1)
  if not result then
    self.view:showTips(1, tipId)
    return
  end
  local result, tipId = self:CheckQuestionAnswer(answer2)
  if not result then
    self.view:showTips(1, tipId)
    return
  end
  local saveData = {
    Question1 = question1,
    Question2 = question2,
    Answer1 = answer1,
    Answer2 = answer2,
    Password = password
  }
  local showType = self.model:getUIType()
  if showType == self.define.ShowType.MinilobbyRegister then
    standReportEvent("10000", "REGISTER_PAGE", "Submit", "click")
    LoginManager.reportData.clickTime = os.time()
    LoginManager.reportData.loginType = 5
    LoginManager.reportData.accountType = 2
    LoginManager:NotifyCustomEvent(LoginManager.EVENT_REGISTERED, saveData)
  else
    LoginManager:NotifyCustomEvent(LoginManager.EVENT_ACCOUNT_UPGRADE_SET_PASSWORD, saveData)
  end
  self.model:setSaveData(saveData)
end

function MiniUIActivateAccountMain:SetSubmitCallback(func)
  self.model:SetSaveFuncCallback(func)
end

function MiniUIActivateAccountMain:CallSubmitCallback(isBySaveBtn)
  local func = self.model:GetSaveFuncCallback()
  if func and type(func) == "function" then
    func(isBySaveBtn)
  end
  self.model:SetSaveFuncCallback(nil)
end

function MiniUIActivateAccountMain:onSubmitCallback(uin_Deprecated)
  if LoginService:UseLoginV2() then
    local data = {}
    data.uin = AccountManager:getDisplayUin() or "0"
    data.password = self.model:getPassWord()
    data.username = self.model:getUserName()
    self.model:setSelectdIndex(3)
    self.view:updateSelectdIndex(3)
    self.view:updateUserNameRegSuccText({
      uin = tostring(data.uin),
      password = tostring(data.password),
      username = tostring(data.username)
    })
  else
    self:onSubmitCallback2(uin_Deprecated)
  end
end

function MiniUIActivateAccountMain:onSubmitCallback2(uin_Deprecated)
  local data = {}
  data.uin = AccountManager:getDisplayUin() or "0"
  data.password = self.model:getPassWord()
  data.question1 = self.model:getQuePassWordQue(1)
  data.question2 = self.model:getQuePassWordQue(2)
  data.answer1 = self.model:getQuePassWordPW(1)
  data.answer2 = self.model:getQuePassWordPW(2)
  self.model:setSelectdIndex(2)
  self.view:updateSelectdIndex(2)
  local textTitle = string.format(self.define.SucessText, tostring(data.uin), tostring(data.password))
  self.view:updateSucessText(textTitle, {
    uin = tostring(data.uin),
    password = tostring(data.password),
    question1 = tostring(data.question1),
    answer1 = tostring(data.answer1),
    question2 = tostring(data.question2),
    answer2 = tostring(data.answer2)
  }, self.model:getUIType())
end

function MiniUIActivateAccountMain:onBtnWClick(obj, context)
  standReportEvent("10000", "REGISTER_PAGE", "NoSave", "click")
  self:onClickButtonClose()
  self:CallSubmitCallback(false)
end

function MiniUIActivateAccountMain:onBtnO2Click(obj, context)
  standReportEvent("10000", "REGISTER_PAGE", "Save", "click")
  self:SavePassword2File(uin, bindNickName, saveData)
  if GetClientInfo():isAndroid() or GetClientInfo():isApple() then
    threadpool:delay(3, function()
      self:onClickButtonClose()
      self:CallSubmitCallback()
    end)
  else
    self:onClickButtonClose()
    self:CallSubmitCallback()
  end
end

function MiniUIActivateAccountMain:SavePassword2File(uin, bindNickName, saveData)
  local uin = uin or GetMyUin()
  local nickName = bindNickName or AccountManager:getNickName()
  local saveData = saveData or self.model:getSaveData()
  local digital_pw = GetS(3073)
  local str_q1 = GetS(9027) .. "1"
  local str_q2 = GetS(9027) .. "2"
  local str_a = GetS(9026)
  Log("SavePassword2File: Password = " .. saveData.Password)
  if GetClientInfo():isPC() then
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
  elseif not MINIW__CheckHasPermission(DevicePermission_WriteExternalStorage) then
    local title = nickName .. GetS(9167)
    local content = title .. "\n" .. GetS(4484) .. ": " .. uin .. "\n" .. digital_pw .. ": " .. saveData.Password .. "\n" .. str_q1 .. ": " .. saveData.Question1 .. "\n" .. str_a .. ": " .. saveData.Answer1 .. "\n" .. str_q2 .. ": " .. saveData.Question2 .. "\n" .. str_a .. ": " .. saveData.Answer2
    GetClientInfo():clickCopy(content)
    ShowGameTips(GetS(50626))
  else
    SetSnapshottypeValue(100)
    SnapshotForShare:requestSaveSnapshot()
  end
end

function MiniUIActivateAccountMain:updateUIType()
  self.view:updateTitleText(self.model:getUIType())
end
