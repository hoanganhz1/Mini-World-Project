local UIEditorColorPanel = ClassEx("UIEditorColorPanel", ClassList.UIEditorBaseNode)
local COMMON_COLORS = {
  {
    r = 0,
    g = 0,
    b = 0
  },
  {
    r = 255,
    g = 255,
    b = 255
  },
  {
    r = 255,
    g = 0,
    b = 0
  },
  {
    r = 0,
    g = 255,
    b = 0
  },
  {
    r = 0,
    g = 0,
    b = 255
  },
  {
    r = 255,
    g = 255,
    b = 0
  },
  {
    r = 0,
    g = 255,
    b = 255
  },
  {
    r = 255,
    g = 0,
    b = 255
  }
}

function UIEditorColorPanel:Init(param)
  self:InitData(param)
  self:InitUI()
end

function UIEditorColorPanel:InitData(param)
  param = param or {}
  self.parent = param.parent
  self.model = param.model
  self.ui = param.ui
  self.mask = param.mask
  self.widget = {}
  self.color_hsb = {
    0.5,
    0.5,
    0.5
  }
  self.pos = param.pos
  if self.pos and self.pos.x and self.pos.y then
    self.ui:setPosition(self.pos.x, self.pos.y)
  end
  self.rootNode = self.ui
  self:registerMsg()
end

function UIEditorColorPanel:OnExit()
  self.parent = nil
  self.changeEvent = nil
  self.touchEndEvent = nil
end

function UIEditorColorPanel:Show(color, pos, changeEvent, touchEndEvent)
  if self.ui and self.mask then
    self.ui:setVisible(true)
    self.mask:setVisible(true)
    if color then
      self.color_hsb = self:RGB2HSL(color.r, color.g, color.b)
      self:SetSliders()
      self.color_old = color
      self.color_new = color
      self:SetColorOld(self.color_old)
      self:SetColorNew(self.color_new)
      self:SetColorLabel(self.color_new)
    end
    self.pos = pos
    if self.pos and self.pos.x and self.pos.y then
      self.ui:setPosition(self.pos.x, self.pos.y)
    end
    self.changeEvent = changeEvent
    self.touchEndEvent = touchEndEvent
  end
end

function UIEditorColorPanel:SetColor(color, colorHsb)
  self.color_hsb = table.clone(colorHsb)
  self:SetSliders()
  self:SetColorLabel(color)
  self:SetColorNew(color)
end

function UIEditorColorPanel:Hide()
  if self.ui and self.mask then
    self.ui:setVisible(false)
    self.mask:setVisible(false)
    self.changeEvent = nil
    self.touchEndEvent = nil
  end
end

function UIEditorColorPanel:InitUI()
  if self.mask then
    self:AddEventListener(self.mask, UIEventType_TouchBegin, function(context)
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.hide_colorpanel_popup)
    end)
  end
  if self.ui then
    self.widget.list = self.ui:getChild("list")
    self.widget.button_add = self.ui:getChild("button_add")
    self.widget.slider_color = tolua.cast(self.ui:getChild("slider_color"):getChild("n0"), "miniui.GSlider")
    self.widget.grip_color = self.widget.slider_color:getChild("grip")
    self.widget.slider_saturation = tolua.cast(self.ui:getChild("slider_saturation"):getChild("n0"), "miniui.GSlider")
    self.widget.grip_saturation = self.widget.slider_saturation:getChild("grip")
    self.widget.slider_lighting = tolua.cast(self.ui:getChild("slider_lighting"):getChild("n0"), "miniui.GSlider")
    self.widget.grip_lighting = self.widget.slider_lighting:getChild("grip")
    self.widget.edit_color = self.ui:getChild("edit_color")
    self.widget.color_item = self.ui:getChild("color_item")
    self.widget.color_item_old = self.ui:getChild("color_item_old")
    self.widget.color_item_new = self.ui:getChild("color_item_new")
    self:AddEventListener(self.widget.color_item_new, UIEventType_Click, function(context)
      self:OnColorDownNew(self.widget.color_item_new, context, self)
    end)
    self:AddEventListener(self.widget.color_item_old, UIEventType_Click, function(context)
      self:OnColorDownOld(self.widget.color_item_old, context, self)
    end)
    if self.widget.color_item then
      self.itemURL = self.widget.color_item:getResourceURL()
    end
    if self.widget.slider_color then
      self:AddEventListener(self.widget.slider_color, UIEventType_Changed, function(context)
        self:ChangePartColor(self.widget.slider_color, context, self, 1)
      end)
      self:AddEventListener(self.widget.slider_color, UIEventType_TouchEnd, function(context)
        self:ChangePartColor(self.widget.slider_color, context, self, 1, true)
      end)
    end
    if self.widget.slider_saturation then
      self:AddEventListener(self.widget.slider_saturation, UIEventType_Changed, function(context)
        self:ChangePartColor(self.widget.slider_saturation, context, self, 2)
      end)
      self:AddEventListener(self.widget.slider_saturation, UIEventType_TouchEnd, function(context)
        self:ChangePartColor(self.widget.slider_saturation, context, self, 2, true)
      end)
    end
    if self.widget.slider_lighting then
      self:AddEventListener(self.widget.slider_lighting, UIEventType_Changed, function(context)
        self:ChangePartColor(self.widget.slider_lighting, context, self, 3)
      end)
      self:AddEventListener(self.widget.slider_lighting, UIEventType_TouchEnd, function(context)
        self:ChangePartColor(self.widget.slider_lighting, context, self, 3, true)
      end)
    end
    self:AddEventListener(self.widget.button_add, UIEventType_Click, function(context)
      self:OnColorAddDown(self.widget.button_add, context, self)
    end)
    self:AddEventListener(self.widget.edit_color, UIEventType_GainFocus, function(context)
      self:OnColorGainFocus(self.widget.edit_color, context, self)
    end)
    self:AddEventListener(self.widget.edit_color, UIEventType_LostFocus, function(context)
      self:OnColorLostFocus(self.widget.edit_color, context, self)
    end)
  end
  self:InitCommonColor()
end

function UIEditorColorPanel:InitCommonColor()
  if self.itemURL then
    self.widget.list:removeChildrenToPool()
    for index, value in ipairs(COMMON_COLORS) do
      local item = self.widget.list:addItemFromPool(self.itemURL)
      if item then
        local bkg = item:getChild("bkg")
        if bkg then
          bkg:setColor(value)
        end
        self:AddEventListener(item, UIEventType_Click, function(context)
          self:OnColorDown(item, context, self, value)
        end)
      end
    end
  end
end

function UIEditorColorPanel:SetSliders()
  if self.widget.slider_color and self.color_hsb[1] then
    self.widget.slider_color:setValue(self.color_hsb[1] * 100)
  end
  if self.widget.slider_saturation and self.color_hsb[2] then
    self.widget.slider_saturation:setValue(self.color_hsb[2] * 100)
  end
  if self.widget.slider_lighting and self.color_hsb[3] then
    self.widget.slider_lighting:setValue((1 - self.color_hsb[3]) * 100)
  end
end

function UIEditorColorPanel:OnColorDown(obj, context, node, color)
  local hsb = node.color_hsb
  node.color_hsb = node:RGB2HSL(color.r, color.g, color.b)
  node:SetSliders()
  if self.touchEndEvent then
    node:dispatcher(self.touchEndEvent, {
      color = color,
      old_hsb = hsb,
      color_hsb = node.color_hsb
    })
  end
end

function UIEditorColorPanel:OnColorDownOld(obj, context, node)
  local hsb = node.color_hsb
  node.color_hsb = node:RGB2HSL(node.color_old.r, node.color_old.g, node.color_old.b)
  node:SetSliders()
  if self.touchEndEvent then
    node:dispatcher(self.touchEndEvent, {
      color = node.color_old,
      old_hsb = hsb,
      color_hsb = node.color_hsb
    })
  end
end

function UIEditorColorPanel:OnColorDownNew(obj, context, node)
end

function UIEditorColorPanel:OnColorAddDown(obj, context, node)
  local length = #COMMON_COLORS
  if 30 < length then
    return
  end
  for index = 1, #COMMON_COLORS do
    if COMMON_COLORS[index].r == node.color_new.r and COMMON_COLORS[index].g == node.color_new.g and COMMON_COLORS[index].b == node.color_new.b then
      return
    end
  end
  table.insert(COMMON_COLORS, 1, node.color_new)
  node:InitCommonColor()
end

function UIEditorColorPanel:SetColorLabel(color)
  local str = string.format("%02X", color.r) .. string.format("%02X", color.g) .. string.format("%02X", color.b)
  self.widget.edit_color:setText("#" .. str)
end

function UIEditorColorPanel:OnColorGainFocus(obj, context)
end

function UIEditorColorPanel:OnColorLostFocus(obj, context)
  local text = obj:getText()
  local color = self:Hex2Color(text)
  local hsb = self.color_hsb
  if color and color.r and color.g and color.b then
    self.color_hsb = self:RGB2HSL(color.r, color.g, color.b)
    self:SetSliders()
    self:dispatcher(self.touchEndEvent, {
      color = color,
      old_hsb = hsb,
      color_hsb = self.color_hsb
    })
  else
    local color = self:HSL2RGB(self.color_hsb[1], self.color_hsb[2], self.color_hsb[3])
    self:dispatcher(self.touchEndEvent, {
      color = color,
      old_hsb = hsb,
      color_hsb = self.color_hsb
    })
  end
end

function UIEditorColorPanel:ChangePartColor(obj, context, node, type, isTouchEnd)
  local hsb = table.clone(node.color_hsb)
  if 1 == type and 0 == node.color_hsb[2] and (0 == node.color_hsb[3] or 1 == node.color_hsb[3]) then
    node.color_hsb[2] = 1
    node.color_hsb[3] = 0.5
  end
  node.color_hsb[type] = obj:getValue() / 100
  if 3 == type then
    node.color_hsb[type] = 1 - node.color_hsb[type]
  end
  local color = node:HSL2RGB(node.color_hsb[1], node.color_hsb[2], node.color_hsb[3])
  if isTouchEnd then
    node:dispatcher(self.touchEndEvent, {
      color = color,
      old_hsb = hsb,
      color_hsb = node.color_hsb
    })
  else
    node:dispatcher(self.changeEvent, {
      color = color,
      old_hsb = hsb,
      color_hsb = node.color_hsb
    })
  end
end

function UIEditorColorPanel:ChangeBegin()
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_color_ctl_begin)
end

function UIEditorColorPanel:ChangeEnd()
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_color_ctl_end)
end

function UIEditorColorPanel:SetColorOld(color)
  if self.widget.color_item_old then
    local bkg = self.widget.color_item_old:getChild("bkg")
    if bkg then
      bkg:setColor(color)
    end
  end
end

function UIEditorColorPanel:SetColorNew(color)
  self.color_new = color
  if self.widget.color_item_new then
    local bkg = self.widget.color_item_new:getChild("bkg")
    if bkg then
      bkg:setColor(color)
    end
  end
end

function UIEditorColorPanel:HSL2RGB(h, s, l)
  local var1, var2 = 0, 0
  local r, g, b = 255, 255, 255
  if s == 0 then
    r = math.floor(l * 255)
    g = math.floor(l * 255)
    b = math.floor(l * 255)
    return {
      r = r,
      g = g,
      b = b
    }
  else
    if l < 0.5 then
      var2 = l * (1 + s)
    else
      var2 = l + s - s * l
    end
    var1 = 2 * l - var2
  end
  r = math.floor(255 * self:Hue2RGB(var1, var2, h + 0.3333333333333333))
  g = math.floor(255 * self:Hue2RGB(var1, var2, h))
  b = math.floor(255 * self:Hue2RGB(var1, var2, h - 0.3333333333333333))
  return {
    r = r,
    g = g,
    b = b
  }
end

function UIEditorColorPanel:Hue2RGB(v1, v2, vH)
  if vH < 0 then
    vH = vH + 1
  end
  if 1 < vH then
    vH = vH - 1
  end
  if 1 > 6 * vH then
    return v1 + (v2 - v1) * 6 * vH
  end
  if 1 > 2 * vH then
    return v2
  end
  if 2 > 3 * vH then
    return v1 + (v2 - v1) * (0.6666666666666666 - vH) * 6
  end
  return v1
end

function UIEditorColorPanel:RGB2HSL(r, g, b)
  local h, s, l = 0, 0, 0
  local r = r / 255
  local g = g / 255
  local b = b / 255
  local min = math.min(r, math.min(g, b))
  local max = math.max(r, math.max(g, b))
  local del_max = max - min
  l = (max + min) / 2
  if 0 == del_max then
    h = 0
    s = 0
  else
    if l < 0.5 then
      s = del_max / (max + min)
    else
      s = del_max / (2 - max - min)
    end
    local del_r = ((max - r) / 6 + del_max / 2) / del_max
    local del_g = ((max - g) / 6 + del_max / 2) / del_max
    local del_b = ((max - b) / 6 + del_max / 2) / del_max
    if r == max then
      h = del_b - del_g
    elseif g == max then
      h = 0.3333333333333333 + del_r - del_b
    elseif b == max then
      h = 0.6666666666666666 + del_g - del_r
    end
    if h < 0 then
      h = h + 1
    end
    if 1 < h then
      h = h - 1
    end
  end
  return {
    h,
    s,
    l
  }
end

function UIEditorColorPanel:Hex2Color(hex)
  local len = string.len(hex)
  if len < 6 then
    return nil
  end
  if string.find(hex, "0x") then
    hex = string.sub(hex, 3)
  end
  if string.find(hex, "#") then
    hex = string.sub(hex, 2)
  end
  local len = string.len(hex)
  if len ~= 6 then
    return nil
  end
  local sr = string.sub(hex, 1, 2)
  local sg = string.sub(hex, 3, 4)
  local sb = string.sub(hex, 5, 6)
  local cr = tonumber(sr, 16)
  local cg = tonumber(sg, 16)
  local cb = tonumber(sb, 16)
  local color = {
    r = cr,
    g = cg,
    b = cb
  }
  return color
end

function UIEditorColorPanel:DoMsgHandler()
  local switch = {
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_name] = function(eventName, param)
      if self.baseInputName then
        self.baseInputName:setText(param)
      end
    end
  }
  return switch
end
