local gameSetAdvancedAutoGen = Class("gameSetAdvancedAutoGen", ClassList.MiniUICommonNodeClass)
local gameSetAdvancedCtrl, gameSetAdvancedModel, gameSetAdvancedView = GetInst("MiniUIManager"):GetMVC("gameSetAdvancedAutoGen")

function gameSetAdvancedAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("gameSetAdvancedAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function gameSetAdvancedAutoGen:onShow()
  self.ctrl:Refresh()
end

function gameSetAdvancedAutoGen:onHide()
  self.ctrl:Reset()
end

function gameSetAdvancedAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function gameSetAdvancedCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_graphicSettingCheck1, UIEventType_Click, function(obj, context)
    if self.BtnGraphicSettingCheckClick then
      self:BtnGraphicSettingCheckClick(GetInst("gameSetAdvancedManager"):GetGraphicSettingTypeTbl().low)
    end
    GetInst("gameSetAdvancedManager"):UserClick()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_graphicSettingCheck2, UIEventType_Click, function(obj, context)
    if self.BtnGraphicSettingCheckClick then
      self:BtnGraphicSettingCheckClick(GetInst("gameSetAdvancedManager"):GetGraphicSettingTypeTbl().middle)
    end
    GetInst("gameSetAdvancedManager"):UserClick()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_graphicSettingCheck3, UIEventType_Click, function(obj, context)
    if self.BtnGraphicSettingCheckClick then
      self:BtnGraphicSettingCheckClick(GetInst("gameSetAdvancedManager"):GetGraphicSettingTypeTbl().high)
    end
    GetInst("gameSetAdvancedManager"):UserClick()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_fogEffectSwitch, UIEventType_Click, function(obj, context)
    if self.BtnFogEffectSwitchClick then
      self:BtnFogEffectSwitchClick()
    end
    GetInst("gameSetAdvancedManager"):UserClick()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_godRaySwitch, UIEventType_Click, function(obj, context)
    if self.BtnGodRaySwitchClick then
      self:BtnGodRaySwitchClick()
    end
    GetInst("gameSetAdvancedManager"):UserClick()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_colorFilterSwitch, UIEventType_Click, function(obj, context)
    if self.BtnColorFilterSwitchClick then
      self:BtnColorFilterSwitchClick()
    end
    GetInst("gameSetAdvancedManager"):UserClick()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_floodlightSwitch, UIEventType_Click, function(obj, context)
    if self.BtnFloodlightSwitchClick then
      self:BtnFloodlightSwitchClick()
    end
    GetInst("gameSetAdvancedManager"):UserClick()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_shadowSwitch, UIEventType_Click, function(obj, context)
    if self.BtnShadowSwitchClick then
      self:BtnShadowSwitchClick()
    end
    GetInst("gameSetAdvancedManager"):UserClick()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_reflectSwitch, UIEventType_Click, function(obj, context)
    if self.BtnReflectSwitchClick then
      self:BtnReflectSwitchClick()
    end
    GetInst("gameSetAdvancedManager"):UserClick()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_dynamicLightsSwitch, UIEventType_Click, function(obj, context)
    if self.BtnDynamicLightsSwitchClick then
      self:BtnDynamicLightsSwitchClick()
    end
    GetInst("gameSetAdvancedManager"):UserClick()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_vDistanceCheck1, UIEventType_Click, function(obj, context)
    if self.BtnVDistanceCheckClick then
      self:BtnVDistanceCheckClick(GetInst("gameSetAdvancedManager"):GetVDistanceTypeTbl().near)
    end
    GetInst("gameSetAdvancedManager"):UserClick()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_vDistanceCheck2, UIEventType_Click, function(obj, context)
    if self.BtnVDistanceCheckClick then
      self:BtnVDistanceCheckClick(GetInst("gameSetAdvancedManager"):GetVDistanceTypeTbl().middle)
    end
    GetInst("gameSetAdvancedManager"):UserClick()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_vDistanceCheck3, UIEventType_Click, function(obj, context)
    if self.BtnVDistanceCheckClick then
      self:BtnVDistanceCheckClick(GetInst("gameSetAdvancedManager"):GetVDistanceTypeTbl().far)
    end
    GetInst("gameSetAdvancedManager"):UserClick()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_vDistanceCheck4, UIEventType_Click, function(obj, context)
    if self.BtnVDistanceCheckClick then
      self:BtnVDistanceCheckClick(GetInst("gameSetAdvancedManager"):GetVDistanceTypeTbl().further)
    end
    GetInst("gameSetAdvancedManager"):UserClick()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_vDistanceCheck5, UIEventType_Click, function(obj, context)
    if self.BtnVDistanceCheckClick then
      self:BtnVDistanceCheckClick(GetInst("gameSetAdvancedManager"):GetVDistanceTypeTbl().farthest)
    end
    GetInst("gameSetAdvancedManager"):UserClick()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_fpsCheck1, UIEventType_Click, function(obj, context)
    if self.BtnFpsCheckClick then
      self:BtnFpsCheckClick(GetInst("gameSetAdvancedManager"):GetFpsTypeTbl().low)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_fpsCheck2, UIEventType_Click, function(obj, context)
    if self.BtnFpsCheckClick then
      self:BtnFpsCheckClick(GetInst("gameSetAdvancedManager"):GetFpsTypeTbl().high)
    end
    GetInst("gameSetAdvancedManager"):UserClick()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_fpsCheck3, UIEventType_Click, function(obj, context)
    if self.BtnFpsCheckClick then
      self:BtnFpsCheckClick(GetInst("gameSetAdvancedManager"):GetFpsTypeTbl().unlimited)
    end
    GetInst("gameSetAdvancedManager"):UserClick()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_fpsShowSwitch, UIEventType_Click, function(obj, context)
    if self.BtnFpsShowSwitchClick then
      self:BtnFpsShowSwitchClick()
    end
    GetInst("gameSetAdvancedManager"):UserClick()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_treeShapeCheck1, UIEventType_Click, function(obj, context)
    if self.BtnTreeShapeCheckClick then
      self:BtnTreeShapeCheckClick(GetInst("gameSetAdvancedManager"):GetTreeShapeTypeTbl().square)
    end
    GetInst("gameSetAdvancedManager"):UserClick()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_treeShapeCheck2, UIEventType_Click, function(obj, context)
    if self.BtnTreeShapeCheckClick then
      self:BtnTreeShapeCheckClick(GetInst("gameSetAdvancedManager"):GetTreeShapeTypeTbl().circle)
    end
    GetInst("gameSetAdvancedManager"):UserClick()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_blockShapeCheck1, UIEventType_Click, function(obj, context)
    if self.BtnBlockShapeCheckClick then
      self:BtnBlockShapeCheckClick(GetInst("gameSetAdvancedManager"):GetBlockShapeTypeTbl().round_angle)
    end
    GetInst("gameSetAdvancedManager"):UserClick()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_blockShapeCheck2, UIEventType_Click, function(obj, context)
    if self.BtnBlockShapeCheckClick then
      self:BtnBlockShapeCheckClick(GetInst("gameSetAdvancedManager"):GetBlockShapeTypeTbl().right_angle)
    end
    GetInst("gameSetAdvancedManager"):UserClick()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_seed_copy, UIEventType_Click, function(obj, context)
    if self.BtnSeedCopyClick then
      self:BtnSeedCopyClick()
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_vibrateSwitch, UIEventType_Click, function(obj, context)
    if self.BtnVibrateSwitchClick then
      self:BtnVibrateSwitchClick()
    end
    GetInst("gameSetAdvancedManager"):UserClick()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_autoSetViewDistanceSwitch, UIEventType_Click, function(obj, context)
    if self.BtnAutoSetViewDistanceSwitchClick then
      self:BtnAutoSetViewDistanceSwitchClick()
    end
    GetInst("gameSetAdvancedManager"):UserClick()
  end)
end

function gameSetAdvancedView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_graphicSettingCheck1 = self.root:getChildByPath("comp_scroll.comp_cell_graphicSetting.btn_graphicSettingCheck1")
  self.widgets.btn_graphicSettingCheck2 = self.root:getChildByPath("comp_scroll.comp_cell_graphicSetting.btn_graphicSettingCheck2")
  self.widgets.btn_graphicSettingCheck3 = self.root:getChildByPath("comp_scroll.comp_cell_graphicSetting.btn_graphicSettingCheck3")
  self.widgets.btn_fogEffectSwitch = self.root:getChildByPath("comp_scroll.comp_cell_effectOption.btn_fogEffectSwitch")
  self.widgets.btn_godRaySwitch = self.root:getChildByPath("comp_scroll.comp_cell_effectOption.btn_godRaySwitch")
  self.widgets.btn_colorFilterSwitch = self.root:getChildByPath("comp_scroll.comp_cell_effectOption.btn_colorFilterSwitch")
  self.widgets.btn_floodlightSwitch = self.root:getChildByPath("comp_scroll.comp_cell_effectOption.btn_floodlightSwitch")
  self.widgets.btn_shadowSwitch = self.root:getChildByPath("comp_scroll.comp_cell_effectOption.btn_shadowSwitch")
  self.widgets.btn_reflectSwitch = self.root:getChildByPath("comp_scroll.comp_cell_effectOption.btn_reflectSwitch")
  self.widgets.btn_dynamicLightsSwitch = self.root:getChildByPath("comp_scroll.comp_cell_effectOption.btn_dynamicLightsSwitch")
  self.widgets.btn_vDistanceCheck1 = self.root:getChildByPath("comp_scroll.comp_cell_vDistance.btn_vDistanceCheck1")
  self.widgets.btn_vDistanceCheck2 = self.root:getChildByPath("comp_scroll.comp_cell_vDistance.btn_vDistanceCheck2")
  self.widgets.btn_vDistanceCheck3 = self.root:getChildByPath("comp_scroll.comp_cell_vDistance.btn_vDistanceCheck3")
  self.widgets.btn_vDistanceCheck4 = self.root:getChildByPath("comp_scroll.comp_cell_vDistance.btn_vDistanceCheck4")
  self.widgets.btn_vDistanceCheck5 = self.root:getChildByPath("comp_scroll.comp_cell_vDistance.btn_vDistanceCheck5")
  self.widgets.btn_fpsCheck1 = self.root:getChildByPath("comp_scroll.comp_cell_fps.btn_fpsCheck1")
  self.widgets.btn_fpsCheck2 = self.root:getChildByPath("comp_scroll.comp_cell_fps.btn_fpsCheck2")
  self.widgets.btn_fpsCheck3 = self.root:getChildByPath("comp_scroll.comp_cell_fps.btn_fpsCheck3")
  self.widgets.btn_fpsShowSwitch = self.root:getChildByPath("comp_scroll.comp_cell_fpsShow.btn_fpsShowSwitch")
  self.widgets.btn_treeShapeCheck1 = self.root:getChildByPath("comp_scroll.comp_cell_tree.btn_treeShapeCheck1")
  self.widgets.btn_treeShapeCheck2 = self.root:getChildByPath("comp_scroll.comp_cell_tree.btn_treeShapeCheck2")
  self.widgets.btn_blockShapeCheck1 = self.root:getChildByPath("comp_scroll.comp_cell_blockShape.btn_blockShapeCheck1")
  self.widgets.btn_blockShapeCheck2 = self.root:getChildByPath("comp_scroll.comp_cell_blockShape.btn_blockShapeCheck2")
  self.widgets.btn_seed_copy = self.root:getChildByPath("comp_scroll.comp_cell_tree.btn_seed_copy")
  self.widgets.btn_vibrateSwitch = self.root:getChildByPath("comp_scroll.comp_cell_blockShape.btn_vibrateSwitch")
  self.widgets.btn_autoSetViewDistanceSwitch = self.root:getChildByPath("comp_scroll.comp_cell_autoSetViewDistance.btn_autoSetViewDistanceSwitch")
end

return gameSetAdvancedAutoGen
