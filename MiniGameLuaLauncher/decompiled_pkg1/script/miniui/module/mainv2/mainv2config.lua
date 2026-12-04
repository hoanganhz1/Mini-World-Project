local MainV2Config = Class("MainV2Config")
local instance

function MainV2Config:GetInst()
  if instance == nil then
    instance = ClassList.MainV2Config.instance()
    instance:onInitMainV2Cfg()
  end
  return instance
end

function MainV2Config:onInitMainV2Cfg()
  DebugV2LobbyLog("onInitMainV2Cfg")
  self.isUse = false
  self.moduleCfg = {}
  for i, moduleName in ipairs(G_V2LobbyConstants.MainModuleBtns) do
    self.moduleCfg[moduleName] = {}
    self.moduleCfg[moduleName].isUseNew = false
  end
end

function MainV2Config:loadMainV2Cfg(config)
  local TAG = "[loadMainV2Cfg] "
  DebugV2LobbyLog(TAG, "\231\148\168\230\136\183UIN=", AccountManager:getUin())
  self:onInitMainV2Cfg()
  self.isUse = false
  local curLobbyType = MainLobbyMgr:GetLobbyType()
  local isHitAB = self:CheckAbTest()
  if not isHitAB then
    DebugV2LobbyLog(TAG, "ABTest \228\184\141\233\128\154\232\191\135")
    if curLobbyType == G_V2LobbyConstants.LobbyType.LobbyV2 or curLobbyType == G_V2LobbyConstants.LobbyType.LobbyV3 or curLobbyType == G_V2LobbyConstants.LobbyType.LobbyV4 then
    else
      DebugV2LobbyLog(TAG, "\229\138\160\232\189\189\233\133\141\231\189\174-\230\152\175\229\144\166\229\144\175\231\148\168 ", self.isUse)
      return
    end
  end
  if not config.Home then
    DebugV2LobbyLog(TAG, "\229\138\160\232\189\189\233\133\141\231\189\174 gameframeplus=", config)
    self.isUse = check_apiid_ver_conditions_shop(config, false)
  else
    DebugV2LobbyLog(TAG, "\229\138\160\232\189\189\233\133\141\231\189\174 gameframepro=", config)
    if config.Home and config.Home == 1 then
      DebugV2LobbyLog("config.Home == 1")
      self.isUse = check_apiid_ver_conditions_shop(config, false)
      if self.isUse then
        for moduleName, moduleCfg in pairs(config) do
          if self.moduleCfg[moduleName] then
            self.moduleCfg[moduleName].isUseNew = moduleCfg.switch == 1 and check_apiid_ver_conditions_shop(moduleCfg, false)
          end
        end
      end
    end
    config.LobbyVer = 2
    if config.LobbyVer and config.LobbyVer ~= 1 then
      DebugV2LobbyLog("config.LobbyVer ~= 1 curLobbyType=", curLobbyType)
      if not self.isUse and (curLobbyType == G_V2LobbyConstants.LobbyType.LobbyV2 or curLobbyType == G_V2LobbyConstants.LobbyType.LobbyV3 or curLobbyType == G_V2LobbyConstants.LobbyType.LobbyV4) then
        DebugV2LobbyLog(TAG, "\229\138\160\232\189\189\233\133\141\231\189\174 V2\227\128\129V3\229\146\140V4\229\164\167\229\142\133\229\188\186\229\136\182\229\188\128\229\144\175\230\150\176\230\161\134\230\158\182")
        self.isUse = true
      else
      end
    end
  end
  DebugV2LobbyLog(TAG, "\229\138\160\232\189\189\233\133\141\231\189\174-\230\152\175\229\144\166\229\144\175\231\148\168 ", self.isUse)
end

function MainV2Config:isUseMainV2()
  return self.isUse
end

function MainV2Config:setUseMainV2(isUse)
  isUse = isUse or false
  self.isUse = isUse
  GetInst("GuideConfig"):SetUseOldConfig(not isUse)
end

function MainV2Config_isUseNewMultiLobby()
  if GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MultiPlayer) then
    MiniLog("lwtaoP MainV2Config_isUseNewMultiLobby 1")
    return 1
  end
  MiniLog("lwtaoP MainV2Config_isUseNewMultiLobby 0")
  return 0
end

function MainV2Config:isUseMainV2Module(module)
  return self.moduleCfg[module] and self.moduleCfg[module].isUseNew
end

function MainV2Config:CheckAbTest()
  return ABTestMgr.IsABHitExpAccount("work_new_home_new_framework")
end
