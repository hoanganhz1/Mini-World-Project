local IceFieldHomePageAutoGen = Class("IceFieldHomePageAutoGen", ClassList.MiniUICommonNodeClass)
local IceFieldHomePageCtrl, IceFieldHomePageModel, IceFieldHomePageView = GetInst("MiniUIManager"):GetMVC("IceFieldHomePageAutoGen")

function IceFieldHomePageAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("IceFieldHomePageAutoGen", {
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

function IceFieldHomePageAutoGen:onShow()
  self.ctrl:Refresh()
end

function IceFieldHomePageAutoGen:onHide()
  self.ctrl:Reset()
end

function IceFieldHomePageAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function IceFieldHomePageCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.click, UIEventType_Click, function(obj, context)
    if self.Btn_guideClick then
      self:Btn_guideClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_how, UIEventType_Click, function(obj, context)
    if self.Btn_howClick then
      self:Btn_howClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_task, UIEventType_Click, function(obj, context)
    if self.Btn_taskClick then
      self:Btn_taskClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_award, UIEventType_Click, function(obj, context)
    if self.Btn_awardClick then
      self:Btn_awardClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_play, UIEventType_Click, function(obj, context)
    if self.Btn_playClick then
      self:Btn_playClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_mapBtn_begin, UIEventType_Click, function(obj, context)
    if self.List_mapBtn_beginClick then
      self:List_mapBtn_beginClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_mapBtn_moreRoom, UIEventType_Click, function(obj, context)
    if self.List_mapBtn_moreRoomClick then
      self:List_mapBtn_moreRoomClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_mapMaplist1, UIEventType_ClickItem, function(obj, context)
    if self.List_mapMaplist1ClickItem then
      self:List_mapMaplist1ClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list_mapMaplist1, "GList.itemRenderer", function(comp, idx, obj)
    if self.List_mapMaplist1ItemRenderer then
      self:List_mapMaplist1ItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_mapMaplist2, UIEventType_ClickItem, function(obj, context)
    if self.List_mapMaplist2ClickItem then
      self:List_mapMaplist2ClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list_mapMaplist2, "GList.itemRenderer", function(comp, idx, obj)
    if self.List_mapMaplist2ItemRenderer then
      self:List_mapMaplist2ItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_mapBtn_archive, UIEventType_Click, function(obj, context)
    if self.List_mapBtn_archiveClick then
      self:List_mapBtn_archiveClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_mapBtn_more, UIEventType_Click, function(obj, context)
    if self.List_mapBtn_moreClick then
      self:List_mapBtn_moreClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_mapbtnFastTaste, UIEventType_Click, cc.handler(self, self.OnClickFastTaste))
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_awardAwardList, UIEventType_ClickItem, function(obj, context)
    if self.List_awardAwardListClickItem then
      self:List_awardAwardListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list_awardAwardList, "GList.itemRenderer", function(comp, idx, obj)
    if self.List_awardAwardListItemRenderer then
      self:List_awardAwardListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_taskTasklist, UIEventType_ClickItem, function(obj, context)
    if self.List_taskTasklistClickItem then
      self:List_taskTasklistClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list_taskTasklist, "GList.itemRenderer", function(comp, idx, obj)
    if self.List_taskTasklistItemRenderer then
      self:List_taskTasklistItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_taskTaskTab, UIEventType_ClickItem, function(obj, context)
    if self.List_taskTabButtonsClickItem then
      self:List_taskTabButtonsClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list_taskTaskTab, "GList.itemRenderer", function(comp, idx, obj)
    if self.List_taskTagButtonsItemRenderer then
      self:List_taskTagButtonsItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_taskCoinDescMask, UIEventType_Click, cc.handler(self, self.OnClickTaskCoinDescMask))
  for i = 1, 3 do
    local name = "btn_playGuide" .. tostring(i)
    if self.view.widgets[name] then
      GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets[name], UIEventType_Click, function(obj, context)
        if self.OnPlayGuideClick then
          self:OnPlayGuideClick(i)
        end
      end)
    end
  end
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.RotateBtn, UIEventType_TouchBegin, function(obj, context)
    if self.Loader3DTouchBegin then
      self:Loader3DTouchBegin(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.RotateBtn, UIEventType_TouchMove, function(obj, context)
    if self.Loader3DTouchMove then
      self:Loader3DTouchMove(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_award_btnBuyNumReduce1, UIEventType_Click, function(obj, context)
    self:ChangeBuyNum(-1)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_award_btnBuyNumPlus1, UIEventType_Click, function(obj, context)
    self:ChangeBuyNum(1)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_award_btnBuyNumMax, UIEventType_Click, function(obj, context)
    self:SetBuyNumMax()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_award_btn_buy, UIEventType_Click, function(obj, context)
    self:OnClickBtnBuy()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.tab_ice, UIEventType_Click, cc.handler(self, self.OnClickCoinArea))
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_award_editBuyNum, UIEventType_LostFocus, function(obj, context)
    local num = tonumber(self.view.widgets.list_award_editBuyNum:getText())
    self:SetBuyNum(num)
  end)
end

function IceFieldHomePageView:GetHandleNodes()
  self.widgets = {}
  self.widgets.loader_bg01 = self.root:getChild("imgBg")
  self.widgets.title_time = self.root:getChild("m1_title_time")
  self.widgets.btn_how = self.root:getChild("btn_how")
  self.widgets.btn_task = self.root:getChild("btn_task")
  self.widgets.btn_award = self.root:getChild("btn_award")
  self.widgets.btn_play = self.root:getChild("btn_play")
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.tab_ice = self.root:getChild("tab_ice")
  self.widgets.tab_iceTitle_number = self.root:getChildByPath("tab_ice.m1_title_number")
  self.widgets.click = self.root:getChild("m1_click")
  self.widgets.list_mapBtn_begin = self.root:getChildByPath("list_map.btn_begin")
  self.widgets.list_mapBtn_moreRoom = self.root:getChildByPath("list_map.btn_moreRoom")
  self.widgets.list_mapMaplist1 = self.root:getChildByPath("list_map.maplist1")
  self.widgets.list_mapMaplist2 = self.root:getChildByPath("list_map.maplist2")
  self.widgets.list_mapBtn_archive = self.root:getChildByPath("list_map.btn_archive")
  self.widgets.list_mapBtn_more = self.root:getChildByPath("list_map.btn_more")
  self.widgets.list_mapbtnFastTaste = self.root:getChildByPath("list_map.btnFastTaste")
  self.widgets.list_awardAward = self.root:getChild("list_award")
  self.widgets.list_awardAwardList = self.root:getChildByPath("list_award.awardList")
  self.widgets.list_taskTasklist = self.root:getChildByPath("list_task.tasklist")
  self.widgets.list_taskTaskTab = self.root:getChildByPath("list_task.taskTab")
  self.widgets.btn_playGuide1 = self.root:getChild("btn_playGuide1")
  self.widgets.btn_playGuide2 = self.root:getChild("btn_playGuide2")
  self.widgets.btn_playGuide3 = self.root:getChild("btn_playGuide3")
  self.widgets.list_taskCoinDesc = self.root:getChildByPath("list_task.coinDesc")
  self.widgets.list_taskCoinDescMask = self.root:getChildByPath("list_task.coinDesc.bg_mask")
  self.widgets.ShowPanel = self.widgets.list_awardAward:getChild("ShowPanel")
  self.widgets.RotateBtn = self.widgets.ShowPanel:getChild("btn_rotate")
  self.widgets.Model3D = self.widgets.ShowPanel:getChild("Model3D")
  self.widgets.list_award_btnBuyNumReduce1 = self.widgets.list_awardAward:getChild("btnBuyNumReduce1")
  self.widgets.list_award_btnBuyNumPlus1 = self.widgets.list_awardAward:getChild("btnBuyNumPlus1")
  self.widgets.list_award_btnBuyNumMax = self.widgets.list_awardAward:getChild("btnBuyNumMax")
  self.widgets.list_award_btn_buy = self.widgets.list_awardAward:getChild("btn_buy")
  self.widgets.list_award_editBuyNum = self.widgets.list_awardAward:getChild("editBuyNum")
end
