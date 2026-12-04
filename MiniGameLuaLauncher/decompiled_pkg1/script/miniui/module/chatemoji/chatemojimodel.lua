local ChatEmojiModel = Class("ChatEmojiModel", ClassList.UIBaseModel)

function ChatEmojiModel:Create(param)
  return ClassList.ChatEmojiModel.new(param)
end

function ChatEmojiModel:Init(param)
  self.super:Init(param)
  self.page = 1
end

function ChatEmojiModel:GetPage()
  return self.page
end

function ChatEmojiModel:SetPage(page)
  self.page = page
end

function ChatEmojiModel:GetCfg()
  return {FreeChatEmojiCfg}
end

function ChatEmojiModel:GetPageCfg(page)
  local cfg = self:GetCfg()
  return cfg[page] or {}
end

function ChatEmojiModel:GetPageCfgIndexItem(page, idx)
  local pageCfg = self:GetPageCfg(page)
  return pageCfg[idx]
end

function ChatEmojiModel:GetTabs()
  local income = self:GetIncomingParam()
  local tabs = {1}
  return tabs
end

function ChatEmojiModel:GetItemClickCall()
  local income = self:GetIncomingParam()
  local call = income and income.emojiClickCall or nil
  return call
end

function ChatEmojiModel:GetReportCID()
  local income = self:GetIncomingParam()
  local report_cid = income and income.report_cid or ""
  return report_cid
end
