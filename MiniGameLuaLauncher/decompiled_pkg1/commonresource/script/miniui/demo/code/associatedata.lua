AssociateData = {}

function AssociateData:init()
  self.mCurIdx = 1
  self.mTable = {}
end

function AssociateData:genID()
  self.mCurIdx = self.mCurIdx + 1
  return self.mCurIdx
end

function AssociateData:addData(id, data)
  self.mTable[id] = data
end

function AssociateData:getData(id)
  return self.mTable[id]
end

AssociateData:init()
AssociateCtrl = {}

function AssociateCtrl:init()
  self._input = nil
  self._setTextCallback = nil
  if not self._list then
    self._list = PopupMenu:create("ui://Basics/PopupMenu")
    if self._list then
      self._list:retain()
      self:addListItem("\229\188\160\228\184\137", 10086)
      self:addListItem("\230\157\142\229\155\155", 10010)
      self:addListItem("\229\188\160\228\184\137", 12345)
      self:addListItem("\229\188\160\228\184\137", 11111)
    end
  end
  if not self._popupCom then
    self._popupCom = UIPackage:createObject("Basics", "Component12")
    self._popupCom:retain()
    self._popupCom:center()
  end
end

function AssociateCtrl:setView(input)
  self._input = input
  GetInst("MiniUIEventDispatcher"):addEventListener(self._input, UIEventType_TextChange, function(obj, context)
    self:onTextChange(context)
  end)
end

function AssociateCtrl:setTextCallback(callback)
  self._setTextCallback = callback
end

function AssociateCtrl:onTextChange(context)
  local text = self._input:getText()
  local lastSelChar = string.sub(text, #text, #text)
  if lastSelChar == "@" then
    self:showPopup(context:getSender(), DOWN_PopupDirection)
  else
    self:hidePopup()
  end
end

function AssociateCtrl:showPopup(target, dir)
  self._list:getContentPane():setVisible(true)
  self._list:show(target, dir)
end

function AssociateCtrl:hidePopup()
  self._list:getContentPane():setVisible(false)
end

function AssociateCtrl:addListItem(name, uid)
  local function callback(obj, context)
    self:onItemClick(obj, context, uid)
  end
  
  GetInst("MiniUIEventDispatcher"):addEventListener(self._list:addItem(name), UIEventType_ClickMenu, callback)
end

function AssociateCtrl:onItemClick(obj, context, uid)
  local name = obj:getText()
  local id = AssociateData:genID()
  local data = {
    id = id,
    name = name,
    uid = uid
  }
  if not self._input then
    return
  end
  local text = self._input:getText()
  local idx = string.find(string.reverse(text), "@")
  if not idx then
    return
  end
  idx = #text - idx + 1
  local xx = string.format("%s{%s:%d}%s", string.sub(text, 1, idx), name, id, string.sub(text, idx + 1, #text))
  self._input:setText(string.format("%s{%s:%d}%s", string.sub(text, 1, idx), name, id, string.sub(text, idx + 1, #text)))
  AssociateData:addData(id, data)
  self._input:setFocus(true)
  if self._setTextCallback and type(self._setTextCallback) == "function" then
    self._setTextCallback()
  end
end

function AssociateCtrl:parseText(text)
  local items = {}
  local datalist = {}
  for item in string.gmatch(text, "@{[^@{}:%[%]]+:[%d]+}") do
    table.insert(items, item)
  end
  for _, item in ipairs(items) do
    local name, id = string.match(item, "@{([^@:{}%[%]]+):([%d]+)}", init)
    id = tonumber(id)
    if name and id then
      local data = AssociateData:getData(id)
      if data and data.name == name then
        table.insert(datalist, data)
        text = string.gsub(text, item, string.format("[color=#0033FF][b]@%s[/b][/color] ", name))
      end
    end
  end
  return datalist, text
end
