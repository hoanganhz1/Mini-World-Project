local gameSetAdvancedView = Class("gameSetAdvancedView", ClassList.UIBaseView)

function gameSetAdvancedView:Create(param)
  return ClassList.gameSetAdvancedView.new(param)
end

function gameSetAdvancedView:Init(param)
  self.super:Init(param)
  self.root:SetFrameStrata(FS_HIGH)
  self.root:SetFrameLevel(6502)
end

function gameSetAdvancedView:AdaptScreenLogic()
  self:MakeFullScreen(true, nil, true)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.root, UIEventType_SizeChange, function(obj, context)
    if self.CalcEdgeOffset then
      self:CalcEdgeOffset()
    end
  end)
end

function gameSetAdvancedView:InitView()
  self.comp_scroll = self.root:getChild("comp_scroll")
  self.comp_cell_graphicSetting = self.comp_scroll:getChild("comp_cell_graphicSetting")
  self.comp_cell_effectOption = self.comp_scroll:getChild("comp_cell_effectOption")
  self.comp_cell_vDistance = self.comp_scroll:getChild("comp_cell_vDistance")
  self.comp_cell_autoSetViewDistance = self.comp_scroll:getChild("comp_cell_autoSetViewDistance")
  self.comp_cell_fps = self.comp_scroll:getChild("comp_cell_fps")
  self.comp_cell_tree = self.comp_scroll:getChild("comp_cell_tree")
  self.comp_cell_blockShape = self.comp_scroll:getChild("comp_cell_blockShape")
  local block_switch = ns_version.block_switch or {}
  if block_switch.showBlock and block_switch.showBlock == 0 then
    self.comp_cell_blockShape:getChild("node_block"):setVisible(true)
  else
    self.comp_cell_blockShape:getChild("node_block"):setVisible(false)
  end
  self:RefreshGraphicSetting()
  self:RefreshFpsShowSwitch()
  self:RefreshTreeShapeCheck()
  self:RefreshBlockShapeCheck()
  self:RefreshSeed()
  self:RefreshVibrateSwitch()
  self:RefreshAutoSetViewDistanceSwitch()
  self.comp_cell_autoSetViewDistance:setVisible(false)
end

function gameSetAdvancedView:RefreshGraphicSetting()
  local graphic_setting = GetInst("gameSetAdvancedManager"):GetGraphicSetting()
  local descTbl = {
    {descID = 3554, descID_mobile = 858},
    {descID = 3553, descID_mobile = 859},
    {descID = 3552, descID_mobile = 860}
  }
  local transformTypeTbl = GetInst("gameSetAdvancedManager"):GetTransformGraphicSettingTypeTbl()
  for i = 1, #transformTypeTbl do
    local btn_graphicSettingCheck = self.comp_cell_graphicSetting:getChild("btn_graphicSettingCheck" .. i)
    local icon_tick = btn_graphicSettingCheck:getChild("icon_tick")
    local icon_graphicSelect = self.comp_cell_effectOption:getChild("icon_graphicSelect")
    local lbl_effectOptionDesc = self.comp_cell_effectOption:getChild("lbl_effectOptionDesc")
    if graphic_setting == transformTypeTbl[i] then
      icon_tick:setVisible(true)
      icon_graphicSelect:setPosition(btn_graphicSettingCheck:getPosition().x, icon_graphicSelect:getPosition().y)
      if GetClientInfo():isPC() then
        lbl_effectOptionDesc:setText(GetS(descTbl[i].descID))
      else
        lbl_effectOptionDesc:setText(GetS(descTbl[i].descID_mobile))
      end
      self.comp_cell_effectOption:getController("c1"):setSelectedIndex(i)
    else
      icon_tick:setVisible(false)
    end
  end
  self:RefreshFogSwitch()
  self:RefreshGodraySwitch()
  self:RefreshColorFilterSwitch()
  self:RefreshFloodlightSwitch()
  self:RefreshVDistanceCheck()
  self:RefreshFpsCheck()
  self:RefreshShadowSwitch()
  self:RefreshReflectSwitch()
  self:RefreshDynamicLightsSwitch()
end

function gameSetAdvancedView:RefreshFogSwitch()
  local fog = GetInst("gameSetAdvancedManager"):GetFog()
  local switch = GetInst("gameSetAdvancedManager"):GetSwitchTypeTbl().close
  if fog == GetInst("gameSetAdvancedManager"):GetFogTypeTbl().none or fog == GetInst("gameSetAdvancedManager"):GetFogTypeTbl().disable then
    switch = GetInst("gameSetAdvancedManager"):GetSwitchTypeTbl().close
  elseif fog == GetInst("gameSetAdvancedManager"):GetFogTypeTbl().linear then
    switch = GetInst("gameSetAdvancedManager"):GetSwitchTypeTbl().open
  end
  self.widgets.btn_fogEffectSwitch:getController("c1"):setSelectedIndex(switch)
end

function gameSetAdvancedView:RefreshGodraySwitch()
  local godray = GetInst("gameSetAdvancedManager"):GetGodray()
  self.widgets.btn_godRaySwitch:getController("c1"):setSelectedIndex(godray)
end

function gameSetAdvancedView:RefreshColorFilterSwitch()
  local colorfilter = GetInst("gameSetAdvancedManager"):GetColorFilter()
  self.widgets.btn_colorFilterSwitch:getController("c1"):setSelectedIndex(colorfilter)
end

function gameSetAdvancedView:RefreshFloodlightSwitch()
  local floodlight = GetInst("gameSetAdvancedManager"):GetFloodlight()
  self.widgets.btn_floodlightSwitch:getController("c1"):setSelectedIndex(floodlight)
end

function gameSetAdvancedView:RefreshVDistanceCheck()
  local view_distance = GetInst("gameSetAdvancedManager"):GetVDistance()
  local transformTypeTbl = GetInst("gameSetAdvancedManager"):GetTransformVDistanceTypeTbl()
  for i = 1, #transformTypeTbl do
    local btn_vDistanceCheck = self.comp_cell_vDistance:getChild("btn_vDistanceCheck" .. i)
    local icon_tick = btn_vDistanceCheck:getChild("icon_tick")
    if view_distance == transformTypeTbl[i] then
      icon_tick:setVisible(true)
    else
      icon_tick:setVisible(false)
    end
  end
end

function gameSetAdvancedView:RefreshFpsCheck()
  local fps_custom = GetInst("gameSetAdvancedManager"):GetFps()
  local transformTypeTbl = GetInst("gameSetAdvancedManager"):GetTransformFpsTypeTbl()
  if GetInst("gameSetAdvancedManager"):isPC() then
    self.comp_cell_fps:getChild("btn_fpsCheck3"):setVisible(true)
  else
    self.comp_cell_fps:getChild("btn_fpsCheck3"):setVisible(false)
  end
  for i = 1, #transformTypeTbl do
    local btn_fpsCheck = self.comp_cell_fps:getChild("btn_fpsCheck" .. i)
    local icon_tick = btn_fpsCheck:getChild("icon_tick")
    if fps_custom == transformTypeTbl[i] then
      icon_tick:setVisible(true)
    else
      icon_tick:setVisible(false)
    end
  end
end

function gameSetAdvancedView:RefreshFpsShowSwitch()
  local fps_show = GetInst("gameSetAdvancedManager"):GetFpsShow()
  self.widgets.btn_fpsShowSwitch:getController("c1"):setSelectedIndex(fps_show)
end

function gameSetAdvancedView:RefreshTreeShapeCheck()
  local view_distance = GetInst("gameSetAdvancedManager"):GetTreeShape()
  self.comp_cell_tree:getChild("lbl_treeTitle"):setText(GetS(6011 + view_distance))
  local transformTypeTbl = GetInst("gameSetAdvancedManager"):GetTransformTreeShapeTypeTbl()
  for i = 1, #transformTypeTbl do
    local btn_treeShapeCheck = self.comp_cell_tree:getChild("btn_treeShapeCheck" .. i)
    local icon_tick = btn_treeShapeCheck:getChild("icon_tick")
    if view_distance == transformTypeTbl[i] then
      icon_tick:setVisible(true)
    else
      icon_tick:setVisible(false)
    end
  end
end

function gameSetAdvancedView:RefreshBlockShapeCheck()
  local blockshape = GetInst("gameSetAdvancedManager"):GetBlockShape()
  local transformTypeTbl = GetInst("gameSetAdvancedManager"):GetTransformBlockShapeTypeTbl()
  for i = 1, #transformTypeTbl do
    local btn_blockShapeCheck = self.comp_cell_blockShape:getChild("btn_blockShapeCheck" .. i)
    local icon_tick = btn_blockShapeCheck:getChild("icon_tick")
    if blockshape == transformTypeTbl[i] then
      icon_tick:setVisible(true)
    else
      icon_tick:setVisible(false)
    end
  end
end

function gameSetAdvancedView:RefreshSeed()
  local seedFont = self.comp_cell_tree:getChild("lbl_seed")
  local seedBkg = self.comp_cell_tree:getChild("bg_seedBkg")
  local seedTitle = self.comp_cell_tree:getChild("lbl_seedTitle")
  local seedCopyBtn = self.comp_cell_tree:getChild("btn_seed_copy")
  seedFont:setVisible(true)
  seedBkg:setVisible(true)
  seedTitle:setVisible(true)
  if ClientCurGame:isInGame() then
    local gameType = AccountManager:getMultiPlayer()
    if gameType == 2 then
      seedFont:setVisible(false)
      seedBkg:setVisible(false)
      seedTitle:setVisible(false)
      seedCopyBtn:setVisible(false)
    end
    local seed = AccountManager:getCurWorldSeed()
    if seed ~= "" then
      seedFont:setText(seed)
      seedCopyBtn:setVisible(true)
    else
      seedFont:setText(GetS(58))
    end
  else
    seedFont:setText(GetS(3592))
  end
end

function gameSetAdvancedView:RefreshVibrateSwitch()
  local node_vibrate = self.comp_cell_blockShape:getChild("node_vibrate")
  if GetClientInfo():isMobile() then
    node_vibrate:setVisible(true)
    local vibrate = GetInst("gameSetAdvancedManager"):GetVibrate()
    self.widgets.btn_vibrateSwitch:getController("c1"):setSelectedIndex(vibrate)
  else
    node_vibrate:setVisible(false)
  end
end

function gameSetAdvancedView:RefreshShadowSwitch()
  local shadow = GetInst("gameSetAdvancedManager"):GetShadow()
  self.widgets.btn_shadowSwitch:getController("c1"):setSelectedIndex(shadow)
end

function gameSetAdvancedView:RefreshReflectSwitch()
  local reflect = GetInst("gameSetAdvancedManager"):GetReflect()
  self.widgets.btn_reflectSwitch:getController("c1"):setSelectedIndex(reflect)
end

function gameSetAdvancedView:RefreshDynamicLightsSwitch()
  local dynamicLights = GetInst("gameSetAdvancedManager"):GetDynamicLights()
  self.widgets.btn_dynamicLightsSwitch:getController("c1"):setSelectedIndex(dynamicLights)
end

function gameSetAdvancedView:StudioLoadMapCustomConfigRefreshView()
  self:RefreshGraphicSetting()
  local fps_custom = GameConfigMgr:GetLimitFrameRate()
  if fps_custom == -1 then
    fps_custom = 1
  end
  local transformTypeTbl = GetInst("gameSetAdvancedManager"):GetTransformFpsTypeTbl()
  for i = 1, #transformTypeTbl do
    local btn_fpsCheck = self.comp_cell_fps:getChild("btn_fpsCheck" .. i)
    local icon_tick = btn_fpsCheck:getChild("icon_tick")
    if fps_custom == transformTypeTbl[i] then
      icon_tick:setVisible(true)
    else
      icon_tick:setVisible(false)
    end
  end
end

function gameSetAdvancedView:RefreshAutoSetViewDistanceSwitch()
  local autoSetViewDistance = GetInst("gameSetAdvancedManager"):GetAutoSetViewDistance()
  self.widgets.btn_autoSetViewDistanceSwitch:getController("c1"):setSelectedIndex(autoSetViewDistance)
end

return gameSetAdvancedView
