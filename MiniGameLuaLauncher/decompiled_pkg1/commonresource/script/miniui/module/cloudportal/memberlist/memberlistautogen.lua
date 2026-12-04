local MemberListAutoGen = Class("MemberListAutoGen", ClassList.MiniUICommonNodeClass)
local MemberListCtrl, MemberListModel, MemberListView = GetInst("MiniUIManager"):GetMVC("MemberListAutoGen")

function MemberListAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("MemberListAutoGen", {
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

function MemberListAutoGen:onShow()
  self.ctrl:Refresh()
end

function MemberListAutoGen:onHide()
  self.ctrl:Reset()
end

function MemberListAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function MemberListCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.playerList, UIEventType_ClickItem, function(obj, context)
    if self.PlayerListClickItem then
      self:PlayerListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.playerList, "GList.itemRenderer", function(comp, idx, obj)
    if self.PlayerListItemRenderer then
      self:PlayerListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.backBtn, UIEventType_Click, function(obj, context)
    if self.BackBtnClick then
      self:BackBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.transferBtn, UIEventType_Click, function(obj, context)
    if self.TransferBtnClick then
      self:TransferBtnClick(obj, context)
    end
  end)
end

function MemberListView:GetHandleNodes()
  self.widgets = {}
  self.widgets.title = self.root:getChildByPath("mainframe.m2_title")
  self.widgets.playerList = self.root:getChildByPath("mainframe.m2_playerList")
  self.widgets.backBtn = self.root:getChildByPath("mainframe.m2_backBtn")
  self.widgets.transferBtn = self.root:getChildByPath("mainframe.m2_transferBtn")
end
