local MaskView = Class("MaskView", ClassList.UIBaseView)

function MaskView:Create(param)
  return ClassList.MaskView.new(param)
end

function MaskView:Init(param)
  self.super:Init(param)
  self.root:makeFullScreen()
  self.empty = self.root:getChild("empty")
  self.rectHighlight = self.root:getChild("rectHighlight")
  self.circleHighlight = self.root:getChild("circleHighlight")
  self.handImg = self.root:getChild("handImg")
  self.root:SetFrameStrata(FS_HIGH)
  self.root:SetFrameLevel(32760)
  self.scroll = nil
end

function MaskView:SetEmtpy(cfg)
  self.cfg = cfg
  self:ClearSet()
  if cfg.isOldUi then
    if cfg.widget then
      self.widget = getglobal(cfg.widget)
      self:RefreshOld(self.widget)
    else
      self:HideEmpty()
    end
    return
  end
  if not cfg.module or not cfg.widget then
    self:HideEmpty()
    return
  end
  local ctrl = GetInst("MiniUIManager"):GetCtrl(cfg.module)
  if ctrl and ctrl.view then
    local widget = self.widget or self:GetChildByName(ctrl.view.root, cfg.widget)
    if widget then
      if cfg.listIndex then
        widget = tolua.cast(widget, "miniui.GList")
        local list = widget
        local childIndex = widget:itemIndexToChildIndex(cfg.listIndex)
        if childIndex >= widget:numChildren() then
          return
        end
        widget = widget:getChildAt(childIndex)
        if not widget then
          return
        else
          widget = tolua.cast(widget, "miniui.GComponent")
        end
        if cfg.itemName then
          widget = self:GetChildByName(widget, cfg.itemName)
          if not widget then
            return
          end
        end
        self.scroll = list:getScrollPane()
        self.scroll:setTouchEffect(false)
      end
      self.widget = widget
      self:Refresh(widget)
    end
  end
end

function MaskView:ClearSet()
  if self.scroll then
    self.scroll:setTouchEffect(true)
    self.scroll = nil
  end
end

function MaskView:HideEmpty()
  self.empty:setSize(0, 0)
  self.rectHighlight:setVisible(false)
  self.circleHighlight:setVisible(false)
  self.handImg:setVisible(false)
end

function MaskView:RefreshOld(widget)
  if not widget then
    return
  end
  local revise = self.cfg.revise or {
    w = 0,
    h = 0,
    x = 0,
    y = 0
  }
  local x = widget:GetRealLeft()
  local y = widget:GetRealTop()
  local w = widget:GetRealWidth() + (revise.w or 0)
  local h = widget:GetRealHeight() + (revise.h or 0)
  self.handImg:setVisible(true)
  if self.cfg.isCircle then
    self.rectHighlight:setVisible(false)
    self.circleHighlight:setVisible(true)
  else
    self.rectHighlight:setVisible(true)
    self.circleHighlight:setVisible(false)
  end
  self.empty:setScale(1, 1)
  self.empty:setPivotAsAnchor(true)
  self.empty:setPivot(0, 0, true)
  self.empty:setSize(w, h, true)
  self.empty:setPosition(x + (revise.x or 0), y + (revise.y or 0))
end

function MaskView:SetCirclelightSize(w, h)
  local size = w
  if w < h then
    size = h
  end
  self.circleHighlight:setSize(size, size, false)
end

function MaskView:Refresh(widget)
  if not widget then
    return
  end
  local revise = self.cfg.revise or {
    w = 0,
    h = 0,
    x = 0,
    y = 0
  }
  local scaleX = widget:getScaleX()
  local scaleY = widget:getScaleY()
  local isPivotAsAnchor = widget:isPivotAsAnchor()
  local widgetParent = widget:getParent()
  local widgetType = tolua.type(widget)
  local widgetPos = widget:getPosition()
  local globalPos
  if not widgetParent and widgetType == "miniui.GRoot" then
    globalPos = widget:localToGlobal({x = 0, y = 0})
  else
    globalPos = widgetParent:localToGlobal({
      x = widgetPos.x,
      y = widgetPos.y
    })
  end
  local nodePos = self.root:globalToLocal(globalPos)
  local pivot = widget:getPivot()
  local w = widget:getWidth() + (revise.w or 0)
  local h = widget:getHeight() + (revise.h or 0)
  self.handImg:setVisible(true)
  if self.cfg.isCircle then
    self.rectHighlight:setVisible(false)
    self.circleHighlight:setVisible(true)
  else
    self.rectHighlight:setVisible(true)
    self.circleHighlight:setVisible(false)
  end
  self.empty:setScale(scaleX, scaleY)
  self.empty:setPivotAsAnchor(widget:isPivotAsAnchor())
  self.empty:setPivot(pivot.x, pivot.y, isPivotAsAnchor)
  self.empty:setSize(w, h, isPivotAsAnchor)
  self.empty:setPosition(nodePos.x + (revise.x or 0), nodePos.y + (revise.y or 0))
end

function MaskView:GetChildByName(node, childName)
  local child = node:getChild(childName)
  if child then
    return tolua.cast(child, "miniui.GComponent")
  else
    local children = node:getChildren()
    local num = #children
    if 0 < num then
      for i = 1, num do
        if tolua.type(children[i]) == "miniui.GComponent" then
          child = self:GetChildByName(tolua.cast(children[i], "miniui.GComponent"), childName)
          if child then
            return child
          end
        end
      end
    end
  end
end

function MaskView:ResetScreenSize()
  if self.widget then
    if self.cfg.isOldUi then
      self:RefreshOld(self.widget)
    else
      self:Refresh(self.widget)
    end
  end
end
