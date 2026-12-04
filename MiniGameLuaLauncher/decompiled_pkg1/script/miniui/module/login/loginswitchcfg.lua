local LoginSwitchCfg = Class("LoginSwitchCfg")
_G.LoginSwitchCfg = nil

function LoginSwitchCfg:GetInst()
  if _G.LoginSwitchCfg == nil then
    _G.LoginSwitchCfg = ClassList.LoginSwitchCfg.instance()
  end
  return _G.LoginSwitchCfg
end

function LoginSwitchCfg:Init()
  self.data = {}
  self.data.isPcGoChannelBind = false
  self.data.openTestTips = true
  self.data.switch = false
  self.data.accessAppids = {
    1,
    999,
    31,
    12
  }
  self.data.forceChannelAppids = {
    2,
    5,
    7,
    12,
    13,
    36,
    31
  }
  self.data.accessBindFullAppids = {12}
  self.data.thrid_channel_bind_switch = false
  self.data.thrid_channel_login_switch = false
  self.data.cfgData = {}
  self.data.openLog = false
  self.data.isGoLoaded = false
  self.data.isGoChannelLogiced = true
end

function LoginSwitchCfg:Is999Appid()
  return 999 == GetClientInfo():getApiId()
end

function LoginSwitchCfg:IsPcGoChannelBind()
  return self:Is999Appid() and self.data.isPcGoChannelBind and not self:OnlineBan()
end

function LoginSwitchCfg:OnlineBan()
  local game_env = get_game_env()
  if game_env == 0 then
    return true
  end
  return false
end

function LoginSwitchCfg:GetOpenTestTips()
  if self:OnlineBan() then
    return false
  end
  return self.data.openTestTips
end

function LoginSwitchCfg:SetSwitch(bSwitch)
  bSwitch = bSwitch or false
  self.data.switch = bSwitch
end

function LoginSwitchCfg:GetSwitch()
  return self.data.switch
end

function LoginSwitchCfg:SetGoLoaded(bSure)
  bSure = bSure or false
  self.data.isGoLoaded = bSure
end

function LoginSwitchCfg:GetGoLoaded()
  return self.data.isGoLoaded
end

function LoginSwitchCfg:SetGoChannelLogiced(bSure)
  bSure = bSure or false
  self.data.isGoChannelLogiced = bSure
end

function LoginSwitchCfg:GetGoChannelLogiced()
  return self.data.isGoChannelLogiced
end

function LoginSwitchCfg:SetThirdChannelBindSwitch(bSwitch)
  self.data.thrid_channel_bind_switch = bSwitch
end

function LoginSwitchCfg:GetThirdChannelBindSwitch()
  return self.data.thrid_channel_bind_switch
end

function LoginSwitchCfg:SetThirdChannelBindLoginSwitch(bSwitch)
  self.data.thrid_channel_login_switch = bSwitch
end

function LoginSwitchCfg:GetThirdChannelBindLoginSwitch()
  return self.data.thrid_channel_login_switch
end

function LoginSwitchCfg:SetOpenLogSwith(bSwitch)
  self.data.openLog = bSwitch
end

function LoginSwitchCfg:GetOpenLogSwith()
  return self.data.openLog
end

function LoginSwitchCfg:GetThirdChannelBindDlgShowSwitch()
  if self.data.cfgData and self.data.cfgData.channel_bind and self.data.cfgData.channel_bind.bindDlgShows then
    return check_apiid_ver_conditions(self.data.cfgData.channel_bind.bindDlgShows, false)
  end
  return false
end

function LoginSwitchCfg:SetAccessAppids(appids)
  self.data.accessAppids = appids or {}
end

function LoginSwitchCfg:GetAccessAppids()
  return self.data.accessAppids
end

function LoginSwitchCfg:SetDefaultForceAppid(appids)
  self.data.forceChannelAppids = appids or {}
end

function LoginSwitchCfg:GetDefaultForceAppid()
  return self.data.forceChannelAppids
end

function LoginSwitchCfg:IsOpenChannelBindFull()
  local appid = GetClientInfo():getApiId()
  for index = 1, #self.data.accessBindFullAppids do
    if appid == self.data.accessBindFullAppids[index] then
      return true
    end
  end
  return false
end

function LoginSwitchCfg:SetCfgData(cfg)
  self.data.cfgData = cfg or {}
end

function LoginSwitchCfg:GetThirdChannelBindMaxNum()
  if self.data.cfgData and self.data.cfgData.channel_bind and self.data.cfgData.channel_bind.max_bind_num then
    return self.data.cfgData.channel_bind.max_bind_num
  end
  return 1
end

LoginSwitchCfg:GetInst()
