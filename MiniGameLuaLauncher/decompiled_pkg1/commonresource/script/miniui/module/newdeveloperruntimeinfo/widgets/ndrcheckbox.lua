if not class then
  return
end
class.define("NDRCheckbox", {
  constructor = function(self, params)
    self.state = false
    self.value = nil
    self.checkbox = nil
    self.nameText = nil
    if params.checkbox then
      self.checkbox = params.checkbox
      self.selectorController = params.checkbox:getController("selected")
      self.nameText = params.checkbox:getChild("m1_name")
      if params.selected ~= nil then
        self:setState(params.selected)
      end
      if params.nameId ~= nil and self.nameText then
        self.nameText:setText(GetS(params.nameId))
      end
      if params.nameStr ~= nil and self.nameText then
        self.nameText:setText(params.nameStr)
      end
      if params.value then
        self.value = params.value
      end
      GetInst("MiniUIEventDispatcher"):addEventListener(params.checkbox, UIEventType_Click, function(obj, context)
        self:changeState()
        if params.onClick then
          params.onClick(self, params.ownner, obj, context)
        end
      end)
    end
  end,
  setState = function(self, selected)
    if self.selectorController then
      if selected then
        self.selectorController:setSelectedIndex(1)
      else
        self.selectorController:setSelectedIndex(0)
      end
      self.state = selected
    end
  end,
  setText = function(self, textId)
    self.nameText:setText(GetS(textId))
  end,
  changeState = function(self)
    self:setState(not self.state)
    return self.state
  end,
  getState = function(self)
    return self.state
  end,
  getValue = function(self)
    return self.value
  end,
  setValue = function(self, value)
    self.value = value
  end
}, class.Base)
