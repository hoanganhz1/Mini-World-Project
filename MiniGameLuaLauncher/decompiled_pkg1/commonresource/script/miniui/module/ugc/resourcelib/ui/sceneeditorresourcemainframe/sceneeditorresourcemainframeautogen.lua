local SceneEditorResourceMainFrameAutoGen = Class("SceneEditorResourceMainFrameAutoGen", ClassList.MiniUICommonNodeClass)
local SceneEditorResourceMainFrameCtrl, SceneEditorResourceMainFrameModel, SceneEditorResourceMainFrameView = GetInst("MiniUIManager"):GetMVC("SceneEditorResourceMainFrameAutoGen")

function SceneEditorResourceMainFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("SceneEditorResourceMainFrameAutoGen", {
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

function SceneEditorResourceMainFrameAutoGen:onShow()
  self.ctrl:Refresh()
end

function SceneEditorResourceMainFrameAutoGen:onHide()
  self.ctrl:Reset()
end

function SceneEditorResourceMainFrameAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:OnRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function SceneEditorResourceMainFrameCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainListMidlist, UIEventType_ClickItem, function(obj, context)
    if self.MainListMidlistClickItem then
      self:MainListMidlistClickItem(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainListN3, UIEventType_ClickItem, function(obj, context)
    if self.MainListN3ClickItem then
      self:MainListN3ClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.mainListN3, "GList.itemRenderer", function(comp, idx, obj)
    if self.MainListN3ItemRenderer then
      self:MainListN3ItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainListN4, UIEventType_ClickItem, function(obj, context)
    if self.MainListN4ClickItem then
      self:MainListN4ClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.mainListN4, "GList.itemRenderer", function(comp, idx, obj)
    if self.MainListN4ItemRenderer then
      self:MainListN4ItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainClose, UIEventType_Click, function(obj, context)
    local callBackBluePrint = GetInst("UgcBluePrintUIHelper"):IsBluePrintCallBack()
    GetInst("UgcBluePrintUIHelper"):OnResourceMainCloseClick()
    if self.MainCloseClick then
      self:MainCloseClick(callBackBluePrint)
    end
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.recover_resource_shortcut)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainmapLib, UIEventType_Click, function(obj, context)
    if self.mainmapLibClick then
      self:mainmapLibClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainshop, UIEventType_Click, function(obj, context)
    if self.mainshopClick then
      self:mainshopClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.manager, UIEventType_Click, function(obj, context)
    if self.managerClick then
      self:managerClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.buttonEye, UIEventType_Click, function(obj, context)
    if self.PreviewBtnClick then
      self:PreviewBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.buttonSearch, UIEventType_Click, function(obj, context)
    if self.SearchBtnClick then
      self:SearchBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.preview, UIEventType_TouchBegin, function(obj, context)
    if self.OnPreviewTouchBegin then
      self.OnPreviewTouchBegin()
    end
  end)
end

function SceneEditorResourceMainFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.mainListMidlist = self.root:getChildByPath("main.list.midlist")
  self.widgets.mainListN3 = self.root:getChildByPath("main.list.n3")
  self.widgets.mainListN4 = self.root:getChildByPath("main.list.n4")
  self.widgets.mainClose = self.root:getChildByPath("main.close")
  self.widgets.preview = self.root:getChildByPath("main.list.n5")
  self.widgets.mainmapLib = self.root:getChildByPath("main.mapLib")
  self.widgets.mainshop = self.root:getChildByPath("main.shop")
  self.widgets.manager = self.root:getChildByPath("main.manager")
  self.widgets.buttonEye = self.root:getChildByPath("main.buttonEye")
  self.widgets.buttonSearch = self.root:getChildByPath("main.buttonSearch")
  self.widgets.search = self.root:getChildByPath("search")
end
