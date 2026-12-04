local LobbyMapArchive_BubbleMain = Class("LobbyMapArchive_BubbleMain", ClassList.MiniUICommonNodeClass)
F12_RELOAD("LobbyMapArchive_BubbleMain")

function LobbyMapArchive_BubbleMain:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.model = ClassList.LobbyMapArchive_BubbleModel:new()
  self.view = ClassList.LobbyMapArchive_BubbleView:new()
  self.view.rootNode = self.rootNode
  self.view:onLoad()
end

function LobbyMapArchive_BubbleMain:init(param)
  self.rootNode:setClickPass(true)
end

function LobbyMapArchive_BubbleMain:onShow()
  self.view:onShow()
end

function LobbyMapArchive_BubbleMain:onHide()
end

function LobbyMapArchive_BubbleMain:onRemove()
end

function LobbyMapArchive_BubbleMain:SetText(text)
  self.view:SetBubbleText(text)
end

function LobbyMapArchive_BubbleMain:Display(xPos, yPos, callback)
  self.view:Display(xPos, yPos, callback)
end
