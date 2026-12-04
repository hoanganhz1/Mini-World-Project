local gameSetAdvancedManager = Class("gameSetAdvancedManager")
local instance

function gameSetAdvancedManager:GetInst()
  if not instance then
    instance = ClassList.gameSetAdvancedManager.instance()
  end
  return instance
end

function gameSetAdvancedManager:Init()
  self.defaultConfigTbl = {
    [self:GetGraphicSettingTypeTbl().low] = "Default_GameConfiguration_Low.json",
    [self:GetGraphicSettingTypeTbl().middle] = "Default_GameConfiguration_Medium.json",
    [self:GetGraphicSettingTypeTbl().high] = "Default_GameConfiguration_High.json"
  }
  self.customGraphicSettingConfigPath = "Custom_GameConfiguration.json"
  self:InitEvent()
  self.bUserClick = false
  self.nAutoSetVDistance = nil
end

function gameSetAdvancedManager:InitEvent()
  SandboxLua.eventDispatcher:CreateEvent(nil, "ENTER_STORE")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "ENTER_STORE", function(context)
    GetInst("gameSetAdvancedManager"):SetLocalLight(true)
  end)
  SandboxLua.eventDispatcher:CreateEvent(nil, "EXIT_STORE")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "EXIT_STORE", function(context)
    GetInst("gameSetAdvancedManager"):SetDynamicLights(GetInst("gameSetAdvancedManager"):GetDynamicLights())
  end)
  SandboxLua.eventDispatcher:CreateEvent(nil, "GE_STUDIO_MAP_CUSTOM_CONFIG_LOAD")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "GE_STUDIO_MAP_CUSTOM_CONFIG_LOAD", function(context)
    GetInst("gameSetAdvancedManager"):StudioLoadMapCustomConfig()
  end)
end

function gameSetAdvancedManager:IsOpenNew()
  return true
end

function gameSetAdvancedManager:Open()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/common_comp"
  })
  GetInst("MiniUIManager"):OpenUI("gameSetAdvanced", "miniui/miniworld/gameSetAdvanced", "gameSetAdvancedAutoGen", {
    fullScreen = {Type = "Normal"}
  })
end

function gameSetAdvancedManager:Close()
  GetInst("MiniUIManager"):CloseUI("gameSetAdvancedAutoGen", true)
end

function gameSetAdvancedManager:HideUI()
  GetInst("MiniUIManager"):HideUI("gameSetAdvancedAutoGen")
end

function gameSetAdvancedManager:isPC()
  return GetClientInfo():isPC()
end

function gameSetAdvancedManager:isMobile()
  return GetClientInfo():isMobile()
end

function gameSetAdvancedManager:InitFps()
  local hasCustomConfigFile = GameConfigMgr:CheckCustomUserConfigIsExist(self.customGraphicSettingConfigPath)
  local fps_custom = GetIWorldConfig():getGameData("fps_custom")
  if not hasCustomConfigFile or fps_custom == 0 then
    GetIWorldConfig():setGameData("fps_custom", self:GetFpsTypeTbl().low)
  end
  fps_custom = self:GetFps()
  self:SetFps(fps_custom)
end

function gameSetAdvancedManager:InitFog()
  local fog = self:GetFog()
  if fog == GetInst("gameSetAdvancedManager"):GetFogTypeTbl().none or fog == GetInst("gameSetAdvancedManager"):GetFogTypeTbl().disable then
    fog = GetInst("gameSetAdvancedManager"):GetFogTypeTbl().none
  end
  self:SetFog(fog)
end

function gameSetAdvancedManager:InitShadow(bLoadDefaultCfg)
  local shadow = self:GetShadow()
  if bLoadDefaultCfg then
    local graphic_setting = GetInst("gameSetAdvancedManager"):GetGraphicSetting()
    if graphic_setting == GetInst("gameSetAdvancedManager"):GetGraphicSettingTypeTbl().low then
      shadow = GetInst("gameSetAdvancedManager"):GetSwitchTypeTbl().close
    else
      shadow = GetInst("gameSetAdvancedManager"):GetSwitchTypeTbl().open
    end
  end
  self:SetShadow(shadow)
end

function gameSetAdvancedManager:InitReflect(bLoadDefaultCfg)
  local reflect = self:GetReflect()
  if bLoadDefaultCfg then
    local graphic_setting = GetInst("gameSetAdvancedManager"):GetGraphicSetting()
    if graphic_setting == GetInst("gameSetAdvancedManager"):GetGraphicSettingTypeTbl().low or graphic_setting == GetInst("gameSetAdvancedManager"):GetGraphicSettingTypeTbl().middle then
      reflect = GetInst("gameSetAdvancedManager"):GetSwitchTypeTbl().close
    else
      reflect = GetInst("gameSetAdvancedManager"):GetSwitchTypeTbl().open
    end
  end
  self:SetReflect(reflect)
end

function gameSetAdvancedManager:InitDynamicLights(bLoadDefaultCfg)
  local dynamicLights = self:GetDynamicLights()
  if bLoadDefaultCfg then
    local graphic_setting = GetInst("gameSetAdvancedManager"):GetGraphicSetting()
    if graphic_setting == GetInst("gameSetAdvancedManager"):GetGraphicSettingTypeTbl().low or graphic_setting == GetInst("gameSetAdvancedManager"):GetGraphicSettingTypeTbl().middle then
      dynamicLights = GetInst("gameSetAdvancedManager"):GetSwitchTypeTbl().close
    else
      dynamicLights = GetInst("gameSetAdvancedManager"):GetSwitchTypeTbl().open
    end
  end
  self:SetDynamicLights(dynamicLights)
end

function gameSetAdvancedManager:InitAutoSetViewDistance()
  local hasCustomConfigFile = GameConfigMgr:CheckCustomUserConfigIsExist(self.customGraphicSettingConfigPath)
  if not hasCustomConfigFile then
    self:SetAutoSetViewDistance(self:GetSwitchTypeTbl().open)
  end
  if self.nAutoSetVDistance and self.nAutoSetVDistance < self:GetVDistance() then
    self:SetVDistance(self.nAutoSetVDistance)
    self.nAutoSetVDistance = nil
  end
end

function gameSetAdvancedManager:LoadSetFromCurConfig(bLoadDefaultCfg)
  self:InitFps()
  self:InitFog()
  self:InitShadow(bLoadDefaultCfg)
  self:InitReflect(bLoadDefaultCfg)
  self:InitDynamicLights(bLoadDefaultCfg)
  self:InitAutoSetViewDistance()
  GetInst("gameSetAdvancedManager"):AppalyGameSetData(true)
end

function gameSetAdvancedManager:UserClick()
  if not self.bUserClick then
    self.bUserClick = true
    if GameConfigMgr.IsRawConfig and GameConfigMgr:IsRawConfig() and GameConfigMgr.SetRawConfigFlag then
      GameConfigMgr:SetRawConfigFlag(false)
    end
  end
end

function gameSetAdvancedManager:GetForceCheckVer()
  if not isAbroadEvn() then
    return 1
  else
    return 0
  end
end

function gameSetAdvancedManager:UpdateForceCheckVer()
  if GameConfigMgr.SetConfigVersion then
    GameConfigMgr:SetConfigVersion(self:GetForceCheckVer())
  end
end

function gameSetAdvancedManager:IsForceCheckConfig()
  local cfgVer = 0
  if GameConfigMgr.GetConfigVersion then
    cfgVer = GameConfigMgr:GetConfigVersion()
  else
    return false
  end
  local checkVer = self:GetForceCheckVer()
  if cfgVer < checkVer then
    return true
  end
  return false
end

function gameSetAdvancedManager:AdjustGraphicSetting()
  local graphic_setting = self:GetGraphicSettingTypeTbl().middle
  local qualityValue = GameConfigMgr:GetSettingQualityValueByDevice("")
  if qualityValue == 1 or qualityValue == 2 then
    graphic_setting = self:GetGraphicSettingTypeTbl().low
  elseif qualityValue == 3 then
    graphic_setting = self:GetGraphicSettingTypeTbl().middle
  elseif qualityValue == 4 then
    graphic_setting = self:GetGraphicSettingTypeTbl().high
  end
  self:SetGraphicSetting(graphic_setting)
  self:UpdateForceCheckVer()
  self:SaveCustomConfig()
end

function gameSetAdvancedManager:InitConfig()
  local hasCustomConfigFile = GameConfigMgr:CheckCustomUserConfigIsExist(self.customGraphicSettingConfigPath)
  if not hasCustomConfigFile then
    self:AdjustGraphicSetting()
  else
    self:LoadCustomConfig()
    local bForceCheckConfig = self:IsForceCheckConfig()
    if bForceCheckConfig then
      self:AdjustGraphicSetting()
    end
  end
end

function gameSetAdvancedManager:LoadDefaultConfig(graphic_setting)
  if self.defaultConfigTbl[graphic_setting] then
    GameConfigMgr:LoadGameConfig(self.defaultConfigTbl[graphic_setting])
    self:LoadSetFromCurConfig(true)
  end
end

function gameSetAdvancedManager:LoadCustomConfig()
  GameConfigMgr:LoadGameConfig(self.customGraphicSettingConfigPath)
  self:LoadSetFromCurConfig()
end

function gameSetAdvancedManager:SaveCustomConfig()
  GameConfigMgr:SaveGameConfig(self.customGraphicSettingConfigPath)
end

function gameSetAdvancedManager:RestoreDefaultConfig(t_DefaultSetData)
  self:SetGraphicSetting(t_DefaultSetData.graphic_setting)
  self:SetTreeShape(t_DefaultSetData.treeshape)
  self:SetVibrate(t_DefaultSetData.vibrate)
  if isAbroadEvn() then
    GetInst("eventMgr"):dispatch("GAME_SET_ADVANCED_REFRESH")
  else
    g_LuaEvent:dispatchEvent(ET.GAME_SET_ADVANCED_REFRESH)
  end
end

function gameSetAdvancedManager:NeedShowHighGraphicTips()
  return false
end

function gameSetAdvancedManager:GetSwitchTypeTbl()
  self.switchTypeTbl = self.switchTypeTbl or {open = 1, close = 0}
  return self.switchTypeTbl
end

function gameSetAdvancedManager:GetGraphicSettingTypeTbl()
  self.graphicSettingTypeTbl = self.graphicSettingTypeTbl or {
    low = 0,
    middle = 1,
    high = 2
  }
  return self.graphicSettingTypeTbl
end

function gameSetAdvancedManager:GetTransformGraphicSettingTypeTbl()
  self.transformGraphicSettingTypeTbl = self.transformGraphicSettingTypeTbl or {
    self:GetGraphicSettingTypeTbl().low,
    self:GetGraphicSettingTypeTbl().middle,
    self:GetGraphicSettingTypeTbl().high
  }
  return self.transformGraphicSettingTypeTbl
end

function gameSetAdvancedManager:GetGraphicSettingTypeMax()
  return table.num_pairs(self:GetGraphicSettingTypeTbl())
end

function gameSetAdvancedManager:GetGraphicSetting()
  local graphic_setting = GameConfigMgr:GetGraphicsQuality()
  return graphic_setting
end

function gameSetAdvancedManager:SetGraphicSetting(graphic_setting)
  GameConfigMgr:SetGraphicsQuality(graphic_setting)
  self:LoadDefaultConfig(graphic_setting)
end

function gameSetAdvancedManager:GetVDistanceTypeTbl()
  self.vDistanceTypeTbl = self.vDistanceTypeTbl or {
    near = 0,
    middle = 1,
    far = 2,
    further = 3,
    farthest = 4
  }
  return self.vDistanceTypeTbl
end

function gameSetAdvancedManager:GetTransformVDistanceTypeTbl()
  self.transformVDistanceTypeTbl = self.transformVDistanceTypeTbl or {
    self:GetVDistanceTypeTbl().near,
    self:GetVDistanceTypeTbl().middle,
    self:GetVDistanceTypeTbl().far,
    self:GetVDistanceTypeTbl().further,
    self:GetVDistanceTypeTbl().farthest
  }
  return self.transformVDistanceTypeTbl
end

function gameSetAdvancedManager:GetVDistanceTypeMax()
  return table.num_pairs(self:GetVDistanceTypeTbl())
end

function gameSetAdvancedManager:GetVDistance()
  local view_distance = GameConfigMgr:GetVisionLevel()
  return view_distance
end

function gameSetAdvancedManager:SetVDistance(view_distance)
  GameConfigMgr:SetVisionLevel(view_distance)
end

function gameSetAdvancedManager:AutoSetVDistance(view_distance)
  if self:GetVDistance() == view_distance then
    return
  end
  self.nAutoSetVDistance = view_distance
  self:SetVDistance(view_distance)
  GetInst("gameSetAdvancedManager"):AppalyGameSetData(true)
  if isAbroadEvn() then
    GetInst("eventMgr"):dispatch("GAME_SET_ADVANCED_REFRESH")
  else
    g_LuaEvent:dispatchEvent(ET.GAME_SET_ADVANCED_REFRESH)
  end
end

function gameSetAdvancedManager:GetFogTypeTbl()
  self.fogTypeTbl = self.fogTypeTbl or {
    none = 0,
    disable = 1,
    linear = 2,
    exp = 4,
    height = 8
  }
  return self.fogTypeTbl
end

function gameSetAdvancedManager:GetFog()
  local fog = GameConfigMgr:GetFogEffect()
  return fog
end

function gameSetAdvancedManager:SetFog(fog)
  GetIWorldConfig():setGameData("fog", fog)
  GameConfigMgr:SetFogEffect(fog)
end

function gameSetAdvancedManager:GetGodray()
  local godray = GameConfigMgr:GetVolumetricLights()
  return godray
end

function gameSetAdvancedManager:SetGodray(godray)
  GameConfigMgr:SetVolumetricLights(godray)
end

function gameSetAdvancedManager:GetColorFilter()
  local colorfilter = GameConfigMgr:GetLutFilter()
  return colorfilter
end

function gameSetAdvancedManager:SetColorFilter(colorfilter)
  GameConfigMgr:SetLutFilter(colorfilter)
end

function gameSetAdvancedManager:GetFloodlight()
  local floodlight = GameConfigMgr:GetBloom()
  return floodlight
end

function gameSetAdvancedManager:SetFloodlight(floodlight)
  GameConfigMgr:SetBloom(floodlight)
end

function gameSetAdvancedManager:GetFpsTypeTbl()
  self.fpsTypeTbl = self.fpsTypeTbl or {
    low = 30,
    high = 60,
    unlimited = 1
  }
  return self.fpsTypeTbl
end

function gameSetAdvancedManager:GetTransformFpsTypeTbl()
  self.transformFpsTypeTbl = self.transformFpsTypeTbl or {
    self:GetFpsTypeTbl().low,
    self:GetFpsTypeTbl().high,
    self:GetFpsTypeTbl().unlimited
  }
  return self.transformFpsTypeTbl
end

function gameSetAdvancedManager:GetFpsTypeMax()
  return table.num_pairs(self:GetFpsTypeTbl())
end

function gameSetAdvancedManager:GetFps()
  local fps_custom = GetIWorldConfig():getGameData("fps_custom")
  if GetInst("gameSetAdvancedManager"):isMobile() and fps_custom == self:GetFpsTypeTbl().unlimited then
    fps_custom = self:GetFpsTypeTbl().high
  end
  return fps_custom
end

function gameSetAdvancedManager:ConfigTransformSetFps(fps_custom)
  local limit_fps_config = {
    PC_LIMIT_ON = 80,
    PC_LIMIT_OFF = 240,
    MOBILE_LIMIT_ON = 30,
    MOBILE_LIMIT_OFF = 60
  }
  if fps_custom == self:GetFpsTypeTbl().low then
    if GetInst("gameSetAdvancedManager"):isMobile() then
      return limit_fps_config.MOBILE_LIMIT_ON
    else
      return limit_fps_config.PC_LIMIT_ON
    end
  elseif fps_custom == self:GetFpsTypeTbl().high or fps_custom == self:GetFpsTypeTbl().unlimited then
    if GetInst("gameSetAdvancedManager"):isMobile() then
      return limit_fps_config.MOBILE_LIMIT_OFF
    else
      return limit_fps_config.PC_LIMIT_OFF
    end
  end
end

function gameSetAdvancedManager:SetFps(fps_custom)
  GetIWorldConfig():setGameData("fps_custom", fps_custom)
  if fps_custom == self:GetFpsTypeTbl().low then
    GetClientApp():SetLimitFPSFromLua(true, self:ConfigTransformSetFps(fps_custom))
  else
    GetClientApp():SetLimitFPSFromLua(false, self:ConfigTransformSetFps(fps_custom))
  end
end

function gameSetAdvancedManager:GetFpsShow()
  local fps_show = GetIWorldConfig():getGameData("fpsbuttom")
  return fps_show
end

function gameSetAdvancedManager:SetFpsShow(fps_show)
  GetIWorldConfig():setGameData("fpsbuttom", fps_show)
end

function gameSetAdvancedManager:GetTreeShapeTypeTbl()
  self.treeShapeTypeTbl = self.treeShapeTypeTbl or {square = 0, circle = 1}
  return self.treeShapeTypeTbl
end

function gameSetAdvancedManager:GetTransformTreeShapeTypeTbl()
  self.transformTreeShapeTypeTbl = self.transformTreeShapeTypeTbl or {
    self:GetTreeShapeTypeTbl().square,
    self:GetTreeShapeTypeTbl().circle
  }
  return self.transformTreeShapeTypeTbl
end

function gameSetAdvancedManager:GetTreeShapeTypeMax()
  return table.num_pairs(self:GetTreeShapeTypeTbl())
end

function gameSetAdvancedManager:GetTreeShape()
  local treeshape = GetIWorldConfig():getGameData("treeshape")
  return treeshape
end

function gameSetAdvancedManager:SetTreeShape(treeshape)
  GetIWorldConfig():setGameData("treeshape", treeshape)
end

function gameSetAdvancedManager:GetBlockShapeTypeTbl()
  self.blockShapeTypeTbl = self.blockShapeTypeTbl or {round_angle = 0, right_angle = 1}
  return self.blockShapeTypeTbl
end

function gameSetAdvancedManager:GetTransformBlockShapeTypeTbl()
  self.transformBlockShapeTypeTbl = self.transformBlockShapeTypeTbl or {
    self:GetBlockShapeTypeTbl().round_angle,
    self:GetBlockShapeTypeTbl().right_angle
  }
  return self.transformBlockShapeTypeTbl
end

function gameSetAdvancedManager:GetBlockShapeTypeMax()
  return table.num_pairs(self:GetBlockShapeTypeTbl())
end

function gameSetAdvancedManager:GetBlockShape()
  local blockshape = GetIWorldConfig():getGameData("blockshape")
  return blockshape
end

function gameSetAdvancedManager:SetBlockShape(blockshape)
  GetIWorldConfig():setGameData("blockshape", blockshape)
end

function gameSetAdvancedManager:GetVibrate()
  local vibrate = GetIWorldConfig():getGameData("vibrate")
  return vibrate
end

function gameSetAdvancedManager:SetVibrate(vibrate)
  GetIWorldConfig():setGameData("vibrate", vibrate)
end

function gameSetAdvancedManager:GetShadow()
  local shadow = GameConfigMgr:GetRealTimeShadows()
  return shadow
end

function gameSetAdvancedManager:SetShadow(shadow)
  GameConfigMgr:SetRealTimeShadows(shadow)
end

function gameSetAdvancedManager:GetReflect()
  local reflect = GameConfigMgr:GetWaterReflection()
  return reflect
end

function gameSetAdvancedManager:SetReflect(reflect)
  GameConfigMgr:SetWaterReflection(reflect)
end

function gameSetAdvancedManager:GetDynamicLights()
  local dynamicLight = GetIWorldConfig():getGameData("dynamicLights")
  return dynamicLight
end

function gameSetAdvancedManager:SetDynamicLights(dynamicLights)
  GetIWorldConfig():setGameData("dynamicLights", dynamicLights)
  if dynamicLights == GetInst("gameSetAdvancedManager"):GetSwitchTypeTbl().open then
    self:SetLocalLight(true)
  else
    self:SetLocalLight(false)
  end
end

function gameSetAdvancedManager:SetLocalLight(dynamicLights)
  if GameConfigMgr and GameConfigMgr.SetLocalLight then
    GameConfigMgr:SetLocalLight(dynamicLights)
  end
end

function gameSetAdvancedManager:StudioLoadMapCustomConfig()
  local ctrl = GetInst("MiniUIManager"):GetCtrl("gameSetAdvanced")
  if ctrl then
    ctrl:StudioLoadMapCustomConfigRefreshView()
  end
end

function gameSetAdvancedManager:GetAutoSetViewDistance()
  local autoSetViewDistance = GetIWorldConfig():getGameData("autoSetViewDistance")
  return autoSetViewDistance
end

function gameSetAdvancedManager:SetAutoSetViewDistance(autoSetViewDistance)
  GetIWorldConfig():setGameData("autoSetViewDistance", autoSetViewDistance)
end

function gameSetAdvancedManager:AppalyGameSetData(bl)
  GetClientInfo():appalyGameSetData(bl)
end

return gameSetAdvancedManager
