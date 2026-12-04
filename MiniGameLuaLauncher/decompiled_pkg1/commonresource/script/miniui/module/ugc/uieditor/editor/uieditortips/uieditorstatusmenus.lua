local UIEditorStatusMenus = ClassEx("UIEditorStatusMenus", ClassList.UIEditorBaseNode)

function UIEditorStatusMenus:Init(param)
  self:initData(param)
  self:initUI(param)
end

function UIEditorStatusMenus:initData(param)
  self.parent = param.parent
  self._editorInfo = GetInst("UIEditorInfo")
  self._model = GetInst("UIEditorModelManager"):getCurOpenModel()
  self._multNode = self._model:GetMultNode()
  self._currentIdx = nil
end

function UIEditorStatusMenus:initUI(param)
  local tipRoot = GComponent:create()
  tipRoot:setPosition(0, 0)
  tipRoot:setName("StatusMenus")
  local tipBackground = UIPackage:createObject("UIEditor", "statusMenu")
  tipRoot:addChild(tipBackground)
  self.rootNode = tipRoot
  local content = GComponent:create()
  content:setPosition(0, 0)
  content:setName("tipsContent")
  tipRoot:addChild(content)
  self.content = content
  self.background = tipBackground
  self.parent:addChild(tipRoot)
  self.btn_rename = tipBackground:getChild("btn_rename")
  self.btn_delete = tipBackground:getChild("btn_delete")
  self.rootNode:setTouchable(true)
  self:AddEventListener(self.rootNode, UIEventType_TouchBegin, function(context)
    context:captureTouch()
    context:stopPropagation()
  end)
  self:AddEventListener(self.rootNode, UIEventType_TouchEnd, function(context)
    context:stopPropagation()
  end)
  self:AddEventListener(self.btn_rename, UIEventType_Click, function(context)
    self:OnRenameDown()
  end)
  self:AddEventListener(self.btn_delete, UIEventType_Click, function(context)
    self:OnDeleteDown()
  end)
  self:registerMsg()
  self.rootNode:setVisible(false)
end

function UIEditorStatusMenus:Show(param)
  self._currentIdx = param.index
  self.oldName = param.oldName
  local pos = param.pos
  local size = self.rootNode:getSize()
  local winSize = GRoot:getInstance():getSize()
  local setPos = {
    x = pos.x - 95,
    y = pos.y + 40
  }
  if setPos.y + size.height > winSize.height then
    setPos.y = winSize.height - size.height
  end
  self.rootNode:setPosition(setPos.x, setPos.y)
  self.rootNode:setVisible(true)
end

function UIEditorStatusMenus:OnRenameDown()
  local param = {maxCharLen = 30}
  param.oldText = self.oldName
  
  function param.callBack(text)
    text = ReplaceFilterString(text)
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_pgtate_rename_ctl, {
      stateIndex = self._currentIdx,
      name = text
    })
    return true
  end
  
  GetInst("UGCCommon"):InputTextView(param)
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.hide_treeproperty_popup)
end

function UIEditorStatusMenus:OnDeleteDown()
  local param = {
    text = GetS(100993),
    callBack = function()
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_pgtate_delete, {
        stateIndex = self._model:GetCurrentState()
      })
    end
  }
  GetInst("VisualCodeInterface"):OpenConfirmTip(param)
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.hide_treeproperty_popup)
end

function UIEditorStatusMenus:Hide()
  self.rootNode:setVisible(false)
end

function UIEditorStatusMenus:DoMsgHandler()
  local switch = {}
  return switch
end
