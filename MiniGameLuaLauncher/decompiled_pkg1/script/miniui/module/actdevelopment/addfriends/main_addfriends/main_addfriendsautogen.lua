local main_addfriendsAutoGen = Class("main_addfriendsAutoGen", ClassList.MiniUICommonNodeClass)
local main_addfriendsCtrl, main_addfriendsModel, main_addfriendsView = GetInst("MiniUIManager"):GetMVC("main_addfriendsAutoGen")

function main_addfriendsAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_addfriendsAutoGen", {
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

function main_addfriendsAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_addfriendsAutoGen:onHide()
  self.ctrl:Reset()
end

function main_addfriendsAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_addfriendsCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.frame_boardCloseBtn, UIEventType_Click, function(obj, context)
    if self.Frame_boardCloseBtnClick then
      self:Frame_boardCloseBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.frame_board_backflowCloseBtn, UIEventType_Click, function(obj, context)
    if self.Frame_board_backflowCloseBtnClick then
      self:Frame_board_backflowCloseBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.frame_board_stateCloseBtn, UIEventType_Click, function(obj, context)
    if self.Frame_board_stateCloseBtnClick then
      self:Frame_board_stateCloseBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.copyInputBtn, UIEventType_Click, function(obj, context)
    if self.CopyInputBtnClick then
      self:CopyInputBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.checkBox, UIEventType_Click, function(obj, context)
    if self.CheckBoxClick then
      self:CheckBoxClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.qqBtn, UIEventType_Click, function(obj, context)
    if self.QqBtnClick then
      self:QqBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.wxBtn, UIEventType_Click, function(obj, context)
    if self.WxBtnClick then
      self:WxBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_green01, UIEventType_Click, function(obj, context)
    if self.Btn_green01Click then
      self:Btn_green01Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_yellow01, UIEventType_Click, function(obj, context)
    if self.Btn_yellow01Click then
      self:Btn_yellow01Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_green02, UIEventType_Click, function(obj, context)
    if self.Btn_green02Click then
      self:Btn_green02Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_yellow03, UIEventType_Click, function(obj, context)
    if self.Btn_yellow03Click then
      self:Btn_yellow03Click(obj, context)
    end
  end)
end

function main_addfriendsView:GetHandleNodes()
  self.widgets = {}
  self.widgets.frame_boardCloseBtn = self.root:getChildByPath("frame_board.closeBtn")
  self.widgets.frame_board_backflowCloseBtn = self.root:getChildByPath("frame_board_backflow.closeBtn")
  self.widgets.frame_board_stateCloseBtn = self.root:getChildByPath("frame_board_state.closeBtn")
  self.widgets.copyInputBtn = self.root:getChild("copyInputBtn")
  self.widgets.checkBox = self.root:getChild("checkBox")
  self.widgets.qqBtn = self.root:getChild("qqBtn")
  self.widgets.wxBtn = self.root:getChild("wxBtn")
  self.widgets.btn_green01 = self.root:getChild("btn_green01")
  self.widgets.btn_yellow01 = self.root:getChild("btn_yellow01")
  self.widgets.btn_green02 = self.root:getChild("btn_green02")
  self.widgets.btn_yellow03 = self.root:getChild("btn_yellow03")
end
