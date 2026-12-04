F12_RELOAD("Pot")
local PotCtrl = Class("PotCtrl", ClassList.UIBaseCtrl)
local Cur_Product_Type = 1

function PotCtrl:Create(param)
  return ClassList.PotCtrl.new(param)
end

function PotCtrl:Init(param)
end

function PotCtrl:Start()
  local mgr = CurWorld:getContainerMgr()
  UITemplateBaseFuncMgr:registerFunc("PotCloseBtn", function()
    self:CloseBtnClicked()
  end)
  self:AddGameEvent()
  getglobal("PotArrow"):setUvType(1)
end

function PotCtrl:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.BackPackChange, function(context)
    NewEventBridgeOldEvent(GameEventType.BackPackChange, context)
    arg1 = GameEventType.BackPackChange
    self:OnEvent()
  end)
end

function PotCtrl:Refresh()
  local param = self.model:GetIncomingParam()
  local texturePath = "ui/mobile/texture2/bigtex/img_pot_stone.png"
  if param.level == 2 then
    texturePath = "ui/mobile/texture2/bigtex/img_pot_iron.png"
  end
  getglobal("PotPot"):SetTexture(texturePath)
  self.model:Refresh()
  self.view:Refresh()
  self:UpdateGridPos()
  self:UpdateType()
  self:UpdateAllGrid()
  self.reset = false
  local x, y, z = param.x, param.y, param.z
  local potContainer = CurWorld:getContainerMgr():getContainer(x, y, z)
  if potContainer then
    tolua.cast(potContainer, "WorldPot")
    self:CheckMakeBtnShow(potContainer)
  end
  if param.level == 1 then
    getglobal("PotTitleName"):SetText(GetS(2087))
  else
    getglobal("PotTitleName"):SetText(GetS(2088))
  end
end

function PotCtrl:Reset()
  self.reset = true
  self:HidePotGridBoxTex()
  CurMainPlayer:closeContainer()
  for status, tex in ipairs(self.view.fireIcons) do
    tex:Hide()
  end
end

function PotCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function PotCtrl:UpdateAllGrid()
  print("PotCtrl:UpdateAllGrid() ")
  for index, grid in ipairs(self.view.PotGrids) do
    local icon, num, durbar, lack, unlock = grid.icon, grid.num, grid.durbar, grid.lack, grid.unlock
    local gridIndex = grid.btn:GetClientID() - 1
    local id = ClientBackpack:getGridItem(gridIndex)
    UpdateCratingItemIconCount(icon, num, durbar, gridIndex, lack)
    unlock:Hide()
    local itemDef = ItemDefCsv:get(id)
    if itemDef and itemDef.UnlockFlag > 0 and not isItemUnlockByItemId(itemDef.ID) then
      icon:SetGray(true)
      lack:Hide()
      unlock:Show()
      local proBkg = getglobal(unlock:GetName() .. "ProBkg")
      local pro = getglobal(unlock:GetName() .. "Pro")
      local lock = getglobal(unlock:GetName() .. "Lock")
      local count = getglobal(unlock:GetName() .. "Count")
      local hasNum = AccountManager:getAccountData():getAccountItemNum(itemDef.InvolvedID)
      if 0 < hasNum then
        local needNum = itemDef.ChipNum
        local radio = hasNum / needNum
        if hasNum > needNum then
          radio = 1
        end
        pro:ChangeTexUVWidth(75 * radio)
        pro:SetSize(75 * radio, 18)
        lock:Hide()
        proBkg:Show()
        pro:Show()
        local text = hasNum .. "/" .. needNum
        count:SetText(text)
      else
        proBkg:Hide()
        pro:Hide()
        lock:Show()
        count:SetText("")
      end
    end
  end
  self:UpdateCraftGrid()
end

function PotCtrl:UpdateType()
  local base_index = COOKING_PRODUCT_LIST_INDEX
  local level = self.model:GetIncomingParam() and self.model:GetIncomingParam().level or 1
  ClientBackpack:updateProductContainer(base_index, level, false, 1)
  for index, grid in ipairs(self.view.PotGrids) do
    grid.btn:SetClientID(base_index + index)
  end
  ClientBackpack:updateCraftContainer(0, CRAFT_START_INDEX, -1)
end

function PotCtrl:RefreshMaterialGrid()
  local mgr = CurWorld:getContainerMgr()
  local param = self.model:GetIncomingParam()
  local x, y, z = param.x, param.y, param.z
  local potContainer = mgr:getContainer(x, y, z)
  if not potContainer then
    return
  end
  tolua.cast(potContainer, "WorldPot")
  if potContainer:ContainerHaveItem() or potContainer:IsMaking() then
    for index, grid in ipairs(self.view.materialGrids) do
      local gridIndex = POT_START_INDEX + index - 1
      UpdateCratingItemIconCount(grid.icon, grid.num, grid.durbar, gridIndex, grid.lack, grid.name, grid.desc)
    end
    local grid_index = POT_START_INDEX + 9
    local id = ClientBackpack:getGridItem(grid_index)
    UpdateCratingItemIconCount(self.view.makeResultGrid.icon, self.view.makeResultGrid.num, self.view.makeResultGrid.durbar, grid_index, self.view.makeResultGrid.lack, self.view.makeResultGrid.name, self.view.makeResultGrid.desc)
    if potContainer:IsMaking() then
      self.view.makeResultGrid.durbar:Show()
      self.view.makeResultGrid.durBkg:Show()
    end
    local itemNum = ClientBackpack:getGridNum(grid_index)
    self.view.makeResultGrid.icon:SetGray(itemNum == 0)
    return
  end
  for index, grid in ipairs(self.view.materialGrids) do
    local gridIndex = CRAFT_START_INDEX + index - 1
    UpdateCratingItemIconCount(grid.icon, grid.num, grid.durbar, gridIndex, grid.lack, grid.name, grid.desc)
  end
  local grid_index = CRAFT_START_INDEX + CRAFT_GRID_MAX - 1
  local id = ClientBackpack:getGridItem(grid_index)
  UpdateCratingItemIconCount(self.view.makeResultGrid.icon, self.view.makeResultGrid.num, self.view.makeResultGrid.durbar, grid_index, self.view.makeResultGrid.lack, self.view.makeResultGrid.name, self.view.makeResultGrid.desc)
  self.view.makeResultGrid.icon:SetGray(true)
  self.view.makeResultGrid.num:SetText("0")
end

function PotCtrl:HidePotGridBoxTex()
  for index, grid in ipairs(self.view.PotGrids) do
    grid.boxTex:Hide()
  end
end

function PotCtrl:OnMakeBtnClick()
  if not self.model.selectCraftIndex then
    return
  end
  local mgr = CurWorld:getContainerMgr()
  local param = self.model:GetIncomingParam()
  local x, y, z = param.x, param.y, param.z
  local potContainer = CurWorld:getContainerMgr():getContainer(x, y, z)
  if not potContainer then
    return
  end
  tolua.cast(potContainer, "WorldPot")
  if potContainer:IsMaking() then
    return
  end
  local craftingId = ClientBackpack:getGridSortId(self.model.selectCraftIndex)
  if craftingId == 0 then
    return
  end
  potContainer:StartMakeProduct(CurMainPlayer, craftingId, self:GetMakeNum())
  self.view.makeResultGrid.durBkg:SetWidth(73)
  self.view.makeResultGrid.durBkg:Show()
  self:CheckMakeBtnShow(potContainer)
end

function PotCtrl:OnEvent()
  local ge = GameEventQue:getCurEvent()
  local index = ge.body.backpack.grid_index
  if self.reset then
    return
  end
  if arg1 == "GE_BACKPACK_CHANGE" then
    local level = self.model:GetIncomingParam() and self.model:GetIncomingParam().level or 1
    ClientBackpack:updateProductContainer(COOKING_PRODUCT_LIST_INDEX, level, false, 1)
    self:UpdateAllGrid()
  end
end

function PotCtrl:CheckEnoughItem()
  for i = 1, 5 do
    local grid_index = CRAFT_START_INDEX + i - 1
    if ClientBackpack:getGridEnough(grid_index) == -1 then
      local name = ClientBackpack:getGridItemName(grid_index)
      return false, name
    end
  end
  return true
end

function PotCtrl:OnDecreaseNum()
  local potContainer = self:GetContainer()
  tolua.cast(potContainer, "WorldPot")
  if not self.model.selectCraftIndex or potContainer:IsMaking() then
    return
  end
  if self.model.makeNum > 1 then
    self.model.makeNum = self.model.makeNum - 1
  end
  self:SetMakeNum(self.model.makeNum)
  self.view.makeResultNum:SetText(tostring(self.model.makeNum))
  self:UpdateCraftGrid()
end

function PotCtrl:OnIncreaseNum()
  local potContainer = self:GetContainer()
  tolua.cast(potContainer, "WorldPot")
  if not self.model.selectCraftIndex or potContainer:IsMaking() then
    return
  end
  local craftingId = ClientBackpack:getGridSortId(self.model.selectCraftIndex)
  local num = CraftHelper:GetPlayerCanCraftNum(CurMainPlayer, craftingId)
  if num == 0 then
    num = 1
  end
  self.model.makeNum = self.model.makeNum + 1
  if num < self.model.makeNum then
    self.model.makeNum = num
  end
  self:SetMakeNum(self.model.makeNum)
  self:UpdateCraftGrid()
end

function PotCtrl:GetMakeNum()
  return self.model.makeNum
end

function PotCtrl:GetContainer()
  local mgr = CurWorld:getContainerMgr()
  local param = self.model:GetIncomingParam()
  local x, y, z = param.x, param.y, param.z
  local potContainer = CurWorld:getContainerMgr():getContainer(x, y, z)
  if not potContainer then
    return nil
  end
  return potContainer
end

function PotCtrl:SetSelectCraftID(id)
  local potContainer = self:GetContainer()
  if not potContainer then
    return
  end
  tolua.cast(potContainer, "WorldPot")
  if self.model.selectCraftIndex ~= id then
    for i = 0, 9 do
      potContainer:TakeGridData(CurMainPlayer, POT_START_INDEX + i)
    end
  end
  self.model.selectCraftIndex = id
  if potContainer:IsMaking() then
    return
  end
  local craftingId = ClientBackpack:getGridSortId(self.model.selectCraftIndex)
  local num = 1
  self:SetMakeNum(1)
  self.view:UpdateEditNum(self.model.makeNum)
end

function PotCtrl:UpdateCraftGrid()
  if not self.model.selectCraftIndex then
    ClientBackpack:updateCraftContainer(0, CRAFT_START_INDEX, -1)
  else
    local craftingId = ClientBackpack:getGridSortId(self.model.selectCraftIndex)
    if normalProductSortId and craftingId == normalProductSortId then
      local num = ClientBackpack:updateCraftContainer(craftingId, CRAFT_START_INDEX, ClientBackpack:getGridEnough(self.model.selectCraftIndex), self.model.makeNum)
    else
      ClientBackpack:updateCraftContainer(0, CRAFT_START_INDEX, -1)
    end
  end
  self:RefreshMaterialGrid()
end

function PotCtrl:OnMakeResultGridClick()
  local potContainer = self:GetContainer()
  if not potContainer then
    return
  end
  tolua.cast(potContainer, "WorldPot")
  local itemId = ClientBackpack:getGridItem(POT_START_INDEX + 9)
  local num = ClientBackpack:getGridNum(POT_START_INDEX + 9)
  CurMainPlayer:addAchievement(1, ACHIEVEMENT_CRAFTITEM, itemId, num)
  potContainer:TakeGridData(CurMainPlayer, POT_START_INDEX + 9)
  ClientBackpack:updateCraftContainer(0, CRAFT_START_INDEX, -1)
end

function PotCtrl:UpdateGridPos()
  local level = self.model:GetIncomingParam() and self.model:GetIncomingParam().level or 1
  for index, grid in ipairs(self.view.materialGrids) do
    if level == 1 then
      if 3 < index then
        grid.btn:Hide()
      end
      grid.btn:SetPoint("topleft", "PotRightBkg", "topleft", (index - 1) * 175 + 60, 57)
    else
      if 3 < index then
        grid.btn:Show()
      end
      grid.btn:SetPoint("topleft", "PotRightBkg", "topleft", (index - 1) * 98 + 39, 57)
    end
  end
end

function PotCtrl:OnMaterialGridClick()
  local potContainer = self:GetContainer()
  if not potContainer then
    return
  end
  tolua.cast(potContainer, "WorldPot")
  if potContainer:IsMaking() then
    return
  end
  potContainer:TakeGridData(CurMainPlayer, this:GetClientID())
end

function PotCtrl:CheckMakeBtnShow(container)
  if container:IsMaking() then
    self.view.makeBtn:Hide()
    self.view.cancelMakeBtn:Show()
  else
    self.view.makeBtn:Show()
    self.view.cancelMakeBtn:Hide()
  end
end

function PotCtrl:OnCancelMakeBtnClick()
  local potContainer = self:GetContainer()
  if not potContainer then
    return
  end
  tolua.cast(potContainer, "WorldPot")
  potContainer:CancelMake(CurMainPlayer)
  self:CheckMakeBtnShow(potContainer)
  for i = 0, 9 do
    potContainer:TakeGridData(CurMainPlayer, POT_START_INDEX + i)
  end
end

function PotCtrl:CanChangeCraftIndex(index)
  if index == self.model.selectCraftIndex then
    return true
  end
  local potContainer = self:GetContainer()
  if not potContainer then
    return false
  end
  tolua.cast(potContainer, "WorldPot")
  if potContainer:IsMaking() then
    ShowGameTips(GetS(2089))
    return false
  end
  return true
end

function PotCtrl:Edit_OnFocusLost()
  local potContainer = self:GetContainer()
  tolua.cast(potContainer, "WorldPot")
  if potContainer:IsMaking() then
    return
  end
  local nowNum = self.view:GetEditNum()
  self:SetMakeNum(nowNum)
end

function PotCtrl:SetMakeNum(num)
  self.model.makeNum = num
  self.view:UpdateEditNum(self.model.makeNum)
  if not self.model.selectCraftIndex then
    return
  end
  self:UpdateCraftGrid()
  local craftingId = ClientBackpack:getGridSortId(self.model.selectCraftIndex)
  local crafDef = DefMgr:getCraftingDef(craftingId, false, false)
  if crafDef then
    self.view:SetMakeNumText(crafDef.ResultCount * num)
  else
    self.view:SetMakeNumText("0")
  end
end

function PotCtrl:OnSetMaxNumClick()
  local potContainer = self:GetContainer()
  tolua.cast(potContainer, "WorldPot")
  if not self.model.selectCraftIndex or potContainer:IsMaking() then
    return
  end
  local craftingId = ClientBackpack:getGridSortId(self.model.selectCraftIndex)
  local num = CraftHelper:GetPlayerCanCraftNum(CurMainPlayer, craftingId)
  if num <= 0 then
    num = 1
  end
  self:SetMakeNum(num)
end

function PotCtrl:OnUpdate()
  if not CurWorld or self.reset then
    return
  end
  local potContainer = self:GetContainer()
  if not potContainer then
    return
  end
  tolua.cast(potContainer, "WorldPot")
  local param = self.model:GetIncomingParam()
  local x, y, z = param.x, param.y, param.z
  local bonFireContainer = CurWorld:getContainerMgr():getContainer(x, y - 1, z)
  if bonFireContainer then
    tolua.cast(bonFireContainer, "WorldBonFire")
    local fireStatus = bonFireContainer:getFireStatus()
    for status, tex in ipairs(self.view.fireIcons) do
      local uvName = status <= fireStatus and "icon_fire" or "icon_fire01"
      tex:SetTexUV(uvName)
      tex:Show()
    end
  else
    local uvName = "icon_fire01"
    for status, tex in ipairs(self.view.fireIcons) do
      tex:SetTexUV(uvName)
      tex:Show()
    end
  end
  if potContainer then
    local process = potContainer:GetCurCookingProgress()
    local isMaking = potContainer:IsMaking()
    if isMaking then
      self.view.makeResultGrid.durBkg:SetWidth(73)
      self.view.makeResultGrid.durBkg:Show()
      self.view.makeResultGrid.durbar:SetWidth(73 * process)
      self.view.makeResultGrid.durbar:Show()
    else
      self.view.makeResultGrid.durBkg:Hide()
      self.view.makeResultGrid.durbar:Hide()
      self.view.makeResultGrid.durbar:SetWidth(0)
    end
  end
  self:CheckMakeBtnShow(potContainer)
end
