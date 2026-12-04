local activity_douluo_getCtrl = Class("activity_douluo_getCtrl", ClassList.UIBaseCtrl)

function activity_douluo_getCtrl:Create(param)
  return ClassList.activity_douluo_getCtrl.new(param)
end

function activity_douluo_getCtrl:Init(param)
  self.super:Init(param)
end

function activity_douluo_getCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function activity_douluo_getCtrl:Refresh()
  self.super:Refresh()
  local param = self.model:GetIncomingParam()
  local itemId, itemNum = param.itemId, param.itemNum
  local tex = MiniuiGetItemIconTexture(itemId)
  if tex then
    self.view.widgets.priceLoader:setTexture(tex)
  end
  local itemDef = ItemDefCsv:get(itemId)
  if itemDef then
    self.view.widgets.num:setText("X" .. tostring(itemNum))
    self.view.widgets.name:setText(itemDef.Name)
  end
  if itemId == GetInst("ActivityDouluoManager"):GetCurrencyItemId() then
    self.view.widgets.btn_yellow03:setTitle(GetS(103419))
  else
    self.view.widgets.btn_yellow03:setTitle(GetS(103334))
  end
  if param.pick_type and param.pick_type == 1 then
    self.view.widgets.nextGetTips:setVisible(true)
    self.view.widgets.nextGetTips:setText(GetS(55074, GetInst("ActivityDouluoManager"):calculateRefreshTime()))
  else
    self.view.widgets.nextGetTips:setVisible(false)
  end
end

function activity_douluo_getCtrl:Reset()
  self.super:Reset()
  local param = self.model:GetIncomingParam()
  if param.callback then
    param.callback()
  end
end

function activity_douluo_getCtrl:FGUIHandleEvent(eventName)
end

function activity_douluo_getCtrl:closeView()
  GetInst("MiniUIManager"):CloseUI("activity_douluo_getAutoGen", true)
end

function activity_douluo_getCtrl:Btn_yellow03Click(obj, context)
  local param = self.model:GetIncomingParam()
  local itemId, itemNum = param.itemId, param.itemNum
  if itemId == GetInst("ActivityDouluoManager"):GetCurrencyItemId() then
    GetInst("ActivityDouluoManager"):OpenShop()
  end
  self:closeView()
end

function activity_douluo_getCtrl:Btn_closeClick(obj, context)
  self:closeView()
end
