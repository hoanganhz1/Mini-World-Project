local CommonCompetitionRankAutoGen = Class("CommonCompetitionRankAutoGen", ClassList.MiniUICommonNodeClass)
local CommonCompetitionRankCtrl, commonCompetitionRankModel, CommonCompetitionRankView = GetInst("MiniUIManager"):GetMVC("CommonCompetitionRankAutoGen")

function CommonCompetitionRankAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("CommonCompetitionRankAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:setIncomingParam(param)
  end
  self.firstInit = 0
end

function CommonCompetitionRankAutoGen:onShow()
  self.ctrl:Refresh()
end

function CommonCompetitionRankAutoGen:onHide()
  self.ctrl:Reset()
end

function CommonCompetitionRankAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function CommonCompetitionRankCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_CloseRankUI then
      self:Btn_CloseRankUI(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_intro, UIEventType_Click, function(obj, context)
    if self.rank_Control_Jump then
      self:rank_Control_Jump(obj, context, 1)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.rankIntro_btnConfirm, UIEventType_Click, function(obj, context)
    if self.rank_Control_Jump then
      self:rank_Control_Jump(obj, context, 0)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.rankIntro_mask, UIEventType_Click, function(obj, context)
    if self.rank_Control_Jump then
      self:rank_Control_Jump(obj, context, 0)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.listView_rank, "GList.itemRenderer", function(comp, idx, obj)
    if self.Rank_ListViewItemRenderer then
      self:Rank_ListViewItemRenderer(comp, idx, obj)
    end
  end)
  self.view.widgets.listView_rank.itemProvider = cc.handler(self, self.Rank_ListViewItemResource)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.rewardGroup_listReward, "GList.itemRenderer", function(comp, idx, obj)
    if self.RewardGroup_ListRewardItemRenderer then
      self:RewardGroup_ListRewardItemRenderer(comp, idx, obj)
    end
  end)
  self.view.widgets.rewardGroup_listReward.itemProvider = cc.handler(self, self.RewardGroup_ListRewardItemResource)
end

function CommonCompetitionRankView:GetHandleNodes()
  self.widgets = {}
  self.widgets.main_bgTexture = self.root:getChild("bg_rank")
  self.widgets.btn_intro = self.root:getChild("btn_intro")
  self.widgets.txt_rankTitle = self.root:getChild("title_bigtitle")
  self.widgets.txt_rankDesc = self.root:getChild("title_explain")
  self.widgets.btn_close = self.root:getChild("btn_close_rank")
  self.widgets.txt_totalCoins = self.root:getChild("total_coin")
  self.widgets.btn_show_adPanel = self.root:getChild("btn_ad_comp")
  self.widgets.txt_dailyLimit = tolua.cast(self.root:getChild("limit_txt"), "miniui.GTextField")
  self.widgets.topComp_rankTitle = self.root:getChild("title_info01")
  self.widgets.topComp_nameTitle = self.root:getChild("title_info02")
  self.widgets.topComp_uinTitle = self.root:getChild("title_info03")
  self.widgets.topComp_scoreTitle = self.root:getChild("title_info04")
  self.widgets.topComp_totalCntTitle = self.root:getChild("title_info05")
  self.widgets.topComp_totalDetailTitle = self.root:getChild("title_info06")
  self.widgets.topComp_lastGameTimeTitle = self.root:getChild("title_info07")
  self.widgets.listView_rank = self.root:getChild("list_ranking")
  self.widgets.rewardGroup_listReward = self.root:getChild("list_reward")
  self.widgets.rewardGroup_title = self.root:getChild("title_reward")
  self.widgets.ownPanel = self.root:getChild("info_myself")
  self.widgets.ownPanel_rank = self.widgets.ownPanel:getChild("title_ranking")
  self.widgets.ownPanel_name = self.widgets.ownPanel:getChild("title_name")
  self.widgets.ownPanel_uin = self.widgets.ownPanel:getChild("title_ID")
  self.widgets.ownPanel_score = self.widgets.ownPanel:getChild("title_score")
  self.widgets.ownPanel_totalCnt = self.widgets.ownPanel:getChild("title_sessions")
  self.widgets.ownPanel_totalDetail = self.widgets.ownPanel:getChild("title_winlose")
  self.widgets.ownPanel_lastGameTime = self.widgets.ownPanel:getChild("title_time")
  self.widgets.rankIntro_mask = self.root:getChild("intro_mask")
  self.widgets.rankIntro_title = self.root:getChild("titile_activity")
  self.widgets.rankIntro_contentComp = self.root:getChild("intro_desc")
  self.widgets.rankIntro_contentValue = tolua.cast(self.widgets.rankIntro_contentComp:getChild("desc"), "miniui.GTextField")
  self.widgets.rankIntro_btnConfirm = self.root:getChild("btn_close")
  self.widgets.ctrl_mainUI = self.root:getController("c1")
end
