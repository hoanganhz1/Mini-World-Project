local boat_festival_rewardCtrl = Class("boat_festival_rewardCtrl", ClassList.UIBaseCtrl)

function boat_festival_rewardCtrl:Create(param)
  return ClassList.boat_festival_rewardCtrl.new(param)
end

function boat_festival_rewardCtrl:Init(param)
  self.super:Init(param)
end

function boat_festival_rewardCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function boat_festival_rewardCtrl:Refresh()
  self.super:Refresh()
  local param = self.model:GetIncomingParam()
  local itemId, itemNum = param.itemId, param.itemNum
  local tex = MiniuiGetItemIconTexture(itemId)
  if tex then
    self.view.widgets.loader_reward:setTexture(tex)
  end
  local itemDef = ItemDefCsv:get(itemId)
  if itemDef then
    self.view.widgets.title_name:setText(itemDef.Name)
  end
  self.view.widgets.title_no:setText("x" .. itemNum)
end

function boat_festival_rewardCtrl:Reset()
  self.super:Reset()
end

function boat_festival_rewardCtrl:CloseView()
  GetInst("MiniUIManager"):CloseUI("boat_festival_rewardAutoGen", true)
end

function boat_festival_rewardCtrl:FGUIHandleEvent(eventName)
end

function boat_festival_rewardCtrl:Btn_closeClick(obj, context)
  self:CloseView()
end

function boat_festival_rewardCtrl:Btn_confirmClick(obj, context)
  self:CloseView()
end
