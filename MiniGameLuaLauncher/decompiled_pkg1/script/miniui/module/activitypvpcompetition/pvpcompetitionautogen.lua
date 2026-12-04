local PvpCompetitionAutoGen = Class("PvpCompetitionAutoGen", ClassList.MiniUICommonNodeClass)
local PvpCompetitionCtrl, PvpCompetitionModel, PvpCompetitionView = GetInst("MiniUIManager"):GetMVC("PvpCompetitionAutoGen")

function PvpCompetitionAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("PvpCompetitionAutoGen", {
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

function PvpCompetitionAutoGen:onShow()
  self.ctrl:Refresh()
end

function PvpCompetitionAutoGen:onHide()
  self.ctrl:Reset()
end

function PvpCompetitionAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function PvpCompetitionCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_ClosePvpUI then
      self:Btn_ClosePvpUI(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_report, UIEventType_Click, function(obj, context)
    if self.Btn_ReportMsg then
      self:Btn_ReportMsg(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_myscore, UIEventType_Click, function(obj, context)
    if self.Btn_ShowScore then
      self:Btn_ShowScore(obj, context, true)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_jumpToGame, UIEventType_Click, function(obj, context)
    if self.Btn_startGame then
      self:Btn_startGame(obj, context, 1)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_jumpToReward, UIEventType_Click, function(obj, context)
    if self.Btn_JumpToReward then
      self:Btn_JumpToReward(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_jumpToRank, UIEventType_Click, function(obj, context)
    if self.Btn_JumpToRank then
      self:Btn_JumpToRank(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.reportGroup_btnClose, UIEventType_Click, function(obj, context)
    if self.ReportGroup_BtnClose then
      self:ReportGroup_BtnClose(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.reportGroup_btnCancel, UIEventType_Click, function(obj, context)
    if self.ReportGroup_BtnCancel then
      self:ReportGroup_BtnCancel(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.reportGroup_btnConfirm, UIEventType_Click, function(obj, context)
    if self.ReportGroup_BtnConfirm then
      self:ReportGroup_BtnConfirm(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.rewardGroup_listReward, UIEventType_ClickItem, function(obj, context)
    if self.RewardGroup_ListRewardItemClick then
      self:RewardGroup_ListRewardItemClick(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.rewardGroup_listReward, "GList.itemRenderer", function(comp, idx, obj)
    if self.RewardGroup_ListRewardItemRenderer then
      self:RewardGroup_ListRewardItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.propInfo_mask, UIEventType_Click, function(obj, context)
    if self.Btn_JumpToReward then
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.img_mainMapBg, UIEventType_Click, function(obj, context)
    if self.Btn_startGame then
      self:Btn_startGame(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.img_dialogMask, UIEventType_Click, function(obj, context)
    if self.Img_DialogMaskClick then
      self:Img_DialogMaskClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.reportGroup_uploadItem1_addBtn, UIEventType_Click, function(obj, context)
    if self.ReportGroup_ImageAdd then
      self:ReportGroup_ImageAdd(obj, context, 1)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.reportGroup_uploadItem2_addBtn, UIEventType_Click, function(obj, context)
    if self.ReportGroup_ImageAdd then
      self:ReportGroup_ImageAdd(obj, context, 2)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.reportGroup_uploadItem3_addBtn, UIEventType_Click, function(obj, context)
    if self.ReportGroup_ImageAdd then
      self:ReportGroup_ImageAdd(obj, context, 3)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.reportGroup_uploadItem1_deleteBtn, UIEventType_Click, function(obj, context)
    if self.ReportGroup_ImageDelete then
      self:ReportGroup_ImageDelete(obj, context, 1)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.reportGroup_uploadItem2_deleteBtn, UIEventType_Click, function(obj, context)
    if self.ReportGroup_ImageDelete then
      self:ReportGroup_ImageDelete(obj, context, 2)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.reportGroup_uploadItem3_deleteBtn, UIEventType_Click, function(obj, context)
    if self.ReportGroup_ImageDelete then
      self:ReportGroup_ImageDelete(obj, context, 3)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.reportGroup_uinEdit, UIEventType_Click, function(obj, context)
    obj:setText("")
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.reportGroup_reasonEdit, UIEventType_Click, function(obj, context)
    obj:setText("")
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.rewardGroup_btnConfirm, UIEventType_Click, function(obj, context)
    if self.RewardGroup_BtnConfirm then
      self:RewardGroup_BtnConfirm(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.propIntro_btnConfirm, UIEventType_Click, function(obj, context)
    if self.Pvp_Control_Jump then
      self:Pvp_Control_Jump(obj, context, 0)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_intro, UIEventType_Click, function(obj, context)
    if self.Pvp_Control_Jump then
      self:Pvp_Control_Jump(obj, context, 5)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.pvpIntro_btnConfirm, UIEventType_Click, function(obj, context)
    if self.Pvp_Control_Jump then
      self:Pvp_Control_Jump(obj, context, 0)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.confirm_getreward_cancel, UIEventType_Click, function(obj, context)
    if self.Pvp_Control_Jump then
      self:Pvp_Control_Jump(obj, context, 0)
      GetInst("PvpCompetitionManager"):pvpEventReport("9813", "REWARD_CLAIM_POPUP", "Cancel_Button", "click")
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.confirm_getreward_ok, UIEventType_Click, function(obj, context)
    if self.BtnConfirmGetReward then
      self:BtnConfirmGetReward(obj, context, 0)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.main_bgTexture, UIEventType_Click, function(obj, context)
    if self.Btn_ShowScore then
      self:Btn_ShowScore(obj, context)
    end
  end)
end

function PvpCompetitionView:GetHandleNodes()
  self.widgets = {}
  self.widgets.main_bgTexture = self.root:getChild("loader_pvp_bg")
  self.widgets.btn_close = self.root:getChild("btn_close_pvp")
  self.widgets.btn_intro = self.root:getChild("n148")
  self.widgets.btn_report = self.root:getChild("btn_report")
  self.widgets.img_mainAvater = self.root:getChild("loader_pvp_avatar")
  self.widgets.top_loaderBg = self.root:getChild("loader_pvp_titlebg")
  self.widgets.top_title = self.root:getChild("title_info05")
  self.widgets.top_actTimeDesc = self.root:getChild("title_info06")
  self.widgets.btn_myscore = self.root:getChild("btn_mypoints")
  self.widgets.img_mainMapBg = self.root:getChild("loader_pvp_map")
  self.widgets.txt_title_myscore = self.root:getChild("title_info03")
  self.widgets.txt_value_myscore = self.root:getChild("title_info04")
  self.widgets.txt_title_myrank = self.root:getChild("title_info01")
  self.widgets.txt_value_myrank = self.root:getChild("title_info02")
  self.widgets.btn_jumpToGame = self.root:getChild("btn_go")
  self.widgets.btn_jumpToReward = self.root:getChild("btn_gift")
  self.widgets.Img_gift_red = self.root:getChild("gift_red")
  self.widgets.btn_jumpToRank = self.root:getChild("btn_list")
  self.widgets.img_dialogMask = self.root:getChild("img_mask")
  self.widgets.ownInfo_victory_title = self.root:getChild("title_info07")
  self.widgets.ownInfo_victory_value = self.root:getChild("title_info08")
  self.widgets.ownInfo_defeat_title = self.root:getChild("title_info13")
  self.widgets.ownInfo_defeat_value = self.root:getChild("title_info14")
  self.widgets.ownInfo_draw_title = self.root:getChild("title_info09")
  self.widgets.ownInfo_draw_value = self.root:getChild("title_info10")
  self.widgets.ownInfo_totalCnt_title = self.root:getChild("title_info15")
  self.widgets.ownInfo_totalCnt_value = self.root:getChild("title_info16")
  self.widgets.ownInfo_lastGameTime_title = self.root:getChild("title_info17")
  self.widgets.ownInfo_lastGameTime_value = self.root:getChild("title_info18")
  self.widgets.rewardGroup_btnConfirm = self.root:getChild("btn_small_yellow")
  self.widgets.rewardGroup_listReward = self.root:getChild("list_reward")
  self.widgets.reportGroup_btnClose = self.root:getChild("btn_close_report")
  self.widgets.reportGroup_btnCancel = self.root:getChild("n134")
  self.widgets.reportGroup_btnConfirm = self.root:getChild("n133")
  self.widgets.reportGroup_uinEdit = self.root:getChild("title_04_03")
  self.widgets.reportGroup_reasonEdit = self.root:getChild("title_04_04")
  self.widgets.reportGroup_uploadItem1 = self.root:getChild("uploaditem1")
  self.widgets.reportGroup_uploadItem1_ctrl = self.widgets.reportGroup_uploadItem1:getController("c1")
  self.widgets.reportGroup_uploadItem1_addBtn = self.widgets.reportGroup_uploadItem1:getChild("btn_add_pvp")
  self.widgets.reportGroup_uploadItem1_deleteBtn = self.widgets.reportGroup_uploadItem1:getChild("btn_close_img")
  self.widgets.reportGroup_uploadItem2 = self.root:getChild("uploaditem2")
  self.widgets.reportGroup_uploadItem2_ctrl = self.widgets.reportGroup_uploadItem2:getController("c1")
  self.widgets.reportGroup_uploadItem2_addBtn = self.widgets.reportGroup_uploadItem2:getChild("btn_add_pvp")
  self.widgets.reportGroup_uploadItem2_deleteBtn = self.widgets.reportGroup_uploadItem2:getChild("btn_close_img")
  self.widgets.reportGroup_unloadItem3 = self.root:getChild("uploaditem3")
  self.widgets.reportGroup_uploadItem3_ctrl = self.widgets.reportGroup_unloadItem3:getController("c1")
  self.widgets.reportGroup_uploadItem3_addBtn = self.widgets.reportGroup_unloadItem3:getChild("btn_add_pvp")
  self.widgets.reportGroup_uploadItem3_deleteBtn = self.widgets.reportGroup_unloadItem3:getChild("btn_close_img")
  self.widgets.reportGroup_title = self.root:getChild("title_04_00")
  self.widgets.reportGroup_uin_title = self.root:getChild("title_04_01")
  self.widgets.reportGroup_uin_value = self.root:getChild("title_04_03")
  self.widgets.reportGroup_cheat_title = self.root:getChild("title_04_02")
  self.widgets.reportGroup_cheat_value = self.root:getChild("title_04_04")
  self.widgets.reportGroup_screenshot_desc1 = self.root:getChild("title_04_05")
  self.widgets.reportGroup_screenshot_desc2 = self.root:getChild("title_04_06")
  self.widgets.reportGroup_screenshot_desc3 = self.root:getChild("title_04_07")
  self.widgets.propInfo_iconBg = self.root:getChild("loader_iconbg")
  self.widgets.propInfo_icon = self.root:getChild("loader_icon")
  self.widgets.propInfo_name = self.root:getChild("title_03_00")
  self.widgets.propInfo_desc = tolua.cast(self.root:getChild("title_03_02"), "miniui.GTextField")
  self.widgets.propInfo_num = self.root:getChild("title_03_01")
  self.widgets.pvpIntro_contentComp = self.root:getChild("pvp_intro_content")
  self.widgets.pvpIntro_contentValue = tolua.cast(self.widgets.pvpIntro_contentComp:getChild("desc"), "miniui.GTextField")
  self.widgets.pvpIntro_btnConfirm = self.root:getChild("pvp_intro_btnConfirm")
  self.widgets.confirm_getreward_desc = self.root:getChild("confirm_reward_tips")
  self.widgets.confirm_getreward_ok = self.root:getChild("confirm_reward_ok")
  self.widgets.confirm_getreward_cancel = self.root:getChild("confirm_reward_cancel")
  self.widgets.propInfo_mask = self.root:getChild("n83")
  self.widgets.ctrl_mainUI = self.root:getController("c1")
end
