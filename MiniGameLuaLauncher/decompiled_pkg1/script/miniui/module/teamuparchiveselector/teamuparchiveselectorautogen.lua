local TeamupArchiveSelectorAutoGen = Class("TeamupArchiveSelectorAutoGen", ClassList.MiniUICommonNodeClass)
local TeamupArchiveSelectorCtrl, TeamupArchiveSelectorModel, TeamupArchiveSelectorView = GetInst("MiniUIManager"):GetMVC("TeamupArchiveSelectorAutoGen")

function TeamupArchiveSelectorAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("TeamupArchiveSelectorAutoGen", {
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

function TeamupArchiveSelectorAutoGen:onShow()
  self.ctrl:Refresh()
end

function TeamupArchiveSelectorAutoGen:onHide()
  self.ctrl:Reset()
end

function TeamupArchiveSelectorAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function TeamupArchiveSelectorCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.contentFrameBtn_CreateNewBtn, UIEventType_Click, function(obj, context)
    if self.ContentFrameBtn_CreateNewBtnClick then
      self:ContentFrameBtn_CreateNewBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.contentFrameBtn_ArchiveTab1, UIEventType_Click, function(obj, context)
    if self.ContentFrameBtn_ArchiveTab1Click then
      self:ContentFrameBtn_ArchiveTab1Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.contentFrameBtn_ArchiveTab2, UIEventType_Click, function(obj, context)
    if self.ContentFrameBtn_ArchiveTab2Click then
      self:ContentFrameBtn_ArchiveTab2Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.contentFrameList_Map, UIEventType_ClickItem, function(obj, context)
    if self.ContentFrameList_MapClickItem then
      self:ContentFrameList_MapClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.contentFrameList_Map, "GList.itemRenderer", function(comp, idx, obj)
    if self.ContentFrameList_MapItemRenderer then
      self:ContentFrameList_MapItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.contentFrameList_Archive, UIEventType_ClickItem, function(obj, context)
    if self.ContentFrameList_ArchiveClickItem then
      self:ContentFrameList_ArchiveClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.contentFrameList_Archive, "GList.itemRenderer", function(comp, idx, obj)
    if self.ContentFrameList_ArchiveItemRenderer then
      self:ContentFrameList_ArchiveItemRenderer(comp, idx, obj)
    end
  end)
end

function TeamupArchiveSelectorView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.contentFrameBtn_CreateNewBtn = self.root:getChildByPath("ContentFrame.btn_CreateNewBtn")
  self.widgets.contentFrameBtn_CreateNewBtn:setVisible(false)
  self.widgets.contentFrameBtn_ArchiveTab1 = self.root:getChildByPath("ContentFrame.btn_ArchiveTab1")
  self.widgets.contentFrameBtn_ArchiveTab2 = self.root:getChildByPath("ContentFrame.btn_ArchiveTab2")
  self.widgets.contentFrameList_Map = self.root:getChildByPath("ContentFrame.list_Map")
  self.widgets.contentFrameList_Archive = self.root:getChildByPath("ContentFrame.list_Archive")
  self.widgets.contentFrameList_Archive:setVirtual()
  self.widgets.guideStep4 = self.root:getChild("GuideStep4")
end
