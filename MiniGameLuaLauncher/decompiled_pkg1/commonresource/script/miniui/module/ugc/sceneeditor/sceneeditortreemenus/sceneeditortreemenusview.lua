local SceneEditorTreeMenusView = Class("SceneEditorTreeMenusView", ClassList.UIBaseView)

function SceneEditorTreeMenusView:Create(param)
  return ClassList.SceneEditorTreeMenusView.new(param)
end

function SceneEditorTreeMenusView:Init(param)
  self.super:Init(param)
end

function SceneEditorTreeMenusView:InitView()
  self.root:makeFullScreen()
  self.root:SetFrameStrata(FS_HIGH)
  self.widgets.tipBg = self.root:getChild("tip_bg")
  self:ContentVisible(false)
end

function SceneEditorTreeMenusView:ContentVisible(visible)
  self.widgets.mask:setVisible(visible)
  self.widgets.tipBg:setVisible(visible)
end

function SceneEditorTreeMenusView:ShowContent(param)
  self:ContentVisible(true)
  self.widgets.tipBg:removeChildren(1, 1000)
  local num = #self.define.menuItems
  for index = 1, num do
    local menuItem = self.define.menuItems[index]
    local menuCfg = self.define.menuCfg[menuItem.mType]
    local btn = UIPackage:createObject("ugc_sceneeditor", "button_tip")
    btn:setSize(self.widgets.tipBg:getWidth(), 50)
    self.widgets.tipBg:addChild(btn)
    local text = menuItem.text or menuCfg and menuCfg.text or "empty"
    btn:setText(text)
    btn:setPosition(0, (index - 1) * 64)
    menuItem.btn = btn
  end
  self.widgets.tipBg:setHeight(num * 64)
end
