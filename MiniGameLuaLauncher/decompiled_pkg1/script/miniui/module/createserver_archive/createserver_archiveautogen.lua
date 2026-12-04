local CreateServer_ArchiveAutoGen = Class("CreateServer_ArchiveAutoGen", ClassList.MiniUICommonNodeClass)
local CreateServer_ArchiveCtrl, CreateServer_ArchiveModel, CreateServer_ArchiveView = GetInst("MiniUIManager"):GetMVC("CreateServer_ArchiveAutoGen")

function CreateServer_ArchiveAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("CreateServer_ArchiveAutoGen", {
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

function CreateServer_ArchiveAutoGen:onShow()
  self.ctrl:Refresh()
end

function CreateServer_ArchiveAutoGen:onHide()
  self.ctrl:Reset()
end

function CreateServer_ArchiveAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function CreateServer_ArchiveCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.archivelist, UIEventType_ClickItem, function(obj, context)
    if self.ArchivelistClickItem then
      self:ArchivelistClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.archivelist, "GList.itemRenderer", function(comp, idx, obj)
    if self.ArchivelistItemRenderer then
      self:ArchivelistItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_reduction, UIEventType_Click, function(obj, context)
    if self.Btn_reductionClick then
      self:Btn_reductionClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_download, UIEventType_Click, function(obj, context)
    if self.Btn_downloadClick then
      self:Btn_downloadClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_rename, UIEventType_Click, function(obj, context)
    if self.Btn_renameClick then
      self:Btn_renameClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_delete, UIEventType_Click, function(obj, context)
    if self.Btn_deleteClick then
      self:Btn_deleteClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_mask, UIEventType_Click, function(obj, context)
    if self.Btn_maskClick then
      self:Btn_maskClick(obj, context)
    end
  end)
end

function CreateServer_ArchiveView:GetHandleNodes()
  self.widgets = {}
  self.widgets.archivelist = self.root:getChild("archivelist")
  self.widgets.btn_reduction = self.root:getChild("btn_reduction")
  self.widgets.btn_download = self.root:getChild("btn_download")
  self.widgets.btn_rename = self.root:getChild("btn_rename")
  self.widgets.btn_delete = self.root:getChild("btn_delete")
  self.widgets.btn_mask = self.root:getChild("btn_mask")
end
