local main_mlbxtrAutoGen = Class("main_mlbxtrAutoGen", ClassList.MiniUICommonNodeClass)
local main_mlbxtrCtrl, main_mlbxtrModel, main_mlbxtrView = GetInst("MiniUIManager"):GetMVC("main_mlbxtrAutoGen")

function main_mlbxtrAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_mlbxtrAutoGen", {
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

function main_mlbxtrAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_mlbxtrAutoGen:onHide()
  self.ctrl:Reset()
end

function main_mlbxtrAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_mlbxtrCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnClose, UIEventType_Click, function(obj, context)
    if self.BtnCloseClick then
      self:BtnCloseClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.missionList, UIEventType_ClickItem, function(obj, context)
    if self.MissionListClickItem then
      self:MissionListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.missionList, "GList.itemRenderer", function(comp, idx, obj)
    if self.MissionListItemRenderer then
      self:MissionListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnEnterMap, UIEventType_Click, function(obj, context)
    if self.BtnEnterMapClick then
      self:BtnEnterMapClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnHelp, UIEventType_Click, function(obj, context)
    if self.BtnHelpClick then
      self:BtnHelpClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n55, UIEventType_Click, function(obj, context)
    if self.N55Click then
      self:N55Click(obj, context)
    end
  end)
end

function main_mlbxtrView:GetHandleNodes()
  self.widgets = {}
  self.widgets.loader_bg = self.root:getChild("m1_loader_bg")
  self.widgets.itemNum = self.root:getChild("m1_ItemNum")
  self.widgets.btnClose = self.root:getChild("m1_btnClose")
  self.widgets.missionList = self.root:getChild("m1_MissionList")
  self.widgets.img_map_newyear = self.root:getChild("m1_img_map_newyear")
  self.widgets.btnEnterMap = self.root:getChild("m1_btnEnterMap")
  self.widgets.btnHelp = self.root:getChild("m1_btnHelp")
  self.widgets.n55 = self.root:getChild("n55")
  self.widgets.ctrl_newbie = self.root:getController("c1")
end
