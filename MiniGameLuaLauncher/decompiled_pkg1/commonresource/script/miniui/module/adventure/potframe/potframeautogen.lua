local PotFrameAutoGen = Class("PotFrameAutoGen", ClassList.MiniUICommonNodeClass)
local PotFrameCtrl, PotFrameModel, PotFrameView = GetInst("MiniUIManager"):GetMVC("PotFrameAutoGen")

function PotFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("PotFrameAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
  self.ctrl.m_timer = nil
  self.ctrl.view.selectCraftIndex = nil
  self.ctrl.view.selectCraftIDIndex = nil
  self.ctrl.view.makeNum = 1
  self.ctrl.view.RecipeTable = {}
  self.ctrl.view.NeedTable = {}
  self.ctrl.view:SetPotIcon()
  self.ctrl.view:SetPotTitle()
  self.ctrl.view.widgets.RecipeList:setNumItems(100)
  local param = self.ctrl.model:GetIncomingParam()
  local x, y, z = param.x, param.y, param.z
  local bonFireContainer = CurWorld:getContainerMgr():getContainer(x, y - 1, z)
  if bonFireContainer then
    tolua.cast(bonFireContainer, "WorldBonFire")
    local fireStatus = bonFireContainer:getFireStatus()
    self.ctrl.view:SetPotFire(fireStatus)
  else
    self.ctrl.view:SetPotFire(0)
  end
  local potContainer = self.ctrl.view:GetContainer()
  if not potContainer then
    return
  end
  tolua.cast(potContainer, "WorldPot")
  self.ctrl.view:CheckMakeBtnShow(potContainer)
  if param.level == 1 then
    self.ctrl.view.widgets.NeedList:setNumItems(3)
    self.ctrl.view.widgets.NeedList:setColumnGap(110)
  else
    self.ctrl.view.widgets.NeedList:setNumItems(5)
    self.ctrl.view.widgets.NeedList:setColumnGap(30)
  end
  self.ctrl.view.widgets.CancelBTN:setText(GetS(2084))
  self.ctrl.view:SetPotEditNum(1)
  self.ctrl.view:SetPotShowNum(0)
  self.ctrl.view:UpdateType()
  self.ctrl.view:UpdateRecipeListAll()
  self.ctrl.view:UpdateNeedList()
  
  local function _Update()
    self.ctrl.view:OnUpdateD()
    self.ctrl.view:UpdateRecipeListAll()
    self.ctrl.view:UpdateNeedList()
    self.ctrl.view:eventFun()
  end
  
  self.ctrl.m_timer = GetInst("MiniUIScheduler"):regPrivate(self.root, _Update, 0.5, -1, nil, false)
end

function PotFrameAutoGen:onShow()
  self.ctrl:Refresh()
  self.ctrl.view:SetPotIcon()
  self.ctrl.view:SetPotTitle()
end

function PotFrameAutoGen:onHide()
  self.ctrl:Reset()
  self:_Unreg()
end

function PotFrameAutoGen:onRemove()
  self.ctrl:Remove()
  self:_Unreg()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
  if self.ctrl.view.TimeRecipeId then
    GetInst("MiniUIScheduler"):unreg(self.ctrl.view.TimeRecipeId)
    self.ctrl.view.TimeRecipeId = nil
  end
  if self.ctrl.view.TimeNeedId then
    GetInst("MiniUIScheduler"):unreg(self.ctrl.view.TimeNeedId)
    self.ctrl.view.TimeNeedId = nil
  end
end

function PotFrameAutoGen:_Unreg()
  GetInst("MiniUIScheduler"):unreg(self.ctrl.m_timer)
  self.ctrl.m_timer = nil
end

function PotFrameCtrl:GetPotContainer()
  local mgr = CurWorld:getContainerMgr()
  local param = self.model:GetIncomingParam()
  local x, y, z = param.x, param.y, param.z
  local potContainer = CurWorld:getContainerMgr():getContainer(x, y, z)
  if not potContainer then
    return nil
  end
  return potContainer
end

function PotFrameCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.InputText, UIEventType_LostFocus, function(obj, context)
    local num = self.view.widgets.InputText:getText()
    num = tonumber(num)
    self.view:SetPotCreatNum(num)
  end)
  GetInst("MiniUIEventDispatcher"):addGameEventListener(self.rootNode, "GE_BACKPACK_CHANGE", function(obj, eventName)
    self.view:eventFun()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.CloseBTN, UIEventType_Click, function(obj, context)
    GetInst("MiniUIManager"):CloseUI("PotFrameAutoGen")
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.CreateBTN, UIEventType_Click, function(obj, context)
    self.view:OnMakeBtnClick()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.LessBTN, UIEventType_Click, function(obj, context)
    self.view:OnDecreaseNum()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.CancelBTN, UIEventType_Click, function(obj, context)
    self.view:OnCancelBtnClick()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.MaxBTN, UIEventType_Click, function(obj, context)
    self.view:OnSetMaxNumClick()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.MoreBTN, UIEventType_Click, function(obj, context)
    self.view:OnIncreaseNum()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.RecipeList, UIEventType_ClickItem, function(obj, context)
    local potContainer = self.view:GetContainer()
    if not potContainer then
      return false
    end
    tolua.cast(potContainer, "WorldPot")
    if potContainer:IsMaking() then
      ShowGameTips(GetS(2089))
      return false
    end
    local itemNode = tolua.cast(context:getData(), "miniui.GObject")
    local index = itemNode:getCustomData()
    if self.view.selectCraftIndex ~= index then
      if self.view.selectCraftIndex then
        self.view.RecipeTable[self.view.selectCraftIndex]:getController("isSelect"):setSelectedIndex(0)
      end
      self.view.RecipeTable[index]:getController("isSelect"):setSelectedIndex(1)
      self.view.selectCraftIndex = index
      self.view:UpdateNeedList()
      self.view:SetPotCreatNum(1)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.RecipeList, "GList.itemRenderer", function(comp, idx, obj)
    if self.RenderRecipeList then
      self:RenderRecipeList(idx, obj)
      GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_RollOver, function(obj, context)
        self.TimeRecipeId = GetInst("MiniUIScheduler"):regGloabel(function()
          local item = ClientBackpack:getGridItem(idx + COOKING_PRODUCT_LIST_INDEX)
          if 0 < item then
            local param = {
              id = item,
              index = idx + COOKING_PRODUCT_LIST_INDEX,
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
      end)
      GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_RollOut, function(obj, context)
        if not self.isAltKeyDown then
          HideMTipsInfo()
        end
        if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") and not GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame").altKeyDown then
          GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame"):onClose()
        end
        if self.TimeRecipeId then
          GetInst("MiniUIScheduler"):unreg(self.TimeRecipeId)
          self.TimeRecipeId = nil
        end
      end)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.NeedList, UIEventType_ClickItem, function(obj, context)
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.NeedList, "GList.itemRenderer", function(comp, idx, obj)
    if self.RenderNeedList then
      self:RenderNeedList(idx, obj)
      GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_RollOver, function(obj, context)
        self.TimeNeedId = GetInst("MiniUIScheduler"):regGloabel(function()
          local potContainer = self.view:GetContainer()
          if not potContainer then
            return
          end
          local index = 0
          if potContainer:ContainerHaveItem() or potContainer:IsMaking() then
            index = idx + POT_START_INDEX
          else
            index = idx + CRAFT_START_INDEX
          end
          local item = ClientBackpack:getGridItem(index)
          if 0 < item then
            local param = {
              id = item,
              index = idx + POT_START_INDEX,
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
      end)
      GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_RollOut, function(obj, context)
        if not self.isAltKeyDown then
          HideMTipsInfo()
        end
        if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") and not GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame").altKeyDown then
          GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame"):onClose()
        end
        if self.TimeNeedId then
          GetInst("MiniUIScheduler"):unreg(self.TimeNeedId)
          self.TimeNeedId = nil
        end
      end)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.makeResultGrid, UIEventType_Click, function(obj, context)
    self.view:OnMakeResultGridClick()
  end)
end

function PotFrameCtrl:RenderRecipeList(idx, obj)
  local item = tolua.cast(obj, "miniui.GComponent")
  item:setCustomData(idx)
  self.view.RecipeTable[idx] = obj
end

function PotFrameCtrl:RenderNeedList(idx, obj)
  local item = tolua.cast(obj, "miniui.GComponent")
  item:setCustomData(idx)
  self.view.NeedTable[idx] = obj
end

function PotFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.CloseBTN = self.root:getChildByPath("gp_Head.btn_close")
  self.widgets.CancelBTN = self.root:getChild("btn_Cancel")
  self.widgets.CreateBTN = self.root:getChild("btn_Creat")
  self.widgets.LessBTN = self.root:getChildByPath("gp_NumController.btn_less")
  self.widgets.MaxBTN = self.root:getChildByPath("gp_NumController.btn_max")
  self.widgets.MoreBTN = self.root:getChildByPath("gp_NumController.btn_more")
  self.widgets.RecipeList = self.root:getChild("list_LeftList")
  self.widgets.NeedList = self.root:getChild("list_UpList")
  self.widgets.Input = self.root:getChild("gp_NumController")
  self.widgets.InputText = self.root:getChildByPath("gp_NumController.inputtext")
  self.widgets.ShowText = self.root:getChild("lbl_NumCount")
  self.widgets.makeResultGrid = self.root:getChild("gp_MainItem")
  self.widgets.makeDur = self.root:getChildByPath("gp_MainItem.duration_bar")
end

function PotFrameView:SetPotIcon()
  self.root:getChild("icon_PotStone"):setVisible(false)
  self.root:getChild("icon_PotIron"):setVisible(false)
  local param = PotFrameCtrl.model:GetIncomingParam()
  if param.level == 1 then
    self.root:getChild("icon_PotStone"):setVisible(true)
  else
    self.root:getChild("icon_PotIron"):setVisible(true)
  end
end

function PotFrameView:SetPotTitle()
  local param = PotFrameCtrl.model:GetIncomingParam()
  if param.level == 1 then
    self.root:getChildByPath("gp_Head.title"):setText(GetS(2087))
  else
    self.root:getChildByPath("gp_Head.title"):setText(GetS(2088))
  end
end

function PotFrameView:SetPotCreatNum(num)
  if self.selectCraftIDIndex then
    local potContainer = self:GetContainer()
    if not potContainer then
      return
    end
    tolua.cast(potContainer, "WorldPot")
    local craftingId = ClientBackpack:getGridSortId(self.selectCraftIDIndex)
    local numMax = CraftHelper:GetPlayerCanCraftNum(CurMainPlayer, craftingId)
    if 0 < numMax and num >= numMax then
      num = numMax
    end
    if numMax <= 0 then
      num = 1
    end
  end
  self.makeNum = num
  self.widgets.InputText:setText(num)
  self.widgets.ShowText:setText(num)
  if not self.selectCraftIDIndex then
    return
  end
  self:UpdateCraftGrid()
  local craftingId = ClientBackpack:getGridSortId(self.selectCraftIDIndex)
  local crafDef = DefMgr:getCraftingDef(craftingId, false, false)
  if crafDef then
    self.widgets.ShowText:setText(crafDef.ResultCount * num)
  else
    self.widgets.ShowText:setText("0")
  end
end

function PotFrameView:SetPotCreateBtn()
end

function PotFrameView:SetPotEditNum(num)
  self.widgets.InputText:setText(num)
end

function PotFrameView:SetPotShowNum(num)
  self.widgets.ShowText:setText(num)
end

function PotFrameView:UpdateRecipeList(idx, obj)
  local item = tolua.cast(obj, "miniui.GComponent")
  local icon = item:getChild("icon")
  local num = item:getChild("num_text")
  local loader_icon = item:getChild("loader_icon")
  local durbar = item:getChild("duration_bar")
  local ban = item:getChild("icon_ban")
  local gridIndex = idx + COOKING_PRODUCT_LIST_INDEX
  self:UpdatePotItemIconCount(icon, num, durbar, gridIndex, ban)
end

function PotFrameView:UpdateRecipeListAll()
  for i = 0, 99 do
    self:UpdateRecipeList(i, self.RecipeTable[i])
  end
end

function PotFrameView:UpdateType()
  local base_index = COOKING_PRODUCT_LIST_INDEX
  local level = PotFrameCtrl.model:GetIncomingParam() and PotFrameCtrl.model:GetIncomingParam().level or 1
  ClientBackpack:updateProductContainer(base_index, level, false, 1)
  ClientBackpack:updateCraftContainer(0, CRAFT_START_INDEX, -1)
end

function PotFrameView:RefreshMaterialGrid()
  local mgr = CurWorld:getContainerMgr()
  local param = PotFrameCtrl.model:GetIncomingParam()
  local x, y, z = param.x, param.y, param.z
  local potContainer = mgr:getContainer(x, y, z)
  if not potContainer then
    return
  end
  tolua.cast(potContainer, "WorldPot")
  if potContainer:ContainerHaveItem() or potContainer:IsMaking() then
    local grid_index = POT_START_INDEX + 9
    local id = ClientBackpack:getGridItem(grid_index)
    if potContainer:IsMaking() then
      self.widgets.makeResultGrid:getChild("duration_bar"):setVisible(true)
    end
    local itemNum = ClientBackpack:getGridNum(grid_index)
    self.widgets.makeResultGrid:getChild("icon"):setGrayed(itemNum == 0)
    return
  end
  local grid_index = CRAFT_START_INDEX + CRAFT_GRID_MAX - 1
  local id = ClientBackpack:getGridItem(grid_index)
  self.widgets.makeResultGrid:getChild("icon"):setGrayed(true)
  self.widgets.makeResultGrid:getChild("text"):setText(0)
end

function PotFrameView:UpdatePotItemIconCount(icon, num, durbar, grid_index, ban)
  local itemid = ClientBackpack:getGridItem(grid_index)
  local itemDef = ItemDefCsv:get(itemid)
  if itemid ~= 0 and itemDef ~= nil then
    if icon then
      icon:setVisible(true)
    end
    local tex = MiniuiGetModelIconParams(itemid)
    if tex then
      icon:setTexture(tex)
    else
      tex = MiniuiGetItemIconTexture(itemid)
      if tex then
        icon:setTexture(tex)
      end
    end
  else
    if icon then
      icon:setVisible(false)
      num:setText("")
      ban:setVisible(false)
    end
    return
  end
  if itemDef and 0 < itemDef.UnlockFlag and not isItemUnlockByItemId(itemDef.ID) then
    icon:setGrayed(true)
    ban:setVisible(true)
  end
  local count = ClientBackpack:getGridNum(grid_index)
  local isGroup = false
  if grid_index >= MINICRAFT_START_INDEX and grid_index < MINICRAFT_START_INDEX + 6 and 0 < productSortId then
    local def = DefMgr:getCraftingDef(productSortId)
    if def and def.IsGroup then
      isGroup = true
    end
  else
    if grid_index >= CRAFT_START_INDEX and grid_index < CRAFT_START_INDEX + 6 and 0 < normalProductSortId then
      local def = DefMgr:getCraftingDef(normalProductSortId)
      if def and def.IsGroup then
        isGroup = true
      end
    else
    end
  end
  local hasNum = GetItemNum2Id(itemid, isGroup)
  local enough = ClientBackpack:getGridEnough(grid_index)
  local isStuff = true
  if grid_index >= PRODUCT_LIST_TWO_INDEX or grid_index == 2006 or grid_index == 4009 then
    isStuff = false
  end
  if isStuff then
    num:setVisible(true)
    if enough == 1 then
      local str = GenerateUBBStr("#c01C210" .. hasNum .. "#n/" .. count)
      num:setText(str)
    elseif enough == 0 then
      local str = GenerateUBBStr("#c01C210" .. hasNum .. "#n/" .. count)
      num:setText(str)
    else
      local str = GenerateUBBStr("#cf02011" .. hasNum .. "#n/" .. count)
      num:setText(str)
    end
  elseif enough == 0 then
    icon:setGrayed(true)
    ban:setVisible(true)
    num:setText("")
  else
    icon:setGrayed(false)
    ban:setVisible(false)
    num:setVisible(true)
    num:setText(count)
  end
  durbar:setVisible(false)
end

function PotFrameView:UpdateNeedList()
  self:UpdateCraftGrid()
  local mgr = CurWorld:getContainerMgr()
  local param = PotFrameCtrl.model:GetIncomingParam()
  local x, y, z = param.x, param.y, param.z
  local potContainer = mgr:getContainer(x, y, z)
  if not potContainer then
    return
  end
  tolua.cast(potContainer, "WorldPot")
  if potContainer:ContainerHaveItem() or potContainer:IsMaking() then
    for i = 0, 4 do
      local index = i
      local gridIndex = POT_START_INDEX + index
      local obj = self.NeedTable[i]
      if obj ~= nil then
        local item = tolua.cast(obj, "miniui.GComponent")
        local icon = item:getChild("icon")
        local num = item:getChild("num_text")
        local loader_icon = item:getChild("loader_icon")
        local durbar = item:getChild("duration_bar")
        local ban = item:getChild("icon_ban")
        self:UpdatePotItemIconCount(icon, num, durbar, gridIndex, ban)
      end
    end
    local gridIndex = POT_START_INDEX + 9
    local id = ClientBackpack:getGridItem(gridIndex)
    local item = self.widgets.makeResultGrid
    local icon = item:getChild("icon")
    local num = item:getChild("num_text")
    local loader_icon = item:getChild("loader_icon")
    local durbar = item:getChild("duration_bar")
    local ban = item:getChild("icon_ban")
    self:UpdatePotItemIconCount(icon, num, durbar, gridIndex, ban)
    if potContainer:IsMaking() then
      durbar:setVisible(true)
    end
    local itemNum = ClientBackpack:getGridNum(gridIndex)
    icon:setGrayed(itemNum == 0)
    ban:setVisible(itemNum == 0 and not potContainer:IsMaking())
    return
  end
  for i = 0, 4 do
    local index = i
    local gridIndex = CRAFT_START_INDEX + index
    local obj = self.NeedTable[i]
    if obj ~= nil then
      local item = tolua.cast(obj, "miniui.GComponent")
      local icon = item:getChild("icon")
      local num = item:getChild("num_text")
      local loader_icon = item:getChild("loader_icon")
      local durbar = item:getChild("duration_bar")
      local ban = item:getChild("icon_ban")
      self:UpdatePotItemIconCount(icon, num, durbar, gridIndex, ban)
    end
  end
  local gridIndex = CRAFT_START_INDEX + CRAFT_GRID_MAX - 1
  local id = ClientBackpack:getGridItem(gridIndex)
  local item = self.widgets.makeResultGrid
  local icon = item:getChild("icon")
  local num = item:getChild("num_text")
  local loader_icon = item:getChild("loader_icon")
  local durbar = item:getChild("duration_bar")
  local ban = item:getChild("icon_ban")
  self:UpdatePotItemIconCount(icon, num, durbar, gridIndex, ban)
  icon:setGrayed(true)
  ban:setVisible(false)
  if potContainer:IsMaking() then
    ban:setVisible(false)
  elseif self.selectCraftIDIndex ~= nil then
    local showBan = false
    local reid = ClientBackpack:getGridItem(self.selectCraftIDIndex)
    if reid == 0 then
      ban:setVisible(false)
      return
    end
    local Enough = ClientBackpack:getGridEnough(self.selectCraftIDIndex)
    if Enough == 0 then
      ban:setVisible(true)
      return
    end
  end
  num:setText("0")
end

function PotFrameView:UpdateCraftGrid()
  local potContainer = self:GetContainer()
  if not potContainer then
    return
  end
  if not self.selectCraftIndex then
    return
  end
  local id = COOKING_PRODUCT_LIST_INDEX + self.selectCraftIndex
  if self.selectCraftIDIndex ~= id then
    for i = 0, 9 do
      potContainer:TakeGridData(CurMainPlayer, POT_START_INDEX + i)
    end
  end
  self.selectCraftIDIndex = id
  if not self.selectCraftIDIndex then
    ClientBackpack:updateCraftContainer(0, CRAFT_START_INDEX, -1)
  else
    local craftingId = ClientBackpack:getGridSortId(self.selectCraftIDIndex)
    local normalProductSortId = craftingId
    if normalProductSortId and craftingId == normalProductSortId then
      local num = ClientBackpack:updateCraftContainer(craftingId, CRAFT_START_INDEX, ClientBackpack:getGridEnough(self.selectCraftIDIndex), self.makeNum)
    else
      ClientBackpack:updateCraftContainer(0, CRAFT_START_INDEX, -1)
    end
  end
end

function PotFrameView:GetContainer()
  local mgr = CurWorld:getContainerMgr()
  local param = PotFrameCtrl.model:GetIncomingParam()
  local x, y, z = param.x, param.y, param.z
  local potContainer = CurWorld:getContainerMgr():getContainer(x, y, z)
  if not potContainer then
    return nil
  end
  return potContainer
end

function PotFrameView:OnMakeBtnClick()
  if not self.selectCraftIDIndex then
    return
  end
  local mgr = CurWorld:getContainerMgr()
  local param = PotFrameCtrl.model:GetIncomingParam()
  local x, y, z = param.x, param.y, param.z
  local potContainer = CurWorld:getContainerMgr():getContainer(x, y, z)
  if not potContainer then
    return
  end
  tolua.cast(potContainer, "WorldPot")
  if potContainer:IsMaking() then
    return
  end
  local craftingId = ClientBackpack:getGridSortId(self.selectCraftIDIndex)
  if craftingId == 0 then
    return
  end
  potContainer:StartMakeProduct(CurMainPlayer, craftingId, self.makeNum)
  local normalProductSortId = craftingId
  if normalProductSortId and craftingId == normalProductSortId then
    local num = ClientBackpack:updateCraftContainer(craftingId, CRAFT_START_INDEX, ClientBackpack:getGridEnough(self.selectCraftIDIndex), self.makeNum)
  else
    ClientBackpack:updateCraftContainer(0, CRAFT_START_INDEX, -1)
  end
  self:UpdateType()
  self:CheckMakeBtnShow(potContainer)
  self:UpdateRecipeListAll()
end

function PotFrameView:OnUpdateD()
  if not CurWorld then
    return
  end
  local potContainer = self:GetContainer()
  if not potContainer then
    return
  end
  tolua.cast(potContainer, "WorldPot")
  local param = PotFrameCtrl.model:GetIncomingParam()
  local x, y, z = param.x, param.y, param.z
  local bonFireContainer = CurWorld:getContainerMgr():getContainer(x, y - 1, z)
  if bonFireContainer then
    tolua.cast(bonFireContainer, "WorldBonFire")
    local fireStatus = bonFireContainer:getFireStatus()
    self:SetPotFire(fireStatus)
  else
    self:SetPotFire(0)
  end
  if potContainer then
    local process = potContainer:GetCurCookingProgress()
    local isMaking = potContainer:IsMaking()
    if isMaking then
      self.widgets.makeDur:setVisible(true)
      self.widgets.makeDur:setMax(1)
      self.widgets.makeDur:setMin(0)
      self.widgets.makeDur:setValue(process)
    else
      self.widgets.makeDur:setVisible(false)
    end
  end
  self:CheckMakeBtnShow(potContainer)
end

function PotFrameView:SetPotFire(lv)
  local dL = self.root:getChild("icon_FireDuckL")
  local dM = self.root:getChild("icon_FireDuckM")
  local dR = self.root:getChild("icon_FireDuckR")
  local lL = self.root:getChild("icon_FireLightL")
  local lM = self.root:getChild("icon_FireLightM")
  local lR = self.root:getChild("icon_FireLightR")
  dL:setVisible(true)
  dM:setVisible(true)
  dR:setVisible(true)
  lL:setVisible(false)
  lM:setVisible(false)
  lR:setVisible(false)
  if 1 <= lv then
    lL:setVisible(true)
  end
  if 2 <= lv then
    lM:setVisible(true)
  end
  if 3 <= lv then
    lR:setVisible(true)
  end
end

function PotFrameView:CheckMakeBtnShow(potContainer)
  if not potContainer then
    return
  end
  if potContainer:IsMaking() then
    self.widgets.CancelBTN:setVisible(true)
    self.widgets.CreateBTN:setVisible(false)
  else
    self.widgets.CancelBTN:setVisible(false)
    self.widgets.CreateBTN:setVisible(true)
  end
end

function PotFrameView:OnSetMaxNumClick()
  local potContainer = self:GetContainer()
  if not potContainer then
    return
  end
  tolua.cast(potContainer, "WorldPot")
  if not self.selectCraftIDIndex or potContainer:IsMaking() then
    return
  end
  local craftingId = ClientBackpack:getGridSortId(self.selectCraftIDIndex)
  local num = CraftHelper:GetPlayerCanCraftNum(CurMainPlayer, craftingId)
  if num <= 0 then
    num = 1
  end
  self:SetPotCreatNum(num)
end

function PotFrameView:OnDecreaseNum()
  local potContainer = self:GetContainer()
  if not potContainer then
    return
  end
  tolua.cast(potContainer, "WorldPot")
  if not self.selectCraftIDIndex or potContainer:IsMaking() then
    return
  end
  if self.makeNum > 1 then
    self.makeNum = self.makeNum - 1
  end
  self:SetPotCreatNum(self.makeNum)
  self:UpdateCraftGrid()
end

function PotFrameView:OnIncreaseNum()
  local potContainer = self:GetContainer()
  if not potContainer then
    return
  end
  tolua.cast(potContainer, "WorldPot")
  if not self.selectCraftIDIndex or potContainer:IsMaking() then
    return
  end
  local craftingId = ClientBackpack:getGridSortId(self.selectCraftIDIndex)
  local num = CraftHelper:GetPlayerCanCraftNum(CurMainPlayer, craftingId)
  if num == 0 then
    num = 1
  end
  self.makeNum = self.makeNum + 1
  if num < self.makeNum then
    self.makeNum = num
  end
  self:SetPotCreatNum(self.makeNum)
  self:UpdateCraftGrid()
end

function PotFrameView:OnCancelBtnClick()
  local potContainer = self:GetContainer()
  if not potContainer then
    return
  end
  local itemId = ClientBackpack:getGridItem(POT_START_INDEX + 9)
  local num = ClientBackpack:getGridNum(POT_START_INDEX + 9)
  ClientBackpack:addItem(itemId, num)
  tolua.cast(potContainer, "WorldPot")
  potContainer:CancelMake(CurMainPlayer)
  self:CheckMakeBtnShow(potContainer)
  for i = 0, 9 do
    potContainer:TakeGridData(CurMainPlayer, POT_START_INDEX + i)
  end
  self:UpdateType()
  self:UpdateRecipeListAll()
end

function PotFrameView:eventFun()
  local level = PotFrameCtrl.model:GetIncomingParam() and PotFrameCtrl.model:GetIncomingParam().level or 1
  ClientBackpack:updateProductContainer(COOKING_PRODUCT_LIST_INDEX, level, false, 1)
  self:UpdateRecipeListAll()
end

function PotFrameView:OnMakeResultGridClick()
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
  self:eventFun()
  self:UpdateNeedList()
end
