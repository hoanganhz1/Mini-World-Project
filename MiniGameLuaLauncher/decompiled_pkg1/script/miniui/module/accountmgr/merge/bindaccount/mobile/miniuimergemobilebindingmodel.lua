local MiniUIMergeMobileBindingModel = Class("MiniUIMergeMobileBindingModel")

function MiniUIMergeMobileBindingModel:init(param)
  self.data = {}
  self:setIncomingParam(param)
  self.data.curIsLoginType = true
  self.data.agreeRegistFlag = false
  self.data.is_goto_bind = true
  self.data.mobile_number = ""
  self.data.verCode = ""
  if param then
    self.data.is_goto_bind = param.is_goto_bind and true or false
    if param.cur_bind_mobile and "" ~= param.cur_bind_mobile then
      self:setMobileNumber(param.cur_bind_mobile)
    end
  end
  self.data.bindStep = 0
  self.area_arr = {}
  local cur_country = "AR"
  if get_game_country and type(get_game_country) == "function" then
    cur_country = get_game_country()
    DebugMergePrint("\232\129\154\229\144\136\231\153\187\229\189\149-\229\189\147\229\137\141\232\142\183\229\143\150\229\155\189\229\174\182=", cur_country)
    if cur_country == "CN" then
      cur_country = "HK"
      DebugMergePrint("\232\129\154\229\144\136\231\153\187\229\189\149-\229\164\167\233\153\134\232\191\148\229\155\158\233\166\153\230\184\175\229\156\176\229\140\186")
    end
  else
    DebugMergePrint("\232\129\154\229\144\136\231\153\187\229\189\149-\229\189\147\229\137\141\232\142\183\229\143\150\229\155\189\229\174\182 get_game_country \228\184\186\231\169\186")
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
end

function MiniUIMergeMobileBindingModel:IsGotoBind()
  return self.data.is_goto_bind
end

function MiniUIMergeMobileBindingModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function MiniUIMergeMobileBindingModel:getIncomingParam()
  return self.data.incomingParam
end

function MiniUIMergeMobileBindingModel:SetCurIsLoginType(bSure)
  self.data.curIsLoginType = bSure
end

function MiniUIMergeMobileBindingModel:GetCurIsLoginType()
  return self.data.curIsLoginType
end

function MiniUIMergeMobileBindingModel:setAreaCode(code)
  self.data.area_code = code
end

function MiniUIMergeMobileBindingModel:getAreaCode()
  DebugMergePrint("\232\142\183\229\143\150\229\140\186\229\143\183 number=", self.data.area_code)
  return self.data.area_code
end

function MiniUIMergeMobileBindingModel:setArea(area)
  self.data.area = code
end

function MiniUIMergeMobileBindingModel:getArea()
  return self.data.area or "AR"
end

function MiniUIMergeMobileBindingModel:setMobileNumber(number)
  local idx = string.find(number, " ")
  if idx and 0 < idx and idx < #number then
    number = string.sub(number, idx + 1, #number)
  end
  local code_mobile = string.split(number, "#")
  DebugMergePrint("number=", number, ",code_mobile=", code_mobile)
  if #code_mobile == 2 then
    self.data.area_code = code_mobile[1]
    self.data.mobile_number = code_mobile[2]
  else
    self.data.mobile_number = number
  end
  self.data.mobile_number = string_trim(self.data.mobile_number)
  DebugMergePrint("\232\174\190\231\189\174\230\173\163\231\161\174\230\137\139\230\156\186\229\143\183 number=", number)
end

function MiniUIMergeMobileBindingModel:getMobileNumber()
  DebugMergePrint("\232\142\183\229\143\150\230\137\139\230\156\186\229\143\183 number=", self.data.mobile_number)
  return self.data.mobile_number
end

function MiniUIMergeMobileBindingModel:setVerCode(number)
  self.data.verCode = string_trim(number)
  DebugMergePrint("\232\174\190\231\189\174\233\170\140\232\175\129\231\160\129 number=", number)
end

function MiniUIMergeMobileBindingModel:getVerCode()
  DebugMergePrint("\232\142\183\229\143\150\233\170\140\232\175\129\231\160\129 number=", self.data.verCode)
  return self.data.verCode
end

function MiniUIMergeMobileBindingModel:setNextStep()
  self.data.bindStep = self.data.bindStep + 1
  if self.data.bindStep > 1 then
    self.data.bindStep = 1
  end
end

function MiniUIMergeMobileBindingModel:setPrevStep()
  self.data.bindStep = self.data.bindStep - 1
  if self.data.bindStep < 0 then
    self.data.bindStep = -1
  end
end

function MiniUIMergeMobileBindingModel:getBindStep()
  return self.data.bindStep
end
