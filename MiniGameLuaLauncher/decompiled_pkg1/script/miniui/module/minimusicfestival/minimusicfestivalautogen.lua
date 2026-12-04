local MiNiMusicFestivalAutoGen = Class("MiNiMusicFestivalAutoGen", ClassList.MiniUICommonNodeClass)
local MiNiMusicFestivalCtrl, MiNiMusicFestivalModel, MiNiMusicFestivalView = GetInst("MiniUIManager"):GetMVC("MiNiMusicFestivalAutoGen")

function MiNiMusicFestivalAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("MiNiMusicFestivalAutoGen", {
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

function MiNiMusicFestivalAutoGen:onShow()
  self.ctrl:Refresh()
end

function MiNiMusicFestivalAutoGen:onHide()
  self.ctrl:Reset()
end

function MiNiMusicFestivalAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function MiNiMusicFestivalCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mUSICRootN3, UIEventType_ClickItem, function(obj, context)
    if self.MUSICRootN3ClickItem then
      self:MUSICRootN3ClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.mUSICRootN3, "GList.itemRenderer", function(comp, idx, obj)
    if self.MUSICRootN3ItemRenderer then
      self:MUSICRootN3ItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.shopList, UIEventType_ClickItem, function(obj, context)
    if self.ShopListClickItem then
      self:ShopListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.shopList, "GList.itemRenderer", function(comp, idx, obj)
    if self.ShopListItemRenderer then
      self:ShopListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.shopRootN13, UIEventType_Click, function(obj, context)
    if self.ShopRootN13Click then
      self:ShopRootN13Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.shopRootN14, UIEventType_Click, function(obj, context)
    if self.ShopRootN14Click then
      self:ShopRootN14Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.aiQiYiRootM2_ApQiYiCloseRootN7, UIEventType_Click, function(obj, context)
    if self.AiQiYiRootM2_ApQiYiCloseRootN7Click then
      self:AiQiYiRootM2_ApQiYiCloseRootN7Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.aiqiyiMissionList, UIEventType_ClickItem, function(obj, context)
    if self.AiqiyiMissionListClickItem then
      self:AiqiyiMissionListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.aiqiyiMissionList, "GList.itemRenderer", function(comp, idx, obj)
    if self.AiqiyiMissionListItemRenderer then
      self:AiqiyiMissionListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnJoinAiQiYI, UIEventType_Click, function(obj, context)
    if self.BtnJoinAiQiYIClick then
      self:BtnJoinAiQiYIClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnAppointment, UIEventType_Click, function(obj, context)
    if self.BtnAppointmentClick then
      self:BtnAppointmentClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mengYuanRootM2_appointmentRootN6, UIEventType_Click, function(obj, context)
    if self.MengYuanRootM2_appointmentRootN6Click then
      self:MengYuanRootM2_appointmentRootN6Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnGetAppointPrize, UIEventType_Click, function(obj, context)
    if self.BtnGetAppointPrizeClick then
      self:BtnGetAppointPrizeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.xumengyuanMissionList, UIEventType_ClickItem, function(obj, context)
    if self.XumengyuanMissionListClickItem then
      self:XumengyuanMissionListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.xumengyuanMissionList, "GList.itemRenderer", function(comp, idx, obj)
    if self.XumengyuanMissionListItemRenderer then
      self:XumengyuanMissionListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mengYuanRootM2_mengyuanOpenRootBtnJoinGrey, UIEventType_Click, function(obj, context)
    if self.MengYuanRootM2_mengyuanOpenRootBtnJoinGreyClick then
      self:MengYuanRootM2_mengyuanOpenRootBtnJoinGreyClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnJoinXuemgnYuan1, UIEventType_Click, function(obj, context)
    if self.BtnJoinXuemgnYuan1Click then
      self:BtnJoinXuemgnYuan1Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnMusicMapTaskGoto, UIEventType_Click, function(obj, context)
    if self.BtnMusicMapTaskGotoClick then
      self:BtnMusicMapTaskGotoClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnMusicMapTaskGet, UIEventType_Click, function(obj, context)
    if self.BtnMusicMapTaskGetClick then
      self:BtnMusicMapTaskGetClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.musicMapRootN13, UIEventType_Click, function(obj, context)
    if self.MusicMapRootN13Click then
      self:MusicMapRootN13Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnMusicMapGoto, UIEventType_Click, function(obj, context)
    if self.BtnMusicMapGotoClick then
      self:BtnMusicMapGotoClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.musicMapRootN15, UIEventType_Click, function(obj, context)
    if self.MusicMapRootN15Click then
      self:MusicMapRootN15Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n0, UIEventType_ClickItem, function(obj, context)
    if self.N0ClickItem then
      self:N0ClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.n0, "GList.itemRenderer", function(comp, idx, obj)
    if self.N0ItemRenderer then
      self:N0ItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n1, UIEventType_Click, function(obj, context)
    if self.N1Click then
      self:N1Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnTutorialReceive, UIEventType_Click, function(obj, context)
    if self.BtnTutorialReceiveClick then
      self:BtnTutorialReceiveClick(obj, context)
    end
  end)
end

function MiNiMusicFestivalView:GetHandleNodes()
  self.widgets = {}
  self.widgets.bg_musicfestival_01 = self.root:getChildByPath("m1_MUSICRoot.m2_bg_musicfestival_01")
  self.widgets.bg_musicfestival_02 = self.root:getChildByPath("m1_MUSICRoot.m2_bg_musicfestival_02")
  self.widgets.img_lingying = self.root:getChildByPath("m1_MUSICRoot.m2_img_lingying")
  self.widgets.img_musicfestival_title = self.root:getChildByPath("m1_MUSICRoot.m2_img_musicfestival_title")
  self.widgets.mUSICRootN3 = self.root:getChildByPath("m1_MUSICRoot.n3")
  self.widgets.mUSICRoot = self.root:getChild("m1_MUSICRoot")
  self.widgets.bg_musicfestival_04 = self.root:getChildByPath("m1_ShopRoot.m2_bg_musicfestival_04")
  self.widgets.img_table = self.root:getChildByPath("m1_ShopRoot.m2_img_table")
  self.widgets.shopList = self.root:getChildByPath("m1_ShopRoot.m2_ShopList")
  self.widgets.modelview = self.root:getChildByPath("m1_ShopRoot.m2_modelview")
  self.widgets.shopRootN13 = self.root:getChildByPath("m1_ShopRoot.n13")
  self.widgets.shopRootN14 = self.root:getChildByPath("m1_ShopRoot.n14")
  self.widgets.shopRoot = self.root:getChild("m1_ShopRoot")
  self.widgets.bg_hxl_unopened01 = self.root:getChildByPath("m1_AiQiYiRoot.m2_ApQiYiCloseRoot.m2_bg_hxl_unopened01")
  self.widgets.aiQiYiRootM2_ApQiYiCloseRootN7 = self.root:getChildByPath("m1_AiQiYiRoot.m2_ApQiYiCloseRoot.n7")
  self.widgets.apQiYiCloseRoot = self.root:getChildByPath("m1_AiQiYiRoot.m2_ApQiYiCloseRoot")
  self.widgets.bg_musicfestival_hxl = self.root:getChildByPath("m1_AiQiYiRoot.m2_AiqiyiOpenRoot.m2_bg_musicfestival_hxl")
  self.widgets.bg_musicfestival_hxlboard = self.root:getChildByPath("m1_AiQiYiRoot.m2_AiqiyiOpenRoot.m2_bg_musicfestival_hxlboard")
  self.widgets.img_hxl_titel = self.root:getChildByPath("m1_AiQiYiRoot.m2_AiqiyiOpenRoot.m2_img_hxl_titel")
  self.widgets.aiqiyiMissionList = self.root:getChildByPath("m1_AiQiYiRoot.m2_AiqiyiOpenRoot.m2_aiqiyiMissionList")
  self.widgets.btnJoinAiQiYI = self.root:getChildByPath("m1_AiQiYiRoot.m2_AiqiyiOpenRoot.m2_btnJoinAiQiYI")
  self.widgets.aiqiyiOpenRoot = self.root:getChildByPath("m1_AiQiYiRoot.m2_AiqiyiOpenRoot")
  self.widgets.aiQiYiRoot = self.root:getChild("m1_AiQiYiRoot")
  self.widgets.bg_xumengyuan01 = self.root:getChildByPath("m1_MengYuanRoot.m2_appointmentRoot.m2_bg_xumengyuan01")
  self.widgets.bg_xumengyuan02 = self.root:getChildByPath("m1_MengYuanRoot.m2_appointmentRoot.m2_bg_xumengyuan02")
  self.widgets.bg_xumengyuan03 = self.root:getChildByPath("m1_MengYuanRoot.m2_appointmentRoot.m2_bg_xumengyuan03")
  self.widgets.img_xumengyuan_title01 = self.root:getChildByPath("m1_MengYuanRoot.m2_appointmentRoot.m2_img_xumengyuan_title01")
  self.widgets.btnAppointment = self.root:getChildByPath("m1_MengYuanRoot.m2_appointmentRoot.m2_btnAppointment")
  self.widgets.mengYuanRootM2_appointmentRootN6 = self.root:getChildByPath("m1_MengYuanRoot.m2_appointmentRoot.n6")
  self.widgets.btnGetAppointPrize = self.root:getChildByPath("m1_MengYuanRoot.m2_appointmentRoot.m2_btnGetAppointPrize")
  self.widgets.appointmentRoot = self.root:getChildByPath("m1_MengYuanRoot.m2_appointmentRoot")
  self.widgets.bg_xumengyuan04 = self.root:getChildByPath("m1_MengYuanRoot.m2_mengyuanOpenRoot.m2_bg_xumengyuan04")
  self.widgets.img_xumengyuan = self.root:getChildByPath("m1_MengYuanRoot.m2_mengyuanOpenRoot.m2_img_xumengyuan")
  self.widgets.xumengyuanMissionList = self.root:getChildByPath("m1_MengYuanRoot.m2_mengyuanOpenRoot.m2_xumengyuanMissionList")
  self.widgets.countDownDesc = self.root:getChildByPath("m1_MengYuanRoot.m2_mengyuanOpenRoot.m2_countDownDesc")
  self.widgets.cntText = self.root:getChildByPath("m1_MengYuanRoot.m2_mengyuanOpenRoot.m2_cntText")
  self.widgets.mengYuanRootM2_mengyuanOpenRootBtnJoinGrey = self.root:getChildByPath("m1_MengYuanRoot.m2_mengyuanOpenRoot.btnJoinGrey")
  self.widgets.img_xumengyuan_title02 = self.root:getChildByPath("m1_MengYuanRoot.m2_mengyuanOpenRoot.m2_img_xumengyuan_title02")
  self.widgets.btnJoinXuemgnYuan1 = self.root:getChildByPath("m1_MengYuanRoot.m2_mengyuanOpenRoot.m2_btnJoinXuemgnYuan1")
  self.widgets.mengyuanOpenRoot = self.root:getChildByPath("m1_MengYuanRoot.m2_mengyuanOpenRoot")
  self.widgets.mengYuanRoot = self.root:getChild("m1_MengYuanRoot")
  self.widgets.bg_musicfestival_05 = self.root:getChildByPath("m1_MusicMapRoot.m2_bg_musicfestival_05")
  self.widgets.img_music = self.root:getChildByPath("m1_MusicMapRoot.m2_img_music")
  self.widgets.img_musicfestival_title02 = self.root:getChildByPath("m1_MusicMapRoot.m2_img_musicfestival_title02")
  self.widgets.musicMaptaskName = self.root:getChildByPath("m1_MusicMapRoot.m2_musicMaptaskName")
  self.widgets.musicMapItemNum = self.root:getChildByPath("m1_MusicMapRoot.m2_musicMapItemNum")
  self.widgets.btnMusicMapTaskGoto = self.root:getChildByPath("m1_MusicMapRoot.m2_btnMusicMapTaskGoto")
  self.widgets.btnMusicMapTaskGet = self.root:getChildByPath("m1_MusicMapRoot.m2_btnMusicMapTaskGet")
  self.widgets.musicMapRootN13 = self.root:getChildByPath("m1_MusicMapRoot.n13")
  self.widgets.btnMusicMapGoto = self.root:getChildByPath("m1_MusicMapRoot.m2_btnMusicMapGoto")
  self.widgets.musicMapRootN15 = self.root:getChildByPath("m1_MusicMapRoot.n15")
  self.widgets.musicMapRoot = self.root:getChild("m1_MusicMapRoot")
  self.widgets.n0 = self.root:getChild("n0")
  self.widgets.n1 = self.root:getChild("n1")
  self.widgets.itemNum = self.root:getChild("m1_ItemNum")
  self.widgets.btnTutorialReceive = self.root:getChildByPath("m1_tutorialRoot.m2_BtnTutorialReceive")
  self.widgets.tutorialRoot = self.root:getChild("m1_tutorialRoot")
end
