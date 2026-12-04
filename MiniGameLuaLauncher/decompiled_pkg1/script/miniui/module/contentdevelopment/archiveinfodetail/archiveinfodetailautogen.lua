local ArchiveInfoDetailAutoGen = Class("ArchiveInfoDetailAutoGen", ClassList.MiniUICommonNodeClass)
local ArchiveInfoDetailCtrl, ArchiveInfoDetailModel, ArchiveInfoDetailView = GetInst("MiniUIManager"):GetMVC("ArchiveInfoDetailAutoGen")

function ArchiveInfoDetailAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("ArchiveInfoDetailAutoGen", {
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

function ArchiveInfoDetailAutoGen:onShow()
  self.ctrl:Refresh()
end

function ArchiveInfoDetailAutoGen:onHide()
  self.ctrl:Reset()
end

function ArchiveInfoDetailAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function ArchiveInfoDetailCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnFollow, UIEventType_Click, function(obj, context)
    if self.BtnFollowClick then
      self:BtnFollowClick(obj, context)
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
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.likeBtn, UIEventType_Click, function(obj, context)
    if self.LikeBtnClick then
      self:LikeBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.dislikeBtn, UIEventType_Click, function(obj, context)
    if self.DislikeBtnClick then
      self:DislikeBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.detailViewInteractRm2_ewardBtn, UIEventType_Click, function(obj, context)
    if self.DetailViewInteractRm2_ewardBtnClick then
      self:DetailViewInteractRm2_ewardBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.shareBtn, UIEventType_Click, function(obj, context)
    if self.ShareBtnClick then
      self:ShareBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.selfPlayBtn, UIEventType_Click, function(obj, context)
    if self.SelfPlayBtnClick then
      self:SelfPlayBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.linkOnlineBtn, UIEventType_Click, function(obj, context)
    if self.LinkOnlineBtnClick then
      self:LinkOnlineBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.quickJoinBtn, UIEventType_Click, function(obj, context)
    if self.QuickJoinBtnClick then
      self:QuickJoinBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.selfPlayBtn2, UIEventType_Click, function(obj, context)
    if self.SelfPlayBtn2Click then
      self:SelfPlayBtn2Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.downloadBtn2, UIEventType_Click, function(obj, context)
    if self.DownloadBtn2Click then
      self:DownloadBtn2Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.createRoomBtn, UIEventType_Click, function(obj, context)
    if self.CreateRoomBtnClick then
      self:CreateRoomBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnRefesh, UIEventType_Click, function(obj, context)
    if self.RefreshRoom then
      self:RefreshRoom(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.roomList, UIEventType_ClickItem, function(obj, context)
    if self.RoomListClickItem then
      self:RoomListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.roomList, "GList.itemRenderer", function(comp, idx, obj)
    if self.RoomListItemRenderer then
      self:RoomListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.returnBtn, UIEventType_Click, function(obj, context)
    if self.ReturnBtnClick then
      self:ReturnBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.detailBtn, UIEventType_Click, function(obj, context)
    if self.DetailBtnClick then
      self:DetailBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.roomBtn, UIEventType_Click, function(obj, context)
    if self.RoomBtnClick then
      self:RoomBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.rankBtn, UIEventType_Click, function(obj, context)
    if self.RankBtnClick then
      self:RankBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.rankList, "GList.itemRenderer", function(comp, idx, obj)
    if self.RankListItemRenderer then
      self:RankListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.rankList, UIEventType_ClickItem, function(obj, context)
    if self.OnClickRankItem then
      self:OnClickRankItem(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.rankSelf, UIEventType_Click, function(obj, context)
    if self.OnClickRankSelf then
      self:OnClickRankSelf(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.rankController, UIEventType_Changed, function(obj, context)
    self:OnRankListChanged(obj, context)
  end, true)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.avatarLoader, UIEventType_TouchBegin, function(obj, context)
    self:avatarLoaderTouchBegin(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.avatarLoader, UIEventType_TouchMove, function(obj, context)
    self:avatarLoaderTouchMove(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.avatarLoader, UIEventType_TouchEnd, function(obj, context)
    self:avatarLoaderTouchEnd(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.jumpBtn, UIEventType_Click, function(obj, context)
    if self.OnRankJump then
      self:OnRankJump(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.beginGame, UIEventType_Click, function(obj, context)
    if self.OnBeginGame then
      self:OnBeginGame(obj, context)
    end
    context:uncaptureTouch()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.expandTouchObj, UIEventType_Click, function(obj, context)
    if self.ExpandTouch then
      self:ExpandTouch(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.reportBtn, UIEventType_Click, function(obj, context)
    if self.ReportBtnClick then
      self:ReportBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.openCommentBtn, UIEventType_Click, function(obj, context)
    if self.OpenCommentBtnClick then
      self:OpenCommentBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeCommentBtn, UIEventType_Click, function(obj, context)
    if self.CloseCommentBtnClick then
      self:CloseCommentBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.mapTagsList, "GList.itemRenderer", function(comp, idx, obj)
    if self.MapTagsListRender then
      self:MapTagsListRender(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.headFrameBtn, UIEventType_Click, function(obj, context)
    if self.HeadFrameBtnClick then
      self:HeadFrameBtnClick(obj, context)
    end
  end)
end

function ArchiveInfoDetailView:GetHandleNodes()
  self.widgets = {}
  self.widgets.commentPart = self.root:getChildByPath("m2_detailView.m2_commentPart")
  self.widgets.headFrameBtn = self.root:getChildByPath("m2_detailView.author.headBkg")
  self.widgets.headFrame = self.root:getChildByPath("m2_detailView.author.headBkg.m2_headFrame")
  self.widgets.headIcon = self.root:getChildByPath("m2_detailView.author.headBkg.m2_headIcon")
  self.widgets.authorName = self.root:getChildByPath("m2_detailView.author.m2_authorName")
  self.widgets.authorMapNums = self.root:getChildByPath("m2_detailView.author.m2_authorMapNums")
  self.widgets.btnFollow = self.root:getChildByPath("m2_detailView.author.btnFollow")
  self.widgets.playedCount = self.root:getChildByPath("m2_detailView.playedCount")
  self.widgets.onlineCount = self.root:getChildByPath("m2_detailView.onlineCount")
  self.widgets.mapType = self.root:getChildByPath("m2_detailView.mapType")
  self.widgets.updateTime = self.root:getChildByPath("m2_detailView.updateTime")
  self.widgets.tagList = self.root:getChildByPath("m2_detailView.m2_tagList")
  self.widgets.percentIco = self.root:getChildByPath("m2_detailView.interact.m2_percentIco")
  self.widgets.iconLoader = self.root:getChildByPath("m2_detailView.interact.m2_percentIco.n25")
  self.widgets.percent = self.root:getChildByPath("m2_detailView.interact.m2_percentIco.m2_percent")
  self.widgets.percentText = self.root:getChildByPath("m2_detailView.interact.m2_percentIco.m2_percentText")
  self.widgets.lkeNum = self.root:getChildByPath("m2_detailView.interact.m2_lkeNum")
  self.widgets.likeBtn = self.root:getChildByPath("m2_detailView.interact.m2_likeBtn")
  self.widgets.dislikeBtn = self.root:getChildByPath("m2_detailView.interact.m2_dislikeBtn")
  self.widgets.shareWidget = self.root:getChildByPath("m2_detailView.interact.m2_shareBtn")
  self.widgets.shareBtn = self.root:getChildByPath("m2_detailView.interact.m2_shareBtn.button")
  self.widgets.selfPlayBtn = self.root:getChildByPath("m2_detailView.m2_selfPlayBtn")
  self.widgets.linkOnlineBtn = self.root:getChildByPath("m2_detailView.m2_linkOnlineBtn")
  self.widgets.selfPlayBtn2 = self.root:getChildByPath("m2_detailView.m2_selfPlayBtn2")
  self.widgets.downloadBtn2 = self.root:getChildByPath("m2_detailView.m2_downloadBtn2")
  self.widgets.detailView = self.root:getChild("m2_detailView")
  self.widgets.quickJoinBtn = self.root:getChildByPath("m2_roomView.m2_quickJoinBtn")
  self.widgets.createRoomBtn = self.root:getChildByPath("m2_roomView.m2_createRoomBtn")
  self.widgets.btnRefesh = self.root:getChildByPath("m2_roomView.btnRefesh")
  self.widgets.roomList = self.root:getChildByPath("m2_roomView.m2_roomList")
  self.widgets.roomView = self.root:getChild("m2_roomView")
  self.widgets.mapName = self.root:getChild("m2_mapName")
  self.widgets.edge_obj = self.root:getChild("edge_obj")
  self.widgets.mapTagsList = self.root:getChild("mapTagsList")
  self.widgets.returnBtn = self.root:getChild("m2_returnBtn")
  self.widgets.detailBtn = self.root:getChild("m2_detailBtn")
  self.widgets.roomBtn = self.root:getChild("m2_roomBtn")
  self.widgets.tabCtrl = self.root:getController("tabCtrl")
  self.widgets.rankBtn = self.root:getChild("m2_rankBtn")
  self.widgets.rankView = self.root:getChildByPath("m2_rankView")
  self.widgets.rankController = self.widgets.rankView:getController("c1")
  self.widgets.playerController = self.widgets.rankView:getController("c2")
  self.widgets.rankViewBg = self.root:getChildByPath("m2_rankView.bg")
  self.widgets.img_avatar = self.root:getChildByPath("m2_rankView.img_avatar")
  self.widgets.avatarLoader = self.root:getChildByPath("m2_rankView.loader_3D")
  self.widgets.rankList = self.root:getChildByPath("m2_rankView.m2_rankList")
  self.widgets.jumpBtn = self.root:getChildByPath("m2_rankView.m2_jumpBtn")
  self.widgets.rankSelf = self.root:getChildByPath("m2_rankView.m2_rankSelf")
  self.widgets.beginGame = self.root:getChildByPath("m2_rankView.m2_rankSelf.m2_beginGame")
  self.widgets.iconExpand = self.root:getChildByPath("expandObjs.m2_iconExpand")
  self.widgets.expandTouchObj = self.root:getChildByPath("expandObjs.m2_expandTouchObj")
  self.widgets.reportBtn = self.root:getChildByPath("expandObjs.m2_expandView.m2_ReportBtn")
  self.widgets.openCommentBtn = self.root:getChildByPath("expandObjs.m2_expandView.m2_OpenCommentBtn")
  self.widgets.closeCommentBtn = self.root:getChildByPath("expandObjs.m2_expandView.m2_CloseCommentBtn")
  self.widgets.expandView = self.root:getChildByPath("expandObjs.m2_expandView")
  self.widgets.expandwidget = self.root:getChild("expandObjs")
  self.widgets.commentSpace = self.root:getChildByPath("m2_detailView.m2_CommentSpace")
end
