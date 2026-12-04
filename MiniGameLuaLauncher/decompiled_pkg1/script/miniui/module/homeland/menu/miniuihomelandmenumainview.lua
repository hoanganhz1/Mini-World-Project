local MiniUIHomelandMenuMainView = Class("MiniUIHomelandMenuMainView")

function MiniUIHomelandMenuMainView:onLoad()
  if not self.rootNode then
    return
  end
  self.mainController = self.rootNode:getController("c1")
  self.titleNode = self.rootNode:getChildByPath("frame4.title.title")
  self.closeBtn = self.rootNode:getChildByPath("frame4.title.btn")
  self.menuIcon = self.rootNode:getChildByPath("contentArea2.loader_icon")
  self.menuName = self.rootNode:getChildByPath("contentArea2.title_cookbook")
  self.menuController = self.rootNode:getChild("contentArea2"):getController("c1")
  self.islearnController = self.rootNode:getChild("contentArea2"):getController("isLearn")
  self.menuHaveCount = self.rootNode:getChildByPath("contentArea2.title_num")
  self.buyBtn = self.rootNode:getChild("btn6")
  self.buyController = self.buyBtn:getController("button")
  self.costCount = self.buyBtn:getChild("title2")
  self.costIcon = self.buyBtn:getChild("loader_icon")
  self.costController = self.buyBtn:getController("tyCoin")
  self.costTitle = self.buyBtn:getChild("title")
  self.infoIcon = self.rootNode:getChildByPath("contentArea2.cookitem.loader_icon")
  self.infoQuality = self.rootNode:getChildByPath("contentArea2.cookitem.n16")
  self.infoName = self.rootNode:getChildByPath("contentArea2.title_menuname")
  self.infoDetails = self.rootNode:getChildByPath("contentArea2.title_details")
  self.infoInfo = self.rootNode:getChildByPath("contentArea2.title_info")
  self.needMaterial = self.rootNode:getChildByPath("contentArea2.title_materials")
  self.dialogBoxText = self.rootNode:getChild("text_talkbubble")
  self.materialList = self.rootNode:getChildByPath("contentArea2.list_materials")
  self.npcIcon = tolua.cast(self.rootNode:getChildByPath("icon_head.headicon"), "miniui.GLoader")
  self.miniCoin = self.rootNode:getChildByPath("tp_currency1.icon_currency")
  self.miniCoinText = self.rootNode:getChildByPath("tp_currency1.num")
  self.miniCoinBtn = self.rootNode:getChild("tp_currency1")
  self.manorCoin = self.rootNode:getChildByPath("tp_currency2.icon_currency")
  self.manorCoinText = self.rootNode:getChildByPath("tp_currency2.num")
  self:UpdateFixedText()
  self:RegistEvent()
end

function MiniUIHomelandMenuMainView:onShow(listData)
  if listData then
    self:UpdateNpcDialog(listData)
    self:UpdateMenu(listData)
  end
end

function MiniUIHomelandMenuMainView:UpdateNpcDialog(data)
  if data then
    if data.discount_recipe_limit_num and data.discount_recipe_limit_num == 0 then
      self.dialogBoxText:setText(GetS(44006))
      self.mainController:setSelectedIndex(1)
      self.menuController:setSelectedIndex(1)
      self.buyController:setSelectedIndex(2)
    else
      self.dialogBoxText:setText(GenerateUBBStr(GetS(43025, data.Name)))
      self.mainController:setSelectedIndex(0)
      self.menuController:setSelectedIndex(0)
      self.buyController:setSelectedIndex(0)
    end
  end
end

function MiniUIHomelandMenuMainView:onHide()
end

function MiniUIHomelandMenuMainView:init(param)
end

function MiniUIHomelandMenuMainView:UpdateNpcIcon(id)
  local iconPath = "ui/roleicons/" .. id .. ".png"
  self.npcIcon:setIcon(iconPath)
end

function MiniUIHomelandMenuMainView:UpdateFixedText()
  self.manorCoin:setURL("ui://common/icon_homecoin")
  self.titleNode:setText(GetS(44001))
  self.needMaterial:setText(GetS(44004))
end

function MiniUIHomelandMenuMainView:UpdateMenu(listData)
  if listData.recipe_is_study then
    self.islearnController:setSelectedIndex(listData.recipe_is_study)
  end
  self.menuName:setText(listData.Name)
  self.menuHaveCount:setText(GetS(44003, listData.goods_num))
  self.costCount:setText(listData.CostNum)
  self.costTitle:setText(GetS(3045))
  local costTypeCfg = GetInst("HomeLandConfig").define.costTypeCfg
  if listData.CostType == costTypeCfg.MiniCoin then
    self.costController:setSelectedIndex(1)
  elseif listData.CostType == costTypeCfg.ManorCoin then
    self.costController:setSelectedIndex(3)
  elseif listData.CostType == costTypeCfg.MiniBean then
    self.costController:setSelectedIndex(2)
  end
  self.menuIcon:setTexture(MiniuiGetItemIconTexture(listData.ItemID))
  local homeitemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", listData.ItemID, true)
  if homeitemDef then
    local itemDef = ItemDefCsv:get(homeitemDef.Function1_val1)
    self.infoIcon:setTexture(MiniuiGetItemIconTexture(itemDef.ID))
    self.infoName:setText(itemDef.Name)
    if IsInHomeLandMap and IsInHomeLandMap() then
      local expeditionDesc
      if homeitemDef.Function1_ID == 20 and homeitemDef.Function1_val1 and homeitemDef.Function1_val2 then
        expeditionDesc = GetS(41695, tonumber(homeitemDef.Function1_val1), tonumber(homeitemDef.Function1_val2))
        self.infoInfo:setText(expeditionDesc)
      end
    end
    self.infoDetails:setText(itemDef.Desc)
    self.materialList:setNumItems(4)
  end
end

function MiniUIHomelandMenuMainView:RegistEvent()
end

function MiniUIHomelandMenuMainView:ShowMiniCoinAnim()
  if self.root:IsShown() then
    local lastNum = tonumber(self.miniCoinText:GetText())
    local curNum = AccountManager:getAccountData():getMiniCoin()
    if lastNum < curNum then
    end
  end
end

function MiniUIHomelandMenuMainView:SetMiniCoinText(coinNum)
  self.miniCoinText:setText(coinNum)
end

function MiniUIHomelandMenuMainView:ShowManorCoinAnim()
end

function MiniUIHomelandMenuMainView:SetManorCoinText(manorCoinNum)
  self.manorCoinText:setText(manorCoinNum)
end

function MiniUIHomelandMenuMainView:renderMaterialListItem(comp, idx, obj, producerDef)
  local IDKey = "Material" .. idx .. "_ID"
  local numKey = "Material" .. idx .. "_NUM"
  local item = tolua.cast(obj, "miniui.GButton")
  if producerDef[IDKey] and 0 < producerDef[IDKey] and producerDef[numKey] and 0 < producerDef[numKey] then
    item:setVisible(true)
    local itemid = producerDef[IDKey]
    local neednum = producerDef[numKey]
    obj:setCustomData(itemid)
    local count = tolua.cast(item:getChild("text"), "miniui.GLabel")
    local icon = item:getChild("loader_icon")
    local bg = item:getChild("bg")
    icon:setTexture(MiniuiGetItemIconTexture(itemid))
    count:setText(neednum)
    GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_RollOver, function(obj, context)
      if obj then
        local o = context:getSender()
        if o then
          local item = tolua.cast(o, "miniui.GObject")
          local itemid = obj:getCustomData()
          SetMTipsInfo(-1, "", false, itemid)
          getglobal("TipsBkgFrame"):Hide()
          UpdateMTipsPosForMiniUINode(obj)
        end
      end
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_RollOut, function(obj, context)
      HideMTipsInfo()
    end)
  else
    item:setVisible(false)
  end
end
