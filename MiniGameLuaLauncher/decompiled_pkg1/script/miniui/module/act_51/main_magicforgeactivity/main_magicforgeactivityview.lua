local main_magicForgeActivityView = Class("main_magicForgeActivityView", ClassList.UIBaseView)

function main_magicForgeActivityView:Create(param)
  return ClassList.main_magicForgeActivityView.new(param)
end

function main_magicForgeActivityView:Init(param)
  self.super:Init(param)
end

function main_magicForgeActivityView:InitView()
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.root:getChild("loader_bg"):setURL("ui/mobile/texture0/bigtex/act_51_bg_mfdzt.png")
  self.root:getChild("loader_bk_dz_bh"):setURL("ui/mobile/texture0/bigtex/act_51_bk_dz_bh.png")
  self.root:getChild("loader_bk_dz_sb"):setURL("ui/mobile/texture0/bigtex/act_51_bk_dz_sb.png")
  self.root:getChild("loader_bk_dz_cg"):setURL("ui/mobile/texture0/bigtex/act_51_bk_dz_cg.png")
  self.root:getChild("loader_img_zp_2"):setURL("ui/mobile/texture0/bigtex/act_51_img_zp_2.png")
  self.root:getChildByPath("m2_zp.loader_img_zp_1"):setURL("ui/mobile/texture0/bigtex/act_51_img_zp_1.png")
  self.root:getChild("loader_stage"):setURL("ui/mobile/texture0/bigtex/act_51_pic_wt.png")
  self.root:getChild("loager_bk_dz_dz"):setURL("ui/mobile/texture0/bigtex/act_51_bk_dz_dz.png")
  GetInst("MagicForgeActInterface"):setLanguageTexture(self.root:getChild("loader_title_bt_mfdzt"), "act_51_title_bt_mfdzt.png")
  GetInst("MagicForgeActInterface"):setLanguageTexture(self.root:getChildByPath("btn_lqjl.img_btn"), "magic_btn.png")
  self.root:getController("c1"):setSelectedIndex(4)
  local actCfg = GetInst("MagicForgeActInterface"):GetActCfg()
  local start_time = os.date("%Y.%m.%d", actCfg.startTime / 1000)
  local end_time = os.date("%Y.%m.%d", actCfg.endTime / 1000)
  self.root:getChildByPath("title_activity_time1"):setText(start_time .. "-" .. end_time)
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
  self.tabList = {}
  table.insert(self.tabList, self.widgets.btn_tab0)
  table.insert(self.tabList, self.widgets.btn_tab1)
  table.insert(self.tabList, self.widgets.btn_tab2)
  table.insert(self.tabList, self.widgets.btn_tab3)
  table.insert(self.tabList, self.widgets.btn_tab4)
  table.insert(self.tabList, self.widgets.btn_tab5)
  table.insert(self.tabList, self.widgets.btn_tab6)
  for i, v in ipairs(self.tabList) do
    if i == 1 then
      v:setTitle(GetS(55727))
    else
      v:setTitle(GetS(55726, i - 1))
    end
  end
  self:RefreshCoin()
end

function main_magicForgeActivityView:RefreshCoin()
  self.widgets.title_amount_dh:setText(GetInst("MagicForgeActInterface"):GetExchangeCoin())
  self.widgets.title_amount_coin:setText(GetInst("MagicForgeActInterface"):GetLotteryCoin())
end

function main_magicForgeActivityView:SetForgeData(state, level)
  self.root:getController("c1"):setSelectedIndex(state)
  local forgeProtect = GetInst("MagicForgeActInterface"):GetForgeProtect()
  if 0 < forgeProtect then
    self.widgets.title:setText(GetS(30799, forgeProtect + 1))
  else
    self.widgets.title:setText(GetS(30813))
  end
  if 0 < level and self.lastLevel ~= level then
    self.lastLevel = level
    local ani_t = {}
    for i = 1, level do
      local ani = "t" .. i - 1
      local t = self.widgets.btn_lqjl:getTransition(ani)
      table.insert(ani_t, t)
    end
    self.widgets.btn_lqjl:getController("c1"):setSelectedIndex(level)
    for i, v in ipairs(ani_t) do
      GetInst("MiniUIComponents"):run(v, "Transition.play")
    end
  end
  if state == 1 and level == 6 then
    self.root:getController("c1"):setSelectedIndex(2)
  end
  if state == 0 or state == 3 then
    self:PlayZPEffect(0)
    self:ShowReward(-1)
    self:SetTabBtnState(-1)
  else
    self:ShowReward(level)
    self:SetTabBtnState(level)
  end
  self:SetForgePrice(level)
end

function main_magicForgeActivityView:SetForgePrice(level)
  local price = GetInst("MagicForgeActInterface"):GetForgePriceByLevel(level)
  if level == 0 then
    self.widgets.btn_kqdz:setTitle(price)
  else
    self.widgets.btn_dz_xj:setTitle(price)
  end
end

function main_magicForgeActivityView:SetShowRewardByLevel(state, level)
  local state, lv = GetInst("MagicForgeActInterface"):GetCurForgeStateAndLevel()
  if state == 0 or state == 3 or state == 4 then
    self:SetTabBtnState(level)
  end
  self:ShowReward(level)
  if level == lv then
    self.root:getController("c4"):setSelectedIndex(1)
  else
    self.root:getController("c4"):setSelectedIndex(0)
  end
end

function main_magicForgeActivityView:SetTabBtnState(level)
  local level = level + 1
  for i = 1, #self.tabList do
    if i == level then
      self.tabList[i]:getController("c1"):setSelectedIndex(1)
    else
      self.tabList[i]:getController("c1"):setSelectedIndex(0)
    end
  end
end

function main_magicForgeActivityView:ShowReward(level)
  GetInst("MagicForgeActInterface"):Clear3DModelData(self.widgets.loader_model)
  self.root:getController("c3"):setSelectedIndex(0)
  self.widgets.loader_icon:setVisible(false)
  self.widgets.item_num:setText("")
  local item
  if level ~= -1 then
    item = GetInst("MagicForgeActInterface"):GetRewardByLevel(level)
    GetInst("MagicForgeActInterface"):SetCurModelLevel(level)
  else
    GetInst("MagicForgeActInterface"):SetCurModelLevel(-1)
  end
  if not item then
    self.root:getController("c3"):setSelectedIndex(1)
    return
  end
  local itemId = item[1].id
  local count = item[1].num
  local item_type = GetInst("MagicForgeActInterface"):GetItemType(itemId)
  if 1 < #item and GetInst("MagicForgeActInterface"):IsItemOwnedById(itemId) then
    itemId = item[2].id
    count = item[2].num
    item_type = GetInst("MagicForgeActInterface"):GetItemType(itemId)
  end
  if item_type == self.define.ItemType.Skin then
    GetInst("MagicForgeActInterface"):Show3DModelView(self.widgets.loader_model, itemId, 0.8, false)
  elseif item_type == self.define.ItemType.Avatar then
    GetInst("MagicForgeActInterface"):Show3DModelView(self.widgets.loader_model, itemId)
  elseif item_type == self.define.ItemType.Horse then
    GetInst("MagicForgeActInterface"):Show3DModelView(self.widgets.loader_model, itemId, 1.5)
  elseif item_type == self.define.ItemType.Weapon then
    GetInst("MagicForgeActInterface"):Show3DModelView(self.widgets.loader_model, itemId)
  elseif item_type == self.define.ItemType.Paint then
    pcall(function()
      g_SetItemTexture(self.widgets.loader_icon, itemId)
    end)
    self.widgets.loader_icon:setVisible(true)
    self.widgets.item_num:setText("x" .. count)
  else
    pcall(function()
      g_SetItemTexture(self.widgets.loader_icon, itemId)
    end)
    self.widgets.loader_icon:setVisible(true)
    self.widgets.item_num:setText("x" .. count)
  end
end

function main_magicForgeActivityView:PlayZPEffect(target)
  local ctrl = self.widgets.zp:getController("c1")
  if target == 0 then
    ctrl:setSelectedIndex(0)
    return
  end
  local str = "ani_"
  if target == -1 then
    index = 4
  elseif target == -2 then
    index = 5
  else
    index = target
  end
  ctrl:setSelectedIndex(index)
  local ani_effect = self.widgets.zp:getChild(str .. index)
  ani_effect:setVisible(true)
  ani_effect:setPlaying(true)
  ani_effect:setPlaySettings(0, -1, 1)
  self.aniKey = GetInst("MiniUIScheduler"):regGloabel(function()
    ani_effect:setVisible(false)
    ani_effect:setPlaying(false)
    GetInst("MiniUIScheduler"):unreg(self.aniKey)
    self.aniKey = nil
  end, 1.4, 0, nil, false)
end

function main_magicForgeActivityView:CloseUI()
  if self.aniKey then
    GetInst("MiniUIScheduler"):unreg(self.aniKey)
    self.aniKey = nil
  end
end
