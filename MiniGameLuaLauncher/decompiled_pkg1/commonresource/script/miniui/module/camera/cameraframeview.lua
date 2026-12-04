local CameraFrameView = Class("CameraFrameView", ClassList.UIBaseView)

function CameraFrameView:Create(param)
  return ClassList.CameraFrameView.new(param)
end

function CameraFrameView:Init()
end

function CameraFrameView:InitView()
  self.root:makeFullScreen()
  self.widgets.slider:setMin(10)
  self.widgets.slider:setMax(100)
  self.widgets.slider:setValue(0.1)
end

function CameraFrameView:RefreshUI()
  if not self.define.isEditMode then
    self.widgets.backBtn:setVisible(true)
    self:ShowConfigFrame(false)
    return
  else
    self.widgets.backBtn:setVisible(false)
    self:ShowConfigFrame(true)
  end
  if self.define.foldAll then
    self:ShowConfigFrame(false)
    self.widgets.showBtn:setVisible(true)
    return
  elseif self.define.foldAdvance then
    self.widgets.controller:setSelectedIndex(0)
  elseif not self.define.foldAdvance then
    self.widgets.controller:setSelectedIndex(1)
  end
  self.widgets.topNode:getChild("lbl"):setText(GetS(g_tblCameraOptions[0].options[self.define.curCameraConfig[0]].option))
  for i = 1, self.define.maxOptionIndex do
    self.widgets["optionNode_" .. i]:getChild("contentLbl"):setText(GetS(g_tblCameraOptions[i].options[self.define.curCameraConfig[i]].option))
    self.widgets["optionNode_" .. i]:getChild("nameLbl"):setText(GetS(g_tblCameraOptions[i].title))
  end
  self.widgets.slider:setValue(self.define.curCameraConfig.fov)
  self:UpdateValueText(self.define.curCameraConfig.fov)
end

function CameraFrameView:ShowConfigFrame(visible)
  self.widgets.configFrame:setVisible(visible)
  if visible then
    if self.define.isReshow then
      return
    end
    self.define.isReshow = true
    if CurWorld:getCameraEditState() == CAMERA_EDIT_STATE_EDIT then
      HideAllFrameMiniUI("CameraFrameAutoGen", true)
      if GetClientInfo():isMobile() then
        getglobal("PlayMainFrameFly"):Show()
      end
    end
    if self.define.isSightMode then
      CurMainPlayer:showUI(true)
    end
    if ClientCurGame and not ClientCurGame:isOperateUI() then
      ClientCurGame:setOperateUI(true)
    end
    self.define.isReshow = false
  else
    if self.define.isRehide then
      return
    end
    self.define.isRehide = true
    if ClientCurGame and ClientCurGame:isOperateUI() then
      ClientCurGame:setOperateUI(false)
    end
    if CurWorld:getCameraEditState() ~= CAMERA_EDIT_STATE_EDIT then
      ShowMainFrame()
    end
    if self.define.isSightMode then
      CurMainPlayer:showUI(false)
    end
    self.define.isRehide = false
  end
end

function CameraFrameView:UpdateValueText(value)
  self.widgets.valueLbl:setText(string.format("%.1f", value))
end
