local main_miniWorker_rewardCtrl = Class("main_miniWorker_rewardCtrl", ClassList.UIBaseCtrl)

function main_miniWorker_rewardCtrl:Create(param)
  return ClassList.main_miniWorker_rewardCtrl.new(param)
end

function main_miniWorker_rewardCtrl:Init(param)
  self.super:Init(param)
end

function main_miniWorker_rewardCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function main_miniWorker_rewardCtrl:Refresh()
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

function main_miniWorker_rewardCtrl:Reset()
  self.super:Reset()
end

function main_miniWorker_rewardCtrl:CloseView()
  GetInst("MiniUIManager"):CloseUI("main_miniWorker_rewardAutoGen", true)
end

function main_miniWorker_rewardCtrl:FGUIHandleEvent(eventName)
end

function main_miniWorker_rewardCtrl:N12Click(obj, context)
  self:CloseView()
end

function main_miniWorker_rewardCtrl:Btn_confirmClick(obj, context)
  self:CloseView()
end
