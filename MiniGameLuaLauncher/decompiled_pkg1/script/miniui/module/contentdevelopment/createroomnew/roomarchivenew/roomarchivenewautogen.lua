local RoomArchiveNewAutoGen = Class("RoomArchiveNewAutoGen", ClassList.MiniUICommonNodeClass)
local RoomArchiveNewCtrl, RoomArchiveNewModel, RoomArchiveNewView = GetInst("MiniUIManager"):GetMVC("RoomArchiveNewAutoGen")

function RoomArchiveNewAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("RoomArchiveNewAutoGen", {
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

function RoomArchiveNewAutoGen:onShow()
  self.ctrl:Refresh()
end

function RoomArchiveNewAutoGen:onHide()
  self.ctrl:Reset()
end

function RoomArchiveNewAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function RoomArchiveNewCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.archivelistTab1, UIEventType_Click, function(obj, context)
    if self.ArchivelistTab1Click then
      self:ArchivelistTab1Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.archivelistTab2, UIEventType_Click, function(obj, context)
    if self.ArchivelistTab2Click then
      self:ArchivelistTab2Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.archivelistTab3, UIEventType_Click, function(obj, context)
    if self.ArchivelistTab3Click then
      self:ArchivelistTab3Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.archivelistArchiveList, UIEventType_ClickItem, function(obj, context)
    if self.ArchivelistArchiveListClickItem then
      self:ArchivelistArchiveListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.archivelistArchiveList, "GList.itemRenderer", function(comp, idx, obj)
    if self.ArchivelistArchiveListItemRenderer then
      self:ArchivelistArchiveListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.archivelistErrorFrameN1, UIEventType_Click, function(obj, context)
    if self.ArchivelistErrorFrameN1Click then
      self:ArchivelistErrorFrameN1Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.runGame, UIEventType_Click, function(obj, context)
    if self.RunGameClick then
      self:RunGameClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.CloseBtnClick then
      self:CloseBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.passwordIncheck, UIEventType_Click, function(obj, context)
    if self.PassWordEncryptCheck then
      self:PassWordEncryptCheck(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.errorRefresh, UIEventType_Click, function(obj, context)
    if self.ErrorRefresh then
      self:ErrorRefresh(obj, context)
    end
  end)
end

function RoomArchiveNewView:GetHandleNodes()
  self.widgets = {}
  self.widgets.archivelistTab1 = self.root:getChildByPath("archivelist.tab1")
  self.widgets.archivelistTab2 = self.root:getChildByPath("archivelist.tab2")
  self.widgets.archivelistTab3 = self.root:getChildByPath("archivelist.tab3")
  self.widgets.archivelistArchiveList = self.root:getChildByPath("archivelist.archiveList")
  self.widgets.archivelistErrorFrameN1 = self.root:getChildByPath("archivelist.errorFrame.n1")
  self.widgets.closeBtn = self.root:getChild("closeTouchObj")
  self.widgets.runGame = self.root:getChild("downloadBt")
  self.widgets.passwordIncheck = self.root:getChildByPath("roomChoice.passwordCheckBt.input.n1")
  self.widgets.errorRefresh = self.root:getChildByPath("archivelist.errorFrame.n1")
end
