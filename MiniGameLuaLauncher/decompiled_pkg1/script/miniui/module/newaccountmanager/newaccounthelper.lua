local NewAccountHelper = Class("NewAccountHelper", ClassList.NewAccountBase)
local instance
NewAccountHelper.EVENT_COOL_TIME = "EVENT_COOL_TIME"
NewAccountHelper.ACCOUNT_TAG_PHONE = "ACCOUNT_TAG_PHONE"
NewAccountHelper.ACCOUNT_TAG_EMAIL = "ACCOUNT_TAG_EMAIL"
NewAccountHelper.ACCOUNT_TAG_QQ = "ACCOUNT_TAG_QQ"
NewAccountHelper.ACCOUNT_TAG_WECHAT = "ACCOUNT_TAG_WECHAT"
NewAccountHelper.FEATURE_NORMAL = "FEATURE_NORMAL"
NewAccountHelper.FEATURE_CHANGE = "FEATURE_CHANGE"
NewAccountHelper.FEATURE_FIND = "FEATURE_FIND"
NewAccountHelper.FEATURE_SUB_BIND = "FEATURE_SUB_BIND"
NewAccountHelper.FEATURE_SUB_UNBIND = "FEATURE_SUB_UNBIND"
NewAccountHelper.FEATURE_SUB_SAFELOGIN = "FEATURE_SUB_SAFELOGIN"
NewAccountHelper.FEATURE_SUB_SETSAFE = "FEATURE_SUB_SETSAFE"
NewAccountHelper.FEATURE_SUB_PASSWORD = "FEATURE_SUB_PASSWORD"
NewAccountHelper.FEATURE_SUB_UPLOADMAP = "FEATURE_SUB_UPLOADMAP"
NewAccountHelper.FEATURE_SUB_FIND = "FEATURE_SUB_FIND"
NewAccountHelper.FEATURE_SUB_VERIFY = "FEATURE_SUB_VERIFY"
NewAccountHelper.PASSWORD_TAG_NUMBER = "PASSWORD_TAG_NUMBER"
NewAccountHelper.PASSWORD_TAG_QUESTION = "PASSWORD_TAG_QUESTION"
NewAccountHelper.PASSWORD_SET = "PASSWORD_SET"
NewAccountHelper.PASSWORD_MODIFY = "PASSWORD_MODIFY"
NewAccountHelper.PASSWORD_RESET = "PASSWORD_RESET"
NewAccountHelper.FEATURE_BIND_CHANGE = "FEATURE_BIND_CHANGE"
NewAccountHelper.LOGIN_OFF_SURE = "LOGIN_OFF_SURE"
NewAccountHelper.LOGIN_OFF_FAIL = "LOGIN_OFF_FAIL"
NewAccountHelper.LOGIN_OFF_PW_NUMBER = "LOGIN_OFF_PW_NUMBER"
NewAccountHelper.LOGIN_OFF_PW_QUESTION = "LOGIN_OFF_PW_QUESTION"
NewAccountHelper.PASSWORD_NUMBER = {MIN = 8, MAX = 12}
NewAccountHelper.DLG_STRATA_BASE = FS_HIGH
NewAccountHelper.DLG_ORDER_BASE = 6010

function NewAccountHelper:GetInst()
  if not instance then
    instance = ClassList.NewAccountHelper.instance()
  end
  return instance
end

function NewAccountHelper:Init()
  self.data.viewEventHandlers = {}
  self.define.coolTime = 60
  self.data.DlgOrderList = {}
  self.data.DlgList = {}
  self.data.coolTimerHandler = 0
  self.data.coolTime = 0
  self.data.colTimeFunc = nil
  self.data.dlgClearLock = false
end

function NewAccountHelper:GetViewEventHandlers(uiName)
  local eventHandlers = self.data.viewEventHandlers[uiName]
  return eventHandlers
end

function NewAccountHelper:PushViewEventHandler(uiName, key, obj)
  local eventHandlers = self:GetViewEventHandlers(uiName)
  if not eventHandlers then
    self.data.viewEventHandlers[uiName] = {}
  end
  self.data.viewEventHandlers[uiName][key] = obj
end

function NewAccountHelper:PopViewEventHandler(uiName, key, obj)
  local eventHandlers = self:GetViewEventHandlers(uiName)
  if eventHandlers and eventHandlers[key] then
    GetInst("MiniUIEventDispatcher"):removeEventListener(eventHandlers[key], key)
    eventHandlers[key] = nil
  end
end

function NewAccountHelper:addViewEventListener(uiName, obj, eventType, func)
  if not (uiName and obj) or not eventType then
    return
  end
  local key = GetInst("MiniUIEventDispatcher"):addEventListener(obj, eventType, function(obj, context)
    if func then
      func(obj, context)
    end
  end)
  if key then
    self:PushViewEventHandler(uiName, key, obj)
  end
end

function NewAccountHelper:removeViewEventListener(uiName, obj)
  if not uiName or not obj then
    return
  end
  local eventHandlers = self:GetViewEventHandlers(uiName)
  if eventHandlers then
    for k, v in pairs(eventHandlers) do
      if v == obj then
        self:PopViewEventHandler(uiName, k, v)
        break
      end
    end
  end
end

function NewAccountHelper:RemoveAllViewEventListener(uiName)
  if not uiName then
    return
  end
  local eventHandlers = self:GetViewEventHandlers(uiName)
  if eventHandlers then
    for k, v in pairs(eventHandlers) do
      self:PopViewEventHandler(uiName, k, v)
    end
  end
end

function NewAccountHelper:SetDlgCloseLock(bLock)
  self.data.dlgClearLock = bLock or false
end

function NewAccountHelper:GetDlgCloseLock()
  return self.data.dlgClearLock
end

function NewAccountHelper:PushDlgOrder(classLua, params, index)
  self:Log("PushDlgOrder classLua = " .. classLua, params)
  if type(index) == "number" and 0 < index and index < #self.data.DlgOrderList then
    table.insert(self.data.DlgOrderList, index, {key = classLua, params = params})
  else
    self.data.DlgOrderList[#self.data.DlgOrderList + 1] = {key = classLua, params = params}
  end
  self:HideDlgOrder(classLua)
  self:Log("DlgOrderList Push number = ", #self.data.DlgOrderList)
end

function NewAccountHelper:GetDlgOrderIndex(classLua)
  self:Log("GetDlgOrderIndex classLua = " .. classLua)
  local getIndex = 0
  for index = 1, #self.data.DlgOrderList do
    if self.data.DlgOrderList[index].key == classLua then
      getIndex = index
      break
    end
  end
  self:Log("GetDlgOrderIndex getIndex = " .. tostring(getIndex))
  return getIndex
end

function NewAccountHelper:PopDlgOrder(endIndex)
  self:Log("PopDlgOrder endIndex = " .. tostring(endIndex or -1))
  local dlgLen = #self.data.DlgOrderList
  self:Log("PopDlgOrder dlgLen = " .. tostring(dlgLen))
  if dlgLen <= 0 then
    return
  end
  endIndex = endIndex or dlgLen
  if endIndex < 1 then
    endIndex = 1
  elseif dlgLen < endIndex then
    endIndex = dlgLen
  end
  local dlg
  for i = dlgLen, endIndex, -1 do
    dlg = table.remove(self.data.DlgOrderList, i)
    if dlg and dlg.key then
      if i == endIndex then
        GetInst("MiniUIManager"):ShowUI(dlg.key)
        if GetInst("MiniUIManager"):GetUI(dlg.key) then
          GetInst("MiniUIManager"):GetUI(dlg.key):Refresh(dlg.params)
        end
        break
      else
        self:CloseDlg(dlg.key)
      end
    end
  end
  self:Log("PopDlgOrder number = ", #self.data.DlgOrderList)
end

function NewAccountHelper:PopDlgToRoot(rootClassLua)
  rootClassLua = rootClassLua or NewAccountManager:GetClassLuaWithEventName(NewAccountManager.DLG_ACCOUNT_MANAGER)
  self:PopDlgOrder(self:GetDlgOrderIndex(rootClassLua))
end

function NewAccountHelper:HideDlgOrder(classLua)
  self:Log("HideDlgOrder classLua = ", classLua)
  GetInst("MiniUIManager"):HideUI(classLua)
end

function NewAccountHelper:CloseDlg(classLua)
  self:Log("CloseDlg classLua = ", classLua)
  GetInst("MiniUIManager"):CloseUI(classLua)
end

function NewAccountHelper:RemoveDlgOrder(classLua)
  self:Log("RemoveDlgOrder classLua = ", classLua)
  self:CloseDlg(classLua)
  for index = 1, #self.data.DlgOrderList do
    if self.data.DlgOrderList[index].key == classLua then
      table.remove(self.data.DlgOrderList, index)
      break
    end
  end
  for index = 1, #self.data.DlgList do
    if self.data.DlgList[index].key == classLua then
      table.remove(self.data.DlgList, index)
      break
    end
  end
end

function NewAccountHelper:ClearDlgOrder()
  self:Log("ClearDlgOrder")
  self:Log("DlgOrderList Clear start number = ", #self.data.DlgOrderList)
  self:Log("DlgList Clear start number = ", #self.data.DlgList)
  local bLock = self:GetDlgCloseLock()
  self:Log("bLock bLock", bLock)
  if bLock then
    return
  end
  for i, v in ipairs(self.data.DlgOrderList) do
    if v.key then
      self:CloseDlg(v.key)
    end
  end
  self.data.DlgOrderList = {}
  for i, v in ipairs(self.data.DlgList) do
    if v.key then
      self:CloseDlg(v.key)
    end
  end
  self.data.DlgList = {}
end

function NewAccountHelper:InsertDlg(classLua)
  self:Log("InsertDlg classLua = ", classLua)
  self.data.DlgList[#self.data.DlgList + 1] = {key = classLua}
end

function NewAccountHelper:GetDlgStrataBase()
  return NewAccountHelper.DLG_STRATA_BASE
end

function NewAccountHelper:GetDlgOrder()
  return NewAccountHelper.DLG_ORDER_BASE + #self.data.DlgList
end

function NewAccountHelper:IsShownClassLua(classlua)
  local bShow = false
  if classlua then
    bShow = GetInst("MiniUIManager"):IsShown(classlua)
  end
  return bShow
end

function NewAccountHelper:RegisterCoolTimeFunc(func)
  if func and type(func) == "function" then
    self.data.colTimeFunc = func
  else
    self.data.colTimeFunc = nil
  end
end

function NewAccountHelper:StartCoolTimer()
  self.data.curCoolTime = self.define.coolTime
  local isCoolFinish = false
  if self.data.coolTimerHandler <= 0 then
    self.data.coolTimerHandler = threadpool:timer(self.define.coolTime, 1, function()
      self.data.curCoolTime = self.data.curCoolTime - 1
      if self.data.curCoolTime <= 0 then
        self:StopCoolTimer()
        isCoolFinish = true
      end
      if self.data.colTimeFunc then
        self.data.colTimeFunc(self.data.curCoolTime, isCoolFinish)
      end
    end, nil)
  end
end

function NewAccountHelper:StopCoolTimer()
  if self.data.coolTimerHandler > 0 then
    threadpool:kick(self.data.coolTimerHandler)
    self.data.coolTimerHandler = 0
  end
end

function NewAccountHelper:RemoveCoolTimer()
  self:StopCoolTimer()
  self.data.colTimeFunc = nil
end

function NewAccountHelper:CheckPhoneEmailValid(type, number)
  local isRight = false
  number = tostring(number or "")
  if type == NewAccountHelper.ACCOUNT_TAG_PHONE then
    isRight = CheckMobileValid(number)
  elseif type == NewAccountHelper.ACCOUNT_TAG_EMAIL then
    isRight = CheckEmailValid(number)
  end
  return isRight, type == NewAccountHelper.ACCOUNT_TAG_PHONE and 3419 or 3420
end

function NewAccountHelper:StringStrim(str)
  if not str then
    return str
  end
  return string.gsub(str, "%s*(.-)%s*", "%1")
end

function NewAccountHelper:CheckUinValid(uin)
  local isRight = true
  local stringId = 3104
  uin = tostring(uin or "")
  uin = self:StringStrim(uin)
  if uin == "" then
    isRight = false
    stringId = 3104
  end
  return isRight, stringId
end

function NewAccountHelper:CheckLoginPasswordValid(password)
  local isRight = true
  local stringId = 3105
  password = tostring(password or "")
  password = self:StringStrim(password)
  if password == "" then
    isRight = false
    stringId = 3105
  end
  return isRight, stringId
end

function NewAccountHelper:GetStringByteLen(str, i)
  local byteCount = 1
  if not str or type(str) ~= "string" or string.len(str) <= 0 then
    return byteCount
  end
  i = i or 1
  local curByte = string.byte(str, i)
  if 0 < curByte and curByte <= 127 then
    byteCount = 1
  elseif 128 <= curByte and curByte <= 223 then
    byteCount = 2
  elseif 224 <= curByte and curByte <= 239 then
    byteCount = 3
  elseif 240 <= curByte and curByte <= 247 then
    byteCount = 4
  end
  return byteCount, curByte
end

function NewAccountHelper:GetStringLen(str)
  local charCount = 0
  local byteCodes = {}
  if not str or type(str) ~= "string" or 0 >= string.len(str) then
    return charCount, byteCodes
  end
  local lenInByte = #str
  local i = 1
  while lenInByte >= i do
    local byteCount, byteCode = self:GetStringByteLen(str, i)
    byteCodes[#byteCodes + 1] = byteCode
    i = i + byteCount
    charCount = charCount + 1
  end
  return charCount, byteCodes
end

function NewAccountHelper:CheckPasswordLen(password, min, max)
  local isRight = true
  local passwordLen = 0
  password = tostring(password or "")
  password = self:StringStrim(password)
  min = min or NewAccountHelper.PASSWORD_NUMBER.MIN
  max = max or NewAccountHelper.PASSWORD_NUMBER.MAX
  local len, byteCodes = self:GetStringLen(password)
  if 0 < min and min > len then
    isRight = false
  elseif 0 < max and max < len then
    isRight = false
  end
  passwordLen = len
  return isRight, passwordLen, byteCodes
end

function NewAccountHelper:CheckNewNumberPasswordValid(password)
  self:Log("CheckNewNumberPasswordValid password", password)
  local isRight = true
  local stringHints = {}
  local errorType = {}
  local hint = ""
  password = tostring(password or "")
  password = self:StringStrim(password)
  isRight, _, _ = self:CheckPasswordLen(password, NewAccountHelper.PASSWORD_NUMBER.MIN, NewAccountHelper.PASSWORD_NUMBER.MAX)
  if not isRight then
    hint = string.format(GetS(1112013), NewAccountHelper.PASSWORD_NUMBER.MIN, NewAccountHelper.PASSWORD_NUMBER.MAX)
    stringHints[#stringHints + 1] = hint
    errorType[#errorType + 1] = 1
  end
  local nMatchCount = 0
  if string.match(password, "[0-9]") then
    nMatchCount = nMatchCount + 1
  end
  if string.match(password, "[a-zA-Z]") then
    nMatchCount = nMatchCount + 1
  end
  if string.match(password, "[^0-9a-zA-Z]") then
    nMatchCount = nMatchCount + 1
  end
  if nMatchCount < 2 then
    isRight = false
    hint = GetS(1112032)
    stringHints[#stringHints + 1] = hint
    errorType[#errorType + 1] = 2
  end
  self:Log("CheckNewNumberPasswordValid stringHints", stringHints)
  return isRight, stringHints, errorType
end

function NewAccountHelper:CheckNewQuestionPasswordValid(password)
  self:Log("CheckNewQuestionPasswordValid password", password)
  local isRight = true
  local stringHints = {}
  local errorType = {}
  local hint = ""
  password = tostring(password or "")
  password = self:StringStrim(password)
  local _, byteCodes = self:GetStringLen(password)
  if string.len(password) < NewAccountHelper.PASSWORD_NUMBER.MIN then
    isRight = false
    hint = string.format(GetS(1112014), NewAccountHelper.PASSWORD_NUMBER.MIN)
    errorType[#errorType + 1] = 1
    stringHints[#stringHints + 1] = hint
  end
  local codeTempTable = {}
  for index = 1, #byteCodes do
    codeTempTable[byteCodes[index]] = true
  end
  local bSame = false
  local nCount = 0
  for k, v in pairs(codeTempTable) do
    nCount = nCount + 1
  end
  bSame = 1 < #byteCodes and nCount == 1
  local bSerialFlag = true
  local bHasOnlyNumberOrEng = true
  for index = 1, #byteCodes do
    if bHasOnlyNumberOrEng and (not (48 <= byteCodes[index]) or not (byteCodes[index] < 57)) and (not (65 <= byteCodes[index]) or not (byteCodes[index] < 90)) and (not (97 <= byteCodes[index]) or not (byteCodes[index] < 121)) then
      bHasOnlyNumberOrEng = false
    end
    if index < #byteCodes and math.abs(byteCodes[index] - byteCodes[index + 1]) ~= 1 then
      bSerialFlag = false
    end
  end
  if bHasOnlyNumberOrEng and bSame then
    isRight = false
    errorType[#errorType + 1] = 2
    stringHints[#stringHints + 1] = GetS(1112041)
  end
  if bHasOnlyNumberOrEng and bSerialFlag then
    isRight = false
    errorType[#errorType + 1] = 3
    stringHints[#stringHints + 1] = GetS(1112047)
  end
  self:Log("CheckNewQuestionPasswordValid stringHints", stringHints)
  return isRight, stringHints, errorType
end

function NewAccountHelper:GetSmsCodeCheckType(type)
  local queryTable = {
    [NewAccountHelper.FEATURE_SUB_BIND] = 1,
    [NewAccountHelper.FEATURE_SUB_UNBIND] = 2,
    [NewAccountHelper.FEATURE_SUB_SAFELOGIN] = 3,
    [NewAccountHelper.FEATURE_SUB_SETSAFE] = 4,
    [NewAccountHelper.FEATURE_SUB_UPLOADMAP] = 6
  }
  return queryTable[type]
end

function NewAccountHelper:GetNewSmsCodeCheckType(type)
  local queryTable = {
    [NewAccountHelper.FEATURE_SUB_PASSWORD] = 5,
    [NewAccountHelper.FEATURE_SUB_FIND] = 7
  }
  return queryTable[type]
end

function NewAccountHelper:IsBindPhoneAndEmail()
  local bBindPhone = AccountManager.hasBindedPhone and AccountManager:hasBindedPhone() == 1
  local bBindEmail = AccountManager.hasBindedEmail and AccountManager:hasBindedEmail() == 1
  return bBindPhone, bBindEmail
end

function NewAccountHelper:GetBindPhoneAndEmail()
  local bindPhone = AccountSafetyManage.GetBindingPhone and AccountSafetyManage:GetBindingPhone()
  local bindEmail = AccountSafetyManage.GetBindingEmail and AccountSafetyManage:GetBindingEmail()
  return bindPhone, bindEmail
end

function NewAccountHelper:GetBindPhoneAndEmailEncrypt()
  local bindEncryPhone = AccountManager.getBindedPhoneWithEncryption and AccountManager:getBindedPhoneWithEncryption()
  local bindEncryEmail = AccountManager.getBindedEmailWithEncryption and AccountManager:getBindedEmailWithEncryption()
  return bindEncryPhone, bindEncryEmail
end

function NewAccountHelper:IsBindQQAndWeChat()
  return GetQQAndWeChatBindState()
end

function NewAccountHelper:GetLoginSafeSwitch()
  return if_show_acc_logincheck_switch and if_show_acc_logincheck_switch()
end

function NewAccountHelper:GetLoginSafeState()
  return AccountManager.getloginsafeverify and AccountManager:getloginsafeverify()
end

function NewAccountHelper:IsFrequentOp()
  local time = os.time()
  if time - AccountSafetyUIManage.SwitchLastClickTime > AccountSafetyUIManage.SwitchClickInterval then
    AccountSafetyUIManage.SwitchLastClickTime = time
    return false
  end
  return true
end

function NewAccountHelper:IsHasSetPassword()
  return AccountManager:isBindAccount()
end

function NewAccountHelper:ShowLogoutAgrement()
  getglobal("LogoutHelpFrame"):Show()
  getglobal("LogoutHelpFrameTitleName"):SetText(GetS(35542))
  getglobal("LogoutHelpFrameBoxContent"):SetText(GetS(35543), 61, 69, 70)
end

function NewAccountHelper:CheckIfCanLogout()
  local account_svr = AccountManager.account and AccountManager.account.Account
  local level_db = AccountManager.account and AccountManager.account.leveldb
  if not account_svr or not level_db then
    return 1, 1
  end
  local ret1 = 0
  local ret2 = {}
  local nowTime = AccountManager:getSvrTime() or os.time()
  local pwdChangeTime = account_svr.AccountBindTime or 0
  local createTime = account_svr.AccountCreateTime or 0
  local duration = 1296000
  if duration < nowTime - createTime and duration > nowTime - pwdChangeTime then
    ret1 = 1
  end
  local bBindPhone, bBindEmail = self:IsBindPhoneAndEmail()
  if bBindPhone then
  end
  if bBindEmail then
  end
  if AccountManager.isbindopenid then
    local hasBindedQQ = AccountManager:isbindopenid("qq")
    local hasBindedWeChat = AccountManager:isbindopenid("wechat")
    if GetClientInfo():isPC() then
      if PCBindedResult.platform == "qq" then
        hasBindedQQ = PCBindedResult.bindingOrUnBind
      elseif PCBindedResult.platform == "wechat" then
        hasBindedWeChat = PCBindedResult.bindingOrUnBind
      end
    end
    if hasBindedQQ then
    end
    if hasBindedWeChat then
    end
  end
  return ret1, ret2
end

function NewAccountHelper:ShowCommonRespTips(code, msg)
  local bHit = false
  if code and t_ErrorCodeToString.IsValidCode and t_ErrorCodeToString:IsValidCode(code) then
    bHit = true
    ShowGameTipsWithoutFilter(GetS(t_ErrorCodeToString[code]))
  elseif msg and string.len(msg) > 0 then
    bHit = true
    ShowGameTipsWithoutFilter(msg)
  end
  return bHit
end

function NewAccountHelper:DelAccountDataCheck(selUin, current, history, funcSuc, funcFail)
  self:Log("DelAccountDataCheck selUin", selUin)
  self:Log("DelAccountDataCheck current", current)
  self:Log("DelAccountDataCheck history", history)
  local stringID = 773
  if AccountManager and AccountManager.get_local_account then
    local account = AccountManager:get_local_account(selUin)
    if not account or not next(account) then
      if funcFail then
        funcFail(stringID)
      end
      return
    elseif account.mysql and account.mysql.Account and account.mysql.Account.AccountBindTime == 0 then
      stringID = 35574
      if funcFail then
        funcFail(stringID)
      end
      return
    end
  end
  if current and selUin == current.Uin then
    if AccountManager:isLogin() then
      stringID = 35567
    else
      stringID = 35563
    end
  else
    stringID = 35563
  end
  if funcSuc then
    funcSuc(stringID)
  end
  self:Log("DelAccountDataCheck stringID", GetS(stringID))
end

function NewAccountHelper:GetLocalAccountData()
  local lastLoginAccountRecord = {}
  local accountHistory = {}
  if IsEnableNewBindLogin and IsEnableNewBindLogin() then
    lastLoginAccountRecord = LoginChannelBindMgr:GetStartLoginUinData()
    accountHistory = LoginChannelBindMgr:GetAllUinDatasForAccuntMgr()
  else
    local accountInfo = AccountManager:uin_history()
    lastLoginAccountRecord, accountHistory = accountInfo.last_login, accountInfo.history
  end
  return lastLoginAccountRecord, accountHistory
end

function NewAccountHelper:SaveAccountAlbum(passwordData)
  if not passwordData then
    return
  end
  local saveData = passwordData
  local uin = saveData.uin
  local nickName = saveData.nickName or tostring(uin or 0)
  local tag = saveData.type
  local digital_pw = GetS(3073)
  local str_q1 = GetS(9027) .. "1"
  local str_q2 = GetS(9027) .. "2"
  local str_a = GetS(9026)
  local content = ""
  local title = nickName .. GetS(9167)
  content = title .. "\n" .. GetS(4484) .. ": "
  local fileName = "MiniPassword"
  local snapshottypeNum
  if tag == NewAccountHelper.PASSWORD_TAG_NUMBER then
    snapshottypeNum = 1
    fileName = fileName .. "_Number"
    content = content .. uin .. "\n" .. digital_pw .. ": " .. saveData.Password .. "\n"
  elseif tag == NewAccountHelper.PASSWORD_TAG_QUESTION then
    snapshottypeNum = 2
    fileName = fileName .. "_Question"
    content = content .. uin .. "\n" .. str_q1 .. ": " .. saveData.Question1 .. "\n" .. str_a .. ": " .. saveData.Answer1 .. "" .. "\n"
  else
    content = content .. uin .. "\n" .. digital_pw .. ": " .. saveData.Password .. "\n" .. str_q1 .. ": " .. saveData.Question1 .. "\n" .. str_a .. ": " .. saveData.Answer1 .. "" .. "\n" .. str_q2 .. ": " .. saveData.Question2 .. "\n" .. str_a .. ": " .. saveData.Answer2
  end
  if GetClientInfo():isPC() then
    local prefix = GetClientInfo():GetPCDesktopDir()
    if prefix then
      local path = prefix .. "/" .. fileName .. ".txt"
      local ff = io.open(path, "w+")
      if ff then
        ff:write(content)
        ff:close()
        MessageBox(4, GetS(9165))
      end
    end
    local save_profile_dir = GetClientInfo():getDataDir() .. "data/account"
    if save_profile_dir then
      local fileName = "micro_account"
      content = uin .. "\n"
      local path = save_profile_dir .. "/" .. fileName .. ".txt"
      local mf = io.open(path, "a")
      if mf then
        mf:write(content)
        mf:close()
      end
    end
  elseif not MINIW__CheckHasPermission(DevicePermission_WriteExternalStorage) then
    GetClientInfo():clickCopy(content)
    ShowGameTipsWithoutFilter(GetS(120163))
  else
    SetSnapshottypeValue(100, snapshottypeNum)
    SnapshotForShare:requestSaveSnapshot()
  end
  self:Log("SaveAccountAlbum", content)
end

function NewAccountHelper:GetPhoneEmailDesc(tag)
  local target1Desc = GetS(3413)
  local target2Desc = GetS(3414)
  if tag == NewAccountHelper.ACCOUNT_TAG_EMAIL then
    target1Desc, target2Desc = target2Desc, target1Desc
  end
  return target1Desc, target2Desc
end

function NewAccountHelper:GetBFViewTitleInputTxt(type, feature, subFeature)
  self:Log("GetBFViewTitleInputTxt", (type or "") .. "," .. (feature or "") .. "," .. (subFeature or ""))
  local bChangeBindStep2 = NewAccountHelper:IsChangeBindStep2(type, feature, subFeature)
  local title = ""
  local numberInputHint = ""
  local codeInputHint = GetS(1112005)
  if feature == NewAccountHelper.FEATURE_FIND then
    title = GetS(1112023)
    numberInputHint = GetS(1112024)
  elseif subFeature == NewAccountHelper.FEATURE_SUB_BIND then
    if bChangeBindStep2 then
      title = GetS(1112038)
      numberInputHint = GetS(1112046)
    else
      title = GetS(1112037)
      numberInputHint = GetS(1112045)
    end
  end
  self:Log("GetBFViewTitleInputTxt", (title or "") .. "," .. (numberInputHint or "") .. "," .. (codeInputHint or ""))
  return title, numberInputHint, codeInputHint
end

function NewAccountHelper:GetVerifyViewTitleContentTxt(type, feature, subFeature)
  self:Log("GetVerifyViewTitleContentTxt", (type or "") .. "," .. (feature or "") .. "," .. (subFeature or ""))
  local bChangeBindUnbind = feature == NewAccountHelper.FEATURE_CHANGE and subFeature == NewAccountHelper.FEATURE_SUB_UNBIND
  local title = ""
  local content = ""
  local codeInputHint = GetS(1112005)
  if subFeature == NewAccountHelper.FEATURE_SUB_UNBIND then
    if bChangeBindUnbind then
      title = GetS(1112038)
      content = GetS(1112043)
    else
      title = GetS(1112044)
      content = GetS(1112042)
    end
  elseif subFeature == NewAccountHelper.FEATURE_SUB_PASSWORD then
    title = GetS(1112003)
    content = GetS(1112004)
  else
    title = GetS(1112003)
    content = GetS(100206)
  end
  self:Log("GetVerifyViewTitleContentTxt", (title or "") .. "," .. (content or "") .. "," .. (codeInputHint or ""))
  return title, content, codeInputHint
end

function NewAccountHelper:GetItemIconUV(data)
  self:Log("GetItemIconUV data", data)
  local uvText = self:GetItemChannelBindIconUV(data)
  if uvText and "" ~= uvText then
    return uvText
  end
  uvText = "icon_miniw"
  if data.loginType == "Passwd" then
    uvText = "icon_miniw"
  elseif data.loginType == "question" then
    uvText = "icon_miniw"
  elseif data.loginType == "wechat" then
    uvText = "icon_wechat"
  elseif data.loginType == "qq" then
    uvText = "icon_qq_black"
  elseif data.loginType == "facebook" then
    uvText = "icon_facebook"
  elseif data.loginType == "kuaishou" then
    uvText = "icon_miniw"
  elseif data.loginType == "phone" then
    uvText = "icon_miniw"
  elseif data.loginType == "channel" then
    uvText = "icon_miniw"
  end
  self:Log("GetItemIconUV uvText", uvText)
  return uvText
end

function NewAccountHelper:GetItemChannelBindIconUV(data)
  local uvText = ""
  if not IsEnableNewBindLogin or not IsEnableNewBindLogin() then
    return uvText
  end
  uvText = "icon_unbound"
  if not data then
    return uvText
  end
  if data.bindCur then
    uvText = "icon_bind"
  elseif data.bindOther then
    uvText = "icon_other_channels"
  end
  self:Log("GetItemChannelBindIconUV uvText", uvText)
  return uvText
end

function NewAccountHelper:CheckPhoneEmailEqual(numberStr, tag)
  local bBindPhone, bBindEmail = NewAccountHelper:IsBindPhoneAndEmail()
  local phone, email = NewAccountHelper:GetBindPhoneAndEmail()
  if tag == NewAccountHelper.ACCOUNT_TAG_PHONE and bBindPhone then
    return numberStr == tostring(phone), 120156
  elseif tag == NewAccountHelper.ACCOUNT_TAG_EMAIL and bBindEmail then
    return numberStr == tostring(email), 120157
  end
  return false
end

function NewAccountHelper:GetChangBindWarnTip(tag)
  local tips = ""
  local content = ""
  if tag == NewAccountHelper.ACCOUNT_TAG_PHONE then
    tips = GetS(120147)
    content = GetS(120148)
  elseif tag == NewAccountHelper.ACCOUNT_TAG_EMAIL then
    tips = GetS(120152)
    content = GetS(120149)
  end
  return tips, content
end

function NewAccountHelper:IsChangeBindStep2(tag, feature, subFeature)
  local bBindPhone, bBindEmail = NewAccountHelper:IsBindPhoneAndEmail()
  local bSure = false
  if feature == NewAccountHelper.FEATURE_CHANGE and subFeature == NewAccountHelper.FEATURE_SUB_BIND then
    if tag == NewAccountHelper.ACCOUNT_TAG_PHONE and bBindPhone then
      bSure = true
    elseif tag == NewAccountHelper.ACCOUNT_TAG_EMAIL and bBindEmail then
      bSure = true
    end
  end
  self:Log("IsChangeBindStep2 bSure", bSure)
  return bSure
end

function NewAccountHelper:IntergateSetAccountLoginFrame(params)
  self:Log("IntergateSetAccountLoginFrame", params)
  params = params or {}
  local setType = params.setType
  local tag = params.tag
  local uin = params.uin or AccountManager:getUin()
  local number = params.number
  local code = params.code
  if NewAccountSwitchCfg and NewAccountSwitchCfg:IsOpen() and (not NewAccountSwitchCfg:GetSetJumpSwitch() or setType ~= NewAccountHelper.PASSWORD_SET) then
    self:Log("IntergateSetAccountLoginFrame version 3")
    NewAccountManager:NotifyEvent(NewAccountManager.DLG_ACCOUNT_SET_PASSWORD, {
      type = NewAccountHelper.PASSWORD_TAG_NUMBER,
      feature = setType,
      uin = uin or AccountManager:getUin(),
      result = {verifyNumber = number, verifyCode = code}
    })
  elseif _G.IsEnableNewAccountSystem and IsEnableNewAccountSystem() then
    self:Log("IntergateSetAccountLoginFrame version 2")
    local showType = "Activate"
    if setType == NewAccountHelper.PASSWORD_SET then
      showType = "Activate"
    elseif tag == NewAccountHelper.ACCOUNT_TAG_PHONE then
      showType = "Mobile"
    elseif tag == NewAccountHelper.ACCOUNT_TAG_EMAIL then
      showType = "Email"
    end
    OpenActivateAccountPanel(showType, code, uin)
  else
    self:Log("IntergateSetAccountLoginFrame version 1")
    local type = 1
    if setType == NewAccountHelper.PASSWORD_SET then
      type = 1
    elseif tag == NewAccountHelper.ACCOUNT_TAG_PHONE then
      type = 2
    elseif tag == NewAccountHelper.ACCOUNT_TAG_EMAIL then
      type = 3
    end
    SetAccountLoginFrame(type, uin, code)
  end
end

function NewAccountHelper:HandleCloseViewEvent(opParams)
  if not opParams then
    return
  end
  opParams.params = opParams.params or {}
  if opParams and opParams.event then
    NewAccountManager:NotifyEvent(opParams.event, opParams.params)
  elseif opParams and opParams.func and type(opParams.func) == "function" then
    opParams.func(opParams.params)
  end
  if opParams.additionFunc and type(opParams.additionFunc) == "function" then
    opParams.additionFunc(opParams.params)
  end
end

function NewAccountHelper:GetBindSuccessTips(tag, feature, subFeature, oldVerifyCode)
  local desc, _ = self:GetPhoneEmailDesc(tag)
  local tips = string.format(GetS(1112050), desc)
  if feature == NewAccountHelper.FEATURE_FIND then
    tips = string.format(GetS(1112049), desc)
  elseif subFeature == NewAccountHelper.FEATURE_SUB_BIND and feature == NewAccountHelper.FEATURE_CHANGE and oldVerifyCode then
    tips = string.format(GetS(1112051), desc)
  end
  return tips
end

function NewAccountHelper:CheckQuestionIdValid(id)
  local questionList = GetQuestionIDList and GetQuestionIDList()
  local bValid = false
  if questionList then
    for index = 1, #questionList do
      if questionList[index] == id then
        bValid = true
        break
      end
    end
  end
  return bValid
end

function NewAccountHelper:StartCommonUnBind(subFeature, tag, endEvent)
  self:Log("StartCommonUnBind", (subFeature or "") .. "," .. (tag or "") .. "," .. (endEvent or ""))
  local cChangeBindSwitch = GetInst("AccountSysConfig"):GetChangeBindSwitchStatus()
  local feature = cChangeBindSwitch and NewAccountHelper.FEATURE_CHANGE or NewAccountHelper.FEATURE_NORMAL
  if subFeature == NewAccountHelper.FEATURE_SUB_BIND then
    self:StartBind(tag, feature, subFeature, endEvent)
  elseif subFeature == NewAccountHelper.FEATURE_SUB_UNBIND then
    self:StartUnBind(tag, feature, subFeature, endEvent)
  end
end

function NewAccountHelper:StartBind(tag, feature, subFeature, endEvent)
  NewAccountManager:NotifyEvent(NewAccountManager.DLG_ACCOUNT_BF, {
    type = tag,
    feature = feature,
    subFeature = subFeature,
    next = {event = endEvent}
  })
end

function NewAccountHelper:StartUnBind(tag, feature, subFeature, endEvent)
  if feature == NewAccountHelper.FEATURE_CHANGE then
    NewAccountManager:NotifyEvent(NewAccountManager.DLG_ACCOUNT_VERIFY, {
      type = tag,
      feature = feature,
      subFeature = subFeature,
      bSwitch = true,
      next = {
        event = NewAccountManager.DLG_ACCOUNT_BF,
        bNeedPush = true,
        params = {
          type = tag,
          feature = feature,
          subFeature = NewAccountHelper.FEATURE_SUB_BIND,
          next = {bNeedJump = true, event = endEvent}
        }
      },
      cancle = {},
      back = {}
    })
  else
    NewAccountManager:NotifyEvent(NewAccountManager.DLG_ACCOUNT_VERIFY, {
      type = tag,
      feature = feature,
      subFeature = subFeature,
      bSwitch = true,
      next = {event = endEvent},
      cancle = {},
      back = {}
    })
  end
end

function NewAccountHelper:ReportNewAccountStandData(cID, oID, evCode, evTable)
  standReportEvent("25", cID, oID, evCode, evTable)
end

_G.NewAccountHelper = NewAccountHelper:GetInst()
