local MINIUIMessageBox = Class("MINIUIMessageBox")
local instance

function MINIUIMessageBox:GetInst()
  if instance == nil then
    instance = ClassList.MINIUIMessageBox.instance()
  end
  return instance
end

function MINIUIMessageBox:ShowMessageBox(type, title, content, btnNames, node, callBacks, param)
  if not self._messagebox then
    self._messagebox = Window:create()
    self._messagebox:retain()
    UIPackage:addPackage("miniui/miniworld/UIEditor")
    local uiNode = UIPackage:createObject("UIEditor", "MessageBox")
    self._messagebox:setContentPane(uiNode)
    self._messagebox:center()
    self._messagebox:SetFrameStrata(FS_HIGH)
    self._messagebox:SetFrameLevel(3000)
    local pane = self._messagebox:getContentPane()
    local _button_close = pane:getChild("button_close")
    GetInst("MiniUIEventDispatcher"):addEventListener(_button_close, UIEventType_Click, function(obj, content)
      self:HideMessageBox()
    end)
    self._controller = uiNode:getController("type")
  end
  if self._messagebox then
    local pane = self._messagebox:getContentPane()
    local _title = pane:getChild("title")
    local _content = pane:getChild("content")
    local _button_sure = pane:getChild("button_sure")
    local _button_cancel = pane:getChild("button_cancel")
    local _dispatcher = GetInst("MiniUIEventDispatcher")
    if _title and title then
      _title:setText(title)
    end
    if _content then
      _content:setText(content)
    end
    if _button_sure then
      if btnNames and btnNames[1] then
        _button_sure:setTitle(btnNames[1])
      end
      if self._messagebox.btn_sure_key then
        _dispatcher:removeEventListener(_button_sure, self._messagebox.btn_sure_key)
        self._messagebox.btn_sure_key = nil
      end
      self._messagebox.btn_sure_key = _dispatcher:addEventListener(_button_sure, UIEventType_Click, function(obj, content)
        if callBacks and callBacks[1] then
          callBacks[1](node, param)
        end
      end)
    end
    if _button_cancel then
      if btnNames and btnNames[2] then
        _button_cancel:setTitle(btnNames[2])
      end
      if self._messagebox.btn_cancel_key then
        _dispatcher:removeEventListener(_button_cancel, self._messagebox.btn_cancel_key)
        self._messagebox.btn_cancel_key = nil
      end
      self._messagebox.btn_cancel_key = _dispatcher:addEventListener(_button_cancel, UIEventType_Click, function(obj, content)
        if callBacks and callBacks[2] then
          callBacks[2](node, param)
        end
      end)
    end
    if self._controller then
      if 1 == type then
        self._controller:setSelectedIndex(1)
      elseif 2 == type then
        self._controller:setSelectedIndex(0)
      end
    end
    GRoot:getInstance():showPopup(self._messagebox)
  end
end

function MINIUIMessageBox:HideMessageBox()
  if self._messagebox then
    GRoot:getInstance():hidePopup(self._messagebox)
  end
end

function MINIUIMessageBox:ReleaseMessageBox()
  if self._messagebox then
    GRoot:getInstance():hidePopup(self._messagebox)
    self._messagebox:release()
    self._messagebox = nil
  end
end

function MINIUIMessageBox:ShowRenameBox(node, callBack, defaultText, param)
  if not self._renamebox then
    self._renamebox = Window:create()
    self._renamebox:retain()
    self._renamebox:setContentPane(UIPackage:createObject("UIEditor", "RenameBox"))
    self._renamebox:center()
    self._renamebox:SetFrameStrata(FS_HIGH)
    self._renamebox:SetFrameLevel(100)
    local pane = self._renamebox:getContentPane()
    local _button_close = pane:getChild("button_close")
    GetInst("MiniUIEventDispatcher"):addEventListener(_button_close, UIEventType_Click, function(obj, content)
      self:HideRenameBox()
    end)
    local _edit = pane:getChild("edit")
    if _edit then
      GetInst("MiniUIEventDispatcher"):addEventListener(_edit, UIEventType_Exit, function(obj, context)
        if _edit.evKeyChange then
          GetInst("MiniUIEventDispatcher"):removeEventListener(_edit, _edit.evKeyChange)
          _edit.evKeyChange = nil
        end
        if _edit.evKeyLostFocus then
          GetInst("MiniUIEventDispatcher"):removeEventListener(_edit, _edit.evKeyLostFocus)
          _edit.evKeyLostFocus = nil
        end
      end)
    end
  end
  if self._renamebox then
    local pane = self._renamebox:getContentPane()
    local _edit = pane:getChild("edit")
    if _edit then
      if defaultText then
        defaultText = DefMgr:filterString(defaultText)
        _edit:setText(defaultText)
      else
        _edit:setText("")
      end
      if _edit.evKeyChange then
        GetInst("MiniUIEventDispatcher"):removeEventListener(_edit, _edit.evKeyChange)
        _edit.evKeyChange = nil
      end
      _edit.evKeyChange = GetInst("MiniUIEventDispatcher"):addEventListener(_edit, UIEventType_TextChange, function(obj, context)
        local text = _edit:getText()
        text = DefMgr:filterString(text)
        _edit:setText(text)
      end)
      if _edit.evKeyLostFocus then
        GetInst("MiniUIEventDispatcher"):removeEventListener(_edit, _edit.evKeyLostFocus)
        _edit.evKeyLostFocus = nil
      end
      _edit.evKeyLostFocus = GetInst("MiniUIEventDispatcher"):addEventListener(_edit, UIEventType_LostFocus, function(obj, context)
        local text = _edit:getText()
        text = DefMgr:filterString(text)
        _edit:setText(text)
      end)
    end
    local _button_sure = pane:getChild("button_sure")
    if self._renamebox_key then
      GetInst("MiniUIEventDispatcher"):removeEventListener(_button_sure, self._renamebox_key)
      self._renamebox_key = nil
    end
    self._renamebox_key = GetInst("MiniUIEventDispatcher"):addEventListener(_button_sure, UIEventType_Click, function(obj, content)
      self:OnRenameSure(node, callBack, param)
    end)
    GRoot:getInstance():showPopup(self._renamebox)
  end
end

function MINIUIMessageBox:OnRenameSure(node, callBack, param)
  if self._renamebox then
    local pane = self._renamebox:getContentPane()
    local _edit = pane:getChild("edit")
    if _edit then
      local text = _edit:getText()
      text = DefMgr:filterString(text)
      if not text or text == "" then
        ShowGameTips(GetS(100994))
        return
      end
      if callBack then
        callBack(node, text, param)
      end
    end
    self:HideRenameBox()
  end
end

function MINIUIMessageBox:HideRenameBox()
  if self._renamebox then
    GRoot:getInstance():hidePopup(self._renamebox)
  end
end

function MINIUIMessageBox:ReleaseRenameBox()
  if self._renamebox then
    GRoot:getInstance():hidePopup(self._renamebox)
    self._renamebox:release()
    self._renamebox = nil
  end
end
