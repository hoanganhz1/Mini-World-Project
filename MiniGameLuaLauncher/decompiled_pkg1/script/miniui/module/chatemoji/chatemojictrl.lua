local ChatEmojiCtrl = Class("ChatEmojiCtrl", ClassList.UIBaseCtrl)

function ChatEmojiCtrl:Create(param)
  return ClassList.ChatEmojiCtrl.new(param)
end

function ChatEmojiCtrl:Init(param)
  self.super:Init(param)
end

function ChatEmojiCtrl:Start()
  self.super:Start()
  self.view:InitView(self.model:GetTabs(), self.model:GetCfg())
  self.view:SetAligment(self.model:GetIncomingParam())
  self:TabButtonClick(1)
end

function ChatEmojiCtrl:Refresh()
  self.super:Refresh()
  self:ReportEvent("Expression", "view")
end

function ChatEmojiCtrl:Reset()
  self.super:Reset()
end

function ChatEmojiCtrl:FGUIHandleEvent(eventName)
end

function ChatEmojiCtrl:TabButtonClick(input)
  local idx = input or self.view:TabButtonEvent()
  self.model:SetPage(idx)
  self.view:SetListCount(#self.model:GetPageCfg(idx))
  local comp_ids = {
    "OrdinaryExpressionTag",
    "VipEmoticonsTag"
  }
  self:ReportEvent(comp_ids[idx], "click")
end

function ChatEmojiCtrl:ListItemRenderer(comp, idx, obj)
  local luaIdx = idx + 1
  local itemData = self.model:GetPageCfgIndexItem(self.model:GetPage(), luaIdx)
  if not itemData then
    return
  end
  self.view:ListItemRenderer(luaIdx, obj, itemData)
end

function ChatEmojiCtrl:ListClickItem(idx)
  local page = self.model:GetPage()
  local itemData = self.model:GetPageCfgIndexItem(page, idx)
  local call = self.model:GetItemClickCall()
  local content
  if page == 3 then
    content = EmojiBtnTemplate_StructureSendText(itemData)
  end
  if itemData.vipEnable and not GetInst("MembersSysMgr"):IsMember() then
    ShowGameTipsWithoutFilter(GetS(70784))
    return
  end
  if call then
    call(itemData, idx, content)
  end
  local std1 = string.sub(itemData.code, 2)
  if itemData.vipEnable then
    self:ReportEvent("VipEmoticons", "click", {standby1 = std1})
  else
    self:ReportEvent("OrdinaryExpression", "click", {standby1 = std1})
  end
  self:CloseView()
end

function ChatEmojiCtrl:CloseView()
  GetInst("MiniUIManager"):CloseUI("ChatEmojiAutoGen")
end

function ChatEmojiCtrl:ReportEvent(comp_id, event_code, extend)
  extend = extend or {}
  local scene_id = 48
  local card_id = "MINI_MAP_NEW_Publish"
  if ClientCurGame and ClientCurGame:isInGame() then
    scene_id = 416
    card_id = "MINI_MAP_NEW_Comment"
  end
  local cid = self.model:GetReportCID()
  extend.cid = cid
  standReportEvent(scene_id, card_id, comp_id, event_code, extend)
end
