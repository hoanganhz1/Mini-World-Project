local InspectorMainView = Class("InspectorMainView", ClassList.UIBaseView)
local fold_type = {hide = 1, show = 2}

function InspectorMainView:Create(param)
  return ClassList.InspectorMainView.new(param)
end

function InspectorMainView:Init(param)
  self.super:Init(param)
end

function InspectorMainView:InitView()
  self.controller = self.root:getController("c1")
  self.root:setPosition(959, 100)
  self.createComponentFunc = {
    [ScriptParamType.Number] = InspectorMainView.CreateNumberItem,
    [ScriptParamType.String] = InspectorMainView.CreateStringItem,
    [ScriptParamType.Bool] = InspectorMainView.CreateBoolItem,
    [ScriptParamType.Array] = InspectorMainView.CreateArrayItem,
    [ScriptParamType.Vec2] = InspectorMainView.CreateVec2Item,
    [ScriptParamType.Vec3] = InspectorMainView.CreateVec3Item,
    [ScriptParamType.Color] = InspectorMainView.CreateColorItem,
    [ScriptParamType.Node] = InspectorMainView.CreateNodeItem,
    [ScriptParamType.Enum] = InspectorMainView.CreateEnumItem,
    [ScriptParamType.Size] = InspectorMainView.CreateSizeItem,
    [ScriptParamType.Rect] = InspectorMainView.CreateRectItem
  }
  self.type_list = {
    "attr_int",
    "attr_bool",
    "attr_vec2",
    "attr_vec3",
    "attr_rect",
    "attr_node",
    "attr_color",
    "attr_array",
    "attr_enum"
  }
  self.project_type_list = {
    "array",
    "number",
    "string"
  }
  self.components = {}
  self.attrNodes = {}
  self.componentPool = {}
  self.ItemPool = {}
  self.shieldList = {}
  self.init_item_num = 8
  self:ShowEmpty()
  self:InitPool()
end

function InspectorMainView:onRemove()
  for i, v in ipairs(self.componentPool) do
    v.node:release()
  end
  for i, v in ipairs(self.type_list) do
    if self.ItemPool[v] then
      for i, v in ipairs(self.ItemPool[v]) do
        v.node:release()
      end
    end
  end
  self.components = {}
  self.attrNodes = {}
  self.componentPool = {}
  self.ItemPool = {}
  self.shieldList = {}
end

function InspectorMainView:InitPool()
  for i = 1, self.init_item_num do
    local compent_item = UIPackage:createObject("ugc_inspector", "compent_item")
    compent_item:retain()
    table.insert(self.componentPool, {
      node = compent_item,
      is_use = false,
      index = i
    })
  end
  for _, v in ipairs(self.type_list) do
    if not self.ItemPool[v] then
      self.ItemPool[v] = {}
    end
    for i = 1, self.init_item_num do
      local attr_item = UIPackage:createObject("ugc_inspector", v)
      attr_item:retain()
      table.insert(self.ItemPool[v], {
        node = attr_item,
        is_use = false,
        index = i
      })
    end
  end
end

function InspectorMainView:CreateComponentItem(parent)
  if not parent then
    return
  end
  for i, v in ipairs(self.componentPool) do
    if not v.is_use then
      parent:addChild(v.node)
      v.is_use = true
      table.insert(self.components, v)
      return v
    end
  end
  local compent_item = UIPackage:createObject("ugc_inspector", "compent_item")
  compent_item:retain()
  local componentData = {
    node = compent_item,
    is_use = false,
    index = #self.componentPool + 1
  }
  table.insert(self.componentPool, componentData)
  table.insert(self.components, componentData)
  return componentData
end

function InspectorMainView:IsInTable(name, table)
  for k, v in ipairs(table) do
    if v == name then
      return true
    end
  end
  return false
end

function InspectorMainView:CreateAttrItem(parent, name)
  if not parent then
    return
  end
  if not self:IsInTable(name, self.type_list) then
    return
  end
  for i, v in ipairs(self.ItemPool[name]) do
    if not v.is_use then
      parent:addChild(v.node)
      v.is_use = true
      table.insert(self.attrNodes, v)
      return v
    end
  end
  local attr_item = UIPackage:createObject("ugc_inspector", name)
  attr_item:retain()
  local attrData = {
    node = attr_item,
    is_use = true,
    index = #self.ItemPool[name] + 1
  }
  table.insert(self.ItemPool[name], attrData)
  table.insert(self.attrNodes, attrData)
  parent:addChild(attr_item)
  return attrData
end

function InspectorMainView:ShowEmpty()
  self.controller:setSelectedIndex(0)
end

function InspectorMainView:FreshView(node)
  if not node then
    self:ShowEmpty()
    SceneEditorUIInterface:HideInspector()
    return
  end
  SceneEditorUIInterface:ShowInspector()
  self.nodeId = node.Id
  self.controller:setSelectedIndex(1)
  self:FreshName(node.Id or "undifined")
  self:FreshComponent(node.ComponentList)
end

function InspectorMainView:FreshName(name)
  self.widgets.text_name:setText(name)
end

function InspectorMainView:FreshComponent(componentList)
  if not componentList then
    return
  end
  self:ResetComponents()
  self:ResetAttrNodeList()
  self:GetShieldList(componentList)
  self.componentList = componentList
  self.widgets.list_component:removeChildren()
  for index, component in ipairs(componentList) do
    self:CreateComponentNode(component)
  end
end

function InspectorMainView:GetShieldList(componentList)
  self.shieldList = {}
  for index, component in ipairs(componentList) do
    local params = component.ScriptParam or {}
    local id = component.Id
    self.shieldList[id] = {}
    for key, complexData in pairs(params) do
      if complexData.type == ScriptParamType.Enum and complexData.shield and complexData.shield[complexData.default] then
        for i, v in ipairs(complexData.shield[complexData.default]) do
          table.insert(self.shieldList[id], v)
        end
      end
    end
  end
end

function InspectorMainView:ResetComponents()
  for i, v in ipairs(self.components) do
    v.is_use = false
    if #self.componentPool > self.init_item_num then
      v.node:release()
      table.remove(self.componentPool, v.index)
    end
  end
  self.components = {}
end

function InspectorMainView:ResetAttrNodeList()
  for i, v in ipairs(self.attrNodes) do
    v.is_use = false
    if #self.ItemPool > self.init_item_num * 2 then
      v.node:release()
      table.remove(self.ItemPool, v.index)
    end
  end
  self.attrNodes = {}
end

function InspectorMainView:CreateComponentNode(component)
  local data = self:CreateComponentItem(self.widgets.list_component)
  local node = data.node
  local btn_fold = node:getChild("btn_fold")
  if btn_fold.event_key then
    GetInst("MiniUIEventDispatcher"):clearCallback(btn_fold.event_key)
  end
  btn_fold.eventKey = GetInst("MiniUIEventDispatcher"):addEventListener(btn_fold, UIEventType_Click, function(obj, context)
    if node.foldType == fold_type.show then
      node.foldType = fold_type.hide
      node:setSize(310, 30)
    else
      node.foldType = fold_type.show
      node:setSize(310, node.totalSize or 0)
    end
  end)
  self:FreshComponentNode(data.node, component)
end

function InspectorMainView:FreshComponentNode(node, component)
  local list_attribute = node:getChild("list_attribute")
  list_attribute:removeChildren()
  node:getChild("text_name"):setText(component.Name)
  local params = component.ScriptParam or {}
  local id = component.Id
  local height = 33
  for key, complexData in pairs(params) do
    if not self:IsInTable(key, self.shieldList[id] or {}) then
      local createFunc = self.createComponentFunc[complexData.type]
      if createFunc then
        local tmpData = table.clone(complexData)
        height = height + createFunc(self, id, list_attribute, key, tmpData)
      end
    end
  end
  node:setSize(310, height)
  node.totalSize = height
  node.foldType = fold_type.show
end

function InspectorMainView:onEditLostFocus(id, key, oldValue, newValue)
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.inspector.data_modify, {
    id = id,
    key = key,
    oldValue = oldValue,
    newValue = newValue
  })
end

function InspectorMainView:CreateNumberItem(id, parent, key, data)
  local value = data.default
  local attr_item = self:CreateAttrItem(parent, "attr_int").node
  attr_item:getChild("text_name"):setText(key)
  local text_edit = attr_item:getChild("text_edit")
  text_edit:setText(value)
  attr_item.tag = key
  if text_edit.eventKey then
    GetInst("MiniUIEventDispatcher"):clearCallback(text_edit.eventKey)
  end
  text_edit.eventKey = GetInst("MiniUIEventDispatcher"):addEventListener(text_edit, UIEventType_LostFocus, function(obj, context)
    local newValue = obj:getText()
    newValue = tonumber(newValue) or 0
    if newValue ~= value then
      local tmpData = table.clone(data)
      tmpData.default = newValue
      self:onEditLostFocus(id, key, data, tmpData)
    end
  end)
  return 30
end

function InspectorMainView:CreateStringItem(id, parent, key, data)
  local value = data.default
  local attr_item = self:CreateAttrItem(parent, "attr_int").node
  attr_item:getChild("text_name"):setText(key)
  local text_edit = attr_item:getChild("text_edit")
  text_edit:setText(value)
  if text_edit.eventKey then
    GetInst("MiniUIEventDispatcher"):clearCallback(text_edit.eventKey)
  end
  text_edit.eventKey = GetInst("MiniUIEventDispatcher"):addEventListener(text_edit, UIEventType_LostFocus, function(obj, context)
    local newValue = obj:getText()
    if newValue ~= value then
      local tmpData = table.clone(data)
      tmpData.default = newValue
      self:onEditLostFocus(id, key, data, tmpData)
    end
  end)
  return 30
end

function InspectorMainView:CreateBoolItem(id, parent, key, data)
  local value = data.default
  local attr_item = self:CreateAttrItem(parent, "attr_bool").node
  attr_item:getChild("text_name"):setText(key)
  local toggleSelect = attr_item:getChild("toggle")
  toggleSelect:setSelected(value)
  if toggleSelect.eventKey then
    GetInst("MiniUIEventDispatcher"):clearCallback(toggleSelect.eventKey)
  end
  toggleSelect.eventKey = GetInst("MiniUIEventDispatcher"):addEventListener(toggleSelect, UIEventType_Click, function(obj, context)
    local newValue = obj:isSelected()
    if newValue ~= value then
      local tmpData = table.clone(data)
      tmpData.default = newValue
      self:onEditLostFocus(id, key, data, tmpData)
    end
  end)
  return 30
end

function InspectorMainView:CreateArrayItem(id, parent, key, data)
  local value = data.default
  local itemType = data.itemType
  local height = 0
  local count = #value
  local attr_item = self:CreateAttrItem(parent, "attr_array").node
  attr_item:getChild("text_name"):setText(key)
  local btn_fold = attr_item:getChild("btn_fold")
  local text_count = attr_item:getChild("text_edit")
  local list_array = attr_item:getChild("list_array")
  text_count:setText(count)
  height = height + 30
  attr_item.totalSize = 30 + count * 30
  attr_item:setSize(310, 30 + count * 30)
  if btn_fold.eventKey then
    GetInst("MiniUIEventDispatcher"):clearCallback(btn_fold.eventKey)
  end
  btn_fold.eventKey = GetInst("MiniUIEventDispatcher"):addEventListener(btn_fold, UIEventType_Click, function(obj, context)
    if attr_item.foldType == fold_type.show then
      attr_item.foldType = fold_type.hide
      attr_item:setSize(310, 30)
    else
      attr_item.foldType = fold_type.show
      attr_item:setSize(310, attr_item.totalSize or 0)
    end
  end)
  if text_count.eventKey then
    GetInst("MiniUIEventDispatcher"):clearCallback(text_count.eventKey)
  end
  text_count.eventKey = GetInst("MiniUIEventDispatcher"):addEventListener(text_count, UIEventType_LostFocus, function(obj, context)
    local newCount = obj:getText()
    newCount = tonumber(newCount) or 0
    newCount = math.max(0, newCount)
    if newCount > count then
      local tmpData = table.clone(data)
      tmpData.default = table.clone(value)
      for i = count, newCount - 1 do
        if itemType == ScriptParamType.Number then
          table.insert(tmpData.default, 0)
        elseif itemType == ScriptParamType.String then
          table.insert(tmpData.default, "")
        end
      end
      self:onEditLostFocus(id, key, data, tmpData)
    elseif newCount < count then
      local tmpData = table.clone(data)
      tmpData.default = {}
      for i = 1, newCount do
        tmpData.default[i] = value[i]
      end
      self:onEditLostFocus(id, key, data, tmpData)
    end
  end)
  list_array:removeChildren()
  for i, v in ipairs(value) do
    if itemType == ScriptParamType.Number or itemType == ScriptParamType.String then
      local attr_item = self:CreateAttrItem(list_array, "attr_int").node
      attr_item:getChild("text_name"):setText(string.format("  [%d]", i))
      local text_edit = attr_item:getChild("text_edit")
      text_edit:setText(v)
      if text_edit.eventKey then
        GetInst("MiniUIEventDispatcher"):clearCallback(text_edit.eventKey)
      end
      text_edit.eventKey = GetInst("MiniUIEventDispatcher"):addEventListener(text_edit, UIEventType_LostFocus, function(obj, context)
        local newValue = obj:getText()
        if itemType == ScriptParamType.Number then
          newValue = tonumber(newValue) or 0
        end
        if newValue ~= v then
          local tmpData = table.clone(data)
          data.default[i] = newValue
          self:onEditLostFocus(id, key, data, tmpData)
        end
      end)
      height = height + 30
    else
    end
  end
  return height
end

function InspectorMainView:CreateVec2Item(id, parent, key, data)
  local value = data.default
  if type(value) ~= "table" then
    return
  end
  if type(value.x) ~= "number" or type(value.y) ~= "number" then
    return
  end
  local attr_item = self:CreateAttrItem(parent, "attr_vec2").node
  attr_item:getChild("text_name"):setText(key)
  local x = value.x or 0
  local y = value.y or 0
  attr_item:getChild("text_x"):setText("w")
  attr_item:getChild("text_y"):setText("h")
  local text_edit_1 = attr_item:getChild("text_edit_1")
  local text_edit_2 = attr_item:getChild("text_edit_2")
  text_edit_1:setText(x)
  text_edit_2:setText(y)
  if text_edit_1.eventKey then
    GetInst("MiniUIEventDispatcher"):clearCallback(text_edit_1.eventKey)
  end
  text_edit_1.eventKey = GetInst("MiniUIEventDispatcher"):addEventListener(text_edit_1, UIEventType_LostFocus, function(obj, context)
    local newValue = obj:getText()
    if type(x) == "number" then
      newValue = tonumber(newValue) or 0
    end
    if newValue ~= x then
      local tmpData = table.clone(data)
      tmpData.default.x = newValue
      self:onEditLostFocus(id, key, data, tmpData)
    end
  end)
  if text_edit_2.eventKey then
    GetInst("MiniUIEventDispatcher"):clearCallback(text_edit_2.eventKey)
  end
  text_edit_2.eventKey = GetInst("MiniUIEventDispatcher"):addEventListener(text_edit_2, UIEventType_LostFocus, function(obj, context)
    local newValue = obj:getText()
    if type(y) == "number" then
      newValue = tonumber(newValue) or 0
    end
    if newValue ~= y then
      local tmpData = table.clone(data)
      tmpData.default.y = newValue
      self:onEditLostFocus(id, key, data, tmpData)
    end
  end)
  return attr_item:getSize().height
end

function InspectorMainView:CreateVec3Item(id, parent, key, data)
  local value = data.default
  if type(value) ~= "table" then
    return
  end
  if type(value.x) ~= "number" or type(value.y) ~= "number" or type(value.z) ~= "number" then
    return
  end
  local attr_item = self:CreateAttrItem(parent, "attr_vec3").node
  attr_item:getChild("text_name"):setText(key)
  attr_item:getChild("text_z"):setVisible(true)
  attr_item:getChild("text_edit_3"):setVisible(true)
  attr_item:getChild("bg_edit_3"):setVisible(true)
  local x = value.x or 0
  local y = value.y or 0
  local z = value.z or 0
  attr_item:getChild("text_x"):setText("x")
  attr_item:getChild("text_y"):setText("y")
  attr_item:getChild("text_z"):setText("z")
  local text_edit_1 = attr_item:getChild("text_edit_1")
  local text_edit_2 = attr_item:getChild("text_edit_2")
  local text_edit_3 = attr_item:getChild("text_edit_3")
  text_edit_1:setText(x)
  text_edit_2:setText(y)
  text_edit_3:setText(z)
  if text_edit_1.eventKey then
    GetInst("MiniUIEventDispatcher"):clearCallback(text_edit_1.eventKey)
  end
  text_edit_1.eventKey = GetInst("MiniUIEventDispatcher"):addEventListener(text_edit_1, UIEventType_LostFocus, function(obj, context)
    local newValue = obj:getText()
    if type(x) == "number" then
      newValue = tonumber(newValue) or 0
    end
    if newValue ~= x then
      local tmpData = table.clone(data)
      tmpData.default.x = newValue
      self:onEditLostFocus(id, key, data, tmpData)
    end
  end)
  if text_edit_2.eventKey then
    GetInst("MiniUIEventDispatcher"):clearCallback(text_edit_2.eventKey)
  end
  text_edit_2.eventKey = GetInst("MiniUIEventDispatcher"):addEventListener(text_edit_2, UIEventType_LostFocus, function(obj, context)
    local newValue = obj:getText()
    if type(y) == "number" then
      newValue = tonumber(newValue) or 0
    end
    if newValue ~= y then
      local tmpData = table.clone(data)
      tmpData.default.y = newValue
      self:onEditLostFocus(id, key, data, tmpData)
    end
  end)
  if text_edit_3.eventKey then
    GetInst("MiniUIEventDispatcher"):clearCallback(text_edit_3.eventKey)
  end
  text_edit_3.eventKey = GetInst("MiniUIEventDispatcher"):addEventListener(text_edit_3, UIEventType_LostFocus, function(obj, context)
    local newValue = obj:getText()
    if type(z) == "number" then
      newValue = tonumber(newValue) or 0
    end
    if newValue ~= z then
      local tmpData = table.clone(data)
      tmpData.default.z = newValue
      self:onEditLostFocus(id, key, data, tmpData)
    end
  end)
  return attr_item:getSize().height
end

function InspectorMainView:CreateColorItem(id, parent, key, data)
  local value = data.default
  if type(value) ~= "table" then
    return
  end
  if type(value.r) ~= "number" or type(value.g) ~= "number" or type(value.b) ~= "number" or type(value.a) ~= "number" then
    return
  end
  local attr_item = self:CreateAttrItem(parent, "attr_color").node
  attr_item:getChild("text_name"):setText(key)
  local r = clamp(value.r, 0, 255)
  local g = clamp(value.g, 0, 255)
  local b = clamp(value.b, 0, 255)
  local a = clamp(value.a, 0, 255)
  local text_edit_1 = attr_item:getChild("text_edit_1")
  local text_edit_2 = attr_item:getChild("text_edit_2")
  local text_edit_3 = attr_item:getChild("text_edit_3")
  local text_edit_4 = attr_item:getChild("text_edit_4")
  text_edit_1:setText(r)
  text_edit_2:setText(g)
  text_edit_3:setText(b)
  text_edit_4:setText(a)
  return attr_item:getSize().height
end

function InspectorMainView:CreateNodeItem(id, parent, key, data)
  local value = data.default
  local attr_item = self:CreateAttrItem(parent, "attr_node").node
  return attr_item:getSize().height
end

function InspectorMainView:CreateEnumItem(id, parent, key, data)
  local title = data.default
  local defineType = data.defineType
  local title_list = {}
  for _, v in pairs(defineType) do
    if type(v) == "string" then
      table.insert(title_list, v)
    else
      Log("\230\158\154\228\184\190\230\149\176\230\141\174\230\160\188\229\188\143\233\148\153\232\175\175")
    end
  end
  local attr_item = self:CreateAttrItem(parent, "attr_enum").node
  local popup_item = attr_item:getChild("popup")
  popup_item:setTitle(title)
  popup_item:setItems(title_list)
  
  local function setTile(text_title)
    popup_item:setTitle(text_title)
    if not data.shield or data.shield[text_title] then
    end
  end
  
  if popup_item.eventKey then
    GetInst("MiniUIEventDispatcher"):clearCallback(popup_item.eventKey)
  end
  popup_item.eventKey = GetInst("MiniUIEventDispatcher"):addEventListener(popup_item, UIEventType_Changed, function(obj, context)
    local selectTitle = obj:getTitle()
    if selectTitle ~= title then
      popup_item:setTitle(selectTitle)
      local tmpValue = table.clone(data)
      tmpValue.default = selectTitle
      self:onEditLostFocus(id, key, data, tmpValue)
    end
  end)
  return attr_item:getSize().height
end

function InspectorMainView:CreateSizeItem(id, parent, key, data)
  local value = data.default
  if type(value) ~= "table" then
    return
  end
  if type(value.width) ~= "number" or type(value.height) ~= "number" then
    return
  end
  local attr_item = self:CreateAttrItem(parent, "attr_vec2").node
  attr_item:getChild("text_name"):setText(key)
  local x = value.width or 0
  local y = value.height or 0
  attr_item:getChild("text_x"):setText("w")
  attr_item:getChild("text_y"):setText("h")
  local text_edit_1 = attr_item:getChild("text_edit_1")
  local text_edit_2 = attr_item:getChild("text_edit_2")
  text_edit_1:setText(x)
  text_edit_2:setText(y)
  if text_edit_1.eventKey then
    GetInst("MiniUIEventDispatcher"):clearCallback(text_edit_1.eventKey)
  end
  text_edit_1.eventKey = GetInst("MiniUIEventDispatcher"):addEventListener(text_edit_1, UIEventType_LostFocus, function(obj, context)
    local newValue = obj:getText()
    if type(x) == "number" then
      newValue = tonumber(newValue) or 0
    end
    if newValue ~= x then
      local tmpData = table.clone(data)
      tmpData.default.width = newValue
      self:onEditLostFocus(id, key, data, tmpData)
    end
  end)
  if text_edit_2.eventKey then
    GetInst("MiniUIEventDispatcher"):clearCallback(text_edit_2.eventKey)
  end
  text_edit_2.eventKey = GetInst("MiniUIEventDispatcher"):addEventListener(text_edit_2, UIEventType_LostFocus, function(obj, context)
    local newValue = obj:getText()
    if type(y) == "number" then
      newValue = tonumber(newValue) or 0
    end
    if newValue ~= y then
      local tmpData = table.clone(data)
      tmpData.default.height = newValue
      self:onEditLostFocus(id, key, data, tmpData)
    end
  end)
  return attr_item:getSize().height
end

function InspectorMainView:CreateRectItem(id, parent, key, data)
  local value = data.default
  if type(value) ~= "table" then
    return
  end
  if type(value.x) ~= "number" or type(value.y) ~= "number" then
    return
  end
  local attr_item = self:CreateAttrItem(parent, "attr_rect").node
  attr_item:getChild("text_name"):setText(key)
  local x = value.x or 0
  local y = value.y or 0
  local z = value.z or 0
  local w = value.width or 0
  local h = value.height or 0
  attr_item:getChild("text_x"):setText("x")
  attr_item:getChild("text_y"):setText("y")
  attr_item:getChild("text_z"):setText("z")
  attr_item:getChild("text_w"):setText("w")
  attr_item:getChild("text_h"):setText("h")
  local text_edit_1 = attr_item:getChild("text_edit_1")
  local text_edit_2 = attr_item:getChild("text_edit_2")
  local text_edit_3 = attr_item:getChild("text_edit_3")
  local text_edit_w = attr_item:getChild("text_edit_w")
  local text_edit_h = attr_item:getChild("text_edit_h")
  text_edit_1:setText(x)
  text_edit_2:setText(y)
  text_edit_3:setText(z)
  text_edit_w:setText(w)
  text_edit_h:setText(h)
  if text_edit_1.eventKey then
    GetInst("MiniUIEventDispatcher"):clearCallback(text_edit_1.eventKey)
  end
  text_edit_1.eventKey = GetInst("MiniUIEventDispatcher"):addEventListener(text_edit_1, UIEventType_LostFocus, function(obj, context)
    local newValue = obj:getText()
    if type(x) == "number" then
      newValue = tonumber(newValue) or 0
    end
    if newValue ~= x then
      local tmpData = table.clone(data)
      tmpData.default.x = newValue
      self:onEditLostFocus(id, key, data, tmpData)
    end
  end)
  if text_edit_2.eventKey then
    GetInst("MiniUIEventDispatcher"):clearCallback(text_edit_2.eventKey)
  end
  text_edit_2.eventKey = GetInst("MiniUIEventDispatcher"):addEventListener(text_edit_2, UIEventType_LostFocus, function(obj, context)
    local newValue = obj:getText()
    if type(y) == "number" then
      newValue = tonumber(newValue) or 0
    end
    if newValue ~= y then
      local tmpData = table.clone(data)
      tmpData.default.y = newValue
      self:onEditLostFocus(id, key, data, tmpData)
    end
  end)
  if text_edit_3.eventKey then
    GetInst("MiniUIEventDispatcher"):clearCallback(text_edit_3.eventKey)
  end
  text_edit_3.eventKey = GetInst("MiniUIEventDispatcher"):addEventListener(text_edit_3, UIEventType_LostFocus, function(obj, context)
    local newValue = obj:getText()
    if type(z) == "number" then
      newValue = tonumber(newValue) or 0
    end
    if newValue ~= z then
      local tmpData = table.clone(data)
      tmpData.default.z = newValue
      self:onEditLostFocus(id, key, data, tmpData)
    end
  end)
  if text_edit_w.eventKey then
    GetInst("MiniUIEventDispatcher"):clearCallback(text_edit_w.eventKey)
  end
  text_edit_w.eventKey = GetInst("MiniUIEventDispatcher"):addEventListener(text_edit_w, UIEventType_LostFocus, function(obj, context)
    local newValue = obj:getText()
    if type(w) == "number" then
      newValue = tonumber(newValue) or 0
    end
    if newValue ~= w then
      local tmpData = table.clone(data)
      tmpData.default.width = newValue
      self:onEditLostFocus(id, key, data, tmpData)
    end
  end)
  if text_edit_h.eventKey then
    GetInst("MiniUIEventDispatcher"):clearCallback(text_edit_h.eventKey)
  end
  text_edit_h.eventKey = GetInst("MiniUIEventDispatcher"):addEventListener(text_edit_h, UIEventType_LostFocus, function(obj, context)
    local newValue = obj:getText()
    if type(h) == "number" then
      newValue = tonumber(newValue) or 0
    end
    if newValue ~= h then
      local tmpData = table.clone(data)
      tmpData.default.height = newValue
      self:onEditLostFocus(id, key, data, tmpData)
    end
  end)
  return attr_item:getSize().height
end
