local math = _G.math
local ScreenEdgeDrawerAnimator = {DRAWER_DELAY_FACTOR = 0.15}

function ScreenEdgeDrawerAnimator:onRecycle()
  if not self.IconSlideInAnimator then
    self.IconSlideInAnimator = AnimatorFactory:newTranslationAnimator()
    self.IconSlideInAnimator:setOnAnimationListener(self)
  end
  if not self.DrawerSlideInAnimator then
    self.DrawerSlideInAnimator = AnimatorFactory:newTranslationAnimator()
    self.DrawerSlideInAnimator:setOnAnimationListener(self)
    self.DrawerSlideInAnimator:setInterpolator(InterpolatorFactory:newAccelerateDecelerateInterpolator())
  end
  if not self.IconSlideOutAnimator then
    self.IconSlideOutAnimator = AnimatorFactory:newTranslationAnimator()
    self.IconSlideOutAnimator:setOnAnimationListener(self)
  end
  if not self.DrawerSlideOutAnimator then
    self.DrawerSlideOutAnimator = AnimatorFactory:newTranslationAnimator()
    self.DrawerSlideOutAnimator:setOnAnimationListener(self)
    self.DrawerSlideOutAnimator:setInterpolator(InterpolatorFactory:newAccelerateDecelerateInterpolator())
  end
  if not self.KeepVisibleTimer then
    self.KeepVisibleTimer = TimerFactory:newUIUpdateTimer()
    self.KeepVisibleTimer:setOnTimerListener(self)
  end
  self.uiIcon = nil
  self.uiDrawer = nil
  self.m_bVisible = false
  self.m_bIsSlidingOut = false
  self.slideInSecond = 1
  self.slideOutSecond = 1
  self.m_fKeepVisibleSecond = 10
end

function ScreenEdgeDrawerAnimator:onUpdate(interval)
  self.IconSlideInAnimator:onUpdate(interval)
  self.DrawerSlideInAnimator:onUpdate(interval)
  self.IconSlideOutAnimator:onUpdate(interval)
  self.DrawerSlideOutAnimator:onUpdate(interval)
  self.KeepVisibleTimer:onUpdate(interval)
end

function ScreenEdgeDrawerAnimator:setIconUI(szUIName)
  local edge = UIFrameMgr:GetScreenEdge()
  if 4 < edge then
    local scale = UIFrameMgr:GetScreenScaleX()
    local ui = getglobal(szUIName)
    local anchorX = ui:GetAnchorOffsetX() - edge / scale
    local anchorY = ui:GetAnchorOffsetY()
    ui:SetAnchorOffset(anchorX, anchorY)
  end
  self.IconSlideInAnimator:setUIName(szUIName)
  self.IconSlideOutAnimator:setUIName(szUIName)
  return self
end

function ScreenEdgeDrawerAnimator:setDrawerUI(szUIName)
  self.DrawerSlideInAnimator:setUIName(szUIName)
  self.DrawerSlideOutAnimator:setUIName(szUIName)
  return self
end

function ScreenEdgeDrawerAnimator:setSlideInSecond(fSeconds)
  self.IconSlideInAnimator:setDuration(fSeconds)
  self.DrawerSlideInAnimator:setDuration(fSeconds * (1 - self.DRAWER_DELAY_FACTOR) * 0.75)
  return self
end

function ScreenEdgeDrawerAnimator:setSlideOutSecond(fSeconds)
  self.IconSlideOutAnimator:setDuration(fSeconds)
  self.DrawerSlideOutAnimator:setDuration(fSeconds * (1 - self.DRAWER_DELAY_FACTOR) * 0.75)
  return self
end

function ScreenEdgeDrawerAnimator:setKeepVisibleSecond(fSeconds)
  self.m_fKeepVisibleSecond = fSeconds
  return self
end

function ScreenEdgeDrawerAnimator:fromLeftToRight()
  self.IconSlideInAnimator:setTranslateXSelfPercentage(0.5)
  self.IconSlideInAnimator:setTranslateY(0)
  self.DrawerSlideInAnimator:setTranslateXSelfPercentage(1)
  self.DrawerSlideInAnimator:setTranslateY(0)
  self.IconSlideOutAnimator:setTranslateXSelfPercentage(-0.5)
  self.IconSlideOutAnimator:setTranslateY(0)
  self.DrawerSlideOutAnimator:setTranslateXSelfPercentage(-1)
  self.DrawerSlideOutAnimator:setTranslateY(0)
  return self
end

function ScreenEdgeDrawerAnimator:onAnimationUpdate(Animator, percentage)
  if Animator == self.IconSlideInAnimator then
    self.m_bVisible = true
  elseif Animator == self.IconSlideOutAnimator then
    self.m_bVisible = true
    self.m_bIsSlidingOut = true
  end
end

function ScreenEdgeDrawerAnimator:onAnimationEnd(Animator)
  if Animator == self.IconSlideInAnimator then
    self.m_bVisible = true
    self.KeepVisibleTimer:start(self.m_fKeepVisibleSecond)
  elseif Animator == self.IconSlideOutAnimator then
    self.m_bIsSlidingOut = false
    self.m_bVisible = false
  end
end

function ScreenEdgeDrawerAnimator:onTimerFinish(Timer)
  if Timer == self.KeepVisibleTimer then
    self.IconSlideOutAnimator:markAnchorOffset()
    self.DrawerSlideOutAnimator:markAnchorOffset()
    self.IconSlideOutAnimator:start()
    self.DrawerSlideOutAnimator:start()
  end
end

function ScreenEdgeDrawerAnimator:start()
  if self.m_bVisible then
    self.KeepVisibleTimer:start(self.m_fKeepVisibleSecond)
    return
  end
  self.IconSlideInAnimator:start()
  self.DrawerSlideInAnimator:start()
end

local OverflowBarAnimator = {DEFAULT_DURATION = 0.5}

function OverflowBarAnimator:onRecycle()
  self.m_bDebug = false
  self.m_iOld = 0
  self.m_iCur = 0
  self.m_iOldMax = 0
  self.m_iMax = 0
  self.m_iMin = 0
  self.m_iOldOverflow = 0
  self.m_iOverflow = 0
  self.m_aQueuedTargets = {}
  self.m_iOldPreview = 0
  self.m_bIsAnimating = false
  self.m_iValueChangeVelocity = 0
  self.m_iPreviewChangeVelocity = -5
  self.m_iMaxChangeVelocity = 5
  self.m_iOverflowChangeVelocity = 5
  self.m_iChangeCount = 10
end

function OverflowBarAnimator:debug(debug)
  self.m_bDebug = debug
  return self
end

function OverflowBarAnimator:set(value)
  if value < 1.0E-4 then
    value = 0
  end
  if self.m_bIsAnimating then
    if value < self.m_iOld and self.m_iCur < self.m_iOld then
      self.m_iCur = value
      self.m_iValueChangeVelocity = (value - self.m_iOld) / self.m_iChangeCount
      self.m_iPreviewChangeVelocity = (self.m_iCur - self.m_iMax) / self.m_iChangeCount
    elseif value > self.m_iOld and self.m_iCur > self.m_iOld then
      self.m_iCur = value
      self.m_iValueChangeVelocity = (value - self.m_iOld) / self.m_iChangeCount
    elseif math.abs(value - self.m_iCur) <= 1 then
      self.m_iCur = value
      self.m_iValueChangeVelocity = (value - self.m_iOld) / self.m_iChangeCount
      self.m_iPreviewChangeVelocity = (value - self.m_iMax) / self.m_iChangeCount
    else
      self.m_aQueuedTargets[#self.m_aQueuedTargets + 1] = value
    end
    return
  end
  self.m_iOld = self.m_iCur
  self.m_iCur = value
  return self
end

function OverflowBarAnimator:setMax(iMax)
  if math.abs(self.m_iMax - iMax) < 1 then
    return self
  end
  self.m_iOldMax = self.m_iMax
  self.m_iMax = iMax
  return self
end

function OverflowBarAnimator:setMin(iMin)
  self.m_iMin = iMin
  return self
end

function OverflowBarAnimator:setOverflow(iOverflow)
  if self.m_iCur <= self.m_iMax and self.m_iOld > self.m_iMax then
    self.m_iOldOverflow = self.m_iOverflow
    self.m_iOverflow = 0
  elseif self.m_iCur > self.m_iMax and self.m_iOld <= self.m_iMax then
    self.m_iOldOverflow = 0
    self.m_iOverflow = iOverflow
  elseif self.m_iCur > self.m_iMax and self.m_iOld >= self.m_iMax then
    self.m_iOldOverflow = self.m_iOverflow
    self.m_iOverflow = iOverflow
  else
    self.m_iOldOverflow = self.m_iOverflow
    self.m_iOverflow = iOverflow
  end
  self.m_iOverflowChangeVelocity = 2 * (self.m_iOverflow - self.m_iOldOverflow) / self.m_iChangeCount
  return self
end

function OverflowBarAnimator:setBarUI(szUIName)
  self.uiBar = getglobal(szUIName)
  return self
end

function OverflowBarAnimator:setCurValueUI(szUIName)
  self.uiCurValue = getglobal(szUIName)
  return self
end

function OverflowBarAnimator:setLossValueUI(szUIName)
  self.uiLossValue = getglobal(szUIName)
  return self
end

function OverflowBarAnimator:setOverflowValueUI(szUIName)
  self.uiOverflowValue = getglobal(szUIName)
  return self
end

function OverflowBarAnimator:setCurOverflowValueUI(szUIName)
  self.uiCurOverflowValue = getglobal(szUIName)
  return self
end

function OverflowBarAnimator:setCursorUI(szUIName)
  self.texCursor = getglobal(szUIName)
  return self
end

function OverflowBarAnimator:setValueChangeCount(iCount)
  self.m_iChangeCount = iCount
  return self
end

function OverflowBarAnimator:onTick()
  if self.m_iOldMax ~= self.m_iMax then
    self:__onChangeMax()
  end
  if self.m_iOld >= self.m_iMax then
    if self.m_iOldOverflow ~= self.m_iOverflow then
      self:__onChangeOverflow()
    end
    self.uiOverflowValue:Show()
  else
    self.uiOverflowValue:Hide()
  end
  if self.m_iCur <= self.m_iOldPreview and self.m_iOld <= self.m_iOldMax then
    self:__onChangeLoss()
  else
    self.texCursor:Hide()
  end
  if self.m_iOld ~= self.m_iCur then
    self.m_bIsAnimating = true
    self:__onChangeValue()
  else
    self.m_bIsAnimating = false
    if #self.m_aQueuedTargets > 0 then
      self.m_iOld = self.m_iCur
      self.m_iCur = table.remove(self.m_aQueuedTargets, 1)
      while #self.m_aQueuedTargets > 0 do
        if self.m_aQueuedTargets[1] == self.m_iCur then
          table.remove(self.m_aQueuedTargets, 1)
        else
          break
        end
      end
      self:notifyChange()
    else
      self.texCursor:Hide()
    end
  end
end

function OverflowBarAnimator:__onChangeOverflow()
  local iMaxWidth = self.uiBar:GetWidth()
  self.m_iOldOverflow = self.m_iOldOverflow + self.m_iOverflowChangeVelocity
  if self.m_iOldOverflow >= self.m_iOverflow then
    self.m_iOldOverflow = self.m_iOverflow
  end
  if self.m_iOldOverflow <= 0 then
    self.m_iOldOverflow = 0
  end
  local iOverflowWidth
  if self.m_iOverflow > self.m_iMax then
    iOverflowWidth = self.m_iOldOverflow / self.m_iOverflow * iMaxWidth
  else
    iOverflowWidth = self.m_iOldOverflow / self.m_iMax * iMaxWidth
  end
  self.uiOverflowValue:SetWidth(iOverflowWidth)
  self.uiOverflowValue:ChangeTexUVWidth(iOverflowWidth)
end

function OverflowBarAnimator:__onChangeMax()
  if self.m_iOldMax == self.m_iMax then
    return
  end
  self.m_iOldMax = self.m_iOldMax + self.m_iMaxChangeVelocity
  if self.m_iMaxChangeVelocity > 0 and self.m_iOldMax > self.m_iMax then
    self.m_iOldMax = self.m_iMax
  end
  if self.m_iMaxChangeVelocity < 0 and self.m_iOldMax < self.m_iMax then
    self.m_iOldMax = self.m_iMax
  end
  if self.m_iOld > self.m_iOldMax or self.m_iOldMax <= 0 then
    local iMaxWidth = self.uiBar:GetWidth()
    self.uiCurValue:SetWidth(iMaxWidth)
    self.uiCurValue:ChangeTexUVWidth(iMaxWidth)
    self.uiCurOverflowValue:Hide()
    self.uiLossValue:Hide()
    self.texCursor:Hide()
    return
  end
  local iMaxWidth = self.uiBar:GetWidth()
  local iCurWidth = self.m_iOld / self.m_iOldMax * iMaxWidth
  self.uiCurValue:SetWidth(iCurWidth)
  self.uiCurValue:ChangeTexUVWidth(iCurWidth)
  self.uiCurOverflowValue:Hide()
  self.uiLossValue:Hide()
  self.texCursor:Hide()
end

function OverflowBarAnimator:__onChangeLoss()
  local iMaxWidth = self.uiBar:GetWidth()
  self.m_iOldPreview = self.m_iOldPreview + self.m_iPreviewChangeVelocity
  if self.m_iOldPreview >= self.m_iMax then
    self.m_iOldPreview = self.m_iMax
  end
  if self.m_iOldPreview <= self.m_iCur then
    self.m_iOldPreview = self.m_iCur
  end
  local iPreviewWidth = self.m_iOldPreview / self.m_iMax * iMaxWidth
  if iMaxWidth < iPreviewWidth then
    iPreviewWidth = iMaxWidth
  end
  self.uiLossValue:SetWidth(iPreviewWidth)
  self.uiLossValue:ChangeTexUVWidth(iPreviewWidth)
  self.uiLossValue:Show()
end

function OverflowBarAnimator:__onChangeValue()
  if self.m_iOld < 0 then
    self.m_iOld = self.m_iCur
    return
  elseif self.m_iCur < self.m_iOld then
    self:__onDecrease()
  elseif self.m_iCur > self.m_iOld then
    self:__onIncrease()
  end
end

function OverflowBarAnimator:__onIncrease()
  local iMaxWidth = self.uiBar:GetWidth()
  self.m_iOld = self.m_iOld + self.m_iValueChangeVelocity
  if self.m_iOld >= self.m_iCur then
    self.m_iOld = self.m_iCur
  end
  local iCurWidth
  if self.m_iOld <= self.m_iMax then
    iCurWidth = self.m_iOld / self.m_iMax * iMaxWidth
    self.uiCurValue:SetWidth(iCurWidth)
    self.uiCurValue:ChangeTexUVWidth(iCurWidth)
    self.uiCurOverflowValue:Hide()
    self.texCursor:SetPoint("right", self.uiCurValue:GetName(), "right", 0, 0)
  elseif self.m_iOld > self.m_iMax then
    if self.m_iMax > 0 then
      local iCurOverflowWidth
      if self.m_iOverflow > self.m_iMax then
        if self.m_iOld - self.m_iMax > self.m_iOverflow then
          self.m_iOld = self.m_iMax + self.m_iOverflow
        end
        iCurOverflowWidth = (self.m_iOld - self.m_iMax) / self.m_iOverflow * iMaxWidth
      else
        if self.m_iOld - self.m_iMax > self.m_iMax then
          self.m_iOld = self.m_iMax + self.m_iMax
        end
        iCurOverflowWidth = (self.m_iOld - self.m_iMax) / self.m_iMax * iMaxWidth
      end
      self.uiCurOverflowValue:SetWidth(iCurOverflowWidth)
      self.uiCurOverflowValue:ChangeTexUVWidth(iCurOverflowWidth)
      self.uiCurOverflowValue:Show()
      self.uiLossValue:Hide()
      self.texCursor:SetPoint("right", self.uiCurOverflowValue:GetName(), "right", 0, 0)
      self.uiCurValue:SetWidth(iMaxWidth)
      self.uiCurValue:ChangeTexUVWidth(iMaxWidth)
    else
      self.uiCurValue:SetWidth(iMaxWidth)
      self.uiCurValue:ChangeTexUVWidth(iMaxWidth)
      self.uiCurOverflowValue:Hide()
      self.texCursor:SetPoint("right", self.uiCurValue:GetName(), "right", 0, 0)
    end
  end
end

function OverflowBarAnimator:__onDecrease()
  local iMaxWidth = self.uiBar:GetWidth()
  self.m_iOld = self.m_iOld + self.m_iValueChangeVelocity
  if self.m_iOld <= self.m_iCur then
    self.m_iOld = self.m_iCur
  end
  if self.m_iOld <= self.m_iMax then
    local iCurWidth = self.m_iCur / self.m_iMax * iMaxWidth
    self.uiCurValue:SetWidth(iCurWidth)
    self.uiCurValue:ChangeTexUVWidth(iCurWidth)
    self.uiCurOverflowValue:Hide()
    self.texCursor:SetPoint("right", self.uiLossValue:GetName(), "right", 0, 0)
  elseif self.m_iOld > self.m_iMax then
    if self.m_iMax > 0 then
      local iCurOverflowWidth
      if self.m_iOverflow > self.m_iMax then
        if self.m_iOld - self.m_iMax > self.m_iOverflow then
          self.m_iOld = self.m_iMax + self.m_iOverflow
        end
        iCurOverflowWidth = (self.m_iOld - self.m_iMax) / self.m_iOverflow * iMaxWidth
      else
        if self.m_iOld - self.m_iMax > self.m_iMax then
          self.m_iOld = self.m_iMax + self.m_iMax
        end
        iCurOverflowWidth = (self.m_iOld - self.m_iMax) / self.m_iMax * iMaxWidth
      end
      self.uiCurOverflowValue:SetWidth(iCurOverflowWidth)
      self.uiCurOverflowValue:ChangeTexUVWidth(iCurOverflowWidth)
      self.uiCurOverflowValue:Show()
      self.texCursor:SetPoint("right", self.uiCurOverflowValue:GetName(), "right", 0, 0)
    else
      self.uiCurValue:SetWidth(iMaxWidth)
      self.uiCurValue:ChangeTexUVWidth(iMaxWidth)
      self.uiCurOverflowValue:Hide()
      self.texCursor:SetPoint("right", self.uiCurValue:GetName(), "right", 0, 0)
    end
  end
end

function OverflowBarAnimator:notifyChange()
  if self.m_bIsAnimating then
    return
  end
  self.m_bIsAnimating = true
  local iMaxWidth = self.uiBar:GetWidth()
  if self.m_iOld <= self.m_iMax then
    self.m_iOldPreview = self.m_iOld
  else
    self.m_iOldPreview = self.m_iMax
  end
  local iPreviewWidth
  if self.m_iCur < self.m_iOld then
    if self.m_iOld > self.m_iMax then
      iPreviewWidth = iMaxWidth
    else
      iPreviewWidth = self.m_iOld / self.m_iMax * iMaxWidth
    end
    self.uiLossValue:SetWidth(iPreviewWidth)
    self.uiLossValue:ChangeTexUVWidth(iPreviewWidth)
    self.uiLossValue:Show()
  else
    self.uiLossValue:Hide()
  end
  if self.m_iCur <= self.m_iOld then
    local iCurWidth
    if self.m_iCur > self.m_iMax then
      iCurWidth = iMaxWidth
    else
      iCurWidth = self.m_iCur / self.m_iMax * iMaxWidth
    end
    self.uiCurValue:SetWidth(iCurWidth)
    self.uiCurValue:ChangeTexUVWidth(iCurWidth)
  end
  if self.m_iOld >= self.m_iMax and self.m_iMax > 0 and 0 <= self.m_iOldOverflow and 0 < self.m_iOverflow then
    local iOverflowWidth
    if self.m_iOverflow > self.m_iMax then
      iOverflowWidth = self.m_iOldOverflow / self.m_iOverflow * iMaxWidth
    else
      iOverflowWidth = self.m_iOldOverflow / self.m_iMax * iMaxWidth
    end
    self.uiOverflowValue:SetWidth(iOverflowWidth)
    self.uiOverflowValue:ChangeTexUVWidth(iOverflowWidth)
    self.uiOverflowValue:Show()
  else
    self.uiOverflowValue:SetWidth(0)
    self.uiOverflowValue:ChangeTexUVWidth(0)
    self.uiOverflowValue:Hide()
  end
  if self.m_iOld > self.m_iMax and self.m_iMax > 0 then
    local iCurOverflowWidth
    if self.m_iOverflow > self.m_iMax then
      iCurOverflowWidth = (self.m_iOld - self.m_iMax) / self.m_iOverflow * iMaxWidth
    else
      iCurOverflowWidth = (self.m_iOld - self.m_iMax) / self.m_iMax * iMaxWidth
    end
    self.uiCurOverflowValue:SetWidth(iCurOverflowWidth)
    self.uiCurOverflowValue:ChangeTexUVWidth(iCurOverflowWidth)
    self.uiCurOverflowValue:Show()
  else
    self.uiCurOverflowValue:Hide()
  end
  if math.abs(self.m_iCur - self.m_iOld) > 1 then
    if self.m_iOld > self.m_iMax then
      self.texCursor:SetPoint("right", self.uiCurOverflowValue:GetName(), "right", 0, 0)
    else
      self.texCursor:SetPoint("right", self.uiCurValue:GetName(), "right", 0, 0)
    end
    self.texCursor:Show()
  else
    self.texCursor:Hide()
  end
  self.m_iValueChangeVelocity = (self.m_iCur - self.m_iOld) / self.m_iChangeCount
  local previewChangeCount
  if self.m_iCur < self.m_iMax and self.m_iOld > self.m_iMax then
    local basePercentage = (self.m_iMax - self.m_iCur) / (self.m_iOld - self.m_iCur)
    previewChangeCount = math.ceil(self.m_iChangeCount * basePercentage)
  else
    previewChangeCount = self.m_iChangeCount
  end
  self.m_iPreviewChangeVelocity = (self.m_iCur - self.m_iMax) / previewChangeCount
  self.m_iMaxChangeVelocity = 2 * (self.m_iMax - self.m_iOldMax) / self.m_iChangeCount
end

function OverflowBarAnimator:reset()
  print(debug.traceback())
  self.m_bIsAnimating = false
  self.m_iValueChangeVelocity = self.m_iCur - self.m_iOld / self.m_iChangeCount
  self.m_iPreviewChangeVelocity = (self.m_iCur - self.m_iMax) / self.m_iChangeCount
  self.m_iOld = self.m_iCur
  self.m_iOldMax = self.m_iMax
  self.m_iOldOverflow = self.m_iOverflow
  self:onReset()
end

function OverflowBarAnimator:onReset()
  local iMaxWidth = self.uiBar:GetWidth()
  if self.m_iOverflow > 0 and self.m_iCur > self.m_iMax then
    self.uiCurValue:SetWidth(iMaxWidth)
    self.uiCurValue:ChangeTexUVWidth(iMaxWidth)
    self.uiLossValue:Hide()
    self.uiOverflowValue:SetWidth(iMaxWidth)
    self.uiOverflowValue:ChangeTexUVWidth(iMaxWidth)
    self.uiOverflowValue:Show()
    local iCurOverflowWidth
    if self.m_iOverflow > self.m_iMax then
      iCurOverflowWidth = (self.m_iCur - self.m_iMax) / self.m_iOverflow * iMaxWidth
    else
      iCurOverflowWidth = (self.m_iCur - self.m_iMax) / self.m_iMax * iMaxWidth
    end
    self.uiCurOverflowValue:SetWidth(iCurOverflowWidth)
    self.uiCurOverflowValue:ChangeTexUVWidth(iCurOverflowWidth)
    self.uiCurOverflowValue:Show()
  else
    local iCurWidth = self.m_iCur / self.m_iMax * iMaxWidth
    self.uiCurValue:SetWidth(iCurWidth)
    self.uiCurValue:ChangeTexUVWidth(iCurWidth)
    self.uiLossValue:Hide()
    self.uiOverflowValue:SetWidth(0)
    self.uiOverflowValue:ChangeTexUVWidth(0)
    self.uiOverflowValue:Hide()
    self.uiCurOverflowValue:SetWidth(0)
    self.uiCurOverflowValue:ChangeTexUVWidth(0)
    self.uiCurOverflowValue:Hide()
  end
  self.texCursor:Hide()
end

local ComplexAnimatorFactory = {}
_G.ComplexAnimatorFactory = ComplexAnimatorFactory

function ComplexAnimatorFactory:newScreenEdgeDrawerAnimator()
  return ClassesCache:obtain("ScreenEdgeDrawerAnimator", ScreenEdgeDrawerAnimator)
end

function ComplexAnimatorFactory:newOverflowBarAnimator()
  return ClassesCache:obtain("OverflowBarAnimator", OverflowBarAnimator)
end
