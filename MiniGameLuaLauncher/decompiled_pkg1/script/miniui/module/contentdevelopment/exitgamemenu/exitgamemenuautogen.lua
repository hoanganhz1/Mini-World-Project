local ExitGameMenuAutoGen = Class("ExitGameMenuAutoGen", ClassList.MiniUICommonNodeClass)
local ExitGameMenuCtrl, ExitGameMenuModel, ExitGameMenuView = GetInst("MiniUIManager"):GetMVC("ExitGameMenuAutoGen")

function ExitGameMenuAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("ExitGameMenuAutoGen", {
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

function ExitGameMenuAutoGen:onShow()
  self.ctrl:Refresh()
end

function ExitGameMenuAutoGen:onHide()
  self.ctrl:Reset()
end

function ExitGameMenuAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function ExitGameMenuCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.morebtn, UIEventType_Click, function(obj, context)
    if self.MorebtnClick then
      self:MorebtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.video, UIEventType_Click, function(obj, context)
    if self.VideoClick then
      self:VideoClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.canera, UIEventType_Click, function(obj, context)
    if self.CaneraClick then
      self:CaneraClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.close, UIEventType_Click, function(obj, context)
    if self.CloseClick then
      self:CloseClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.focus, UIEventType_Click, function(obj, context)
    if self.FocusClick then
      self:FocusClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.support, UIEventType_Click, function(obj, context)
    if self.SupportClick then
      self:SupportClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.share, UIEventType_Click, function(obj, context)
    if self.ShareClick then
      self:ShareClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.nlike, UIEventType_Click, function(obj, context)
    if self.NlikeClick then
      self:NlikeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.like, UIEventType_Click, function(obj, context)
    if self.LikeClick then
      self:LikeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.reward, UIEventType_Click, function(obj, context)
    if self.RewardClick then
      self:RewardClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.setbtn, UIEventType_Click, function(obj, context)
    if self.SetbtnClick then
      self:SetbtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.exitbtn, UIEventType_Click, function(obj, context)
    if self.ExitbtnClick then
      self:ExitbtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.leftBlueBtn.contentBtn or self.view.widgets.leftBlueBtn, UIEventType_Click, function(obj, context)
    if self.LeftBlueBtnClick then
      self:LeftBlueBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.leftYellowBtn.contentBtn or self.view.widgets.leftYellowBtn, UIEventType_Click, function(obj, context)
    if self.LeftYellowBtnClick then
      self:LeftYellowBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.feedbtn, UIEventType_Click, function(obj, context)
    if self.FeedbtnClick then
      self:FeedbtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.reportbtn, UIEventType_Click, function(obj, context)
    if self.ReportbtnClick then
      self:ReportbtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n0NewLikeLike, UIEventType_Click, function(obj, context)
    if self.N0NewLikeLikeClick then
      self:N0NewLikeLikeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n0NewLikeNlike, UIEventType_Click, function(obj, context)
    if self.N0NewLikeNlikeClick then
      self:N0NewLikeNlikeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n0NewLikeReward, UIEventType_Click, function(obj, context)
    if self.N0NewLikeRewardClick then
      self:N0NewLikeRewardClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n0NewLikeShare, UIEventType_Click, function(obj, context)
    if self.N0NewLikeShareClick then
      self:N0NewLikeShareClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n0NewLikeSupport, UIEventType_Click, function(obj, context)
    if self.N0NewLikeSupportClick then
      self:N0NewLikeSupportClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.root, UIEventType_TouchBegin, function(obj, context)
    if self.TopClickPassMaskClick then
      self:TopClickPassMaskClick(obj, context)
    end
  end)
end

function ExitGameMenuView:GetHandleNodes()
  self.widgets = {}
  self.widgets.leftCameractrl = self.root:getChild("n0"):getController("m2_leftCameractrl")
  self.widgets.device = self.root:getChild("n0"):getController("m2_device")
  self.widgets.leftButtonctrl = self.root:getChild("n0"):getController("m2_leftButtonctrl")
  self.widgets.rightctrl = self.root:getChild("n0"):getController("m2_rightctrl")
  self.widgets.rightpos = self.root:getChild("n0"):getController("m2_rightpos")
  self.widgets.morebtn = self.root:getChildByPath("n0.m2_morebtn")
  self.widgets.n0N21MapPic = self.root:getChildByPath("n0.n21.m1_mapPic")
  self.widgets.video = self.root:getChildByPath("n0.m2_Video")
  self.widgets.canera = self.root:getChildByPath("n0.m2_Canera")
  self.widgets.close = self.root:getChildByPath("n0.m2_close")
  self.widgets.focusctrl = self.root:getChildByPath("n0.n25"):getController("m1_focusctrl")
  self.widgets.ico = self.root:getChildByPath("n0.n25.n1.m2_Ico")
  self.widgets.icoFrame = self.root:getChildByPath("n0.n25.n1.m2_IcoFrame")
  self.widgets.focus = self.root:getChildByPath("n0.n25.m2_focus")
  self.widgets.author = self.root:getChildByPath("n0.n25.m2_author")
  self.widgets.mapname = self.root:getChildByPath("n0.m2_Mapname")
  self.widgets.support = self.root:getChildByPath("n0.m2_support")
  self.widgets.share = self.root:getChildByPath("n0.m2_share")
  self.widgets.nlike = self.root:getChildByPath("n0.m2_nlike")
  self.widgets.like = self.root:getChildByPath("n0.m2_like")
  self.widgets.reward = self.root:getChildByPath("n0.m2_reward")
  self.widgets.setbtn = self.root:getChildByPath("n0.m2_setbtn")
  self.widgets.exitbtn = self.root:getChildByPath("n0.m2_exitbtn")
  self.widgets.uploadBtn = self.root:getChildByPath("n0.m2_uploadBtn")
  self.widgets.leftBlueBtn = self.root:getChildByPath("n0.m2_leftBlueBtn")
  self.widgets.leftBlueBtn.contentBtn = self.widgets.leftBlueBtn:getChild("contentBtn")
  self.widgets.leftBlueBtn.tipBtn = self.widgets.leftBlueBtn:getChild("tipBtn")
  self.widgets.leftBlueBtn.tipswctrl = self.widgets.leftBlueBtn:getController("tipsw")
  self.widgets.leftYellowBtn = self.root:getChildByPath("n0.m2_leftYellowBtn")
  self.widgets.leftYellowBtn.contentBtn = self.widgets.leftYellowBtn:getChild("contentBtn")
  self.widgets.leftYellowBtn.tipBtn = self.widgets.leftYellowBtn:getChild("tipBtn")
  self.widgets.leftYellowBtn.tipswctrl = self.widgets.leftYellowBtn:getController("tipsw")
  self.widgets.menutype = self.root:getChildByPath("n0.m2_menu"):getController("m1_menutype")
  self.widgets.feedbtn = self.root:getChildByPath("n0.m2_menu.m2_feedbtn")
  self.widgets.reportbtn = self.root:getChildByPath("n0.m2_menu.m2_reportbtn")
  self.widgets.menu = self.root:getChildByPath("n0.m2_menu")
  self.widgets.percent = self.root:getChildByPath("n0.m2_newLike.n2"):getController("m1_Percent")
  self.widgets.greentext = self.root:getChildByPath("n0.m2_newLike.n2.m2_greentext")
  self.widgets.thumbupCount = self.root:getChildByPath("n0.m2_newLike.n2.m2_thumbupCount")
  self.widgets.redtext = self.root:getChildByPath("n0.m2_newLike.n2.m2_redtext")
  self.widgets.orangetext = self.root:getChildByPath("n0.m2_newLike.n2.m2_orangetext")
  self.widgets.yellowtext = self.root:getChildByPath("n0.m2_newLike.n2.m2_yellowtext")
  self.widgets.n0NewLikeLike = self.root:getChildByPath("n0.m2_newLike.m1_like")
  self.widgets.n0NewLikeNlike = self.root:getChildByPath("n0.m2_newLike.m1_nlike")
  self.widgets.n0NewLikeReward = self.root:getChildByPath("n0.m2_newLike.m1_Reward")
  self.widgets.n0NewLikeShare = self.root:getChildByPath("n0.m2_newLike.m1_share")
  self.widgets.n0NewLikeSupport = self.root:getChildByPath("n0.m2_newLike.m1_Support")
  self.widgets.newLike = self.root:getChildByPath("n0.m2_newLike")
end
