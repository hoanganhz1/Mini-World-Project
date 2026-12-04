if not class then
  return
end
class.define("NDRLabelButton", {
  constructor = function(self, params)
    self.state = 0
    self.value = nil
    self.btn = nil
    if params.btn then
      self.btn = params.btn
      self.selectorController = params.btn:getController("checked")
      self.text = params.btn:getChild("m1_modeTitle")
      self.textChecked = params.btn:getChild("m1_modeCheckedTitle")
      if params.selected then
        self:setState(params.selected)
      end
      if params.textId then
        self:setText(params.textId)
      end
      if params.value ~= nil then
        self.value = params.value
      end
    end
  end,
  setState = function(self, selected)
    if self.selectorController then
      self.selectorController:setSelectedIndex(selected)
      self.state = selected
    end
  end,
  getState = function(self)
    return self.state
  end,
  setText = function(self, textId)
    if self.text then
      self.text:setText(GetS(textId))
      self.textChecked:setText(GetS(textId))
    end
  end,
  setValue = function(self, value)
    self.value = value
  end,
  getValue = function(self)
    return self.value
  end,
  setVisible = function(self, visible)
    if self.btn then
      self.btn:setVisible(visible)
    end
  end
}, class.Base)
