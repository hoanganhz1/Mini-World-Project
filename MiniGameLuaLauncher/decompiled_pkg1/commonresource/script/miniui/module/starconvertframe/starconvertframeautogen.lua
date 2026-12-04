local StarConvertFrameAutoGen = Class("StarConvertFrameAutoGen", ClassList.MiniUICommonNodeClass)
local StarConvertFrameCtrl, StarConvertFrameModel, StarConvertFrameView = GetInst("MiniUIManager"):GetMVC("StarConvertFrameAutoGen")

function StarConvertFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("StarConvertFrameAutoGen", {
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

function StarConvertFrameAutoGen:onShow()
  self.ctrl:Refresh()
  local starNum = math.floor(MainPlayerAttrib:getExp() / EXP_STAR_RATIO)
  getglobal("PlayerExpBarStarText"):SetText(starNum)
end

function StarConvertFrameAutoGen:onHide()
  self.ctrl:Reset()
  local starNum = math.floor(MainPlayerAttrib:getExp() / EXP_STAR_RATIO)
  getglobal("PlayerExpBarStarText"):SetText(starNum)
  if 1000 <= starNum then
    getglobal("PlayerExpBarStarText"):SetText("999+")
  end
end

function StarConvertFrameAutoGen:onRemove()
  self.ctrl:Reset()
  if self.ctrl.keyEvent then
    UnsubscribeGameEvent(nil, GameEventType.MiniCoinChange, self.ctrl.keyEvent)
  end
  self.ctrl.keyEvent = nil
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function StarConvertFrameCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.starConvertFrameConvertBtn, UIEventType_Click, function(obj, context)
    if self.StarConvertFrameConvertBtnClick then
      threadpool:work(function()
        self:StarConvertFrameConvertBtnClick(obj, context)
      end)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeBtn, UIEventType_Click, function(obj, context)
    GetInst("MiniUIManager"):CloseUI("StarConvertFrameAutoGen", true)
    GetInst("UGCCommon"):AfterHideAllUI()
  end)
  if not self.keyEvent then
    self.keyEvent = SubscribeGameEvent(nil, GameEventType.MiniCoinChange, function(context)
      if self.coinChangeCallback then
        self:coinChangeCallback()
      end
    end)
  end
end

function StarConvertFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.starConvertFrameConvertBtn = self.root:getChild("StarConvertFrameConvertBtn")
  self.widgets.closeBtn = self.root:getChildByPath("StarConvertFrameTitle.n5")
  local temp = {
    "StarConvertFrameStarNum",
    "StarConvertFrameMiniNum",
    "StarConvertFrameHasMiniNum",
    "StarConvertFrameHasMiniTitle"
  }
  for index, value in ipairs(temp) do
    self.widgets[value] = self.root:getChild(value)
  end
end
