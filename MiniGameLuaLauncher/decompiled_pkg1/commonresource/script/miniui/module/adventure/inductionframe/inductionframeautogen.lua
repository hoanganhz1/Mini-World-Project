inductionFrameAutoGen = Class("inductionFrameAutoGen", ClassList.MiniUICommonNodeClass)
local inductionFrameCtrl, inductionFrameModel, inductionFrameView = GetInst("MiniUIManager"):GetMVC("inductionFrameAutoGen")
local BackpackMaxNum = 30
local InductionkMaxNum = 5

function inductionFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("inductionFrameAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl.view.root:SetFrameStrata(FS_MEDIUM)
    self.ctrl.view.root:SetFrameLevel(10)
    self.ctrl.LeftObj = {}
    self.ctrl.LeftItem = {}
    self.ctrl.RightObj = {}
    self.ctrl.blockInfo = param
    self.ctrl:GetBackPackItemsData()
    self.ctrl:RegisterUIEvents()
    self.ctrl.leftIndex = BACKPACK_START_INDEX
    self.ctrl.m_timer_tmp = nil
    self.ctrl.touchFlag = false
    self.ctrl.clickFlag = false
    self.ctrl.rightIndex = param[1].body.opencontainer.baseindex
    inductionFrameAutoGen.rightIndex = param[1].body.opencontainer.baseindex
    self.ctrl:Start()
    self.ctrl.view.widgets.mainPage_List_left:setNumItems(BackpackMaxNum)
    self.ctrl.view.widgets.mainPage_List_right:setNumItems(InductionkMaxNum)
    self.ctrl.view.widgets.mainPage_title_left:setText(GetS(294))
    if param[1] and param[1].body.opencontainer.blockid == 1168 then
      self.ctrl.view.widgets.mainPage_png_big:setVisible(false)
      self.ctrl.view.widgets.mainPage_png_small_up:setVisible(true)
      self.ctrl.view.widgets.mainPage_png_small_down:setVisible(true)
      self.ctrl.view.widgets.mainPage_left_arrow:setVisible(true)
      self.ctrl.view.widgets.mainPage_right_arrow:setVisible(true)
      self.ctrl.view.widgets.mainPage_text_right_num_down:setVisible(true)
      self.ctrl.view.widgets.mainPage_title_right_down:setVisible(true)
      self.ctrl.view.widgets.mainPage_slider:setVisible(true)
      self.ctrl.view.widgets.mainPage_title_right_down:setText(GetS(12316))
      self.ctrl.view.widgets.mainPage_title_right_up:setText(GetS(12315))
      self.ctrl.view.widgets.title_top_title:setText(GetS(12315))
      if OpenContainer and OpenContainer.getSensorValue then
        local curvalue = OpenContainer:getSensorValue()
        self.ctrl.view.widgets.mainPage_slider:setValue(math.floor(curvalue))
        self.ctrl.view.widgets.mainPage_text_right_num_down:setText(tostring(math.floor(curvalue)))
      end
    else
      self.ctrl.view.widgets.mainPage_png_big:setVisible(true)
      self.ctrl.view.widgets.mainPage_png_small_down:setVisible(false)
      self.ctrl.view.widgets.mainPage_left_arrow:setVisible(false)
      self.ctrl.view.widgets.mainPage_right_arrow:setVisible(false)
      self.ctrl.view.widgets.mainPage_text_right_num_down:setVisible(false)
      self.ctrl.view.widgets.mainPage_title_right_down:setVisible(false)
      self.ctrl.view.widgets.mainPage_slider:setVisible(false)
      self.ctrl.view.widgets.mainPage_title_right_up:setText(GetS(6585))
      self.ctrl.view.widgets.title_top_title:setText(GetS(6585))
    end
    
    local function __update()
      if not GetInst("MiniUIManager"):IsShown("inductionFrameAutoGen") then
        return
      end
      inductionFrameAutoGen:updateItem()
    end
    
    self.ctrl.m_timer = GetInst("MiniUIScheduler"):regPrivate(self.root, __update, 0.5, 4294967294, nil, false)
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  inductionFrameAutoGen.ctrl = self.ctrl
  self.firstInit = 0
end

function inductionFrameAutoGen:updateItem()
  self.ctrl = inductionFrameAutoGen.ctrl
  if self.ctrl and self.ctrl.view and self.ctrl.view.widgets.mainPage_List_left then
    for i = 1, self.ctrl.view.widgets.mainPage_List_left:getNumItems() do
      if self.ctrl.LeftObj and self.ctrl.LeftObj[i] then
        self.ctrl:GetBackPackItemsData()
        self.ctrl:RenderLeftItemNode(i - 1, self.ctrl.LeftObj[i])
      end
    end
    for i = 1, self.ctrl.view.widgets.mainPage_List_right:getNumItems() do
      if self.ctrl.RightObj and self.ctrl.RightObj[i] then
        self.ctrl:RenderRightItemNode(i - 1, self.ctrl.RightObj[i])
      end
    end
  end
end

function inductionFrameAutoGen:onShow()
  self.ctrl:Refresh()
end

function inductionFrameAutoGen:onHide()
  self.ctrl:saveData2Container()
  self.ctrl:onClear()
  GetInst("MiniUIManager"):CloseUI("inductionFrameAutoGen")
  self.ctrl:Reset()
end

function inductionFrameCtrl:onClear()
  local itemId = ClientBackpack:getGridItem(MOUSE_PICKITEM_INDEX)
  if 0 < itemId then
    CurMainPlayer:discardItem(MOUSE_PICKITEM_INDEX, ClientBackpack:getGridNum(MOUSE_PICKITEM_INDEX))
  end
  self.LeftObj = {}
  self:MouseRollOut()
  self.LeftItem = {}
  self.RightObj = {}
  self.blockInfo = nil
  self.leftIndex = nil
  self.touchFlag = nil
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

function inductionFrameAutoGen:onRemove()
  UnsubscribeGameEvent(nil, GameEventType.PCKeyDownEvent, self.ctrl.KeyEvent)
  GetInst("MiniUIScheduler"):unreg(self.m_timer)
  if self.ctrl.m_timer_tmp ~= nil then
    GetInst("MiniUIScheduler"):unreg(self.ctrl.m_timer_tmp)
  end
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function inductionFrameCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.title_top_Btn_close, UIEventType_Click, function(obj, context)
    self:saveData2Container()
    self:onClear()
    GetInst("MiniUIManager"):CloseUI("inductionFrameAutoGen")
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainPage_List_left, UIEventType_ClickItem, function(obj, context)
    if GetClientInfo():isPC() then
      self:mainPage_List_left_ClickItem(obj, context, false)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainPage_List_left, UIEventType_RightClickItem, function(obj, context)
    if GetClientInfo():isPC() then
      self:mainPage_List_left_ClickItem(obj, context, true)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.mainPage_List_left, "GList.itemRenderer", function(comp, idx, obj)
    table.insert(self.LeftObj, obj)
    self:RenderLeftItemNode(idx, obj)
    if GetClientInfo():isMobile() then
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
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainPage_List_right, UIEventType_ClickItem, function(obj, context)
    if GetClientInfo():isPC() then
      self:mainPage_List_right_ClickItem(obj, context, false)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainPage_List_right, UIEventType_RightClickItem, function(obj, context)
    if GetClientInfo():isPC() then
      self:mainPage_List_right_ClickItem(obj, context, true)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.mainPage_List_right, "GList.itemRenderer", function(comp, idx, obj)
    table.insert(self.RightObj, obj)
    self:RenderRightItemNode(idx, obj)
    if GetClientInfo():isMobile() then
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
        self:MouseRollOver(self.rightIndex, obj)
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
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainPage_slider_grip, UIEventType_TouchMove, function(obj, context)
    self:OnTouchMove(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainPage_right_arrow, UIEventType_Click, function(obj, context)
    self:arrowBtnClick(obj, context, false)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainPage_left_arrow, UIEventType_Click, function(obj, context)
    self:arrowBtnClick(obj, context, true)
  end)
end

function inductionFrameCtrl:GetBackPackItemsData()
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

function inductionFrameCtrl:MouseRollOver(index, obj)
  self.schId = GetInst("MiniUIScheduler"):regGloabel(function()
    obj = tolua.cast(obj, "miniui.GComponent")
    if obj then
      local clickIndex = obj:getCustomData() or 0
      local itemId = ClientBackpack:getGridItem(index + clickIndex)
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
    KeyBoardEventWithBox(context:GetParamData(), index + clickIndex)
    inductionFrameAutoGen:updateItem()
  end)
end

function inductionFrameCtrl:MouseRollOut()
  if self.schId then
    GetInst("MiniUIScheduler"):unreg(self.schId)
    self.schId = nil
  end
  if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") and not GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame").altKeyDown then
    GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame"):onClose()
  end
  UnsubscribeGameEvent(nil, GameEventType.PCKeyDownEvent, self.KeyEvent)
end

function inductionFrameCtrl:mainPage_List_left_ClickItem(obj, context, isRight)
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
  local boxMaxNum = self.view.widgets.mainPage_List_right:getNumItems()
  local MaxStack = ClientBackpack:getGridMaxStack(BACKPACK_START_INDEX + clickIndex)
  local item = obj:getChild("item")
  local itemId = ClientBackpack:getGridItem(MOUSE_PICKITEM_INDEX)
  if shiftPress == true then
    local empty_cell = -1
    for i = 1, boxMaxNum do
      local itemBox = ClientBackpack:getGridItem(self.rightIndex + i - 1)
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
        elseif MaxStack < rightNum + numBackPack then
          local tmp_movenum = MaxStack - rightNum
          if 0 < tmp_movenum then
            CurMainPlayer:moveItem(BACKPACK_START_INDEX + clickIndex, self.rightIndex + i - 1, tmp_movenum)
            self:GetBackPackItemsData()
            self:RenderRightItemNode(i - 1, self.RightObj[i])
            self:RenderLeftItemNode(BACKPACK_START_INDEX + clickIndex, obj)
          end
        end
      end
    end
    local leftNum = ClientBackpack:getGridNum(BACKPACK_START_INDEX + clickIndex)
    if 0 < leftNum and empty_cell ~= -1 then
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

function inductionFrameCtrl:mainPage_List_right_ClickItem(obj, context, isRight)
  local obj = tolua.cast(context:getData(), "miniui.GComponent")
  local itemNode = tolua.cast(context:getData(), "miniui.GObject")
  local clickIndex = itemNode:getCustomData() or 0
  local itemBox = ClientBackpack:getGridItem(self.rightIndex + clickIndex)
  local data = context:getDataValue()
  local shiftPress = data.shift
  local numBox = 0
  if 0 < itemBox then
    numBox = ClientBackpack:getGridNum(self.rightIndex + clickIndex)
  end
  local MaxStack = ClientBackpack:getGridMaxStack(self.rightIndex + clickIndex)
  local boxMaxNum = self.view.widgets.mainPage_List_right:getNumItems()
  local item = obj:getChild("item")
  local itemId = ClientBackpack:getGridItem(MOUSE_PICKITEM_INDEX)
  if shiftPress == true then
    local empty_cell = -1
    for i = 1, BackpackMaxNum do
      local itemBackPack = ClientBackpack:getGridItem(BACKPACK_START_INDEX + i - 1)
      if itemBackPack == 0 and empty_cell == -1 then
        empty_cell = i
      end
      if itemBackPack == itemBox and 0 < itemBox then
        local leftNum = ClientBackpack:getGridNum(BACKPACK_START_INDEX + i - 1)
        if MaxStack >= leftNum + numBox then
          CurMainPlayer:moveItem(self.rightIndex + clickIndex, BACKPACK_START_INDEX + i - 1, leftNum)
          self:GetBackPackItemsData()
          self:RenderRightItemNode(clickIndex, obj)
          self:RenderLeftItemNode(BACKPACK_START_INDEX + i - 1, self.LeftObj[i])
        elseif MaxStack < leftNum + numBox then
          local tmp_movenum = MaxStack - leftNum
          if 0 < tmp_movenum then
            CurMainPlayer:moveItem(self.rightIndex + clickIndex, BACKPACK_START_INDEX + i - 1, tmp_movenum)
            self:GetBackPackItemsData()
            self:RenderRightItemNode(clickIndex, obj)
            self:RenderLeftItemNode(BACKPACK_START_INDEX + i - 1, self.LeftObj[i])
          end
        end
      end
    end
    local rightNum = ClientBackpack:getGridNum(self.rightIndex + clickIndex)
    if 0 < rightNum and empty_cell ~= -1 then
      CurMainPlayer:moveItem(self.rightIndex + clickIndex, BACKPACK_START_INDEX + empty_cell - 1, rightNum)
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
    CurMainPlayer:moveItem(self.rightIndex + clickIndex, MOUSE_PICKITEM_INDEX, numBox)
    self:RenderRightItemNode(clickIndex, obj)
    return
  end
  local movenum = ClientBackpack:getGridNum(MOUSE_PICKITEM_INDEX)
  if isRight == true then
    movenum = 1
  end
  if 0 < itemId and itemBox == 0 then
    CurMainPlayer:moveItem(MOUSE_PICKITEM_INDEX, self.rightIndex + clickIndex, movenum)
    self:RenderRightItemNode(clickIndex, obj)
    return
  end
  if 0 < itemId and itemBox == itemId then
    if MaxStack >= movenum + numBox then
      CurMainPlayer:moveItem(MOUSE_PICKITEM_INDEX, self.rightIndex + clickIndex, movenum)
    elseif MaxStack < movenum + numBox then
      local tmp_movenum = MaxStack - numBox
      if 0 < tmp_movenum then
        CurMainPlayer:moveItem(MOUSE_PICKITEM_INDEX, self.rightIndex + clickIndex, tmp_movenum)
      else
        CurMainPlayer:swapItem(MOUSE_PICKITEM_INDEX, self.rightIndex + clickIndex)
      end
    end
    self:RenderRightItemNode(clickIndex, obj)
    return
  end
  if 0 < itemId and 0 < itemBox then
    CurMainPlayer:swapItem(MOUSE_PICKITEM_INDEX, self.rightIndex + clickIndex)
    self:RenderRightItemNode(clickIndex, obj)
  end
end

function inductionFrameCtrl:mainPage_List_left_TouchItem_Begin(obj, context)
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

function inductionFrameCtrl:mainPage_List_right_TouchItem_Begin(obj, context)
  if self.view.widgets.progressBar_item:isVisible() == true then
    return
  end
  self.view.widgets.progressBar_item:setVisible(false)
  self.view.widgets.text_progressBar:setVisible(false)
  self.view.widgets.text_progressBar:setText("")
  local clickIndex = obj:getCustomData() or 0
  local itemBox = ClientBackpack:getGridItem(self.rightIndex + clickIndex)
  local numBox = 0
  if 0 < itemBox then
    numBox = ClientBackpack:getGridNum(self.rightIndex + clickIndex)
  end
  if itemBox == 0 or numBox == 1 then
    return
  end
  self.view.widgets.progressBar_item:setMax(numBox)
  self.view.widgets.progressBar_item:setMin(1)
  local itemName = ClientBackpack:getGridItemName(self.rightIndex + clickIndex)
  local MaxStack = ClientBackpack:getGridMaxStack(self.rightIndex + clickIndex)
  self.view.widgets.progressBar_item:setValue(0)
  if MaxStack == 1 then
    return
  end
  local globalpos = obj:localToGlobal({0, 0})
  
  local function __update()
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

function inductionFrameCtrl:mainPage_List_left_TouchItem_End(obj, context)
  self.view.widgets.progressBar_item:setVisible(false)
  self.view.widgets.text_progressBar:setVisible(false)
  local movenum = self.view.widgets.progressBar_item:getValue()
  local boxMaxNum = self.view.widgets.mainPage_List_right:getNumItems()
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
    local itemBox = ClientBackpack:getGridItem(self.rightIndex + i - 1)
    if itemBox == 0 and empty_cell == -1 then
      empty_cell = i
    end
    if movenum == 0 then
      break
    end
    if itemBackPack == itemBox and itemBox ~= 0 then
      local MaxStack = ClientBackpack:getGridMaxStack(self.rightIndex + i - 1)
      local rightNum = ClientBackpack:getGridNum(self.rightIndex + i - 1)
      if MaxStack >= rightNum + movenum then
        if CurWorld:isGodMode() then
          CurMainPlayer:storeItem(BACKPACK_START_INDEX + clickIndex, movenum)
        else
          CurMainPlayer:moveItem(BACKPACK_START_INDEX + clickIndex, self.rightIndex + i - 1, movenum)
        end
        self:GetBackPackItemsData()
        self:RenderRightItemNode(i - 1, self.RightObj[i])
        self:RenderLeftItemNode(BACKPACK_START_INDEX + clickIndex, obj)
        movenum = 0
      elseif MaxStack < rightNum + movenum then
        local tmp_movenum = MaxStack - rightNum
        if 0 < tmp_movenum then
          if CurWorld:isGodMode() then
            CurMainPlayer:storeItem(BACKPACK_START_INDEX + clickIndex, movenum)
            movenum = 0
          else
            CurMainPlayer:moveItem(BACKPACK_START_INDEX + clickIndex, self.rightIndex + i - 1, movenum)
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
    else
      CurMainPlayer:moveItem(BACKPACK_START_INDEX + clickIndex, self.rightIndex + empty_cell - 1, movenum)
    end
    self:GetBackPackItemsData()
    self:RenderRightItemNode(empty_cell - 1, self.RightObj[empty_cell])
    self:RenderLeftItemNode(BACKPACK_START_INDEX + clickIndex, obj)
  end
  self.view.widgets.progressBar_item:setValue(0)
  GetInst("MiniUIScheduler"):unreg(self.m_timer_tmp)
end

function inductionFrameCtrl:mainPage_List_right_TouchItem_End(obj, context)
  self.view.widgets.progressBar_item:setVisible(false)
  self.view.widgets.text_progressBar:setVisible(false)
  local movenum = self.view.widgets.progressBar_item:getValue()
  local boxMaxNum = self.view.widgets.mainPage_List_left:getNumItems()
  local empty_cell = -1
  local clickIndex = obj:getCustomData() or 0
  local itemBox = ClientBackpack:getGridItem(self.rightIndex + clickIndex)
  local numBox = 0
  if itemBox == 0 then
    return
  end
  if 0 < itemBox then
    numBox = ClientBackpack:getGridNum(self.rightIndex + clickIndex)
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
        CurMainPlayer:moveItem(self.rightIndex + clickIndex, ShortcutStartIndex_tmp + i - 1, movenum)
        self:RenderRightItemNode(clickIndex, obj)
        movenum = 0
      elseif MaxStack < leftNum + movenum then
        local tmp_movenum = MaxStack - leftNum
        if 0 < tmp_movenum then
          CurMainPlayer:moveItem(self.rightIndex + clickIndex, ShortcutStartIndex_tmp + i - 1, tmp_movenum)
          self:RenderRightItemNode(clickIndex, obj)
          movenum = movenum - tmp_movenum
        end
      end
    end
  end
  if 0 < movenum and empty_cell ~= -1 then
    CurMainPlayer:moveItem(self.rightIndex + clickIndex, ShortcutStartIndex_tmp + empty_cell - 1, movenum)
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
        CurMainPlayer:moveItem(self.rightIndex + clickIndex, self.leftIndex + i - 1, movenum)
        self:GetBackPackItemsData()
        self:RenderRightItemNode(clickIndex, obj)
        self:RenderLeftItemNode(self.leftIndex + i - 1, self.LeftObj[i])
        movenum = 0
      elseif MaxStack < leftNum + movenum then
        local tmp_movenum = MaxStack - leftNum
        if 0 < tmp_movenum then
          CurMainPlayer:moveItem(self.rightIndex + clickIndex, self.leftIndex + i - 1, tmp_movenum)
          self:GetBackPackItemsData()
          self:RenderRightItemNode(clickIndex, obj)
          self:RenderLeftItemNode(self.leftIndex + i - 1, self.LeftObj[i])
          movenum = movenum - tmp_movenum
        end
      end
    end
  end
  if 0 < movenum and empty_cell ~= -1 then
    CurMainPlayer:moveItem(self.rightIndex + clickIndex, self.leftIndex + empty_cell - 1, movenum)
    self:GetBackPackItemsData()
    self:RenderRightItemNode(clickIndex, obj)
    self:RenderLeftItemNode(self.leftIndex + empty_cell - 1, self.LeftObj[empty_cell])
    movenum = 0
  end
  self.view.widgets.progressBar_item:setValue(0)
  GetInst("MiniUIScheduler"):unreg(self.m_timer_tmp)
end

function inductionFrameCtrl:RenderLeftItemNode(idx, obj)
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
    if IsDyeableBlockLua(self.LeftItem[idx + 1]) and userdata_str ~= "" then
      local defaultid = GetDefaultBlockId(self.LeftItem[idx + 1])
      MiniuiSetItemIcon(defaultid, icon, userdata_str)
      local tempr = 255
      local tempg = 255
      local tempb = 255
      local color = GetColorFromBlockInfo(self.LeftItem[idx + 1], userdata_str)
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
      MiniuiSetItemIcon(self.LeftItem[idx + 1], icon, userdata_str)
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

function inductionFrameCtrl:RenderRightItemNode(idx, obj)
  obj = tolua.cast(obj, "miniui.GComponent")
  local item = obj:getChild("item")
  local icon = item:getChild("icon")
  local num = item:getChild("text_count")
  local showActivateController = item:getController("isActivate")
  showActivateController:setSelectedIndex(0)
  local loader_icon = item:getChild("loader_icon")
  loader_icon:setIcon("ui/mobile/effect/juese_gezi05.png")
  local ge = self.blockInfo[1].body
  local equip_dur = item:getChild("duration_bar")
  if ge ~= nil then
    local baseindex = ge.opencontainer.baseindex
    local itemid = ClientBackpack:getGridItem(SENSOR_START_INDEX + idx)
    local count = ClientBackpack:getGridNum(SENSOR_START_INDEX + idx)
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
      local grid_index = self.rightIndex + idx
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
    local runeCount = ClientBackpack:getRuneNum(self.rightIndex + idx)
    if 0 < runeCount then
      showActivateController:setSelectedIndex(1)
    else
      showActivateController:setSelectedIndex(0)
    end
    local userdata_str = ClientBackpack:getGridUserdataStr(self.rightIndex + idx) or ""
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

function inductionFrameCtrl:arrowBtnClick(obj, context, isLeft)
  local numVal = 0
  if isLeft == true then
    numVal = self.view.widgets.mainPage_slider:getValue()
    if math.floor(numVal) > 1 then
      numVal = numVal - 1
    end
    self.view.widgets.mainPage_slider:setValue(math.floor(numVal))
    self.view.widgets.mainPage_text_right_num_down:setText(tostring(math.floor(numVal)))
  else
    numVal = self.view.widgets.mainPage_slider:getValue()
    if math.floor(numVal) < 32 then
      numVal = numVal + 1
    end
    self.view.widgets.mainPage_slider:setValue(math.floor(numVal))
    self.view.widgets.mainPage_text_right_num_down:setText(tostring(math.floor(numVal)))
  end
end

function inductionFrameCtrl:OnTouchMove(obj, context)
  local numVal = 0
  numVal = self.view.widgets.mainPage_slider:getValue()
  self.view.widgets.mainPage_slider:setValue(math.floor(numVal))
  self.view.widgets.mainPage_text_right_num_down:setText(tostring(math.floor(numVal)))
end

function inductionFrameCtrl:saveData2Container()
  if self.blockInfo[1].body.opencontainer.blockid ~= 1168 then
    return
  end
  local numVal = 0
  numVal = self.view.widgets.mainPage_slider:getValue()
  if OpenContainer and OpenContainer.setSensorValue then
    local numVal = 0
    numVal = self.view.widgets.mainPage_slider:getValue()
    OpenContainer:setSensorValue(numVal)
  end
end

function inductionFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.title_top_Btn_close = self.root:getChildByPath("title_top.btn_close")
  self.widgets.mainPage_List_left = self.root:getChildByPath("mainPage.list_left")
  self.widgets.mainPage_List_right = self.root:getChildByPath("mainPage.list_right")
  self.widgets.mainPage_png_big = self.root:getChildByPath("mainPage.bg_right_up_big")
  self.widgets.mainPage_png_small_up = self.root:getChildByPath("mainPage.bg_right_up_big")
  self.widgets.mainPage_png_small_down = self.root:getChildByPath("mainPage.bg_right_down_small")
  self.widgets.mainPage_slider = self.root:getChildByPath("mainPage.slider_pos")
  self.widgets.mainPage_slider_grip = self.widgets.mainPage_slider:getChild("grip")
  self.widgets.mainPage_left_arrow = self.root:getChildByPath("mainPage.btn_left_arrow")
  self.widgets.mainPage_right_arrow = self.root:getChildByPath("mainPage.btn_right_arrow")
  self.widgets.mainPage_text_right_num_down = self.root:getChildByPath("mainPage.text_right_num_down")
  self.widgets.mainPage_title_left = self.root:getChildByPath("mainPage.title_left")
  self.widgets.mainPage_title_right_up = self.root:getChildByPath("mainPage.title_right_up")
  self.widgets.mainPage_title_right_down = self.root:getChildByPath("mainPage.title_right_down")
  self.widgets.title_top_title = self.root:getChildByPath("title_top.title")
  self.widgets.mainPage_slider:setMouseWheelEnabled(false)
  self.widgets.progressBar_item = self.root:getChildByPath("mainPage.progressBar_item")
  self.widgets.text_progressBar = self.root:getChildByPath("mainPage.text_progressBar")
end
