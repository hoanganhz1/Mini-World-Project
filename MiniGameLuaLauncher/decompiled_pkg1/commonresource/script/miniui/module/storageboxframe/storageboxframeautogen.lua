storageBoxFrameAutoGen = Class("storageBoxFrameAutoGen", ClassList.MiniUICommonNodeClass)
local storageBoxFrameCtrl, storageBoxFrameModel, storageBoxFrameView = GetInst("MiniUIManager"):GetMVC("storageBoxFrameAutoGen")
local BackpackMaxNum = 30
local smallBoxMaxNum = 30
local bigBoxMaxNum = 60
local smallBoxBlockId = {
  730,
  734,
  735,
  757,
  758,
  759,
  801,
  969,
  974,
  979,
  998,
  999,
  150022
}
local bigBoxBlockId = {
  1180,
  1181,
  390008
}
local specialBoxBlockId = {371}
local mobBox = {3871, 3823}

function storageBoxFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("storageBoxFrameAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl.view.root:SetFrameStrata(FS_HIGH)
    self.ctrl.view.root:SetFrameLevel(10)
    self.ctrl.LeftObj = {}
    self.ctrl.LeftItem = {}
    self.ctrl.RightObj = {}
    self.ctrl.blockInfo = param
    self.ctrl.leftIndex = BACKPACK_START_INDEX
    storageBoxFrameAutoGen.rightIndex = param[1].body.opencontainer.baseindex
    self.ctrl.rightIndex = param[1].body.opencontainer.baseindex
    self.ctrl.m_timer_tmp = nil
    self.ctrl.touchFlag = false
    self.ctrl.clickFlag = false
    self.ctrl:RegisterUIEvents()
    self.ctrl:InitAllView()
    storageBoxFrameAutoGen.ctrl = self.ctrl
    self.ctrl:Start()
    
    local function __update()
      if not GetInst("MiniUIManager"):IsShown("storageBoxFrameAutoGen") then
        return
      end
      storageBoxFrameAutoGen:updateItem()
    end
    
    self.ctrl.m_timer = GetInst("MiniUIScheduler"):regPrivate(self.root, __update, 0.5, 4294967294, nil, false)
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function storageBoxFrameAutoGen:updateItem()
  self.ctrl = storageBoxFrameAutoGen.ctrl
  if self.ctrl and self.ctrl.view and self.ctrl.view.widgets.mainPageList_left then
    for i = 1, self.ctrl.view.widgets.mainPageList_left:getNumItems() do
      if self.ctrl.LeftObj and self.ctrl.LeftObj[i] then
        self.ctrl:GetBackPackItemsData()
        self.ctrl:RenderLeftItemNode(i - 1, self.ctrl.LeftObj[i])
      end
    end
    for i = 1, self.ctrl.view.widgets.mainPageList_right:getNumItems() do
      if self.ctrl.RightObj and self.ctrl.RightObj[i] then
        self.ctrl:RenderRightItemNode(i - 1, self.ctrl.RightObj[i])
      end
    end
  end
end

function storageBoxFrameAutoGen:newGetStorageBoxInfo(rightIndex)
  local grid_num = 0
  local baseindex = 0
  if rightIndex >= STORAGE_START_INDEX and rightIndex < STORAGE_START_INDEX + 1000 then
    grid_num = ClientBackpack:getGridCount(STORAGE_START_INDEX)
    baseindex = STORAGE_START_INDEX
  elseif rightIndex == FUNNEL_START_INDEX and rightIndex < FUNNEL_START_INDEX + FUNNEL_GRID_MAX then
    grid_num = FUNNEL_GRID_MAX
    baseindex = FUNNEL_START_INDEX
  elseif rightIndex == EMITTER_START_INDEX and rightIndex < EMITTER_START_INDEX + EMITTER_GRID_MAX then
    grid_num = EMITTER_GRID_MAX
    baseindex = EMITTER_START_INDEX
  elseif rightIndex == SENSOR_START_INDEX and rightIndex < SENSOR_START_INDEX + SENSOR_GRID_MAX then
    grid_num = SENSOR_GRID_MAX
    baseindex = SENSOR_START_INDEX
  elseif rightIndex == INTERPRETER_START_INDEX and rightIndex < INTERPRETER_START_INDEX + INTERPRETER_GRID_MAX then
    grid_num = INTERPRETER_GRID_MAX
    baseindex = INTERPRETER_START_INDEX
  elseif rightIndex == COLLIDER_START_INDEX and rightIndex < COLLIDER_START_INDEX + COLLIDER_GRID_MAX then
    grid_num = COLLIDER_GRID_MAX
    baseindex = COLLIDER_START_INDEX
  end
  return baseindex, grid_num
end

function storageBoxFrameCtrl:InitAllView()
  self:GetBackPackItemsData()
  local blockid = self.blockInfo[1].body.opencontainer.blockid
  local baseindex = self.blockInfo[1].body.opencontainer.baseindex
  local itemdef
  if blockid then
    itemdef = ItemDefCsv:get(blockid)
  end
  self.view.widgets.mainPage_left_title:setText(GetS(294))
  self.view.widgets.mainPage_text_sort_btn:setText(GetS(3083))
  if itemdef then
    self.view.widgets.title_top_title:setText(itemdef.Name)
    self.view.widgets.mainPage_right_title:setText(itemdef.Name)
  end
  local isBigBox = false
  isBigBox = self:checkBoxType(blockid, 1)
  local isSmallBox = false
  isSmallBox = self:checkBoxType(blockid, 2)
  local isSpecialBox = false
  isSpecialBox = self:checkBoxType(blockid, 3)
  self.view.widgets.mainPageList_left:setNumItems(30)
  self.view.widgets.mainPageBtn_right_sort:setVisible(true)
  self.view.widgets.progressBar_item:setVisible(false)
  self.view.widgets.text_progressBar:setVisible(false)
  self.view.widgets.mainPage_text_dowm:setVisible(false)
  self.view.widgets.btn_stash:setVisible(false)
  self.view.widgets.hint:setVisible(false)
  if blockid == 998 then
    self.view.widgets.mainPage_right_title:setText(GetS(742))
  elseif blockid == 999 then
    self.view.widgets.mainPage_right_title:setText(GetS(743))
  end
  if blockid == 998 or blockid == 999 then
    self.view.widgets.btn_stash:setVisible(true)
  end
  if isBigBox == true then
    self.view.widgets.mainPageList_right:setNumItems(60)
  elseif isSmallBox == true then
    self.view.widgets.mainPageList_right:setNumItems(30)
  elseif isSpecialBox == true then
    if 371 == blockid then
      self.view.widgets.mainPageList_right:setNumItems(1)
      self.view.widgets.mainPageBtn_right_sort:setVisible(false)
      self.view.widgets.mainPage_text_sort_btn:setVisible(false)
      self.view.widgets.mainPage_text_dowm:setVisible(true)
      self.view.widgets.mainPageList_right:setSize(78, 78)
      self.view.widgets.mainPageList_right:setPosition(748, 120)
      self.view.widgets.mainPageList_right:getScrollPane():setTouchEffect(false)
      self.view.widgets.mainPage_text_dowm:setPosition(700, 200)
    end
  elseif baseindex == FUNNEL_START_INDEX then
    self.view.widgets.mainPageList_right:setNumItems(5)
    self.view.widgets.mainPageBtn_right_sort:setVisible(false)
    self.view.widgets.mainPage_text_sort_btn:setVisible(false)
    self.view.widgets.mainPageList_right:setSize(418, 78)
    self.view.widgets.mainPageList_right:setPosition(594, 81)
  elseif baseindex == EMITTER_START_INDEX then
    self.view.widgets.mainPageList_right:setNumItems(10)
    self.view.widgets.mainPageBtn_right_sort:setVisible(false)
    self.view.widgets.mainPage_text_sort_btn:setVisible(false)
    self.view.widgets.mainPageList_right:setSize(494, 160)
    self.view.widgets.mainPageList_right:setPosition(555, 81)
  elseif baseindex == TAMED_MOB_START_INDEX then
    if self.blockInfo[1].body.opencontainer.mobDefId and self.blockInfo[1].body.opencontainer.mobDefId == 3871 then
      self.view.widgets.mainPageList_right:setNumItems(6)
      self.view.widgets.title_top_title:setText(GetS(2076))
      self.view.widgets.mainPage_right_title:setText(GetS(2076))
    else
      self.view.widgets.mainPageList_right:setNumItems(30)
    end
    self.view.widgets.mainPageBtn_right_sort:setVisible(false)
    self.view.widgets.mainPage_text_sort_btn:setVisible(false)
  elseif baseindex == MANUAL_EMITTER_START_INDEX then
    self.view.widgets.mainPageList_right:setNumItems(6)
    self.view.widgets.mainPageBtn_right_sort:setVisible(false)
    self.view.widgets.mainPage_text_sort_btn:setVisible(false)
    self.view.widgets.mainPageList_right:setSize(494, 160)
    self.view.widgets.mainPageList_right:setPosition(555, 81)
    self.view.widgets.mainPageList_right:getScrollPane():setTouchEffect(false)
    self.view.widgets.hint:setVisible(true)
  else
    self.view.widgets.mainPageList_right:setNumItems(30)
  end
  if IsUGCEditing() and UGCModeMgr:GetGameType() == UGCGAMETYPE_BUILD then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.shortcut.show_add_empty_item)
  end
end

function storageBoxFrameCtrl:checkBoxType(blockid, type)
  if type == 1 then
    for i = 1, #bigBoxBlockId do
      if blockid == bigBoxBlockId[i] then
        return true
      end
    end
    return false
  elseif type == 2 then
    for i = 1, #smallBoxBlockId do
      if blockid == smallBoxBlockId[i] then
        return true
      end
    end
    return false
  elseif type == 3 then
    for i = 1, #specialBoxBlockId do
      if blockid == specialBoxBlockId[i] then
        return true
      end
    end
    return false
  end
  return false
end

function storageBoxFrameAutoGen:onShow()
  self.ctrl:Refresh()
end

function storageBoxFrameAutoGen:onHide()
  self.ctrl:onClear()
  GetInst("MiniUIManager"):CloseUI("storageBoxFrameAutoGen")
end

function storageBoxFrameCtrl:onClear()
  self:MouseRollOut()
  local itemId = ClientBackpack:getGridItem(MOUSE_PICKITEM_INDEX)
  if 0 < itemId then
    CurMainPlayer:discardItem(MOUSE_PICKITEM_INDEX, ClientBackpack:getGridNum(MOUSE_PICKITEM_INDEX))
  end
  self.LeftObj = {}
  self.LeftItem = {}
  self.RightObj = {}
  self.blockInfo = nil
  self.leftIndex = nil
  self.touchFlag = false
  self.rightIndex = nil
  GetInst("MiniUIScheduler"):unreg(self.m_timer)
  if self.m_timer_tmp ~= nil then
    GetInst("MiniUIScheduler"):unreg(self.m_timer_tmp)
  end
  self.m_timer = nil
  self.m_timer_tmp = nil
  UnsubscribeGameEvent(nil, GameEventType.PCKeyDownEvent, self.KeyEvent)
  self:Reset()
end

function storageBoxFrameAutoGen:onRemove()
  GetInst("MiniUIScheduler"):unreg(self.ctrl.m_timer)
  UnsubscribeGameEvent(nil, GameEventType.PCKeyDownEvent, self.ctrl.KeyEvent)
  UnsubscribeGameEvent(nil, GameEventType.MonsterDie, self.ctrl.dieEvent)
  self.dieEvent = nil
  if self.ctrl.m_timer_tmp ~= nil then
    GetInst("MiniUIScheduler"):unreg(self.ctrl.m_timer_tmp)
  end
  local param = self.ctrl.model:GetIncomingParam()
  if not param or not param.agentClose then
    CurMainPlayer:closeContainer()
  end
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function storageBoxFrameCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.title_topBtn_close, UIEventType_Click, function(obj, context)
    self:onClear()
    GetInst("MiniUIManager"):CloseUI("storageBoxFrameAutoGen")
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainPageList_left, UIEventType_ClickItem, function(obj, context)
    if GetClientInfo():isPC() then
      self:mainPage_List_left_ClickItem(obj, context, false)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainPageList_left, UIEventType_RightClickItem, function(obj, context)
    if GetClientInfo():isPC() then
      self:mainPage_List_left_ClickItem(obj, context, true)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.mainPageList_left, "GList.itemRenderer", function(comp, idx, obj)
    table.insert(self.LeftObj, obj)
    self:RenderLeftItemNode(idx, obj)
    if GetClientInfo():isMobile() then
      GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_TouchMove, function(obj, context)
        self.MoveFlag = true
        if self.TimeId then
          GetInst("MiniUIScheduler"):unreg(self.TimeId)
          self.TimeId = nil
        end
        self.view.widgets.progressBar_item:setValue(1)
        self.view.widgets.progressBar_item:setVisible(false)
        self.view.widgets.text_progressBar:setVisible(false)
        GetInst("MiniUIScheduler"):unreg(self.m_timer_tmp)
      end)
      GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_TouchEnd, function(obj, context)
        if self.TimeId then
          GetInst("MiniUIScheduler"):unreg(self.TimeId)
          self.TimeId = nil
        end
        GetInst("MiniUIScheduler"):unreg(self.m_timer_tmp)
        if self.curPX and self.curPY then
          self.nowPX = GetCursorPosX()
          self.nowPY = GetCursorPosY()
          local dist = math.sqrt((self.curPX - self.nowPX) * (self.curPX - self.nowPX) + (self.curPY - self.nowPY) * (self.curPY - self.nowPY))
          if 5 < dist then
            self.clickFlag = false
            self.MoveFlag = nil
            self.touchFlag = false
            self.view.widgets.progressBar_item:setValue(1)
            return
          end
        end
        if self.MoveFlag == true then
          self.clickFlag = false
          self.MoveFlag = nil
          self.touchFlag = false
          self.view.widgets.progressBar_item:setValue(1)
          return
        end
        if self.touchFlag == false then
          self:mainPage_List_left_TouchItem_End(obj, context)
        elseif self.clickFlag == true then
          self.clickFlag = false
          self.view.widgets.progressBar_item:setValue(1)
          self:mainPage_List_left_TouchItem_End(obj, context)
        end
      end)
    end
    GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_RollOver, function(obj, context)
      if GetClientInfo():isMobile() then
        self.clickFlag = true
        self.curPX = GetCursorPosX()
        self.curPY = GetCursorPosY()
        if self.TimeId then
          GetInst("MiniUIScheduler"):unreg(self.TimeId)
          self.TimeId = nil
        end
        self.TimeId = GetInst("MiniUIScheduler"):regGloabel(function()
          self.touchFlag = false
          self.clickFlag = false
          self:mainPage_List_left_TouchItem_Begin(obj, context)
        end, 0.5, 0)
      else
        self:MouseRollOver(self.leftIndex, obj)
      end
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_RollOut, function(obj, context)
      if GetClientInfo():isMobile() then
        if self.TimeId then
          GetInst("MiniUIScheduler"):unreg(self.TimeId)
          self.TimeId = nil
        end
        self.view.widgets.progressBar_item:setVisible(false)
        self.view.widgets.text_progressBar:setVisible(false)
        GetInst("MiniUIScheduler"):unreg(self.m_timer_tmp)
      else
        self:MouseRollOut()
      end
    end)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainPageList_right, UIEventType_ClickItem, function(obj, context)
    if GetClientInfo():isPC() then
      self:mainPage_List_right_ClickItem(obj, context, false)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainPageList_right, UIEventType_RightClickItem, function(obj, context)
    if GetClientInfo():isPC() then
      self:mainPage_List_right_ClickItem(obj, context, true)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.mainPageList_right, "GList.itemRenderer", function(comp, idx, obj)
    table.insert(self.RightObj, obj)
    self:RenderRightItemNode(idx, obj)
    if GetClientInfo():isMobile() then
      GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_TouchMove, function(obj, context)
        self.MoveFlag = true
        if self.TimeId then
          GetInst("MiniUIScheduler"):unreg(self.TimeId)
          self.TimeId = nil
        end
        self.view.widgets.progressBar_item:setValue(1)
        self.view.widgets.progressBar_item:setVisible(false)
        self.view.widgets.text_progressBar:setVisible(false)
        GetInst("MiniUIScheduler"):unreg(self.m_timer_tmp)
      end)
      GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_TouchEnd, function(obj, context)
        if self.TimeId then
          GetInst("MiniUIScheduler"):unreg(self.TimeId)
          self.TimeId = nil
        end
        GetInst("MiniUIScheduler"):unreg(self.m_timer_tmp)
        if self.curPX and self.curPY then
          self.nowPX = GetCursorPosX()
          self.nowPY = GetCursorPosY()
          local dist = math.sqrt((self.curPX - self.nowPX) * (self.curPX - self.nowPX) + (self.curPY - self.nowPY) * (self.curPY - self.nowPY))
          if 5 < dist then
            self.clickFlag = false
            self.MoveFlag = nil
            self.touchFlag = false
            self.view.widgets.progressBar_item:setValue(1)
            return
          end
        end
        if self.MoveFlag == true then
          self.clickFlag = false
          self.MoveFlag = nil
          self.touchFlag = false
          self.view.widgets.progressBar_item:setValue(1)
          return
        end
        if self.touchFlag == false then
          self:mainPage_List_right_TouchItem_End(obj, context)
        elseif self.clickFlag == true then
          self.clickFlag = false
          self.view.widgets.progressBar_item:setValue(1)
          self:mainPage_List_right_TouchItem_End(obj, context)
        end
      end)
    end
    GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_RollOver, function(obj, context)
      if GetClientInfo():isMobile() then
        self.clickFlag = true
        self.curPX = GetCursorPosX()
        self.curPY = GetCursorPosY()
        if self.TimeId then
          GetInst("MiniUIScheduler"):unreg(self.TimeId)
          self.TimeId = nil
        end
        self.TimeId = GetInst("MiniUIScheduler"):regGloabel(function()
          self.touchFlag = false
          self.clickFlag = false
          self:mainPage_List_right_TouchItem_Begin(obj, context)
        end, 0.5, 0)
      else
        local grid = self:getRightGrid(idx)
        self:MouseRollOver(self.rightIndex, obj, grid)
      end
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_RollOut, function(obj, context)
      if GetClientInfo():isMobile() then
        if self.TimeId then
          GetInst("MiniUIScheduler"):unreg(self.TimeId)
          self.TimeId = nil
        end
        self.view.widgets.progressBar_item:setVisible(false)
        self.view.widgets.text_progressBar:setVisible(false)
        GetInst("MiniUIScheduler"):unreg(self.m_timer_tmp)
      else
        self:MouseRollOut()
      end
    end)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainPageBtn_right_sort, UIEventType_Click, function(obj, context)
    self:itemSortBtn_OnClick()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_stash, UIEventType_Click, function(obj, context)
    self:stashBtn_OnClick()
  end)
  GetInst("MiniUIEventDispatcher"):addGameEventListener(self.rootNode, "GE_BACKPACK_CHANGE", function(obj, eventName)
    self:eventFun(obj, eventName)
  end)
  if not self.dieEvent then
    self.dieEvent = SubscribeGameEvent(nil, GameEventType.MonsterDie, function(context)
      NewEventBridgeOldEvent(GameEventType.MonsterDie, context)
      local ge = GameEventQue:getCurEvent()
      self:eventFun(nil, "GE_MONSTER_DIE", ge.body.monsterDie.objId)
    end)
  end
end

function storageBoxFrameCtrl:eventFun(obj, eventName, mobId)
  if eventName == "GE_BACKPACK_CHANGE" then
    self:InitAllView()
  elseif eventName == "GE_MONSTER_DIE" and mobId then
    local ge = self.blockInfo[1]
    local containerMobId = ge.body.opencontainer.mobid or 0
    if mobId == containerMobId then
      self:onClear()
      GetInst("MiniUIManager"):CloseUI("storageBoxFrameAutoGen")
    end
  end
end

function storageBoxFrameCtrl:MouseRollOver(index, obj, grid)
  self.schId = GetInst("MiniUIScheduler"):regGloabel(function()
    obj = tolua.cast(obj, "miniui.GComponent")
    if obj then
      local clickIndex = obj:getCustomData() or 0
      local itemId = 0
      if grid then
        itemId = grid:getItemID()
      else
        itemId = ClientBackpack:getGridItem(index + clickIndex)
      end
      if 0 < itemId then
        local param = {
          id = itemId,
          index = index + clickIndex,
          isOutSideCall = false,
          mousePx = 0,
          mousePy = 0
        }
        if not GetClientInfo():isPC() then
          param.isOutSideCall = true
        end
        SetNewTips(param)
      end
    end
  end, 0.5, 0)
  local clickIndex = obj:getCustomData() or 0
  self.KeyEvent = SubscribeGameEvent(nil, GameEventType.PCKeyDownEvent, function(context)
    if not self:checkIsMobBag() then
      KeyBoardEventWithBox(context:GetParamData(), index + clickIndex)
      storageBoxFrameAutoGen:updateItem()
    end
  end)
end

function storageBoxFrameCtrl:MouseRollOut()
  if self.schId then
    GetInst("MiniUIScheduler"):unreg(self.schId)
    self.schId = nil
  end
  UnsubscribeGameEvent(nil, GameEventType.PCKeyDownEvent, self.KeyEvent)
  if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") and not GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame").altKeyDown then
    GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame"):onClose()
  end
end

function storageBoxFrameCtrl:stashBtn_OnClick()
  self:onClear()
  GetInst("MiniUIManager"):CloseUI("storageBoxFrameAutoGen")
  ShopJumpTabView(8)
end

function storageBoxFrameCtrl:itemSortBtn_OnClick()
  CurMainPlayer:sortStorageBox()
  for i = 1, #self.RightObj do
    self:RenderRightItemNode(i - 1, self.RightObj[i])
  end
end

function storageBoxFrameCtrl:mainPage_List_left_ClickItem(obj, context, isRight)
  local obj = tolua.cast(context:getData(), "miniui.GComponent")
  local itemNode = tolua.cast(context:getData(), "miniui.GObject")
  local data = context:getDataValue()
  local shiftPress = data.shift
  local clickIndex = itemNode:getCustomData() or 0
  local itemBackPack = ClientBackpack:getGridItem(BACKPACK_START_INDEX + clickIndex)
  local numBackPack = 0
  if 0 < itemBackPack then
    numBackPack = ClientBackpack:getGridNum(BACKPACK_START_INDEX + clickIndex)
  end
  local boxMaxNum = self.view.widgets.mainPageList_right:getNumItems()
  local MaxStack = ClientBackpack:getGridMaxStack(BACKPACK_START_INDEX + clickIndex)
  local item = obj:getChild("item")
  local itemId = ClientBackpack:getGridItem(MOUSE_PICKITEM_INDEX)
  if shiftPress == true and not self:checkIsMobBag() then
    if 0 < itemId then
      for i = 1, ClientBackpack:getGridCount(STORAGE_START_INDEX) do
        if itemId == ClientBackpack:getGridItem(BACKPACK_START_INDEX + i - 1) then
          CurMainPlayer:moveItem(BACKPACK_START_INDEX + i - 1, self.rightIndex, 0)
        end
      end
      storageBoxFrameAutoGen:updateItem()
      return
    end
    local empty_cell = -1
    for i = 1, boxMaxNum do
      local grid = self:getRightGrid(i - 1)
      if grid then
        local itemBox = grid:getItemID()
        if itemBox == 0 and empty_cell == -1 then
          empty_cell = i
        end
        if itemBackPack == itemBox and itemBox ~= 0 then
          local rightNum = ClientBackpack:getGridNum(self.rightIndex + i - 1)
          if MaxStack >= rightNum + numBackPack then
            CurMainPlayer:moveItem(BACKPACK_START_INDEX + clickIndex, self.rightIndex + i - 1, numBackPack)
            self:GetBackPackItemsData()
            self:RenderRightItemNode(i - 1, self.RightObj[i])
            self:RenderLeftItemNode(BACKPACK_START_INDEX + clickIndex, obj)
            numBackPack = 0
          elseif MaxStack < rightNum + numBackPack then
            local tmp_movenum = MaxStack - rightNum
            if 0 < tmp_movenum then
              CurMainPlayer:moveItem(BACKPACK_START_INDEX + clickIndex, self.rightIndex + i - 1, tmp_movenum)
              self:GetBackPackItemsData()
              self:RenderRightItemNode(i - 1, self.RightObj[i])
              self:RenderLeftItemNode(BACKPACK_START_INDEX + clickIndex, obj)
              numBackPack = numBackPack - tmp_movenum
            end
          end
        end
      end
    end
    local leftNum = ClientBackpack:getGridNum(BACKPACK_START_INDEX + clickIndex)
    if 0 < leftNum and empty_cell ~= -1 then
      if shiftPress == true then
        leftNum = 0
      end
      CurMainPlayer:moveItem(BACKPACK_START_INDEX + clickIndex, self.rightIndex + empty_cell - 1, leftNum)
      self:GetBackPackItemsData()
      self:RenderRightItemNode(empty_cell - 1, self.RightObj[empty_cell])
      self:RenderLeftItemNode(BACKPACK_START_INDEX + clickIndex, obj)
    end
    return
  end
  if itemBackPack == 0 and itemId == 0 then
    self:GetBackPackItemsData()
    self:RenderLeftItemNode(clickIndex, obj)
    return
  end
  if itemId == 0 and type(clickIndex) == "number" and 0 < itemBackPack then
    local icontmp = item:getChild("icon")
    local numtmp = item:getChild("text_count")
    icontmp:setVisible(false)
    numtmp:setText("")
    if isRight == true then
      numBackPack = math.ceil(numBackPack / 2)
    end
    CurMainPlayer:moveItem(BACKPACK_START_INDEX + clickIndex, MOUSE_PICKITEM_INDEX, numBackPack)
    self:GetBackPackItemsData()
    self:RenderLeftItemNode(clickIndex, obj)
    return
  end
  local movenum = ClientBackpack:getGridNum(MOUSE_PICKITEM_INDEX)
  if isRight == true then
    movenum = 1
  end
  if 0 < itemId and itemBackPack == 0 then
    CurMainPlayer:moveItem(MOUSE_PICKITEM_INDEX, BACKPACK_START_INDEX + clickIndex, movenum)
    self:GetBackPackItemsData()
    self:RenderLeftItemNode(clickIndex, obj)
    return
  end
  if 0 < itemId and itemBackPack == itemId then
    if MaxStack >= movenum + numBackPack then
      CurMainPlayer:moveItem(MOUSE_PICKITEM_INDEX, BACKPACK_START_INDEX + clickIndex, movenum)
    elseif MaxStack < movenum + numBackPack then
      local tmp_movenum = MaxStack - numBackPack
      if 0 < tmp_movenum then
        CurMainPlayer:moveItem(MOUSE_PICKITEM_INDEX, BACKPACK_START_INDEX + clickIndex, tmp_movenum)
      else
        CurMainPlayer:swapItem(MOUSE_PICKITEM_INDEX, BACKPACK_START_INDEX + clickIndex)
      end
    end
    self:GetBackPackItemsData()
    self:RenderLeftItemNode(clickIndex, obj)
    return
  end
  if 0 < itemId and 0 < itemBackPack then
    CurMainPlayer:swapItem(MOUSE_PICKITEM_INDEX, BACKPACK_START_INDEX + clickIndex)
    self:GetBackPackItemsData()
    self:RenderLeftItemNode(clickIndex, obj)
    return
  end
end

function storageBoxFrameCtrl:moveItemEx(idx, toIdxOrType, num, mobToGrid)
  if self:checkIsMobBag() then
    local indexPage = self.blockInfo[1].body.opencontainer.indexPage or 0
    CurMainPlayer:PickMobBackpack(self.rightIndex + idx + indexPage * 30, toIdxOrType, mobToGrid or -1)
  else
    CurMainPlayer:moveItem(idx, toIdxOrType, num)
  end
end

function storageBoxFrameCtrl:mainPage_List_right_ClickItem(obj, context, isRight)
  local obj = tolua.cast(context:getData(), "miniui.GComponent")
  local itemNode = tolua.cast(context:getData(), "miniui.GObject")
  local clickIndex = itemNode:getCustomData() or 0
  local itemGrid = self:getRightGrid(clickIndex)
  if not itemGrid then
    return
  end
  local itemBox = itemGrid:getItemID()
  local data = context:getDataValue()
  local shiftPress = data.shift
  local numBox = 0
  if 0 < itemBox then
    numBox = itemGrid:getNum()
  end
  local MaxStack = itemGrid:getMaxStack()
  local boxMaxNum = self.view.widgets.mainPageList_right:getNumItems()
  local item = obj:getChild("item")
  local itemId = ClientBackpack:getGridItem(MOUSE_PICKITEM_INDEX)
  if shiftPress == true and not self:checkIsMobBag() then
    if 0 < itemId then
      for i = 1, boxMaxNum do
        local tempGrid = self:getRightGrid(i - 1)
        if tempGrid and itemId == tempGrid:getItemID() then
          CurMainPlayer:moveItem(self.rightIndex + i - 1, BACKPACK_START_INDEX, 0)
        end
      end
      storageBoxFrameAutoGen:updateItem()
      return
    end
    local empty_cell = -1
    for i = 1, BackpackMaxNum do
      local itemBackPack = ClientBackpack:getGridItem(BACKPACK_START_INDEX + i - 1)
      if itemBackPack == 0 and empty_cell == -1 then
        empty_cell = i
      end
      if itemBackPack == itemBox and 0 < itemBox then
        local leftNum = ClientBackpack:getGridNum(BACKPACK_START_INDEX + i - 1)
        if MaxStack >= leftNum + numBox then
          CurMainPlayer:moveItem(self.rightIndex + clickIndex, BACKPACK_START_INDEX + i - 1, numBox)
          self:GetBackPackItemsData()
          self:RenderRightItemNode(clickIndex, obj)
          self:RenderLeftItemNode(BACKPACK_START_INDEX + i - 1, self.LeftObj[i])
          numBox = 0
        elseif MaxStack < leftNum + numBox then
          local tmp_movenum = MaxStack - leftNum
          if 0 < tmp_movenum then
            CurMainPlayer:moveItem(self.rightIndex + clickIndex, BACKPACK_START_INDEX + i - 1, tmp_movenum)
            self:GetBackPackItemsData()
            self:RenderRightItemNode(clickIndex, obj)
            self:RenderLeftItemNode(BACKPACK_START_INDEX + i - 1, self.LeftObj[i])
            numBox = numBox - tmp_movenum
          end
        end
      end
    end
    local rightNum = ClientBackpack:getGridNum(self.rightIndex + clickIndex)
    if 0 < rightNum and empty_cell ~= -1 then
      CurMainPlayer:moveItem(self.rightIndex + clickIndex, BACKPACK_START_INDEX + empty_cell - 1, 0)
      self:GetBackPackItemsData()
      self:RenderRightItemNode(clickIndex, obj)
      self:RenderLeftItemNode(BACKPACK_START_INDEX + empty_cell - 1, self.LeftObj[empty_cell])
    end
    return
  end
  if itemBox == 0 and itemId == 0 then
    self:GetBackPackItemsData()
    self:RenderRightItemNode(clickIndex, obj)
    return
  end
  if itemId == 0 and type(clickIndex) == "number" and 0 < itemBox then
    local icontmp = item:getChild("icon")
    local numtmp = item:getChild("text_count")
    icontmp:setVisible(false)
    numtmp:setText("")
    if isRight == true then
      numBox = math.ceil(numBox / 2)
    end
    if self:checkIsMobBag() then
      self:moveItemEx(clickIndex, 2)
    else
      self:moveItemEx(self.rightIndex + clickIndex, MOUSE_PICKITEM_INDEX, numBox)
    end
    self:RenderRightItemNode(clickIndex, obj)
    return
  end
  local movenum = ClientBackpack:getGridNum(MOUSE_PICKITEM_INDEX)
  if isRight == true then
    movenum = 1
  end
  if 0 < itemId then
    if itemBox == 0 then
      if self:checkIsMobBag() then
        self:moveItemEx(clickIndex, 1)
      else
        self:moveItemEx(MOUSE_PICKITEM_INDEX, self.rightIndex + clickIndex, movenum)
      end
    elseif itemBox == itemId then
      if MaxStack >= movenum + numBox then
        if self:checkIsMobBag() then
          self:moveItemEx(clickIndex, 2)
        else
          self:moveItemEx(MOUSE_PICKITEM_INDEX, self.rightIndex + clickIndex, movenum)
        end
      elseif MaxStack < movenum + numBox then
        local tmp_movenum = MaxStack - numBox
        if 0 < tmp_movenum then
          if self:checkIsMobBag() then
            self:moveItemEx(clickIndex, 2)
          else
            self:moveItemEx(MOUSE_PICKITEM_INDEX, self.rightIndex + clickIndex, tmp_movenum)
          end
        elseif self:checkIsMobBag() then
          self:moveItemEx(clickIndex, 2)
        else
          CurMainPlayer:swapItem(MOUSE_PICKITEM_INDEX, self.rightIndex + clickIndex)
        end
      end
    elseif 0 < itemBox then
      if self:checkIsMobBag() then
        self:moveItemEx(clickIndex, 2)
      else
        CurMainPlayer:swapItem(MOUSE_PICKITEM_INDEX, self.rightIndex + clickIndex)
      end
    end
  end
  self:RenderRightItemNode(clickIndex, obj)
end

function storageBoxFrameCtrl:mainPage_List_left_TouchItem_Begin(obj, context)
  if self.view.widgets.progressBar_item:isVisible() == true then
    return
  end
  self.view.widgets.progressBar_item:setVisible(false)
  self.view.widgets.text_progressBar:setVisible(false)
  self.view.widgets.text_progressBar:setText("")
  local clickIndex = obj:getCustomData() or 0
  local itemBackPack = ClientBackpack:getGridItem(BACKPACK_START_INDEX + clickIndex)
  local numBackPack = 0
  if 0 < itemBackPack then
    numBackPack = ClientBackpack:getGridNum(BACKPACK_START_INDEX + clickIndex)
  end
  if itemBackPack == 0 or numBackPack == 1 and not CurWorld:isGodMode() then
    return
  end
  if CurWorld:isGodMode() then
    numBackPack = ClientBackpack:getGridMaxStack(BACKPACK_START_INDEX + clickIndex)
  end
  self.view.widgets.progressBar_item:setMax(numBackPack)
  self.view.widgets.progressBar_item:setMin(1)
  self.view.widgets.progressBar_item:setValue(1)
  local itemName = ClientBackpack:getGridItemName(BACKPACK_START_INDEX + clickIndex)
  local MaxStack = ClientBackpack:getGridMaxStack(BACKPACK_START_INDEX + clickIndex)
  if MaxStack == 1 then
    return
  end
  local globalpos = obj:localToGlobal({0, 0})
  
  local function __update()
    local movenum = self.view.widgets.progressBar_item:getValue()
    movenum = movenum + 1
    if movenum <= numBackPack then
      self.view.widgets.progressBar_item:setValue(movenum)
      if globalpos ~= nil then
        self.view.widgets.progressBar_item:setVisible(true)
        self.view.widgets.text_progressBar:setVisible(true)
        self.view.widgets.progressBar_item:setPosition(globalpos.x - 225, globalpos.y - 100)
        self.view.widgets.text_progressBar:setText(GetS(651, movenum, itemName))
      end
      if movenum == numBackPack then
        self:mainPage_List_left_TouchItem_End(obj, context)
        self.touchFlag = true
      end
    end
  end
  
  local timePress = 0.1
  if 0 < numBackPack then
    timePress = MaxStack / 100 / numBackPack
  end
  self.m_timer_tmp = GetInst("MiniUIScheduler"):regPrivate(self.root, __update, timePress + 0.01, 4294967294, nil, false)
end

function storageBoxFrameCtrl:mainPage_List_right_TouchItem_Begin(obj, context)
  if self.view.widgets.progressBar_item:isVisible() == true then
    return
  end
  self.view.widgets.progressBar_item:setVisible(false)
  self.view.widgets.text_progressBar:setVisible(false)
  self.view.widgets.text_progressBar:setText("")
  local clickIndex = obj:getCustomData() or 0
  local itemGrid = self:getRightGrid(clickIndex)
  if not itemGrid then
    return
  end
  local itemBox = itemGrid:getItemID()
  local numBox = 0
  if 0 < itemBox then
    numBox = itemGrid:getNum()
  end
  if itemBox == 0 or numBox == 1 then
    return
  end
  self.view.widgets.progressBar_item:setMax(numBox)
  self.view.widgets.progressBar_item:setMin(1)
  local itemdef = ItemDefCsv:get(itemBox)
  local itemName = ""
  if itemdef then
    itemName = itemdef.Name
  end
  local MaxStack = itemGrid:getMaxStack()
  self.view.widgets.progressBar_item:setValue(0)
  if MaxStack == 1 then
    return
  end
  local globalpos = obj:localToGlobal({0, 0})
  
  local function __update()
    if tolua.isnull(self.view.widgets.progressBar_item) then
      return
    end
    local movenum = self.view.widgets.progressBar_item:getValue()
    movenum = movenum + 1
    if movenum <= numBox then
      self.view.widgets.progressBar_item:setValue(movenum)
      if globalpos ~= nil then
        self.view.widgets.progressBar_item:setVisible(true)
        self.view.widgets.text_progressBar:setVisible(true)
        self.view.widgets.progressBar_item:setPosition(globalpos.x - 225, globalpos.y - 100)
        self.view.widgets.text_progressBar:setText(GetS(651, movenum, itemName))
      end
      if movenum == numBox then
        self.view.widgets.progressBar_item:setVisible(true)
        self.view.widgets.text_progressBar:setVisible(true)
        self:mainPage_List_right_TouchItem_End(obj, context)
        self.touchFlag = true
      end
    end
  end
  
  local timePress = 0.1
  if 0 < numBox then
    timePress = MaxStack / 100 / numBox
  end
  self.m_timer_tmp = GetInst("MiniUIScheduler"):regPrivate(self.root, __update, timePress + 0.01, 4294967294, nil, false)
end

function storageBoxFrameCtrl:mainPage_List_left_TouchItem_End(obj, context)
  self.view.widgets.progressBar_item:setVisible(false)
  self.view.widgets.text_progressBar:setVisible(false)
  local movenum = self.view.widgets.progressBar_item:getValue()
  local boxMaxNum = self.view.widgets.mainPageList_right:getNumItems()
  local empty_cell = -1
  local clickIndex = obj:getCustomData() or 0
  local itemBackPack = ClientBackpack:getGridItem(BACKPACK_START_INDEX + clickIndex)
  local numBackPack = 0
  if 0 < itemBackPack then
    numBackPack = ClientBackpack:getGridNum(BACKPACK_START_INDEX + clickIndex)
  end
  if itemBackPack == 0 then
    return
  end
  if not (numBackPack ~= 1 or CurWorld:isGodMode()) or movenum == 0 then
    movenum = 1
  end
  for i = 1, boxMaxNum do
    local itemGrid = self:getRightGrid(i - 1)
    if not itemGrid then
      break
    end
    local itemBox = itemGrid:getItemID()
    if itemBox == 0 and empty_cell == -1 then
      empty_cell = i
    end
    if movenum == 0 then
      break
    end
    if itemBackPack == itemBox and itemBox ~= 0 then
      local MaxStack = itemGrid:getMaxStack()
      local rightNum = itemGrid:getNum()
      if MaxStack >= rightNum + movenum then
        if CurWorld:isGodMode() then
          CurMainPlayer:storeItem(BACKPACK_START_INDEX + clickIndex, movenum)
        elseif self:checkIsMobBag() then
          self:moveItemEx(i - 1, 2, nil, BACKPACK_START_INDEX + clickIndex)
        else
          self:moveItemEx(BACKPACK_START_INDEX + clickIndex, self.rightIndex + i - 1, movenum)
        end
        self:GetBackPackItemsData()
        self:RenderRightItemNode(i - 1, self.RightObj[i])
        self:RenderLeftItemNode(BACKPACK_START_INDEX + clickIndex, obj)
        movenum = 0
      elseif MaxStack < rightNum + movenum then
        local tmp_movenum = MaxStack - rightNum
        if 0 < tmp_movenum then
          if CurWorld:isGodMode() then
            CurMainPlayer:storeItem(BACKPACK_START_INDEX + clickIndex, tmp_movenum)
            movenum = movenum - tmp_movenum
          else
            if self:checkIsMobBag() then
              self:moveItemEx(i - 1, 2, nil, BACKPACK_START_INDEX + clickIndex)
            else
              self:moveItemEx(BACKPACK_START_INDEX + clickIndex, self.rightIndex + i - 1, movenum)
            end
            movenum = movenum - tmp_movenum
          end
          self:GetBackPackItemsData()
          self:RenderRightItemNode(i - 1, self.RightObj[i])
          self:RenderLeftItemNode(BACKPACK_START_INDEX + clickIndex, obj)
        end
      end
    end
  end
  if 0 < movenum and empty_cell ~= -1 then
    if CurWorld:isGodMode() then
      CurMainPlayer:storeItem(BACKPACK_START_INDEX + clickIndex, movenum)
    elseif self:checkIsMobBag() then
      self:moveItemEx(empty_cell - 1, 2, nil, BACKPACK_START_INDEX + clickIndex)
    else
      self:moveItemEx(BACKPACK_START_INDEX + clickIndex, self.rightIndex + empty_cell - 1, movenum)
    end
    self:GetBackPackItemsData()
    self:RenderRightItemNode(empty_cell - 1, self.RightObj[empty_cell])
    self:RenderLeftItemNode(BACKPACK_START_INDEX + clickIndex, obj)
  end
  self.view.widgets.progressBar_item:setValue(0)
  GetInst("MiniUIScheduler"):unreg(self.m_timer_tmp)
end

function storageBoxFrameCtrl:mainPage_List_right_TouchItem_End(obj, context)
  self.view.widgets.progressBar_item:setVisible(false)
  self.view.widgets.text_progressBar:setVisible(false)
  local movenum = self.view.widgets.progressBar_item:getValue()
  local boxMaxNum = self.view.widgets.mainPageList_left:getNumItems()
  local empty_cell = -1
  local clickIndex = obj:getCustomData() or 0
  local itemGrid = self:getRightGrid(clickIndex)
  if not itemGrid then
    return
  end
  local itemBox = itemGrid:getItemID()
  local numBox = 0
  if itemBox == 0 then
    return
  end
  if 0 < itemBox then
    numBox = itemGrid:getNum()
  end
  if numBox == 1 or movenum == 0 then
    movenum = 1
  end
  local ShortcutStartIndex_tmp = ClientBackpack:getShortcutStartIndex()
  for i = 1, 8 do
    local itemShortcut = ClientBackpack:getGridItem(ShortcutStartIndex_tmp + i - 1)
    if itemShortcut == 0 and empty_cell == -1 then
      empty_cell = i
    end
    if movenum == 0 then
      break
    end
    if itemShortcut == itemBox and itemBox ~= 0 then
      local MaxStack = ClientBackpack:getGridMaxStack(ShortcutStartIndex_tmp + i - 1)
      local leftNum = ClientBackpack:getGridNum(ShortcutStartIndex_tmp + i - 1)
      if MaxStack >= leftNum + movenum then
        if self:checkIsMobBag() then
          self:moveItemEx(clickIndex, 2, nil, ShortcutStartIndex_tmp + i - 1)
        else
          self:moveItemEx(self.rightIndex + clickIndex, ShortcutStartIndex_tmp + i - 1, movenum)
        end
        self:RenderRightItemNode(clickIndex, obj)
        movenum = 0
      elseif MaxStack < leftNum + movenum then
        local tmp_movenum = MaxStack - leftNum
        if 0 < tmp_movenum then
          if self:checkIsMobBag() then
            self:moveItemEx(clickIndex, 2, nil, ShortcutStartIndex_tmp + i - 1)
          else
            self:moveItemEx(self.rightIndex + clickIndex, ShortcutStartIndex_tmp + i - 1, tmp_movenum)
          end
          self:RenderRightItemNode(clickIndex, obj)
          movenum = movenum - tmp_movenum
        end
      end
    end
  end
  if 0 < movenum and empty_cell ~= -1 then
    if self:checkIsMobBag() then
      self:moveItemEx(clickIndex, 2, nil, ShortcutStartIndex_tmp + empty_cell - 1)
    else
      self:moveItemEx(self.rightIndex + clickIndex, ShortcutStartIndex_tmp + empty_cell - 1, movenum)
    end
    self:RenderRightItemNode(clickIndex, obj)
    movenum = 0
  end
  empty_cell = -1
  for i = 1, boxMaxNum do
    local itemBackPack = ClientBackpack:getGridItem(self.leftIndex + i - 1)
    if itemBackPack == 0 and empty_cell == -1 then
      empty_cell = i
    end
    if movenum == 0 then
      break
    end
    if itemBackPack == itemBox and itemBox ~= 0 then
      local MaxStack = ClientBackpack:getGridMaxStack(self.leftIndex + i - 1)
      local leftNum = ClientBackpack:getGridNum(self.leftIndex + i - 1)
      if MaxStack >= leftNum + movenum then
        if self:checkIsMobBag() then
          self:moveItemEx(clickIndex, 2, nil, self.leftIndex + i - 1)
        else
          self:moveItemEx(self.rightIndex + clickIndex, self.leftIndex + i - 1, movenum)
        end
        self:GetBackPackItemsData()
        self:RenderRightItemNode(clickIndex, obj)
        self:RenderLeftItemNode(self.leftIndex + i - 1, self.LeftObj[i])
        movenum = 0
      elseif MaxStack < leftNum + movenum then
        local tmp_movenum = MaxStack - leftNum
        if 0 < tmp_movenum then
          if self:checkIsMobBag() then
            self:moveItemEx(clickIndex, 2, nil, self.leftIndex + i - 1)
          else
            self:moveItemEx(self.rightIndex + clickIndex, self.leftIndex + i - 1, tmp_movenum)
          end
          self:GetBackPackItemsData()
          self:RenderRightItemNode(clickIndex, obj)
          self:RenderLeftItemNode(self.leftIndex + i - 1, self.LeftObj[i])
          movenum = movenum - tmp_movenum
        end
      end
    end
  end
  if 0 < movenum and empty_cell ~= -1 then
    if self:checkIsMobBag() then
      self:moveItemEx(clickIndex, 2, nil, self.leftIndex + empty_cell - 1)
    else
      self:moveItemEx(self.rightIndex + clickIndex, self.leftIndex + empty_cell - 1, movenum)
    end
    self:GetBackPackItemsData()
    self:RenderRightItemNode(clickIndex, obj)
    self:RenderLeftItemNode(self.leftIndex + empty_cell - 1, self.LeftObj[empty_cell])
    movenum = 0
  end
  self.view.widgets.progressBar_item:setValue(0)
  GetInst("MiniUIScheduler"):unreg(self.m_timer_tmp)
end

function storageBoxFrameCtrl:GetBackPackItemsData()
  local t_leftlist = {}
  local t_leftlistNum = {}
  for i = 1, BACK_PACK_GRID_MAX do
    local grid_index = BACKPACK_START_INDEX + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    local num = ClientBackpack:getGridNum(grid_index)
    table.insert(t_leftlist, itemId)
    table.insert(t_leftlistNum, num)
  end
  self.LeftItem = t_leftlist
  self.LeftItemNum = t_leftlistNum
end

function storageBoxFrameCtrl:RenderLeftItemNode(idx, obj)
  obj = tolua.cast(obj, "miniui.GComponent")
  local item = obj:getChild("item")
  local icon = item:getChild("icon")
  local num = item:getChild("text_count")
  local showActivateController = item:getController("isActivate")
  showActivateController:setSelectedIndex(0)
  local loader_icon = item:getChild("loader_icon")
  loader_icon:setIcon("ui/mobile/effect/juese_gezi05.png")
  local equip_dur = item:getChild("duration_bar")
  if 0 < self.LeftItem[idx + 1] then
    if 1 < self.LeftItemNum[idx + 1] then
      num:setVisible(true)
      num:setText(tostring(self.LeftItemNum[idx + 1]))
    else
      num:setText("")
    end
    if icon then
      icon:setVisible(true)
    end
    local tex = MiniuiGetModelIconParams(self.LeftItem[idx + 1])
    if tex then
      icon:setTexture(tex)
    else
      tex = MiniuiGetItemIconTexture(self.LeftItem[idx + 1])
      if tex then
        icon:setTexture(tex)
      end
    end
    local runeCount = ClientBackpack:getRuneNum(idx)
    if 0 < runeCount then
      showActivateController:setSelectedIndex(1)
    else
      showActivateController:setSelectedIndex(0)
    end
    local userdata_str = ClientBackpack:getGridUserdataStr(idx) or ""
    local itemid = self.LeftItem[idx + 1]
    if IsDyeableBlockLua(itemid) and userdata_str ~= "" then
      local defaultid = GetDefaultBlockId(itemid)
      MiniuiSetItemIcon(defaultid, icon, userdata_str)
      local tempr = 255
      local tempg = 255
      local tempb = 255
      local color = GetColorFromBlockInfo(defaultid, userdata_str)
      if color ~= -1 or color ~= 0 then
        tempb = color % 256
        tempg = color / 256 % 256
        tempr = color / 65536 % 256
        icon:setColor({
          r = tempr,
          g = tempg,
          b = tempb
        })
      end
    else
      if itemid == ITEM_LETTERS and 0 < string.len(userdata_str) then
        itemid = ITEM_LETTERS_USED
      end
      MiniuiSetItemIcon(itemid, icon, userdata_str)
      icon:setColor({
        r = 255,
        g = 255,
        b = 255
      })
    end
    local maxdurVal = 0
    local grid_index = self.leftIndex + idx
    maxdurVal = ClientBackpack:getGridMaxDuration(grid_index)
    if 0 < maxdurVal then
      local durVal = ClientBackpack:getGridDuration(grid_index)
      if durVal < 0 then
        durVal = 0
      end
      local durBar = equip_dur:getChild("bar")
      local itemVal = durVal / maxdurVal
      if 0.8 < itemVal then
        durBar:setColor({
          r = 0,
          g = 144,
          b = 0
        })
      elseif 0.6 < itemVal then
        durBar:setColor({
          r = 1,
          g = 72,
          b = 1
        })
      elseif 0.4 < itemVal then
        durBar:setColor({
          r = 128,
          g = 72,
          b = 0
        })
      elseif 0.2 < itemVal then
        durBar:setColor({
          r = 255,
          g = 144,
          b = 0
        })
      else
        durBar:setColor({
          r = 255,
          g = 0,
          b = 0
        })
      end
      equip_dur:setMax(maxdurVal)
      equip_dur:setMin(0)
      equip_dur:setValue(durVal)
      if durVal == maxdurVal then
        equip_dur:setVisible(false)
      else
        equip_dur:setVisible(true)
      end
    else
      equip_dur:setVisible(false)
    end
  else
    num:setText("")
    icon:setVisible(false)
    equip_dur:setVisible(false)
  end
  obj:setCustomData(idx)
end

function storageBoxFrameCtrl:getMobBagGrid()
  if not self.mobBgs then
    local ge = self.blockInfo[1]
    self.mobBags = {}
    local mobID = ge.body.opencontainer.mobid or 0
    local indexPage = ge.body.opencontainer.indexPage or 0
    local mob = CurWorld:getActorMgr():findMobByWID(mobID)
    if mob then
      for index = 0, 29 do
        local mobgrid = mob:getBags():index2Grid(index + indexPage * 30)
        if mobgrid then
          local itemid = mobgrid:getItemID()
          local x = 3
        end
        self.mobBags[index] = mobgrid
      end
    end
  end
  return self.mobBags
end

function storageBoxFrameCtrl:checkIsMobBag()
  local ge = self.blockInfo[1]
  if ge and ge.body.opencontainer.isMobBag then
    return true
  end
  return false
end

function storageBoxFrameCtrl:getRightGrid(idx)
  local ge = self.blockInfo[1]
  if self:checkIsMobBag() then
    local tempList = self:getMobBagGrid()
    return tempList[idx]
  else
    return ClientBackpack:index2Grid(self.rightIndex + idx)
  end
end

function storageBoxFrameCtrl:RenderRightItemNode(idx, obj)
  obj = tolua.cast(obj, "miniui.GComponent")
  local item = obj:getChild("item")
  local icon = item:getChild("icon")
  local num = item:getChild("text_count")
  local ge = self.blockInfo[1].body
  local showActivateController = item:getController("isActivate")
  showActivateController:setSelectedIndex(0)
  local loader_icon = item:getChild("loader_icon")
  loader_icon:setIcon("ui/mobile/effect/juese_gezi05.png")
  local equip_dur = item:getChild("duration_bar")
  if ge ~= nil then
    local itemGrid = self:getRightGrid(idx)
    if not itemGrid then
      return
    end
    local baseindex = ge.opencontainer.baseindex
    local itemid = itemGrid:getItemID()
    local count = itemGrid:getNum()
    if 0 < itemid then
      if 1 < count then
        num:setVisible(true)
        num:setText(tostring(count))
      else
        num:setText("")
      end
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
      local maxdurVal = 0
      maxdurVal = itemGrid:getMaxDuration()
      if 0 < maxdurVal then
        local durVal = itemGrid:getDuration()
        if durVal < 0 then
          durVal = 0
        end
        local durBar = equip_dur:getChild("bar")
        local itemVal = durVal / maxdurVal
        if 0.8 < itemVal then
          durBar:setColor({
            r = 0,
            g = 144,
            b = 0
          })
        elseif 0.6 < itemVal then
          durBar:setColor({
            r = 1,
            g = 72,
            b = 1
          })
        elseif 0.4 < itemVal then
          durBar:setColor({
            r = 128,
            g = 72,
            b = 0
          })
        elseif 0.2 < itemVal then
          durBar:setColor({
            r = 255,
            g = 144,
            b = 0
          })
        else
          durBar:setColor({
            r = 255,
            g = 0,
            b = 0
          })
        end
        equip_dur:setMax(maxdurVal)
        equip_dur:setMin(0)
        equip_dur:setValue(durVal)
        if durVal == maxdurVal then
          equip_dur:setVisible(false)
        else
          equip_dur:setVisible(true)
        end
      else
        equip_dur:setVisible(false)
      end
    else
      num:setText("")
      icon:setVisible(false)
      equip_dur:setVisible(false)
    end
    local runeCount = 0
    if not self:checkIsMobBag() then
      runeCount = ClientBackpack:getRuneNum(self.rightIndex + idx)
    else
      runeCount = itemGrid:getRuneNum()
    end
    if 0 < runeCount then
      showActivateController:setSelectedIndex(1)
    else
      showActivateController:setSelectedIndex(0)
    end
    local userdata_str = itemGrid:getUserdataStr() or ""
    if IsDyeableBlockLua(itemid) and userdata_str ~= "" then
      local defaultid = GetDefaultBlockId(itemid)
      MiniuiSetItemIcon(defaultid, icon, userdata_str)
      local tempr = 255
      local tempg = 255
      local tempb = 255
      local color = GetColorFromBlockInfo(itemid, userdata_str)
      if color ~= -1 or color ~= 0 then
        tempb = color % 256
        tempg = color / 256 % 256
        tempr = color / 65536 % 256
        icon:setColor({
          r = tempr,
          g = tempg,
          b = tempb
        })
      end
    else
      if itemid == ITEM_LETTERS and 0 <= idx and 0 < string.len(userdata_str) then
        itemid = ITEM_LETTERS_USED
      end
      MiniuiSetItemIcon(itemid, icon, userdata_str)
      icon:setColor({
        r = 255,
        g = 255,
        b = 255
      })
    end
  end
  obj:setCustomData(idx)
end

function storageBoxFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.mainPage = self.root:getChild("mainPage")
  self.widgets.title_topBtn_close = self.root:getChildByPath("title_top.btn_close")
  self.widgets.btn_stash = self.root:getChild("btn_stash")
  self.widgets.mainPageList_left = self.root:getChildByPath("mainPage.list_left")
  self.widgets.mainPageList_right = self.root:getChildByPath("mainPage.list_right")
  self.widgets.mainPageBtn_right_sort = self.root:getChildByPath("mainPage.btn_right_sort")
  self.widgets.mainPage_left_title = self.root:getChildByPath("mainPage.left_title")
  self.widgets.mainPage_right_title = self.root:getChildByPath("mainPage.right_title")
  self.widgets.mainPage_text_sort_btn = self.root:getChildByPath("mainPage.btn_right_sort.title")
  self.widgets.mainPage_text_dowm = self.root:getChildByPath("mainPage.text_dowm")
  self.widgets.title_top_title = self.root:getChildByPath("title_top.title")
  self.widgets.progressBar_item = self.root:getChildByPath("mainPage.progressBar_item")
  self.widgets.text_progressBar = self.root:getChildByPath("mainPage.text_progressBar")
  self.widgets.hint = self.root:getChildByPath("mainPage.hint")
end

function KeyBoardEventWithBox(num, Index)
  toIndex = num.result - 49
  local item_up_index = Index
  local item_down_index = SHORTCUT_START_INDEX + toIndex
  CurMainPlayer:swapItem(item_up_index, item_down_index)
end
