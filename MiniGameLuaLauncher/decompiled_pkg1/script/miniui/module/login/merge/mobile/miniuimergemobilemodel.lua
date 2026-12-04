local MiniUIMergeMobileModel = Class("MiniUIMergeMobileModel")

function MiniUIMergeMobileModel:init(param)
  self.data = {}
  self:setIncomingParam(param)
  self.data.curIsLoginType = true
  self.data.agreeRegistFlag = false
  self.area_arr = {}
  local cur_country = "AR"
  if get_game_country and type(get_game_country) == "function" then
    cur_country = get_game_country()
    g_ASLog("\232\129\154\229\144\136\231\153\187\229\189\149-\229\189\147\229\137\141\232\142\183\229\143\150\229\155\189\229\174\182=", cur_country)
    if cur_country == "CN" then
      cur_country = "HK"
      g_ASLog("\232\129\154\229\144\136\231\153\187\229\189\149-\229\164\167\233\153\134\232\191\148\229\155\158\233\166\153\230\184\175\229\156\176\229\140\186")
    end
  else
    g_ASLog("\232\129\154\229\144\136\231\153\187\229\189\149-\229\189\147\229\137\141\232\142\183\229\143\150\229\155\189\229\174\182 get_game_country \228\184\186\231\169\186")
  end
  if MergeMobileSupportCsv then
    local count = MergeMobileSupportCsv:getCount()
    for i = 0, count - 1 do
      local support_info = MergeMobileSupportCsv:getInfo(i)
      if support_info then
        local Flag = support_info.Flag
        local gameZone = GameZoneCsv:countryGameZone(support_info.CountryCode)
        if gameZone then
          local info = {}
          info.FlagUrl = "ui://login/image/area/" .. Flag
          local pngIdx = string.find(info.FlagUrl, ".png")
          if pngIdx and 0 < pngIdx then
            info.FlagUrl = string.sub(info.FlagUrl, 1, pngIdx - 1)
            info.AreaName = GetS(support_info.StringId)
            info.AreaCode = gameZone.AreaCode
            info.Area = gameZone.Country
            info.CountryCode = support_info.CountryCode
            table.insert(self.area_arr, info)
            if gameZone.Country == cur_country then
              self.data.area = cur_country
            end
          end
        end
      end
    end
  end
  self.data.mobileNumber = ""
end

function MiniUIMergeMobileModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function MiniUIMergeMobileModel:getIncomingParam()
  return self.data.incomingParam
end

function MiniUIMergeMobileModel:SetCurIsLoginType(bSure)
  self.data.curIsLoginType = bSure
end

function MiniUIMergeMobileModel:GetCurIsLoginType()
  return self.data.curIsLoginType
end

function MiniUIMergeMobileModel:setAreaCode(code)
  self.data.areaCode = code
end

function MiniUIMergeMobileModel:getAreaCode()
  return self.data.areaCode
end

function MiniUIMergeMobileModel:setArea(area)
  self.data.area = code
end

function MiniUIMergeMobileModel:getArea()
  return self.data.area or "AR"
end

function MiniUIMergeMobileModel:setMobileNumber(number)
  self.data.mobileNumber = string_trim(number)
  g_ASLog("hanwo>>\232\174\190\231\189\174\230\137\139\230\156\186\229\143\183 number=", number)
end

function MiniUIMergeMobileModel:getMobileNumber()
  return self.data.mobileNumber
end

function MiniUIMergeMobileModel:setVerCode(number)
  self.data.verCode = string_trim(number)
  g_ASLog("hanwo>>\232\174\190\231\189\174\233\170\140\232\175\129\231\160\129 number=", number)
end

function MiniUIMergeMobileModel:getVerCode()
  return self.data.verCode
end
