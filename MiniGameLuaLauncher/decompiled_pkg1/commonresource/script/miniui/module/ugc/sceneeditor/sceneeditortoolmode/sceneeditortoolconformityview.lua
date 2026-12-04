local SceneEditorToolConformityView = Class("SceneEditorToolConformityView", ClassList.UIBaseView)

function SceneEditorToolConformityView:Create(param)
  return ClassList.SceneEditorToolConformityView.new(param)
end

function SceneEditorToolConformityView:Init(param)
  self.super:Init(param)
end

function SceneEditorToolConformityView:InitView()
  self.root:SetFrameStrata(FS_BACKGROUND)
  self.root:SetFrameLevel(4)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Width_RelationType)
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Height_RelationType)
end

function SceneEditorToolConformityView:ResetBtnSize(btnNode, width, height)
  if not btnNode or tolua.type(btnNode) ~= "miniui.GButton" then
    return
  end
  if type(width) == "number" then
    btnNode:setWidth(width)
  end
  if type(height) == "number" then
    btnNode:setHeight(height)
  end
end

function SceneEditorToolConformityView:AdaptView(isCenter)
  if not self.widgets.tool_container or tolua.type(self.widgets.tool_container) ~= "miniui.GGroup" then
    return
  end
  if not self.widgets.mode_container or tolua.type(self.widgets.mode_container) ~= "miniui.GGroup" then
    return
  end
  if not self.widgets.fill or tolua.type(self.widgets.fill) ~= "miniui.GButton" then
    return
  end
  if not self.widgets.delete or tolua.type(self.widgets.delete) ~= "miniui.GButton" then
    return
  end
  if not self.widgets.replace or tolua.type(self.widgets.replace) ~= "miniui.GButton" then
    return
  end
  if not self.widgets.area or tolua.type(self.widgets.area) ~= "miniui.GButton" then
    return
  end
  if not self.widgets.indicator or tolua.type(self.widgets.indicator) ~= "miniui.GButton" then
    return
  end
  if not self.widgets.shrink or tolua.type(self.widgets.shrink) ~= "miniui.GButton" then
    return
  end
  if not self.widgets.rect or tolua.type(self.widgets.rect) ~= "miniui.GButton" then
    return
  end
  if not self.widgets.line or tolua.type(self.widgets.line) ~= "miniui.GButton" then
    return
  end
  if not self.widgets.circle or tolua.type(self.widgets.circle) ~= "miniui.GButton" then
    return
  end
  if not self.widgets.extend or tolua.type(self.widgets.extend) ~= "miniui.GButton" then
    return
  end
  local shrinkContol = self.root:getController("shrink")
  if not shrinkContol then
    return
  end
  local isShrink = shrinkContol:getSelectedIndex() == 1
  local frameRate = self.root:getWidth() / 1560
  local curConformityWidth = 626 * frameRate
  local shrinkConformityWidth = 400 * frameRate
  local halfConformityWidth = curConformityWidth / 2
  local iconWidth = 72 * frameRate
  self:ResetBtnSize(self.widgets.fill, iconWidth, iconWidth)
  self:ResetBtnSize(self.widgets.delete, iconWidth, iconWidth)
  self:ResetBtnSize(self.widgets.replace, iconWidth, iconWidth)
  self:ResetBtnSize(self.widgets.area, iconWidth, iconWidth)
  self:ResetBtnSize(self.widgets.indicator, iconWidth, iconWidth)
  self:ResetBtnSize(self.widgets.rect, iconWidth, iconWidth)
  self:ResetBtnSize(self.widgets.line, iconWidth, iconWidth)
  self:ResetBtnSize(self.widgets.circle, iconWidth, iconWidth)
  self:ResetBtnSize(self.widgets.extend, iconWidth, iconWidth)
  local shrinkBtnWidth = 42 * frameRate
  self:ResetBtnSize(self.widgets.shrink, shrinkBtnWidth, iconWidth)
  local fillBtnY = self.widgets.fill:getY()
  self.widgets.indicator:setY(fillBtnY)
  self.widgets.shrink:setY(fillBtnY)
  self.widgets.rect:setY(fillBtnY)
  self.widgets.line:setY(fillBtnY)
  self.widgets.circle:setY(fillBtnY)
  self.widgets.extend:setY(fillBtnY)
  self.widgets.mode_container:setY(fillBtnY)
  self.widgets.tool_container:removeRelation(self.root, Center_Center_RelationType)
  self.widgets.tool_container:removeRelation(self.root, Left_Left_RelationType)
  local isMobile = GetClientInfo():isMobile()
  if type(isCenter) == "boolean" and isCenter then
    local startX = (self.root:getWidth() - curConformityWidth) / 2
    if isShrink then
      startX = (self.root:getWidth() - shrinkConformityWidth) / 2
    end
    self.widgets.tool_container:setX(startX)
    self.widgets.tool_container:addRelation(self.root, Center_Center_RelationType)
  else
    local ctrl = GetInst("MiniUIManager"):GetCtrl("ResourceSidebar")
    if not ctrl or type(ctrl.GetOperationX) ~= "function" then
      return
    end
    local sidebarLeftX = ctrl:GetOperationX()
    local conformityStartX = 0
    if isMobile then
      local rockerRate = self.root:getWidth() / 1280
      local scaleX = UIFrameMgr:GetScreenScaleX()
      if scaleX == 0 then
        scaleX = 1
      end
      local rockerStartX = 250 - UIFrameMgr:GetScreenEdge() / scaleX
      rockerStartX = rockerStartX * rockerRate + 144 * rockerRate
      if isShrink then
        conformityStartX = rockerStartX + (sidebarLeftX - rockerStartX - shrinkConformityWidth) / 2
      else
        conformityStartX = rockerStartX + (sidebarLeftX - rockerStartX - curConformityWidth) / 2
      end
      if rockerStartX >= conformityStartX then
        conformityStartX = rockerStartX
      end
    else
      local runModelBtnRightX = 160
      if isShrink then
        conformityStartX = runModelBtnRightX + (sidebarLeftX - runModelBtnRightX - shrinkConformityWidth) / 2
      else
        conformityStartX = runModelBtnRightX + (sidebarLeftX - runModelBtnRightX - curConformityWidth) / 2
      end
      if runModelBtnRightX >= conformityStartX then
        conformityStartX = runModelBtnRightX
      end
    end
    self.widgets.tool_container:setX(conformityStartX)
    self.widgets.tool_container:addRelation(self.root, Left_Left_RelationType)
  end
end

function SceneEditorToolConformityView:UpdateOperateTyeBtnColor(node, color)
  if not node or not color then
    return
  end
  if tolua.type(node) ~= "miniui.GButton" then
    return
  end
  if type(color) ~= "table" or type(color.r) ~= "number" or type(color.g) ~= "number" or type(color.b) ~= "number" then
    return
  end
  local bg = node:getChild("bg")
  if bg then
    bg:setColor(color)
  end
end

function SceneEditorToolConformityView:UpdateBubbleDialogVisible(index)
  if type(index) ~= "number" then
    return
  end
  if index < 0 or 3 < index then
    return
  end
  local controller = self.root:getController("bubble_visible")
  if not controller then
    return
  end
  local selectedIndex = controller:getSelectedIndex()
  if selectedIndex == index then
    controller:setSelectedIndex(0)
  else
    controller:setSelectedIndex(index)
  end
end

function SceneEditorToolConformityView:UpdateOperateModeLineBtnIcon(selectedIndex)
  if type(selectedIndex) ~= "number" then
    return
  end
  if selectedIndex < 0 or 1 < selectedIndex then
    return
  end
  local lineIconNode = self.widgets.line:getChild("icon")
  if not lineIconNode then
    return
  end
  local iconName = "ui://ugc_sceneeditor/conformity_curve"
  if selectedIndex == 1 then
    iconName = "ui://ugc_sceneeditor/conformity_line"
  end
  lineIconNode:setIcon(iconName)
  lineIconNode:setFill(1)
end

function SceneEditorToolConformityView:UpdateOperateModeCircleBtnIcon(selectedIndex)
  if type(selectedIndex) ~= "number" then
    return
  end
  if selectedIndex < 0 or 8 < selectedIndex then
    return
  end
  local circleIconNode = self.widgets.circle:getChild("icon")
  if not circleIconNode then
    return
  end
  local iconName = "ui://ugc_sceneeditor/conformity_rect_solid"
  if selectedIndex == 1 then
    iconName = "ui://ugc_sceneeditor/conformity_rect_hollow"
  elseif selectedIndex == 2 then
    iconName = "ui://ugc_sceneeditor/conformity_circle_solid"
  elseif selectedIndex == 3 then
    iconName = "ui://ugc_sceneeditor/conformity_circle_hollow"
  elseif selectedIndex == 4 then
    iconName = "ui://ugc_sceneeditor/conformity_cylinder_solid"
  elseif selectedIndex == 5 then
    iconName = "ui://ugc_sceneeditor/conformity_cylinder_hollow"
  elseif selectedIndex == 6 then
    iconName = "ui://ugc_sceneeditor/conformity_trapezoid_x"
  elseif selectedIndex == 7 then
    iconName = "ui://ugc_sceneeditor/conformity_trapezoid_y"
  elseif selectedIndex == 8 then
    iconName = "ui://ugc_sceneeditor/conformity_trapezoid_z"
  end
  circleIconNode:setIcon(iconName)
  circleIconNode:setFill(1)
end

function SceneEditorToolConformityView:UpdateOperateModeExtendBtnIcon(selectedIndex)
  if type(selectedIndex) ~= "number" then
    return
  end
  if selectedIndex < 0 or 1 < selectedIndex then
    return
  end
  local extendIconNode = self.widgets.extend:getChild("icon")
  if not extendIconNode then
    return
  end
  local iconName = "ui://ugc_sceneeditor/conformity_extend_geometry"
  if selectedIndex == 0 then
    iconName = "ui://ugc_sceneeditor/conformity_extend_color"
  end
  extendIconNode:setIcon(iconName)
  extendIconNode:setFill(1)
end

function SceneEditorToolConformityView:UpdateOperateModeBtnColor(color, selectedIndex)
  if type(color) ~= "table" or type(color.r) ~= "number" or type(color.g) ~= "number" or type(color.b) ~= "number" then
    return
  end
  if type(selectedIndex) ~= "number" or selectedIndex < 0 or 3 < selectedIndex then
    return
  end
  local whiteColor = {
    r = 255,
    g = 255,
    b = 255
  }
  local rectIconNode = self.widgets.rect:getChild("icon")
  local lineIconNode = self.widgets.line:getChild("icon")
  local circleIconNode = self.widgets.circle:getChild("icon")
  local extendIconNode = self.widgets.extend:getChild("icon")
  local gloaderNode
  if selectedIndex == 0 then
    gloaderNode = rectIconNode
    lineIconNode:setColor(whiteColor)
    circleIconNode:setColor(whiteColor)
    extendIconNode:setColor(whiteColor)
  elseif selectedIndex == 1 then
    gloaderNode = lineIconNode
    rectIconNode:setColor(whiteColor)
    circleIconNode:setColor(whiteColor)
    extendIconNode:setColor(whiteColor)
  elseif selectedIndex == 2 then
    gloaderNode = circleIconNode
    rectIconNode:setColor(whiteColor)
    lineIconNode:setColor(whiteColor)
    extendIconNode:setColor(whiteColor)
  elseif selectedIndex == 3 then
    gloaderNode = extendIconNode
    rectIconNode:setColor(whiteColor)
    lineIconNode:setColor(whiteColor)
    circleIconNode:setColor(whiteColor)
  end
  if gloaderNode then
    gloaderNode:setColor(color)
  end
end

function SceneEditorToolConformityView:UpdateModeIndicatorVisible(visible)
  if type(visible) ~= "boolean" then
    return
  end
  local lineIndicator = self.widgets.line:getChild("indicator")
  if lineIndicator then
    lineIndicator:setVisible(visible)
  end
  local circleIndicator = self.widgets.circle:getChild("indicator")
  if circleIndicator then
    circleIndicator:setVisible(visible)
  end
  local extendIndicator = self.widgets.extend:getChild("indicator")
  if extendIndicator then
    extendIndicator:setVisible(visible)
  end
end

function SceneEditorToolConformityView:UpdateModeBaseBgVisible(typeSeletedIndex, modeSelectedIndex, bubbleSelectedIndex)
  if type(typeSeletedIndex) ~= "number" or typeSeletedIndex == -1 then
    return
  end
  if type(modeSelectedIndex) ~= "number" or modeSelectedIndex == -1 then
    return
  end
  if type(bubbleSelectedIndex) ~= "number" or bubbleSelectedIndex == -1 then
    return
  end
  local rectBaseBg = self.widgets.rect:getChild("bg")
  local lineBaseBg = self.widgets.line:getChild("bg")
  local circleBaseBg = self.widgets.circle:getChild("bg")
  local extendBaseBg = self.widgets.extend:getChild("bg")
  if not (rectBaseBg and lineBaseBg and circleBaseBg) or not extendBaseBg then
    return
  end
  local rectBaseBgVisible = false
  local lineBaseBgVisible = false
  local circleBaseBgVisible = false
  local extendBaseBgVisible = false
  if modeSelectedIndex == 0 then
    rectBaseBgVisible = true
    rectBaseBg:setIcon("ui://ugc_sceneeditor/conformity_zone_base")
  elseif modeSelectedIndex == 1 then
    lineBaseBgVisible = true
    local baseBg = "ui://ugc_sceneeditor/conformity_curve_base"
    if bubbleSelectedIndex == 1 then
      baseBg = "ui://ugc_sceneeditor/conformity_line_base"
    end
    lineBaseBg:setIcon(baseBg)
  elseif modeSelectedIndex == 2 then
    circleBaseBgVisible = true
    local baseBg = "ui://ugc_sceneeditor/conformity_rect_base"
    if bubbleSelectedIndex == 1 then
      baseBg = "ui://ugc_sceneeditor/conformity_rect_base"
    elseif bubbleSelectedIndex == 2 then
      baseBg = "ui://ugc_sceneeditor/conformity_circle_base"
    elseif bubbleSelectedIndex == 3 then
      baseBg = "ui://ugc_sceneeditor/conformity_circle_base"
    elseif bubbleSelectedIndex == 4 then
      baseBg = "ui://ugc_sceneeditor/conformity_cylinder_base"
    elseif bubbleSelectedIndex == 5 then
      baseBg = "ui://ugc_sceneeditor/conformity_cylinder_base"
    elseif bubbleSelectedIndex == 6 then
      baseBg = "ui://ugc_sceneeditor/conformity_trapezoid_x_base"
    elseif bubbleSelectedIndex == 7 then
      baseBg = "ui://ugc_sceneeditor/conformity_trapezoid_y_base"
    elseif bubbleSelectedIndex == 8 then
      baseBg = "ui://ugc_sceneeditor/conformity_trapezoid_z_base"
    end
    circleBaseBg:setIcon(baseBg)
  elseif modeSelectedIndex == 3 then
    extendBaseBgVisible = true
    local baseBg = "ui://ugc_sceneeditor/conformity_extend_geometry_base"
    if bubbleSelectedIndex == 0 then
      baseBg = "ui://ugc_sceneeditor/conformity_extend_color_base"
    end
    extendBaseBg:setIcon(baseBg)
  end
  if typeSeletedIndex == 3 then
    rectBaseBgVisible = false
    lineBaseBgVisible = false
    circleBaseBgVisible = false
    extendBaseBgVisible = false
  end
  rectBaseBg:setVisible(rectBaseBgVisible)
  lineBaseBg:setVisible(lineBaseBgVisible)
  circleBaseBg:setVisible(circleBaseBgVisible)
  extendBaseBg:setVisible(extendBaseBgVisible)
end
