local CommonCompetitionAutoGen = Class("CommonCompetitionAutoGen", ClassList.MiniUICommonNodeClass)
local CommonCompetitionCtrl, CommonCompetitionModel, CommonCompetitionView = GetInst("MiniUIManager"):GetMVC("CommonCompetitionAutoGen")

function CommonCompetitionAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("CommonCompetitionAutoGen", {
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

function CommonCompetitionAutoGen:onShow()
  print("logSocialHall CommonCompetitionAutoGen onShow", gDebugTraceback())
  self.ctrl:Refresh()
end

function CommonCompetitionAutoGen:onHide()
  print("logSocialHall CommonCompetitionAutoGen onHide")
  self.ctrl:Reset()
end

function CommonCompetitionAutoGen:onRemove()
  print("logSocialHall CommonCompetitionAutoGen onRemove", gDebugTraceback())
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function CommonCompetitionCtrl:RegisterUIEvents()
  print("*****************")
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.img_dialogMask, UIEventType_Click, function(obj, context)
    if self.Img_DialogMaskClick then
      self:Img_DialogMaskClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close_pvp, UIEventType_Click, function(obj, context)
    if self.Btn_ClosePvpUI then
      self:Btn_ClosePvpUI(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.Map1_comp1_map_enter, UIEventType_Click, function(obj, context)
    if self.Btn_startGame then
      self:Btn_startGame(obj, context, 1, 1)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.Map2_comp1_map_enter, UIEventType_Click, function(obj, context)
    if self.Btn_startGame then
      self:Btn_startGame(obj, context, 1, 1)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.Map2_comp2_map_enter, UIEventType_Click, function(obj, context)
    if self.Btn_startGame then
      self:Btn_startGame(obj, context, 1, 2)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.Map3_comp1_map_enter, UIEventType_Click, function(obj, context)
    if self.Btn_startGame then
      self:Btn_startGame(obj, context, 1, 1)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.Map3_comp2_map_enter, UIEventType_Click, function(obj, context)
    if self.Btn_startGame then
      self:Btn_startGame(obj, context, 1, 2)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.Map3_comp3_map_enter, UIEventType_Click, function(obj, context)
    if self.Btn_startGame then
      self:Btn_startGame(obj, context, 1, 3)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.Map1_comp1_map_click, UIEventType_Click, function(obj, context)
    if self.Btn_startGame then
      self:Btn_startGame(obj, context, 2, 1)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.Map2_comp1_map_click, UIEventType_Click, function(obj, context)
    if self.Btn_startGame then
      self:Btn_startGame(obj, context, 2, 1)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.Map2_comp2_map_click, UIEventType_Click, function(obj, context)
    if self.Btn_startGame then
      self:Btn_startGame(obj, context, 2, 2)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.Map3_comp1_map_click, UIEventType_Click, function(obj, context)
    if self.Btn_startGame then
      self:Btn_startGame(obj, context, 2, 1)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.Map3_comp2_map_click, UIEventType_Click, function(obj, context)
    if self.Btn_startGame then
      self:Btn_startGame(obj, context, 2, 2)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.Map3_comp3_map_click, UIEventType_Click, function(obj, context)
    if self.Btn_startGame then
      self:Btn_startGame(obj, context, 2, 3)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_intro, UIEventType_Click, function(obj, context)
    if self.Pvp_Control_Jump then
      self:Pvp_Control_Jump(obj, context, 1)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.pvpIntro_btnConfirm, UIEventType_Click, function(obj, context)
    if self.Pvp_Control_Jump then
      self:Pvp_Control_Jump(obj, context, 0)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_competitionShop, UIEventType_Click, function(obj, context)
    if self.Btn_ShowShop then
      self:Btn_ShowShop(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_competitionRank, UIEventType_Click, function(obj, context)
    if self.Btn_JumpToRank then
      self:Btn_JumpToRank(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_dailylogin, UIEventType_Click, function(obj, context)
    if self.Btn_JumpToDailyLogin then
      self:Btn_JumpToDailyLogin(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_sharereward, UIEventType_Click, function(obj, context)
    if self.Btn_JumpToShareReward then
      self:Btn_JumpToShareReward(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_show_adPanel, UIEventType_Click, function(obj, context)
    if self.ad_Control_Jump then
      self:ad_Control_Jump(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_playAd, UIEventType_Click, function(obj, context)
    if self.beginPlay_Ad then
      self:beginPlay_Ad(obj, context)
    end
  end)
end

function CommonCompetitionView:GetHandleNodes()
  self.widgets = {}
  self.widgets.main_bgTexture = self.root:getChild("loader_pvp_bg")
  self.widgets.img_mainAvater = self.root:getChild("loader_pvp_avatar")
  self.widgets.top_title = self.root:getChild("title_info05")
  self.widgets.top_actTimeDesc = self.root:getChild("title_info06")
  self.widgets.btn_intro = self.root:getChild("btn_intro")
  self.widgets.btn_close_pvp = self.root:getChild("btn_close_pvp")
  self.widgets.txt_dailyLimit = tolua.cast(self.root:getChild("limit_txt"), "miniui.GTextField")
  self.widgets.totalCoin = self.root:getChild("total_coin")
  self.widgets.adCoin = self.root:getChild("ad_coin")
  self.widgets.btn_show_adPanel = self.root:getChild("btn_ad_comp")
  self.widgets.btn_playAd = self.root:getChild("btn_play")
  self.widgets.Map1_comp1_load_card = self.root:getChild("Map1_load_card")
  self.widgets.Map1_comp1_map_click = self.root:getChild("Map1_map_click")
  self.widgets.Map1_comp1_map_title = self.root:getChild("Map1_map_title")
  self.widgets.Map1_comp1_map_enter = self.root:getChild("Map1_map_enter")
  self.widgets.Map2_comp1_load_card = self.root:getChild("Map2_comp1_load_card")
  self.widgets.Map2_comp1_map_click = self.root:getChild("Map2_comp1_map_click")
  self.widgets.Map2_comp1_map_title = self.root:getChild("Map2_comp1_map_title")
  self.widgets.Map2_comp1_map_enter = self.root:getChild("Map2_comp1_map_enter")
  self.widgets.Map2_comp2_load_card = self.root:getChild("Map2_comp2_load_card")
  self.widgets.Map2_comp2_map_click = self.root:getChild("Map2_comp2_map_click")
  self.widgets.Map2_comp2_map_title = self.root:getChild("Map2_comp2_map_title")
  self.widgets.Map2_comp2_map_enter = self.root:getChild("Map2_comp2_map_enter")
  self.widgets.Map3_comp1_load_card = self.root:getChild("Map3_comp1_load_card")
  self.widgets.Map3_comp1_map_click = self.root:getChild("Map3_comp1_map_click")
  self.widgets.Map3_comp1_map_title = self.root:getChild("Map3_comp1_map_title")
  self.widgets.Map3_comp1_map_enter = self.root:getChild("Map3_comp1_map_enter")
  self.widgets.Map3_comp2_load_card = self.root:getChild("Map3_comp2_load_card")
  self.widgets.Map3_comp2_map_click = self.root:getChild("Map3_comp2_map_click")
  self.widgets.Map3_comp2_map_title = self.root:getChild("Map3_comp2_map_title")
  self.widgets.Map3_comp2_map_enter = self.root:getChild("Map3_comp2_map_enter")
  self.widgets.Map3_comp3_load_card = self.root:getChild("Map3_comp3_load_card")
  self.widgets.Map3_comp3_map_click = self.root:getChild("Map3_comp3_map_click")
  self.widgets.Map3_comp3_map_title = self.root:getChild("Map3_comp3_map_title")
  self.widgets.Map3_comp3_map_enter = self.root:getChild("Map3_comp3_map_enter")
  self.widgets.btn_competitionRank = self.root:getChild("btn_rank")
  self.widgets.btn_competitionShop = self.root:getChild("btn_shop")
  self.widgets.btn_dailylogin = self.root:getChild("btn_dailylogin")
  self.widgets.btn_sharereward = self.root:getChild("btn_sharereward")
  self.widgets.sharerewardStateImg = self.root:getChild("n234")
  self.widgets.sharerewardStateImgCup = self.root:getChild("n235")
  self.widgets.txt_remainTime = self.root:getChild("title_time")
  self.widgets.remainTime_group = self.root:getChild("remainTime_panel")
  self.widgets.group_competitionRank = self.root:getChild("rank_panel")
  self.widgets.group_competitionShare = self.root:getChild("share_panel")
  self.widgets.pvpIntro_contentComp = self.root:getChild("pvp_intro_content")
  self.widgets.pvpIntro_contentValue = tolua.cast(self.widgets.pvpIntro_contentComp:getChild("desc"), "miniui.GTextField")
  self.widgets.pvpIntro_btnConfirm = self.root:getChild("pvp_intro_btnConfirm")
  self.widgets.img_dialogMask = self.root:getChild("img_mask")
  self.widgets.ctrl_mainUI = self.root:getController("c1")
  self.widgets.ctrl_adUI = self.root:getController("c2")
  self.widgets.ctrl_enterMap = self.root:getController("c3")
end
