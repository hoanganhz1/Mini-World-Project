local ChatBubbleView = Class("ChatBubbleView", ClassList.UIBaseView)

function ChatBubbleView:Create(param)
  return ClassList.ChatBubbleView.new(param)
end

function ChatBubbleView:Init(param)
  self.super:Init(param)
  self.root:SetFrameStrata(FS_HIGH)
end

function ChatBubbleView:InitView()
  self.widgets.frame = self.root:getChild("Frame")
end

function ChatBubbleView:SetPos(target)
  if tolua.isnull(target) then
    return
  end
  local worldPos = target:localToGlobal({0, 0})
  local newpos = {
    x = worldPos.x,
    y = worldPos.y - self.widgets.frame:getHeight()
  }
  local localPos = self.root:globalToLocal(newpos)
  self.widgets.frame:setPosition(localPos.x, localPos.y)
  print("ChatBubbleView:SetPos", localPos.x, localPos.y)
end

function ChatBubbleView:InitPhraseList()
  local bubbleCount = GetInst("ChatBubbleMgr"):GetChatPhraseCfgCount()
  self.widgets.frameList:setVirtual()
  self.widgets.frameList:setNumItems(bubbleCount)
  self:SetPhraseListSize()
end

function ChatBubbleView:SetPhraseListSize(w, h)
  w = w or self.widgets.frameList:getWidth()
  if not h then
    local bubbleCount = GetInst("ChatBubbleMgr"):GetChatPhraseCfgCount()
    local cellHeight = 40
    h = cellHeight * bubbleCount
  end
  self.widgets.frameList:setSize(w, h)
  self.widgets.listBg:setSize(w, h)
end
