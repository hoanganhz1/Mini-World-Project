local TaskAwardView = Class("TaskAwardView", ClassList.UIBaseView)

function TaskAwardView:Create(param)
  return ClassList.TaskAwardView.new(param)
end

function TaskAwardView:Init(param)
  self.super:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function TaskAwardView:InitView(awardInfo, getAwardType)
  self.widgets.awardTypeCtrl:setSelectedIndex(getAwardType)
end

function TaskAwardView:InitGiftView(actGiftType)
  self.widgets.awardTypeCtrl:setSelectedIndex(3)
  if 0 < actGiftType then
    local giftNameLbl = self.root:getChild("gift_name")
    local giftName = GetS(6660248)
    if actGiftType == 2 then
      giftName = GetS(6660249)
    end
    giftNameLbl:setText(giftName)
  end
end

function TaskAwardView:AwardListItemRenderer(itemObj, data)
  local awardName = itemObj:getChild("award_name")
  local awardIcon = itemObj:getChild("award_icon")
  local itemId = data.itemId
  if itemId then
    local texture = MiniuiGetItemIconTexture(itemId)
    awardIcon:setTexture(texture)
    local itemDef = Getitemdef(itemId)
    if itemDef and itemDef.Name then
      awardName:setText(itemDef.Name)
    end
    if itemDef and itemDef.Chip == 1 then
      itemObj:getChild("debris_icon"):setVisible(true)
    end
  else
    awardIcon:setURL("items/unknown.png")
  end
end
