local actionLibraryCtrl = Class("actionLibraryCtrl", ClassList.UIBaseCtrl)

function actionLibraryCtrl:Create(param)
  return ClassList.actionLibraryCtrl.new(param)
end

function actionLibraryCtrl:Init(param)
  self.super:Init(param)
end

function actionLibraryCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function actionLibraryCtrl:Refresh()
  self.super:Refresh()
  setCanShowTips_PC(false)
  self.currentSelectActionShortBan = 0
  self.currentSelectActionLibrary = 0
  self.view:Refresh()
end

function actionLibraryCtrl:Reset()
  self.super:Reset()
  setCanShowTips_PC(true)
end

function actionLibraryCtrl:FGUIHandleEvent(eventName)
end

function actionLibraryCtrl:OnClose()
  GetInst("MiniUIManager"):CloseUI("actionLibraryAutoGen", true)
end

function actionLibraryCtrl:Btn_closeClick()
  self:OnClose()
  GetInst("actionExpressionManager"):OpenActionExpression()
end

function actionLibraryCtrl:Btn_emptyClick()
  self:OnClose()
end

function actionLibraryCtrl:OpenCheckCursorScheduler()
  self:CloseCheckCursorScheduler()
  local ActionLibraryTable = GetInst("actionExpressionManager"):GetActionLibraryTable()
  if not ActionLibraryTable[self.currentSelectActionLibrary] then
    return
  end
  local comp_touchItem = self.view.root:getChild("comp_touchItem")
  local ld_icon = comp_touchItem:getChild("ld_icon")
  ld_icon:setIcon("ui/animact/" .. ActionLibraryTable[self.currentSelectActionLibrary].icon .. ".png")
  self.checkCursorScheduler = GetInst("MiniUIScheduler"):regPrivate(comp_touchItem, function()
    local cursorPosX = GetCursorPosX() / UIFrameMgr:GetScreenScaleX()
    local cursorPosY = GetCursorPosY() / UIFrameMgr:GetScreenScaleY()
    local offset = {x = -50, y = -50}
    comp_touchItem:setPosition(cursorPosX + offset.x, cursorPosY + offset.y)
    comp_touchItem:setVisible(true)
  end, 0.01, -1)
end

function actionLibraryCtrl:CloseCheckCursorScheduler()
  if self.checkCursorScheduler then
    GetInst("MiniUIScheduler"):unreg(self.checkCursorScheduler)
    self.checkCursorScheduler = nil
  end
end

function actionLibraryCtrl:ActionLibraryButtonOnClick(index)
  local items = self.view.widgets.list_select:getChildren()
  for i, v in ipairs(items or {}) do
    local cell = tolua.cast(v, "miniui.GButton")
    local check = cell:getChild("bg_check")
    local customData = cell:getCustomData()
    if customData.idx == index then
      check:setVisible(true)
    else
      check:setVisible(false)
    end
  end
  self.currentSelectActionLibrary = index
  local ActionLibraryTable = GetInst("actionExpressionManager"):GetActionLibraryTable()
  if GetInst("actionExpressionManager"):isPC() then
    self:OpenCheckCursorScheduler()
  end
end

function actionLibraryCtrl:ActionShortCutButton_OnClick(index)
  local MAX_ACTION_CUT_NUM = GetInst("actionExpressionManager"):GetMaxActionCutNum()
  local ActionShortCutTable = GetInst("actionExpressionManager"):GetActionShortCutTable()
  local ActionLibraryTable = GetInst("actionExpressionManager"):GetActionLibraryTable()
  local UserActionSetData = GetInst("actionExpressionManager"):GetUserActionSetData()
  local curCheck
  for i = 1, MAX_ACTION_CUT_NUM do
    local btn_expressionShortcut = self.view.root:getChild("btn_expressionShortcut" .. i)
    local check = btn_expressionShortcut:getChildByPath("bg_check")
    if i == index then
      check:setVisible(true)
      curCheck = check
    else
      check:setVisible(false)
    end
  end
  local beforeSelectActionShortBan = self.currentSelectActionShortBan
  self.currentSelectActionShortBan = index
  if self.currentSelectActionLibrary ~= 0 then
    if curCheck then
      curCheck:setVisible(false)
    end
    if GetInst("actionExpressionManager"):isPC() then
      self:CloseCheckCursorScheduler()
      local comp_touchItem = self.view.root:getChild("comp_touchItem")
      comp_touchItem:setVisible(false)
    end
    for i = 1, MAX_ACTION_CUT_NUM do
      if ActionLibraryTable[self.currentSelectActionLibrary].ActID == ActionShortCutTable[i].ActID then
        self.view:RefreshActionShortCutBtn()
        self.view:RefreshActionLibraryList()
        self.view:doFlash(i)
        self.currentSelectActionLibrary = 0
        self.currentSelectActionShortBan = 0
        return
      end
    end
    ActionShortCutTable[index] = ActionLibraryTable[self.currentSelectActionLibrary]
    for i = 1, MAX_ACTION_CUT_NUM do
      UserActionSetData[i] = ActionShortCutTable[i].ID
    end
    self.view:RefreshActionShortCutBtn()
    self.view:RefreshActionLibraryList()
    self.view:doFlash(self.currentSelectActionShortBan)
    setkv("user_action_set", UserActionSetData)
    self.currentSelectActionLibrary = 0
    self.currentSelectActionShortBan = 0
  elseif beforeSelectActionShortBan ~= 0 and self.currentSelectActionShortBan ~= 0 then
    local tempTable1 = ActionShortCutTable[self.currentSelectActionShortBan]
    local tempTable2 = ActionShortCutTable[beforeSelectActionShortBan]
    ActionShortCutTable[self.currentSelectActionShortBan] = tempTable2
    ActionShortCutTable[beforeSelectActionShortBan] = tempTable1
    for i = 1, MAX_ACTION_CUT_NUM do
      UserActionSetData[i] = ActionShortCutTable[i].ID
    end
    setkv("user_action_set", UserActionSetData)
    beforeSelectActionShortBan = 0
    self.currentSelectActionShortBan = 0
    self.view:RefreshActionShortCutBtn()
  end
end

return actionLibraryCtrl
