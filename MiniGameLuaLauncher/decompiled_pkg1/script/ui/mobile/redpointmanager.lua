local RedPointManager = Class("RedPointManager")
_G.RedPointManager = nil

function RedPointManager:GetInst()
  if not _G.RedPointManager then
    _G.RedPointManager = ClassList.RedPointManager.instance()
  end
  return _G.RedPointManager
end

function RedPointManager:Init()
  self.btnRedPoints = {
    "GongNengFrameActivityGNBtnRedTag"
  }
  self.redPointsCondition = {
    shop_gift_redpoint = {}
  }
end

function RedPointManager:RegisterMsg(msgType, callbackFunc)
end

function RedPointManager:SendMsg(msgType, msgData)
end

function RedPointManager:ShowRedPoint(btnID)
end

function RedPointManager:InitConfig()
end

function RedPointManager:IsNewUser(regTime)
  if regTime then
    if AccountManager.get_account_create_time then
      local time_ = AccountManager:get_account_create_time() or 0
      if 0 < time_ then
        local day_ = math.floor((getServerNow() - time_) / 86400)
        if day_ >= regTime.startDay and day_ < regTime.endDay then
          return true
        else
          return false
        end
      end
    else
      Log("IsNewUser reg_day_min check fail: not get_account_create_time")
      return false
    end
  end
  return false
end

function RedPointManager:IsInEffeciveTime(rpShowTime)
  if rpShowTime then
    local now_ = getServerNow()
    if rpShowTime.startTime and rpShowTime.endTime then
      local start_time_ = uu.get_time_stamp(rpShowTime.startTime)
      local end_time_ = uu.get_time_stamp(rpShowTime.endTime)
      if now_ > start_time_ and now_ < end_time_ then
        return true
      end
    end
  end
  return false
end

function RedPointManager:IsClickedInEffectiveTime(rpShowTime, clickTime)
  if rpShowTime and rpShowTime.startTime and rpShowTime.endTime then
    local start_time_ = uu.get_time_stamp(rpShowTime.startTime)
    local end_time_ = uu.get_time_stamp(rpShowTime.endTime)
    if clickTime > start_time_ and clickTime < end_time_ then
      return true
    end
  end
  return false
end

function RedPointManager:MiniLobbyFrameTopGiftRedTag()
  local regTime = ns_version.gift.day_user_reg
  local redPointTime = ns_version.gift.redPoint_time_range
  local redPointShow = ns_version.gift.show_redpoint
  local clickTime = getkv("shop_gift_redpoint_click") or 0
  local redPoint = getglobal("MiniLobbyFrameTopGiftRedTag")
  self:LogRedPointProcess("\231\164\188\229\140\133", redPoint, regTime, redPointTime, redPointShow, clickTime)
  self:RedPointProcess(redPoint, regTime, redPointTime, redPointShow, clickTime)
end

function RedPointManager:MiniLobbyFrameSettingRedTag()
  if ns_version and ns_version.close_red_point_tips then
    local regTime = ns_version.close_red_point_tips.day_user_reg
    local redPointTime = ns_version.close_red_point_tips.redPoint_time_range
    local redPointShow = ns_version.close_red_point_tips.show_redpoint
    local redPoint = getglobal("MiniLobbyFrameTopSettingRedTag")
    local aSetBtn = getglobal("SetMenuFrameAccountSetBtnRedTag")
    if not getkv("reset_password_red") and not if_close_red_point_tips(1) then
      self:RedPointProcess(redPoint, regTime, redPointTime, redPointShow, 0)
      aSetBtn:Show()
    else
      redPoint:Hide()
      aSetBtn:Hide()
    end
  end
end

function RedPointManager:MiniLobbyFrameHomelandRedTag()
  local action_conf = ns_version.action_conf
  if action_conf and 0 < #action_conf then
    for index = 1, #action_conf do
      if action_conf[index] and check_apiid_ver_conditions(action_conf[index]) then
        local ID = action_conf[index].id
        if ID == 6 then
          local regTime = action_conf[index].day_user_reg
          local redPointTime = action_conf[index].redPoint_time_range
          local redPointShow = action_conf[index].show_redpoint
          local clickTime = getkv("MiniLobbyFrameHomelandRedTag") or 0
          local actInfo = ActivityLocalInfoByID(ID)
          if actInfo then
            local frameName = actInfo.FrameName or ""
            frameName = ActivityRoomBox .. frameName
            local redPoint = getglobal(frameName .. "RedTag")
            self:RedPointProcess(redPoint, regTime, redPointTime, redPointShow, clickTime)
          end
        end
      end
    end
  end
end

function RedPointManager:MiniLobbyFrameBottomBtnRedTag(typeName)
  local redPoint = getglobal("MiniLobbyFrameBottom" .. typeName .. "RedTag")
  local nameMap = {
    Community = "shequ",
    VideoLive = "live",
    Subscribe = "subsp",
    FacebookThumbUp = "prize",
    Match = "match"
  }
  if not nameMap[typeName] then
    return
  end
  local name = nameMap[typeName]
  ns_version.red_marks = ns_version.red_marks or {}
  local config = ns_version.red_marks[name]
  if not config or not check_apiid_ver_conditions(config) then
    return
  end
  local regTime = config.day_user_reg
  local redPointTime = config.redPoint_time_range
  local redPointShow = config.show_redpoint
  local clickTime = getkv(typeName .. "_click") or 0
  self:LogRedPointProcess("\232\181\155\228\186\139", redPoint, regTime, redPointTime, redPointShow, clickTime)
  self:RedPointProcess(redPoint, regTime, redPointTime, redPointShow, clickTime)
end

function RedPointManager:MiniLobbyFrameTopActivityRedTag()
  if not ns_version.activity then
    return
  end
  local redPoint = getglobal("MiniLobbyFrameTopActivityRedTag")
  local regTime = ns_version.activity.day_user_reg
  if self:IsNewUser(regTime) and IsMinilobbyFrameFirstShow() then
    redPoint:Hide()
    return
  end
  redPoint:Show()
end

function RedPointManager:LogRedPointProcess(TAG, redPoint, regTime, redPointTime, redPointShow, clickTime)
  if self:IsNewUser(regTime) then
    if redPointShow == 0 then
      return
    end
    if IsMinilobbyFrameFirstShow() then
      return
    end
  elseif redPointShow == 1 then
    return
  end
  if not self:IsInEffeciveTime(redPointTime) or not self:IsClickedInEffectiveTime(redPointTime, clickTime) then
  end
end

function RedPointManager:RedPointProcess(redPoint, regTime, redPointTime, redPointShow, clickTime)
  if self:IsNewUser(regTime) then
    if redPointShow == 0 then
      redPoint:Hide()
      return
    end
    if IsMinilobbyFrameFirstShow() then
      redPoint:Hide()
      return
    end
  elseif redPointShow == 1 then
    redPoint:Hide()
    return
  end
  if self:IsInEffeciveTime(redPointTime) and not self:IsClickedInEffectiveTime(redPointTime, clickTime) then
    redPoint:Show()
  end
end

function RedPointManager:ActivityFrameRedPoint(redPoint)
  local regTime = ns_version.activity.day_user_reg
  if self:IsNewUser(regTime) and IsActivityMainFrameFirstShow() then
    redPoint:Hide()
    return
  end
  redPoint:Show()
end

function RedPointManager:ShowArchiveDownloadRedTag(btnName, num, cfgName)
  local redPoint = getglobal(btnName .. "RedTag")
  local redPointTip = getglobal(btnName .. "RedTagTip")
  local showNumber = ""
  if num < 10 then
    showNumber = tostring(num)
  else
    showNumber = "10+"
  end
  
  local function MeetTheConfig()
    local redPointCfg = ns_version[cfgName]
    local bShow = false
    if redPointCfg then
      for i = 1, #redPointCfg do
        if get_game_country() == redPointCfg[i].country and (999 == redPointCfg[i].lang or get_game_lang() == redPointCfg[i].lang) then
          bShow = redPointCfg[i].show == 0
          break
        end
      end
    end
    return bShow
  end
  
  if MeetTheConfig() then
    if not redPoint:IsShown() then
      redPoint:Show()
      redPointTip:Show()
    end
    redPointTip:SetText(showNumber)
  end
end

function RedPointManager:HideArchiveDownloadRedTag(btnName)
  local redPoint = getglobal(btnName .. "RedTag")
  if redPoint and redPoint:IsShown() then
    redPoint:Hide()
    getglobal(btnName .. "RedTagTip"):Hide()
  end
end

function RedPointManager:RedPointMiniLobbyDouLuoDaLu(regTime)
  local redPoint = getglobal("MiniLobbyFrameTopActivityRoomBoxDouluoBtnRedTag")
  local skinModel = AccountManager:getRoleSkinModel()
  local skinId = 0
  if 0 < skinModel then
    local skinDef = RoleSkinCsv:get(skinModel)
    if skinDef ~= nil then
      skinId = skinDef.ID
    end
  end
  local module = AccountManager:getRoleModel()
  local param = {
    role_module = tostring(module) .. "_" .. skinId,
    role_name = AccountManager:getNickName()
  }
  if self.isReqDouLuo then
    return
  end
  self.isReqDouLuo = true
  GetInst("ActivityDouluoService"):ReqMainDatas(param, function(msg)
    local regsterTime = regTime and regTime or {startDay = 1, endDay = 9999}
    if self:IsNewUser(regsterTime) then
      if GetInst("ActivityDouluoManager"):isDailyFirstEnter() == 1 then
        local isFull = false
        if msg and msg.team and #msg.team == 7 then
          isFull = true
        end
        if msg and (msg.rewards_status[1] and msg.rewards_status[1] == 0 or isFull and msg.rewards_status[3] and msg.rewards_status[3] == 0) then
          redPoint:Show()
        else
          redPoint:Hide()
        end
      else
        redPoint:Show()
      end
    elseif IsMinilobbyFrameFirstShow() then
      redPoint:Hide()
    elseif GetInst("ActivityDouluoManager"):isDailyFirstEnter() == 1 then
      redPoint:Hide()
    else
      redPoint:Show()
    end
    self.isReqDouLuo = false
  end)
end
