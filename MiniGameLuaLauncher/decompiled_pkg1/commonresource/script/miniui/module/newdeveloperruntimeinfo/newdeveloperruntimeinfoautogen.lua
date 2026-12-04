local NewDeveloperRuntimeInfoAutoGen = Class("NewDeveloperRuntimeInfoAutoGen", ClassList.MiniUICommonNodeClass)
local NewDeveloperRuntimeInfoCtrl, NewDeveloperRuntimeInfoModel, NewDeveloperRuntimeInfoView = GetInst("MiniUIManager"):GetMVC("NewDeveloperRuntimeInfoAutoGen")

function NewDeveloperRuntimeInfoAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("NewDeveloperRuntimeInfoAutoGen", {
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

function NewDeveloperRuntimeInfoAutoGen:onShow()
  self.ctrl:Refresh()
end

function NewDeveloperRuntimeInfoAutoGen:onHide()
  self.ctrl:Reset()
end

function NewDeveloperRuntimeInfoAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function NewDeveloperRuntimeInfoCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.trigger, UIEventType_Click, function(obj, context)
    if self.TriggerClick then
      self:TriggerClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.script, UIEventType_Click, function(obj, context)
    if self.ScriptClick then
      self:ScriptClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainTitleClose, UIEventType_Click, function(obj, context)
    if self.MainTitleCloseClick then
      self:MainTitleCloseClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainTitleDebugBtn, UIEventType_Click, function(obj, context)
    if self.MainTitleDebugBtnClick then
      self:MainTitleDebugBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainTitleClearBtn, UIEventType_Click, function(obj, context)
    if self.MainTitleClearBtnClick then
      self:MainTitleClearBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainLeftVarList, UIEventType_ClickItem, function(obj, context)
    if self.MainLeftVarListClickItem then
      self:MainLeftVarListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.mainLeftVarList, "GList.itemRenderer", function(comp, idx, obj)
    if self.MainLeftVarListItemRenderer then
      self:MainLeftVarListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainRightTriggerList, UIEventType_ClickItem, function(obj, context)
    if self.MainRightTriggerListClickItem then
      self:MainRightTriggerListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.mainRightTriggerList, "GList.itemRenderer", function(comp, idx, obj)
    if self.MainRightTriggerListItemRenderer then
      self:MainRightTriggerListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainRightScriptTagsList, UIEventType_ClickItem, function(obj, context)
    if self.MainRightScriptTagsListClickItem then
      self:MainRightScriptTagsListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.mainRightScriptTagsList, "GList.itemRenderer", function(comp, idx, obj)
    if self.MainRightScriptTagsListItemRenderer then
      self:MainRightScriptTagsListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainRightTitleCheckBox, UIEventType_Click, function(obj, context)
    if self.MainRightTitleCheckBoxClick then
      self:MainRightTitleCheckBoxClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainCenterTiggerLog, UIEventType_ClickItem, function(obj, context)
    if self.MainCenterTiggerLogClickItem then
      self:MainCenterTiggerLogClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.mainCenterTiggerLog, "GList.itemRenderer", function(comp, idx, obj)
    if self.MainCenterTiggerLogItemRenderer then
      self:MainCenterTiggerLogItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.mainCenterScriptLogLogView, "GList.itemRenderer", function(comp, idx, obj)
    if self.MainCenterScriptLogItemRenderer then
      self:MainCenterScriptLogItemRenderer(comp, idx, obj)
    end
  end)
end

function NewDeveloperRuntimeInfoView:GetHandleNodes()
  self.widgets = {}
  self.widgets.trigger = self.root:getChild("m1_Trigger")
  self.widgets.script = self.root:getChild("m1_Script")
  self.widgets.mainTitleClose = self.root:getChildByPath("Main.Title.m1_close")
  self.widgets.mainTitleDebugBtn = self.root:getChildByPath("Main.Title.m1_debugBtn")
  self.widgets.mainTitleClearBtn = self.root:getChildByPath("Main.Title.m1_clearBtn")
  self.widgets.mainLeftVarList = self.root:getChildByPath("Main.Left.m1_VarList")
  self.widgets.mainRightTriggerList = self.root:getChildByPath("Main.Right.m1_TriggerList")
  self.widgets.mainRightScriptTagsList = self.root:getChildByPath("Main.Right.m1_ScriptTagsList")
  self.widgets.mainRightTitleCheckBox = self.root:getChildByPath("Main.Right.m1_TitleCheckBox")
  self.widgets.mainCenterBkgRabbit = self.root:getChildByPath("Main.Center.m1_BkgRabbit")
  self.widgets.mainCenterTip = self.root:getChildByPath("Main.Center.m1_Tip")
  self.widgets.mainCenterTiggerLog = self.root:getChildByPath("Main.Center.m1_TiggerLog")
  self.widgets.mainCenterScriptLogLogView = self.root:getChildByPath("Main.Center.m1_ScriptLog.m1_LogView")
  self.widgets.mainCenterScriptLog = self.root:getChildByPath("Main.Center.m1_ScriptLog")
end
