local UGCEnvInterface = Class("UGCEnvInterface")
local instance

function UGCEnvInterface:GetInst()
  if instance == nil then
    instance = ClassList.UGCEnvInterface.instance()
  end
  return instance
end

function UGCEnvInterface:Init()
  self.maxTimeNode = 8
  self.isFilterTemplateTriggerEnter = nil
  self.isSkyTemplateTriggerEnter = nil
  self.afterEnvInit = false
end

function UGCEnvInterface:OnEnterWorld()
  if not self.afterEnvInit then
    self:Refresh(true)
    self.afterEnvInit = true
  end
end

function UGCEnvInterface:Refresh(isEnterWorld)
  EnvSetData:OnLoadData()
  if not UGCEnvMgr then
    return
  end
  local timePassing = EnvSetData:GetTimePassing()
  if timePassing then
    UGCEnvMgr:SetTimeSpeed(timePassing)
  end
  self:RefreshData(isEnterWorld)
  local timeId = UGCEnvMgr:ChangeTimeNodeByWorldTime()
  EnvSetData:SetCurSkyBoxIx(timeId)
  self:RefreshSkyDataOneTime()
end

function UGCEnvInterface:QuitWorld()
  if UGCModeMgr and UGCModeMgr:IsEditing() then
    EnvSetData:FullshData()
  end
  if not UGCEnvMgr then
    return
  end
  UGCEnvMgr:SetIsUGCCustomSky(false)
  UGCEnvMgr:SetPostProcessEnable(false)
  local timePassing = EnvSetData:GetTimePassing()
  if timePassing then
    UGCEnvMgr:SetTimeSpeed(1)
  end
  EnvSetData:InitPostProcessInfo()
  self:RefreshPostProcessData()
  EnvSetData:Clear()
  self.afterEnvInit = false
end

function UGCEnvInterface:GameExit()
  self:QuitWorld()
end

function UGCEnvInterface:Save()
  EnvSetData:FullshData()
end

function UGCEnvInterface:RefreshSkyDataNoTime()
  local skyTex = EnvSetData:GetSkyTex()
  if skyTex and skyTex.path then
    UGCEnvMgr:SetSkyTexByPath(skyTex.path, skyTex.isCubeTex)
  else
    UGCEnvMgr:SetSkyTexByPath("")
  end
  local sunTex = EnvSetData:GetSunTex()
  if sunTex and sunTex.path then
    UGCEnvMgr:SetSunTexByPath(sunTex.path)
  else
    UGCEnvMgr:SetSunTexByPath("")
  end
  local moonTex = EnvSetData:GetMoonTex()
  if moonTex and moonTex.path then
    UGCEnvMgr:SetMoonTexByPath(moonTex.path)
  else
    UGCEnvMgr:SetMoonTexByPath("")
  end
end

function UGCEnvInterface:RefreshSkyDataOneTime()
  local skyLightColor = EnvSetData:GetSkyLightColor()
  if skyLightColor then
    UGCEnvMgr:SetSkyLightColor(skyLightColor.r, skyLightColor.g, skyLightColor.b)
  end
  local ambientColor = EnvSetData:GetSkyAmbientColor()
  if ambientColor then
    UGCEnvMgr:SetAmbientColor(ambientColor.r, ambientColor.g, ambientColor.b)
  end
  local skyTopColor = EnvSetData:GetSkyTopColor()
  if skyTopColor then
    UGCEnvMgr:SetTopColor(skyTopColor.r, skyTopColor.g, skyTopColor.b)
  end
  local skyMidColor = EnvSetData:GetSkyMidColor()
  if skyMidColor then
    UGCEnvMgr:SetMidColor(skyMidColor.r, skyMidColor.g, skyMidColor.b)
  end
  local skyBottomColor = EnvSetData:GetSkyBottomColor()
  if skyBottomColor then
    UGCEnvMgr:SetBottomColor(skyBottomColor.r, skyBottomColor.g, skyBottomColor.b)
  end
  local skySunColor = EnvSetData:GetSkySunColor()
  if skySunColor then
    UGCEnvMgr:SetSunColor(skySunColor.r, skySunColor.g, skySunColor.b)
  end
  local skySunWidth = EnvSetData:GetSkySunWidth()
  if skySunWidth then
    UGCEnvMgr:SetSunWidth(skySunWidth)
  end
  local SkyMoonColor = EnvSetData:GetSkyMoonColor()
  if SkyMoonColor then
    UGCEnvMgr:SetMoonColor(SkyMoonColor.r, SkyMoonColor.g, SkyMoonColor.b)
  end
  local skyMoonWidth = EnvSetData:GetSkyMoonWidth()
  if skyMoonWidth then
    UGCEnvMgr:SetMoonWidth(skyMoonWidth)
  end
  local skyStarDensity = EnvSetData:GetSkyStarDensity()
  if skyStarDensity then
    UGCEnvMgr:SetStarDensity(skyStarDensity)
  end
  local fogEnable = EnvSetData:GetFogEnable()
  if fogEnable ~= nil then
    UGCEnvMgr:SetFogEnable(fogEnable)
  end
  local fogRangeMin = EnvSetData:GetFogRangeMin()
  if fogRangeMin then
    UGCEnvMgr:SetFogRangeMin(fogRangeMin)
  end
  local fogRangeMax = EnvSetData:GetFogRangeMax()
  if fogRangeMax then
    UGCEnvMgr:SetFogRangeMax(fogRangeMax)
  end
  local fogColor = EnvSetData:GetFogColor()
  if fogColor then
    UGCEnvMgr:SetFogColor(fogColor.r, fogColor.g, fogColor.b)
  end
  local cloudSpeed = EnvSetData:GetCloudSpeed()
  if cloudSpeed then
    UGCEnvMgr:SetCloudSpeed(cloudSpeed)
  end
  local cloudDensity = EnvSetData:GetCloudDensity()
  if cloudDensity then
    UGCEnvMgr:SetCloudDensity(cloudDensity)
  end
  local cloudColor = EnvSetData:GetCloudColor()
  if cloudColor then
    UGCEnvMgr:SetCloudColor(cloudColor.r, cloudColor.g, cloudColor.b)
  end
  local cloudHeight = EnvSetData:GetCloudHeight()
  if cloudHeight then
    UGCEnvMgr:SetCloudHeight(cloudHeight)
  end
end

function UGCEnvInterface:RefreshSkyData()
  if EnvSetData:IsDefaultSky() then
    UGCEnvMgr:SetIsUGCCustomSky(false)
  else
    UGCEnvMgr:SetIsUGCCustomSky(true)
  end
  self:RefreshSkyDataNoTime()
  for index = 1, self.maxTimeNode do
    UGCEnvMgr:ChangeTimeNode(index - 1)
    EnvSetData:SetCurSkyBoxIx(index)
    self:RefreshSkyDataOneTime()
  end
end

function UGCEnvInterface:RefreshParticleData()
end

function UGCEnvInterface:RefreshPostProcessData(isEnterWorld)
  if EnvSetData:IsDefaultPostProcess() then
    UGCEnvMgr:SetPostProcessEnable(false)
  else
    UGCEnvMgr:SetPostProcessEnable(true)
  end
  local postProcesssGain = EnvSetData:GetPostProcesssGain()
  if postProcesssGain then
    UGCEnvMgr:SetColorGradingGain(postProcesssGain.r, postProcesssGain.g, postProcesssGain.b)
  end
  local postProcesssContrast = EnvSetData:GetPostProcesssContrast()
  if postProcesssContrast then
    UGCEnvMgr:SetColorGradingContrast(postProcesssContrast)
  end
  local postProcesssSaturation = EnvSetData:GetPostProcesssSaturation()
  if postProcesssSaturation then
    UGCEnvMgr:SetColorGradingSaturation(postProcesssSaturation)
  end
  local lutTexTemp = EnvSetData:GetLutTexTemplateByIndex()
  if lutTexTemp and lutTexTemp.texPath then
    UGCEnvMgr:SetColorGradingLut(lutTexTemp.texPath)
  else
    UGCEnvMgr:SetColorGradingLut("")
  end
  local postProcesssBloomIntensity = EnvSetData:GetPostProcesssBloomIntensity()
  if postProcesssBloomIntensity then
    UGCEnvMgr:SetBloomIntensity(postProcesssBloomIntensity)
  end
  local postProcesssExposureIntensity = EnvSetData:GetPostProcesssExposureIntensity()
  if postProcesssExposureIntensity then
    UGCEnvMgr:SetExposureIntensity(postProcesssExposureIntensity)
  end
  local postProcesssGammaIntensity = EnvSetData:GetPostProcesssGammaIntensity()
  if postProcesssGammaIntensity then
    UGCEnvMgr:SetGammaIntensity(postProcesssGammaIntensity)
  end
  self:SetDofEnable(false)
  local postProcesssGodRayIntensity = EnvSetData:GetPostProcesssGodRayIntensity()
  if postProcesssGodRayIntensity then
    UGCEnvMgr:SetGodRayIntensity(postProcesssGodRayIntensity)
  end
  local postProcesssFilmicTonemapSlope = EnvSetData:GetPostProcesssFilmicTonemapSlope()
  if postProcesssFilmicTonemapSlope then
    UGCEnvMgr:SetFilmicTonemapSlope(postProcesssFilmicTonemapSlope)
  end
  local postProcesssFilmicTonemapToe = EnvSetData:GetPostProcesssFilmicTonemapToe()
  if postProcesssFilmicTonemapToe then
    UGCEnvMgr:SetFilmicTonemapToe(postProcesssFilmicTonemapToe)
  end
  local postProcesssFilmicTonemapShoulder = EnvSetData:GetPostProcesssFilmicTonemapShoulder()
  if postProcesssFilmicTonemapShoulder then
    UGCEnvMgr:SetFilmicTonemapShoulder(postProcesssFilmicTonemapShoulder)
  end
  local postProcesssFilmicTonemapBlackClip = EnvSetData:GetPostProcesssFilmicTonemapBlackClip()
  if postProcesssFilmicTonemapBlackClip then
    UGCEnvMgr:SetFilmicTonemapBlackClip(postProcesssFilmicTonemapBlackClip)
  end
  local postProcesssFilmicTonemapWhiteClip = EnvSetData:GetPostProcesssFilmicTonemapWhiteClip()
  if postProcesssFilmicTonemapWhiteClip then
    UGCEnvMgr:SetFilmicTonemapWhiteClip(postProcesssFilmicTonemapWhiteClip)
  end
end

function UGCEnvInterface:RefreshData(isEnterWorld)
  if not isEnterWorld or not self.isSkyTemplateTriggerEnter then
    self:RefreshSkyData()
  else
    self.isSkyTemplateTriggerEnter = nil
  end
  self:RefreshParticleData()
  if not isEnterWorld or not self.isFilterTemplateTriggerEnter then
    self:RefreshPostProcessData(isEnterWorld)
  else
    self.isFilterTemplateTriggerEnter = nil
  end
end

function UGCEnvInterface:OnChangeSkyTemplate()
  local timeId = EnvSetData:GetCurSkyBoxIx()
  self:RefreshSkyDataNoTime()
  self:RefreshSkyData()
  UGCEnvMgr:ChangeTimeNode(timeId - 1)
  EnvSetData:SetCurSkyBoxIx(timeId)
  self:RefreshSkyDataOneTime()
end

function UGCEnvInterface:OnChangePostProcessTemplate()
  self:RefreshPostProcessData()
end

function UGCEnvInterface:TimeNode2Index(time)
  local timeNodesCheck = {
    6,
    8,
    12,
    16,
    18,
    20,
    24,
    4
  }
  local curTime = time
  if curTime == 0 then
    curTime = 24
  end
  local timeIndex = -1
  for index = 1, #timeNodesCheck do
    if timeNodesCheck[index] == curTime then
      timeIndex = index
      break
    end
  end
  return timeIndex
end

function UGCEnvInterface:HexStr2RGB(hex)
  local color = {
    r = 0,
    g = 0,
    b = 0
  }
  if string.find(hex, "0x") then
    hex = string.sub(hex, 3)
    local len = string.len(hex)
    if len == 1 then
      color.b = tonumber(string.sub(hex, 1, 1), 16)
    elseif len <= 2 then
      color.b = tonumber(string.sub(hex, 1, 2), 16)
    elseif len <= 4 then
      color.g = tonumber(string.sub(hex, 1, len - 2), 16)
      color.b = tonumber(string.sub(hex, len - 1, len), 16)
    else
      color.r = tonumber(string.sub(hex, 1, len - 4), 16)
      color.g = tonumber(string.sub(hex, len - 3, len - 2), 16)
      color.b = tonumber(string.sub(hex, len - 1, len), 16)
    end
  end
  return color
end

function UGCEnvInterface:OnTriggerTask(playerid, tdata)
  if not UGCEnvMgr or not EnvSetData then
    return
  end
  local id = tdata[1]
  if not id or not tdata[2] then
    return
  end
  if not EnvSetData:HasData() then
    EnvSetData:OnLoadData()
  end
  if id == "SetTimeVanishingSpeed" then
    local value = tdata[2]
    UGCEnvMgr:SetTimeSpeed(value)
  elseif id == "SetSkyBoxTemplate" then
    local value = tdata[2]
    local prevTemplateIdx = EnvSetData:GetSkyTemplateIdx()
    EnvSetData:SetSkyTemplateIdx(value, true)
    self:OnChangeSkyTemplate()
    EnvSetData:SetSkyTemplateIdx(prevTemplateIdx, true)
    self.isSkyTemplateTriggerEnter = true
  elseif id == "SetSkyBoxMaps" then
    local imgPath = tdata[3]
    local itype = tdata[2]
    if not imgPath then
      return
    end
    local realImgPath = ""
    if type(imgPath) == "number" and GetDevUIResourceCsvCfg then
      local def = GetDevUIResourceCsvCfg():get(imgPath)
      if def then
        realImgPath = def.Url
      end
    else
      local tRes = StringSplit(imgPath, "_")
      if not tRes or #tRes < 3 then
        return
      end
      local imgType = tonumber(tRes[1])
      local realID = tRes[2] .. tRes[3]
      if imgType ~= DEVUI_ICONRES_TYPE_CUSTOMPIC then
        return
      end
      realImgPath = "data/http/custompic/" .. realID .. ".png_"
    end
    if EnvSetData:IsDefaultSky() then
      UGCEnvMgr:SetIsUGCCustomSky(true)
    end
    if itype == SKYBOXMAP.SKYMAP then
      UGCEnvMgr:SetSkyTexByPath(realImgPath)
    elseif itype == SKYBOXMAP.SUNMAP then
      UGCEnvMgr:SetSunTexByPath(realImgPath)
    else
      UGCEnvMgr:SetMoonTexByPath(realImgPath)
    end
  elseif id == "SetSkyBoxColor" then
    local timeNode = tdata[2]
    local itype = tdata[3]
    local colorStr = tdata[4]
    if not itype or not colorStr then
      return
    end
    local timeIndex = self:TimeNode2Index(timeNode)
    if 0 < timeIndex then
      UGCEnvMgr:ChangeTimeNode(timeIndex - 1)
      colorStr = self:ConvertColorNum2Str(colorStr)
      local color = self:HexStr2RGB(colorStr)
      if not (color and color.r and color.g) or not color.b then
        return
      end
      if EnvSetData:IsDefaultSky() then
        UGCEnvMgr:SetIsUGCCustomSky(true)
      end
      if itype == SKYBOXCOLOR.TOPCOLOR then
        UGCEnvMgr:SetTopColor(color.r, color.g, color.b)
      elseif itype == SKYBOXCOLOR.MIDDLECOLOR then
        UGCEnvMgr:SetMidColor(color.r, color.g, color.b)
      elseif itype == SKYBOXCOLOR.BOTTOMCOLOR then
        UGCEnvMgr:SetBottomColor(color.r, color.g, color.b)
      elseif itype == SKYBOXCOLOR.LIGHTCOLOR then
        UGCEnvMgr:SetSkyLightColor(color.r, color.g, color.b)
      elseif itype == SKYBOXCOLOR.ENVCOLOR then
        UGCEnvMgr:SetAmbientColor(color.r, color.g, color.b)
      elseif itype == SKYBOXCOLOR.SUNCOLOR then
        UGCEnvMgr:SetSunColor(color.r, color.g, color.b)
      elseif itype == SKYBOXCOLOR.MOONCOLOR then
        UGCEnvMgr:SetMoonColor(color.r, color.g, color.b)
      elseif itype == SKYBOXCOLOR.CLOUDCOLOR then
        UGCEnvMgr:SetCloudColor(color.r, color.g, color.b)
      elseif itype == SKYBOXCOLOR.FOGCOLOR then
        UGCEnvMgr:SetFogColor(color.r, color.g, color.b)
      end
    end
  elseif id == "SetSkyBoxAttr" then
    local timeNode = tdata[2]
    local itype = tdata[3]
    local value = tdata[4]
    if not itype or not value then
      return
    end
    local timeIndex = self:TimeNode2Index(timeNode)
    if 0 < timeIndex then
      UGCEnvMgr:ChangeTimeNode(timeIndex - 1)
      if EnvSetData:IsDefaultSky() then
        UGCEnvMgr:SetIsUGCCustomSky(true)
      end
      if itype == SKYBOXATTR.SUNSCALE then
        UGCEnvMgr:SetSunWidth(value)
      elseif itype == SKYBOXATTR.MOONSCALE then
        UGCEnvMgr:SetMoonWidth(value)
      elseif itype == SKYBOXATTR.STARDENSITY then
        UGCEnvMgr:SetStarDensity(value)
      elseif itype == SKYBOXATTR.CLOUDSPEED then
        UGCEnvMgr:SetCloudSpeed(value)
      elseif itype == SKYBOXATTR.CLOUDENSITY then
        UGCEnvMgr:SetCloudDensity(value)
      elseif itype == SKYBOXATTR.CLOUDHIGH then
        UGCEnvMgr:SetCloudHeight(value)
      elseif itype == SKYBOXATTR.FOGREMINDIS then
        UGCEnvMgr:SetFogRangeMin(value)
      elseif itype == SKYBOXATTR.FOGREMAXDIS then
        UGCEnvMgr:SetFogRangeMax(value)
      end
    end
  elseif id == "SetSkyBoxSwitch" then
    local timeNode = tdata[2]
    local itype = tdata[3]
    local value = tdata[4]
    if not itype or value == nil then
      return
    end
    local timeIndex = self:TimeNode2Index(timeNode)
    if 0 < timeIndex then
      UGCEnvMgr:ChangeTimeNode(timeIndex - 1)
      if EnvSetData:IsDefaultSky() then
        UGCEnvMgr:SetIsUGCCustomSky(true)
      end
      if itype == SKYBOXSWITCH.FOGENABLE then
        UGCEnvMgr:SetFogEnable(value)
      end
    end
  elseif id == "SetSkyBoxFilter" then
    local itype = tdata[3]
    local value = tdata[4]
    if not itype or not value then
      return
    end
    if EnvSetData:IsDefaultPostProcess() then
      UGCEnvMgr:SetPostProcessEnable(true)
    end
    if itype == SKYBOXFILTER.COLOR then
      value = self:ConvertColorNum2Str(value)
      local color = self:HexStr2RGB(value)
      if not (color and color.r and color.g) or not color.b then
        return
      end
      UGCEnvMgr:SetColorGradingGain(color.r, color.g, color.b)
    elseif itype == SKYBOXFILTER.CONTRAST then
      UGCEnvMgr:SetColorGradingContrast(value)
    elseif itype == SKYBOXFILTER.SATURATION then
      UGCEnvMgr:SetColorGradingSaturation(value)
    elseif itype == SKYBOXFILTER.FLOOD then
      UGCEnvMgr:SetBloomIntensity(value)
    elseif itype == SKYBOXFILTER.EXPOSURE then
      UGCEnvMgr:SetExposureIntensity(value)
    elseif itype == SKYBOXFILTER.VOLUMELIGHT then
      UGCEnvMgr:SetGodRayIntensity(value)
    elseif itype == SKYBOXFILTER.GAMMA then
      UGCEnvMgr:SetGammaIntensity(value)
    elseif itype == SKYBOXFILTER.FTMSLOPE then
      UGCEnvMgr:SetFilmicTonemapSlope(value)
    elseif itype == SKYBOXFILTER.FTMTOE then
      UGCEnvMgr:SetFilmicTonemapToe(value)
    elseif itype == SKYBOXFILTER.FTMSHOULDER then
      UGCEnvMgr:SetFilmicTonemapShoulder(value)
    elseif itype == SKYBOXFILTER.FTMBLACKCLIP then
      UGCEnvMgr:SetFilmicTonemapBlackClip(value)
    elseif itype == SKYBOXFILTER.LUT then
      local realValue = value - 1
      local lutTexTemp = EnvSetData:GetLutTexTemplateByIndex(realValue)
      if lutTexTemp and lutTexTemp.texPath then
        UGCEnvMgr:SetColorGradingLut(lutTexTemp.texPath)
      else
        UGCEnvMgr:SetColorGradingLut("")
      end
    elseif itype == SKYBOXFILTER.TEMPLATE then
      local prevTemplateIdx = EnvSetData:GetPostProcessTemplateIdx()
      EnvSetData:SetPostProcessTemplateIdx(value, true)
      self:OnChangePostProcessTemplate()
      EnvSetData:SetPostProcessTemplateIdx(prevTemplateIdx, true)
      self.isFilterTemplateTriggerEnter = true
    end
  elseif id == "SetSkyBoxFilterSwitch" then
    local itype = tdata[3]
    local value = tdata[4]
    if not itype or value == nil then
      return
    end
    if EnvSetData:IsDefaultPostProcess() then
      UGCEnvMgr:SetPostProcessEnable(true)
    end
    if itype == SKYBOXFILTERSWITCH.DOFENABLE then
      self:SetDofEnable(value)
    end
  end
end

function UGCEnvInterface:ConvertColorNum2Str(value)
  local colorStr = "0xffffff"
  if type(value) == "number" then
    colorStr = string.format("%x", value)
    local lackLen = 6 - string.len(colorStr)
    if 0 < lackLen then
      for i = 1, lackLen do
        colorStr = "0" .. colorStr
      end
    else
      colorStr = "0x" .. string.sub(colorStr, 1, 6)
    end
  else
    colorStr = value
  end
  if colorStr then
    return colorStr
  else
    return "0xffffff"
  end
end

function UGCEnvInterface:SetDofEnable(value)
  UGCEnvMgr:setDofScale(0)
end
