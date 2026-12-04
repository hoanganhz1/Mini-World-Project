local myglobal = _G.mnw_my_global
if not myglobal then
  GameUI:LoadXMLFile("ui/mobile/mvc/homeland/global/global.xml")
  myglobal = _G.mnw_my_global
end
local MiniUIItemRepairMain = Class("MiniUIItemRepairMain", ClassList.MiniUICommonNodeClass)

function MiniUIItemRepairMain:onLoad()
  self.super.onLoad(self)
end

function MiniUIItemRepairMain:init(param)
  self:initData()
  self:initView()
  self:register()
  self:RefreshViewWhenRepairItemChange()
end

function MiniUIItemRepairMain:onShow()
  self.super.onShow(self)
  self:RefreshViewWhenRepairItemChange()
end

function MiniUIItemRepairMain:onHide()
  self:unRegister()
  self.super.onHide(self)
end

function MiniUIItemRepairMain:onRemove()
  self:unRegister()
  self.super.onRemove(self)
end

function MiniUIItemRepairMain:register()
  GetInst("MiniUIEventDispatcher"):addGameEventListener(self.rootNode, "GE_BACKPACK_CHANGE", myglobal.interface:handler(self, self.onGameEvent))
  GetInst("MiniUIEventDispatcher"):addGameEventListener(self.rootNode, "GE_REPAIR_RESULT", myglobal.interface:handler(self, self.onGameEvent))
  self.backPackChange = SubscribeGameEvent(nil, GameEventType.BackPackChange, function(context)
    NewEventBridgeOldEvent(GameEventType.BackPackChange, context)
    arg1 = GameEventType.BackPackChange
    self:onGameEvent(arg1)
  end)
  self.repairResult = SubscribeGameEvent(nil, GameEventType.RepairResult, function(context)
    NewEventBridgeOldEvent(GameEventType.RepairResult, context)
    arg1 = GameEventType.RepairResult
    self:onGameEvent(arg1)
  end)
  myglobal.interface:addComponentTouch(self.view.rightPanel.item1.iconItem, myglobal.interface:handler(self, self.RepairItemOnClick), myglobal.interface:handler(self, self.RepairItemRollOverEvent), myglobal.interface:handler(self, self.RepairItemRollOutEvent))
  myglobal.interface:addComponentTouch(self.view.rightPanel.item2.iconItem, myglobal.interface:handler(self, self.RepairMaterialsItemOnClick), myglobal.interface:handler(self, self.RepairItemRollOverEvent), myglobal.interface:handler(self, self.RepairItemRollOutEvent))
  myglobal.interface:addComponentTouch(self.view.rightPanel.item3.iconItem, nil, myglobal.interface:handler(self, self.RepairItemRollOverEvent), myglobal.interface:handler(self, self.RepairItemRollOutEvent))
  local key = -1
  key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.repairBtn.btn, UIEventType_Click, myglobal.interface:handler(self, self.RepairBtnOnClick))
  self.listenerkeyObjList[key] = self.view.repairBtn.btn
  key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.listProps, UIEventType_ClickItem, myglobal.interface:handler(self, self.RenderRepairPropListItemOnClick))
  self.listenerkeyObjList[key] = self.view.listProps
  key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.listMaterials, UIEventType_ClickItem, myglobal.interface:handler(self, self.RenderRepairMaterialsListItemOnClick))
  self.listenerkeyObjList[key] = self.view.listMaterials
  GetInst("MiniUIComponents"):setCallback(self.view.listProps, "GList.itemRenderer", myglobal.interface:handler(self, self.RenderRepairPropListItem))
  GetInst("MiniUIComponents"):setCallback(self.view.listMaterials, "GList.itemRenderer", myglobal.interface:handler(self, self.RenderRepairMaterialsListItem))
end

function MiniUIItemRepairMain:unRegister()
  GetInst("MiniUIEventDispatcher"):removeGameEventListener(self.rootNode, "GE_BACKPACK_CHANGE")
  GetInst("MiniUIEventDispatcher"):removeGameEventListener(self.rootNode, "GE_REPAIR_RESULT")
  UnsubscribeGameEvent(nil, GameEventType.BackPackChange, self.backPackChange)
  UnsubscribeGameEvent(nil, GameEventType.RepairResult, self.repairResult)
  for key, obj in pairs(self.listenerkeyObjList) do
    if obj and key ~= -1 then
      GetInst("MiniUIEventDispatcher"):removeEventListener(obj, key)
    end
  end
  GetInst("MiniUIComponents"):clearCallback(self.view.listProps, "GList.itemRenderer", nil)
  GetInst("MiniUIComponents"):clearCallback(self.view.listMaterials, "GList.itemRenderer", nil)
end

function MiniUIItemRepairMain:onGameEvent(eventName)
  myglobal.interface:my_print("MiniUIItemRepairMain:onGameEvent:" .. tostring(eventName))
  if eventName == "GE_BACKPACK_CHANGE" then
    self:handleGameEventBackpackChange()
  elseif eventName == "GE_REPAIR_RESULT" then
    self:handleGameEventRepairResult()
  end
end

function MiniUIItemRepairMain:handleGameEventBackpackChange()
  local ComposeMain = GetInst("MiniUIManager"):GetUI("MiniUIComposeMain")
  if not ComposeMain or not ComposeMain.rootNode then
    return
  end
  if ComposeMain:getCurrentShowPageIndex() ~= 2 then
    return
  end
  local ge = GameEventQue:getCurEvent()
  local grid_index = ge.body.backpack.grid_index
  if grid_index >= BACKPACK_START_INDEX and grid_index < BACKPACK_START_INDEX + 1008 then
    self:RefreshViewWhenRepairItemChange()
  end
end

function MiniUIItemRepairMain:handleGameEventRepairResult()
  local ge = GameEventQue:getCurEvent()
  local grid_index = ge.body.repairresult.gridindex
  local itemDef = ItemDefCsv:get(ClientBackpack:getGridItem(grid_index))
  if itemDef ~= nil then
    ShowGameTips(GetS(552, itemDef.Name), 3)
  end
  self:setCurMaterialGridIdx(-1)
  self:setCurRepairGridIdx(-1)
  self:RefreshViewWhenRepairItemChange()
end

function MiniUIItemRepairMain:initView()
  self.view = {}
  self.view.textSelectItemTitle = myglobal.interface:getChild(self.rootNode, "contentArea_left1.title")
  self.view.textSelectItemTitle:setText(GetS(3046))
  self.view.textSelectMaterialsTitle = myglobal.interface:getChild(self.rootNode, "contentArea_left2.title")
  self.view.textSelectMaterialsTitle:setText(GetS(3030))
  self.view.textRightTitle = myglobal.interface:getChild(self.rootNode, "contentArea_right.title")
  self.view.textRightTitle:setText("")
  self.view.rightPanel = {}
  self.view.rightPanel.item1 = {}
  self.view.rightPanel.item1.iconItem = myglobal.interface:getChild(self.rootNode, "icon1")
  self.view.rightPanel.item1.attrName = myglobal.interface:getChild(self.rootNode, "text_attrname")
  self.view.rightPanel.item1.attr1 = myglobal.interface:getChild(self.rootNode, "text_attr1")
  self.view.rightPanel.item1.itemtitle1 = myglobal.interface:getChild(self.rootNode, "text_itemtitle1")
  self.view.rightPanel.item1.num = myglobal.interface:getChild(self.rootNode, "icon1.text")
  self.view.rightPanel.item1.effect = myglobal.interface:getChild(self.rootNode, "icon1.loader_effect")
  self.view.rightPanel.item1.effect:setIcon("ui/mobile/effect/juese_gezi05.png")
  self.view.rightPanel.item1.icon = myglobal.interface:getChild(self.rootNode, "icon1.loader_icon")
  self.view.rightPanel.item1.progressbar = myglobal.interface:getChild(self.rootNode, "icon1.Progbar")
  self.view.rightPanel.item1.imgSelect = myglobal.interface:getChild(self.rootNode, "icon1.img_cover")
  self.view.rightPanel.item1.attrName:setText(GetS(557))
  self.view.rightPanel.item1.itemtitle1:setText("")
  self.view.rightPanel.item2 = {}
  self.view.rightPanel.item2.iconItem = myglobal.interface:getChild(self.rootNode, "icon2")
  self.view.rightPanel.item2.attrName = myglobal.interface:getChild(self.rootNode, "text_itemtitle2")
  self.view.rightPanel.item2.num = myglobal.interface:getChild(self.rootNode, "icon2.text")
  self.view.rightPanel.item2.count = myglobal.interface:getChild(self.rootNode, "icon2.text_count")
  self.view.rightPanel.item2.icon = myglobal.interface:getChild(self.rootNode, "icon2.icon")
  self.view.rightPanel.item2.progressbar = myglobal.interface:getChild(self.rootNode, "icon2.Progbar")
  self.view.rightPanel.item2.imgSelect = myglobal.interface:getChild(self.rootNode, "icon2.img_cover")
  self.view.rightPanel.item2.imgMask = myglobal.interface:getChild(self.rootNode, "icon2.mask")
  self.view.rightPanel.item2.imgMask:setVisible(false)
  self.view.rightPanel.item3 = {}
  self.view.rightPanel.item3.iconItem = myglobal.interface:getChild(self.rootNode, "icon3")
  self.view.rightPanel.item3.attrName = myglobal.interface:getChild(self.rootNode, "text_attrname3")
  self.view.rightPanel.item3.attr1 = myglobal.interface:getChild(self.rootNode, "text_attr3")
  self.view.rightPanel.item3.num = myglobal.interface:getChild(self.rootNode, "icon3.text")
  self.view.rightPanel.item3.effect = myglobal.interface:getChild(self.rootNode, "icon3.loader_effect")
  self.view.rightPanel.item3.effect:setIcon("ui/mobile/effect/juese_gezi05.png")
  self.view.rightPanel.item3.icon = myglobal.interface:getChild(self.rootNode, "icon3.loader_icon")
  self.view.rightPanel.item3.progressbar = myglobal.interface:getChild(self.rootNode, "icon3.Progbar")
  self.view.rightPanel.item3.imgSelect = myglobal.interface:getChild(self.rootNode, "icon3.img_cover")
  self.view.rightPanel.item3.attrName:setText(GetS(557))
  self.view.rightPanel.item3.imgMask = self.view.rightPanel.item3.iconItem:getController("isDone")
  self.view.rightPanel.item3.imgMask:setSelectedIndex(0)
  self.view.repairBtn = {}
  self.view.repairBtn.btn = myglobal.interface:getChild(self.rootNode, "btn_main")
  self.view.repairBtn.btn:setTitle(GetS(3085))
  self.view.repairBtn.num = myglobal.interface:getChild(self.rootNode, "btn_main.num")
  self:initListView()
end

function MiniUIItemRepairMain:initData()
  self.data = {}
  self.data.curRepairGridIdx = -1
  self.data.curMaterialsGridIdx = -1
  self.listenerkeyObjList = {}
end

function MiniUIItemRepairMain:initListView()
  local listNode = myglobal.interface:getChild(self.rootNode, "list_props")
  self.view.listProps = tolua.cast(listNode, "miniui.GList")
  self.view.listProps:setNumItems(0)
  local listMaterialsNode = myglobal.interface:getChild(self.rootNode, "list_materials_3")
  self.view.listMaterials = tolua.cast(listMaterialsNode, "miniui.GList")
  self.view.listMaterials:setNumItems(0)
end

function MiniUIItemRepairMain:RefreshViewWhenRepairItemChange()
  self:RepairItemRollOutEvent(nil, nil)
  self:RefreshWillRepairItems()
  self:RefreshSelectMaterials()
  self:RefreshRightRepairView()
end

function MiniUIItemRepairMain:RefreshViewWhenRepairMaterialsChange()
  self:RepairItemRollOutEvent(nil, nil)
  self:RefreshSelectMaterials()
  self.view.rightPanel.item3.imgMask:setSelectedIndex(0)
  self:RefreshRightRepairView()
end

function MiniUIItemRepairMain:RefreshWillRepairItems()
  self.view.listProps:setNumItems(#self:getWillRepairItemsData())
  self.view.listProps:setSelectedIndex(0)
end

function MiniUIItemRepairMain:RefreshSelectMaterials()
  self.view.listMaterials:setNumItems(#self:getCurRepairMaterialsData())
  self.view.listMaterials:setSelectedIndex(0)
end

function MiniUIItemRepairMain:RefreshRightRepairView()
  local function funcReset(item)
    if item.iconItem then
      item.iconItem:setCustomData({grid_index = -1})
    end
    if item.attr1 then
      item.attr1:setText("")
    end
    if item.num then
      item.num:setText("")
    end
    if item.count then
      item.count:setText("")
    end
    if item.icon then
      item.icon:setVisible(false)
    end
    if item.effect then
      item.effect:setVisible(false)
    end
    if item.progressbar then
      item.progressbar:setVisible(false)
    end
    if item.imgSelect then
      item.imgSelect:setVisible(false)
    end
  end
  
  funcReset(self.view.rightPanel.item1)
  self.view.rightPanel.item1.attrName:setText("")
  funcReset(self.view.rightPanel.item2)
  self.view.rightPanel.item2.attrName:setText(GetS(4565))
  funcReset(self.view.rightPanel.item3)
  self.view.rightPanel.item3.attrName:setText("")
  local isHadMaterial = self.data.curMaterialsGridIdx and self.data.curMaterialsGridIdx >= 0
  if self.data.curRepairGridIdx and 0 <= self.data.curRepairGridIdx then
    local itemId = ClientBackpack:getGridItem(self.data.curRepairGridIdx)
    if itemId and 0 < itemId then
      self.view.rightPanel.item1.icon:setVisible(true)
      self.view.rightPanel.item1.icon:setTexture(self:getIconTexture(itemId))
      self.view.rightPanel.item1.attrName:setText(GetS(4414))
      self.view.rightPanel.item1.iconItem:setCustomData({
        grid_index = self.data.curRepairGridIdx
      })
      if isHadMaterial then
        self.view.rightPanel.item3.icon:setVisible(true)
        self.view.rightPanel.item3.icon:setTexture(self:getIconTexture(itemId))
        self.view.rightPanel.item3.attrName:setText(GetS(4414))
      end
      local toolDef = ToolDefCsv:get(itemId)
      if toolDef then
        local curDur = ClientBackpack:getGridDuration(self.data.curRepairGridIdx) or 0
        local totalDur = ClientBackpack:getGridMaxDuration(self.data.curRepairGridIdx) or 0
        local attr1Str = "#c009000"
        self.view.rightPanel.item1.attr1:setUBBEnabled(true)
        if curDur > totalDur * 0.8 then
          attr1Str = "#c009000"
          self.view.rightPanel.item1.progressbar:getController("TpDegree"):setSelectedIndex(0)
        elseif curDur > totalDur * 0.6 then
          attr1Str = "#c014801"
          self.view.rightPanel.item1.progressbar:getController("TpDegree"):setSelectedIndex(1)
        elseif curDur > totalDur * 0.4 then
          attr1Str = "#c804800"
          self.view.rightPanel.item1.progressbar:getController("TpDegree"):setSelectedIndex(2)
        elseif curDur > totalDur * 0.2 then
          attr1Str = "#cff9000"
          self.view.rightPanel.item1.progressbar:getController("TpDegree"):setSelectedIndex(3)
        else
          attr1Str = "#cff0000"
          self.view.rightPanel.item1.progressbar:getController("TpDegree"):setSelectedIndex(4)
        end
        attr1Str = attr1Str .. tostring(curDur) .. "#n/" .. tostring(totalDur)
        self.view.rightPanel.item1.attr1:setText(GenerateUBBStr(attr1Str))
        self.view.rightPanel.item1.progressbar:setVisible(true)
        self.view.rightPanel.item1.progressbar:setValue(curDur)
        self.view.rightPanel.item1.progressbar:setMax(totalDur)
        if isHadMaterial then
          local _, num, _ = self:getRepairMaterialNums(self.data.curMaterialsGridIdx)
          local repairValue = curDur + num
          if totalDur < repairValue then
            repairValue = totalDur
          end
          self.view.rightPanel.item3.iconItem:setCustomData({
            grid_index = self.data.curRepairGridIdx
          })
          self.view.rightPanel.item3.progressbar:setVisible(true)
          self.view.rightPanel.item3.progressbar:setValue(repairValue)
          self.view.rightPanel.item3.progressbar:setMax(totalDur)
          local attr3Str = "#c009000"
          self.view.rightPanel.item3.attr1:setUBBEnabled(true)
          if repairValue > totalDur * 0.8 then
            attr3Str = "#c009000"
            self.view.rightPanel.item3.progressbar:getController("TpDegree"):setSelectedIndex(0)
          elseif repairValue > totalDur * 0.6 then
            attr3Str = "#c009000"
            self.view.rightPanel.item3.progressbar:getController("TpDegree"):setSelectedIndex(1)
          elseif repairValue > totalDur * 0.4 then
            attr3Str = "#c009000"
            self.view.rightPanel.item3.progressbar:getController("TpDegree"):setSelectedIndex(2)
          elseif repairValue > totalDur * 0.2 then
            attr3Str = "#c009000"
            self.view.rightPanel.item3.progressbar:getController("TpDegree"):setSelectedIndex(3)
          else
            attr3Str = "#c009000"
            self.view.rightPanel.item3.progressbar:getController("TpDegree"):setSelectedIndex(4)
          end
          attr3Str = attr3Str .. tostring(repairValue) .. "#n/" .. tostring(totalDur)
          self.view.rightPanel.item3.attr1:setText(GenerateUBBStr(attr3Str))
          self.view.rightPanel.item3.imgMask:setSelectedIndex(1)
        end
      end
    end
  end
  if isHadMaterial then
    local itemId = ClientBackpack:getGridItem(self.data.curMaterialsGridIdx)
    if itemId and 0 < itemId then
      self.view.rightPanel.item2.iconItem:setCustomData({
        grid_index = self.data.curMaterialsGridIdx
      })
      self.view.rightPanel.item2.icon:setVisible(true)
      self.view.rightPanel.item2.icon:setTexture(self:getIconTexture(itemId))
      local itemDef = self:getitemdef(itemId)
      if itemDef then
        self.view.rightPanel.item2.attrName:setText(itemDef.Name)
      end
      local materialNum = ClientBackpack:getItemCountInNormalPack(itemId)
      self.view.rightPanel.item2.num:setText(tostring(materialNum))
      local material_grid_index = self:getGridIndex(itemId)
      local need_num = self:getRepairMaterialNums(material_grid_index)
      self.view.rightPanel.item2.count:setText("/" .. need_num)
    end
  end
  local costStar = self:getCurCostStarNum()
  self.view.repairBtn.num:setVisible(true)
  if 0 < costStar then
    self.view.repairBtn.num:setText("x" .. costStar)
  else
    local numRed = "#cff0000" .. "x1#n"
    self.view.repairBtn.num:setUBBEnabled(true)
    self.view.repairBtn.num:setText(GenerateUBBStr(numRed))
  end
end

function MiniUIItemRepairMain:getWillRepairItemsData()
  local t_waitRepairItem = {}
  
  local function funcCanAdd(curIdx, list, grid_index)
    if curIdx == -1 or grid_index ~= curIdx then
      table.insert(list, grid_index)
    end
  end
  
  for i = 1, BACK_PACK_GRID_MAX do
    local grid_index = BACKPACK_START_INDEX + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    local durable = ClientBackpack:getGridDuration(grid_index)
    local toolDef = ToolDefCsv:get(itemId)
    if toolDef ~= nil and itemId ~= 1000 and durable < ClientBackpack:getGridMaxDuration(grid_index) and itemId ~= 12580 then
      funcCanAdd(self.data.curRepairGridIdx, t_waitRepairItem, grid_index)
    end
  end
  for i = 1, MAX_SHORTCUT do
    local grid_index = ClientBackpack:getShortcutStartIndex() + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    local durable = ClientBackpack:getGridDuration(grid_index)
    local toolDef = ToolDefCsv:get(itemId)
    if toolDef ~= nil and durable < ClientBackpack:getGridMaxDuration(grid_index) and itemId ~= 12580 then
      funcCanAdd(self.data.curRepairGridIdx, t_waitRepairItem, grid_index)
    end
  end
  return t_waitRepairItem
end

function MiniUIItemRepairMain:getCurRepairMaterialsData()
  local meterialsData = {}
  if not self.data.curRepairGridIdx or self.data.curRepairGridIdx < 0 then
    return meterialsData
  end
  local itemId = ClientBackpack:getGridItem(self.data.curRepairGridIdx)
  if not itemId or itemId < 1 then
    return meterialsData
  end
  local toolDef = ToolDefCsv:get(itemId)
  local meterialsData = {}
  if toolDef ~= nil then
    local list1, list2 = {}, {}
    for j = 1, 6 do
      local repairId = toolDef.RepairId[j - 1]
      if repairId and 0 < repairId then
        local grid_index = self:getGridIndex(repairId)
        if grid_index and 0 <= grid_index then
          table.insert(list1, repairId)
        else
          table.insert(list2, repairId)
        end
      end
    end
    for _, value in ipairs(list1) do
      table.insert(meterialsData, value)
    end
    for _, value in ipairs(list2) do
      table.insert(meterialsData, value)
    end
  end
  return meterialsData
end

function MiniUIItemRepairMain:RenderRepairPropListItem(comp, index, obj)
  local datas = self:getWillRepairItemsData() or {}
  self:refreshRepairItem({
    grid_index = datas[index + 1],
    num = 1
  }, obj)
end

function MiniUIItemRepairMain:RenderRepairPropListItemOnClick(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GObject")
  if item then
    local customData = item:getCustomData()
    if customData and customData.grid_index then
      self:setCurRepairGridIdx(customData.grid_index)
      self.data.curMaterialsGridIdx = -1
      self:RefreshViewWhenRepairItemChange()
    end
  end
end

function MiniUIItemRepairMain:RenderRepairMaterialsListItem(comp, index, obj)
  local datas = self:getCurRepairMaterialsData() or {}
  local itemId = datas[index + 1]
  local grid_index = self:getGridIndex(itemId)
  local item = {}
  item.item_id = itemId
  item.num = ClientBackpack:getItemCountInNormalPack(itemId)
  item.need_num = self:getRepairMaterialNums(grid_index)
  self:refreshMaterialItem(item, obj)
end

function MiniUIItemRepairMain:RenderRepairMaterialsListItemOnClick(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GObject")
  if item then
    local customData = item:getCustomData()
    if customData and customData.item_id and customData.num and customData.need_num and customData.num >= customData.need_num then
      local grid_index = self:getGridIndex(customData.item_id)
      self:setCurMaterialGridIdx(grid_index)
      self:RefreshViewWhenRepairMaterialsChange()
    end
  end
end

function MiniUIItemRepairMain:RepairItemOnClick()
  self:setCurRepairGridIdx(-1)
  self:setCurMaterialGridIdx(-1)
  self:RefreshViewWhenRepairItemChange()
end

function MiniUIItemRepairMain:RepairMaterialsItemOnClick()
  self:setCurMaterialGridIdx(-1)
  self:RefreshViewWhenRepairMaterialsChange()
end

function MiniUIItemRepairMain:RepairBtnOnClick()
  local starNum = math.floor(MainPlayerAttrib:getExp() / EXP_STAR_RATIO)
  local cost = self:getCurCostStarNum()
  local curMaterialGridIdx = self:getCurMaterialGridIdx()
  local curRepairGridIdx = self:getCurRepairGridIdx()
  if not curRepairGridIdx or curRepairGridIdx == -1 then
    ShowGameTips(GetS(553), 3)
  elseif not curMaterialGridIdx or curMaterialGridIdx == -1 then
    ShowGameTips(GetS(554), 3)
  elseif starNum < cost then
    ShowGameTips(GetS(555), 3)
  else
    local stuffId = ClientBackpack:getGridItem(curMaterialGridIdx)
    local useNum = self:getRepairMaterialNums(curMaterialGridIdx)
    CurMainPlayer:repair(curRepairGridIdx, stuffId, useNum)
  end
end

function MiniUIItemRepairMain:getCurRepairGridIdx()
  return self.data.curRepairGridIdx
end

function MiniUIItemRepairMain:setCurRepairGridIdx(grid_idx)
  if grid_idx then
    self.data.curRepairGridIdx = grid_idx
  end
end

function MiniUIItemRepairMain:getCurMaterialGridIdx()
  return self.data.curMaterialsGridIdx
end

function MiniUIItemRepairMain:setCurMaterialGridIdx(grid_idx)
  if grid_idx then
    self.data.curMaterialsGridIdx = grid_idx
  end
end

function MiniUIItemRepairMain:getRepairMaterialNums(materialsGridIdx)
  local itemId = 0
  if materialsGridIdx and 0 <= materialsGridIdx then
    itemId = ClientBackpack:getGridItem(materialsGridIdx)
  end
  local toolDef = ToolDefCsv:get(ClientBackpack:getGridItem(self.data.curRepairGridIdx))
  local needNum, repairAmount, offsetNum = 0, 0, 0
  if 0 < itemId and toolDef ~= nil then
    local curDur = ClientBackpack:getGridDuration(self.data.curRepairGridIdx) or 0
    local totalDur = ClientBackpack:getGridMaxDuration(self.data.curRepairGridIdx) or 0
    offsetNum = totalDur - curDur
    local num = ClientBackpack:getGridNum(materialsGridIdx)
    for i = 1, 6 do
      if itemId == toolDef.RepairId[i - 1] then
        repairAmount = toolDef.RepairAmount[i - 1]
        break
      end
    end
    if repairAmount == 0 then
      repairAmount = 1
    end
    needNum = math.ceil(offsetNum / repairAmount)
    if num < needNum then
      needNum = num
    end
    return needNum, needNum * repairAmount, offsetNum
  end
  return 0, 0, 0
end

function MiniUIItemRepairMain:getGridIndex(itemId)
  for i = 1, BACK_PACK_GRID_MAX do
    local grid_index = BACKPACK_START_INDEX + i - 1
    local gridId = ClientBackpack:getGridItem(grid_index)
    if 0 < gridId and gridId == itemId then
      return grid_index
    end
  end
  for i = 1, MAX_SHORTCUT do
    local grid_index = ClientBackpack:getShortcutStartIndex() + i - 1
    local gridId = ClientBackpack:getGridItem(grid_index)
    if 0 < gridId and gridId == itemId then
      return grid_index
    end
  end
  return -1
end

function MiniUIItemRepairMain:refreshRepairItem(t, obj)
  t = t or {}
  if not obj then
    return
  end
  local grid_index = t.grid_index
  local num = tonumber(t.num) or 0
  local needNum = tonumber(t.need_num) or 0
  local isSelect = t.isSelect
  if not grid_index then
    obj:setVisible(false)
    return
  end
  obj = tolua.cast(obj, "miniui.GComponent")
  obj:setVisible(true)
  obj:setCustomData(t)
  myglobal.interface:addComponentTouch(obj, nil, myglobal.interface:handler(self, self.RepairItemRollOverEvent), myglobal.interface:handler(self, self.RepairItemRollOutEvent))
  local itemId = ClientBackpack:getGridItem(grid_index)
  local itemIcon = tolua.cast(obj:getChild("loader_icon"), "miniui.GLoader")
  local itemEffect = obj:getChild("loader_effect")
  itemEffect:setIcon("ui/mobile/effect/juese_gezi05.png")
  local itemNum = obj:getChild("text")
  local itemProgress = tolua.cast(obj:getChild("Progbar"), "miniui.GProgressBar")
  local itemSelectedImg = obj:getChild("img_cover")
  local _ShowEffectController = obj:getController("isEnchantment")
  if IsShowRuneOrEnchantGridEffect(grid_index, itemId) then
    _ShowEffectController:setSelectedIndex(1)
  else
    _ShowEffectController:setSelectedIndex(0)
  end
  itemSelectedImg:setVisible(isSelect == true)
  itemNum:setText(1 < num and tostring(num) or "")
  itemIcon:setTexture(self:getIconTexture(itemId))
  local maxdur = ClientBackpack:getGridMaxDuration(grid_index)
  if 0 < maxdur then
    local durVal = ClientBackpack:getGridDuration(grid_index) or 0
    itemProgress:setMax(maxdur)
    itemProgress:setValue(durVal)
    if durVal > maxdur * 0.8 then
      itemProgress:getController("TpDegree"):setSelectedIndex(0)
    elseif durVal > maxdur * 0.6 then
      itemProgress:getController("TpDegree"):setSelectedIndex(1)
    elseif durVal > maxdur * 0.4 then
      itemProgress:getController("TpDegree"):setSelectedIndex(2)
    elseif durVal > maxdur * 0.2 then
      itemProgress:getController("TpDegree"):setSelectedIndex(3)
    else
      itemProgress:getController("TpDegree"):setSelectedIndex(4)
    end
  end
  itemProgress:setVisible(0 < maxdur)
end

function MiniUIItemRepairMain:refreshMaterialItem(t, obj)
  t = t or {}
  if not obj then
    return
  end
  local item_id = t.item_id
  local num = tonumber(t.num) or 0
  local needNum = tonumber(t.need_num) or 0
  local isSelect = t.isSelect
  if not item_id then
    obj:setVisible(false)
    return
  end
  obj = tolua.cast(obj, "miniui.GComponent")
  obj:setVisible(true)
  obj:setCustomData(t)
  myglobal.interface:addComponentTouch(obj, nil, myglobal.interface:handler(self, self.RepairItemRollOverEvent), myglobal.interface:handler(self, self.RepairItemRollOutEvent))
  obj = obj:getChild("item")
  local itemId = item_id
  local itemIcon = tolua.cast(obj:getChild("icon"), "miniui.GLoader")
  local itemNum = obj:getChild("text")
  local itemMask = obj:getChild("mask")
  itemNum:setText(1 < num and tostring(num) or "")
  itemIcon:setTexture(self:getIconTexture(itemId))
  itemMask:setVisible(num == 0 or num < needNum)
end

function MiniUIItemRepairMain:getIconTexture(id)
  local itemId = id
  local itemDef = ItemDefCsv:get(itemId)
  if itemDef and itemDef.Model ~= "" then
    local str = itemDef.Model
    if string.sub(str, 1, 1) == "*" then
      local numid = tonumber(string.sub(str, 2))
      if numid and 0 < numid then
        itemId = numid
      end
    end
  end
  return GetItemIconMgr():getItemIcon(itemId)
end

function MiniUIItemRepairMain:getitemdef(itemId)
  if not itemId or itemId <= 0 then
    return nil
  end
  local def = ModEditorMgr:getBlockItemDefById(itemId)
  if def == nil then
    def = ModEditorMgr:getItemDefById(itemId)
  end
  if def == nil then
    def = ItemDefCsv:get(itemId)
  end
  return def
end

function MiniUIItemRepairMain:getCurCostStarNum()
  local costNum = 0
  if self.data.curRepairGridIdx and 0 <= self.data.curRepairGridIdx and self.data.curMaterialsGridIdx and 0 <= self.data.curMaterialsGridIdx then
    local curDur = ClientBackpack:getGridDuration(self.data.curRepairGridIdx)
    local totalDur = ClientBackpack:getGridMaxDuration(self.data.curMaterialsGridIdx)
    local repiarDur, canAmount, offsetNum = self:getRepairMaterialNums(self.data.curMaterialsGridIdx)
    local toolDef = ToolDefCsv:get(ClientBackpack:getGridItem(self.data.curRepairGridIdx))
    if toolDef and repiarDur ~= 0 then
      local realDur = canAmount < offsetNum and canAmount or offsetNum
      costNum = math.floor(toolDef.RepairExp + (realDur + 99) / 100)
    end
  end
  return costNum
end

function MiniUIItemRepairMain:RepairItemRollOverEvent(obj, context)
  obj = tolua.cast(obj, "miniui.GObject")
  if not obj then
    return
  end
  local customData = obj:getCustomData()
  if customData then
    local grid_index = customData.grid_index
    local item_id = customData.item_id
    if grid_index and 0 <= grid_index then
      self.idTmp = ClientBackpack:getGridItem(grid_index)
      self.TimeId = GetInst("MiniUIScheduler"):regGloabel(function()
        if self.idTmp and self.idTmp > 0 then
          local param = {
            id = self.idTmp,
            index = grid_index,
            isOutSideCall = false,
            mousePx = 0,
            mousePy = 0
          }
          if not GetClientInfo():isPC() then
            param.isOutSideCall = true
          end
          SetNewTips(param)
        end
      end, 0.5, 0)
    elseif item_id then
      self.TimeId = GetInst("MiniUIScheduler"):regGloabel(function()
        if 0 < item_id then
          local param = {
            id = item_id,
            index = 0,
            isOutSideCall = false,
            mousePx = 0,
            mousePy = 0
          }
          if not GetClientInfo():isPC() then
            param.isOutSideCall = true
          end
          SetNewTips(param)
        end
      end, 0.5, 0)
    end
  end
end

function MiniUIItemRepairMain:RepairItemRollOutEvent(obj, context)
  if self.TimeId then
    GetInst("MiniUIScheduler"):unreg(self.TimeId)
    self.TimeId = nil
  end
  if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") and GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame").altKeyDown == false then
    GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame"):onClose()
  end
  self.idTmp = nil
end
