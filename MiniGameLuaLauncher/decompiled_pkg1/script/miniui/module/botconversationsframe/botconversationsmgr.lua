local BotConversationsMgr = Class("BotConversationsMgr")
_G.BotConversationsMgr = nil
local botConversationsDatasById = {}
local botConversationsDatasByTriggerType = {}
local botConversationsNotFilter = false

function BotConversationsMgr:GetInst()
  if not _G.BotConversationsMgr then
    _G.BotConversationsMgr = ClassList.BotConversationsMgr.instance()
  end
  return _G.BotConversationsMgr
end

function BotConversationsMgr:Init()
  local num = DefMgr:getBotConversationsDefNum()
  for i = 0, num - 1 do
    local data = DefMgr:getBotConversationsDefIndex(i)
    botConversationsDatasById[data.ID] = data
    if not botConversationsDatasByTriggerType[data.TriggerType] then
      botConversationsDatasByTriggerType[data.TriggerType] = {}
    end
    table.insert(botConversationsDatasByTriggerType[data.TriggerType], data)
  end
  SubscribeGameEvent(nil, GameEventType.TaskComplete, function(context)
    if ClientCurGame and ClientCurGame.isInGame and ClientCurGame:isInGame() then
      local data = context:GetParamData()
      self:TriggerTaskComplete(data.id)
    end
  end)
end

function BotConversationsMgr:GetDefById(id)
  return botConversationsDatasById[id]
end

function BotConversationsMgr:GetBotConversationsFilter()
  return botConversationsNotFilter
end

function BotConversationsMgr:SetBotConversationsFilter(value)
  botConversationsNotFilter = value
end

local function PrepareWeightedRandom(values)
  local totals = {}
  local sum = 0
  for i, w in ipairs(values) do
    sum = sum + w.Parameter
    totals[i] = sum
  end
  local n = math.random() * sum
  local midIdx, distance
  local lowIdx, highIdx = 1, #values
  while lowIdx < highIdx do
    midIdx = math.floor((lowIdx + highIdx) / 2)
    distance = totals[midIdx]
    if n > distance then
      lowIdx = lowIdx < midIdx and midIdx or lowIdx + 1
    elseif n < distance then
      highIdx = midIdx
    else
      lowIdx = midIdx
      break
    end
  end
  return values[lowIdx]
end

local function Send2ChatGPT(str)
  if ClientCurGame and ClientCurGame.isInGame and ClientCurGame:isInGame() and type(str) == "string" then
    local retStr = string.gsub(str, "@item_(%d+)#", function(s)
      local itemDef = ItemDefCsv:get(tonumber(s))
      local itemName = ""
      if itemDef and itemDef.Name then
        itemName = itemDef.Name
      end
      return "#cfa7a0f" .. itemName .. "#n"
    end)
    ClientCurGame:sendChatToSelf(string.format("#cff8000%s\239\188\154#n%s", StringDefCsv:get(90101), retStr), 1)
    local BotConversationsMgr = GetInst("BotConversationsMgr") and GetInst("BotConversationsMgr"):GetInst()
    local ret = BotConversationsMgr and BotConversationsMgr:SetBotConversationsFilter(true)
  end
end

local function ShowBotConversations(param)
  local uiNode = GetInst("MiniUIManager"):GetUI("BotConversationsFrameAutoGen")
  if uiNode then
    uiNode.ctrl.model:SetIncomingParam(param)
    GetInst("MiniUIManager"):ShowUI("BotConversationsFrameAutoGen")
  else
    GetInst("MiniUIManager"):OpenUI("main", "miniui/miniworld/BotConversationsFrame", "BotConversationsFrameAutoGen", param)
  end
end

function BotConversationsMgr:Open(param)
  local ttype = param[1]
  if ttype == 0 then
    local data = self:GetDefById(param[2])
    if data and data.DisplayType == 0 then
      ShowBotConversations({
        myCustomData = data,
        myCustomCallback = param[3]
      })
    elseif data and data.DisplayType == 1 then
      Send2ChatGPT(data.Content)
      if param[3] then
        param[3]()
      end
    end
  elseif ttype == 1 then
    local data = PrepareWeightedRandom(botConversationsDatasByTriggerType[ttype] or {})
    if data and data.Content then
      Send2ChatGPT(data.Content)
    end
  elseif ttype == 2 or ttype == 3 then
    local task_id = param[2]
    local datas = botConversationsDatasByTriggerType[ttype] or {}
    local data
    for _, v in ipairs(datas) do
      if v.Parameter == task_id then
        data = v
        break
      end
    end
    if data and data.DisplayType == 0 then
      ShowBotConversations({myCustomData = data})
    elseif data and data.DisplayType == 1 then
      Send2ChatGPT(data.Content)
    end
  end
end

local function IsTriggerOpen()
  if AdventureGuideMgr and AdventureGuideMgr:isEnterInGuide() then
    return true
  else
    return GetIWorldConfig():getGameData("botlami") == 1
  end
end

function BotConversationsMgr:TriggerForce(this_id, callback)
  if not IsTriggerOpen() then
    return
  end
  if GetInst("MiniUIManager"):IsShown("BotConversationsFrameAutoGen") then
    GetInst("MiniUIManager"):HideUI("BotConversationsFrameAutoGen")
  end
  if type(this_id) == "number" and (type(callback) == "function" or type(callback) == "nil") then
    self:Open({
      0,
      this_id,
      callback
    })
  else
    error("BotConversationsMgr:TriggerForce(this_id, callback) para error")
  end
end

function BotConversationsMgr:TriggerRandom()
  if not IsTriggerOpen() then
    return
  end
  self:Open({1})
end

function BotConversationsMgr:TriggerTaskComplete(task_id)
  if not IsTriggerOpen() then
    return
  end
  if type(task_id) == "number" then
    self:Open({2, task_id})
  else
    error("BotConversationsMgr:TriggerTaskComplete(task_id) para error")
  end
end

function BotConversationsMgr:TriggerTaskTrace(task_id)
  if not IsTriggerOpen() then
    return
  end
  if type(task_id) == "number" then
    self:Open({3, task_id})
  else
    error("BotConversationsMgr:TriggerTaskTrace(task_id) para error")
  end
end

BotConversationsMgr:GetInst()
MiniLog("BotConversationsMgr loaded")
