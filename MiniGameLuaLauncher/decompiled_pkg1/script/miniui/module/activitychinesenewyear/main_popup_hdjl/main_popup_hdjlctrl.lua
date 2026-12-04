local main_popup_hdjlCtrl = Class("main_popup_hdjlCtrl", ClassList.UIBaseCtrl)

function main_popup_hdjlCtrl:Create(param)
  return ClassList.main_popup_hdjlCtrl.new(param)
end

function main_popup_hdjlCtrl:Init(param)
  self.super:Init(param)
end

function main_popup_hdjlCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function main_popup_hdjlCtrl:Refresh()
  self.super:Refresh()
  local param = self.model:GetIncomingParam()
  local itemId, itemNum = param.itemId, param.itemNum
  local tex = MiniuiGetItemIconTexture(itemId)
  self.view.widgets.loader:setTexture(tex)
  local itemDef = ItemDefCsv:get(itemId)
  self.view.widgets.itemNum:setText(itemDef.Name .. " x " .. itemNum)
end

function main_popup_hdjlCtrl:Reset()
  self.super:Reset()
end

function main_popup_hdjlCtrl:close()
  GetInst("MiniUIManager"):CloseUI("main_popup_hdjlAutoGen")
end

function main_popup_hdjlCtrl:FGUIHandleEvent(eventName)
end

function main_popup_hdjlCtrl:FrameClosebtnClick()
  self:close()
end

function main_popup_hdjlCtrl:ConfirmBtnClick()
  self:close()
end
