local GameHallContentPageAutoGen = ClassEx("GameHallContentPageAutoGen", ClassList.MiniUICommonNodeClass)
local GameHallContentPageCtrl, GameHallContentPageModel, GameHallContentPageView = GetInst("MiniUIManager"):GetMVC("GameHallContentPageAutoGen")

function GameHallContentPageAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("GameHallContentPageAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:LoadControllers()
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function GameHallContentPageAutoGen:onShow(showingData)
  self.ctrl:Refresh(showingData)
end

function GameHallContentPageAutoGen:onHide()
  self.ctrl:Reset()
end

function GameHallContentPageAutoGen:onPause()
  self.ctrl:onPause()
end

function GameHallContentPageAutoGen:onRemove(removeObj)
  self.ctrl:Reset()
  if removeObj and not tolua.isnull(self.ctrl.view.root) then
    self.ctrl.view.root:removeFromParent()
  end
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function GameHallContentPageAutoGen:GetCfgToken()
  return self.ctrl:GetCfgToken()
end

function GameHallContentPageCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_title, UIEventType_ClickItem, function(obj, context)
    if self.List_titleClickItem then
      self:List_titleClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list_title, "GList.itemRenderer", function(comp, idx, obj)
    if self.List_titleItemRenderer then
      self:List_titleItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_page, UIEventType_ClickItem, function(obj, context)
    if self.List_pageClickItem then
      self:List_pageClickItem(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_search, UIEventType_Click, function(obj, context)
    if self.Btn_searchClick then
      self:Btn_searchClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_create, UIEventType_Click, function(obj, context)
    if self.Btn_createClick then
      self:Btn_createClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_team, UIEventType_Click, function(obj, context)
    if self.Btn_teamClick then
      self:Btn_teamClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_scan, UIEventType_Click, function(obj, context)
    if self.btn_scanClick then
      self:btn_scanClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.controllers.tab, UIEventType_Changed, function(obj, context)
    if self.ControllerTab_OnChanged then
      self:ControllerTab_OnChanged(self.controllers.tab:getSelectedIndex())
    end
  end)
end

function GameHallContentPageCtrl:LoadControllers()
  self.controllers = {}
  self.controllers.tab = self.view.root:getController("tab")
end

function GameHallContentPageView:GetHandleNodes()
  self.widgets = {}
  self.widgets.list_title = self.root:getChild("list_title")
  self.widgets.list_page = self.root:getChild("list_page")
  self.widgets.btn_create = self.root:getChild("btn_create")
  self.widgets.btn_team = self.root:getChild("btn_team")
  self.widgets.btn_search = self.root:getChild("btn_search")
  self.widgets.btn_scan = self.root:getChild("btn_scan")
  self.guideTarget = {}
  self.guideTarget.CreateRoom = self.widgets.btn_create
end

function GameHallContentPageView:getGuideTargetNode(guideId)
  if guideId == EGuideId.Multi_Focus_CreateRoom_V2 then
    return self.guideTarget.CreateRoom
  end
end

function GameHallContentPageCtrl:getGuideTargetNode(guideId)
  return self.view:getGuideTargetNode(guideId)
end
