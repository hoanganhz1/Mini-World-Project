local ObjOperateFrameAutoGen = Class("ObjOperateFrameAutoGen", ClassList.MiniUICommonNodeClass)
local ObjOperateFrameCtrl, ObjOperateFrameModel, ObjOperateFrameView = GetInst("MiniUIManager"):GetMVC("ObjOperateFrameAutoGen")

function ObjOperateFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("ObjOperateFrameAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  else
    if param then
      self.ctrl.model:SetIncomingParam(param)
    end
    self.ctrl:Refresh()
  end
  self.firstInit = 0
end

function ObjOperateFrameAutoGen:onShow()
  self.ctrl:Refresh()
end

function ObjOperateFrameAutoGen:onHide()
  self.ctrl:Reset()
end

function ObjOperateFrameAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:OnRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function ObjOperateFrameCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.editOperateBtn, UIEventType_Click, function(obj, context)
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Preview_Notify_Stop_Action)
    self:BtnClickReportEvent(1)
    local incomeParam = self.model:GetIncomingParam() or {}
    local btnInspector = tolua.cast(obj, "miniui.GButton")
    local isSelect = btnInspector:isSelected()
    incomeParam.isSelect = isSelect
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.objectOperate.obj_operate_edit, incomeParam)
    context:preventDefault()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.copyOperateBtn, UIEventType_Click, function(obj, context)
    self:BtnClickReportEvent(2)
    local incomeParam = self.model:GetIncomingParam()
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.objectOperate.obj_operate_copy, incomeParam)
    context:preventDefault()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.deleteOperateBtn, UIEventType_Click, function(obj, context)
    self:BtnClickReportEvent(3)
    local incomeParam = self.model:GetIncomingParam()
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.objectOperate.obj_operate_delete, incomeParam)
    context:preventDefault()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.unselectBtn, UIEventType_Click, function(obj, context)
    if ClientGameMgr:getCurGame():getName() == "UGCModeGame" then
      ClientGameMgr:getCurGame():SetCurSelectTriggerObj(-1, 0)
    end
    context:preventDefault()
    GetInst("SceneTreeInterface"):ExitEntityOperatePreview()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.comboOperateBtn, UIEventType_Click, function(obj, context)
    local incomeParam = self.model:GetIncomingParam()
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.objectOperate.obj_operate_combo, incomeParam)
    context:preventDefault()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.uncomboOperateBtn, UIEventType_Click, function(obj, context)
    local incomeParam = self.model:GetIncomingParam()
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.objectOperate.obj_operate_uncombo, incomeParam)
    context:preventDefault()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.bindOperateBtn, UIEventType_Click, function(obj, context)
    local incomeParam = self.model:GetIncomingParam()
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.objectOperate.obj_operate_bind, incomeParam)
    context:preventDefault()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.unbindOperateBtn, UIEventType_Click, function(obj, context)
    local incomeParam = self.model:GetIncomingParam()
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.objectOperate.obj_operate_unbind, incomeParam)
    context:preventDefault()
  end)
end

function ObjOperateFrameView:GetHandleNodes()
  self.widgets = {}
  self.opFrame = self.root:getChild("opFrame")
  self.widgets.bg = self.opFrame:getChild("bg")
  self.widgets.editOperateBtn = self.opFrame:getChild("m2_editOperateBtn")
  self.widgets.copyOperateBtn = self.opFrame:getChild("m2_copyOperateBtn")
  self.widgets.deleteOperateBtn = self.opFrame:getChild("m2_deleteOperateBtn")
  self.widgets.unselectBtn = self.opFrame:getChild("btn_unselect")
  self.widgets.comboOperateBtn = self.opFrame:getChild("m2_comboOperateBtn")
  self.widgets.uncomboOperateBtn = self.opFrame:getChild("m2_uncomboOperateBtn")
  self.widgets.bindOperateBtn = self.opFrame:getChild("m2_bindOperateBtn")
  self.widgets.unbindOperateBtn = self.opFrame:getChild("m2_unbindOperateBtn")
end
