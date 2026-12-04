local SocialHallRewardView = Class("SocialHallRewardView", ClassList.UIBaseView)

function SocialHallRewardView:Create(param)
  return ClassList[self.className].new(param)
end

function SocialHallRewardView:Init(param)
  self.super.Init(self, param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function SocialHallRewardView:GetHandleNodes()
  self.widgets = {}
  local widgets = self.widgets
  widgets.list_icon = self.root:getChild("list_icon")
  widgets.bg = self.root:getChild("n0")
end

function SocialHallRewardView:RewardItemRender(item, data)
  local itemName = item:getChild("title_name")
  local itemNum = item:getChild("title_no")
  local itemIcon = item:getChild("loader_icon")
  local itemDef = DefMgr:getItemDef(data.id)
  itemName:setText("")
  itemNum:setText(string.format("x%s", data.num))
  if data.type == 4 then
    itemIcon:setTexture(MiniuiGetItemIconTexture(100070))
  elseif itemDef.ShowType == 6 or itemDef.ShowType == 7 then
    if GetInst("ShopService"):CheckSkinWeaponRes(itemDef.ShowId, itemIcon, true) == 0 then
      local path = string.format("ui/gunicons/%d.png", itemDef.ShowId)
      itemIcon:setURL(path)
    else
      itemIcon:setURL("ui/gunicons/weapon_default.png")
    end
  else
    itemIcon:setTexture(MiniuiGetItemIconTexture(data.id))
  end
end

function SocialHallRewardView:SetRewardNum()
  self.widgets.list_icon:setNumItems(#self.define.rewardInfo)
end

function SocialHallRewardView:OnShow()
  local ctrl = GetInst("MiniUIManager"):GetCtrl("SocialHallPuzzle")
  local puzzelLevel = ctrl.view.root:GetFrameLevel()
  self.root:SetFrameLevel(puzzelLevel + 1)
end

function SocialHallRewardView:ShowRewardInfo(itemCfg)
end

function SocialHallRewardView:OnStart()
end

function SocialHallRewardView:OnRemove()
end
