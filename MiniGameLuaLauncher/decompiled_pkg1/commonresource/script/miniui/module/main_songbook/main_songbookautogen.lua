local main_songbookAutoGen = Class("main_songbookAutoGen", ClassList.MiniUICommonNodeClass)
local main_songbookCtrl, main_songbookModel, main_songbookView = GetInst("MiniUIManager"):GetMVC("main_songbookAutoGen")

function main_songbookAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_songbookAutoGen", {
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

function main_songbookAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_songbookAutoGen:onHide()
  self.ctrl:Reset()
end

function main_songbookAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_songbookCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.frameCloseBtn, UIEventType_Click, function(obj, context)
    if self.FrameCloseBtnClick then
      self:FrameCloseBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.leftListView, UIEventType_ClickItem, function(obj, context)
    if self.List0ClickItem then
      self:List0ClickItem(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.frameCloseButton, UIEventType_Click, function(obj, context)
    if self.FrameCloseButtonClick then
      self:FrameCloseButtonClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.frame7TitleN16, UIEventType_Click, function(obj, context)
    if self.Frame7TitleN16Click then
      self:Frame7TitleN16Click(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list0, "GList.itemRenderer", function(comp, idx, obj)
    if self.List0ItemRenderer then
      self:List0ItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn0, UIEventType_Click, function(obj, context)
    if self.Btn0Click then
      self:Btn0Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.randomBtn, UIEventType_Click, function(obj, context)
    if self.randomClick then
      self:randomClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n29, UIEventType_Click, function(obj, context)
    if self.tipsClick then
      self:tipsClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn29, UIEventType_Click, function(obj, context)
    if self.ResourceCenterClick then
      self:ResourceCenterClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn1, UIEventType_Click, function(obj, context)
    if self.okBtnClick then
      self:okBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n15, UIEventType_Click, function(obj, context)
    if self.TipsBtnClick then
      self:TipsBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.listView, UIEventType_ClickItem, function(obj, context)
    if self.CenterListViewlickItem then
      self:CenterListViewlickItem(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.leftListView, UIEventType_ClickItem, function(obj, context)
    if self.LeftListViewlickItem then
      self:LeftListViewlickItem(obj, context)
    end
  end)
end

function main_songbookView:GetHandleNodes()
  self.widgets = {}
  self.widgets.frameCloseBtn = self.root:getChildByPath("frame7.title.btn")
  self.widgets.frame7TitleN16 = self.root:getChildByPath("frame7.title.n16")
  self.widgets.tipsBtn = self.root:getChildByPath("n15.n13")
  self.widgets.tips = self.root:getChild("n24")
  self.widgets.tips2 = self.root:getChild("n30")
  self.widgets.leftListView = self.root:getChild("list0")
  self.widgets.btn0 = self.root:getChild("btn0")
  self.widgets.randomBtn = self.root:getChild("btn30")
  self.widgets.randomCtrl = self.widgets.randomBtn:getController("button")
  self.widgets.n29 = self.root:getChild("n29")
  self.widgets.btn29 = self.root:getChild("btn29")
  self.widgets.btn1 = self.root:getChild("btn1")
  self.widgets.n15 = self.root:getChild("n15")
  self.widgets.listView = self.root:getChild("n22")
  self.widgets.title = self.root:getChildByPath("frame7.title.title")
  self.widgets.n7 = self.root:getChild("n7")
  self.widgets.n9 = self.root:getChild("n9")
  self.widgets.n10 = self.root:getChild("n10")
  self.widgets.n11 = self.root:getChild("n11")
  self.widgets.n12 = self.root:getChildByPath("n15.n12")
  self.widgets.n31 = self.root:getChildByPath("n24.n31")
end
