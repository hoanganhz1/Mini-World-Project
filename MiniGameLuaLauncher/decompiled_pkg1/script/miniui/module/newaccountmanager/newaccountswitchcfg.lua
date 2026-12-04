local NewAccountSwitchCfg = Class("NewAccountSwitchCfg", ClassList.NewAccountBase)
local instance

function NewAccountSwitchCfg:GetInst()
  if not instance then
    instance = ClassList.NewAccountSwitchCfg.instance()
  end
  return instance
end

function NewAccountSwitchCfg:Init()
  self.data.switch = false
  self.data.gameInSwtich = false
  self.data.gameOutSwtich = false
  self.data.openTestTips = true
  self.data.setjumpswitch = false
end

function NewAccountSwitchCfg:OnlineBan()
  local game_env = get_game_env()
  if game_env == 0 then
    return true
  end
  return false
end

function NewAccountSwitchCfg:GetOpenTestTips()
  if self:OnlineBan() then
    return false
  end
  return self.data.openTestTips
end

function NewAccountSwitchCfg:SetSwitch(cfg)
  self.data.switch = check_apiid_ver_conditions(cfg, false)
  if cfg then
    self.data.gameInSwtich = check_apiid_ver_conditions(cfg.game_in, self.data.switch)
    self.data.gameOutSwtich = check_apiid_ver_conditions(cfg.game_out, false)
    self.data.setjumpswitch = check_apiid_ver_conditions(cfg.jumpold, false)
  end
  return self.data.switch
end

function NewAccountSwitchCfg:GetSwitch()
  return self.data.switch
end

function NewAccountSwitchCfg:GetGameInSwitch()
  return self.data.gameInSwtich
end

function NewAccountSwitchCfg:GetGameOutSwitch()
  return self.data.gameOutSwtich
end

function NewAccountSwitchCfg:GetSetJumpSwitch()
  return self.data.setjumpswitch
end

function NewAccountSwitchCfg:IsOpen()
  if not self:GetSwitch() then
    return false
  end
  if AccountManager:isLogin() and not getglobal("LoginScreenFrame"):IsShown() then
    return self:GetGameInSwitch()
  else
    return self:GetGameOutSwitch()
  end
  return false
end

_G.NewAccountSwitchCfg = NewAccountSwitchCfg:GetInst()
