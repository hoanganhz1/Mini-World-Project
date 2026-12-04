local BasicSettingItemSettingCtrl = Class("BasicSettingItemSettingCtrl", ClassList.UIBaseCtrl)

function BasicSettingItemSettingCtrl:Create(param)
  return ClassList.BasicSettingItemSettingCtrl.new(param)
end

function BasicSettingItemSettingCtrl:Init(param)
  self.define.itemType = {backpack = 0, shortcutBar = 1}
  self.define.TabsName = {
    GetS(3525),
    GetS(3526),
    GetS(3527),
    GetS(3528),
    GetS(3529)
  }
  self.define.ItemListMaxCount = 0
  self.define.BackpackItemMaxCount = 30
  self.define.ShortCutItemMaxCount = 8
  self.define.itemDef = {}
  self.define.shortcutBarList = {}
  self.define.backpackList = {}
  self.define.curItemDef = {}
  self.define.curItemID = {}
  self.define.curItemIndex = 0
  self.define.BaseSettingMgr = nil
  self.define.TeamID = -1
  self.define.updateItemDef = false
end

function BasicSettingItemSettingCtrl:Start()
  self:LoadItemDef()
  self.define.ItemListMaxCount = #self.define.itemDef[1]
end

function BasicSettingItemSettingCtrl:Refresh()
  if self.define.updateItemDef == true then
    self:LoadItemDef()
  end
  local param = self.model:GetIncomingParam()
  if param.teamID then
    self.define.TeamID = param.teamID
  end
  self.model:SetTabIndex(1)
  self.define.BaseSettingMgr = self:getBaseSettingManager()
  self:UpdateItemList()
  self.view:InitItemSettingList(param.itemType)
  self.define.curItemDef = {}
  self.define.curItemIndex = 0
  self.define.curClickItem = {}
end

function BasicSettingItemSettingCtrl:getBaseSettingManager()
  if WorldMgr then
    local BaseSettingMgr = WorldMgr:getBaseSettingManager()
    if BaseSettingMgr then
      return BaseSettingMgr
    end
  end
  return nil
end

function BasicSettingItemSettingCtrl:SetItemType(Type)
  self.model:SetItemType(Type)
end

function BasicSettingItemSettingCtrl:TabsBtnOnClick()
  local index = this:GetClientID()
  self.view:UpdateItemSettingList(index)
  self.model:SetTabIndex(index)
end

function BasicSettingItemSettingCtrl:LoadItemDef()
  self.define.itemDef = {}
  local n = ItemDefCsv:getNum()
  for i = 1, n do
    local itemDef = ItemDefCsv:get(i - 1)
    if not (itemDef and itemDef.CreateType > 0) or gIsSingleGame and 0 < itemDef.UnlockFlag then
    else
      if self.define.itemDef[itemDef.CreateType] == nil then
        self.define.itemDef[itemDef.CreateType] = {}
      end
      table.insert(self.define.itemDef[itemDef.CreateType], itemDef)
    end
  end
  for k, v in pairs(self.define.itemDef) do
    if 1 < #v then
      table.sort(v, function(a, b)
        if a.SortId == b.SortId then
          return a.ID < b.ID
        else
          return a.SortId < b.SortId
        end
      end)
    end
  end
  self:SetUpdateItemDef(false)
end

function BasicSettingItemSettingCtrl:SetUpdateItemDef(bool)
  self.define.updateItemDef = bool
end

function BasicSettingItemSettingCtrl:PickItem(id)
  if not id then
    return
  end
  local tabIndex = self.model:GetTabIndex()
  local itemDef = self.define.itemDef[tabIndex]
  if itemDef and itemDef[id] then
    local name = itemDef[id].Name
    UpdateTipsFrame(name, 0)
  end
end

function BasicSettingItemSettingCtrl:PickItem_OnMobile(id)
  if not id then
    return
  end
  local tabIndex = self.model:GetTabIndex()
  local itemDef = self.define.itemDef[tabIndex]
  local name = itemDef[id].Name
  self.define.curClickItem = itemDef[id]
  UpdateTipsFrame(name, 0)
  local checkItemDef = ItemDefCsv:get(itemDef[id].ID)
  if 0 < checkItemDef.UnlockFlag then
    local unlock, hasUnlockInfo = isItemUnlockByItemId(checkItemDef.ID)
    if not unlock then
      ShowItemUnLockTips(hasUnlockInfo)
      self.define.curClickItem = {}
      return
    end
  end
  self.view:UpdateGird_OnMobile(id)
end

function BasicSettingItemSettingCtrl:PutItem()
  local id = this:GetParentFrame():GetClientID()
  local icon = getglobal(this:GetName() .. "Icon")
  self.define.curItemIndex = id
  local parentName = this:GetParentFrame():GetName()
  local itemId = ClientBackpack:getGridItem(MOUSE_PICKITEM_INDEX)
  if self.define.curClickItem and self.define.curClickItem.ID then
    itemId = self.define.curClickItem.ID
  end
  local itemDef = ItemDefCsv:get(itemId)
  if itemId == 0 and not IsUIFrameShown(icon:GetName()) then
    return
  end
  if IsUIFrameShown(icon:GetName()) then
    if string.find(icon:GetName(), "Back") then
      self.define.curItemDef = self.define.backpackList[id]
    else
      self.define.curItemDef = self.define.shortcutBarList[id]
    end
    if itemId ~= 0 and itemId ~= self.define.curItemDef.ID then
      self.define.curItemDef = itemDef
      self.define.curItemDef.count = 1
    end
  else
    self.define.curItemDef = itemDef
    self.define.curItemDef.count = 1
  end
  local maxNum = 0
  if itemId == 0 and self.define.curItemDef.ID then
    local def = ItemDefCsv:get(self.define.curItemDef.ID)
    if def then
      maxNum = def.StackMax
    end
  else
    maxNum = itemDef.StackMax
  end
  if 1 < maxNum then
    CurMainPlayer:setItem(0, MOUSE_PICKITEM_INDEX, 0)
    self.view:UpdateSliderBar(id, parentName, self.define.curItemDef.count)
  else
    CurMainPlayer:setItem(0, MOUSE_PICKITEM_INDEX, 0)
  end
  if IsUIFrameShown("BasicSettingItemSettingItemSettingBodyBackItemsList") then
    self.define.backpackList[id] = self.define.curItemDef
    self.define.backpackList[id].count = 1
  else
    self.define.shortcutBarList[id] = self.define.curItemDef
    self.define.shortcutBarList[id].count = 1
  end
  self.view:ShowItemCancelBtn(id, self.define.curItemDef.ID, parentName)
end

function BasicSettingItemSettingCtrl:CancelBtnOnClick()
  local id = this:GetParentFrame():GetClientID()
  local parentName = this:GetParentFrame():GetName()
  if IsUIFrameShown("BasicSettingItemSettingItemSettingBodyBackItemsList") then
    self.define.backpackList[id] = nil
  else
    self.define.shortcutBarList[id] = nil
  end
  self.view:CancelItem(id, parentName)
end

function BasicSettingItemSettingCtrl:DetermineBtnOnClick()
  CurMainPlayer:setItem(0, MOUSE_PICKITEM_INDEX, 0)
  if IsUIFrameShown("BasicSettingItemSettingItemSettingBodyBackItemsList") then
    self:UpdateBackpackList()
    if IsUIFrameShown("BasicSettingPlayerAttr") then
      GetInst("UIManager"):GetCtrl("BasicSettingPlayerAttr"):UpdateBackpackItem()
    else
      GetInst("UIManager"):Close("BasicSettingItemSetting")
      UGCGetInst("GameBaseSetLoad"):NotifyGridUpdata()
      return
    end
  else
    self:UpdateShortCutList()
    if IsUIFrameShown("BasicSettingPlayerAttr") then
      GetInst("UIManager"):GetCtrl("BasicSettingPlayerAttr"):UpdateShortCutItem()
    else
      GetInst("UIManager"):Close("BasicSettingItemSetting")
      UGCGetInst("GameBaseSetLoad"):NotifyGridUpdata()
      return
    end
  end
  GetInst("UIManager"):Close("BasicSettingItemSetting")
end

function BasicSettingItemSettingCtrl:UpdateBackpackList()
  for i = 1, self.define.BackpackItemMaxCount do
    if self.define.backpackList[i] then
      local num = self.define.backpackList[i].count
      local itemid = self.define.backpackList[i].ID
      self.define.BaseSettingMgr:setPlayerBaseItem(BACKPACK_START_INDEX + i - 1, itemid, num, self.define.TeamID)
    else
      self.define.BaseSettingMgr:setPlayerBaseItem(BACKPACK_START_INDEX + i - 1, 0, 1, self.define.TeamID)
    end
  end
end

function BasicSettingItemSettingCtrl:UpdateShortCutList()
  for i = 1, self.define.ShortCutItemMaxCount do
    if self.define.shortcutBarList[i] then
      local num = self.define.shortcutBarList[i].count
      local itemid = self.define.shortcutBarList[i].ID
      self.define.BaseSettingMgr:setPlayerBaseItem(SHORTCUT_START_INDEX + i - 1, itemid, num, self.define.TeamID)
    else
      self.define.BaseSettingMgr:setPlayerBaseItem(SHORTCUT_START_INDEX + i - 1, 0, 1, self.define.TeamID)
    end
  end
end

function BasicSettingItemSettingCtrl:CloseBtnOnClick()
  CurMainPlayer:setItem(0, MOUSE_PICKITEM_INDEX, 0)
  GetInst("UIManager"):Close("BasicSettingItemSetting")
end

function BasicSettingItemSettingCtrl:SliderValueChanged()
  local curValue = this:GetValue()
  local minValue = this:GetMinValue()
  local maxValue = this:GetMaxValue()
  local ratio = (curValue - minValue) / (maxValue - minValue)
  local width = 338
  local progress = width * ratio
  local val = self.view:GetChild("Num", this)
  local pro = self.view:GetChild("Bkg1", this)
  val:SetText(curValue)
  pro:ChangeTexUVWidth(progress)
  pro:SetWidth(progress)
end

function BasicSettingItemSettingCtrl:SliderOnMouseUp()
end

function BasicSettingItemSettingCtrl:SliderLeftRightBtnClicked(isRight)
  local parentName = this:GetParentFrame():GetName()
  local bar = getglobal(parentName .. "Bar")
  local curValue = bar:GetValue()
  local minValue = bar:GetMinValue()
  local maxValue = bar:GetMaxValue()
  if isRight then
    curValue = curValue + 1
    if maxValue < curValue then
      return
    end
  else
    curValue = curValue - 1
    if minValue > curValue then
      return
    end
  end
  bar:SetValue(curValue)
end

function BasicSettingItemSettingCtrl:SliderCloseOnClick()
  local parentName = "BasicSettingItemSettingItemSettingBodyPlayerItemItem"
  local index = self.define.curItemIndex
  if IsUIFrameShown("BasicSettingItemSettingItemSettingBodyBackItemsList") then
    parentName = "BasicSettingItemSettingItemSettingBodyBackItemsListitem"
  end
  local bar = getglobal("BasicSettingItemSettingCountBar")
  local value = bar:GetValue()
  if string.find(parentName, "Back") then
    self.define.backpackList[index].count = value
  else
    self.define.shortcutBarList[index].count = value
  end
  self.view:UpdateItemCount(parentName)
end

function BasicSettingItemSettingCtrl:UpdateItemList()
  self.define.backpackList = {}
  self.define.shortcutBarList = {}
  for i = 1, self.define.BackpackItemMaxCount do
    local index = BACKPACK_START_INDEX + i - 1
    local itemDef = self.define.BaseSettingMgr:getPlayerBaseItem(index, self.define.TeamID)
    if itemDef and itemDef:getID() ~= 0 then
      local id = itemDef:getID()
      local num = itemDef:getNum()
      self.define.backpackList[i] = itemDef
      self.define.backpackList[i].ID = id
      self.define.backpackList[i].count = num
    end
  end
  for i = 1, self.define.ShortCutItemMaxCount do
    local index = SHORTCUT_START_INDEX + i - 1
    local itemDef = self.define.BaseSettingMgr:getPlayerBaseItem(index, self.define.TeamID)
    if itemDef and itemDef:getID() ~= 0 then
      local id = itemDef:getID()
      local num = itemDef:getNum()
      self.define.shortcutBarList[i] = itemDef
      self.define.shortcutBarList[i].ID = id
      self.define.shortcutBarList[i].count = num
    end
  end
  self.model:SetBackpackList(self.define.backpackList)
  self.model:SetShortBarList(self.define.shortcutBarList)
end

function BasicSettingItemSettingCtrl:OnEnterUpdateItem()
end
