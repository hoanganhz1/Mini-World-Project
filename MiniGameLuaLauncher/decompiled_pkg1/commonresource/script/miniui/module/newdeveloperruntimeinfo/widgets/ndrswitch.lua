if not class then
  return
end
class.define("NDRSwitch", {
  constructor = function(self, params)
    self.state = 0
    self.value = false
    self.switch = nil
    if params.switch then
      self.switch = params.switch
      self.selectorController = params.switch:getController("switch_selector")
      if params.selected then
        self:setState(params.selected)
      end
      GetInst("MiniUIEventDispatcher"):addEventListener(params.switch, UIEventType_Click, function(obj, context)
        self:changeState()
        if params.onClick then
          params.onClick(params.ownner, obj, context)
        end
      end)
    end
  end,
  setState = function(self, selected)
    if self.selectorController then
      self.selectorController:setSelectedIndex(selected)
      self.state = selected
      if self.state == 1 then
        self.value = true
      else
        self.value = false
      end
    end
  end,
  changeState = function(self)
    if self.value then
      self:setState(0)
    else
      self:setState(1)
    end
    return self.value
  end,
  getValue = function(self)
    return self.value
  end,
  setVisible = function(self, visible)
    self.switch:setVisible(visible)
  end
}, class.Base)
