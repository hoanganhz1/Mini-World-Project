local SceneEditorMainframeAutoGen = Class("SceneEditorMainframeAutoGen", ClassList.MiniUICommonNodeClass)
local SceneEditorMainframeCtrl, SceneEditorMainframeModel, SceneEditorMainframeView = GetInst("MiniUIManager"):GetMVC("SceneEditorMainframeAutoGen")

function SceneEditorMainframeAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("SceneEditorMainframeAutoGen", {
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

function SceneEditorMainframeAutoGen:onShow()
  self.ctrl:Refresh()
end

function SceneEditorMainframeAutoGen:onHide()
  self.ctrl:Reset()
end

function SceneEditorMainframeAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:onRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function SceneEditorMainframeCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.runModel, UIEventType_Click, function(obj, context)
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.change_game_to_run)
    GetInst("SceneEditorUIDataCenter"):IntoUGCScene(3)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.chatBtn, UIEventType_Click, function(obj, context)
    AccelKey_Chat()
  end)
end

function SceneEditorMainframeView:GetHandleNodes()
  self.widgets = {}
  self.widgets.runModel = self.root:getChild("runModel")
  self.widgets.button_setting = self.root:getChild("button_setting")
  self.widgets.chatBtn = self.root:getChild("chatBtn")
  self.widgets.button_gunmagazine = self.root:getChild("buttonGunMagazine")
  self.widgets.button_playmode = self.root:getChild("buttonPlayMode")
  self.widgets.button_preinstall = self.root:getChild("buttonPreinstall")
  self.widgets.buttonRevoke = self.root:getChild("buttonRevoke")
  self.widgets.buttonRecovery = self.root:getChild("buttonRecovery")
end
