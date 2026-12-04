local main_mapAutoGen = Class("main_mapAutoGen", ClassList.MiniUICommonNodeClass)
local main_mapCtrl, main_mapModel, main_mapView = GetInst("MiniUIManager"):GetMVC("main_mapAutoGen")

function main_mapAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_mapAutoGen", {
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

function main_mapAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_mapAutoGen:onHide()
  self.ctrl:Reset()
end

function main_mapAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_mapCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_market, UIEventType_Click, function(obj, context)
    if self.Btn_marketClick then
      self:Btn_marketClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_yearbeast, UIEventType_Click, function(obj, context)
    if self.Btn_yearbeastClick then
      self:Btn_yearbeastClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_mlbxtr, UIEventType_Click, function(obj, context)
    if self.Btn_mlbxtrClick then
      self:Btn_mlbxtrClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_mlbxtr_newbie, UIEventType_Click, function(obj, context)
    if self.Btn_mlbxtrNewbieClick then
      self:Btn_mlbxtrNewbieClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_moneyGod, UIEventType_Click, function(obj, context)
    if self.Btn_moneyGodClick then
      self:Btn_moneyGodClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_tangyear, UIEventType_Click, function(obj, context)
    if self.Btn_tangyearClick then
      self:Btn_tangyearClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_shangyuan, UIEventType_Click, function(obj, context)
    if self.Btn_shangyuanClick then
      self:Btn_shangyuanClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeButton, UIEventType_Click, function(obj, context)
    if self.CloseButtonClick then
      self:CloseButtonClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnHelp, UIEventType_Click, function(obj, context)
    if self.BtnHelpClick then
      self:BtnHelpClick(obj, context)
    end
  end)
end

function main_mapView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_market = self.root:getChild("btn_market")
  self.widgets.btn_yearbeast = self.root:getChild("btn_yearbeast")
  self.widgets.btn_mlbxtr = self.root:getChild("btn_mlbxtr")
  self.widgets.btn_mlbxtr_newbie = self.root:getChild("btn_mlbxtr1")
  self.widgets.btn_moneyGod = self.root:getChild("btn_moneyGod")
  self.widgets.btn_tangyear = self.root:getChild("btn_tangyear")
  self.widgets.btn_shangyuan = self.root:getChild("btn_shangyuan")
  self.widgets.closeButton = self.root:getChild("closeButton")
  self.widgets.btnHelp = self.root:getChild("m1_btnHelp")
  self.widgets.itemNum = self.root:getChild("m1_ItemNum")
  self.widgets.title_yearbeast = self.root:getChildByPath("label_yearbeast.title")
  self.widgets.title_mlbxtr = self.root:getChildByPath("label_mlbxtr.title")
  self.widgets.title_shangyuan = self.root:getChildByPath("label_shangyuan.title")
  self.widgets.title_moneyGod = self.root:getChildByPath("label_moneyGod.title")
  self.widgets.title_market = self.root:getChildByPath("label_market.title")
  self.widgets.title_tangyear = self.root:getChildByPath("label_tangyear.title")
  self.widgets.gp_redbag = self.root:getChild("coin")
  self.widgets.ctrl_newbie = self.root:getController("c1")
end
