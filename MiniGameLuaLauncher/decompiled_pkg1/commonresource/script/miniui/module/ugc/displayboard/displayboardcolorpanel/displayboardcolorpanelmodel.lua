local DisplayBoardColorPanelModel = Class("DisplayBoardColorPanelModel", ClassList.UIBaseModel)
local default = {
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

function DisplayBoardColorPanelModel:Create(param)
  return ClassList.DisplayBoardColorPanelModel.new(param)
end

function DisplayBoardColorPanelModel:Init(param)
  self.data.colorList = default
end

function DisplayBoardColorPanelModel:SetIncomingParam(param)
  param = param or {}
  self.data.incomingParam = param
  self.data.oldColorVal = param.oldColorVal or {
    r = 255,
    g = 255,
    b = 255
  }
  self.data.newColorVal = {
    r = 255,
    g = 255,
    b = 255
  }
  self.data.curColor = self.data.oldColorVal
  self.data.curHsl = self:RGB2HSL(self.data.curColor)
end

function DisplayBoardColorPanelModel:addColorTolist(colorVal)
  for _, colorValue in ipairs(self.data.colorList) do
    if colorVal.r == colorValue.r and colorVal.g == colorValue.g and colorVal.b == colorValue.b then
      return false
    end
  end
  if colorVal.r and colorVal.g and colorVal.b then
    table.insert(self.data.colorList, 1, {
      r = colorVal.r,
      g = colorVal.g,
      b = colorVal.b
    })
  end
  return true
end

function DisplayBoardColorPanelModel:setCurColor(curColor)
  if curColor.r and curColor.g and curColor.b then
    self.data.curColor = {
      r = curColor.r,
      g = curColor.g,
      b = curColor.b
    }
  end
end

function DisplayBoardColorPanelModel:getCurColor()
  return self.data.curColor
end

function DisplayBoardColorPanelModel:setCurHsl(curHsl)
  if curHsl.h and curHsl.s and curHsl.l then
    self.data.curHsl = {
      h = curHsl.h,
      s = curHsl.s,
      l = curHsl.l
    }
  end
end

function DisplayBoardColorPanelModel:getCurHsl()
  return self.data.curHsl
end

function DisplayBoardColorPanelModel:getOldColorVal()
  return self.data.oldColorVal
end

function DisplayBoardColorPanelModel:setNewColorVal(colorVal)
  if colorVal.r and colorVal.g and colorVal.b then
    self.data.newColorVal = {
      r = colorVal.r,
      g = colorVal.g,
      b = colorVal.b
    }
  end
end

function DisplayBoardColorPanelModel:getNewColorVal()
  return self.data.newColorVal
end

function DisplayBoardColorPanelModel:HSL2RGB(hslTab)
  local h, s, l = hslTab.h, hslTab.s, hslTab.l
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

function DisplayBoardColorPanelModel:Hue2RGB(v1, v2, vH)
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

function DisplayBoardColorPanelModel:RGB2HSL(colorTab)
  local r, g, b = colorTab.r, colorTab.g, colorTab.b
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
    h = h,
    s = s,
    l = l
  }
end

function DisplayBoardColorPanelModel:Hex2Color(hex)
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
