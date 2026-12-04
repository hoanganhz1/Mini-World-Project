if not class then
  return
end
return class.define("DeveloperMgr", {
  uid = nil,
  username = nil,
  constructor = function(self)
  end,
  destroy = function(self)
  end,
  requestCreateWorld = function(self, worldtype, worldname, terrtype, long, width)
    local landformsBit = 0
    local owid = AccountManager:requestCreateWorldMap(worldtype, worldname, terrtype, AccountManager:getRoleModel(), long, width, landformsBit)
    return ErrorCode.OK, owid
  end,
  requestCreateWorldByEducation = function(self, modelid, skinid, worldname, terrainType, length, width, landformsBitStr, monBitStr)
    MCodeMgr:setStageState(true)
    local t_landforms = split(landformsBitStr, ",")
    local t_mon = split(monBitStr, ",")
    local Landforms_Max_Num = 9
    local t_LandformsBit = {
      BIOME_PLAINS,
      BIOME_DESERT,
      BIOME_FOREST,
      BIOME_SWAMPLAND,
      BIOME_OCEAN,
      BIOME_EXTREMEHILLS,
      BIOME_TAIGA,
      BIOME_JUNGLE,
      BIOME_BASIN
    }
    local landformsBit = 0
    for i = 1, Landforms_Max_Num do
      if tonumber(t_landforms[i]) == 0 then
        landformsBit = landformsBit + 2 ^ t_LandformsBit[i]
      end
    end
    local monBit = 0
    if tonumber(t_mon[1]) == 0 then
      monBit = monBit + 2
    end
    if tonumber(t_mon[2]) == 0 then
      monBit = monBit + 1
    end
    if getglobal("LoginScreenFrame"):IsShown() then
      ClientAccountMgr:GetInstance():startDirectGame()
    elseif not GetClientInfo():isMobile() then
      GetClientGameManagerPtr():gotoGame("none")
    end
    if isEducationalVersion then
      MCodeMgr:setMapLoadingState(0)
    end
    local owid = AccountManager:requestCreateWorldByEducation(modelid, skinid, 4, worldname, terrainType, length, width, landformsBit, monBit)
    if 0 < owid then
      ShowLoadingFrame()
    end
    if HideLobby then
      HideLobby()
    else
      getglobal("LobbyFrame"):Hide()
    end
    if getglobal("LoginScreenFrame"):IsShown() then
      getglobal("LoginScreenFrame"):Hide()
    end
    return ErrorCode.OK, owid
  end,
  requestEnterWorld = function(self, mapid, Yaw, Pitch, mul)
    if not ClientCurGame or ClientCurGame:isInGame() then
      GetClientGameManagerPtr():gotoGame("none")
    end
    local isSucceed = ErrorCode.FAILED
    educationLiteRotate[1] = Yaw
    educationLiteRotate[2] = Pitch
    educationLiteRotate[3] = mul
    RequestEnterWorld(mapid, false, function(succeed)
      if succeed then
        if HideLobby then
          HideLobby()
        else
          getglobal("LobbyFrame"):Hide()
        end
        if getglobal("LoginScreenFrame"):IsShown() then
          getglobal("LoginScreenFrame"):Hide()
        end
        ShowLoadingFrame()
        isSucceed = ErrorCode.OK
        return ErrorCode.OK
      else
        isSucceed = ErrorCode.FAILED
        return ErrorCode.FAILED
      end
    end)
    return isSucceed
  end,
  requestDeleteWorld = function(self, mapid)
    AccountManager:requestDeleteWorld(mapid)
    return ErrorCode.OK
  end,
  getCurWorldMapid = function(self)
    return ErrorCode.OK, AccountManager:getCurWorldId(), AccountManager:getMapPath(AccountManager:getCurWorldId())
  end,
  getOneMapPath = function(self, wid)
    return ErrorCode.OK, AccountManager:getOneMapPath(wid)
  end,
  saveWorldForNewMap = function(self)
    local owid = AccountManager:saveWorldForNewMap()
    if owid == 0 then
      return ErrorCode.FAILED
    else
      CSOWorld:onSyncMyWorldFromServerFinish()
      return ErrorCode.OK, owid
    end
  end,
  reqPreUpload = function(self, owid, activity)
    local result = CSOWorld:reqPreUpload(owid, activity)
    if result then
      return ErrorCode.OK
    else
      return ErrorCode.FAILED
    end
    return ErrorCode.FAILED
  end,
  setCurWorldDescName = function(self, worldName)
    local result = AccountManager:setCurWorldName(worldName)
    if result then
      return ErrorCode.OK
    else
      return ErrorCode.FAILED
    end
    return ErrorCode.FAILED
  end,
  getHttpTypeServer = function(self, type)
    local str
    if ClientUrl then
      if type == 1 then
        str = ClientUrl:GetUrlString("HttpAuth")
      elseif type == 2 then
        str = ClientUrl:GetUrlString("HttpVC")
      elseif type == 3 then
        str = ClientUrl:GetUrlString("HttpMap")
      elseif type == 4 then
        str = ClientUrl:GetUrlString("HttpMiniCodeServer")
      elseif type == 5 then
        str = ClientUrl:GetUrlString("HttpMiniCodeUploadImg")
      elseif type == 6 then
        str = ClientUrl:GetUrlString("HttpMiniCodeShare")
      end
    elseif type == 1 then
      str = CSMgr:getHttpAuthServer()
    elseif type == 2 then
      str = CSMgr:getHttpVCServer()
    elseif type == 3 then
      str = CSMgr:getHttpMapServer()
    elseif type == 4 then
      str = CSMgr:getHttpMiniCodeServer()
    elseif type == 5 then
      str = CSMgr:getHttpMiniCodeUploadImg()
    elseif type == 6 then
      str = CSMgr:getHttpMiniCodeShare()
    end
    return ErrorCode.OK, str
  end
}, class.ServiceBase)
