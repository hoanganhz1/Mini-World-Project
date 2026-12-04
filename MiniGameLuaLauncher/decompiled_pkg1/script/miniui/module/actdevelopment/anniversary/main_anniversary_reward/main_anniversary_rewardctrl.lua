local main_anniversary_rewardCtrl = Class("main_anniversary_rewardCtrl", ClassList.UIBaseCtrl)

function main_anniversary_rewardCtrl:Create(param)
  return ClassList.main_anniversary_rewardCtrl.new(param)
end

function main_anniversary_rewardCtrl:Init(param)
  self.super:Init(param)
end

function main_anniversary_rewardCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function main_anniversary_rewardCtrl:Refresh()
  self.super:Refresh()
  local param = self.model:GetIncomingParam()
  local itemId, itemNum = param.itemId, param.itemNum
  local tex = MiniuiGetItemIconTexture(itemId)
  self.view.widgets.loader:setTexture(tex)
  local itemDef = ItemDefCsv:get(itemId)
  self.view.widgets.itemNum:setText(itemDef.Name .. "x" .. itemNum)
end

function main_anniversary_rewardCtrl:Reset()
  self.super:Reset()
end

function main_anniversary_rewardCtrl:close()
  GetInst("MiniUIManager"):CloseUI("main_anniversary_rewardAutoGen", true)
end

function main_anniversary_rewardCtrl:FGUIHandleEvent(eventName)
end

function main_anniversary_rewardCtrl:FrameN3Click()
  self:close()
end

function main_anniversary_rewardCtrl:Btn_determineClick()
  self:close()
end

function main_anniversary_rewardCtrl:RewardBtn_awardClick()
end
