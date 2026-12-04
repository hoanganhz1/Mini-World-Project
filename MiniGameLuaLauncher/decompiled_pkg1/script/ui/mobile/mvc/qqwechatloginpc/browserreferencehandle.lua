local BrowserReferenceHandle = Class("BrowserReferenceHandle")
local instance

function BrowserReferenceHandle:GetInst()
  if instance == nil then
    instance = ClassList.BrowserReferenceHandle.instance()
  end
  return instance
end

function BrowserReferenceHandle:Init()
  self.data = {}
  self.define = {}
  self.data.hasInitCefBrowser = false
  self.data.QQOrWeChatLoginedCode = {appid = ""}
end

function BrowserReferenceHandle:InitCefBrowser(isNeedLoopFrame)
  if isNeedLoopFrame then
    ShowLoadLoopFrame2(true, "file:BrowserReferenceHandle -- func:InitCefBrowser")
  end
  threadpool:delay(0.5, function()
    gFunc_InitCefBrowser()
  end)
  self:SetInitCefBrowserFlag(true)
  if isNeedLoopFrame then
    threadpool:delay(5.5, function()
      ShowLoadLoopFrame2(false)
    end)
  end
end

function BrowserReferenceHandle:SetInitCefBrowserFlag(flag)
  self.data.hasInitCefBrowser = flag
end

function BrowserReferenceHandle:HasInitCefBrowser()
  return self.data.hasInitCefBrowser
end

function BrowserReferenceHandle_OnBrowserCreated()
  local ScriptCtrl = GetInst("UIManager"):GetCurCtrl()
  local DeveloperEditScriptItem
  DeveloperEditScriptItem = GetInst("MiniUIManager"):GetCtrl("DeveloperScriptEditor")
  if DeveloperEditScriptItem then
    DeveloperEditScriptItem:OnBrowserCreated()
  end
  if ScriptCtrl ~= DeveloperEditScriptItem and ScriptCtrl and ScriptCtrl.OnBrowserCreated then
    ScriptCtrl:OnBrowserCreated()
  end
  GetInst("BrowserReferenceHandle"):SetInitCefBrowserFlag(true)
end

function BrowserReferenceHandle:SetQQLoginBindOrUnBindResult(type, result, code)
  print("=====qq type====", type)
  print("=====qq result====", result)
  print("=====qq code====", code)
  if IsEnableNewAccountSystem() then
    NewLoginSystem_PCWebWeChatAndQQCallBack("qq", type, result, code)
  else
    PCWebWeChatAndQQCallBack("qq", type, result, code)
  end
end

function BrowserReferenceHandle:SetWeChatLoginBindOrUnBindResult(type, result, code)
  print("=====wechat type====", type)
  print("=====wechat result====", result)
  print("=====wechat code====", code)
  if IsEnableNewAccountSystem() then
    NewLoginSystem_PCWebWeChatAndQQCallBack("wechat", type, result, code)
  else
    PCWebWeChatAndQQCallBack("wechat", type, result, code)
  end
end

function BrowserReferenceHandle:SetQQLoginedResult(authinfo, result)
  if result == 0 then
    GetInst("QQWeChatLoginManager"):QQWeChatLogin("101901986", "", authinfo.token, "")
  else
    self.data.QQOrWeChatLoginedCode.appid = "qq"
    local LoginQQWeChatUserData = GetInst("QQWeChatLoginManager"):GetLoginQQWeChatSdkUserData()
    if LoginQQWeChatUserData.isInGame ~= 0 then
      GetInst("QQWeChatLoginManager"):SetLoginQQWeChatSdkUserData(LoginQQWeChatUserData.appid, "BindUinAndLoginInGame", LoginQQWeChatUserData.isInGame)
    else
      GetInst("QQWeChatLoginManager"):SetLoginQQWeChatSdkUserData(LoginQQWeChatUserData.appid, "BindUinAndLoginOutGame", LoginQQWeChatUserData.isInGame)
    end
    GetInst("UIManager"):Close("QQWeChatLoginPC")
    GetInst("UIManager"):Open("QQWechatLoginEntry")
  end
end

function BrowserReferenceHandle:SetWeChatLoginedResult(authinfo, result)
  if result == 0 then
    GetInst("QQWeChatLoginManager"):QQWeChatLogin("wx0344e7ba7bfcacaf", "", authinfo.token, "")
  else
    local LoginQQWeChatUserData = GetInst("QQWeChatLoginManager"):GetLoginQQWeChatSdkUserData()
    if LoginQQWeChatUserData.isInGame ~= 0 then
      GetInst("QQWeChatLoginManager"):SetLoginQQWeChatSdkUserData(LoginQQWeChatUserData.appid, "BindUinAndLoginInGame", LoginQQWeChatUserData.isInGame)
    else
      GetInst("QQWeChatLoginManager"):SetLoginQQWeChatSdkUserData(LoginQQWeChatUserData.appid, "BindUinAndLoginOutGame", LoginQQWeChatUserData.isInGame)
    end
    self.data.QQOrWeChatLoginedCode.appid = "wechat"
    GetInst("UIManager"):Close("QQWeChatLoginPC")
    GetInst("UIManager"):Open("QQWechatLoginEntry")
  end
end

function BrowserReferenceHandle:GetQQWeChatLoginCode()
  return self.data.QQOrWeChatLoginedCode
end

function BrowserReferenceHandle:SetQQWeChatLoginCode(loginedResult)
  self.data.QQOrWeChatLoginedCode.appid = loginedResult
end

function BrowserReferenceHandle_SetBindedResult(bindedResult)
  local result, json = pcall(JSON.decode, JSON, bindedResult)
  if result and json then
    if json.bindtype == 1 then
      GetInst("BrowserReferenceHandle"):SetQQLoginBindOrUnBindResult(json.type, json.result, json.code)
    elseif json.bindtype == 0 then
      GetInst("BrowserReferenceHandle"):SetWeChatLoginBindOrUnBindResult(json.type, json.result, json.code)
    end
  end
end

function BrowserReferenceHandle_SetLoginedResult(loginedResult)
  local result, json = pcall(JSON.decode, JSON, loginedResult)
  if result and json then
    local login_authinfo = json.authinfo or ""
    local login_result = json.result or -1
    if json.appid and type(json.appid) == "string" then
      if json.appid == "wx0344e7ba7bfcacaf" then
        GetInst("BrowserReferenceHandle"):SetWeChatLoginedResult(login_authinfo, login_result)
      elseif json.appid == "101901986" then
        GetInst("BrowserReferenceHandle"):SetQQLoginedResult(login_authinfo, login_result)
      end
    end
  end
end
