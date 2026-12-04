local activity_douluo_mainAutoGen = Class("activity_douluo_mainAutoGen", ClassList.MiniUICommonNodeClass)
local activity_douluo_mainCtrl, activity_douluo_mainModel, activity_douluo_mainView = GetInst("MiniUIManager"):GetMVC("activity_douluo_mainAutoGen")

function activity_douluo_mainAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("activity_douluo_mainAutoGen", {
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

function activity_douluo_mainAutoGen:onShow()
  self.ctrl:Refresh()
end

function activity_douluo_mainAutoGen:onHide()
  self.ctrl:Reset()
end

function activity_douluo_mainAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function activity_douluo_mainCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_phone, UIEventType_Click, function(obj, context)
    if self.Btn_phoneClick then
      self:Btn_phoneClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_login, UIEventType_Click, function(obj, context)
    if self.Btn_loginClick then
      self:Btn_loginClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_jijie, UIEventType_Click, function(obj, context)
    if self.Btn_jijieClick then
      self:Btn_jijieClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_vip, UIEventType_Click, function(obj, context)
    if self.Btn_vipClick then
      self:Btn_vipClick(obj, context)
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
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_help, UIEventType_Click, function(obj, context)
    if self.Btn_helpClick then
      self:Btn_helpClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_level1, UIEventType_Click, function(obj, context)
    if self.Btn_level1Click then
      self:Btn_level1Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_level2, UIEventType_Click, function(obj, context)
    if self.Btn_level2Click then
      self:Btn_level2Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_level3, UIEventType_Click, function(obj, context)
    if self.Btn_level3Click then
      self:Btn_level3Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_level4, UIEventType_Click, function(obj, context)
    if self.Btn_level4Click then
      self:Btn_level4Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_together, UIEventType_Click, function(obj, context)
    if self.Btn_togetherClick then
      self:Btn_togetherClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_login01, UIEventType_Click, function(obj, context)
    if self.Btn_login01Click then
      self:Btn_login01Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_level1_02, UIEventType_Click, function(obj, context)
    if self.Btn_level1_02Click then
      self:Btn_level1_02Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_level4_03, UIEventType_Click, function(obj, context)
    if self.Btn_level4_03Click then
      self:Btn_level4_03Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_video, UIEventType_Click, function(obj, context)
    if self.Btn_videoClick then
      self:Btn_videoClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_raiders, UIEventType_Click, function(obj, context)
    if self.Btn_raidersClick then
      self:Btn_raidersClick(obj, context)
    end
  end)
end

function activity_douluo_mainView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_phone = self.root:getChild("btn_phone")
  self.widgets.btn_login = self.root:getChild("btn_login")
  self.widgets.btn_jijie = self.root:getChild("btn_jijie")
  self.widgets.btn_vip = self.root:getChild("btn_vip")
  self.widgets.btn_shop = self.root:getChild("btn_shop")
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.coin = self.root:getChild("m1_coin")
  self.widgets.btn_help = self.root:getChild("btn_help")
  self.widgets.btn_level1 = self.root:getChild("btn_level1")
  self.widgets.btn_level2 = self.root:getChild("btn_level2")
  self.widgets.btn_level3 = self.root:getChild("btn_level3")
  self.widgets.btn_level4 = self.root:getChild("btn_level4")
  self.widgets.wuhun = self.root:getChild("m1_wuhun")
  self.widgets.wuhunlevel = self.root:getChild("m1_wuhunlevel")
  self.widgets.btn_together = self.root:getChild("btn_together")
  self.widgets.level = self.root:getChild("m1_level")
  self.widgets.tips = self.root:getChild("m1_tips")
  self.widgets.tips2 = self.root:getChild("m1_tips2")
  self.widgets.time = self.root:getChild("m1_time")
  self.widgets.x = self.root:getChild("m1_x")
  self.widgets.btn_login01 = self.root:getChild("btn_login01")
  self.widgets.btn_level1_02 = self.root:getChild("btn_level1_02")
  self.widgets.tips02 = self.root:getChild("m1_tips02")
  self.widgets.btn_level4_03 = self.root:getChild("btn_level4_03")
  self.widgets.tips03 = self.root:getChild("m1_tips03")
  self.widgets.btn_video = self.root:getChild("btn_video")
  self.widgets.btn_raiders = self.root:getChild("btn_raiders")
  self.widgets.image_title = self.root:getChild("imge_title")
end
