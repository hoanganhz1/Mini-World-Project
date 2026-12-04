local SpecialItemView = Class("SpecialItemView", ClassList.UIBaseView)
local tree_item = 10120
local river_item = 10121
local curTreeIndex = 1
local curRiverIndex = 1
local special_item_config = {
  tree = {
    [1] = {
      imgPath = "ui://ugc_specialItem/image/tree_1",
      treeType = 1
    },
    [2] = {
      imgPath = "ui://ugc_specialItem/image/tree_2",
      treeType = 2
    },
    [3] = {
      imgPath = "ui://ugc_specialItem/image/tree_3",
      treeType = 3
    },
    [4] = {
      imgPath = "ui://ugc_specialItem/image/tree_4",
      treeType = 4
    },
    [5] = {
      imgPath = "ui://ugc_specialItem/image/tree_5",
      treeType = 5
    },
    [6] = {
      imgPath = "ui://ugc_specialItem/image/tree_7",
      treeType = 6
    },
    [7] = {
      imgPath = "ui://ugc_specialItem/image/tree_6",
      treeType = 7
    },
    [8] = {
      imgPath = "ui://ugc_specialItem/image/tree_8",
      treeType = 8
    },
    [9] = {
      imgPath = "ui://ugc_specialItem/image/tree_9",
      treeType = 9
    }
  },
  river = {
    [1] = {
      imgPath = "ui://ugc_specialItem/image/river_1"
    },
    [2] = {
      imgPath = "ui://ugc_specialItem/image/river_2"
    },
    [3] = {
      imgPath = "ui://ugc_specialItem/image/river_3"
    },
    [4] = {
      imgPath = "ui://ugc_specialItem/image/river_4"
    },
    [5] = {
      imgPath = "ui://ugc_specialItem/image/river_5"
    }
  }
}

function SpecialItemView:Create(param)
  return ClassList.SpecialItemView.new(param)
end

function SpecialItemView:Init(param)
  self.super:Init(param)
  if self.root then
    self.root:makeFullScreen()
    self.root:SetFrameStrata(FS_BACKGROUND)
    self.root:SetFrameLevel(4)
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.widgets = {}
    local river_selector = self.root:getChild("river_selector")
    self.widgets.btnChange = river_selector:getChild("btn_change")
    self.widgets.panelList = river_selector:getChild("list_item")
    self.widgets.bg_list = river_selector:getChild("bg_list")
  end
end

function SpecialItemView:InitView(param)
  param = param or {}
  local itemid = param.itemid or 0
  self.itemid = itemid
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.btnChange, UIEventType_Click, function(obj, context)
    self:OnBtnChangeClicked()
  end)
  if itemid == tree_item then
    self:OpenTreeSelectorView()
  elseif itemid == river_item then
    self:OpenRiverSelectorView()
  end
end

function SpecialItemView:OpenTreeSelectorView()
  self.widgets.panelList:removeChildren()
  for i = 1, #special_item_config.tree do
    local compent_item = UIPackage:createObject("ugc_specialItem", "Item_River")
    if compent_item then
      self.widgets.panelList:addChild(compent_item)
      self:FreshItemTree(compent_item, i)
    end
  end
  self:SetSpecialItemStyleIndex(tree_item, curTreeIndex, 0.2)
  self.widgets.panelList:setSize(745, 100)
end

function SpecialItemView:OpenRiverSelectorView()
  self.widgets.panelList:removeChildren()
  for i = 1, #special_item_config.river do
    local compent_item = UIPackage:createObject("ugc_specialItem", "Item_River")
    if compent_item then
      self.widgets.panelList:addChild(compent_item)
      self:FreshItemRiver(compent_item, i)
    end
  end
  self:SetSpecialItemStyleIndex(river_item, curRiverIndex)
  self.widgets.panelList:setSize(430, 100)
end

function SpecialItemView:OnBtnChangeClicked()
  self:OpenItemList()
end

function SpecialItemView:FreshItemTree(obj, index)
  local icon = obj:getChild("icon")
  local imgPath = self:GetImgPath(tree_item, index)
  icon:setIcon(imgPath)
  local curIndex = self.itemid == tree_item and curTreeIndex or curRiverIndex
  if index == curIndex then
    obj:getChild("bg_light"):setVisible(true)
  else
    obj:getChild("bg_light"):setVisible(false)
  end
  GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_Click, function(obj, context)
    self:SetSpecialItemStyleIndex(tree_item, index)
    self:CloseItemList()
  end)
end

function SpecialItemView:FreshItemRiver(obj, index)
  local icon = obj:getChild("icon")
  local imgPath = self:GetImgPath(river_item, index)
  icon:setIcon(imgPath)
  local curIndex = self.itemid == tree_item and curTreeIndex or curRiverIndex
  if index == curIndex then
    obj:getChild("bg_light"):setVisible(true)
  else
    obj:getChild("bg_light"):setVisible(false)
  end
  GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_Click, function(obj, context)
    self:SetSpecialItemStyleIndex(river_item, index)
    self:CloseItemList()
  end)
end

function SpecialItemView:SetSpecialItemStyleIndex(itemid, index, delayTime)
  if itemid == tree_item then
    index = special_item_config.tree[index].treeType or 1
    curTreeIndex = index
  elseif itemid == river_item then
    curRiverIndex = index
  end
  local icon = self.widgets.btnChange:getChild("icon")
  local imgPath = self:GetImgPath(itemid, index)
  local delay = delayTime or 0.1
  icon:setIcon(imgPath)
  threadpool:work(function()
    threadpool:wait(delay)
    if CurMainPlayer and CurMainPlayer.SetTreeItemIndex then
      CurMainPlayer:SetTreeItemIndex(itemid, index)
    end
  end)
end

function SpecialItemView:GetImgPath(itemid, index)
  local config = special_item_config.tree[1]
  if itemid == tree_item then
    config = special_item_config.tree[index] or special_item_config.tree[1]
  elseif itemid == river_item then
    config = special_item_config.river[index] or special_item_config.river[1]
  end
  return config.imgPath
end

function SpecialItemView:FreshItemLight()
  local ChildCount = self.widgets.panelList:getNumItems()
  local curIndex = self.itemid == tree_item and curTreeIndex or curRiverIndex
  for i = 1, ChildCount do
    local Child = self.widgets.panelList:getChildAt(i - 1)
    if Child then
      if i == curIndex then
        Child:getChild("bg_light"):setVisible(true)
      else
        Child:getChild("bg_light"):setVisible(false)
      end
    end
  end
end

function SpecialItemView:OpenItemList()
  self.widgets.panelList:setVisible(true)
  self.widgets.bg_list:setVisible(true)
  self.widgets.btnChange:setVisible(false)
  self:FreshItemLight()
  ClientCurGame:setOperateUI(true)
end

function SpecialItemView:CloseItemList()
  self.widgets.panelList:setVisible(false)
  self.widgets.bg_list:setVisible(false)
  self.widgets.btnChange:setVisible(true)
  self:FreshItemLight()
  ClientCurGame:setOperateUI(false)
end

function SpecialItemView:ShowSpecilaItemSelectView()
  if self.widgets.panelList:isVisible() then
    self:CloseItemList()
  else
    self:OpenItemList()
  end
end

function SpecialItemView:IsSpecilaItemSelectViewVisible()
  return self.widgets.panelList:isVisible()
end
