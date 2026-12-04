local UIEditorPivotSelect = ClassEx("UIEditorPivotSelect", ClassList.UIEditorBaseNode)

function UIEditorPivotSelect:Init(param)
  self:initData(param)
  self:initUI(param)
  self:registerMsg()
end

function UIEditorPivotSelect:initData(param)
  self.parent = param.parent
end

function UIEditorPivotSelect:initUI(param)
  self.rootNode = UIPackage:createObject("UIEditor", "pivot")
  self.rootNode:setVisible(false)
  if self.parent then
    self.parent:addChild(self.rootNode)
  end
  self.background = self.rootNode:getChild("alignBG")
  self.btns = {}
  for index = 0, 8 do
    local btn = self.rootNode:getChild(string.format("alignBtn" .. index + 1))
    self:AddEventListener(btn, UIEventType_Click, function(context)
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.quick_btn_set_pivot_result, index)
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.hide_treeproperty_popup)
    end)
    table.insert(self.btns, btn)
    btn:setSelected(false)
  end
end

function UIEditorPivotSelect:Show(param)
  if param.selectIdx then
    for index, btn in ipairs(self.btns) do
      if param.selectIdx == index - 1 then
        btn:setSelected(true)
      else
        btn:setSelected(false)
      end
    end
  end
  local pos = param.pos
  local size = self.rootNode:getSize()
  local winSize = GRoot:getInstance():getSize()
  local setPos = {
    x = pos.x,
    y = pos.y
  }
  if param.isRightAlign then
    setPos.x = setPos.x - self.background:getWidth()
  end
  if setPos.y + size.height > winSize.height then
    setPos.y = winSize.height - size.height
  end
  self.rootNode:setPosition(setPos.x, setPos.y)
  self.rootNode:setVisible(true)
end

function UIEditorPivotSelect:Hide()
  self.rootNode:setVisible(false)
end

function UIEditorPivotSelect:DoMsgHandler()
  local switch = {
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_node_pivot] = function(eventName, param)
      if param and param.selectIdx then
        for index, btn in ipairs(self.btns) do
          if param.selectIdx == index - 1 then
            btn:setSelected(true)
          else
            btn:setSelected(false)
          end
        end
      end
    end
  }
  return switch
end
