local CreationCenterHomeAutoGen = Class("CreationCenterHomeAutoGen", ClassList.MiniUICommonNodeClass)
local CreationCenterHomeCtrl, CreationCenterHomeModel, CreationCenterHomeView = GetInst("MiniUIManager"):GetMVC("CreationCenterHomeAutoGen")

function CreationCenterHomeAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("CreationCenterHomeAutoGen", {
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

function CreationCenterHomeAutoGen:onShow()
  self.ctrl:Refresh()
end

function CreationCenterHomeAutoGen:onHide()
  self.ctrl:Reset()
end

function CreationCenterHomeAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function CreationCenterHomeCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.gotoNewTaskBtn, UIEventType_Click, function(obj, context)
    if self.GotoNewTaskBtnClick then
      self:GotoNewTaskBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.certifyCreatorBtn, UIEventType_Click, function(obj, context)
    if self.CertifyCreatorBtnClick then
      self:CertifyCreatorBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.getAwarldBtn, UIEventType_Click, function(obj, context)
    if self.GetAwarldBtnClick then
      self:GetAwarldBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.noticeList, UIEventType_ClickItem, function(obj, context)
    if self.NoticeListClickItem then
      self:NoticeListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.noticeList, "GList.itemRenderer", function(comp, idx, obj)
    if self.NoticeListItemRenderer then
      self:NoticeListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.bannerList, UIEventType_ClickItem, function(obj, context)
    if self.BannerListClickItem then
      self:BannerListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.bannerList, "GList.itemRenderer", function(comp, idx, obj)
    if self.BannerListItemRenderer then
      self:BannerListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.bnrBtnList, UIEventType_ClickItem, function(obj, context)
    if self.BnrBtnListClickItem then
      self:BnrBtnListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.bnrBtnList, "GList.itemRenderer", function(comp, idx, obj)
    if self.BnrBtnListItemRenderer then
      self:BnrBtnListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.bnrLeftBtn, UIEventType_Click, function(obj, context)
    if self.BnrLeftBtnClick then
      self:BnrLeftBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.bnrRgtBtn, UIEventType_Click, function(obj, context)
    if self.BnrRgtBtnClick then
      self:BnrRgtBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.inspLblList, UIEventType_ClickItem, function(obj, context)
    if self.InspLblListClickItem then
      self:InspLblListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.inspLblList, "GList.itemRenderer", function(comp, idx, obj)
    if self.InspLblListItemRenderer then
      self:InspLblListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.inspEvtList, UIEventType_ClickItem, function(obj, context)
    if self.InspEvtListClickItem then
      self:InspEvtListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.inspEvtList, "GList.itemRenderer", function(comp, idx, obj)
    if self.InspEvtListItemRenderer then
      self:InspEvtListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.inspGoCreateBtn, UIEventType_Click, function(obj, context)
    if self.InspGoCreateBtnClick then
      self:InspGoCreateBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.recentActList, UIEventType_ClickItem, function(obj, context)
    if self.RecentActListClickItem then
      self:RecentActListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.recentActList, "GList.itemRenderer", function(comp, idx, obj)
    if self.RecentActListItemRenderer then
      self:RecentActListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.goUploadBtn, UIEventType_Click, function(obj, context)
    if self.GoUploadBtnClick then
      self:GoUploadBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.moreWorksBtn, UIEventType_Click, function(obj, context)
    if self.MoreWorksBtnClick then
      self:MoreWorksBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.moreComtsBtn, UIEventType_Click, function(obj, context)
    if self.MoreComtsBtnClick then
      self:MoreComtsBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.commentList, UIEventType_ClickItem, function(obj, context)
    if self.CommentListClickItem then
      self:CommentListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.commentList, "GList.itemRenderer", function(comp, idx, obj)
    if self.CommentListItemRenderer then
      self:CommentListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.taskHelpBtn, UIEventType_Click, function(obj, context)
    if self.TaskHelpBtnClick then
      self:TaskHelpBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.moreTaskBtn, UIEventType_Click, function(obj, context)
    if self.MoreTaskBtnClick then
      self:MoreTaskBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.newTaskList, UIEventType_ClickItem, function(obj, context)
    if self.NewTaskListClickItem then
      self:NewTaskListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.newTaskList, "GList.itemRenderer", function(comp, idx, obj)
    if self.NewTaskListItemRenderer then
      self:NewTaskListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.creatorTaskList, UIEventType_ClickItem, function(obj, context)
    if self.CreatorTaskListClickItem then
      self:CreatorTaskListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.creatorTaskList, "GList.itemRenderer", function(comp, idx, obj)
    if self.CreatorTaskListItemRenderer then
      self:CreatorTaskListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.helpBtn, UIEventType_Click, function(obj, context)
    if self.HelpBtnClick then
      self:HelpBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.hideHelpBtn, UIEventType_Click, function(obj, context)
    if self.HideHelpBtnClick then
      self:HideHelpBtnClick(obj, context)
    end
  end)
end

function CreationCenterHomeView:GetHandleNodes()
  self.widgets = {}
  self.widgets.headIcon = self.root:getChildByPath("user_panel.m2_headIcon")
  self.widgets.headBord = self.root:getChildByPath("user_panel.m2_headBord")
  self.widgets.userName = self.root:getChildByPath("user_panel.m2_userName")
  self.widgets.funsNum = self.root:getChildByPath("user_panel.m2_funsNum")
  self.widgets.certifyController = self.root:getChildByPath("user_panel.creatorPanel"):getController("m2_certifyController")
  self.widgets.dvpAwardCtrl = self.root:getChildByPath("user_panel.creatorPanel"):getController("m2_dvpAwardCtrl")
  self.widgets.gotoNewTaskBtn = self.root:getChildByPath("user_panel.creatorPanel.m2_gotoNewTaskBtn")
  self.widgets.certifyCreatorBtn = self.root:getChildByPath("user_panel.creatorPanel.m2_certifyCreatorBtn")
  self.widgets.getAwarldBtn = self.root:getChildByPath("user_panel.creatorPanel.m2_getAwarldBtn")
  self.widgets.creatorLvlLbl = self.root:getChildByPath("user_panel.creatorPanel.m2_creatorLvlLbl")
  self.widgets.creatorDayLbl = self.root:getChildByPath("user_panel.creatorPanel.m2_creatorDayLbl")
  self.widgets.creatorBar = self.root:getChildByPath("user_panel.creatorPanel.m2_creatorBar")
  self.widgets.creatorBarLbl = self.root:getChildByPath("user_panel.creatorPanel.m2_creatorBarLbl")
  self.widgets.noticeController = self.root:getChildByPath("user_panel.noticePanel"):getController("m2_noticeController")
  self.widgets.rollController = self.root:getChildByPath("user_panel.noticePanel"):getController("m2_rollController")
  self.widgets.noticeList = self.root:getChildByPath("user_panel.noticePanel.m2_noticeList")
  self.widgets.bnrCtrl = self.root:getChild("banner_panel"):getController("m2_bnrCtrl")
  self.widgets.bannerList = self.root:getChildByPath("banner_panel.m2_bannerList")
  self.widgets.bnrBtnList = self.root:getChildByPath("banner_panel.m2_bnrBtnList")
  self.widgets.bnrLeftBtn = self.root:getChildByPath("banner_panel.m2_bnrLeftBtn")
  self.widgets.bnrRgtBtn = self.root:getChildByPath("banner_panel.m2_bnrRgtBtn")
  self.widgets.inspLblList = self.root:getChildByPath("inspiration_panel.m2_inspLblList")
  self.widgets.inspEvtList = self.root:getChildByPath("inspiration_panel.m2_inspEvtList")
  self.widgets.inspGoCreateBtn = self.root:getChildByPath("inspiration_panel.m2_inspGoCreateBtn")
  self.widgets.recentActList = self.root:getChildByPath("activity_panel.m2_recentActList")
  self.widgets.workController = self.root:getChild("works_panel"):getController("m2_workController")
  self.widgets.goUploadBtn = self.root:getChildByPath("works_panel.m2_goUploadBtn")
  self.widgets.moreWorksBtn = self.root:getChildByPath("works_panel.m2_moreWorksBtn")
  self.widgets.newWorkItem = self.root:getChildByPath("works_panel.m2_newWorkItem")
  self.widgets.commentCtrl = self.root:getChild("comment_panel"):getController("m2_commentCtrl")
  self.widgets.moreComtsBtn = self.root:getChildByPath("comment_panel.m2_moreComtsBtn")
  self.widgets.commentList = self.root:getChildByPath("comment_panel.m2_commentList")
  self.widgets.taskController = self.root:getChildByPath("append.task_panel"):getController("m2_taskController")
  self.widgets.taskHelpBtn = self.root:getChildByPath("append.task_panel.m2_taskHelpBtn")
  self.widgets.moreTaskBtn = self.root:getChildByPath("append.task_panel.m2_moreTaskBtn")
  self.widgets.newTaskList = self.root:getChildByPath("append.task_panel.m2_newTaskList")
  self.widgets.creatorTaskList = self.root:getChildByPath("append.task_panel.m2_creatorTaskList")
  self.widgets.helpBtn = self.root:getChildByPath("append.rank_panel.m2_helpBtn")
  self.widgets.hideHelpBtn = self.root:getChildByPath("append.rank_panel.m2_hideHelpBtn")
  self.widgets.tipLayer = self.root:getChildByPath("append.rank_panel.m2_tipLayer")
end
