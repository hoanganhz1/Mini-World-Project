local ChatBubbleMgr = Class("ChatBubbleMgr")
local instance

function ChatBubbleMgr:GetInst()
  if instance == nil then
    instance = ClassList.ChatBubbleMgr.instance()
  end
  return instance
end

function ChatBubbleMgr:Init()
  self:InitData()
  self:ReqChatBubblesData()
end

function ChatBubbleMgr:InitData()
  self.bubbleData = {}
  ns_business_config.bubble_cfg.id_org = nil
  ns_business_config.bubble_cfg.reorg = nil
  ns_business_config.bubble_cfg.reorgIdx = nil
  ns_business_config.bubble_cfg.reorgIdxBuy = nil
end

function ChatBubbleMgr:SetBubbleData(data)
  self.bubbleData = data
end

function ChatBubbleMgr:UpdateBubbleDataById(id, timeout)
  self.bubbleData.bubble_list = self.bubbleData.bubble_list or {}
  if self.bubbleData.bubble_list[id] then
    self.bubbleData.bubble_list[id].timeout = timeout
  else
    self.bubbleData.bubble_list[id] = {}
    self.bubbleData.bubble_list[id].timeout = timeout
    self.bubbleData.bubble_list[id].get_time = getServerTime()
  end
end

function ChatBubbleMgr:IsBubbleGet(id)
  local now = getServerTime()
  local bubble_list = self.bubbleData.bubble_list or {}
  local isGet = false
  if bubble_list[id] and (bubble_list[id].timeout == -1 or now < bubble_list[id].timeout) then
    isGet = true
  end
  return isGet
end

function ChatBubbleMgr:GetExperienceTime(id)
  local now = getServerTime()
  local bubble_list = self.bubbleData.bubble_list or {}
  local time = 0
  if bubble_list[id] and now < bubble_list[id].timeout then
    time = bubble_list[id].timeout
  end
  local dhmsStr = ""
  if 0 < time - now then
    dhmsStr = GetInst("TimerUtil"):GetDateFormatAutoFix(time - now)
  end
  return time, dhmsStr
end

function ChatBubbleMgr:GetCurrentUsingBubble()
  return self.bubbleData.using_bubble or 0
end

function ChatBubbleMgr:SetDefaultUsingBubble()
  self.bubbleData.using_bubble = 0
end

function ChatBubbleMgr:GetBubbleData()
  return self.bubbleData
end

function ChatBubbleMgr:CheckMembersTimeExpired()
  local bVip = GetInst("MembersSysMgr"):IsMember()
  if not bVip then
    local curBubble = self:GetCurrentUsingBubble()
    local bubble_data = self:GetChatBubbleCfgItemById(curBubble)
    if bubble_data and bubble_data.Type == 1 then
      self:SetDefaultUsingBubble()
      self:ReqSetCurrentBubbleUse(0)
    end
  end
end

function ChatBubbleMgr:SetChatBubbleTextureByID(widget, id, textWidget, text, color)
  id = id or 0
  local default = "bubble_def"
  local defaultColor = color or {
    0,
    0,
    0
  }
  local cfgData = self:GetChatBubbleCfgItemById(id)
  if cfgData and next(cfgData) and cfgData.Items and cfgData.Items[1] then
    local bubble_data = cfgData.Items[1]
    default = bubble_data and bubble_data.photo or default
    defaultColor = bubble_data and bubble_data.Color or defaultColor
  end
  if tolua.type(widget) == "miniui.GLoader" then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/ChatBubble"
    })
    widget:setURL("ui://ChatBubble/bubble/" .. default)
  else
    widget:SetTexture("ui/chatbubble/" .. default .. ".png")
  end
  if not textWidget then
    return
  end
  local textTypeName = tolua.type(textWidget)
  if string.find(textTypeName, "miniui") then
    if textTypeName == "miniui.GRichTextField" then
      textWidget:setColor({
        r = defaultColor[1],
        g = defaultColor[2],
        b = defaultColor[3]
      })
    else
      textWidget:setColor({
        r = defaultColor[1],
        g = defaultColor[2],
        b = defaultColor[3]
      })
    end
  elseif textTypeName == "RichText" then
    textWidget:SetText(text, defaultColor[1], defaultColor[2], defaultColor[3])
  else
    textWidget:SetTextColor(defaultColor[1], defaultColor[2], defaultColor[3])
  end
end

function ChatBubbleMgr:ReqChatBubblesData(call)
  GetInst("ChatBubbleService"):ReqChatBubblesData(function(ret)
    if ret and ret.data then
      self:SetBubbleData(ret.data)
    end
    if call then
      call(ret)
    end
  end)
end

function ChatBubbleMgr:ReqUseBubbleItem(item_id, count, call)
  GetInst("ChatBubbleService"):ReqUseBubbleItem(item_id, count, function(ret)
    if ret and ret.data then
      self:SetBubbleData(ret.data)
    end
    if call then
      call(ret)
    end
  end)
end

function ChatBubbleMgr:ReqSetCurrentBubbleUse(param_id, call)
  GetInst("ChatBubbleService"):ReqSetCurrentBubbleUse(param_id, function(ret)
    if ret and ret.data then
      self:SetBubbleData(ret.data)
    end
    if call then
      call(ret)
    end
  end)
end

function ChatBubbleMgr:ReqBuyBubbleItem(item_id, call)
  GetInst("ChatBubbleService"):ReqBuyBubbleItem(item_id, function(ret)
    if ret and ret.data then
      self:SetBubbleData(ret.data)
    end
    if call then
      call(ret)
    end
  end)
end

function ChatBubbleMgr:GetChatbubbleCfg()
  if self.bubblecfg and next(self.bubblecfg) then
    return self.bubblecfg
  end
  self.bubblecfg = {}
  local orginsdata = ns_business_config.bubble_cfg.orig
  for key, val in pairs(orginsdata or {}) do
    local min_ver = val and val.Min_version or ""
    local version_min_ = GetClientInfo():clientVersionFromStr(min_ver)
    local version_now_ = GetClientInfo():GetClientVersion()
    print("version=" .. version_min_ .. "/" .. version_now_)
    if 1 <= version_now_ then
      self.bubblecfg[key] = val
    end
  end
  return self.bubblecfg
end

function ChatBubbleMgr:GetChatbubbleReorgCount()
  local tab = self:GetChatBubbleCfgReorg()
  return #tab
end

function ChatBubbleMgr:GetChatBubbleCfgReorg()
  self:SortChatBubbleCfg()
  return ns_business_config.bubble_cfg.reorg
end

function ChatBubbleMgr:GetSellChatbubbleCount(isAll)
  local tab = self:GetSellChatBubbleCfg(isAll)
  return #tab
end

function ChatBubbleMgr:GetSellChatBubbleCfg(isAll)
  self:SortChatBubbleCfg()
  if isAll then
    return ns_business_config.bubble_cfg.reorgIdx
  else
    return ns_business_config.bubble_cfg.reorgIdxBuy
  end
end

function ChatBubbleMgr:SortChatBubbleCfg()
  local bubbleCfg = copy_table(self:GetChatbubbleCfg())
  local dealCfg = {}
  local idOrgCfg = {}
  local idxOrgCfg = {}
  local idxBuyOrgCfg = {}
  local defaultCfg = {}
  local getCfg = {}
  local unGetCfg = {}
  local bVip = GetInst("MembersSysMgr"):IsMember()
  for i, v in ipairs(bubbleCfg) do
    if not idOrgCfg[v.BubbleID] then
      idOrgCfg[v.BubbleID] = {
        BubbleID = v.BubbleID,
        Weight = v.Weight,
        isGet = false,
        Type = v.Type,
        JumpPath = v.JumpPath,
        Items = {}
      }
      local item = idOrgCfg[v.BubbleID]
      if item.Type == 0 then
        item.isGet = true
        table.insert(defaultCfg, item)
      elseif item.Type == 1 then
        if bVip then
          item.isGet = true
          table.insert(getCfg, item)
        else
          table.insert(unGetCfg, item)
        end
      else
        local bubble_id = item.BubbleID
        if self:IsBubbleGet(bubble_id) then
          item.isGet = true
          table.insert(getCfg, item)
        else
          table.insert(unGetCfg, item)
        end
      end
      if item.isGet then
        table.insert(idxBuyOrgCfg, item)
      end
      table.insert(idxOrgCfg, item)
    end
    local color = loadstring("return" .. v.Color)()
    v.Color = color
    table.insert(idOrgCfg[v.BubbleID].Items, v)
  end
  
  local function sortFunc(a, b)
    return a.Weight > b.Weight
  end
  
  table.sort(idxOrgCfg, sortFunc)
  table.sort(idxBuyOrgCfg, sortFunc)
  table.sort(defaultCfg, sortFunc)
  table.sort(getCfg, sortFunc)
  table.sort(unGetCfg, sortFunc)
  
  local function insertFunc(sourceTab)
    for i, v in ipairs(sourceTab) do
      table.insert(dealCfg, v)
    end
  end
  
  insertFunc(defaultCfg)
  insertFunc(getCfg)
  insertFunc(unGetCfg)
  ns_business_config.bubble_cfg.id_org = idOrgCfg
  ns_business_config.bubble_cfg.reorg = dealCfg
  ns_business_config.bubble_cfg.reorgIdx = idxOrgCfg
  ns_business_config.bubble_cfg.reorgIdxBuy = idxBuyOrgCfg
end

function ChatBubbleMgr:GetChatBubbleCfgIdOrig()
  self:SortChatBubbleCfg()
  return ns_business_config.bubble_cfg.id_org
end

function ChatBubbleMgr:GetChatBubbleCfgItemById(id)
  local tab = self:GetChatBubbleCfgIdOrig()
  return tab[id]
end

function ChatBubbleMgr:GetChatBubbleItemDefs(itemData)
  local defs = {}
  for i, v in ipairs(itemData.Items) do
    if v.ItemID > 0 then
      local def = DefMgr:getItemDef(v.ItemID)
      if def then
        table.insert(defs, def)
      end
    end
  end
  return defs
end

function ChatBubbleMgr:GetBagItemExist(item_id)
  local count = AccountManager:getAccountData():getBagSize()
  for i = 1, count do
    local accountItem = AccountManager:getAccountData():getAccountItem(i - 1)
    if accountItem ~= nil and accountItem.itemId == item_id then
      return true, accountItem.num
    end
  end
  return false, 0
end

function ChatBubbleMgr:SortChatPhraseCfg()
end

function ChatBubbleMgr:GetChatPhraseCfgByCurrentLanguage()
  if not ns_data.social_phrase_list or not next(ns_data.social_phrase_list) then
    return {}
  end
  local lang = get_game_lang()
  local langKey = "phrase_list_" .. lang
  local defLangKey = "phrase_list_x"
  local targetList = ns_data.social_phrase_list[langKey] or ns_data.social_phrase_list[defLangKey] or {}
  return targetList
end

function ChatBubbleMgr:GetChatPhraseCfgCount()
  return #self:GetChatPhraseCfgByCurrentLanguage()
end

function ChatBubbleMgr:OpenChatBubble(target, selectCallfn)
  if GetInst("MiniUIManager"):IsShown("ChatBubbleAutoGen") then
    GetInst("MiniUIManager"):CloseUI("ChatBubbleAutoGen")
  else
    local parm = {target = target, selectCallfn = selectCallfn}
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/SocialHallChatBubble",
      "miniui/miniworld/common"
    })
    GetInst("MiniUIManager"):OpenUI("SocialHallChatBubble", "miniui/miniworld/SocialHallChatBubble", "ChatBubbleAutoGen", parm)
  end
end
