local SceneEditorResourceSetting = ClassEx("SceneEditorResourceSetting")

function SceneEditorResourceSetting:Create(param)
  return ClassList.SceneEditorResourceSetting.new(param)
end

function SceneEditorResourceSetting:Reset()
  GetInst("SceneEditorMsgHandler"):unregByEventTab(self._callFuncTab)
end

function SceneEditorResourceSetting:EventTab()
  local switch = {}
  return switch
end

function SceneEditorResourceSetting:Init(param)
  local parentRoot = param.view.root
  if parentRoot then
    self.root = parentRoot:getChild("setting")
  end
  self.msgHandler = GetInst("SceneEditorMsgHandler")
  self:InitData()
  self:InitUI()
end

function SceneEditorResourceSetting:InitData()
  self.data = {}
  self.data.rankType = 0
  self.data.originType = 0
  self.data.modelType = 0
  self.data.actionType = 0
end

function SceneEditorResourceSetting:ResetData()
  self.data.rankType = 0
  self.data.originType = 0
  self.data.modelType = 0
  self.data.actionType = 0
end

function SceneEditorResourceSetting:InitUI()
  self.url = {}
  self.widgets = {}
  if self.root then
    self.url.item = {}
    local MAX_ITEM_TYPE_NUM = 6
    for index = 1, MAX_ITEM_TYPE_NUM do
      local item = self.root:getChild("item" .. tostring(index))
      if item then
        self.url.item[index] = item:getResourceURL()
      end
    end
    self.widgets.list = self.root:getChild("list")
    self.data.originPos = self.root:getPosition()
    self.data.originListHeigt = self.widgets.list:getHeight()
  end
end

function SceneEditorResourceSetting:Refresh()
  self._callFuncTab = self:EventTab()
  GetInst("SceneEditorMsgHandler"):regByEventTab(self._callFuncTab)
end

function SceneEditorResourceSetting:ShowUI(param)
  self.widgets.list:removeChildren()
  if param and param.viewMenu then
    local height = 0
    if type(param.viewMenu) == "table" then
      for index, value in ipairs(param.viewMenu) do
        if self.url.item[value] then
          local item = self.widgets.list:addItemFromPool(self.url.item[value])
          item:setVisible(true)
          self:InitItem(item, value, index ~= #param.viewMenu, param)
          height = height + item:getHeight()
        end
      end
    elseif type(param.viewMenu) == "num" and self.url.item[param.viewMenu] then
      local item = self.widgets.list:addItemFromPool(self.url.item[param.viewMenu])
      item:setVisible(true)
      self:InitItem(item, param.viewMenu, false, param)
      height = height + item:getHeight()
    end
    self.widgets.list:setHeight(height)
    local cha = height - self.data.originListHeigt
    if cha ~= 0 then
      self.root:setPosition(self.data.originPos.x, self.data.originPos.y - cha)
    end
    self.pageIndex = param.pageIndex
    self.firstClassifyID = param.firstClassifyID
    self.secondClassifyID = param.secondClassifyID
  end
end

function SceneEditorResourceSetting:InitItem(item, type, lineVisible, param)
  if type == 1 then
    local button1 = item:getChild("button1")
    GetInst("MiniUIEventDispatcher"):addEventListener(button1, UIEventType_Click, function(obj, context)
      self:OnRankButtonDown(1, button1)
    end)
    local button2 = item:getChild("button2")
    GetInst("MiniUIEventDispatcher"):addEventListener(button2, UIEventType_Click, function(obj, context)
      self:OnRankButtonDown(2, button2)
    end)
    if param.value and param.value[1] then
      local button = button1
      if param.value[1] == 2 then
        button = button2
      elseif param.value[1] == 1 and self.data.rankType == 2 then
        button = button2
      end
      local select = button:getChild("select")
      if select then
        select:setVisible(true)
      end
    end
  elseif type == 2 then
    for index = 1, 4 do
      local button = item:getChild("button" .. tostring(index))
      GetInst("MiniUIEventDispatcher"):addEventListener(button, UIEventType_Click, function(obj, context)
        self:OnOriginButtonDown(index, button)
      end)
      if param.value and param.value[2] then
        local bShow = false
        if self.data.originType == 0 and param.value[2] == index then
          bShow = true
        elseif self.data.originType == index then
          bShow = true
        end
        local select = button:getChild("select")
        if select then
          select:setVisible(bShow)
        end
      end
    end
  elseif type == 3 then
    for index = 1, 6 do
      local button = item:getChild("button" .. tostring(index))
      GetInst("MiniUIEventDispatcher"):addEventListener(button, UIEventType_Click, function(obj, context)
        self:OnModelButtonDown(index, button)
      end)
      if param.value and param.value[3] then
        local bShow = false
        if self.data.modelType == 0 and param.value[3] == index then
          bShow = true
        elseif self.data.modelType == index then
          bShow = true
        end
        local select = button:getChild("select")
        if select then
          select:setVisible(bShow)
        end
      end
    end
  elseif type == 4 then
    for index = 1, 3 do
      local button = item:getChild("button" .. tostring(index))
      GetInst("MiniUIEventDispatcher"):addEventListener(button, UIEventType_Click, function(obj, context)
        self:OnActionButtonDown(index, button)
      end)
      if param.value and param.value[4] then
        local bShow = false
        if self.data.actionType == 0 and param.value[4] == index then
          bShow = true
        elseif self.data.actionType == index then
          bShow = true
        end
        local select = button:getChild("select")
        if select then
          select:setVisible(bShow)
        end
      end
    end
  elseif type == 5 then
    local switch = item:getChild("switch")
    GetInst("MiniUIEventDispatcher"):addEventListener(switch, UIEventType_Changed, function(obj, context)
      self:OnSwitchChanged(switch)
    end)
    if switch and param.value then
      switch:setSelected(param.value[5])
    end
  elseif type == 6 and param and param.value[6] then
    self:ShowInfo(item, param.value[6])
  end
  local line = item:getChild("line")
  if line then
    line:setVisible(lineVisible)
  end
end

function SceneEditorResourceSetting:OnRankButtonDown(type, button)
  self:CloseAllButtonHighlight(button)
  local select = button:getChild("select")
  if select then
    select:setVisible(true)
  end
  local param = {}
  param.type = type
  param.page = self.pageIndex
  param.firstClassify = self.firstClassifyID
  self.msgHandler:dispatcher(SceneEditorResourceDef.event.setting_ui_sort, param)
  self.data.rankType = type
end

function SceneEditorResourceSetting:OnOriginButtonDown(type, button)
  self:CloseAllButtonHighlight(button)
  local select = button:getChild("select")
  if select then
    select:setVisible(true)
  end
  local param = {}
  param.type = type
  param.page = self.pageIndex
  param.firstClassify = self.firstClassifyID
  self.msgHandler:dispatcher(SceneEditorResourceDef.event.setting_pluginpkg_changed, param)
  self.data.originType = type
end

function SceneEditorResourceSetting:OnModelButtonDown(type, button)
  self:CloseAllButtonHighlight(button)
  local select = button:getChild("select")
  if select then
    select:setVisible(true)
  end
  local param = {}
  param.type = type
  param.page = self.pageIndex
  param.firstClassify = self.firstClassifyID
  self.msgHandler:dispatcher(SceneEditorResourceDef.event.setting_model_changed, param)
  self.data.modelType = type
end

function SceneEditorResourceSetting:OnActionButtonDown(type, button)
  self:CloseAllButtonHighlight(button)
  local select = button:getChild("select")
  if select then
    select:setVisible(true)
  end
  local param = {}
  param.type = type
  param.page = self.pageIndex
  param.firstClassify = self.firstClassifyID
  self.msgHandler:dispatcher(SceneEditorResourceDef.event.setting_action_changed, param)
  self.data.actionType = type
end

function SceneEditorResourceSetting:CloseAllButtonHighlight(button)
  local parent = button:getParent()
  if parent then
    local children = parent:getChildren()
    for _, child in ipairs(children) do
      if child.getChild then
        local select = child:getChild("select")
        if select then
          select:setVisible(false)
        end
      end
    end
  end
end

function SceneEditorResourceSetting:OnSwitchChanged(switch)
  local controller = switch:getController("button")
  local switchValue = false
  if controller then
    local index = controller:getSelectedIndex()
    if index == 1 or index == 3 then
      switchValue = false
    elseif index == 2 or index == 4 then
      switchValue = true
    end
  end
  local message = switchValue and SceneEditorUIDef.common.close_preview or SceneEditorUIDef.common.open_preview
  self.msgHandler:dispatcher(message)
  self.msgHandler:dispatcher(SceneEditorUIDef.common.switch_preview, not switchValue)
end

function SceneEditorResourceSetting:ShowInfo(item, text)
  if item then
    local content = item:getChild("content")
    if content and text then
      content:setText(GenerateUBBStr(text))
    end
  end
end
