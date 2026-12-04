local AbsLayoutManager = {
  m_szClassName = "AbsLayoutManager",
  m_clsMath = _G.math
}

function AbsLayoutManager:onRecycle()
  self.m_iOffsetX = 0
  self.m_iOffsetY = 0
  self.m_iMarginX = 0
  self.m_iMarginY = 0
  self.m_iBoxItemWidth = 0
  self.m_iBoxItemHeight = 0
  self.m_iMaxRow = 6
  self.m_iMaxColumn = 10
  self.m_szPoint = "topleft"
  self.m_szRelativeTo = "UIClient"
  self.m_szRelativePoint = "topleft"
  self.m_szNamePrefix = ""
  self.m_iCount = 0
  self.m_bHorizontal = false
  self.m_bFromLeftToRight = true
  self.m_bFromTopToBottom = true
  self.m_iLayoutEndIndex = 0
  self.m_bDebug = false
  self.m_iPlaneWidth = 0
  self.m_iPlaneHeight = 0
  self.m_bHasCalculatedPlaneSize = false
  local aUIObjects = self.m_aUIObjects
  if not aUIObjects then
    self.m_aUIObjects = {}
    aUIObjects = self.m_aUIObjects
  end
  local length = #aUIObjects
  for i = 1, length do
    aUIObjects[i] = nil
  end
  return self
end

function AbsLayoutManager:setPoint(szPoint)
  self.m_szPoint = szPoint
  return self
end

function AbsLayoutManager:setRelativeTo(szRelativeTo)
  self.m_szRelativeTo = szRelativeTo
  return self
end

function AbsLayoutManager:setRelativePoint(szRelativePoint)
  self.m_szRelativePoint = szRelativePoint
  return self
end

function AbsLayoutManager:setBoxItemNamePrefix(szNamePrefix)
  self.m_szNamePrefix = szNamePrefix
  local uiFirstBoxItem = getglobal(szNamePrefix .. 1)
  if not uiFirstBoxItem then
    return self
  end
  self.m_iBoxItemWidth = uiFirstBoxItem:GetWidth()
  self.m_iBoxItemHeight = uiFirstBoxItem:GetHeight()
  return self
end

function AbsLayoutManager:setOffsetX(iOffsetX)
  self.m_iOffsetX = iOffsetX
  return self
end

function AbsLayoutManager:setOffsetY(iOffsetY)
  self.m_iOffsetY = iOffsetY
  return self
end

function AbsLayoutManager:setBoxItemWidth(iBoxItemWidth)
  self.m_iBoxItemWidth = 0 <= iBoxItemWidth and iBoxItemWidth or 0
  return self
end

function AbsLayoutManager:setBoxItemHeight(iBoxItemHeight)
  self.m_iBoxItemHeight = 0 <= iBoxItemHeight and iBoxItemHeight or 0
  return self
end

function AbsLayoutManager:setMarginX(iMarginX)
  self.m_iMarginX = 0 <= iMarginX and iMarginX or 0
  return self
end

function AbsLayoutManager:setMarginY(iMarginY)
  self.m_iMarginY = 0 <= iMarginY and iMarginY or 0
  return self
end

function AbsLayoutManager:setMaxRow(iMaxRow)
  local print = Android:Localize(Android.SITUATION.HUAWEI_AR_ENGINE)
  print("setMaxRow(): iMaxRow = ", iMaxRow)
  self.m_iMaxRow = 0 < iMaxRow and iMaxRow or self.m_iMaxRow
  return self
end

function AbsLayoutManager:setMaxColumn(iMaxColumn)
  self.m_iMaxColumn = 0 < iMaxColumn and iMaxColumn or self.m_iMaxColumn
  return self
end

function AbsLayoutManager:setHorizontal()
  self.m_bHorizontal = true
  return self
end

function AbsLayoutManager:setVertical()
  self.m_bHorizontal = false
  return self
end

function AbsLayoutManager:get(i)
  return 1 <= i and i <= #self.m_aUIObjects and self.m_aUIObjects[i] or nil
end

function AbsLayoutManager:calculatePlaneSize()
  return self
end

function AbsLayoutManager:resetPlaneSize()
  if not self.m_bHasCalculatedPlaneSize then
    self:calculatePlaneSize()
  end
  local uiPlane = getglobal(self.m_szRelativeTo)
  if not uiPlane then
    return self
  end
  uiPlane:SetWidth(self.m_iPlaneWidth)
  uiPlane:SetHeight(self.m_iPlaneHeight)
  return self
end

function AbsLayoutManager:resetPlaneWithMinimalSize(iMinWidth, iMinHeight)
  if not self.m_bHasCalculatedPlaneSize then
    self:calculatePlaneSize()
  end
  local uiPlane = getglobal(self.m_szRelativeTo)
  if not uiPlane then
    return self
  end
  iMinWidth = iMinWidth > self.m_iPlaneWidth and iMinWidth or self.m_iPlaneWidth
  iMinHeight = iMinHeight > self.m_iPlaneHeight and iMinHeight or self.m_iPlaneHeight
  uiPlane:SetWidth(iMinWidth)
  uiPlane:SetHeight(iMinHeight)
  return self
end

function AbsLayoutManager:resetOtherPlaneSize(szOtherUIName)
  if not self.m_bHasCalculatedPlaneSize then
    self:calculatePlaneSize()
  end
  if not szOtherUIName then
    return self
  end
  local uiOther = getglobal(szOtherUIName)
  if not uiOther then
    return self
  end
  uiOther:SetWidth(self.m_iPlaneWidth)
  uiOther:SetHeight(self.m_iPlaneHeight)
  return self
end

function AbsLayoutManager:resetOtherPlaneWithMinimalSize(szOtherUIName, iMinWidth, iMinHeight)
  if not self.m_bHasCalculatedPlaneSize then
    self:calculatePlaneSize()
  end
  if not szOtherUIName then
    return self
  end
  local uiOther = getglobal(szOtherUIName)
  iMinWidth = iMinWidth > self.m_iPlaneWidth and iMinWidth or self.m_iPlaneWidth
  iMinHeight = iMinHeight > self.m_iPlaneHeight and iMinHeight or self.m_iPlaneHeight
  uiOther:SetWidth(iMinWidth)
  uiOther:SetHeight(iMinHeight)
  return self
end

function AbsLayoutManager:layoutAll(iCount)
  self.m_iLayoutEndIndex = iCount
  return self
end

function AbsLayoutManager:setFromLeftToRight()
  self.m_bFromLeftToRight = true
  return self
end

function AbsLayoutManager:setFromRightToLeft()
  self.m_bFromLeftToRight = false
  return self
end

function AbsLayoutManager:setFromTopToBottom()
  self.m_bFromTopToBottom = true
  return self
end

function AbsLayoutManager:setFromBottomToTop()
  self.m_bFromTopToBottom = false
  return self
end

function AbsLayoutManager:findIrregularUI(szUIName)
  if not szUIName then
    return self
  end
  local ui = getglobal(szUIName)
  if not ui then
    return self
  end
  for i = 1, #self.m_aUIObjects do
    if self.m_aUIObjects[i] == ui then
      return self, self.m_aUIObjects[i]
    end
  end
end

function AbsLayoutManager:removeIrregularUI(szUIName)
  if not szUIName then
    return self
  end
  local ui = getglobal(szUIName)
  if not ui then
    return self
  end
  for i = 1, #self.m_aUIObjects do
    if self.m_aUIObjects[i] == ui then
      table.remove(self.m_aUIObjects, i)
      break
    end
  end
  return self
end

function AbsLayoutManager:addIrregularUI(szUIName)
  if not szUIName then
    return self
  end
  local ui = getglobal(szUIName)
  if not ui then
    return self
  end
  self.m_aUIObjects[#self.m_aUIObjects + 1] = ui
  return self
end

function AbsLayoutManager:addRegularCount(szNamePrefix, iCount)
  return self:addRegularUICount(szNamePrefix, iCount)
end

function AbsLayoutManager:addRegularUICount(szNamePrefix, iCount)
  if not szNamePrefix then
    return self
  end
  if not iCount or iCount <= 0 then
    return self
  end
  local aUIObjects = self.m_aUIObjects
  for i = 1, iCount do
    local ui = getglobal(szNamePrefix .. i)
    if ui then
      aUIObjects[#aUIObjects + 1] = ui
    end
  end
  return self
end

function AbsLayoutManager:addRegularUIFromTo(szNamePrefix, iFrom, iTo)
  if not szNamePrefix then
    return self
  end
  if not iFrom or not iTo then
    return self
  end
  if iTo < iFrom then
    return self
  end
  local aUIObjects = self.m_aUIObjects
  for i = iFrom, iTo do
    local ui = getglobal(szNamePrefix .. i)
    if ui then
      aUIObjects[#aUIObjects + 1] = ui
    end
  end
  return self
end

function AbsLayoutManager:removeAll()
  self.m_aUIObjects = {}
  return self
end

function AbsLayoutManager:hideRestUI()
  local aUIObjects = self.m_aUIObjects
  local length = #aUIObjects
  if length <= 0 or length < self.m_iLayoutEndIndex then
    return self
  end
  for i = self.m_iLayoutEndIndex + 1, length do
    aUIObjects[i]:Hide()
  end
  return self
end

function AbsLayoutManager:setDebug(bDebug)
  self.m_bDebug = bDebug or false
  return self
end

function AbsLayoutManager:resetUIWidth(iWidth)
  local aUIObjects = self.m_aUIObjects
  local length = #aUIObjects
  if length <= 0 then
    return self
  end
  for i = 1, length do
    aUIObjects[i]:SetWidth(iWidth)
  end
  return self
end

function AbsLayoutManager:resetUIHeight(iHeight)
  local aUIObjects = self.m_aUIObjects
  local length = #aUIObjects
  if length <= 0 then
    return self
  end
  for i = 1, length do
    aUIObjects[i]:SetHeight(iHeight)
  end
  return self
end

function AbsLayoutManager:resetUISize(iWidth, iHeight)
  local aUIObjects = self.m_aUIObjects
  local length = #aUIObjects
  if length <= 0 then
    return self
  end
  for i = 1, length do
    aUIObjects[i]:SetSize(iWidth, iHeight)
  end
  return self
end

function AbsLayoutManager:resetUIFontSize(iFontSize)
  local aUIObjects = self.m_aUIObjects
  local length = #aUIObjects
  if length <= 0 then
    return self
  end
  for i = 1, length do
    if aUIObjects[i].SetFontSize then
      aUIObjects[i]:SetFontSize(iFontSize)
    end
  end
  return self
end

local AbsGridLayoutManager = {}
ClassesCache:insertSuperClass(AbsGridLayoutManager, AbsLayoutManager)

function AbsGridLayoutManager:onRecycle()
  local AbsGridLayoutManager = self.super
  AbsGridLayoutManager.super.onRecycle(self)
  self.m_bHorizontal = true
  return self
end

function AbsGridLayoutManager:calculatePlaneSize()
  local iTargetWidth, iTargetHeight
  if self.m_bHorizontal then
    local iRow = self.m_clsMath.ceil((self.m_iCount - 1) / self.m_iMaxColumn)
    iTargetWidth = 2 * self.m_iOffsetX + self.m_iMaxColumn * (self.m_iMarginX + self.m_iBoxItemWidth) - self.m_iMarginX
    iTargetHeight = 2 * self.m_iOffsetY + iRow * (self.m_iMarginY + self.m_iBoxItemHeight) - self.m_iMarginY
  else
    local iColumn = self.m_clsMath.ceil((self.m_iCount - 1) / self.m_iMaxRow)
    iTargetWidth = 2 * self.m_iOffsetX + iColumn * (self.m_iMarginX + self.m_iBoxItemWidth) - self.m_iMarginX
    iTargetHeight = 2 * self.m_iOffsetY + self.m_iMaxRow * (self.m_iMarginY + self.m_iBoxItemHeight) - self.m_iMarginY
  end
  self.m_iPlaneWidth = iTargetWidth
  self.m_iPlaneHeight = iTargetHeight
  self.m_bHasCalculatedPlaneSize = true
  return self
end

function AbsGridLayoutManager:onLayoutGrid(uiTarget, iCurrentRow, iCurrentColumn)
  local totalOffsetX = self.m_iOffsetX + (iCurrentColumn - 1) * (self.m_iMarginX + self.m_iBoxItemWidth)
  local totalOffsetY = self.m_iOffsetY + (iCurrentRow - 1) * (self.m_iMarginY + self.m_iBoxItemHeight)
  uiTarget:SetPoint(self.m_szPoint, self.m_szRelativeTo, self.m_szRelativePoint, totalOffsetX, totalOffsetY)
end

function AbsGridLayoutManager:onLayoutIndex(index)
  if not self.m_szNamePrefix or #self.m_szNamePrefix <= 0 then
    return
  end
  local uiTarget = getglobal(self.m_szNamePrefix .. index)
  if self.m_bHorizontal then
    self:onLayoutGrid(uiTarget, self.m_clsMath.floor((index - 1) / self.m_iMaxColumn) + 1, (index - 1) % self.m_iMaxColumn + 1)
  else
    self:onLayoutGrid(uiTarget, (index - 1) % self.m_iMaxRow + 1, self.m_clsMath.floor((index - 1) / self.m_iMaxRow) + 1)
  end
end

function AbsGridLayoutManager:layoutAll(iCount)
  self.m_iCount = iCount
  self.m_iLayoutEndIndex = iCount
  for i = 1, iCount do
    self:onLayoutIndex(i)
  end
  return self
end

local AbsHorizontalSplitLayoutManager = {}
ClassesCache:insertSuperClass(AbsHorizontalSplitLayoutManager, AbsLayoutManager)

function AbsHorizontalSplitLayoutManager:layoutAll(iMaxVisibleCount, iMaxCount)
  iMaxVisibleCount = iMaxCount < iMaxVisibleCount and iMaxCount or iMaxVisibleCount
  self.m_iLayoutEndIndex = iMaxVisibleCount
  local iMiddleIndex = math.ceil(iMaxVisibleCount / 2)
  local szOriginalPoint = self.m_szPoint
  local szNamePrefix = self.m_szNamePrefix
  local szRelativeTo = self.m_szRelativeTo
  local iMarginX = self.m_iMarginX
  local iMarginY = self.m_iMarginY
  local szRelativePoint = self.m_szRelativePoint
  local totalOffsetX, totalOffsetY, uiObject
  local szVerticalPoint = szOriginalPoint
  local szMiddleIndexPoint = "center"
  if string.find(szOriginalPoint, "top", 1, true) then
    szVerticalPoint = "top"
    szMiddleIndexPoint = szVerticalPoint
  elseif string.find(szOriginalPoint, "bottom", 1, true) then
    szVerticalPoint = "bottom"
    szMiddleIndexPoint = szVerticalPoint
  end
  if iMaxVisibleCount % 2 == 0 then
    totalOffsetY = self.m_iOffsetY
    for i = iMiddleIndex, 1, -1 do
      totalOffsetX = self.m_iMarginX / 2 + (self.m_iBoxItemWidth + self.m_iMarginX) * (iMiddleIndex - i)
      totalOffsetX = -totalOffsetX
      uiObject = getglobal(szNamePrefix .. i)
      if uiObject then
        uiObject:SetPoint(szVerticalPoint .. "right", szRelativeTo, szRelativePoint, totalOffsetX, totalOffsetY)
      end
    end
    for i = iMiddleIndex + 1, iMaxVisibleCount do
      totalOffsetX = self.m_iMarginX / 2 + (self.m_iBoxItemWidth + self.m_iMarginX) * (i - iMiddleIndex - 1)
      uiObject = getglobal(szNamePrefix .. i)
      if uiObject then
        uiObject:SetPoint(szVerticalPoint .. "left", szRelativeTo, szRelativePoint, totalOffsetX, totalOffsetY)
      end
    end
  else
    totalOffsetY = self.m_iOffsetY
    uiObject = getglobal(szNamePrefix .. iMiddleIndex)
    if uiObject then
      uiObject:SetPoint(szMiddleIndexPoint, szRelativeTo, szRelativePoint, 0, totalOffsetY)
    end
    for i = iMiddleIndex - 1, 1, -1 do
      totalOffsetX = self.m_iBoxItemWidth / 2 + self.m_iMarginX * (iMiddleIndex - i) + self.m_iBoxItemWidth * (iMiddleIndex - 1 - i)
      totalOffsetX = -totalOffsetX
      uiObject = getglobal(szNamePrefix .. i)
      if uiObject then
        uiObject:SetPoint(szVerticalPoint .. "right", szRelativeTo, szRelativePoint, totalOffsetX, totalOffsetY)
      end
    end
    for i = iMiddleIndex + 1, iMaxVisibleCount do
      totalOffsetX = self.m_iBoxItemWidth / 2 + self.m_iMarginX * (i - iMiddleIndex) + self.m_iBoxItemWidth * (i - 1 - iMiddleIndex)
      uiObject = getglobal(szNamePrefix .. i)
      if uiObject then
        uiObject:SetPoint(szVerticalPoint .. "left", szRelativeTo, szRelativePoint, totalOffsetX, totalOffsetY)
      end
    end
  end
  for i = 1, iMaxVisibleCount do
    uiObject = getglobal(szNamePrefix .. i)
    if uiObject then
      uiObject:Show()
    end
  end
  for i = iMaxVisibleCount + 1, iMaxCount do
    uiObject = getglobal(szNamePrefix .. i)
    if uiObject then
      uiObject:Hide()
    end
  end
  return self
end

local AbsRelativeOffsetGridLayoutManager = {}
ClassesCache:insertSuperClass(AbsRelativeOffsetGridLayoutManager, AbsLayoutManager)

function AbsRelativeOffsetGridLayoutManager:layoutAll(iCount)
  local bDebug = self.m_bDebug
  local iMarginX = self.m_iMarginX
  local iMarginY = self.m_iMarginY
  local aUIObjects = self.m_aUIObjects
  iMarginX = math.abs(iMarginX)
  iMarginY = math.abs(iMarginY)
  iMarginX = self.m_bFromLeftToRight and iMarginX or -iMarginX
  iMarginY = self.m_bFromTopToBottom and iMarginY or -iMarginY
  local length = iCount and iCount < #aUIObjects and iCount or #aUIObjects
  if bDebug then
    print("layoutAll(): length = ", length)
  end
  if length <= 0 then
    return self
  end
  self.m_iLayoutEndIndex = length
  if self.m_bHorizontal then
    local iMaxColumn = self.m_iMaxColumn
    local szPoint = self.m_bFromLeftToRight and "left" or "right"
    local szRelativePoint = self.m_bFromLeftToRight and "right" or "left"
    local szHeadPoint = self.m_bFromTopToBottom and "top" or "bottom"
    local szHeadRelativePoint = self.m_bFromTopToBottom and "bottom" or "top"
    aUIObjects[1]:SetPoint(self.m_szPoint, self.m_szRelativeTo, self.m_szRelativePoint, self.m_iOffsetX, self.m_iOffsetY)
    for i = 2, length do
      aUIObjects[i]:Show()
      if i % iMaxColumn == 1 then
        aUIObjects[i]:SetPoint(szHeadPoint, aUIObjects[i - iMaxColumn]:GetName(), szHeadRelativePoint, 0, iMarginY)
      else
        aUIObjects[i]:SetPoint(szPoint, aUIObjects[i - 1]:GetName(), szRelativePoint, iMarginX, 0)
      end
    end
  else
    local iMaxRow = self.m_iMaxRow
    if bDebug then
      print("layoutAll(): iMaxRow = ", iMaxRow)
    end
    local szPoint = self.m_bFromTopToBottom and "top" or "bottom"
    local szRelativePoint = self.m_bFromTopToBottom and "bottom" or "top"
    local szHeadPoint = self.m_bFromLeftToRight and "left" or "right"
    local szHeadRelativePoint = self.m_bFromLeftToRight and "right" or "left"
    aUIObjects[1]:SetPoint(self.m_szPoint, self.m_szRelativeTo, self.m_szRelativePoint, self.m_iOffsetX, self.m_iOffsetY)
    for i = 2, length do
      aUIObjects[i]:Show()
      if i % iMaxRow == 1 then
        aUIObjects[i]:SetPoint(szHeadPoint, aUIObjects[i - iMaxRow]:GetName(), szHeadRelativePoint, iMarginX, 0)
      else
        aUIObjects[i]:SetPoint(szPoint, aUIObjects[i - 1]:GetName(), szRelativePoint, 0, iMarginY)
      end
    end
  end
  if bDebug then
    print("layoutAll(): end")
  end
  return self
end

function AbsRelativeOffsetGridLayoutManager:calculatePlaneSize()
  local math = _G.math
  local iMarginX = math.abs(self.m_iMarginX)
  local iMarginY = math.abs(self.m_iMarginY)
  local iOffsetX = math.abs(self.m_iOffsetX)
  local iOffsetY = math.abs(self.m_iOffsetY)
  local aUIObjects = self.m_aUIObjects
  iMarginX = self.m_bFromLeftToRight and iMarginX or -iMarginX
  iMarginY = self.m_bFromTopToBottom and iMarginY or -iMarginY
  local length = self.m_iLayoutEndIndex or #aUIObjects
  if length <= 0 then
    return self
  end
  local iMaxHeight = 2 * iOffsetY
  local iMaxWidth = 2 * iOffsetX
  local iMaxRow, iMaxColumn
  local iMaxColumnHeight = 0
  local iColumnHeight = 0
  local iMaxRowWidth = 0
  local iRowWidth = 0
  if self.m_bHorizontal then
    iMaxColumn = self.m_iMaxColumn
    if iMaxColumn == 0 then
      return self
    end
    iMaxRow = math.ceil(length / iMaxColumn)
    iMaxWidth = iMaxWidth + (iMaxColumn - 1) * iMarginX
    iMaxHeight = iMaxHeight + (iMaxRow - 1) * iMarginY
    print("calculatePlaneSize(): iMaxColumn = " + iMaxColumn)
    print("calculatePlaneSize(): iMaxRow = " + iMaxRow)
    for i = 1, iMaxRow do
      iRowWidth = 0
      for j = 1, iMaxColumn do
        local index = (i - 1) * iMaxRow + j
        if length < index then
          break
        end
        iRowWidth = iRowWidth + aUIObjects[index]:GetWidth()
      end
      if iMaxRowWidth < iRowWidth then
        iMaxRowWidth = iRowWidth
      end
    end
    for j = 1, iMaxColumn do
      iColumnHeight = 0
      for i = 1, iMaxRow do
        local index = (i - 1) * iMaxColumn + j
        print("calculatePlaneSize(): index = " + index)
        if length < index then
          break
        end
        iColumnHeight = iColumnHeight + aUIObjects[index]:GetHeight()
      end
      print("calculatePlaneSize(): iColumnHeight = " + iColumnHeight)
      if iMaxColumnHeight < iColumnHeight then
        iMaxColumnHeight = iColumnHeight
      end
    end
  else
    iMaxRow = self.m_iMaxRow
    if iMaxRow == 0 then
      return self
    end
    iMaxColumn = math.ceil(length / iMaxRow)
    iMaxWidth = iMaxWidth + (iMaxColumn - 1) * iMarginX
    iMaxHeight = iMaxHeight + (iMaxRow - 1) * iMarginY
    for j = 1, iMaxColumn do
      iColumnHeight = 0
      for i = 1, iMaxRow do
        local index = (j - 1) * iMaxColumn + i + 1
        if length < index then
          break
        end
        iColumnHeight = iColumnHeight + aUIObjects[index]:GetHeight()
      end
      if iMaxColumnHeight < iColumnHeight then
        iMaxColumnHeight = iColumnHeight
      end
    end
    for i = 1, iMaxRow do
      iRowWidth = 0
      for j = 1, iMaxColumn do
        local index = (j - 1) * iMaxRow + i + 1
        if length < index then
          break
        end
        iRowWidth = iRowWidth + aUIObjects[index]:GetWidth()
      end
      if iMaxRowWidth < iRowWidth then
        iMaxRowWidth = iRowWidth
      end
    end
  end
  iMaxHeight = iMaxHeight + iMaxColumnHeight
  iMaxWidth = iMaxWidth + iMaxRowWidth
  self.m_iPlaneWidth = iMaxWidth
  self.m_iPlaneHeight = iMaxHeight
  self.m_bHasCalculatedPlaneSize = true
  return self
end

local AbsLinearLayoutManager = {}
ClassesCache:insertSuperClass(AbsLinearLayoutManager, AbsLayoutManager)

function AbsLinearLayoutManager:onRecycle()
  local AbsLinearLayoutManager = self.super
  AbsLinearLayoutManager.super.onRecycle(self)
  self.m_szPoint = "center"
  return self
end

function AbsLinearLayoutManager:layoutAll()
  local aUIObjects = self.m_aUIObjects
  local length = #aUIObjects
  if length <= 0 then
    return self
  end
  self.m_iLayoutEndIndex = length
  if self.m_bHorizontal then
    local iMarginX = self.m_clsMath.abs(self.m_iMarginX)
    local bFromLeftToRight = self.m_bFromLeftToRight
    aUIObjects[1]:SetPoint(self.m_szPoint, self.m_szRelativeTo, self.m_szRelativePoint, self.m_iOffsetX, self.m_iOffsetY)
    for i = 2, length do
      if bFromLeftToRight then
        aUIObjects[i]:SetPoint("left", aUIObjects[i - 1]:GetName(), "right", iMarginX, 0)
      else
        aUIObjects[i]:SetPoint("right", aUIObjects[i - 1]:GetName(), "left", -iMarginX, 0)
      end
    end
  else
    local iMarginY = self.m_clsMath.abs(self.m_iMarginY)
    local bFromTopToBottom = self.m_bFromTopToBottom
    aUIObjects[1]:SetPoint(self.m_szPoint, self.m_szRelativeTo, self.m_szRelativePoint, self.m_iOffsetX, self.m_iOffsetY)
    for i = 2, length do
      if bFromTopToBottom then
        aUIObjects[i]:SetPoint("top", aUIObjects[i - 1]:GetName(), "bottom", 0, iMarginY)
      else
        aUIObjects[i]:SetPoint("bottom", aUIObjects[i - 1]:GetName(), "top", 0, -iMarginY)
      end
    end
  end
  return self
end

function AbsLinearLayoutManager:calculatePlaneSize()
  local iTotalHeight = 0
  local iTotalWidth = 0
  local aUIObjects = self.m_aUIObjects
  local length = #aUIObjects
  if length <= 0 then
    return self
  end
  if self.m_bHorizontal then
    local iTempHeight
    local iMaxHeight = 0
    iTotalWidth = 2 * self.m_iOffsetX
    for i = 1, length do
      iTotalWidth = iTotalWidth + aUIObjects[i]:GetWidth()
      iTempHeight = aUIObjects[i]:GetHeight()
      iMaxHeight = iMaxHeight < iTempHeight and iTempHeight or iMaxHeight
    end
    iTotalWidth = iTotalWidth + (length - 1) * self.m_iMarginX
    iTotalHeight = iMaxHeight + 2 * self.m_iMarginY
  else
    local iTempWidth
    local iMaxWidth = 0
    iTotalHeight = 2 * self.m_iOffsetY
    for i = 1, length do
      iTotalHeight = iTotalHeight + aUIObjects[i]:GetHeight()
      iTempWidth = aUIObjects[i]:GetWidth()
      iMaxWidth = iMaxWidth < iTempWidth and iTempWidth or iMaxWidth
    end
    iTotalWidth = iMaxWidth + 2 * self.m_iMarginX
    iTotalHeight = iTotalHeight + (length - 1) * self.m_iMarginY
  end
  self.m_iPlaneWidth = iTotalWidth
  self.m_iPlaneHeight = iTotalHeight
  self.m_bHasCalculatedPlaneSize = true
  return self
end

local LayoutManagerFactory = {AbsLayoutManager = AbsLayoutManager}
_G.LayoutManagerFactory = LayoutManagerFactory

function LayoutManagerFactory:newGridLayoutManager()
  return ClassesCache:obtain("GridLayoutManager", AbsGridLayoutManager)
end

function LayoutManagerFactory:newHorizontalSplitLayoutManager()
  return ClassesCache:obtain("HorizontalSplitLayoutManager", AbsHorizontalSplitLayoutManager)
end

function LayoutManagerFactory:newRelativeOffsetGridLayoutManager()
  return ClassesCache:obtain("RelativeOffsetGridLayoutManager", AbsRelativeOffsetGridLayoutManager)
end

function LayoutManagerFactory:newLinearLayoutManager()
  return ClassesCache:obtain("LinearLayoutManager", AbsLinearLayoutManager)
end
