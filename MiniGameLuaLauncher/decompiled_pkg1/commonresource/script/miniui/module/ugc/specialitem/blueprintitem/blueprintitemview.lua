local BlueprintItemView = Class("BlueprintItemView", ClassList.UIBaseView)

function BlueprintItemView:Create(param)
  return ClassList.BlueprintItemView.new(param)
end

function BlueprintItemView:Init(param)
  self.super:Init(param)
  if self.root then
    self.root:makeFullScreen()
    self.root:SetFrameStrata(FS_BACKGROUND)
    self.root:SetFrameLevel(4)
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.widgets = {}
    self.widgets.btnUse = self.root:getChild("btn_use")
    self.widgets.btnCancel = self.root:getChild("btn_cancel")
    self.widgets.btnFinger = self.root:getChild("btn_finger")
    self.widgets.btnPreview = self.root:getChild("btn_preview")
  end
end

function BlueprintItemView:InitView()
  self.widgets.btnFinger:setVisible(false)
  self.widgets.btnUse:setVisible(false)
  self.widgets.btnCancel:setVisible(false)
  self.widgets.btnPreview:setVisible(false)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.btnUse, UIEventType_Click, function(obj, context)
    self:OnBtnUseClicked()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.btnCancel, UIEventType_Click, function(obj, context)
    self:OnBtnCancelClicked()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.btnPreview, UIEventType_Click, function(obj, context)
    self:OnBtnPreviewClicked()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.btnFinger, UIEventType_Click, function(obj, context)
    self:OnBtnFingerClicked()
  end)
end

function BlueprintItemView:FreshView(params)
  local status = params.status
  if not status then
    return
  end
  if status == 0 then
    self.widgets.btnFinger:setVisible(true)
    self.widgets.btnUse:setVisible(false)
    self.widgets.btnCancel:setVisible(false)
    self.widgets.btnPreview:setVisible(false)
  elseif status == 1 then
    self.widgets.btnFinger:setVisible(false)
    self.widgets.btnUse:setVisible(false)
    self.widgets.btnCancel:setVisible(false)
    self.widgets.btnPreview:setVisible(true)
  elseif status == 2 then
    self.widgets.btnFinger:setVisible(false)
    self.widgets.btnUse:setVisible(true)
    self.widgets.btnCancel:setVisible(true)
    self.widgets.btnPreview:setVisible(false)
  end
end

function BlueprintItemView:OnBtnUseClicked()
  UGCBluePrintTool_OnUse(CurMainPlayer)
end

function BlueprintItemView:OnBtnCancelClicked()
  UgcBluePrintEsc()
end

function BlueprintItemView:OnBtnPreviewClicked()
  UGCBluePrintTool_OnUse(CurMainPlayer)
end

function BlueprintItemView:OnBtnFingerClicked()
  UGCBluePrintTool_OnUse(CurMainPlayer)
end
