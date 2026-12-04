local mainDataMgr = Class("mainDataMgr")
local ApiIdsForNewUi = {
  12,
  13,
  7,
  36
}
local instance

function mainDataMgr:GetInst()
  if instance == nil then
    instance = ClassList.mainDataMgr.instance()
  end
  return instance
end

function mainDataMgr:Init()
  self.data = {}
  self.data.switch = false
  self.data.abTestCfg = {}
  self.data.startSwitch = false
  self.data.newUser = false
  self.data.oldUser = false
  self.data.newStep = 0
  self.data.oldStep = 0
end

function mainDataMgr:GetSwitch()
  return self.data.switch
end

function mainDataMgr:SetSwitch(switch)
  self.data.switch = switch
end

function mainDataMgr:GetStartSwitch()
  return self.data.startSwitch
end

function mainDataMgr:SetStartSwitch(switch)
  self.data.startSwitch = switch
end

function mainDataMgr:GetNewUser()
  return self.data.newUser
end

function mainDataMgr:SetNewUser(newUser)
  self.data.newUser = newUser
end

function mainDataMgr:GetOldUser()
  return self.data.oldUser
end

function mainDataMgr:SetOldUser(oldUser)
  self.data.oldUser = oldUser
end

function mainDataMgr:GetNewStep()
  return self.data.newStep
end

function mainDataMgr:SetNewStep(newStep)
  self.data.newStep = newStep
end

function mainDataMgr:GetOldStep()
  return self.data.oldStep
end

function mainDataMgr:SetOldStep(oldStep)
  self.data.oldStep = oldStep
end

function mainDataMgr:BolInGuide()
  if self.data.newUser then
    self:UpdateGuide()
    return true
  end
  if self.data.oldUser then
    self:UpdateGuide()
    return true
  end
  return false
end

function mainDataMgr:UpdateGuide()
  local mainCtrl = GetInst("MiniUIManager"):GetCtrl("main")
  if mainCtrl then
    mainCtrl:UpdateGuide(1)
  end
end

function mainDataMgr:BolGuide()
  if self.data.newUser then
    return true
  end
  if self.data.oldUser then
    return true
  end
  return false
end

function mainDataMgr:InitAbTestFlag(forceCfg, callback)
  local CltVersion = LuaInterface and LuaInterface.getCltVersion and LuaInterface:getCltVersion() or 0
  if CltVersion then
    if 68096 <= CltVersion then
      if threadpool.running then
        self:InitAbTestCfg(forceCfg, callback)
        self:InitAbTestStartCfg(forceCfg)
      else
        threadpool:work(function()
          self:InitAbTestCfg(forceCfg, callback)
          self:InitAbTestStartCfg(forceCfg)
        end)
      end
    else
      self:SetSwitch(false)
      self:SetStartSwitch(false)
      if callback then
        callback()
      end
    end
  else
    self:SetSwitch(false)
    self:SetStartSwitch(false)
    if callback then
      callback()
    end
  end
end

function mainDataMgr:InitAbTestCfg(forceCfg, callback)
  local TempForceCfg = false
  if forceCfg then
    TempForceCfg = true
  end
  local bolInApi = false
  if GetClientInfo().getApiId then
    local apiId = GetClientInfo():getApiId()
    for _, id in ipairs(ApiIdsForNewUi) do
      if id == apiId then
        bolInApi = true
        break
      end
    end
  end
  if bolInApi then
    if TempForceCfg or self.data.abTestCfg and next(self.data.abTestCfg) == nil then
      ShowLoadLoopFrame(true, "mainDataMgr:InitAbTestCfg")
      local code, ret = self:RequestNewAbTestCfg()
      local retC = JSON:decode(ret)
      if retC and retC.code == ErrorCode.OK then
        self.data.abTestCfg = retC.data
      end
      ShowLoadLoopFrame(false)
    end
    local bHit = self:AB_Test_Hit("exp_home_new_ui", self.data.abTestCfg)
    self:SetSwitch(bHit)
    if callback then
      callback()
    end
  else
    self:SetSwitch(false)
    self:SetStartSwitch(false)
    if callback then
      callback()
    end
  end
end

function mainDataMgr:InitAbTestStartCfg(forceCfg)
  local TempForceCfg = false
  if forceCfg then
    TempForceCfg = true
  end
  if TempForceCfg or self.data.abTestCfg and next(self.data.abTestCfg) == nil then
    ShowLoadLoopFrame(true, "mainDataMgr:InitAbTestCfg")
    local code, ret = self:RequestNewAbTestCfg()
    local retC = JSON:decode(ret)
    if retC and retC.code == ErrorCode.OK then
      self.data.abTestCfg = retC.data
    end
    ShowLoadLoopFrame(false)
  end
  local bHitStart = self:AB_TestStart_Hit("exp_home_new_start", self.data.abTestCfg)
  self:SetStartSwitch(bHitStart)
end

function mainDataMgr:RequestNewAbTestCfg()
  local url = g_http_root .. "miniw/ab_test?act=ab_test_all&" .. http_getS1GuardMap("ab_test_all")
  local uin_ = AccountManager:getUin() or get_default_uin()
  if tonumber(uin_) == 1 then
    url = g_http_root .. "miniw/ab_test?act=ab_test_device_all&" .. http_getS1GuardMap("ab_test_device_all")
  end
  while not ns_http do
    threadpool:wait(0)
  end
  local timeout = 30
  local seq = gen_gid()
  ns_http.func.rpc_string_raw(url, function(ret)
    threadpool:notify(seq, ErrorCode.OK, ret)
  end, nil, nil, true)
  return threadpool:wait(seq, timeout)
end

function mainDataMgr:AB_Test_Hit(key, cfg)
  local hitTable = cfg or {}
  for _, v in ipairs(hitTable) do
    if v.type == "exp" and v.key == key then
      return true
    end
  end
  return false
end

function mainDataMgr:AB_TestStart_Hit(key, cfg)
  local hitTable = cfg or {}
  for _, v in ipairs(hitTable) do
    if v.type == "exp" and v.key == key then
      return true
    end
  end
  return false
end

function mainDataMgr:ifOldUserOnce()
  if not getkv("guide_new_user") then
    if not getkv("guide_old_user") then
      setkv("guide_old_user", 1)
      self:SetOldUser(true)
      return true
    else
      return false
    end
  else
    return false
  end
end

function mainDataMgr:CommonUinAbTestHit(key)
  local hitTable = self.data.commonUinAbTestCfg or {}
  for _, v in ipairs(hitTable) do
    if v.type == "exp" and v.key == key then
      return true
    end
  end
  return false
end

function mainDataMgr:AB_newFrameOfPlatform()
  return GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MultiPlayer)
end

function mainDataMgr:AB_singleP2P()
  do return true end
  local sig_key = "exp_singlemode"
  return ABTestMgr.IsABHitExpAccount(sig_key)
end

function mainDataMgr:AB_NewArchiveLobbyMain()
  if isEnableNewLobby and isEnableNewLobby() then
    return true
  end
  return false
end

function mainDataMgr:AB_SocialHall()
  return true
end
