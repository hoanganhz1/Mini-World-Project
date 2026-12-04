local LobbyMapArchive_BubbleView = Class("LobbyMapArchive_BubbleView")

local function handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function LobbyMapArchive_BubbleView:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:SetFrameStrata(FS_MEDIUM)
  self.rootNode:SetFrameLevel(1510)
  self.textTips = self.rootNode:getChild("title_content")
  self.animation = self.rootNode:getTransition("t0")
end

function LobbyMapArchive_BubbleView:init()
end

function LobbyMapArchive_BubbleView:SetBubbleText(text)
  self.textTips:setText(text)
end

function LobbyMapArchive_BubbleView:Display(xPos, yPos, callback)
  self.rootNode:setPosition(xPos, yPos)
  GetInst("MiniUIComponents"):run(self.animation, "Transition.play", callback)
end

function LobbyMapArchive_BubbleView:onShow()
end

function LobbyMapArchive_BubbleView:OnAnimationFinished()
end
