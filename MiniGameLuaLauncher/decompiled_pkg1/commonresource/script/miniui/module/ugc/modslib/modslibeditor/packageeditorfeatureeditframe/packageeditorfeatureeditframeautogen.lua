local PackageEditorFeatureEditFrameAutoGen = ClassEx("PackageEditorFeatureEditFrameAutoGen", ClassList.MiniUICommonNodeClass)
local PackageEditorFeatureEditFrameCtrl, PackageEditorFeatureEditFrameModel, PackageEditorFeatureEditFrameView = GetInst("MiniUIManager"):GetMVC("PackageEditorFeatureEditFrameAutoGen")

function PackageEditorFeatureEditFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("PackageEditorFeatureEditFrameAutoGen", {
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

function PackageEditorFeatureEditFrameAutoGen:onShow()
  self.ctrl:Refresh()
end

function PackageEditorFeatureEditFrameAutoGen:onHide()
  self.ctrl:Reset()
end

function PackageEditorFeatureEditFrameAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function PackageEditorFeatureEditFrameCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.CloseBtnClick then
      self:CloseBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.paramFrame, UIEventType_ClickItem, function(obj, context)
    if self.ParamFrameClickItem then
      self:ParamFrameClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.paramFrame, "GList.itemRenderer", function(comp, idx, obj)
    if self.ParamFrameItemRenderer then
      self:ParamFrameItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.delBtn, UIEventType_Click, function(obj, context)
    if self.DelBtnClick then
      self:DelBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.okBtn, UIEventType_Click, function(obj, context)
    if self.OkBtnClick then
      self:OkBtnClick(obj, context)
    end
  end)
end

function PackageEditorFeatureEditFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.closeBtn = self.root:getChild("CloseBtn")
  self.widgets.paramFrame = self.root:getChild("ParamFrame")
  self.widgets.delBtn = self.root:getChild("DelBtn")
  self.widgets.okBtn = self.root:getChild("OkBtn")
end
