local ChatHoverBallView = Class("ChatHoverBallView", ClassList.UIBaseView)

function ChatHoverBallView:Create(param)
  return ClassList.ChatHoverBallView.new(param)
end

function ChatHoverBallView:Init(param)
  self.super:Init(param)
end

function ChatHoverBallView:InitView()
end

function ChatHoverBallView:ShowChatTips()
  local tipsText = getglobal("FriendChatFrameMainChatTipsTxt")
  tipsText:SetPoint("left", "FriendChatFrameMainChatTipsBtn", "left", 45, 2)
  if IsOverseasVer() or isAbroadEvn() then
    tipsText:SetText(GetS(4718) .. "#r#n" .. GetS(31051), 73, 70, 63)
  else
    tipsText:SetText(GetS(4718) .. "#r#n" .. GetS(100704), 73, 70, 63)
  end
end
