local newbie_beLost_v13AutoGen = Class("newbie_beLost_v13AutoGen", ClassList.MiniUICommonNodeClass)
local newbie_beLost_v13Ctrl, newbie_beLost_v13Model, newbie_beLost_v13View = GetInst("MiniUIManager"):GetMVC("newbie_beLost_v13AutoGen")

function newbie_beLost_v13AutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("newbie_beLost_v13AutoGen", {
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

function newbie_beLost_v13AutoGen:onShow()
  self.ctrl:Refresh()
end

function newbie_beLost_v13AutoGen:onHide()
  self.ctrl:Reset()
end

function newbie_beLost_v13AutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function newbie_beLost_v13Ctrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnStartGame, UIEventType_Click, function(obj, context)
    if self.BtnStartGameClick then
      self:BtnStartGameClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnClose, UIEventType_Click, function(obj, context)
    if self.BtnCloseClick then
      self:BtnCloseClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_later, UIEventType_Click, function(obj, context)
    if self.Btn_laterClick then
      self:Btn_laterClick(obj, context)
    end
  end)
end

function newbie_beLost_v13View:GetHandleNodes()
  self.widgets = {}
  self.widgets.btnStartGame = self.root:getChild("btnStartGame")
  self.widgets.btnClose = self.root:getChild("btnClose")
  self.widgets.btn_later = self.root:getChild("Btn_later")
  self.widgets.loader_reward_borad = self.root:getChild("loader_reward_borad")
  self.widgets.loader_role = self.root:getChild("loader_role")
  self.widgets.text_title = self.root:getChild("text_title")
  self.widgets.text_content = self.root:getChild("text_content")
end
