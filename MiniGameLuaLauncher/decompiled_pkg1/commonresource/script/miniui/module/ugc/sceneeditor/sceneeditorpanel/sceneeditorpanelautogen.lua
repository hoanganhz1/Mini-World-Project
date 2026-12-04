local SceneEditorPanelAutoGen = Class("SceneEditorPanelAutoGen", ClassList.MiniUICommonNodeClass)
local SceneEditorPanelCtrl, SceneEditorPanelModel, SceneEditorPanelView = GetInst("MiniUIManager"):GetMVC("SceneEditorPanelAutoGen")

function SceneEditorPanelAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("SceneEditorPanelAutoGen", {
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

function SceneEditorPanelAutoGen:onShow()
  self.ctrl:Refresh()
end

function SceneEditorPanelAutoGen:onHide()
  self.ctrl:Reset()
end

function SceneEditorPanelAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function SceneEditorPanelCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n0CloseBtn, UIEventType_Click, function(obj, context)
    if self.N0CloseBtnClick then
      self:N0CloseBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n0PicList, UIEventType_ClickItem, function(obj, context)
    if self.N0PicListClickItem then
      self:N0PicListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.n0PicList, "GList.itemRenderer", function(comp, idx, obj)
    if self.N0PicListItemRenderer then
      self:N0PicListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n0ButtonOK, UIEventType_Click, function(obj, context)
    if self.N0ButtonOKClick then
      self:N0ButtonOKClick(obj, context)
    end
  end)
end

function SceneEditorPanelView:GetHandleNodes()
  self.widgets = {}
  self.widgets.n0CloseBtn = self.root:getChildByPath("n0.CloseBtn")
  self.widgets.n0PicList = self.root:getChildByPath("n0.picList")
  self.widgets.n0ButtonOK = self.root:getChildByPath("n0.buttonOK")
end
