local SceneEditorShortcutModel = Class("SceneEditorShortcutModel")

function SceneEditorShortcutModel:Create(param)
  return ClassList.SceneEditorShortcutModel.new(param)
end

function SceneEditorShortcutModel:Init(param)
  self.data = {}
  self.data.onePageItemNum = 8
  self.data.maxPageNum = 3
  self.data.girdSize = self.data.onePageItemNum * self.data.maxPageNum
  self.data.curCheckedItemId = 0
  self.data.mouseHoldTime = 0.1
  self.data.holdStateOnePageDeltaX = 25
  self.data.rolling = false
  self.data.pagePanelStateEnum = {
    MOUSE_UP = 0,
    MOUSE_DOWN = 1,
    MOUSE_DOWN_HOLD = 2
  }
  self.data.shortcutState = {SS_NORMAL = 0, SS_BACKPACK = 1}
  self.data.pagePanelCurState = self.data.pagePanelStateEnum.MOUSE_UP
  self.data.curShortcutState = self.data.shortcutState.SS_NORMAL
  self.data.resourcePoolMouseEnterItemID = nil
  self.data.curShowAddEmptyItemIndex = nil
  self.data.curSelectBackpackItemId = nil
end

function SceneEditorShortcutModel:GetNum()
  return self.data.onePageItemNum * self.data.maxPageNum
end

function SceneEditorShortcutModel:PageNumClamp(page)
  if page < 0 then
    return self.data.maxPageNum - 1
  end
  if page >= self.data.maxPageNum then
    return page % self.data.maxPageNum
  end
  return page
end
