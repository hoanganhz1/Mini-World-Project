local ActivityAnniversaryManager = Class("ActivityAnniversaryManager")
local instance

function ActivityAnniversaryManager:GetInst()
  if instance == nil then
    instance = ClassList.ActivityAnniversaryManager.instance()
  end
  return instance
end

function ActivityAnniversaryManager:Init()
  self.m_config = nil
  self.m_msg = nil
  self.today_gain_currency = 0
  self.award_num = 0
  self.guardTasks = {}
  self.members = {}
  self.membersLen = {}
  self.specialItemId = 0
  self.openType = 1
  SandboxLua.eventDispatcher:CreateEvent(nil, "ITEM_ADD")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "ITEM_ADD", function(context)
    local param = context:GetParamData()
    if CurWorld then
      local mapId = tostring(CurWorld:getOWID())
      if GetInst("ActivityAnniversaryManager").party_config then
        local pMapid = GetInst("ActivityAnniversaryManager"):getPartyMapId()
        for i, v in pairs(GetInst("ActivityAnniversaryManager").party_config.giftIds) do
          if tostring(v.mapItemId) == tostring(param.itemId) and mapId == tostring(pMapid) then
            GetInst("ActivityAnniversaryManager"):ReqBirthdayUpLoadGetItem(v.itemId, function()
              if GetInst("MiniUIManager"):GetCtrl("main_birthday_party") then
                GetInst("MiniUIManager"):GetCtrl("main_birthday_party"):RefreshView()
              end
            end)
            break
          end
        end
      end
      if GetInst("ActivityAnniversaryManager").greatwall_config then
        local pMapid = GetInst("ActivityAnniversaryManager"):getBuildGreatWallMapId()
        local config = GetInst("ActivityAnniversaryManager"):getBuildGreatWallConfig()
        if tostring(config.giftId) == tostring(param.itemId) and mapId == tostring(pMapid) then
          local param = {}
          param.event = 31
          param.value = 1
          GetInst("ActivityAnniversaryManager"):ReqBuildGreatWallUpLoadGetItem(param, function()
            if GetInst("MiniUIManager"):GetCtrl("main_greatwall") then
              GetInst("MiniUIManager"):GetCtrl("main_greatwall"):RefreshView()
            end
          end)
        end
      end
      if GetInst("ActivityAnniversaryManager").voidAttack_config then
        local pMapid = GetInst("ActivityAnniversaryManager"):getVoidAttackMapId()
        local config = GetInst("ActivityAnniversaryManager"):getVoidAttackConfig()
        if tostring(config.giftId) == tostring(param.itemId) and mapId == tostring(pMapid) then
          local itemNum = param.itemNum
          GetInst("ActivityAnniversaryManager"):ReqVoidInvadeData(itemNum, function()
            if GetInst("MiniUIManager"):GetCtrl("main_birthday_void_attack") then
              GetInst("MiniUIManager"):GetCtrl("main_birthday_void_attack"):RefreshView()
            end
          end)
        end
      end
    end
  end)
  SandboxLua.eventDispatcher:CreateEvent(nil, "LEAVE_WORLD")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "LEAVE_WORLD", function(context)
    self:GameBackToUI()
  end)
  SandboxLua.eventDispatcher:CreateEvent(nil, "ENTER_WORLD")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "ENTER_WORLD", function(context)
    self:OnEnterWorld()
  end)
end

function ActivityAnniversaryManager:GameBackToUI()
  if GetInst("ActivityAnniversaryManager").backUI_ID then
    global_jump_ui(GetInst("ActivityAnniversaryManager").backUI_ID)
    GetInst("ActivityAnniversaryManager").backUI_ID = nil
  end
end

function ActivityAnniversaryManager:SetBackUI(UI_ID)
  GetInst("ActivityAnniversaryManager").backUI_ID = UI_ID
end

function ActivityAnniversaryManager:OnEnterWorld()
  GetInst("MiniUIManager"):CloseUI("main_birthday_partyAutoGen", true)
  GetInst("MiniUIManager"):CloseUI("main_anniversary_rewardAutoGen", true)
  GetInst("MiniUIManager"):CloseUI("main_anniversary_rulesAutoGen", true)
  GetInst("MiniUIManager"):CloseUI("main_birthday_party_boxAutoGen", true)
  GetInst("MiniUIManager"):CloseUI("main_birthday_shopAutoGen", true)
  GetInst("MiniUIManager"):CloseUI("main_birthday_void_attackAutoGen", true)
  GetInst("MiniUIManager"):CloseUI("main_cartoonAutoGen", true)
  GetInst("MiniUIManager"):CloseUI("main_greatwallAutoGen", true)
  GetInst("MiniUIManager"):CloseUI("main_hallAutoGen", true)
end

function ActivityAnniversaryManager:InitUI()
end

function ActivityAnniversaryManager:handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function ActivityAnniversaryManager:SetTodayGainCurrency(n)
  self.today_gain_currency = n
end

function ActivityAnniversaryManager:GetTodayGainCurrency()
  return self.today_gain_currency
end

function ActivityAnniversaryManager:SetAwardNum(n)
  self.award_num = n
end

function ActivityAnniversaryManager:GetAwardNum()
  return self.award_num
end

function ActivityAnniversaryManager:SetSpecialItemId(n)
  self.specialItemId = n
end

function ActivityAnniversaryManager:GetSpecialItemId()
  return self.specialItemId
end

function ActivityAnniversaryManager:SetGuardTasks(n)
  self.guardTasks = n
end

function ActivityAnniversaryManager:GetGuardTasks()
  return self.guardTasks
end

function ActivityAnniversaryManager:SetMembers(n)
  self.members = {}
  local uin = AccountManager:getUin() or get_default_uin()
  table.insert(self.members, tonumber(uin))
  for key, value in pairs(n) do
    if value ~= uin then
      table.insert(self.members, value)
    end
  end
  local len = #self.members
  self.membersLen = len
  if len < 5 then
    for i = len, 4 do
      table.insert(self.members, 0)
    end
  end
end

function ActivityAnniversaryManager:GetMembers()
  return self.members
end

function ActivityAnniversaryManager:GetMembersLen()
  return self.membersLen
end

function ActivityAnniversaryManager:SetOpenType(n)
  self.openType = n
end

function ActivityAnniversaryManager:GetOpenType()
  return self.openType
end

function ActivityAnniversaryManager:InitMissionConfg(config_parse, callback)
  if not config_parse or not config_parse[17] then
    return
  end
  if self:IsEnd() then
    return
  end
  self.config_parse = config_parse[17]
  self.versionMin = self.config_parse.versionMin
  self.startTime = self.config_parse.startTime
  self.endTime = self.config_parse.endTime
  self.urlprogramming = self.config_parse.programming
  self.urlskin = self.config_parse.skin
  self.urldesire = self.config_parse.desire
  self.programmingstartTime = self.config_parse.programmingstartTime
  self.programmingendTime = self.config_parse.programmingendTime
  self.skinstartTime = self.config_parse.skinstartTime
  self.skinendTime = self.config_parse.skinendTime
  self.desirestartTime = self.config_parse.desirestartTime
  self.desireendTime = self.config_parse.desireendTime
  self.storeDate = self.config_parse.store
  self.configDressList = {}
  self.configFragmentList = {}
  self.configItemList = {}
  self:SetSpecialItemId(self.config_parse.currency.specialItemId)
  for key, value in ipairs(self.storeDate.goods) do
    value.shopId = key
    if value.type == 1 then
      table.insert(self.configDressList, value)
    elseif value.type == 2 then
      table.insert(self.configFragmentList, value)
    elseif value.type == 3 then
      table.insert(self.configItemList, value)
    end
  end
  print("ActivityAnniversaryManager:ResConfig ", self.config_parse)
  if self.config_parse and self.config_parse.taskList then
    self.party_config = self.config_parse.taskList[1]
    self.greatwall_config = self.config_parse.taskList[2]
    self.guard_config = self.config_parse.taskList[3]
    self.voidAttack_config = self.config_parse.taskList[4]
    self.partyBox_config = self.config_parse.taskList[5]
    if callback then
      callback()
    end
  end
end

function ActivityAnniversaryManager:OpenPartyActivityView()
  self:ReqConfig(function()
    print("ActivityAnniversaryManager:ReqConfig callback ", msg)
    ShowLoadLoopFrame(false)
    GetInst("ActivityAnniversaryService"):ReqBirthdayInfo(nil, function(msg)
      self.party_msg = msg
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/activity_birthday_party"
      })
      GetInst("MiniUIManager"):OpenUI("main_birthday_party", "miniui/miniworld/activity_birthday_party", "main_birthday_partyAutoGen")
      GetInst("MiniUIManager"):PopupUI("main_birthday_partyAutoGen")
    end)
  end)
end

function ActivityAnniversaryManager:ReqBirthdayMakeCake(callback)
  if not self.party_msg then
    return
  end
  GetInst("ActivityAnniversaryService"):ReqBirthdayMakeCake(function(msg)
    self.party_msg.tasks = msg.tasks
    self.party_msg.exchange_num = msg.exchange_num
    if callback then
      callback(msg.coin_num)
    end
  end)
end

function ActivityAnniversaryManager:ReqBirthdayUpLoadGetItem(param, callback)
  if not self.party_msg then
    return
  end
  GetInst("ActivityAnniversaryService"):ReqBirthdayUpLoadGetItem(param, function(msg)
    self.party_msg.tasks = msg.tasks
    self.party_msg.exchange_num = msg.exchange_num
    if callback then
      callback()
    end
  end)
end

function ActivityAnniversaryManager:convertTimeToStamp(strDate)
  local _, _, y, m, d, _hour, _min, _sec = string.find(strDate, "(%d+)-(%d+)-(%d+)%s*(%d+):(%d+):(%d+)")
  local timestamp = os.time({
    year = y,
    month = m,
    day = d,
    hour = _hour,
    min = _min,
    sec = _sec
  })
  return timestamp
end

function ActivityAnniversaryManager:OpenHelpView(id)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/activity_anniversary_hall"
  })
  GetInst("MiniUIManager"):OpenUI("main_anniversary_rules", "miniui/miniworld/activity_anniversary_hall", "main_anniversary_rulesAutoGen", {id = id})
end

function ActivityAnniversaryManager:OpenGreatWallActivityView()
  self:ReqConfig(function()
    print("ActivityAnniversaryManager:ReqConfig callback ", rec)
    ShowLoadLoopFrame(false)
    local now = getServerTime()
    local startStamp = self:convertTimeToStamp(self.greatwall_config.startTime)
    if now < startStamp then
      return
    end
    GetInst("ActivityAnniversaryService"):ReqBuildGreatWallInfo(nil, function(msg)
      self.greatwall_msg = msg
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/activity_anniversary_hall"
      })
      GetInst("MiniUIManager"):OpenUI("main_greatwall", "miniui/miniworld/activity_anniversary_hall", "main_greatwallAutoGen")
      GetInst("MiniUIManager"):PopupUI("main_greatwallAutoGen")
    end)
  end)
end

function ActivityAnniversaryManager:openCartoon(index)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/activity_anniversary_hall"
  })
  GetInst("MiniUIManager"):OpenUI("main_cartoon", "miniui/miniworld/activity_anniversary_hall", "main_cartoonAutoGen", {index = index})
  GetInst("MiniUIManager"):PopupUI("main_cartoonAutoGen")
end

function ActivityAnniversaryManager:ReqBuildGreatWallUpLoadGetItem(param, callback)
  GetInst("ActivityAnniversaryService"):ReqBuildGreatWallUpLoadGetItem(param, function(msg)
    self.greatwall_msg.tasks = msg.tasks
    self.greatwall_msg.exchange_num = msg.exchange_num
    if callback then
      callback()
    end
  end)
end

function ActivityAnniversaryManager:ReqGetGreatWallAward(param, callback)
  GetInst("ActivityAnniversaryService"):ReqGetGreatWallAward(param, function(msg)
    self.greatwall_msg.tasks = msg.tasks
    self.greatwall_msg.exchange_num = msg.exchange_num
    if callback then
      callback(msg)
    end
  end)
end

function ActivityAnniversaryManager:OpenActivityShopView()
  self:ReqConfig(function()
    ShowLoadLoopFrame(false)
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/activity_anniversary_shop",
      "miniui/miniworld/activity_anniversary_voidattack"
    })
    GetInst("MiniUIManager"):OpenUI("main_birthday_shop", "miniui/miniworld/activity_anniversary_shop", "main_birthday_shopAutoGen")
  end)
end

function ActivityAnniversaryManager:OpenPartyBoxView(actor)
  self:ReqConfig(function()
    ShowLoadLoopFrame(false)
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/activity_anniversary_partybox",
      "miniui/miniworld/activity_anniversary_shop"
    })
    GetInst("MiniUIManager"):OpenUI("main_birthday_party_box", "miniui/miniworld/activity_anniversary_partybox", "main_birthday_party_boxAutoGen", {mob = actor})
  end)
end

function ActivityAnniversaryManager:OpenVoidAttackView()
  self:ReqConfig(function()
    ShowLoadLoopFrame(false)
    GetInst("ActivityAnniversaryManager"):reqMission(1, 2, nil, self:handler(self, self.VoidAttackStatusCalBack))
  end)
end

function ActivityAnniversaryManager:OpenAnniversaryMainView(type, callback)
  self:SetOpenType(type)
  self:ReqConfig(function()
    ShowLoadLoopFrame(false)
    GetInst("ActivityAnniversaryManager"):reqMission(1, 1, nil, self:handler(self, self.guardStatusCalBack), callback)
  end)
end

function ActivityAnniversaryManager:OpenAnniversaryReward(itemId, itemNum)
  local param = {}
  param.itemId = itemId
  param.itemNum = itemNum
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/activity_anniversary_hall",
    "miniui/miniworld/activity_anniversary_partybox",
    "miniui/miniworld/activity_anniversary_shop"
  })
  GetInst("MiniUIManager"):OpenUI("main_anniversary_reward", "miniui/miniworld/activity_anniversary_hall", "main_anniversary_rewardAutoGen", param)
end

function ActivityAnniversaryManager:guardStatusCalBack(retstr, callback)
  local ret = safe_string2table(retstr)
  if ret and ret.ret and ret.ret == 0 then
    self:SetAwardNum(ret.msg.exchange_num)
    self:SetGuardTasks(ret.msg.tasks)
    self.membersLen = 0
    self:SetMembers(ret.msg.convoy_members)
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/activity_anniversary_hall",
      "miniui/miniworld/activity_chinesenewyear"
    })
    GetInst("MiniUIManager"):OpenUI("main_hall", "miniui/miniworld/activity_anniversary_hall", "main_hallAutoGen")
    if callback then
      callback()
    end
  elseif ret and ret.msg then
    ShowGameTips(ret.msg)
  end
end

function ActivityAnniversaryManager:VoidAttackStatusCalBack(retstr)
  local ret = safe_string2table(retstr)
  if ret and ret.ret and ret.ret == 0 then
    self:SetAwardNum(ret.msg.exchange_num)
    self:SetTodayGainCurrency(ret.msg.tasks[1].progress)
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/activity_anniversary_voidattack"
    })
    GetInst("MiniUIManager"):OpenUI("main_birthday_void_attack", "miniui/miniworld/activity_anniversary_voidattack", "main_birthday_void_attackAutoGen")
  elseif ret and ret.msg then
    ShowGameTips(ret.msg)
  end
end

function ActivityAnniversaryManager:getTimeStamp(str)
  local _, _, year, month, day, hour, min, sec = string.find(str, "(%d+)-(%d+)-(%d+) (%d+):(%d+):(%d+)")
  if year then
    return os.time({
      year = year,
      month = month,
      day = day,
      hour = hour,
      min = min,
      sec = sec
    })
  else
    return getServerTime()
  end
end

function ActivityAnniversaryManager:ReqConfig(callback)
  ShowLoadLoopFrame(true, "ActivityAnniversaryManager:ReqConfig")
  GetInst("ActivityAnniversaryService"):ReqMissionLuaConfig(function(ret)
    GetInst("ActivityAnniversaryManager"):ResConfig(ret, callback)
  end)
end

function ActivityAnniversaryManager:ResConfig(ret, callback)
  if ret and type(ret) == "table" then
    self.config = ret
    local config_parse = {}
    for k, v in pairs(self.config) do
      if type(k) == "number" and type(v) == "table" then
        config_parse[k] = v
      end
    end
    self:InitMissionConfg(config_parse, callback)
  else
    print("\229\145\168\229\185\180\229\186\134\228\187\187\229\138\161\233\133\141\231\189\174\232\191\148\229\155\158\230\149\176\230\141\174\228\184\186\231\169\186")
  end
end

function ActivityAnniversaryManager:getPartymsg()
  return self.party_msg
end

function ActivityAnniversaryManager:getPartyMapId()
  if self.party_config then
    return self.party_config.mapId
  end
end

function ActivityAnniversaryManager:getPartyConfig()
  if self.party_config then
    return self.party_config
  end
end

function ActivityAnniversaryManager:getBuildGreatWallMapId()
  if self.greatwall_config then
    return self.greatwall_config.mapId
  end
end

function ActivityAnniversaryManager:getBuildGreatWallConfig()
  if self.greatwall_config then
    return self.greatwall_config
  end
end

function ActivityAnniversaryManager:getGuardConfig()
  if self.guard_config then
    return self.guard_config
  end
end

function ActivityAnniversaryManager:getGreatwallMsg()
  return self.greatwall_msg
end

function ActivityAnniversaryManager:IsEnd()
  return false
end

function ActivityAnniversaryManager:getVoidAttackMapId()
  if self.voidAttack_config then
    return self.voidAttack_config.mapId
  end
end

function ActivityAnniversaryManager:getVoidAttackConfig()
  if self.voidAttack_config then
    return self.voidAttack_config
  end
end

function ActivityAnniversaryManager:getPartyBoxConfig()
  if self.partyBox_config then
    return self.partyBox_config
  end
end

function ActivityAnniversaryManager:ReqPartyBoxStatus(callback)
  GetInst("ActivityAnniversaryService"):ReqPartyBoxStatus(function(ret)
    if ret and ret.ret == 0 then
      self.partyBox_status = ret.msg
      if callback then
        callback(ret)
      end
    end
  end)
end

function ActivityAnniversaryManager:ReqPartyBoxGetAward(callback)
  GetInst("ActivityAnniversaryService"):ReqPartyBoxGetAward(function(ret)
    if ret and ret.ret == 0 then
      self.partyBox_status = ret.msg
      if callback then
        callback(ret)
      end
    elseif ret and ret.ret == 7000106 then
      self.partyBox_status.free_roll_count = 0
      self.partyBox_status.video_roll_count = 0
    end
  end)
end

function ActivityAnniversaryManager:ReqVoidInvadeData(pointsNum, callback)
  GetInst("ActivityAnniversaryService"):ReqVoidInvadeData(pointsNum, function(msg)
    self:SetAwardNum(msg.exchange_num)
    self:SetTodayGainCurrency(msg.tasks[1].progress)
    if callback then
      callback()
    end
  end)
end

function ActivityAnniversaryManager:reqMission(act_type, mission_type, param, call_back, call_back2)
  local s1 = http_getS1()
  local act = ""
  if act_type == 1 then
    act = "share_mission_status"
  elseif act_type == 2 then
    act = "share_mission_event"
  elseif act_type == 3 then
    act = "share_mission_getaward"
  elseif act_type == 4 then
    act = "share_mission_exchange"
  elseif act_type == 5 then
    act = "share_exchange_status"
  end
  local mission = ""
  if mission_type == 1 then
    mission = "create_convoy"
  elseif mission_type == 2 then
    mission = "void_invade"
  elseif mission_type == 3 then
    mission = ""
  elseif mission_type == 4 then
    mission = ""
  elseif mission_type == 5 then
    mission = "anniversary_store"
  end
  param = param or {}
  param.mission_type = mission
  local url = GetInst("ActivityAnniversaryService"):getRequireUrl(act, param)
  ns_http.func.rpc_string_raw_ex(url, function(retstr)
    if call_back then
      call_back(retstr, call_back2)
    end
  end, nil, nil, true)
end

function ActivityAnniversaryManager:convertTimeToStamp(strDate)
  local _, _, y, m, d, _hour, _min, _sec = string.find(strDate, "(%d+)-(%d+)-(%d+)%s*(%d+):(%d+):(%d+)")
  local timestamp = os.time({
    year = y,
    month = m,
    day = d,
    hour = _hour,
    min = _min,
    sec = _sec
  })
  return timestamp
end

function ActivityAnniversaryManager:getActivityTimeState(startStr, endStr)
  local function split(str, reps)
    local resultStrList = {}
    
    string.gsub(str, "[^" .. reps .. "]+", function(w)
      table.insert(resultStrList, w)
    end)
    return resultStrList
  end
  
  local startT = split(startStr, " ")
  local endT = split(endStr, " ")
  local startYMD = split(startT[1], "-")
  local endYMD = split(endT[1], "-")
  local startHMS = split(startT[2], ":")
  local endHMS = split(endT[2], ":")
  local startTime = os.time({
    year = startYMD[1],
    month = startYMD[2],
    day = startYMD[3],
    hour = startHMS[1],
    min = startHMS[2],
    sec = startHMS[3]
  })
  local endTime = os.time({
    year = endYMD[1],
    month = endYMD[2],
    day = endYMD[3],
    hour = endHMS[1],
    min = endHMS[2],
    sec = endHMS[3]
  })
  local now = getServerTime()
  if startTime <= now and endTime >= now then
    return 1
  elseif endTime < now then
    return 2
  else
    return 0
  end
end
