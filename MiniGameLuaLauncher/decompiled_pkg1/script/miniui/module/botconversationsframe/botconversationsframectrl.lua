local BotConversationsFrameCtrl = Class("BotConversationsFrameCtrl", ClassList.UIBaseCtrl)
local itemData, cusCallback, delayFuncId, BeginDelayCheck, EndDelayCheck

function BotConversationsFrameCtrl:Create(param)
  return ClassList.BotConversationsFrameCtrl.new(param)
end

function BotConversationsFrameCtrl:Init(param)
  self.super:Init(param)
end

function BotConversationsFrameCtrl:RegisterUIEvents()
  self:UnRegisterUIEvents()
  self.btn_bg_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_bg, UIEventType_Click, function(obj, context)
    if self.On_BG_Click then
      self:On_BG_Click(obj, context)
    end
  end)
  self.btn_content_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_content, UIEventType_Click, function(obj, context)
    if self.On_Content_Click then
      self:On_Content_Click(obj, context)
    end
  end)
  self.txt_content_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.txt_content, UIEventType_ClickLink, function(obj, context)
    if self.On_Content_LinkClick then
      self:On_Content_LinkClick(obj, context)
    end
  end)
end

function BotConversationsFrameCtrl:UnRegisterUIEvents()
  if self.btn_bg_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.btn_bg, self.btn_bg_key)
    self.btn_bg_key = nil
  end
  if self.btn_content_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.btn_content, self.btn_content_key)
    self.btn_content_key = nil
  end
  if self.txt_content_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.txt_content, self.txt_content_key)
    self.txt_content_key = nil
  end
end

function BotConversationsFrameCtrl:Start()
  self.super:Start()
  self.view:Start()
end

function BotConversationsFrameCtrl:Refresh()
  local para = self.model:GetIncomingParam()
  itemData = para.myCustomData
  cusCallback = para.myCustomCallback
  self.view:Refresh(itemData)
  BeginDelayCheck(self.view)
end

function BotConversationsFrameCtrl:Reset()
  self.super:Reset()
  itemData = nil
  EndDelayCheck()
end

local function RunNextCondition(view)
  if itemData and itemData.NextID and itemData.NextID ~= 0 then
    local BotConversationsMgr = GetInst("BotConversationsMgr") and GetInst("BotConversationsMgr"):GetInst()
    itemData = BotConversationsMgr and BotConversationsMgr:GetDefById(itemData.NextID)
    if itemData then
      view:Refresh(itemData)
      BeginDelayCheck(view)
      return
    end
  end
  GetInst("MiniUIManager"):HideUI("BotConversationsFrameAutoGen")
  if cusCallback then
    local old_cusCallback = cusCallback
    cusCallback()
    if cusCallback == old_cusCallback then
      cusCallback = nil
    end
  end
end

function BeginDelayCheck(view)
  local delaySecond = itemData.DisplayTimer
  if delaySecond <= 0 then
    delaySecond = 5
  end
  delayFuncId = threadpool:delay(delaySecond, function()
    RunNextCondition(view)
  end)
end

function EndDelayCheck()
  if delayFuncId then
    threadpool:kick(delayFuncId)
    delayFuncId = nil
  end
end

function BotConversationsFrameCtrl:On_BG_Click(obj, context)
  if itemData and itemData.NextCondition == 0 then
    EndDelayCheck()
    RunNextCondition(self.view)
  end
end

function BotConversationsFrameCtrl:On_Content_Click(obj, context)
  if itemData and (itemData.NextCondition == 0 or itemData.NextCondition == 1) then
    EndDelayCheck()
    RunNextCondition(self.view)
  end
end

function BotConversationsFrameCtrl:On_Content_LinkClick(obj, context)
  local itemId = context:getDataValue()
  if itemId ~= "" and tonumber(itemId) <= 0 then
    return
  end
  SetNewTips({
    id = tonumber(itemId),
    index = -1,
    isOutSideCall = true,
    mousePx = 0,
    mousePy = 0
  })
end

return BotConversationsFrameCtrl
