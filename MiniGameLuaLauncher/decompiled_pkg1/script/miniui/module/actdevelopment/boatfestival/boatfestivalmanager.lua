local BoatFestivalManager = Class("BoatFestivalManager", ClassList.ActivityBaseManager)
local instance

function BoatFestivalManager:GetInst()
  if instance == nil then
    instance = ClassList.BoatFestivalManager.instance()
  end
  return instance
end

function BoatFestivalManager:OnEnterWorld()
  GetInst("MiniUIManager"):CloseUI("boat_festival_mainAutoGen", true)
  GetInst("MiniUIManager"):CloseUI("boat_festival_rewardAutoGen", true)
  GetInst("MiniUIManager"):CloseUI("boat_festival_rulesAutoGen", true)
  GetInst("MiniUIManager"):CloseUI("boat_festival_taskAutoGen", true)
  GetInst("MiniUIManager"):CloseUI("boat_festival_shopAutoGen", true)
  GetInst("MiniUIManager"):CloseUI("boat_festival_rankingAutoGen", true)
  GetInst("MiniUIManager"):CloseUI("boat_festival_bindAutoGen", true)
end

function BoatFestivalManager:OpenMainView(param)
  if not self.config_parse then
    self:ReqConfig(function()
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/boat_festival_main"
      })
      GetInst("MiniUIManager"):OpenUI("boat_festival_main", "miniui/miniworld/boat_festival_main", "boat_festival_mainAutoGen", param)
    end)
  else
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/boat_festival_main"
    })
    GetInst("MiniUIManager"):OpenUI("boat_festival_main", "miniui/miniworld/boat_festival_main", "boat_festival_mainAutoGen", param)
  end
end

function BoatFestivalManager:OpenRulesView(param)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/boat_festival_main"
  })
  GetInst("MiniUIManager"):OpenUI("boat_festival_rules", "miniui/miniworld/boat_festival_main", "boat_festival_rulesAutoGen", param)
end

function BoatFestivalManager:OpenTaskView(param)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/boat_festival_task"
  })
  GetInst("MiniUIManager"):OpenUI("boat_festival_task", "miniui/miniworld/boat_festival_task", "boat_festival_taskAutoGen", param)
end

function BoatFestivalManager:OpenRewardView(itemId, itemNum)
  local param = {}
  param.itemId = itemId
  param.itemNum = itemNum
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/boat_festival_main"
  })
  GetInst("MiniUIManager"):OpenUI("boat_festival_reward", "miniui/miniworld/boat_festival_main", "boat_festival_rewardAutoGen", param)
end

function BoatFestivalManager:OpenRankingView()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/boat_festival_ranking"
  })
  GetInst("MiniUIManager"):OpenUI("boat_festival_ranking", "miniui/miniworld/boat_festival_ranking", "boat_festival_rankingAutoGen")
end

function BoatFestivalManager:OpenShopView()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/boat_festival_shop"
  })
  GetInst("MiniUIManager"):OpenUI("boat_festival_shop", "miniui/miniworld/boat_festival_shop", "boat_festival_shopAutoGen")
end

function BoatFestivalManager:OpenBindView()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/boat_festival_bind"
  })
  GetInst("MiniUIManager"):OpenUI("boat_festival_bind", "miniui/miniworld/boat_festival_bind", "boat_festival_bindAutoGen")
end

function BoatFestivalManager:OpenShareView(param)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/activity_chinesenewyear"
  })
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/boat_festival_share"
  })
  GetInst("MiniUIManager"):OpenUI("boat_festival_share", "miniui/miniworld/boat_festival_share", "boat_festival_shareAutoGen", param)
end

local isInit = false

function BoatFestivalManager:Init()
  if isInit then
    return
  end
  isInit = true
  SandboxLua.eventDispatcher:CreateEvent(nil, "ITEM_ADD")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "ITEM_ADD", function(context)
    local param = context:GetParamData()
    local reportedEvents = {}
    local config_parse = GetInst("BoatFestivalManager").config_parse
    if config_parse and config_parse.taskList and config_parse.taskList[1] and config_parse.taskList[1].mission then
      for key, value in ipairs(config_parse.taskList[1].mission) do
        if param.itemId == value.mapItemId and not reportedEvents[value.event] then
          reportedEvents[value.event] = true
          GetInst("BoatFestivalManager"):reqUpdateTaskProgress(value.event, param.itemId, param.itemNum)
        end
      end
    end
    GetInst("BoatFestivalManager"):UpdateRankData(param.itemId)
  end)
  GetInst("BoatFestivalManager").isTransfer = false
  SandboxLua.eventDispatcher:CreateEvent(nil, "LEAVE_WORLD")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "LEAVE_WORLD", function(context)
    if GetInst("BoatFestivalManager").isTransfer then
      GetInst("BoatFestivalManager").isTransfer = false
    else
      GetInst("BoatFestivalManager"):GameBackToUI()
    end
  end)
end

function BoatFestivalManager:UpdateRankData(id)
  if not (CurWorld and self.config_rank) or self.config_rank[1].id ~= CurWorld:getOWID() and CurWorld:getOWID() ~= self.config_rank[2].id then
    return
  end
  local param = {}
  local headIndex = AccountManager:getRoleModel()
  local skinModel = AccountManager:getRoleSkinModel()
  if 0 < skinModel then
    local skinDef = RoleSkinCsv:get(skinModel)
    if skinDef ~= nil then
      headIndex = skinDef.Head
    end
  end
  param.portrait = headIndex
  param.rolename = AccountManager:getNickName()
  param.headframe = getkv("head_frame_id")
  param.mapId = tostring(CurWorld:getOWID())
  if self.config_rank and self.config_rank[2] then
    local eventItems = self.config_rank[2].eventItem
    if id == eventItems.start then
      self.startTime = getServerTime()
    elseif id == eventItems.final then
      self.endTime = getServerTime()
      local value = self.endTime - self.startTime
      if 50 <= value and 0 < self.startTime then
        self.startTime = 0
        param.updates = 1
        param.value = value
        GetInst("BoatFestivalService"):ReqUpdateRank(param)
      end
    end
  end
  if self.config_rank and self.config_rank[1] then
    local eventItem = self.config_rank[1].eventItem
    if id == eventItem then
      param.updates = 2
      param.value = 1
      GetInst("BoatFestivalService"):ReqUpdateRank(param)
    end
  end
end

function BoatFestivalManager:InitMissionConfg(config_parse, init)
  if not config_parse or not config_parse[22] then
    return
  end
  self.config_parse = config_parse[22]
  if self.config_parse.taskList and self.config_parse.taskList[1] and self.config_parse.taskList[1].mission then
    for key, value in ipairs(self.config_parse.taskList[1].mission) do
      value.taskId = key
    end
  end
  if self.config_parse.store then
    self.config_store = {}
    for k, v in pairs(self.config_parse.store.goods) do
      self.config_store[k] = {
        id = v.items[1].id,
        num = v.items[1].num,
        price = v.price,
        limit = v.limit
      }
    end
  end
  self.config_rank = self.config_parse.rank
  if init and not self:isEnd() then
    GetInst("BoatFestivalService"):ReqBoatFestivalShareCode(nil, function(msg)
      self.myShareCode = msg.code
    end)
  end
end

function BoatFestivalManager:SetShareCode(code)
  self.myShareCode = code
end

function BoatFestivalManager:GetShareCode()
  return self.myShareCode
end

function BoatFestivalManager:GetShareCodePrefix()
  if self.config_parse then
    return self.config_parse.taskList[1].shareCode.shareTextPrefix
  end
  return "\230\137\147\229\188\128\232\191\183\228\189\160\228\184\150\231\149\140\229\143\130\228\184\142\231\171\175\229\141\136\232\138\130\230\180\187\229\138\168\239\188\140\229\164\141\229\136\182\231\167\152\231\177\141\239\188\154"
end

function BoatFestivalManager:isEnd()
  local activity_state = GetInst("TimerUtil"):IsNowTimeInRange(self.config_parse.startTime, self.config_parse.endTime)
  return activity_state ~= 1
end

function BoatFestivalManager:bindPhoneIsOpen()
  if self:isEnd() then
    return false
  end
  local activity_state = GetInst("TimerUtil"):IsNowTimeInRange(self.config_parse.bind_phone.startTime, self.config_parse.bind_phone.endTime)
  return activity_state == 1
end

function BoatFestivalManager:taskIsOpen()
  if self:isEnd() then
    return false
  end
  local activity_state = GetInst("TimerUtil"):IsNowTimeInRange(self.config_parse.taskList[1].startTime, self.config_parse.taskList[1].endTime)
  return activity_state == 1
end

function BoatFestivalManager:reqBindPhoneReward(call_back)
  local s1 = http_getS1()
  local url = string.format("%sminiw/mission?act=%s&mission_type=%s&%s", g_http_root, "bind_phone_rewards", "boat_festival", s1)
  ns_http.func.rpc(url, call_back, nil, nil, true)
end

function BoatFestivalManager:reqUpdateTaskProgress(event, itemId, itemNum, call_back)
  local s1 = http_getS1()
  local value = event == 7 and 1 or event == 30 and itemId or event == 31 and itemNum or 1
  local url = string.format("%sminiw/mission?act=share_mission_event&mission_type=boat_festival&event=%d&value=%d&%s", g_http_root, event, value, s1)
  print("BoatFestivalManager:reqUpdateTaskProgress->event=", event, "itemId==", itemId, "itemNum=", itemNum, "value=", value)
  ns_http.func.rpc(url, function(ret)
  end, nil, nil, true)
end

function BoatFestivalManager:clearClipboard()
  if GetClientInfo():isAndroid() then
    threadpool:work(function()
      InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("clearClipboard"):setSignature("()V"):build():invokeStatic()
    end)
  end
end

function BoatFestivalManager:getClipboard()
  if GetClientInfo():isAndroid() then
    threadpool:work(function()
      InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("getClipboard"):setSignature("()V"):build():invokeStatic()
    end)
  end
end

function BoatFestivalManager:OnResume()
  if ClientCurGame and ClientCurGame:isInGame() then
    return
  end
  self:getClipboard()
  GetInst("MiniUIScheduler"):regGloabel(function()
    self:getClipboard()
    local clipInfo = GetClientInfo():getClipBoard()
    local prefix_str = GetInst("BoatFestivalManager"):GetShareCodePrefix()
    if prefix_str and clipInfo and clipInfo ~= "" then
      local s, q = string.find(clipInfo, prefix_str)
      if s and q then
        local clipInfos = string.split(clipInfo, prefix_str)
        if clipInfos[2] and string.len(clipInfos[2]) > 0 then
          local shareCode = GetInst("BoatFestivalManager"):GetShareCode()
          if clipInfos[2] == shareCode then
            ShowGameTipsWithoutFilter(GetS(103116))
            return
          end
          if GetInst("MiniUIManager"):GetUI("boat_festival_mainAutoGen") then
            GetInst("BoatFestivalManager"):OpenShareView({
              c_index = 0,
              code = clipInfos[2]
            })
          else
            GetInst("BoatFestivalManager"):OpenShareView({
              c_index = 1,
              code = clipInfos[2]
            })
          end
          self:clearClipboard()
          GetClientInfo():clickCopy(" ")
        end
      end
    end
  end, 1, 0, nil, false)
end

function BoatFestivalManager:ReqConfig(callback)
  ShowLoadLoopFrame(true, "BoatFestivalManager:ReqConfig")
  self:ReqMissionLuaConfig(function(ret)
    GetInst("BoatFestivalManager"):ResConfig(ret, callback)
  end)
end

function BoatFestivalManager:ResConfig(ret, callback)
  if ret and type(ret) == "table" then
    self.config = ret
    local config_parse = {}
    for k, v in pairs(self.config) do
      if type(k) == "number" and type(v) == "table" then
        config_parse[k] = v
      end
    end
    self:InitMissionConfg(config_parse)
    HideLoadLoopFrameByTag("BoatFestivalManager:ReqConfig")
    callback()
  else
    print("BoatFestivalManager:ResConfig -- \228\187\187\229\138\161\233\133\141\231\189\174\232\191\148\229\155\158\230\149\176\230\141\174\228\184\186\231\169\186")
  end
end
