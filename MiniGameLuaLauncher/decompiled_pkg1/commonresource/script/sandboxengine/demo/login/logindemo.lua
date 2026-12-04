local LoginDemo = SandboxClass:Class("LoginDemo")
local LoginSystem = class.LoginSystem.new()

function LoginDemo:destroy()
end

function LoginDemo:constructor()
  SandboxLua.eventDispatcher:SubscribeEvent(nil, LoginSystem.Event_Key.Login_Success, nil, function(context)
    ShowGameTips("login sucess:" .. tostring(context:GetData_Number("code")))
  end)
  SandboxLua.eventDispatcher:SubscribeEvent(nil, LoginSystem.Event_Key.Login_Fail, nil, function(context)
    ShowGameTips("login fail:" .. tostring(context:GetData_Number("code")))
  end)
end

function LoginDemo:TestLogin()
  AccountManager.conn:close()
  local accout = 1000009373
  local pwd = "han123456"
  if not LoginSystem then
    LoginSystem = class.LoginSystem.new()
  end
  LoginSystem:loginPwd(accout, pwd)
end

if not _G.LoginDemo then
  _G.LoginDemo = SandboxClass.LoginDemo:new()
end
