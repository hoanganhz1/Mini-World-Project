local InstructionParserFramePageAutoGen = Class("InstructionParserFramePageAutoGen", ClassList.MiniUICommonNodeClass)
local InstructionParserFramePageCtrl, InstructionParserFramePageModel, InstructionParserFramePageView = GetInst("MiniUIManager"):GetMVC("InstructionParserFramePageAutoGen")
local INSTRUCTION_PARSER_GRID_MAX = 30

function InstructionParserFramePageAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("InstructionParserFramePageAutoGen", {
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
end

function InstructionParserFramePageAutoGen:onShow()
  self.ctrl:UpdateInstructionParserFramePage()
  self.ctrl:Refresh()
end

function InstructionParserFramePageAutoGen:onHide()
  self.ctrl:Reset()
end

function InstructionParserFramePageAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function InstructionParserFramePageCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.CloseBTN, UIEventType_Click, function(obj, context)
    GetInst("MiniUIManager"):CloseUI("InstructionParserFramePageAutoGen")
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.SlotList, UIEventType_ClickItem, function(obj, context)
    self:SlotListClickItem(obj, context)
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.SlotList, "GList.itemRenderer", function(comp, idx, obj)
    self:UpdateInstructionParserFramePage()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.BottomSlotList, UIEventType_ClickItem, function(obj, context)
    self:BottomSlotListClickItem(obj, context)
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.BottomSlotList, "GList.itemRenderer", function(comp, idx, obj)
    self:UpdateInstructionParserFramePage()
  end)
end

function InstructionParserFramePageView:GetHandleNodes()
  self.widgets = {}
  self.widgets.CloseBTN = self.root:getChildByPath("gp_Head.btn_close")
  self.widgets.SlotList = self.root:getChild("list_SlotList")
  self.widgets.BottomSlotList = self.root:getChild("list_BottomSlotList")
  self.widgets.FrameName = self.root:getChildByPath("gp_Head.title")
  self.widgets.UpTitle = self.root:getChild("lbl_TitleTips")
  self.widgets.BottomTitle = self.root:getChild("lbl_TitleTips")
end

function InstructionParserFramePageCtrl:_Init()
end

function InstructionParserFramePageCtrl:UpdateInstructionParserFramePage()
  if not ClientBackpack then
    return
  end
  local InstructionTitle, InstructionValue, InstructionTable, InstructionSwitchTable, grid, str
  local t_InstructionStuff = {}
  for i = 1, INSTRUCTION_PARSER_GRID_MAX do
    local grid_index = BACKPACK_START_INDEX + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    if itemId == 11809 then
      table.insert(t_InstructionStuff, grid_index)
    end
  end
  local maxCount = ClientBackpack:getShortcutGridCount()
  for i = 1, maxCount do
    local grid_index = ClientBackpack:getShortcutStartIndex() + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    if itemId == 11809 then
      table.insert(t_InstructionStuff, grid_index)
    end
  end
  for i = 1, INSTRUCTION_PARSER_GRID_MAX do
    local stuffItem = self.view.widgets.SlotList:getChildAt(i - 1)
    local stuffItemIcon = stuffItem:getChild("ld_Icon")
    local stuffItemNum = stuffItem:getChild("lbl_CountText")
    local stuffItemName = stuffItem:getChild("lbl_Name")
    if i <= #t_InstructionStuff then
      grid = CurMainPlayer:getBackPack():index2Grid(t_InstructionStuff[i])
      str = grid:getUserdataStr()
      InstructionTitle, InstructionValue, InstructionTable, InstructionSwitchTable = InstructionParse(str)
      if InstructionTitle ~= "" then
        stuffItemName:setText(InstructionTitle)
      else
        stuffItemName:setText(GetS(1127))
      end
      stuffItemName:setVisible(true)
      stuffItemNum:setText("")
      local tex = MiniuiGetModelIconParams(11809)
      local tex1 = MiniuiGetItemIconTexture(11809)
      if tex then
        stuffItemIcon:setTexture(tex)
      else
        stuffItemIcon:setTexture(tex1)
      end
      stuffItemIcon:setVisible(true)
      stuffItem:setCustomData(t_InstructionStuff[i])
    else
      stuffItemNum:setVisible(false)
      stuffItemNum:setText("")
      stuffItemName:setVisible(false)
      stuffItemName:setText("")
      stuffItem:setCustomData(0)
      stuffItemIcon:setVisible(false)
    end
  end
  for i = 1, 4 do
    local fuelItem = self.view.widgets.BottomSlotList:getChildAt(2 * (i - 1))
    local fuelItemIcon = fuelItem:getChild("ld_Icon")
    local fuelItemNum = fuelItem:getChild("lbl_CountText")
    local fuelItemName = fuelItem:getChild("lbl_Name")
    if 0 < ClientBackpack:getGridItem(24999 + i) then
      grid = CurMainPlayer:getBackPack():index2Grid(24999 + i)
      str = grid:getUserdataStr()
      InstructionTitle, InstructionValue, InstructionTable, InstructionSwitchTable = InstructionParse(str)
      if InstructionTitle ~= "" then
        fuelItemName:setText(InstructionTitle)
      else
        fuelItemName:setText(GetS(1127))
      end
      fuelItemName:setVisible(true)
      local tex = MiniuiGetModelIconParams(11809)
      local tex1 = MiniuiGetItemIconTexture(11809)
      if tex then
        fuelItemIcon:setTexture(tex)
      else
        fuelItemIcon:setTexture(tex1)
      end
      fuelItemIcon:setVisible(true)
      fuelItem:setCustomData(24999 + i)
    else
      fuelItemName:setVisible(false)
      fuelItemName:setText("")
      fuelItemNum:setVisible(false)
      fuelItemNum:setText("")
      fuelItem:setCustomData(0)
      fuelItemIcon:setVisible(false)
    end
  end
end

function InstructionParserFramePageCtrl:MoveToBottom(grid_index)
  for i = 1, 4 do
    if ClientBackpack:getGridItem(24999 + i) == 0 then
      CurMainPlayer:swapItem(grid_index, 24999 + i)
      self:UpdateInstructionParserFramePage()
      return
    end
  end
end

function InstructionParserFramePageCtrl:MoveToUp(grid_index)
  local itemId = ClientBackpack:getGridItem(grid_index)
  local num = ClientBackpack:getGridNum(grid_index)
  if itemId < 1 then
    return
  end
  if CurWorld:isGodMode() then
    local index = ClientBackpack:getEmptyShortcutIndex()
    if index ~= -1 then
      CurMainPlayer:moveItem(grid_index, index, 1)
      self:UpdateInstructionParserFramePage()
      return
    end
    ShowGameTips(GetS(3245), 3)
  else
    BackPackAddItem(grid_index, num, 1)
  end
  self:UpdateInstructionParserFramePage()
end

function InstructionParserFramePageCtrl:SlotListClickItem(obj, context)
  local obj = tolua.cast(context:getData(), "miniui.GComponent")
  local grid_index = obj:getCustomData()
  if grid_index == 0 then
    return
  end
  self:MoveToBottom(grid_index)
end

function InstructionParserFramePageCtrl:BottomSlotListClickItem(obj, context)
  local obj = tolua.cast(context:getData(), "miniui.GComponent")
  local grid_index = obj:getCustomData()
  if grid_index == 0 then
    return
  end
  self:MoveToUp(grid_index)
end
