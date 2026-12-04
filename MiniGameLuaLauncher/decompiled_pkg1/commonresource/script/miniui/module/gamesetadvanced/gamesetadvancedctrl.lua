local gameSetAdvancedCtrl = Class("gameSetAdvancedCtrl", ClassList.UIBaseCtrl)

function gameSetAdvancedCtrl:Create(param)
  return ClassList.gameSetAdvancedCtrl.new(param)
end

function gameSetAdvancedCtrl:Init(param)
  self.super:Init(param)
end

function gameSetAdvancedCtrl:Start()
  self.super:Start()
  if isAbroadEvn() then
    GetInst("eventMgr"):register("GAME_SET_ADVANCED_REFRESH", self.Refresh)
  else
    g_LuaEvent:addEvent(ET.GAME_SET_ADVANCED_REFRESH, handler(self, self.Refresh))
  end
  GetInst("gameSetAdvancedManager"):InitConfig()
end

function gameSetAdvancedCtrl:Refresh()
  self.super:Refresh()
  self.view:InitView()
end

function gameSetAdvancedCtrl:Reset()
  self.super:Reset()
  if isAbroadEvn() then
    GetInst("eventMgr"):unRegister("GAME_SET_ADVANCED_REFRESH", self.Refresh)
  else
    g_LuaEvent:removeEvent(ET.GAME_SET_ADVANCED_REFRESH)
  end
  GetInst("gameSetAdvancedManager"):SaveCustomConfig()
end

function gameSetAdvancedCtrl:FGUIHandleEvent(eventName)
end

function gameSetAdvancedCtrl:BtnGraphicSettingCheckClick(graphic_setting)
  if graphic_setting == GetInst("gameSetAdvancedManager"):GetGraphicSetting() then
    return
  end
  
  local function todoBtnGraphicSettingCheckClick()
    GetInst("gameSetAdvancedManager"):SetGraphicSetting(graphic_setting)
    GetInst("gameSetAdvancedManager"):AppalyGameSetData(true)
    self.view:RefreshGraphicSetting()
  end
  
  if graphic_setting == GetInst("gameSetAdvancedManager"):GetGraphicSettingTypeTbl().high and GetInst("gameSetAdvancedManager"):NeedShowHighGraphicTips() then
    GetInst("MessageBoxInterface"):dualBtnBox([[

 
 ]] .. GetS(5258), nil, nil, function(_, type)
      if 1 == type then
        todoBtnGraphicSettingCheckClick()
      end
      return true
    end, nil, true)
  else
    todoBtnGraphicSettingCheckClick()
  end
end

function gameSetAdvancedCtrl:BtnFogEffectSwitchClick()
  local fog = GetInst("gameSetAdvancedManager"):GetFog()
  if fog == GetInst("gameSetAdvancedManager"):GetFogTypeTbl().none or fog == GetInst("gameSetAdvancedManager"):GetFogTypeTbl().disable then
    fog = GetInst("gameSetAdvancedManager"):GetFogTypeTbl().linear
  else
    fog = GetInst("gameSetAdvancedManager"):GetFogTypeTbl().none
  end
  GetInst("gameSetAdvancedManager"):SetFog(fog)
  GetInst("gameSetAdvancedManager"):AppalyGameSetData(true)
  self.view:RefreshFogSwitch()
end

function gameSetAdvancedCtrl:BtnGodRaySwitchClick()
  local godray = GetInst("gameSetAdvancedManager"):GetGodray()
  if godray == GetInst("gameSetAdvancedManager"):GetSwitchTypeTbl().open then
    godray = GetInst("gameSetAdvancedManager"):GetSwitchTypeTbl().close
  else
    godray = GetInst("gameSetAdvancedManager"):GetSwitchTypeTbl().open
  end
  GetInst("gameSetAdvancedManager"):SetGodray(godray)
  GetInst("gameSetAdvancedManager"):AppalyGameSetData(true)
  self.view:RefreshGodraySwitch()
end

function gameSetAdvancedCtrl:BtnColorFilterSwitchClick()
  local colorfilter = GetInst("gameSetAdvancedManager"):GetColorFilter()
  if colorfilter == GetInst("gameSetAdvancedManager"):GetSwitchTypeTbl().open then
    colorfilter = GetInst("gameSetAdvancedManager"):GetSwitchTypeTbl().close
  else
    colorfilter = GetInst("gameSetAdvancedManager"):GetSwitchTypeTbl().open
  end
  GetInst("gameSetAdvancedManager"):SetColorFilter(colorfilter)
  GetInst("gameSetAdvancedManager"):AppalyGameSetData(true)
  self.view:RefreshColorFilterSwitch()
end

function gameSetAdvancedCtrl:BtnFloodlightSwitchClick()
  local floodlight = GetInst("gameSetAdvancedManager"):GetFloodlight()
  if floodlight == GetInst("gameSetAdvancedManager"):GetSwitchTypeTbl().open then
    floodlight = GetInst("gameSetAdvancedManager"):GetSwitchTypeTbl().close
  else
    floodlight = GetInst("gameSetAdvancedManager"):GetSwitchTypeTbl().open
  end
  GetInst("gameSetAdvancedManager"):SetFloodlight(floodlight)
  GetInst("gameSetAdvancedManager"):AppalyGameSetData(true)
  self.view:RefreshFloodlightSwitch()
end

function gameSetAdvancedCtrl:BtnVDistanceCheckClick(view_distance)
  if view_distance == GetInst("gameSetAdvancedManager"):GetVDistance() then
    return
  end
  GetInst("gameSetAdvancedManager"):SetVDistance(view_distance)
  GetInst("gameSetAdvancedManager"):AppalyGameSetData(true)
  self.view:RefreshVDistanceCheck()
end

function gameSetAdvancedCtrl:BtnFpsCheckClick(fps_custom)
  if fps_custom == GetInst("gameSetAdvancedManager"):GetFps() then
    return
  end
  GetInst("gameSetAdvancedManager"):SetFps(fps_custom)
  GetInst("gameSetAdvancedManager"):AppalyGameSetData(true)
  self.view:RefreshFpsCheck()
end

function gameSetAdvancedCtrl:BtnFpsShowSwitchClick()
  DebugMgr:renderInfoSwitchFPS()
  local fps_show = GetInst("gameSetAdvancedManager"):GetFpsShow()
  if fps_show == GetInst("gameSetAdvancedManager"):GetSwitchTypeTbl().open then
    fps_show = GetInst("gameSetAdvancedManager"):GetSwitchTypeTbl().close
  else
    fps_show = GetInst("gameSetAdvancedManager"):GetSwitchTypeTbl().open
  end
  GetInst("gameSetAdvancedManager"):SetFpsShow(fps_show)
  GetInst("gameSetAdvancedManager"):AppalyGameSetData(true)
  self.view:RefreshFpsShowSwitch()
end

function gameSetAdvancedCtrl:ShowReloadMapTips()
  if ClientCurGame:isInGame() and (not IsInHomeLandMap or not IsInHomeLandMap()) then
    if AccountManager:getMultiPlayer() > 0 then
      ShowGameTipsWithoutFilter(GetS(5240))
    else
      local messageBoxFrameMgr = GetInst("MessageBoxFrameMgr")
      MessageBox(5, GetS(3899))
      messageBoxFrameMgr:SetClientString("ReloadMap")
    end
  end
end

function gameSetAdvancedCtrl:BtnTreeShapeCheckClick(treeshape)
  self.view.comp_cell_tree:getChild("lbl_treeTitle"):setText(GetS(6011 + treeshape))
  if treeshape == GetInst("gameSetAdvancedManager"):GetTreeShape() then
    return
  end
  GetInst("gameSetAdvancedManager"):SetTreeShape(treeshape)
  GetInst("gameSetAdvancedManager"):AppalyGameSetData(true)
  self.view:RefreshTreeShapeCheck()
  self:ShowReloadMapTips()
end

function gameSetAdvancedCtrl:BtnBlockShapeCheckClick(blockshape)
  if blockshape == GetInst("gameSetAdvancedManager"):GetBlockShape() then
    return
  end
  GetInst("gameSetAdvancedManager"):SetBlockShape(blockshape)
  GetInst("gameSetAdvancedManager"):AppalyGameSetData(true)
  self.view:RefreshBlockShapeCheck()
  self:ShowReloadMapTips()
end

function gameSetAdvancedCtrl:BtnSeedCopyClick()
  local seed = AccountManager:getCurWorldSeed()
  if seed ~= "" and seed ~= nil then
    GetClientInfo():clickCopy(seed)
    ShowGameTips(GetS(739), 3)
  end
end

function gameSetAdvancedCtrl:BtnVibrateSwitchClick()
  local vibrate = GetInst("gameSetAdvancedManager"):GetVibrate()
  if vibrate == GetInst("gameSetAdvancedManager"):GetSwitchTypeTbl().open then
    vibrate = GetInst("gameSetAdvancedManager"):GetSwitchTypeTbl().close
  else
    vibrate = GetInst("gameSetAdvancedManager"):GetSwitchTypeTbl().open
  end
  GetInst("gameSetAdvancedManager"):SetVibrate(vibrate)
  GetInst("gameSetAdvancedManager"):AppalyGameSetData(true)
  self.view:RefreshVibrateSwitch()
end

function gameSetAdvancedCtrl:BtnShadowSwitchClick()
  local shadow = GetInst("gameSetAdvancedManager"):GetShadow()
  if shadow == GetInst("gameSetAdvancedManager"):GetSwitchTypeTbl().open then
    shadow = GetInst("gameSetAdvancedManager"):GetSwitchTypeTbl().close
  else
    shadow = GetInst("gameSetAdvancedManager"):GetSwitchTypeTbl().open
  end
  GetInst("gameSetAdvancedManager"):SetShadow(shadow)
  GetInst("gameSetAdvancedManager"):AppalyGameSetData(true)
  self.view:RefreshShadowSwitch()
end

function gameSetAdvancedCtrl:BtnReflectSwitchClick()
  local reflect = GetInst("gameSetAdvancedManager"):GetReflect()
  if reflect == GetInst("gameSetAdvancedManager"):GetSwitchTypeTbl().open then
    reflect = GetInst("gameSetAdvancedManager"):GetSwitchTypeTbl().close
  else
    reflect = GetInst("gameSetAdvancedManager"):GetSwitchTypeTbl().open
  end
  GetInst("gameSetAdvancedManager"):SetReflect(reflect)
  GetInst("gameSetAdvancedManager"):AppalyGameSetData(true)
  self.view:RefreshReflectSwitch()
end

function gameSetAdvancedCtrl:BtnDynamicLightsSwitchClick()
  local dynamicLights = GetInst("gameSetAdvancedManager"):GetDynamicLights()
  if dynamicLights == GetInst("gameSetAdvancedManager"):GetSwitchTypeTbl().open then
    dynamicLights = GetInst("gameSetAdvancedManager"):GetSwitchTypeTbl().close
  else
    dynamicLights = GetInst("gameSetAdvancedManager"):GetSwitchTypeTbl().open
  end
  GetInst("gameSetAdvancedManager"):SetDynamicLights(dynamicLights)
  GetInst("gameSetAdvancedManager"):AppalyGameSetData(true)
  self.view:RefreshDynamicLightsSwitch()
end

function gameSetAdvancedCtrl:StudioLoadMapCustomConfigRefreshView()
  self.view:StudioLoadMapCustomConfigRefreshView()
end

function gameSetAdvancedCtrl:BtnAutoSetViewDistanceSwitchClick()
  local autoSetViewDistance = GetInst("gameSetAdvancedManager"):GetAutoSetViewDistance()
  if autoSetViewDistance == GetInst("gameSetAdvancedManager"):GetSwitchTypeTbl().open then
    autoSetViewDistance = GetInst("gameSetAdvancedManager"):GetSwitchTypeTbl().close
  else
    autoSetViewDistance = GetInst("gameSetAdvancedManager"):GetSwitchTypeTbl().open
  end
  GetInst("gameSetAdvancedManager"):SetAutoSetViewDistance(autoSetViewDistance)
  GetInst("gameSetAdvancedManager"):AppalyGameSetData(true)
  self.view:RefreshAutoSetViewDistanceSwitch()
end

return gameSetAdvancedCtrl
