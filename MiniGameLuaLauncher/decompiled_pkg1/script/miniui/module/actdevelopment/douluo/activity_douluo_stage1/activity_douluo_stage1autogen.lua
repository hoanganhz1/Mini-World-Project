local activity_douluo_stage1AutoGen = Class("activity_douluo_stage1AutoGen", ClassList.MiniUICommonNodeClass)
local activity_douluo_stage1Ctrl, activity_douluo_stage1Model, activity_douluo_stage1View = GetInst("MiniUIManager"):GetMVC("activity_douluo_stage1AutoGen")

function activity_douluo_stage1AutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("activity_douluo_stage1AutoGen", {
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

function activity_douluo_stage1AutoGen:onShow()
  self.ctrl:Refresh()
end

function activity_douluo_stage1AutoGen:onHide()
  self.ctrl:Reset()
end

function activity_douluo_stage1AutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function activity_douluo_stage1Ctrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_video, UIEventType_Click, function(obj, context)
    if self.Btn_videoClick then
      self:Btn_videoClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_hotest, UIEventType_Click, function(obj, context)
    if self.Btn_hotestClick then
      self:Btn_hotestClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_coldest, UIEventType_Click, function(obj, context)
    if self.Btn_coldestClick then
      self:Btn_coldestClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_shop, UIEventType_Click, function(obj, context)
    if self.Btn_shopClick then
      self:Btn_shopClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
end

function activity_douluo_stage1View:GetHandleNodes()
  self.widgets = {}
  self.widgets.bg1 = self.root:getChild("loader_bg01")
  self.widgets.bg2 = self.root:getChild("loader_bg02")
  self.widgets.controller_c1 = self.root:getController("c1")
  self.widgets.btn_video = self.root:getChild("btn_video")
  self.widgets.btn_hotest = self.root:getChild("btn_go_hot")
  self.widgets.btn_coldest = self.root:getChild("btn_go_cold")
  self.widgets.coin = self.root:getChild("m1_coin")
  self.widgets.btn_shop = self.root:getChild("btn_shop")
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.title_hot = self.root:getChild("title_hot")
  self.widgets.title_level1 = self.root:getChild("title_level1")
  self.widgets.title_cold = self.root:getChild("title_cold")
  self.widgets.title_level2 = self.root:getChild("title_level2")
  self.controller_c1 = self.root:getController("c1")
  self.widgets.image_title = self.root:getChild("image_title")
end
