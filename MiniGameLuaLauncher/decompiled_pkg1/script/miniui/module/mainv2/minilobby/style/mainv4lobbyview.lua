local MainV4LobbyView = Class("MainV4LobbyView", ClassList.MainV2LobbyView)

local function _DebugLobbyLog(...)
  DebugV2LobbyLog("MainV4LobbyView", ...)
end

function MainV4LobbyView:onEnterView()
  self:updatePlayerProperty()
  self.super.onEnterView(self)
end

function MainV4LobbyView:adaptScreen()
  local root = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  if not root then
    GetInst("MiniUISceneMgr"):loadScene("MiniUICommonScene")
    root = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(root, Size_RelationType)
  local screenEdgeOffset = UIFrameMgr:GetScreenEdge() or 0
  if 100 < screenEdgeOffset then
    screenEdgeOffset = screenEdgeOffset - 35
  elseif screenEdgeOffset < -100 then
    screenEdgeOffset = screenEdgeOffset + 35
  end
  if 0 < screenEdgeOffset then
    local offset = screenEdgeOffset
    local img_profile_framebg = self.comp_profile:getChildByPath("img_bg")
    if img_profile_framebg then
      img_profile_framebg:setWidth(img_profile_framebg:getInitSize().width + screenEdgeOffset)
    end
    local pos_profile_iconbg = self.comp_profile:getPosition()
    self.comp_profile:setX(pos_profile_iconbg.x + screenEdgeOffset)
    screenEdgeOffset = -screenEdgeOffset
  end
  if screenEdgeOffset < 0 then
    local group_righttop = self.rootNode:getChildByPath("zhanwei1")
    if group_righttop then
      group_righttop:setX(group_righttop:getX() + screenEdgeOffset)
    end
    local group_main = self.rootNode:getChildByPath("group_main")
    if group_main then
      group_main:setX(group_main:getX() + screenEdgeOffset)
    end
    local group_bottom = self.rootNode:getChildByPath("zhanwei2")
    if group_bottom then
      group_bottom:setX(group_bottom:getX() + screenEdgeOffset)
    end
  end
end

function MainV4LobbyView:setNickName(name)
  self.super.setNickName(self, name, 327)
end

function MainV4LobbyView:ShowDownloadAnim(showAnim)
end

function MainV4LobbyView:initPlayerProperty(...)
  self.super.initPlayerProperty(self, ...)
  self:SetCoinIcon()
end

function MainV4LobbyView:SetCoinIcon()
  MiniLog("SetCoinIcon invoke")
  local minicoin = self.rootNode:getChildByPath("MiniCoin")
  local minibean = self.rootNode:getChildByPath("MiniBean")
  local minipoint = self.rootNode:getChildByPath("MiniPoint")
  self:SetCoinItemIcon(minicoin, "ui://mainv4lobby/icon/icon_coin")
  self:SetCoinItemIcon(minibean, "ui://mainv4lobby/icon/icon_bean")
  self:SetCoinItemIcon(minipoint, "ui://mainv4lobby/icon/icon10009")
end

function MainV4LobbyView:SetCoinItemIcon(coinItem, iconUrl)
  local icon = coinItem:getChildByPath("icon")
  icon:setURL(iconUrl)
end
