local PropertyLogic = ClassEx("PropertyLogic", ClassList.UIEditorBaseNode)

function PropertyLogic:Init(param)
  if type(param) ~= "table" then
    return
  end
  if not param.rootNode then
    return
  end
  if type(param.model) ~= "table" and type(param.model.data) ~= "table" then
    return
  end
  if tolua.type(param.rootNode) ~= "miniui.GComponent" then
    return
  end
  self.PlatformTypeStr = {
    GetS(120011),
    GetS(120012),
    GetS(120013)
  }
  self.EditboxLimitStr = {
    {
      idx = UGCENUM.KEYBOARDTYPE.KT_ANY,
      title = GetS(120008)
    },
    {
      idx = UGCENUM.KEYBOARDTYPE.KT_NUMERIC,
      title = GetS(120009)
    },
    {
      idx = UGCENUM.KEYBOARDTYPE.KT_LETTER,
      title = GetS(120010)
    }
  }
  self.model = param.model
  self.rootNode = param.rootNode
  self:InitData()
  self:InitUI()
  self:InitBtnListener()
  self:registerMsg()
end

function PropertyLogic:InitData()
end

function PropertyLogic:InitUI()
  if not self.rootNode then
    return
  end
  if type(self.rootNode.getChild) ~= "function" then
    return
  end
  GetInst("UGCCommon"):SetScrollPaneAndroidParam(self.rootNode)
  self.widgets = {}
  local itemObjId = self.rootNode:getChild("item_objid")
  if not itemObjId then
    return
  end
  self.widgets.itemObjId = itemObjId
  local objIdItem = itemObjId:getChild("item")
  if not objIdItem then
    return
  end
  self.widgets.objIdItem = objIdItem
  local copyObjidBtn = objIdItem:getChild("btn")
  if copyObjidBtn then
    self.widgets.copyObjidBtn = copyObjidBtn
  end
  local itemPlatfVisibleSet = self.rootNode:getChild("item_set_show")
  if not itemPlatfVisibleSet then
    return
  end
  self.widgets.itemPlatfVisibleSet = itemPlatfVisibleSet
  self:UpdateTitle(itemPlatfVisibleSet, GetS(6132))
  local platfVisibleItem = itemPlatfVisibleSet:getChild("outline")
  if not platfVisibleItem then
    return
  end
  self.widgets.platfVisibleItem = platfVisibleItem
  self:UpdateNameTxt(platfVisibleItem, GetS(12573))
  self:UpdateControllerIndex(platfVisibleItem, "isLabel", 1)
  local platfSelectBtn = platfVisibleItem:getChild("btn")
  if platfSelectBtn then
    self.widgets.platfSelectBtn = platfSelectBtn
  end
  local curSelectPlatfTxt = platfVisibleItem:getChild("text")
  if curSelectPlatfTxt then
    self.widgets.curSelectPlatfTxt = curSelectPlatfTxt
  end
  local itemInputSet = self.rootNode:getChild("item_set_editbox")
  if not itemInputSet then
    return
  end
  self.widgets.itemInputSet = itemInputSet
  self:UpdateTitle(itemInputSet, GetS(120007))
  local inputSetItem = itemInputSet:getChild("outline")
  if not inputSetItem then
    return
  end
  self.widgets.inputSetItem = inputSetItem
  self:UpdateNameTxt(inputSetItem, GetS(100958))
  self:UpdateControllerIndex(inputSetItem, "isLabel", 1)
  local inputSetBtn = inputSetItem:getChild("btn")
  if inputSetBtn then
    self.widgets.inputSetBtn = inputSetBtn
  end
  local curSelectInputTxt = inputSetItem:getChild("text")
  if curSelectInputTxt then
    self.widgets.curSelectInputTxt = curSelectInputTxt
  end
  local itemShortcutKeySet = self.rootNode:getChild("item_set_shortcutkey")
  if not itemShortcutKeySet then
    return
  end
  self.widgets.itemShortcutKeySet = itemShortcutKeySet
  local shortcutKeyItem = itemShortcutKeySet:getChild("n31")
  if not shortcutKeyItem then
    return
  end
  local shortcutKeyEditbox = shortcutKeyItem:getChild("n7")
  if shortcutKeyEditbox then
    self.widgets.shortcutKeyEditbox = shortcutKeyEditbox
  end
  local itemSync = self.rootNode:getChild("item_sync")
  if not itemSync then
    return
  end
  self.widgets.itemSync = itemSync
  local syncStateItem = itemSync:getChild("item")
  if not syncStateItem then
    return
  end
  local syncBtn = syncStateItem:getChild("btn")
  if syncBtn then
    self.widgets.syncBtn = syncBtn
  end
  local syncEnableIcon = syncStateItem:getChild("n1")
  if syncEnableIcon then
    self.widgets.syncEnableIcon = syncEnableIcon
  end
  local syncUnEnableIcon = syncStateItem:getChild("n2")
  if syncUnEnableIcon then
    self.widgets.syncUnEnableIcon = syncUnEnableIcon
  end
end

function PropertyLogic:InitBtnListener()
  if type(self.widgets) ~= "table" then
    return
  end
  if self.widgets.copyObjidBtn then
    self:AddEventListener(self.widgets.copyObjidBtn, UIEventType_Click, function(context)
      if type(self.data) ~= "table" then
        return
      end
      if self.data.id == nil then
        return
      end
      local uiidStr = self.data.id
      if type(uiidStr) ~= "string" then
        uiidStr = tostring(uiidStr)
      end
      GetClientInfo():clickCopy(uiidStr)
      ShowGameTipsWithoutFilter(GetS(13061))
    end)
  end
  if self.widgets.platfSelectBtn then
    self:AddEventListener(self.widgets.platfSelectBtn, UIEventType_Click, function(context)
      local rootGlobalPos = self.rootNode:localToGlobal({x = 0, y = 0})
      local offsetX = rootGlobalPos.x
      local rootWidth = self.rootNode:getWidth()
      if self.rootNode:isPivotAsAnchor() then
        local pivot = self.rootNode:getPivot()
        rootWidth = rootWidth * (1 - pivot.x)
      end
      offsetX = offsetX + rootWidth
      local itemGlobalPos = self.widgets.platfVisibleItem:localToGlobal({x = 0, y = 0})
      local offsetY = itemGlobalPos.y
      local itemHeight = self.widgets.platfVisibleItem:getHeight()
      if self.widgets.platfVisibleItem:isPivotAsAnchor() then
        local pivot = self.widgets.platfVisibleItem:getPivot()
        itemHeight = itemHeight * (1 - pivot.y)
      end
      offsetY = offsetY + itemHeight
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.quick_btn_show_platform_set, {
        pos = {x = offsetX, y = offsetY},
        isRightAlign = true
      })
    end)
  end
  if self.widgets.inputSetBtn then
    self:AddEventListener(self.widgets.inputSetBtn, UIEventType_Click, function(context)
      local rootGlobalPos = self.rootNode:localToGlobal({x = 0, y = 0})
      local offsetX = rootGlobalPos.x
      local rootWidth = self.rootNode:getWidth()
      if self.rootNode:isPivotAsAnchor() then
        local pivot = self.rootNode:getPivot()
        rootWidth = rootWidth * (1 - pivot.x)
      end
      offsetX = offsetX + rootWidth
      local itemGlobalPos = self.widgets.inputSetItem:localToGlobal({x = 0, y = 0})
      local offsetY = itemGlobalPos.y
      local itemHeight = self.widgets.inputSetItem:getHeight()
      if self.widgets.inputSetItem:isPivotAsAnchor() then
        local pivot = self.widgets.inputSetItem:getPivot()
        itemHeight = itemHeight * (1 - pivot.y)
      end
      offsetY = offsetY + itemHeight
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.quick_btn_show_inputlimite_set, {
        pos = {x = offsetX, y = offsetY},
        isRightAlign = true
      })
    end)
  end
  if self.widgets.syncBtn then
    self:AddEventListener(self.widgets.syncBtn, UIEventType_Click, function(context)
      if type(self.data) ~= "table" then
        return
      end
      if self.data.id == nil then
        return
      end
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_pgtate_node_syn, {
        id = self.data.id
      })
    end)
  end
  if self.widgets.shortcutKeyEditbox then
    self:AddEventListener(self.widgets.shortcutKeyEditbox, UIEventType_GainFocus, function(context)
    end)
    self:AddEventListener(self.widgets.shortcutKeyEditbox, UIEventType_LostFocus, function(context)
      local textStr = self.widgets.shortcutKeyEditbox:getText()
      local numberStr = string.byte(textStr)
      local keyCodeNumber = tonumber(numberStr)
      if keyCodeNumber and 97 <= keyCodeNumber and keyCodeNumber <= 122 then
        local str = string.char(keyCodeNumber - 32)
        self.widgets.shortcutKeyEditbox:setText(str)
      elseif keyCodeNumber and 65 <= keyCodeNumber and keyCodeNumber <= 90 then
        keyCodeNumber = keyCodeNumber + 32
      end
      if keyCodeNumber and keyCodeNumber >= InputKeyCode.SDLK_a and keyCodeNumber <= InputKeyCode.SDLK_z then
        self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_btn_key_bind_ctl, keyCodeNumber)
      end
      if "" == textStr then
        self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_btn_key_bind_ctl, 0)
      end
    end)
  end
end

function PropertyLogic:UpdateTitle(parent, titleName)
  if tolua.type(parent) ~= "miniui.GComponent" then
    return
  end
  local titleNode = parent:getChild("title")
  if tolua.type(titleNode) ~= "miniui.GBasicTextField" then
    return
  end
  titleNode:setText(titleName)
end

function PropertyLogic:UpdateNameTxt(parent, name)
  if not parent or type(parent.getChild) ~= "function" then
    return
  end
  local nameTxtNode = parent:getChild("name_txt")
  if tolua.type(nameTxtNode) ~= "miniui.GBasicTextField" then
    return
  end
  nameTxtNode:setText(name)
end

function PropertyLogic:UpdateControllerIndex(comp, controllerName, index)
  if tolua.type(comp) ~= "miniui.GComponent" then
    return
  end
  if type(controllerName) ~= "string" or #controllerName == 0 then
    return
  end
  if type(index) ~= "number" then
    return
  end
  if index < 0 then
    return
  end
  local controller = comp:getController(controllerName)
  if not controller then
    return
  end
  local pageCount = controller:getPageCount()
  if index >= pageCount then
    return
  end
  controller:setSelectedIndex(index)
end

function PropertyLogic:Show(param)
  if not self.rootNode then
    return
  end
  if type(self.model) ~= "table" then
    return
  end
  if type(param.data) ~= "table" then
    return
  end
  self.data = param.data
  if type(param.componentType) == "number" then
    self.compType = param.componentType
  end
  self.rootNode:setVisible(true)
  if self.widgets.objIdItem then
    self:UpdateNameTxt(self.widgets.objIdItem, self.data.id)
  end
  self:UpdateItemVisible()
  self:UpdateSyncState()
  self:UpdatePlatVisibleTxt()
  self:UpdateEditboxLimitTxt()
  self:UpdateShortcutTxt()
end

function PropertyLogic:UpdateItemVisible()
  if type(self.compType) ~= "number" then
    return
  end
  if self.compType == UICOMPONENT_LABEL or self.compType == UICOMPONENT_TEXTURE then
    if self.widgets.itemShortcutKeySet then
      self.widgets.itemShortcutKeySet:setVisible(false)
      self.widgets.itemShortcutKeySet:setY(0)
    end
    if self.widgets.itemInputSet then
      self.widgets.itemInputSet:setVisible(false)
      self.widgets.itemInputSet:setY(0)
    end
  elseif self.compType == UICOMPONENT_INPUT then
    if self.widgets.itemShortcutKeySet then
      self.widgets.itemShortcutKeySet:setVisible(false)
      self.widgets.itemShortcutKeySet:setY(0)
    end
    if self.widgets.itemInputSet then
      self.widgets.itemInputSet:setVisible(true)
    end
  elseif self.compType == UICOMPONENT_BUTTON then
    if self.widgets.itemShortcutKeySet then
      self.widgets.itemShortcutKeySet:setVisible(true)
    end
    if self.widgets.itemInputSet then
      self.widgets.itemInputSet:setVisible(false)
      self.widgets.itemInputSet:setY(0)
    end
  end
end

function PropertyLogic:UpdatePlatVisibleTxt()
  if type(self.data) ~= "table" then
    return
  end
  if type(self.data.attrs) ~= "table" then
    return
  end
  if not self.widgets.curSelectPlatfTxt then
    return
  end
  local platVisibleIndex = self.data.attrs.platformShow
  if type(platVisibleIndex) ~= "number" then
    return
  end
  if platVisibleIndex > #self.PlatformTypeStr then
    return
  end
  local curPlatTypeStr = self.PlatformTypeStr[platVisibleIndex + 1]
  self.widgets.curSelectPlatfTxt:setText(curPlatTypeStr)
end

function PropertyLogic:UpdateEditboxLimitTxt()
  if type(self.data) ~= "table" then
    return
  end
  if type(self.data.attrs) ~= "table" then
    return
  end
  local keyboardType = self.data.attrs.keyboardType
  if type(keyboardType) ~= "number" then
    return
  end
  if not self.widgets.curSelectInputTxt then
    return
  end
  if #self.EditboxLimitStr == 0 then
    return
  end
  local curKeyboardTypeStr
  for _, value in ipairs(self.EditboxLimitStr) do
    if value.idx == keyboardType then
      curKeyboardTypeStr = value.title
    end
  end
  if curKeyboardTypeStr then
    self.widgets.curSelectInputTxt:setText(curKeyboardTypeStr)
  end
end

function PropertyLogic:UpdateSyncState()
  if not self.widgets.syncBtn then
    return
  end
  if not self.widgets.syncEnableIcon then
    return
  end
  if not self.widgets.syncUnEnableIcon then
    return
  end
  local allStates = self.model:GetAllStates()
  local isSyncEnable = allStates and 1 < #allStates
  self.widgets.syncBtn:setTouchable(isSyncEnable)
  self.widgets.syncEnableIcon:setVisible(isSyncEnable)
  self.widgets.syncUnEnableIcon:setVisible(not isSyncEnable)
end

function PropertyLogic:UpdateShortcutTxt()
  if type(self.model) ~= "table" then
    return
  end
  if type(self.model.getCurrentNodeData) ~= "function" then
    return
  end
  if type(self.model.getNodeBindKey) ~= "function" then
    return
  end
  if not self.widgets.shortcutKeyEditbox then
    return
  end
  local nodeData = self.model:getCurrentNodeData()
  local keyCode = self.model:getNodeBindKey(nodeData.id)
  if type(keyCode) ~= "number" then
    return
  end
  if keyCode <= 0 then
    self.widgets.shortcutKeyEditbox:setText("")
    return
  end
  local alphabet = string.char(keyCode)
  self.widgets.shortcutKeyEditbox:setText(alphabet)
end

function PropertyLogic:Hide()
  if not self.rootNode then
    return
  end
  self.rootNode:setVisible(false)
end

function PropertyLogic:Remove()
end

function PropertyLogic:DoMsgHandler()
  local switch = {
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_platform_show] = function(eventName, param)
      if type(param) ~= "number" then
        return
      end
      if param > #self.PlatformTypeStr then
        return
      end
      local curPlatTypeStr = self.PlatformTypeStr[param + 1]
      self.widgets.curSelectPlatfTxt:setText(curPlatTypeStr)
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_keyboardtype_ctl] = function(eventName, param)
      if type(param) ~= "number" then
        return
      end
      if not self.widgets.curSelectInputTxt then
        return
      end
      if #self.EditboxLimitStr == 0 then
        return
      end
      local curKeyboardTypeStr
      for _, value in ipairs(self.EditboxLimitStr) do
        if value.idx == param then
          curKeyboardTypeStr = value.title
        end
      end
      if curKeyboardTypeStr then
        self.widgets.curSelectInputTxt:setText(curKeyboardTypeStr)
      end
    end
  }
  return switch
end
