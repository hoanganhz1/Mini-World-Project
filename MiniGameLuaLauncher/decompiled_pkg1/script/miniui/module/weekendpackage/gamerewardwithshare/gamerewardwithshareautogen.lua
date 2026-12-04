local GameRewardWithShareAutoGen = Class("GameRewardWithShareAutoGen", ClassList.MiniUICommonNodeClass)
local GameRewardWithShareCtrl, GameRewardWithShareModel, GameRewardWithShareView = GetInst("MiniUIManager"):GetMVC("GameRewardWithShareAutoGen")

function GameRewardWithShareAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("GameRewardWithShareAutoGen", {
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

function GameRewardWithShareAutoGen:onShow()
  self.ctrl:Refresh()
end

function GameRewardWithShareAutoGen:onHide()
  self.ctrl:Reset()
end

function GameRewardWithShareAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function GameRewardWithShareCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnShare, UIEventType_Click, function(obj, context)
    if self.BtnShareClick then
      self:BtnShareClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnClose, UIEventType_Click, function(obj, context)
    if self.BtnCloseClick then
      self:BtnCloseClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnSet, UIEventType_Click, function(obj, context)
    if self.BtnSetClick then
      self:BtnSetClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnShare1, UIEventType_Click, function(obj, context)
    if self.BtnShare1Click then
      self:BtnShare1Click(obj, context)
    end
  end)
end

function GameRewardWithShareView:GetHandleNodes()
  self.widgets = {}
  self.widgets.itemName = self.root:getChild("m1_ItemName")
  self.widgets.btnShare = self.root:getChild("btnShare")
  self.widgets.btnClose = self.root:getChild("btnClose")
  self.widgets.icon = self.root:getChild("m1_Icon")
  self.widgets.btnSet = self.root:getChild("btnSet")
  self.widgets.btnShare1 = self.root:getChild("btnShare1")
end
