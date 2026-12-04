local newbie_reward_v13AutoGen = Class("newbie_reward_v13AutoGen", ClassList.MiniUICommonNodeClass)
local newbie_reward_v13Ctrl, newbie_reward_v13Model, newbie_reward_v13View = GetInst("MiniUIManager"):GetMVC("newbie_reward_v13AutoGen")

function newbie_reward_v13AutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("newbie_reward_v13AutoGen", {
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

function newbie_reward_v13AutoGen:onShow()
  self.ctrl:Refresh()
end

function newbie_reward_v13AutoGen:onHide()
  self.ctrl:Reset()
end

function newbie_reward_v13AutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function newbie_reward_v13Ctrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.frameBtn_close, UIEventType_Click, function(obj, context)
    if self.frameBtn_closeClick then
      self:frameBtn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_role, UIEventType_ClickItem, function(obj, context)
    if self.list_roleClickItem then
      self:list_roleClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list_role, "GList.itemRenderer", function(comp, idx, obj)
    if self.list_roleItemRenderer then
      self:list_roleItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnGet, UIEventType_Click, function(obj, context)
    if self.BtnGetClick then
      self:BtnGetClick(obj, context)
    end
  end)
end

function newbie_reward_v13View:GetHandleNodes()
  self.widgets = {}
  self.widgets.frameBtn_close = self.root:getChildByPath("frame.btn_close")
  self.widgets.board_welfare = self.root:getChild("m1_board_welfare")
  self.widgets.list_role = self.root:getChild("list_role")
  self.widgets.btnGet = self.root:getChild("btnGet")
  self.widgets.lb_title = self.root:getChild("lb_title")
end
