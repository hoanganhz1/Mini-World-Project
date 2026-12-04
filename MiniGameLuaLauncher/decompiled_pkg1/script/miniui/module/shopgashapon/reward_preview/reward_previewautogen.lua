local Reward_PreviewAutoGen = Class("Reward_PreviewAutoGen", ClassList.MiniUICommonNodeClass)
local Reward_PreviewCtrl, Reward_PreviewModel, Reward_PreviewView = GetInst("MiniUIManager"):GetMVC("Reward_PreviewAutoGen")

function Reward_PreviewAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("Reward_PreviewAutoGen", {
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

function Reward_PreviewAutoGen:onShow()
  self.ctrl:Refresh()
end

function Reward_PreviewAutoGen:onHide()
  self.ctrl:Reset()
end

function Reward_PreviewAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function Reward_PreviewCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_reward, UIEventType_ClickItem, function(obj, context)
    if self.List_rewardClickItem then
      self:List_rewardClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list_reward, "GList.itemRenderer", function(comp, idx, obj)
    if self.List_rewardItemRenderer then
      self:List_rewardItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_details, UIEventType_Click, function(obj, context)
    if self.Btn_detailsClick then
      self:Btn_detailsClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_back, UIEventType_Click, function(obj, context)
    if self.Btn_backClick then
      self:Btn_backClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.avatarLoader, UIEventType_TouchBegin, function(obj, context)
    self:avatarLoaderTouchBegin(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.avatarLoader, UIEventType_TouchMove, function(obj, context)
    self:avatarLoaderTouchMove(obj, context)
  end)
end

function Reward_PreviewView:GetHandleNodes()
  self.root:SetFrameLevel(1012)
  self.widgets = {}
  self.widgets.list_reward = self.root:getChild("list_reward")
  self.widgets.btn_details = self.root:getChild("btn_details")
  self.widgets.btn_back = self.root:getChild("btn_back")
  self.widgets.loader_cheap_bg = self.root:getChild("loader_cheap_bg")
  self.widgets.loader_rewardsbg = self.root:getChild("loader_rewardsbg")
  self.widgets.avatarLoader = self.root:getChild("loader_3D")
  self.widgets.loader_item = self.root:getChild("loader_item")
  self.widgets.leftName = self.root:getChild("title_info01")
  self.widgets.leftDesc = self.root:getChild("title_info02")
  self.widgets.title_loader = self.root:getChild("title_loader")
end
