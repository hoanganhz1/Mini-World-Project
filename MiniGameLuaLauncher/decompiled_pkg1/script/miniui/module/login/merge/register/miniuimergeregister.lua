local MiniUIMergeRegister = Class("MiniUIMergeRegister", ClassList.MiniUICommonNodeClass)
F12_RELOAD("MiniUIMergeRegister")

function MiniUIMergeRegister:onLoad()
  if not self.rootNode then
    return
  end
  self.enableEscapeClose = true
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.model = ClassList.MiniUIMergeRegisterModel:new()
  self.view = ClassList.MiniUIMergeRegisterView:new()
  self.view.rootNode = self.rootNode
  self.view.owner = self
  self.view:onLoad()
end

function MiniUIMergeRegister:init(param)
  if not self.rootNode then
    return
  end
  self.define = {}
  self.define.ShowType = {
    MinilobbyRegister = "MinilobbyRegister",
    MinilobbySetting = "MinilobbySetting"
  }
  self.define.SucessText = GetS(1000100)
  self.model:init(param)
  self.view:init()
end

function MiniUIMergeRegister:onShow()
  self:setOperateUI(true)
end

function MiniUIMergeRegister:onHide()
  self:setOperateUI(false)
end

function MiniUIMergeRegister:onRemove()
  self:setOperateUI(false)
end

function MiniUIMergeRegister:unRegister()
end

function MiniUIMergeRegister:onClickButtonClose(obj, context)
  LoginManager:ClearReturnEvent()
  GetInst("MiniUIManager"):CloseUI("MiniUIMergeRegister")
end

function MiniUIMergeRegister:onBtnReturnClick(obj, context)
  self:onClickButtonClose()
end

function MiniUIMergeRegister:onBtnSubmitClick(obj, context)
  local name = self.view:getAccountText()
  local code, errStrId, defaultStr = LoginManager:CheckMergeAccountValid(name)
  if not name or 0 ~= code then
    ShowGameTips(GetTextByID(errStrId, defaultStr))
    return
  end
  local pw = self.view:getPasswordText()
  if pw then
    local result, tipId = LoginManager:CheckPasswordValid(pw)
    if result == 0 then
      local pw2 = self.view:getPasswordText2()
      if pw ~= pw2 then
        self.view:showTips(2, 1000105)
        return
      elseif pw == pw2 then
        self.view:showTips(2)
      end
    else
      self.view:showTips(2, tipId)
      return
    end
  else
    self.view:showTips(1, tipId)
    return
  end
  local saveData = {MergeAccountName = name, Password = pw}
  local showType = self.model:getUIType()
  if showType == self.define.ShowType.MinilobbyRegister then
    standReportEvent("10000", "REGISTER_PAGE", "Submit", "click")
    LoginManager.reportData.clickTime = os.time()
    LoginManager.reportData.loginType = 5
    LoginManager.reportData.accountType = 2
    if LoginManager:InterruptPrivatePolicyCheck() then
      return
    end
    if IsOffline() then
      EnterStandAloneMode(50282, nil, ETechRecordCode.Bad_Network)
      return
    end
    if LoginForceRealNameIns then
      LoginForceRealNameIns:PreSetAuthInfo()
    end
    if not LoginManager:InnerLoginPreDoing() or false == LoginManager:InnerLoginPreDoing() then
      return
    end
    local nickname = DefMgr:getRandomName(0)
    local accountInfo = {
      accountType = LoginManager.EAccountType.Merge,
      account = name,
      password = pw
    }
    self.model:setPassword(pw)
    local merge_service = LoginManager:GetMergeService()
    merge_service:MergeRegister(accountInfo)
  else
    LoginManager:NotifyCustomEvent(LoginManager.EVENT_ACCOUNT_UPGRADE_SET_PASSWORD, saveData)
  end
end

function MiniUIMergeRegister:SetSubmitCallback(func)
  self.model:SetSaveFuncCallback(func)
end

function MiniUIMergeRegister:CallSubmitCallback(isBySaveBtn)
  local func = self.model:getSaveFuncCallback()
  if func and type(func) == "function" then
    func(isBySaveBtn)
  end
  self.model:setSaveFuncCallback(nil)
end

function MiniUIMergeRegister:onSubmitCallback(uin_Deprecated)
  local data = {}
  data.uin = getShortUin(uin)
  data.password = self.model:getPassword()
  self.view:updateSelectdIndex(1)
  local textTitle = string.format(self.define.SucessText, tostring(data.uin), tostring(data.password))
  self.view:updateSuccessText(textTitle, {
    uin = tostring(data.uin),
    password = tostring(data.password)
  }, self.model:getUIType())
end

function MiniUIMergeRegister:onBtnWClick(obj, context)
  standReportEvent("10000", "REGISTER_PAGE", "NoSave", "click")
  self:onClickButtonClose()
  self:CallSubmitCallback(false)
end

function MiniUIMergeRegister:onBtnO2Click(obj, context)
  standReportEvent("10000", "REGISTER_PAGE", "Save", "click")
  GetInst("MergeAccountMgr"):SaveMergeAccount2File(AccountManager:getUin(), AccountManager:getNickName(), self.model:getPassword())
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

function MiniUIMergeRegister:CheckAccountValid(accountName)
  if #accountName < 8 or 16 < #accountName then
    return -1, 1000090
  end
  local hasNumber = true
  local hasChara
  for i = 1, #accountName do
    local charcode = tonumber(string.byte(accountName, i, i))
    if 48 <= charcode and charcode <= 57 then
    elseif 65 <= charcode and charcode <= 90 then
    elseif 87 <= charcode and charcode <= 122 then
    else
      return -1
    end
  end
  return 0
end
