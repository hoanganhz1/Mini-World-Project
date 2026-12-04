local SceneEditorSelectAreaMainAutoGen = Class("SceneEditorSelectAreaMainAutoGen", ClassList.MiniUICommonNodeClass)
local SceneEditorSelectAreaMainCtrl, SceneEditorSelectAreaMainModel, SceneEditorSelectAreaMainView = GetInst("MiniUIManager"):GetMVC("SceneEditorSelectAreaMainAutoGen")

function SceneEditorSelectAreaMainAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("SceneEditorSelectAreaMainAutoGen", {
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

function SceneEditorSelectAreaMainAutoGen:onShow()
  self.ctrl:Refresh()
end

function SceneEditorSelectAreaMainAutoGen:onHide()
  self.ctrl:Reset()
end

function SceneEditorSelectAreaMainAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function SceneEditorSelectAreaMainCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.fillBtn, UIEventType_Click, function(obj, context)
    if self.FillBtnClick then
      self:FillBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.replaceBtn, UIEventType_Click, function(obj, context)
    if self.ReplaceBtnClick then
      self:ReplaceBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.copyBtn, UIEventType_Click, function(obj, context)
    if self.CopyBtnClick then
      self:CopyBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.moveBtn, UIEventType_Click, function(obj, context)
    if self.MoveBtnClick then
      self:MoveBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.deleteBtn, UIEventType_Click, function(obj, context)
    if self.DeleteBtnClick then
      self:DeleteBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.cancelBtn, UIEventType_Click, function(obj, context)
    if self.CancelBtnClick then
      self:CancelBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.sureBtn, UIEventType_Click, function(obj, context)
    if self.SureBtnClick then
      self:SureBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.replaceList, UIEventType_ClickItem, function(obj, context)
    if self.ReplaceListClickItem then
      self:ReplaceListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.replaceList, "GList.itemRenderer", function(comp, idx, obj)
    if self.ReplaceListItemRenderer then
      self:ReplaceListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.itemEdit, UIEventType_Click, function(obj, context)
    if self.ItemEditClick then
      self:ItemEditClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.bg, UIEventType_GearStop, function(obj, context)
    if self.DestorySelectAreaFrame then
      self:DestorySelectAreaFrame()
    end
  end)
end

function SceneEditorSelectAreaMainView:GetHandleNodes()
  self.widgets = {}
  self.widgets.bg = self.root:getChild("operate_bg")
  self.widgets.fillBtn = self.root:getChild("m2_fillBtn")
  self.widgets.replaceBtn = self.root:getChild("m2_replaceBtn")
  self.widgets.copyBtn = self.root:getChild("m2_copyBtn")
  self.widgets.moveBtn = self.root:getChild("m2_moveBtn")
  self.widgets.deleteBtn = self.root:getChild("m2_deleteBtn")
  self.widgets.cancelBtn = self.root:getChild("m2_cancelBtn")
  self.widgets.sureBtn = self.root:getChild("m2_sureBtn")
  self.widgets.replaceList = self.root:getChild("m2_replaceList")
  self.widgets.itemEdit = self.root:getChild("m2_itemEdit")
  self.widgets.buttonRevoke = self.root:getChild("buttonRevoke")
  self.widgets.buttonRecovery = self.root:getChild("buttonRecovery")
end
