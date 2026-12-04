local main_treasureboxAutoGen = Class("main_treasureboxAutoGen", ClassList.MiniUICommonNodeClass)
local main_treasureboxCtrl, main_treasureboxModel, main_treasureboxView = GetInst("MiniUIManager"):GetMVC("main_treasureboxAutoGen")

function main_treasureboxAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_treasureboxAutoGen", {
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

function main_treasureboxAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_treasureboxAutoGen:onHide()
  self.ctrl:Reset()
end

function main_treasureboxAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_treasureboxCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.addPowerBtn, UIEventType_Click, function(obj, context)
    if self.AddPowerBtnClick then
      self:AddPowerBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.addPowerBtn_play, UIEventType_Click, function(obj, context)
    if self.AddPowerBtn_playClick then
      self:AddPowerBtn_playClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_gift_info, UIEventType_Click, function(obj, context)
    if self.btn_gift_infoClick then
      self:btn_gift_infoClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
end

function main_treasureboxView:GetHandleNodes()
  self.widgets = {}
  self.widgets.bg = self.root:getChild("loader_bg_img")
  self.widgets.bgLight = self.root:getChild("bg_light")
  self.widgets.addPowerBtn = self.root:getChild("addPowerBtn")
  self.widgets.addPowerBtn_play = self.root:getChild("addPowerBtn_play")
  self.widgets.btn_gift_info = self.root:getChild("btn_gift_info")
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.modelview = self.root:getChild("loader_box")
  self.widgets.textTips = self.root:getChildByPath("info.title_info")
  self.widgets.tpBTN = self.root:getController("tpBTN")
end
