local main_magicExchangeCtrl = Class("main_magicExchangeCtrl", ClassList.UIBaseCtrl)

function main_magicExchangeCtrl:Create(param)
  return ClassList.main_magicExchangeCtrl.new(param)
end

function main_magicExchangeCtrl:Init(param)
  self.super:Init(param)
  self.eventHandlers = {}
end

function main_magicExchangeCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.define.ItemType = {
    Skin = 1,
    Horse = 2,
    Avatar = 3,
    Weapon = 6,
    Paint = 9
  }
  self.eventHandlers[GameEventType.PokedexChange] = SubscribeGameEvent(nil, GameEventType.PokedexChange, function(context)
    self:FGUIHandleEvent(GameEventType.PokedexChange)
  end)
end

function main_magicExchangeCtrl:Refresh()
  self.super:Refresh()
  self.param = self.model:GetIncomingParam()
  self.callback = self.param.callback
  self.view.root:getController("c1"):setSelectedIndex(self.param.type)
  self.view:SetTitle(self.param.type)
  self.showBtnList = {}
  if self.param.type == 0 then
    self.showList = GetInst("MagicForgeActInterface"):GetShopList()
    self.view.widgets.list_props:setNumItems(#self.showList or 0)
    standReportEvent("93", "MALL_PAGE", "-", "view", {act_id = 51})
  else
    self.showList = GetInst("MagicForgeActInterface"):GetRewardList()
    self.view.widgets.list_props:setNumItems(#self.showList or 0)
  end
  self:Prop_Click(1)
  self.view:RefreshCoin()
end

function main_magicExchangeCtrl:Reset()
  self.super:Reset()
end

function main_magicExchangeCtrl:Remove()
  self.super:Reset()
  UnsubscribeGameEvent(nil, GameEventType.PokedexChange, self.eventHandlers[GameEventType.PokedexChange])
end

function main_magicExchangeCtrl:FGUIHandleEvent(eventName)
  local node = GetInst("MiniUIManager"):GetUI("main_magicExchangeAutoGen")
  if not node or not node.ctrl then
    return
  end
  node.ctrl:RefreshCoin()
end

function main_magicExchangeCtrl:RefreshCoin()
  self.view:RefreshCoin()
end

function main_magicExchangeCtrl:Btn_closeClick()
  GetInst("MiniUIManager"):CloseUI("main_magicExchangeAutoGen")
  if self.callback then
    self.callback()
  end
end

function main_magicExchangeCtrl:List_propsItemRenderer(comp, idx, obj)
  local index = idx + 1
  local item = tolua.cast(obj, "miniui.GComponent")
  local icon = item:getChild("loader_props")
  local itemDef = DefMgr:getItemDef(self.showList[index].id)
  item:getChild("n12"):setText(itemDef.Name)
  if self.param.type == 0 then
    item:getChild("n14"):setText("x" .. self.showList[index].num)
  else
    item:getChild("n14"):setText("")
  end
  pcall(function()
    g_SetItemTexture(icon, self.showList[index].id)
  end)
  local btn_click = item:getChild("btn_click")
  self:RemoveListener(btn_click)
  local key = GetInst("MiniUIEventDispatcher"):addEventListener(btn_click, UIEventType_Click, function(obj, context)
    self:Prop_Click(index)
  end)
  btn_click:setCustomData({
    key = tonumber(key)
  })
  table.insert(self.showBtnList, item)
end

function main_magicExchangeCtrl:Prop_Click(index)
  self.curClick = index
  self.curId = self.showList[index].id
  for i, v in ipairs(self.showBtnList) do
    if i == index then
      v:getController("c1"):setSelectedIndex(1)
    else
      v:getController("c1"):setSelectedIndex(0)
    end
  end
  self.view:SetDetailData(self.showList[index])
end

function main_magicExchangeCtrl:Btn_buyClick()
  local param = {}
  param.type = 0
  param.itemId = self.curId
  
  function param.callback()
    if GetInst("MiniUIManager"):GetCtrl("main_magicExchange") then
      self.showList = GetInst("MagicForgeActInterface"):GetShopList()
      self.view:SetDetailData(self.showList[self.curClick])
    end
  end
  
  GetInst("MagicForgeActInterface"):OpenPopupView(param)
end

function main_magicExchangeCtrl:RemoveListener(btn)
  local keydata = btn:getCustomData() or nil
  if keydata then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, keydata.eventKey)
  end
end
