local WorksDetailAutoGen = Class("WorksDetailAutoGen", ClassList.MiniUICommonNodeClass)
local WorksDetailCtrl, WorksDetailModel, WorksDetailView = GetInst("MiniUIManager"):GetMVC("WorksDetailAutoGen")

function WorksDetailAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("WorksDetailAutoGen", {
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

function WorksDetailAutoGen:onShow()
  self.ctrl:Refresh()
end

function WorksDetailAutoGen:onHide()
  self.ctrl:Reset()
end

function WorksDetailAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function WorksDetailCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mapNameBtn, UIEventType_Click, function(obj, context)
    if self.MapNameBtnClick then
      self:MapNameBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.shareBtn, UIEventType_Click, function(obj, context)
    if self.ShareBtnClick then
      self:ShareBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.CloseBtnClick then
      self:CloseBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.tagList, UIEventType_ClickItem, function(obj, context)
    if self.TagListClickItem then
      self:TagListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.tagList, "GList.itemRenderer", function(comp, idx, obj)
    if self.TagListItemRenderer then
      self:TagListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.moreDataBtn, UIEventType_Click, function(obj, context)
    if self.MoreDataBtnClick then
      self:MoreDataBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.selfRoomBtn, UIEventType_Click, function(obj, context)
    if self.SelfRoomBtnClick then
      self:SelfRoomBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.appealBtn, UIEventType_Click, function(obj, context)
    if self.AppealBtnClick then
      self:AppealBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.backupBtn, UIEventType_Click, function(obj, context)
    if self.BackupBtnClick then
      self:BackupBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.unshelveBtn, UIEventType_Click, function(obj, context)
    if self.UnshelveBtnClick then
      self:UnshelveBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.deleteBtn, UIEventType_Click, function(obj, context)
    if self.DeleteBtnClick then
      self:DeleteBtnClick(obj, context)
    end
  end)
end

function WorksDetailView:GetHandleNodes()
  self.widgets = {}
  self.widgets.tagNumCtrl = self.root:getController("m2_tagNumCtrl")
  self.widgets.mapNameBtn = self.root:getChild("m2_mapNameBtn")
  self.widgets.createTime = self.root:getChild("m2_createTime")
  self.widgets.shareBtn = self.root:getChild("m2_shareBtn")
  self.widgets.closeBtn = self.root:getChild("m2_closeBtn")
  self.widgets.tagList = self.root:getChild("m2_tagList")
  self.widgets.playCount = self.root:getChild("m2_playCount")
  self.widgets.likeNum = self.root:getChild("m2_likeNum")
  self.widgets.dislikeNum = self.root:getChild("m2_dislikeNum")
  self.widgets.collectNum = self.root:getChild("m2_collectNum")
  self.widgets.rewardNum = self.root:getChild("m2_rewardNum")
  self.widgets.shareNum = self.root:getChild("m2_shareNum")
  self.widgets.moreDataBtn = self.root:getChild("m2_moreDataBtn")
  self.widgets.selfRoomBtn = self.root:getChild("m2_selfRoomBtn")
  self.widgets.appealBtn = self.root:getChild("m2_appealBtn")
  self.widgets.backupBtn = self.root:getChild("m2_backupBtn")
  self.widgets.unshelveBtn = self.root:getChild("m2_unshelveBtn")
  self.widgets.deleteBtn = self.root:getChild("m2_deleteBtn")
end
