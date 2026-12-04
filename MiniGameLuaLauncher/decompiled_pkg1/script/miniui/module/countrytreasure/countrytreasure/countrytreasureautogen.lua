local countryTreasureAutoGen = Class("countryTreasureAutoGen", ClassList.MiniUICommonNodeClass)
local countryTreasureCtrl, countryTreasureModel, countryTreasureView = GetInst("MiniUIManager"):GetMVC("countryTreasureAutoGen")

function countryTreasureAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("countryTreasureAutoGen", {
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

function countryTreasureAutoGen:onShow()
  self.ctrl:Refresh()
end

function countryTreasureAutoGen:onHide()
  self.ctrl:Reset()
end

function countryTreasureAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function countryTreasureCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnClose, UIEventType_Click, function(obj, context)
    if self.BtnCloseClick then
      self:BtnCloseClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnShare, UIEventType_Click, function(obj, context)
    if self.BtnShareClick then
      self:BtnShareClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnAsk, UIEventType_Click, function(obj, context)
    if self.BtnAskClick then
      self:BtnAskClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mapList, UIEventType_ClickItem, function(obj, context)
    if self.MapListClickItem then
      self:MapListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.mapList, "GList.itemRenderer", function(comp, idx, obj)
    if self.MapListItemRenderer then
      self:MapListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnGetVote, UIEventType_Click, function(obj, context)
    if self.BtnGetVoteClick then
      self:BtnGetVoteClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n31, UIEventType_ClickItem, function(obj, context)
    if self.N31ClickItem then
      self:N31ClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.n31, "GList.itemRenderer", function(comp, idx, obj)
    if self.N31ItemRenderer then
      self:N31ItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnCloseAsk, UIEventType_Click, function(obj, context)
    if self.BtnCloseAskClick then
      self:BtnCloseAskClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnMissionClose, UIEventType_Click, function(obj, context)
    if self.BtnMissionCloseClick then
      self:BtnMissionCloseClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n35N32, UIEventType_ClickItem, function(obj, context)
    if self.N35N32ClickItem then
      self:N35N32ClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.n35N32, "GList.itemRenderer", function(comp, idx, obj)
    if self.N35N32ItemRenderer then
      self:N35N32ItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnVoteGuide1, UIEventType_Click, function(obj, context)
    if self.BtnVoteGuide1Click then
      self:BtnVoteGuide1Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnVoteGuide2, UIEventType_Click, function(obj, context)
    if self.BtnVoteGuide2Click then
      self:BtnVoteGuide2Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnVoteGuide3, UIEventType_Click, function(obj, context)
    if self.BtnVoteGuide3Click then
      self:BtnVoteGuide3Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnVoteGuide4, UIEventType_Click, function(obj, context)
    if self.BtnVoteGuide4Click then
      self:BtnVoteGuide4Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnVoteGuide5, UIEventType_Click, function(obj, context)
    if self.BtnVoteGuide5Click then
      self:BtnVoteGuide5Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnVoteGuide6, UIEventType_Click, function(obj, context)
    if self.BtnVoteGuide6Click then
      self:BtnVoteGuide6Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnGetRewardGuide, UIEventType_Click, function(obj, context)
    if self.BtnGetRewardGuideClick then
      self:BtnGetRewardGuideClick(obj, context)
    end
  end)
end

function countryTreasureView:GetHandleNodes()
  self.widgets = {}
  self.widgets.bg_mapplan = self.root:getChild("m1_bg_mapplan")
  self.widgets.bg_mapplan02_bottom = self.root:getChild("m1_bg_mapplan02_bottom")
  self.widgets.bg_mapplan03 = self.root:getChild("m1_bg_mapplan03")
  self.widgets.btnClose = self.root:getChild("btnClose")
  self.widgets.btnShare = self.root:getChild("btnShare")
  self.widgets.btnAsk = self.root:getChild("btnAsk")
  self.widgets.mapList = self.root:getChild("mapList")
  self.widgets.accuCnt = self.root:getChild("m1_accuCnt")
  self.widgets.itemNum = self.root:getChild("m1_ItemNum")
  self.widgets.btnGetVote = self.root:getChild("btnGetVote")
  self.widgets.n31 = self.root:getChild("n31")
  self.widgets.btnCloseAsk = self.root:getChildByPath("m1_askPopUp.m2_BtnCloseAsk")
  self.widgets.askPopUp = self.root:getChild("m1_askPopUp")
  self.widgets.btnMissionClose = self.root:getChildByPath("n35.m2_BtnMissionClose")
  self.widgets.n35N32 = self.root:getChildByPath("n35.n32")
  self.widgets.btnVoteGuide1 = self.root:getChild("btnVoteGuide1")
  self.widgets.btnVoteGuide2 = self.root:getChild("btnVoteGuide2")
  self.widgets.btnVoteGuide3 = self.root:getChild("btnVoteGuide3")
  self.widgets.btnVoteGuide4 = self.root:getChild("btnVoteGuide4")
  self.widgets.btnVoteGuide5 = self.root:getChild("btnVoteGuide5")
  self.widgets.btnVoteGuide6 = self.root:getChild("btnVoteGuide6")
  self.widgets.btnGetRewardGuide = self.root:getChild("btnGetRewardGuide")
end
