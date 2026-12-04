local main_magicExchangeView = Class("main_magicExchangeView", ClassList.UIBaseView)

function main_magicExchangeView:Create(param)
  return ClassList.main_magicExchangeView.new(param)
end

function main_magicExchangeView:Init(param)
  self.super:Init(param)
end

function main_magicExchangeView:InitView()
  self.root:getChild("loader_bg"):setURL("ui/mobile/texture0/bigtex/act_51_bg_mfdzt.png")
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.actorView = self.widgets.loader_model:getOrInitModelView()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.loader_model, UIEventType_TouchBegin, function(obj, context)
    self.curRotateAngle = self.actorView:getRotateAngle()
    self.start_pos = context:getInput():getPosition()
    context:captureTouch()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.loader_model, UIEventType_TouchMove, function(obj, context)
    local cur_pos = context:getInput():getPosition()
    local deltaX = cur_pos.x - self.start_pos.x
    if 360 < deltaX then
      deltaX = deltaX - 360
    end
    if deltaX < -360 then
      deltaX = deltaX + 360
    end
    local angle = self.curRotateAngle - deltaX
    self.actorView:setRotateAngle(angle)
  end)
end

function main_magicExchangeView:SetTitle(tType)
  local img = self.root:getChild("img_title_exchange")
  if tType == 0 then
    GetInst("MagicForgeActInterface"):setLanguageTexture(img, "img_title_exchange.png")
  else
    GetInst("MagicForgeActInterface"):setLanguageTexture(img, "img_title_reward.png")
  end
end

function main_magicExchangeView:RefreshCoin()
  self.widgets.title_amount_dh:setText(GetInst("MagicForgeActInterface"):GetExchangeCoin())
end

function main_magicExchangeView:SetDetailData(item)
  local itemId = item.id
  local item_type = GetInst("MagicForgeActInterface"):GetItemType(itemId)
  GetInst("MagicForgeActInterface"):Clear3DModelData(self.widgets.loader_model)
  self.widgets.loader_icon:setVisible(false)
  if item_type == self.define.ItemType.Skin then
    GetInst("MagicForgeActInterface"):Show3DModelView(self.widgets.loader_model, itemId, 0.8)
  elseif item_type == self.define.ItemType.Horse then
    GetInst("MagicForgeActInterface"):Show3DModelView(self.widgets.loader_model, itemId, 1.5)
  elseif item_type == self.define.ItemType.Avatar then
    GetInst("MagicForgeActInterface"):Show3DModelView(self.widgets.loader_model, itemId)
  elseif item_type == self.define.ItemType.Weapon then
    GetInst("MagicForgeActInterface"):Show3DModelView(self.widgets.loader_model, itemId)
  elseif item_type == self.define.ItemType.Paint then
    pcall(function()
      g_SetItemTexture(self.widgets.loader_icon, itemId)
    end)
    self.widgets.loader_icon:setVisible(true)
  else
    pcall(function()
      g_SetItemTexture(self.widgets.loader_icon, itemId)
    end)
    self.widgets.loader_icon:setVisible(true)
  end
  local itemDef = DefMgr:getItemDef(itemId)
  local exCount = item.count or 0
  if item.limit then
    if item.limit - exCount == 0 then
      self.widgets.btn_buy:getChild("title_lab"):setText(GetS(30808))
      self.widgets.btn_buy:getController("c1"):setSelectedIndex(1)
      self.widgets.btn_buy:setTouchable(false)
    elseif GetInst("MagicForgeActInterface"):IsItemOwnedById(itemId) then
      self.widgets.btn_buy:getChild("title_lab"):setText(GetS(30789))
      self.widgets.btn_buy:getController("c1"):setSelectedIndex(1)
      self.widgets.btn_buy:setTouchable(false)
    else
      self.widgets.btn_buy:setTitle(item.price or "")
      self.widgets.btn_buy:getController("c1"):setSelectedIndex(0)
      self.widgets.btn_buy:setTouchable(true)
    end
  else
    self.widgets.btn_buy:setTitle("")
  end
  self.widgets.title_rabit:setText(itemDef.Name)
  self.widgets.title_desc:setText(GenerateUBBStr(itemDef.Desc or ""))
end
