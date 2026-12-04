local NRSConnectLostInterface = ClassEx("NRSConnectLostInterface")
local instance

function NRSConnectLostInterface:GetInst()
  instance = instance or ClassList.NRSConnectLostInterface:instance()
  instance:AfterInit()
  return instance
end

function NRSConnectLostInterface:AfterInit()
  self:InitLostTipCfg()
end

function NRSConnectLostInterface:CheckCondition(cause, rivData)
  if IsNRSConnectLostModel() and cause ~= 99 and not IsRoomOwner() then
    if ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() and RentPermitCtrl:IsActivityRentRoom() then
      return false
    end
    if ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() and RentPermitCtrl:IsSocialRentRoom() then
      return false
    end
    if rivData and GetInst("SocialHallDataMgr"):IsSocialMap(rivData.curMapwid) then
      return false
    end
    if rivData and rivData.curMapwid and rivData.curMapwid ~= 0 and rivData.connect_mode == 0 and cause ~= 5 then
      return true
    end
  end
  return false
end

function NRSConnectLostInterface:InitLostTipCfg()
  local commonBastTip = 135
  self.Def_LostTips = {
    [0] = 134,
    [1] = 135,
    [2] = 136,
    [3] = nil,
    [4] = 566,
    [5] = 1507,
    [6] = 8033,
    [99] = 137,
    default = commonBastTip
  }
  setmetatable(self.Def_LostTips, {
    __index = function(t, k)
      return rawget(t, "default") or commonBastTip
    end
  })
  self.Def_RentLostTips = {
    [0] = function(kickertype)
      return kickertype ~= 99 and GetS(9686, GetS(WorldAuthorityConfig.PlayerString[kickertype])) or 9679
    end
  }
  setmetatable(self.Def_RentLostTips, {
    __index = function(t, k)
      return rawget(t, "default") or self.Def_LostTips[k]
    end
  })
  self.Def_TypesLostTips = {
    [0] = {
      [0] = 26007,
      [1] = 26008,
      [2] = 26006,
      [3] = nil,
      [4] = 566,
      [5] = 1507,
      [6] = 8033,
      default = 26008
    },
    [1] = nil,
    [2] = {
      [0] = 26007,
      default = 26100
    }
  }
  setmetatable(self.Def_TypesLostTips, {
    __index = function(t, k)
      return t[0]
    end
  })
  for key, tab in pairs(self.Def_TypesLostTips) do
    setmetatable(tab, {
      __index = function(t, k)
        return rawget(t, "default") or commonBastTip
      end
    })
  end
  self.Def_TypesRentLostTips = {
    [0] = {
      [0] = function(kickertype)
        return kickertype ~= 99 and GetS(9686, GetS(WorldAuthorityConfig.PlayerString[kickertype])) or 9679
      end
    },
    [1] = nil,
    [2] = {
      [0] = function(kickertype)
        return kickertype ~= 99 and GetS(9686, GetS(WorldAuthorityConfig.PlayerString[kickertype])) or 9679
      end
    }
  }
  setmetatable(self.Def_TypesRentLostTips, {
    __index = function(t, k)
      return self.Def_TypesLostTips[k]
    end
  })
  for key, tab in pairs(self.Def_TypesRentLostTips) do
    setmetatable(tab, {
      __index = function(t, k)
        return rawget(t, "default") or self.Def_TypesLostTips[key][k]
      end
    })
  end
end

function NRSConnectLostInterface:GetConnectLostTipOld(cause, kickertype, showType, customTip)
  local tmp
  if showType then
    if ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() then
      tmp = self.Def_TypesRentLostTips[showType][cause]
    else
      tmp = self.Def_TypesLostTips[showType][cause]
    end
  elseif ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() then
    tmp = self.Def_RentLostTips[cause]
  else
    tmp = self.Def_LostTips[cause]
  end
  if "function" == type(tmp) then
    tmp = tmp(kickertype)
  end
  local ret = ""
  if tonumber(tmp) then
    ret = GetS(tmp)
  else
    ret = tmp
  end
  return ret
end

function NRSConnectLostInterface:GetConnectLostTipNew(cause, kickertype)
  local text = ""
  if cause == 0 then
    if ROOM_SERVER_RENT ~= GetGameInfo():GetRoomHostType() then
      text = GetS("134")
    elseif kickertype == 99 then
      text = GetS("9679")
    else
      text = GetS("9686", GetS(WorldAuthorityConfig.PlayerString[kickertype]))
    end
  elseif cause == 1 then
    text = GetS("135")
  elseif cause == 2 then
    text = GetS("136")
  elseif cause == 4 then
    text = GetS("566")
  elseif cause == 5 then
    text = GetS("1507")
  elseif cause == 6 then
    text = GetS("8033")
  elseif cause == 99 then
    text = GetS("137")
  elseif 200 <= cause and cause < 300 then
    text = GetS("1000156")
  elseif 1000 <= cause and cause < 2000 then
    text = GetS("1000156")
  elseif cause == 2000 then
    text = GetS("9679")
  elseif 2000 < cause and cause < 2500 then
    text = GetS("100800")
  else
    text = GetS("1000156")
  end
  return text
end

function NRSConnectLostInterface:GetConnectLostTip(cause, kickertype, showType, customTip)
  local appendStr = cause and string.format("(%s)", tostring(cause)) or ""
  if "string" == type(customTip) and customTip ~= "" then
    return customTip .. appendStr
  end
  local ret = self:GetConnectLostTipNew(cause, kickertype)
  ret = ret .. appendStr
  return ret
end
