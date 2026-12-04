local GuideSkipDialogView = Class("GuideSkipDialogView", ClassList.MiniUICommonNodeClass)
F12_RELOAD("GuideSkipDialogView")

local function _DebugGuideLog(...)
  DebugGuideLog("GuideSkipDialogView", ...)
end

function GuideSkipDialogView:isAllowLogicClick()
  local current = os.time()
  if self.clickTime and current <= self.clickTime + 0.1 then
    return false
  end
  self.clickTime = current
  return true
end

function GuideSkipDialogView:init(_param)
  _DebugGuideLog("onLoad-begin")
  self.clickTime = nil
  self.listenerList = {}
  if _param.confrim and _param.confrim.uiName then
    self.btn_confirm = self.rootNode:getChildByPath(_param.confrim.uiName)
  else
    self.btn_confirm = self.rootNode:getChildByPath("btn_confirm")
  end
  if _param.cancel and _param.cancel.uiName then
    self.btn_cancel = self.rootNode:getChildByPath(_param.cancel.uiName)
  else
    self.btn_cancel = self.rootNode:getChildByPath("btn_cancel")
  end
  if _param.content and _param.content.uiName then
    self.text_content = self.rootNode:getChildByPath(_param.content.uiName)
  else
    self.text_content = self.rootNode:getChildByPath("text_content")
  end
  if self.text_content then
    if _param.content and _param.content.contentStr and type(_param.content.contentStr) == "string" then
      self.text_content:setText(_param.content.contentStr)
    end
  else
    error("[GuideSkipDialogView]text_content is nil")
  end
  if self.btn_confirm then
    local key = GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_confirm, UIEventType_Click, function()
      if self:isAllowLogicClick() then
        self.owner:doConfirm()
      end
    end)
    table.insert(self.listenerList, {
      key = key,
      obj = self.btn_confirm
    })
  else
    error("[GuideSkipDialogView]btn_confirm is nil")
  end
  if self.btn_cancel then
    local key = GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_cancel, UIEventType_Click, function()
      if self:isAllowLogicClick() then
        self.owner:doCancel()
      end
    end)
    table.insert(self.listenerList, {
      key = key,
      obj = self.btn_cancel
    })
  else
    error("[GuideSkipDialogView]btn_cancel is nil")
  end
end

function GuideSkipDialogView:onRemove()
  for i, v in ipairs(self.listenerList) do
    GetInst("MiniUIEventDispatcher"):removeEventListener(v.obj, v.key)
  end
end
