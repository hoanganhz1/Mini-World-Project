local CanvasMenuView = Class("CanvasMenuView", ClassList.UIBaseView)

function CanvasMenuView:Create(param)
  return ClassList.CanvasMenuView.new(param)
end

function CanvasMenuView:Init(param)
  self.super:Init(param)
end

function CanvasMenuView:InitView()
  self.widgets.tip = self.root:getChild("menus")
  self.widgets.mask = self.root:getChild("bg")
  self.widgets.switchBtn = self.root:getChildByPath("menus.switch")
  self.widgets.bg = self.root:getChildByPath("menus.n1")
  if ClientCurGame:isInGame() then
    self.root:SetFrameStrata(FS_BACKGROUND)
    self.root:SetFrameLevel(6)
  end
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Width_RelationType)
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Height_RelationType)
end

function CanvasMenuView:SetMenusPos(pos)
  self.widgets.tip:setPosition(pos.x, pos.y)
end

function CanvasMenuView:UpdateSwitchStatus(switch)
  self.widgets.switchBtn:setIcon("ui://ugc_visualcode/menu" .. (switch and 12 or 13))
end

function CanvasMenuView:UpdateVisibleStatus(isEvent, visible)
  local width = self.widgets.menuVisible:getWidth()
  if isEvent then
    self.widgets.menuVisible:setVisible(false)
    self.widgets.bg:setWidth(width * 4)
  else
    self.widgets.menuVisible:setVisible(true)
    self.widgets.bg:setWidth(width * 5)
    if visible then
      self.widgets.menuVisible:setIcon("ui://ugc_visualcode/menuUnvisible")
    else
      self.widgets.menuVisible:setIcon("ui://ugc_visualcode/menuVisible")
    end
  end
end
