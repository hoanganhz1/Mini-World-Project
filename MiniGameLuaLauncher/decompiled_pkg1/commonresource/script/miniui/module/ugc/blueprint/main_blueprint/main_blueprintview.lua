local main_blueprintView = Class("main_blueprintView", ClassList.UIBaseView)

function main_blueprintView:Create(param)
  return ClassList.main_blueprintView.new(param)
end

function main_blueprintView:Init(param)
  self.super:Init(param)
end

function main_blueprintView:InitView()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.root, UIEventType_Click, function(obj, context)
    context:preventDefault()
    context:stopPropagation()
  end, true)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.btn_make, UIEventType_Click, function(obj, context)
    if self.BlueprintFrameMakeBtn_OnClick then
      self:BlueprintFrameMakeBtn_OnClick()
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.text_input, UIEventType_LostFocus, function(obj, context)
    if self.InputEditLostFocus then
      self:InputEditLostFocus(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.text_input, UIEventType_GainFocus, function(obj, context)
    if self.InputEditGainFocus then
      self:InputEditGainFocus(obj, context)
    end
  end)
  local arrow_n = self.root:getChild("n16")
  arrow_n:setFillAmount(0)
end

function main_blueprintView:BackpackAttribChange_Event()
  local arrow_n = self.root:getChild("n16")
  arrow_n:setFillAmount(OpenContainer:getAttrib(0))
end

function main_blueprintView:BackpackChange_Event()
  local ge = GameEventQue:getCurEvent()
  local grid_index = ge.body.backpack.grid_index
  if grid_index >= BACKPACK_START_INDEX and grid_index < BACKPACK_START_INDEX + 1008 then
    self:BlueprintUpdateMaterial()
  elseif grid_index >= BLUEPRINT_START_INDEX and grid_index < BLUEPRINT_START_INDEX + 2 then
    self:BlueprintUpdateResult(grid_index)
    self:BlueprintEnableMakeBtn()
    self:BlueprintUpdateMaterial()
  end
end

function main_blueprintView:BlueprintUpdateMaterial()
  Log("Blueprint_UpdateMaterial:")
  local t_furnaceStuff = {}
  local t_furnaceFuel = {}
  local resBlockId = 11806
  for i = 1, BACK_PACK_GRID_MAX do
    local grid_index = BACKPACK_START_INDEX + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    local itemdef = ItemDefCsv:get(itemId)
    if itemId == resBlockId and itemdef then
      table.insert(t_furnaceStuff, grid_index)
    end
  end
  local maxCount = ClientBackpack:getShortcutGridCount()
  for i = 1, maxCount do
    local grid_index = ClientBackpack:getShortcutStartIndex() + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    local itemdef = ItemDefCsv:get(itemId)
    if itemId == resBlockId and itemdef then
      table.insert(t_furnaceStuff, grid_index)
    end
  end
  local childrenNum = self.widgets.list_top:getNumItems()
  if childrenNum and type(childrenNum) == "number" then
    for i = 1, childrenNum do
      local stuffItem = self.widgets.list_top:getChildAt(i - 1)
      local stuffItemIcon = stuffItem:getChild("loader_item")
      if i <= #t_furnaceStuff then
        stuffItem:setCustomData({
          grid_index = t_furnaceStuff[i] + 1
        })
        local itemid = ClientBackpack:getGridItem(t_furnaceStuff[i])
        if itemid == 0 then
          stuffItemIcon:setVisible(false)
          return
        end
        stuffItemIcon:setVisible(true)
        MiniuiSetItemIcon(itemid, stuffItemIcon)
      else
        stuffItem:setCustomData({grid_index = 0})
        stuffItemIcon:setVisible(false)
      end
    end
  end
end

function main_blueprintView:BlueprintUpdateResult(grid_index)
  for i = 1, 2 do
    local furnaceItem = self.root:getChild("sheet_item" .. i)
    local icon = furnaceItem:getChild("loader_item")
    local itemid = ClientBackpack:getGridItem(BLUEPRINT_START_INDEX + i - 1)
    if itemid == 0 then
      icon:setVisible(false)
    else
      icon:setVisible(true)
      MiniuiSetItemIcon(itemid, icon)
    end
  end
end

function main_blueprintView:BlueprintEnableMakeBtn()
  Log("Blueprint_EnableMakeBtn:")
  local itemid1 = ClientBackpack:getGridItem(BLUEPRINT_START_INDEX)
  local itemid2 = ClientBackpack:getGridItem(BLUEPRINT_START_INDEX + 1)
  local sheetName = self.root:getChildByPath("ilb_name.ilb_text"):getText()
  local btnMake = self.root:getChild("btn_make")
  local titleMake = btnMake:getChild("title")
  if 0 ~= itemid1 and 0 == itemid2 and sheetName and 0 < string.len(sheetName) then
    btnMake:setGrayed(false)
    titleMake:setColor({
      r = 55,
      g = 54,
      b = 51
    })
  else
    titleMake:setColor({
      r = 128,
      g = 128,
      b = 128
    })
    btnMake:setGrayed(true)
  end
end

function main_blueprintView:BlueprintFrame_OnShow()
  self:BlueprintUpdateMaterial()
  self:BlueprintUpdateResult()
  self:BlueprintEnableMakeBtn()
end

function main_blueprintView:BlueprintFrame_OnHide()
  ClientCurGame:setOperateUI(false)
  CurMainPlayer:closeContainer()
  UIFrameMgr:setCurEditBox(nil)
end

function main_blueprintView:BlueprintFrameMakeBtn_OnClick()
  Log("BlueprintFrameMakeBtn_OnClick:")
  local sheetName = self.root:getChildByPath("ilb_name.ilb_text"):getText()
  Log("sheetName = " .. sheetName)
  if CheckFilterString(sheetName) then
    ShowGameTips(GetS(121), 3)
    return
  end
  if sheetName and string.len(sheetName) > 0 then
    Log("111:")
    if OpenContainer then
      Log("OK:")
      OpenContainer:StartWorking(sheetName, AccountManager:getNickName())
    else
      Log("Error:")
    end
  else
  end
end

function main_blueprintView:InputEditLostFocus()
  local text = DefMgr:filterString(self.widgets.text_input:getText(), false)
  self.widgets.text_input:setText(text)
  self:BlueprintEnableMakeBtn()
end

function main_blueprintView:InputEditGainFocus()
  self:BlueprintEnableMakeBtn()
end
