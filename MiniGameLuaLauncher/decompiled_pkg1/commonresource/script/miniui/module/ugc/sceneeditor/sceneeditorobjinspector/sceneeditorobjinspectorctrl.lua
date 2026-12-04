local SceneEditorObjInspectorCtrl = Class("SceneEditorObjInspectorCtrl", ClassList.UIBaseCtrl)

function SceneEditorObjInspectorCtrl:Create(param)
  return ClassList.SceneEditorObjInspectorCtrl.new(param)
end

function SceneEditorObjInspectorCtrl:Init(param)
  self.super:Init(param)
  self._dataCenter = GetInst("SceneEditorUIDataCenter")
  self._msgHandler = GetInst("SceneEditorMsgHandler")
end

function SceneEditorObjInspectorCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self._callFuncTab = self:EventTab()
  GetInst("SceneEditorMsgHandler"):regByEventTab(self._callFuncTab)
end

function SceneEditorObjInspectorCtrl:Refresh()
  self.super:Refresh()
end

function SceneEditorObjInspectorCtrl:Reset()
  self.super:Reset()
end

function SceneEditorObjInspectorCtrl:onRemove()
  GetInst("SceneEditorMsgHandler"):unregByEventTab(self._callFuncTab)
end

function SceneEditorObjInspectorCtrl:FGUIHandleEvent(eventName)
end

function SceneEditorObjInspectorCtrl:EventTab()
  local switch = {
    [SceneEditorUIDef.common.open_obj_inspector] = function(eventName, params)
      self.view:showObjInpectorBtn(params)
    end,
    [SceneEditorUIDef.common.hide_obj_inspector] = function()
      self.view:HideObjInpectorView()
    end
  }
  return switch
end
