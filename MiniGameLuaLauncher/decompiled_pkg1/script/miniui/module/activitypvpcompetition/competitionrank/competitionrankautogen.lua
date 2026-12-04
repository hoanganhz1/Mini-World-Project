local CompetitionRankAutoGen = Class("CompetitionRankAutoGen", ClassList.MiniUICommonNodeClass)
local CompetitionRankCtrl, CompetitionRankModel, CompetitionRankView = GetInst("MiniUIManager"):GetMVC("CompetitionRankAutoGen")

function CompetitionRankAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("CompetitionRankAutoGen", {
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

function CompetitionRankAutoGen:onShow()
  self.ctrl:Refresh()
end

function CompetitionRankAutoGen:onHide()
  self.ctrl:Reset()
end

function CompetitionRankAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function CompetitionRankCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_CloseRankUI then
      self:Btn_CloseRankUI(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.listView_rank, UIEventType_ClickItem, function(obj, context)
    if self.RankListviewClickItem then
      self:RankListviewClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.listView_rank, "GList.itemRenderer", function(comp, idx, obj)
    if self.Rank_ListViewItemRenderer then
      self:Rank_ListViewItemRenderer(comp, idx, obj)
    end
  end)
end

function CompetitionRankView:GetHandleNodes()
  self.widgets = {}
  self.widgets.main_bgTexture = self.root:getChild("loader_pvp_bg")
  self.widgets.btn_close = self.root:getChild("btn_big_circle_gray")
  self.widgets.topComp = self.root:getChild("Comp_rankingtop")
  self.widgets.topComp_bgTexture = self.widgets.topComp:getChild("loader_black_pvp")
  self.widgets.ownPanel_bgTexture = self.root:getChild("loader_blue_pvp")
  self.widgets.main_tumeimeiTexture = self.root:getChild("loader_pvp_tumeimei")
  self.widgets.listView_rank = self.root:getChild("list_ranking")
  self.widgets.topComp_rankTitle = self.widgets.topComp:getChild("title_01")
  self.widgets.topComp_nameTitle = self.widgets.topComp:getChild("title_02")
  self.widgets.topComp_uinTitle = self.widgets.topComp:getChild("title_03")
  self.widgets.topComp_scoreTitle = self.widgets.topComp:getChild("title_04")
  self.widgets.topComp_totalCntTitle = self.widgets.topComp:getChild("title_05")
  self.widgets.topComp_totalDetailTitle = self.widgets.topComp:getChild("title_06")
  self.widgets.topComp_lastGameTimeTitle = self.widgets.topComp:getChild("title_07")
  self.widgets.ownPanel_rank = self.root:getChild("title")
  self.widgets.ownPanel_name = self.root:getChild("title01_01")
  self.widgets.ownPanel_uin = self.root:getChild("title01_02")
  self.widgets.ownPanel_score = self.root:getChild("title01_03")
  self.widgets.ownPanel_totalCnt = self.root:getChild("title01_04")
  self.widgets.ownPanel_totalDetail = self.root:getChild("title01_05")
  self.widgets.ownPanel_lastGameTime = self.root:getChild("title01_06")
end
