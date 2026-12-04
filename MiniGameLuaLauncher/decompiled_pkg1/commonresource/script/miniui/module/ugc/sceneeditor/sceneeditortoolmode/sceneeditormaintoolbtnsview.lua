local SceneEditorMainToolBtnsView = Class("SceneEditorMainToolBtnsView", ClassList.UIBaseView)

function SceneEditorMainToolBtnsView:Create(param)
  return ClassList.SceneEditorMainToolBtnsView.new(param)
end

function SceneEditorMainToolBtnsView:Init(param)
  self.playEffect = true
end

function SceneEditorMainToolBtnsView:InitView()
  self.root:makeFullScreen()
  self.root:SetFrameStrata(FS_BACKGROUND)
  self.root:SetFrameLevel(3)
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.key = {}
  self.widgets.iconsURL = {}
  self.widgets.iconsURL[SceneEditorUIDef.FUNCTION_BTN.BUILD] = "ui://ugc_sceneeditor/image2/icon_tool_build"
  self.widgets.iconsURL[SceneEditorUIDef.FUNCTION_BTN.BRUSH] = "ui://ugc_sceneeditor/image2/icon_tool_brush"
  self.widgets.iconsURL[SceneEditorUIDef.FUNCTION_BTN.REGION] = "ui://ugc_sceneeditor/image2/icon_tool_area"
  self.widgets.iconsTitle = {}
  self.widgets.iconsTitle[SceneEditorUIDef.FUNCTION_BTN.BUILD] = GetS(300206)
  self.widgets.iconsTitle[SceneEditorUIDef.FUNCTION_BTN.BRUSH] = GetS(25006)
  self.widgets.iconsTitle[SceneEditorUIDef.FUNCTION_BTN.REGION] = GetS(300105)
  if not self.msgHandler then
    self.msgHandler = GetInst("SceneEditorMsgHandler")
  end
  self.widgets.toolBtns = self.root:getChild("toolBtns")
  self.widgets.toolBtn = {}
  self.widgets.toolBtn[1] = self.widgets.toolBtns:getChild("btn1")
  self.widgets.toolBtn[2] = self.widgets.toolBtns:getChild("btn2")
  self.widgets.toolBtn[3] = self.widgets.toolBtns:getChild("btn3")
  self.key.toolbtn1Key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.toolBtn[1], UIEventType_Click, function(obj, context)
    self:OnButtonFunction(SceneEditorUIDef.FUNCTION_BTN.BUILD)
    GetInst("UGCCommon"):UGCStandReportEvent("5006", "MINI_ADVANCEDMODEDEVELOP_CONSTRUCT", "Construct", "click")
  end)
  self.key.toolbtn2Key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.toolBtn[2], UIEventType_Click, function(obj, context)
    self:OnButtonFunction(SceneEditorUIDef.FUNCTION_BTN.BRUSH)
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.flybtn_changed_type, SceneEditorUIDef.FLYBTN_POS_TYPE.TOOLMODE)
    GetInst("UGCCommon"):UGCStandReportEvent("5006", "MINI_ADVANCEDMODEDEVELOP_CONSTRUCT", "Brush", "click")
  end)
  self.key.toolbtn3Key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.toolBtn[3], UIEventType_Click, function(obj, context)
    self:OnButtonFunction(SceneEditorUIDef.FUNCTION_BTN.REGION)
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.flybtn_changed_type, SceneEditorUIDef.FLYBTN_POS_TYPE.DEFAULT)
    GetInst("UGCCommon"):UGCStandReportEvent("5006", "MINI_ADVANCEDMODEDEVELOP_CONSTRUCT", "BoxSelect", "click")
  end)
end

function SceneEditorMainToolBtnsView:RefreshOpenStatus(status)
  self:ChangeButtonSelectIndex(self.widgets.toolBtns, "mainToolBtn", status)
  self.msgHandler:dispatcher(SceneEditorUIDef.common.maintoolbtns_refresh_open_status, status)
end

function SceneEditorMainToolBtnsView:OnButtonFunction(type)
  local toolMode = GetInst("UGCCommon"):GetToolMode()
  local isFirstInto = true
  local param
  if toolMode ~= 0 then
    isFirstInto = false
    param = {standby1 = toolMode, standby2 = type}
  end
  if self.msgHandler and type then
    GetInst("SceneEditorUIDataCenter"):SetToolType(type)
    self.msgHandler:dispatcher(SceneEditorUIDef.common.sidebar_select_typeid, {type = type})
  end
  if type == SceneEditorUIDef.FUNCTION_BTN.BUILD then
    GetInst("UGCCommon"):SendTeachingCourseMsg(21002)
  elseif type == SceneEditorUIDef.FUNCTION_BTN.BRUSH then
    GetInst("UGCCommon"):SendTeachingCourseMsg(21003)
  elseif type == SceneEditorUIDef.FUNCTION_BTN.REGION then
    GetInst("UGCCommon"):SendTeachingCourseMsg(21004)
  end
end

function SceneEditorMainToolBtnsView:ChangeBtnIcon(btn, type)
  local iconURL = self.widgets.iconsURL[type]
  if iconURL and btn then
    btn:setIcon(iconURL)
  end
  local iconTitle = self.widgets.iconsTitle[type]
  if iconTitle and btn then
    btn:setTitle(iconTitle)
  end
end

function SceneEditorMainToolBtnsView:ChangeButtonSelectIndex(button, controllerName, status)
  if not button or not self.playEffect then
    return
  end
  local controller = button:getController(controllerName)
  if controller then
    local selectIndex = controller:getSelectedIndex()
    if status then
      controller:setSelectedIndex(1)
      self.root:SetFrameLevel(6)
      self:ResetAllBtns()
      local typeId = GetInst("SceneEditorUIDataCenter"):GetToolType()
      if typeId == SceneEditorUIDef.FUNCTION_BTN.BUILD then
        self:SetSelected(self.widgets.toolBtn[1], true)
      elseif typeId == SceneEditorUIDef.FUNCTION_BTN.BRUSH then
        self:SetSelected(self.widgets.toolBtn[2], true)
      elseif typeId == SceneEditorUIDef.FUNCTION_BTN.REGION then
        self:SetSelected(self.widgets.toolBtn[3], true)
      end
    else
      controller:setSelectedIndex(0)
      self.root:SetFrameLevel(3)
    end
  end
end

function SceneEditorMainToolBtnsView:removeEventListener(obj, key)
  if key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(obj, key)
    key = nil
  end
end

function SceneEditorMainToolBtnsView:OnExitToolMode()
end

function SceneEditorMainToolBtnsView:SetPlayEffect(bEffect)
  self.playEffect = bEffect
end

function SceneEditorMainToolBtnsView:ResetAllBtns()
  self:SetSelected(self.widgets.toolBtn[1], false)
  self:SetSelected(self.widgets.toolBtn[2], false)
  self:SetSelected(self.widgets.toolBtn[3], false)
end

function SceneEditorMainToolBtnsView:SetSelected(btn, bSelected)
  if btn then
    local controller = btn:getController("selected")
    if controller then
      controller:setSelectedIndex(bSelected and 1 or 0)
    end
  end
end
