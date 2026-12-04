local UGCRemoteConfig = UGCClass("UGCRemoteConfig")
local instance

function UGCRemoteConfig:GetInst()
  if not instance then
    instance = UGCClassList.UGCRemoteConfig.instance()
  end
  return instance
end

function UGCRemoteConfig:Init()
  self._serverConfig = nil
end

UGCRemoteConfig.GameSetting = "GameSetting"
UGCRemoteConfig.TeachingCourseSwitch = "TeachingCourseSwitch"
UGCRemoteConfig.createWorldTemplete = "createWorldTemplete"
UGCRemoteConfig.createWorldTemplete_1 = "createWorldTemplete_1"
UGCRemoteConfig.createWorldTempleteTab = "createWorldTempleteTab"
UGCRemoteConfig.createWorldTempleteManagerList = "createWorldTempleteManagerList"
UGCRemoteConfig.GListOptimizeSwitch = "GListOptimizeSwitch"
UGCRemoteConfig.uiOfficalTemplete = "uiOfficalTemplete"
UGCRemoteConfig.blockTemplete = "blockTemplete"
UGCRemoteConfig.blockTempleteSwitch = "blockTempleteSwitch"
UGCRemoteConfig.bluePrintOfficeSwitch = "bluePrintOfficeSwitch"
UGCRemoteConfig.bluePrintOfficeTemplete = "bluePrintOfficeTemplete"
UGCRemoteConfig.hideOldSetButtonSwitch = "hideOldSetButtonSwitch"
UGCRemoteConfig.createWolrdNewModelSwitch = "createWolrdNewModelSwitch"
UGCRemoteConfig.uiTempleteSwitch = "uiTempleteSwitch"
UGCRemoteConfig.uiTemplete = "uiTemplete"
UGCRemoteConfig.blockCustomTemplate = "blockCustomTemplate"
UGCRemoteConfig.WorkspaceArrangeMode = "WorkspaceArrangeMode"
UGCRemoteConfig.BehaviorEditorMode = "toggle_aibehavior_editor"
UGCRemoteConfig.OldmapCreateNewObjectSwitch = "OldmapCreateNewObjectSwitch"
UGCRemoteConfig.NewmapCreateNewObjectSwitch = "NewmapCreateNewObjectSwitch"
UGCRemoteConfig.UGCOfficialAIInfo = "UGCOfficialAIInfo"

function UGCRemoteConfig:GetConfigByKey(key)
  if self._serverConfig then
    return self._serverConfig[key]
  end
end

function UGCRemoteConfig:SetConfigFromCDN(config)
  if type(config) == "table" and next(config) then
    self._serverConfig = config
    if self._serverConfig[UGCRemoteConfig.GameSetting] then
      _G.navigation_setting.total = self._serverConfig[UGCRemoteConfig.GameSetting]
    end
  end
end

function UGCRemoteConfig:GetTeachingCourseSwitch()
  if self._serverConfig then
    return self:GetConfigByKey(self.TeachingCourseSwitch)
  end
end

function UGCRemoteConfig:GetGListOptimizeSwitch()
  if self._serverConfig then
    local val = self:GetConfigByKey(self.GListOptimizeSwitch)
    if val == false then
      return false
    end
  end
  return true
end

function UGCRemoteConfig:GetIsOpenBlockTemplete()
  local switchCfg = self:GetConfigByKey(self.blockTempleteSwitch)
  if switchCfg and switchCfg.open == 1 then
    return true
  else
    return false
  end
end

function UGCRemoteConfig:GetIsCanUseCreateTemplete()
  local switchCfg = self:GetConfigByKey(self.blockTempleteSwitch)
  return check_apiid_ver_conditions(switchCfg, false)
end

function UGCRemoteConfig:GetBluePrintManageSwitch()
  local switchCfg = self:GetConfigByKey(self.bluePrintOfficeSwitch)
  return check_apiid_ver_conditions(switchCfg, false)
end

function UGCRemoteConfig:GetWorldTempleteManageSwitch()
  local switchCfg = self:GetConfigByKey(self.createWorldTempleteManagerList)
  return check_apiid_ver_conditions(switchCfg, false)
end

function UGCRemoteConfig:GetHideOldSetButtonSwitch()
  local switchCfg = self:GetConfigByKey(self.hideOldSetButtonSwitch)
  return check_apiid_ver_conditions(switchCfg, false)
end

function UGCRemoteConfig:GetCreateWolrdNewModelSwitch()
  local switchCfg = self:GetConfigByKey(self.createWolrdNewModelSwitch)
  return check_apiid_ver_conditions(switchCfg, false)
end

function UGCRemoteConfig:GetIsWorkSpaceArrangeMode()
  local switchCfg = self:GetConfigByKey(self.WorkspaceArrangeMode)
  return check_apiid_ver_conditions(switchCfg, false)
end

function UGCRemoteConfig:GetBehaviorEditorModeEnableSwitch()
  local switchCfg = self:GetConfigByKey(self.BehaviorEditorMode)
  return check_apiid_ver_conditions(switchCfg, false)
end

function UGCRemoteConfig:GetOldmapCreateNewObjectSwitch()
  local switchCfg = self:GetConfigByKey(self.OldmapCreateNewObjectSwitch)
  return check_apiid_ver_conditions(switchCfg, false)
end

function UGCRemoteConfig:GetNewmapCreateNewObjectSwitch()
  local switchCfg = self:GetConfigByKey(self.NewmapCreateNewObjectSwitch)
  return check_apiid_ver_conditions(switchCfg, false)
end
