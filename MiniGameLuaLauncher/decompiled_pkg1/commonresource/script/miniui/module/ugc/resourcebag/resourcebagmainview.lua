local ResourceBagMainView = Class("ResourceBagMainView", ClassList.UIBaseView)

function ResourceBagMainView:Create(param)
  return ClassList.ResourceBagMainView.new(param)
end

function ResourceBagMainView:Init(param)
end

function ResourceBagMainView:InitView()
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(10)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.widgets = {}
  self.widgets.shortcutPanel = self.root:getChild("shortcut")
  self.widgets.bag = self.root:getChild("bag")
  self.widgets.mask = self.root:getChild("mask")
  self.widgets.oldUIMask = self.root:getChild("oldUIMask")
  if self.widgets.oldUIMask then
    self.widgets.oldUIMask:setVisible(false)
  end
  self.widgets.flyItem = self.root:getChild("icon_fly_item")
  if self.widgets.bag then
    self.widgets.search = self.widgets.bag:getChild("search")
  end
end

function ResourceBagMainView:ShowBag()
  ClientCurGame:setOperateUI(true)
  if self.widgets.bag then
    self.widgets.bag:setVisible(true)
  end
  if self.widgets.mask then
    self.widgets.mask:setVisible(true)
  end
end

function ResourceBagMainView:HideBag()
  ClientCurGame:setOperateUI(false)
  if self.widgets.bag then
    self.widgets.bag:setVisible(false)
  end
  if self.widgets.mask then
    self.widgets.mask:setVisible(false)
  end
  if self.widgets.flyItem then
    self.widgets.flyItem:setVisible(false)
  end
  self:DropMousePickItem()
end

function ResourceBagMainView:JustHideUI()
  if self.widgets.bag:isVisible() then
    ClientCurGame:setOperateUI(false)
    if self.widgets.bag then
      self.widgets.bag:setVisible(false)
    end
    if self.widgets.mask then
      self.widgets.mask:setVisible(false)
    end
    if self.widgets.flyItem then
      self.widgets.flyItem:setVisible(false)
    end
  end
end

function ResourceBagMainView:ShowRoot()
  self.root:setVisible(true)
end

function ResourceBagMainView:HideRoot()
  self.root:setVisible(false)
  if self.widgets.flyItem then
    self.widgets.flyItem:setVisible(false)
  end
end

function ResourceBagMainView:ShowSearch()
  if self.widgets.search then
    self.widgets.search:setVisible(true)
  end
end

function ResourceBagMainView:HideSearch()
  if self.widgets.search then
    self.widgets.search:setVisible(false)
  end
end

function ResourceBagMainView:DropMousePickItem()
  UIEndDrag("MousePickItem")
end
