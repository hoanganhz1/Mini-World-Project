local NewNoviceTaskLandingAutoGen = Class("NewNoviceTaskLandingAutoGen", ClassList.MiniUICommonNodeClass)
local NewNoviceTaskLandingCtrl, NewNoviceTaskLandingModel, NewNoviceTaskLandingView = GetInst("MiniUIManager"):GetMVC("NewNoviceTaskLandingAutoGen")

function NewNoviceTaskLandingAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("NewNoviceTaskLandingAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl.defaultSeatInfo = {
      scale = 1,
      skin = {
        [1] = {
          cfg = GetInst("ShopDataManager"):GetSkinPartDefById(2)
        },
        [4] = {
          cfg = GetInst("ShopDataManager"):GetSkinPartDefById(3)
        },
        [6] = {
          cfg = GetInst("ShopDataManager"):GetSkinPartDefById(4)
        }
      },
      texture = nil,
      seatid = 0,
      status = "used",
      name = GetS(9255),
      ts = 0
    }
    self.ctrl.actorViewdefine = {
      cameraWidthFov = 30,
      cameraLookAt = {
        0,
        220,
        -500,
        0,
        128,
        0
      },
      actorPosition = {
        0,
        50,
        30
      },
      actorScale = 0.6,
      actorId = 4854,
      actorAnimType = 3,
      actorBodyType = 3,
      actorDefaultSkin = {
        {partId = 2, partType = 1},
        {partId = 3, partType = 4},
        {partId = 4, partType = 6}
      },
      actorRotateAngle = -25,
      actorAnimId = 100100
    }
    self.ctrl.view.actorViewdefine = self.ctrl.actorViewdefine
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function NewNoviceTaskLandingAutoGen:onShow()
  self.ctrl:Refresh()
end

function NewNoviceTaskLandingAutoGen:onHide()
  self.ctrl:Reset()
end

function NewNoviceTaskLandingAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function NewNoviceTaskLandingCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n3N54, UIEventType_Click, function(obj, context)
    if self.N3N54Click then
      self:N3N54Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n2, UIEventType_ClickItem, function(obj, context, etr)
    if self.N2ClickItem then
      self:N2ClickItem(obj, context, etr)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n38N39, UIEventType_ClickItem, function(obj, context)
    if self.N38N39ClickItem then
      self:N38N39ClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.n38N39, "GList.itemRenderer", function(comp, idx, obj)
    if self.N38N39ItemRenderer then
      self:N38N39ItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n38N46, UIEventType_ClickItem, function(obj, context)
    if self.N38N46ClickItem then
      self:N38N46ClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.n38N46, "GList.itemRenderer", function(comp, idx, obj)
    if self.N38N46ItemRenderer then
      self:N38N46ItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.n39N23, "GList.itemRenderer", function(comp, idx, obj)
    if self.N39N23ItemRenderer then
      self:N39N23ItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n39N39, UIEventType_Click, function(obj, context)
    if self.N39N39Click then
      self:N39N39Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n39N42, UIEventType_Click, function(obj, context)
    if self.N39N42Click then
      self:N39N42Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n39N44, UIEventType_Click, function(obj, context)
    if self.N39N44Click then
      self:N39N44Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.claimSkinBtn, UIEventType_Click, function(obj, context)
    if self.claimSkinBtnClick then
      self:claimSkinBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.modelview, UIEventType_TouchBegin, function(obj, context)
    if self.modelviewTouchBegin then
      self:modelviewTouchBegin(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.modelview, UIEventType_TouchMove, function(obj, context)
    if self.modelviewTouchMove then
      self:modelviewTouchMove(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.getAllBtn, UIEventType_Click, function(obj, context)
    if self.getAllBtnClick then
      self:getAllBtnClick(obj, context)
    end
  end)
end

function NewNoviceTaskLandingView:GetHandleNodes()
  self.widgets = {}
  self.widgets.n3N54 = self.root:getChildByPath("n3.n54")
  self.widgets.n2 = self.root:getChild("n2")
  self.widgets.mapPage = self.root:getChild("n38")
  self.widgets.n38N39 = self.root:getChildByPath("n38.n39")
  self.widgets.n38N46 = self.root:getChildByPath("n38.n46")
  self.widgets.taskPage = self.root:getChild("n39")
  self.widgets.n39N23 = self.root:getChildByPath("n39.n23")
  self.widgets.n39N39 = self.root:getChildByPath("n39.n39")
  self.widgets.n39N42 = self.root:getChildByPath("n39.n42")
  self.widgets.n39N44 = self.root:getChildByPath("n39.n44")
  self.widgets.icon1 = self.root:getChildByPath("n39.n45")
  self.widgets.icon2 = self.root:getChildByPath("n39.n47")
  self.widgets.icon3 = self.root:getChildByPath("n39.n46")
  self.widgets.title = self.root:getChildByPath("n39.n48")
  self.widgets.taskPageBg = self.root:getChildByPath("n39.board_welfare_activity")
  self.widgets.modelview = self.root:getChildByPath("n39.n49")
  self.widgets.skinName1Bg = self.root:getChildByPath("n39.skinName1Bg")
  self.widgets.skinName1 = self.root:getChildByPath("n39.skinName1")
  self.widgets.skinName2Bg = self.root:getChildByPath("n39.skinName2Bg")
  self.widgets.skinName2 = self.root:getChildByPath("n39.skinName2")
  self.widgets.skinName3Bg = self.root:getChildByPath("n39.skinName3Bg")
  self.widgets.skinName3 = self.root:getChildByPath("n39.skinName3")
  self.widgets.progress = self.root:getChildByPath("n39.n35")
  self.widgets.progressbar = self.root:getChildByPath("n39.n35.n33")
  self.widgets.progressText = self.root:getChildByPath("n39.n35.n34")
  self.widgets.claimSkinBtn = self.root:getChildByPath("n39.n54")
  self.widgets.getAllBtn = self.root:getChildByPath("n39.n55")
  self.widgets.getAllBtnRedDot = self.root:getChildByPath("n39.n55.n2")
  self.widgets.getAllBtnNum = self.root:getChildByPath("n39.n55.n3")
  self.widgets.noviceExclusiveBg = self.root:getChildByPath("n39.n11")
  self.widgets.noviceExclusiveText = self.root:getChildByPath("n39.n13")
  self.widgets.receivedIcon1 = self.root:getChildByPath("n39.n56")
  self.widgets.receivedIcon2 = self.root:getChildByPath("n39.n57")
  self.widgets.receivedIcon3 = self.root:getChildByPath("n39.n58")
  self.widgets.txtGetAll = self.widgets.getAllBtn:getChild("title")
  self.widgets.progressTipText = self.root:getChildByPath("n39.n35.n31")
end
