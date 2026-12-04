local main_magicRewardCtrl = Class("main_magicRewardCtrl", ClassList.UIBaseCtrl)

function main_magicRewardCtrl:Create(param)
  return ClassList.main_magicRewardCtrl.new(param)
end

function main_magicRewardCtrl:Init(param)
  self.super:Init(param)
end

function main_magicRewardCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function main_magicRewardCtrl:Refresh()
  self.super:Refresh()
  local items = self.model:GetIncomingParam() and self.model:GetIncomingParam().items or nil
  if items[1].id then
    g_SetItemTexture(self.view.widgets.loader_props, items[1].id)
    local itemDef = DefMgr:getItemDef(items[1].id)
    if not itemDef then
      return
    end
    self.view.widgets.title_propsname:setText(itemDef.Name)
  end
  local cfg = GetInst("MagicForgeActInterface"):GetShopGoodsById(items[1].id)
  local count = items[1].num
  if cfg then
    count = cfg.num * count
  end
  self.view.widgets.title_amount:setText("X" .. count)
end

function main_magicRewardCtrl:Reset()
  self.super:Reset()
end

function main_magicRewardCtrl:Remove()
  self.super:Reset()
end

function main_magicRewardCtrl:FGUIHandleEvent(eventName)
end

function main_magicRewardCtrl:Btn_yellow_confirmClick()
  GetInst("MiniUIManager"):CloseUI("main_magicRewardAutoGen")
end
