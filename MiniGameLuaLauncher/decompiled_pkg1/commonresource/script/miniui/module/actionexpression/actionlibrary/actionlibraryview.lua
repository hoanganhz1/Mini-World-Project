local actionLibraryView = Class("actionLibraryView", ClassList.UIBaseView)

function actionLibraryView:Create(param)
  return ClassList.actionLibraryView.new(param)
end

function actionLibraryView:Init(param)
  self.super:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.root:SetFrameStrata(FS_BACKGROUND)
  self.root:SetFrameLevel(1000)
end

function actionLibraryView:InitView()
  self.comp_actionTips = self.root:getChild("comp_actionTips")
end

function actionLibraryView:Refresh()
  self:RefreshActionShortCutBtn()
  self:RefreshActionLibraryList()
end

function actionLibraryView:RefreshActionShortCutBtn()
  local MAX_ACTION_CUT_NUM = GetInst("actionExpressionManager"):GetMaxActionCutNum()
  local ActionShortCutTable = GetInst("actionExpressionManager"):GetActionShortCutTable()
  for i = 1, MAX_ACTION_CUT_NUM do
    local btn_expressionShortcut = self.root:getChild("btn_expressionShortcut" .. i)
    local icon = btn_expressionShortcut:getChildByPath("ld_icon")
    icon:setIcon("ui/animact/" .. ActionShortCutTable[i].icon .. ".png")
    local lbl_num = btn_expressionShortcut:getChild("lbl_num")
    if GetInst("actionExpressionManager"):isPC() then
      lbl_num:setVisible(true)
      lbl_num:setText("ctrl+" .. i)
    else
      lbl_num:setVisible(false)
    end
    if btn_expressionShortcut.bindKey then
      GetInst("MiniUIEventDispatcher"):removeEventListener(btn_expressionShortcut, btn_expressionShortcut.bindKey)
    end
    btn_expressionShortcut.bindKey = GetInst("MiniUIEventDispatcher"):addEventListener(btn_expressionShortcut, UIEventType_Click, function(obj, context)
      local ctrl = GetInst("MiniUIManager"):GetCtrl("actionLibrary")
      if ctrl and ctrl.ActionShortCutButton_OnClick then
        ctrl:ActionShortCutButton_OnClick(i)
      end
    end)
  end
end

function actionLibraryView:RefreshCell(data, cell)
  local icon = cell:getChild("ld_icon")
  local check = cell:getChild("bg_check")
  local tick = cell:getChild("btn_tick")
  check:setVisible(false)
  icon:setIcon("ui/animact/" .. data.icon .. ".png")
  local MAX_ACTION_CUT_NUM = GetInst("actionExpressionManager"):GetMaxActionCutNum()
  local ActionShortCutTable = GetInst("actionExpressionManager"):GetActionShortCutTable()
  for i = 1, MAX_ACTION_CUT_NUM do
    if ActionShortCutTable[i].ActID == data.ActID then
      tick:setVisible(true)
      break
    else
      tick:setVisible(false)
    end
  end
end

function actionLibraryView:RefreshActionLibraryList()
  local ActionLibraryTable = GetInst("actionExpressionManager"):GetActionLibraryTable()
  local count = #ActionLibraryTable
  local list = self.widgets.list_select
  GetInst("MiniUIComponents"):clearCallback(list, "GList.itemRenderer")
  GetInst("MiniUIComponents"):setCallback(list, "GList.itemRenderer", function(comp, idx, obj)
    idx = idx + 1
    local cell = tolua.cast(obj, "miniui.GButton")
    cell:setCustomData({
      idx = tonumber(idx)
    })
    self:RefreshCell(ActionLibraryTable[idx], cell)
    if cell.bindKey then
      GetInst("MiniUIEventDispatcher"):removeEventListener(cell, cell.bindKey)
    end
    cell.bindKey = GetInst("MiniUIEventDispatcher"):addEventListener(cell, UIEventType_Click, function(obj, context)
      local ctrl = GetInst("MiniUIManager"):GetCtrl("actionLibrary")
      if ctrl and ctrl.ActionLibraryButtonOnClick then
        ctrl:ActionLibraryButtonOnClick(idx)
      end
    end)
    if GetInst("actionExpressionManager"):isPC() then
      if cell.rollOverKey then
        GetInst("MiniUIEventDispatcher"):removeEventListener(cell, cell.rollOverKey)
      end
      cell.rollOverKey = GetInst("MiniUIEventDispatcher"):addEventListener(cell, UIEventType_RollOver, function(obj, context)
        self:SetActionTips(cell, idx)
      end)
      if cell.rollOutKey then
        GetInst("MiniUIEventDispatcher"):removeEventListener(cell, cell.rollOutKey)
      end
      cell.rollOutKey = GetInst("MiniUIEventDispatcher"):addEventListener(cell, UIEventType_RollOut, function(obj, context)
        self.comp_actionTips:setVisible(false)
      end)
    else
      if cell.touchBeginKey then
        GetInst("MiniUIEventDispatcher"):removeEventListener(cell, cell.touchBeginKey)
      end
      cell.touchBeginKey = GetInst("MiniUIEventDispatcher"):addEventListener(cell, UIEventType_TouchBegin, function(obj, context)
        list:getScrollPane():setTouchable(false)
        if self.mouseDownscheduler then
          GetInst("MiniUIScheduler"):unreg(self.mouseDownscheduler)
          self.mouseDownscheduler = nil
        end
        self.mouseDownscheduler = GetInst("MiniUIScheduler"):regPrivate(list, function()
          self:SetActionTips(cell, idx)
        end, 0.5, 0, nil, false)
      end)
      if cell.touchEndKey then
        GetInst("MiniUIEventDispatcher"):removeEventListener(cell, cell.touchEndKey)
      end
      cell.touchEndKey = GetInst("MiniUIEventDispatcher"):addEventListener(cell, UIEventType_TouchEnd, function(obj, context)
        list:getScrollPane():setTouchable(true)
        self.comp_actionTips:setVisible(false)
        if self.mouseDownscheduler then
          GetInst("MiniUIScheduler"):unreg(self.mouseDownscheduler)
          self.mouseDownscheduler = nil
        end
      end)
    end
  end)
  list:setVirtual()
  list:setNumItems(count)
end

function actionLibraryView:SetActionTips(obj, idx)
  local ld_icon = self.comp_actionTips:getChild("ld_icon")
  local lbl_name = self.comp_actionTips:getChild("lbl_name")
  local lbl_desc = self.comp_actionTips:getChild("lbl_desc")
  local ActionLibraryTable = GetInst("actionExpressionManager"):GetActionLibraryTable()
  local info = ActionLibraryTable[idx]
  ld_icon:setIcon("ui/animact/" .. info.icon .. ".png")
  lbl_name:setText(info.Name)
  lbl_desc:setText(info.Desc)
  self.comp_actionTips:setVisible(true)
  local pos = obj:localToGlobal({x = 0, y = 0})
  local localPos = self.root:localToGlobal({0, 0})
  local offset = {x = -200, y = 95}
  self.comp_actionTips:setPosition(pos.x - localPos.x + offset.x, pos.y - localPos.y + offset.y)
end

function actionLibraryView:doFlash(index)
  local btn_expressionShortcut = self.root:getChild("btn_expressionShortcut" .. index)
  if not btn_expressionShortcut then
    return
  end
  local check = btn_expressionShortcut:getChildByPath("bg_check")
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
  check:setVisible(false)
  self.schedulerKey = GetInst("MiniUIScheduler"):regPrivate(check, function()
    check:setVisible(not check:isVisible())
  end, 0.1, 5, nil, false)
end

return actionLibraryView
