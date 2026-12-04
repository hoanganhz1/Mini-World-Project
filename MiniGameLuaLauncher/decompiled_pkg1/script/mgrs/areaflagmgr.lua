local AreaFlagMgr = Class("AreaFlagMgr")
local instance
_G.AreaFlagMgr = nil
_G.g_isSelfShowCountry = nil
_G.g_cacheUserCountryMsg = {}
local bCacheUserInfo = true

function AreaFlagMgr:GetInst()
  if not _G.AreaFlagMgr or not instance then
    instance = ClassList.AreaFlagMgr.instance()
    _G.AreaFlagMgr = instance
  end
  return _G.AreaFlagMgr
end

function AreaFlagMgr:GetMainSwitch(countryCode, lang)
  if not ns_version then
    return false
  end
  if not ns_version.switch_show_country then
    return false
  end
  if not ns_version.switch_show_country.main_switch then
    return false
  end
  if ns_version.switch_show_country.main_switch == 0 then
    return false
  end
  if not countryCode or not lang then
    return true
  end
  print("switch_show_country:", ns_version.switch_show_country)
  local upperCode = string.upper(countryCode)
  local config = ns_version.switch_show_country[upperCode]
  if config and config[lang] == 0 then
    return false
  end
  return true
end

function AreaFlagMgr:GetUserShowCountrySwitch(uin, cb)
  if not uin then
    return false
  end
  local countryMsg
  if g_cacheUserCountryMsg[uin] then
    countryMsg = g_cacheUserCountryMsg[uin]
    local lang = countryMsg.lang
    if uin == AccountManager:getUin() then
      lang = get_game_lang()
    end
    local result = AreaFlagMgr:GetMainSwitch(countryMsg.country, lang)
    local bShowCountry = result == true and countryMsg.show_country == 1
    if cb then
      cb(bShowCountry, countryMsg)
    end
  else
    AreaFlagMgr:GetProfileInfo(uin, function(profile)
      countryMsg = AreaFlagMgr:SetCacheInfo(profile)
      local lang = countryMsg.lang
      if uin == AccountManager:getUin() then
        lang = get_game_lang()
      end
      local result = AreaFlagMgr:GetMainSwitch(countryMsg.country, lang)
      local bShowCountry = result == true and countryMsg.show_country == 1
      if cb then
        cb(bShowCountry, countryMsg)
      end
    end)
  end
end

function AreaFlagMgr:GetProfileInfo(uin, callback)
  if not uin then
    if callback then
      callback(nil)
    end
    return
  end
  local url = g_http_root_map .. "miniw/profile?act=getProfile&op_uin=" .. uin .. "&" .. http_getS1Map()
  
  local function netCallback(data)
    if data and data.ret == 0 then
      local profile = data.profile or {}
      print("AreaFlagMgr.lua -> GetProfileInfo-profile:", profile)
      if callback then
        callback(profile)
      end
    else
      print("AreaFlagMgr.lua -> GetProfileInfo: fail.")
    end
  end
  
  ns_http.func.rpc(url, netCallback, nil, nil, true)
end

function AreaFlagMgr:RefreshCountryFlag(op_uin, imageView, bNewUI)
  if not op_uin or not imageView then
    return
  end
  if AreaFlagMgr:GetPublishSwitch() == false then
    if bNewUI then
      imageView:setVisible(false)
    else
      imageView:Hide()
    end
    return
  end
  if g_isSelfShowCountry == nil then
    print("g_isSelfShowCountry is nil")
    AreaFlagMgr:SetMineCountrySwitch()
  elseif g_isSelfShowCountry == true then
    AreaFlagMgr:GetUserShowCountrySwitch(op_uin, function(bShow, countryMsg)
      if bShow then
        local areaFlagName = ""
        if GameZoneCsv.getAreaFlag then
          areaFlagName = GameZoneCsv:getAreaFlag(countryMsg.country)
        end
        if areaFlagName ~= "" then
          local pngIdx = string.find(areaFlagName, ".png")
          if pngIdx and 0 < pngIdx then
            local uvName = string.sub(areaFlagName, 1, pngIdx - 1)
            if bNewUI then
              GetInst("MiniUIManager"):AddPackage({
                "miniui/miniworld/login"
              })
              local texturePath = "ui://login/image/area/" .. uvName
              imageView:setURL(texturePath)
              imageView:setVisible(true)
            elseif imageView.SetTextureHuiresXml then
              imageView:SetTextureHuiresXml("ui/mobile/texture0/countryflag.xml")
              imageView:SetTexUV(uvName)
              imageView:Show()
            end
          end
        end
      end
    end)
  elseif bNewUI then
    imageView:setVisible(false)
  else
    imageView:Hide()
  end
end

function AreaFlagMgr:SetMineCountrySwitch(cb)
  if g_isSelfShowCountry == nil then
    AreaFlagMgr:GetUserShowCountrySwitch(AccountManager:getUin(), function(result, countryMsg)
      g_isSelfShowCountry = result
      g_cacheUserCountryMsg[AccountManager:getUin()] = countryMsg
      if cb then
        cb()
      end
    end)
  end
end

function AreaFlagMgr:UpdateMineCountrySwitch(show_country)
  if not show_country then
    return
  end
  local mUin = AccountManager:getUin()
  if g_cacheUserCountryMsg[mUin] then
    g_cacheUserCountryMsg[mUin].show_country = show_country
  end
  g_isSelfShowCountry = show_country == 1
end

function AreaFlagMgr:ClearCacheUserCountry()
  g_cacheUserCountryMsg = {}
end

function AreaFlagMgr:SetPlayerCenterCountryState(show_country, cb)
  local function netCallback(data)
    print("AreaFlagMgr SetPlayerCenterCountryState ret = ", data)
    
    if data and data.ret == 0 then
      AreaFlagMgr:UpdateMineCountrySwitch(show_country)
      if cb then
        cb(data)
      end
    end
  end
  
  local uin = AccountManager:getUin()
  local url_ = g_http_root_map .. "miniw/profile?act=setProfile&show_country=" .. show_country .. "&" .. http_getS1Map()
  print("AreaFlagMgr SetPlayerCenterCountryState url = ", url_)
  ns_http.func.rpc(url_, netCallback, nil, nil, true)
end

function AreaFlagMgr:GetPlayerCenterCountryState(cb)
  local m_uin = AccountManager:getUin()
  if g_cacheUserCountryMsg[m_uin] then
    local state = g_cacheUserCountryMsg[m_uin].show_country
    if cb then
      cb(state)
    end
  else
    AreaFlagMgr:GetProfileInfo(m_uin, function(profile)
      AreaFlagMgr:SetCacheInfo(profile)
      if cb then
        cb(profile.show_country)
      end
    end)
  end
end

function AreaFlagMgr:SetCacheInfo(profile, uin)
  if not profile then
    return {}
  end
  local country = profile.country or ""
  local show_country = profile.show_country or 1
  local saveCountryMsg = {
    country = country,
    show_country = show_country,
    lang = profile.lang,
    uin = profile.uin
  }
  uin = uin or profile.uin or 0
  if bCacheUserInfo then
    g_cacheUserCountryMsg[uin] = saveCountryMsg
  end
  return saveCountryMsg
end

function AreaFlagMgr:AdapterFlagPosition(nameTxt, nameNode, AreaFlagNode, offsetY)
  offsetY = offsetY or 0
  local absWdith = nameNode:GetTextExtentWidth(nameTxt)
  local scale = UIFrameMgr:GetScreenScale()
  local width = absWdith / scale + 10
  print("nameNode-absWidth=", width)
  AreaFlagNode:SetPoint("left", nameNode:GetName(), "left", width, offsetY)
end

function AreaFlagMgr:GetChatAreaFlagName(op_uin, cb)
  if not op_uin and cb then
    cb("")
  end
  if g_isSelfShowCountry == true then
    AreaFlagMgr:GetUserShowCountrySwitch(op_uin, function(bShow, countryMsg)
      local faceID = ""
      if bShow and GameZoneCsv.getAreaFlag then
        local areaFlagName = GameZoneCsv:getAreaFlag(countryMsg.country)
        if areaFlagName then
          local pngIdx = string.find(areaFlagName, ".png")
          if pngIdx and 0 < pngIdx then
            faceID = string.sub(areaFlagName, 1, pngIdx - 1)
          end
        else
          faceID = ""
        end
      end
      if cb then
        cb(faceID)
      end
    end)
  elseif cb then
    cb("")
  end
end

function AreaFlagMgr:GetPublishSwitch()
  if not ns_version then
    return false
  end
  if not ns_version.switch_show_country then
    return false
  end
  if not ns_version.switch_show_country.main_switch then
    return false
  end
  if ns_version.switch_show_country.main_switch == 0 then
    return false
  end
  return true
end

AreaFlagMgr:GetInst()
