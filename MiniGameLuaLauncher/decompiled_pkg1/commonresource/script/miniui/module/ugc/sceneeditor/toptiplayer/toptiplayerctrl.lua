local TopTipLayerCtrl = Class("TopTipLayerCtrl", ClassList.UIBaseCtrl)

function TopTipLayerCtrl:Create(param)
  return ClassList.TopTipLayerCtrl.new(param)
end

function TopTipLayerCtrl:Init(param)
  self.super:Init(param)
end

function TopTipLayerCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self:InitEventListener()
  self._callFuncTab = self:EventTab()
  GetInst("SceneEditorMsgHandler"):regByEventTab(self._callFuncTab)
end

function TopTipLayerCtrl:Refresh()
  self.super:Refresh()
end

function TopTipLayerCtrl:Reset()
  self.super:Reset()
end

function TopTipLayerCtrl:Remove()
  self.super:Reset()
  GetInst("SceneEditorMsgHandler"):unregByEventTab(self._callFuncTab)
end

function TopTipLayerCtrl:InitEventListener()
  self.view.widgets.mask:addEventListener(UIEventType_Click, function()
    self.view:HideMask()
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.click_top_tip_mask)
  end)
end

function TopTipLayerCtrl:FGUIHandleEvent(eventName)
end

function TopTipLayerCtrl:onHide()
  self.view.widgets.adsorbPop:setVisible(false)
  self.view.widgets.xyzModeList:setVisible(false)
end

function TopTipLayerCtrl:EventTab()
  local switch = {
    [SceneEditorUIDef.common.show_top_tip_mask] = function()
      self.view:ShowMask()
      if not self.view.root:isVisible() then
        self.view.root:setVisible(true)
      end
    end,
    [SceneEditorUIDef.common.hide_top_tip_mask] = function()
      self.view:HideMask()
    end,
    [SceneEditorUIDef.common.switch_game_type] = function()
      self.view.root:setVisible(false)
      self:onHide()
    end,
    [SceneEditorUIDef.common.sidebar_obj_changed_pos] = function()
      self.view.widgets.adsorbPop:setVisible(false)
      self.view.widgets.xyzModeList:setVisible(false)
      self.view:HideMask()
    end
  }
  return switch
end
