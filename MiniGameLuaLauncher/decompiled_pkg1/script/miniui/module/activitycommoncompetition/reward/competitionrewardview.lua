local view = Class("CompetitionRewardView", ClassList.UIBaseView)

function view:Create(param)
  return ClassList.CompetitionRewardView.new(param)
end

function view:Init(param)
  self.super.Init(self, param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.root:SetFrameLevel(4000)
end

function view:GetHandleNodes()
  local widgets = {}
  widgets.list = self.root:getChild("list")
  widgets.bgBtn = self.root:getChild("btn_bg")
  self.widgets = widgets
end

function view:RenderRewardItem(idx, item, rewardInfo)
  local id = rewardInfo.id
  local num = rewardInfo.num
  local quality = rewardInfo.quality
  local img = item:getChild("item_01")
  local numTxt = item:getChild("n4")
  local UICtrl = item:getController("state")
  numTxt:setText(num)
  img:setTexture(MiniuiGetItemIconTexture(id))
  UICtrl:setSelectedIndex(quality)
end

function view:SetRenderNum(num)
  self.widgets.list:setNumItems(num)
end
