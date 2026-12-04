local PaletteFrameView = Class("PaletteFrameView", ClassList.UIBaseView)

function PaletteFrameView:Create(param)
  return ClassList.PaletteFrameView.new(param)
end

function PaletteFrameView:Init()
  self.root:makeFullScreen()
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(2610)
end

function PaletteFrameView:RefreshUI()
  self.m_colorList:setNumItems(self.define.numTotal)
  local curcolor = CurMainPlayer:getSelectedColor()
  if self.define.curSelectedColor ~= "-1" then
    curcolor = tonumber(self.define.curSelectedColor, 16)
  end
  if IsDyeableBlockLua(CurMainPlayer:getCurToolID()) then
    if curcolor == -1 then
      self.m_curNormalColor:setVisible(false)
      self.m_curMultiColor:setVisible(true)
    else
      local b = curcolor % 256
      local g = curcolor / 256 % 256
      local r = curcolor / 65536 % 256
      self.m_curNormalColor:setColor({
        r = r,
        g = g,
        b = b
      })
      self.m_curNormalColor:setVisible(true)
      self.m_curMultiColor:setVisible(false)
    end
  end
  local count = 0
  for i = 1, self.define.historyCount do
    if 0 < string.len(HistoryColorTable[i]) then
      if self.define.selectionType == 1 and (curcolor == -1 and HistoryColorTable[i] == "-1" or curcolor ~= -1 and curcolor == tonumber(HistoryColorTable[i], 16)) then
        self.define.curSelectedHistoryIndex = i
      end
      count = count + 1
    end
  end
  self.m_historyColorList:setNumItems(count)
  self.m_historyColorList:setSelectedIndex(self.define.curSelectedHistoryIndex - 1)
  for i = 1, self.define.numTotal do
    if self.define.selectionType == 0 and (curcolor == -1 and ColorTable[i] == "-1" or curcolor ~= -1 and curcolor == tonumber(ColorTable[i], 16)) then
      self.define.curSelectedIndex = i
      self.define.curSelectedColor = ColorTable[self.define.curSelectedIndex]
      break
    end
  end
  self.m_colorList:setSelectedIndex(self.define.curSelectedIndex - 1)
  if curcolor ~= -1 then
    self:SetCurColor(self.define.curSelectedColor)
  end
end

function PaletteFrameView:SetCurColor(curColor)
  if curColor == "-1" then
    self.m_curNormalColor:setVisible(false)
    self.m_curMultiColor:setVisible(true)
  else
    self.m_curNormalColor:setColor(_ColorHexString2ArgbByteNew(curColor))
    self.m_curNormalColor:setVisible(true)
    self.m_curMultiColor:setVisible(false)
  end
end

function PaletteFrameView:ColorListItemRenderer(comp, idx, obj)
  local index = idx + 1
  if not ColorTable[index] then
    return
  end
  local btn = tolua.cast(obj, "miniui.GButton")
  if btn then
    local normalColor = btn:getChild("normalColor")
    local multiColor = btn:getChild("multiColor")
    if ColorTable[index] ~= "-1" then
      normalColor:setColor(_ColorHexString2ArgbByteNew(ColorTable[index]))
      multiColor:setVisible(false)
    else
      multiColor:setVisible(true)
    end
  end
end

function PaletteFrameView:HistoryListItemRenderer(comp, idx, obj)
  local index = idx + 1
  if string.len(HistoryColorTable[index]) > 0 then
    local btn = tolua.cast(obj, "miniui.GButton")
    if btn then
      local normalColor = btn:getChild("normalColor")
      local multiColor = btn:getChild("multiColor")
      if HistoryColorTable[index] ~= "-1" then
        normalColor:setColor(_ColorHexString2ArgbByteNew(HistoryColorTable[index]))
        multiColor:setVisible(false)
      else
        multiColor:setVisible(true)
      end
    end
  end
end
