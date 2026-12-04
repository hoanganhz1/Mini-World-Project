local main_speed_datingAutoGen = Class("main_speed_datingAutoGen", ClassList.MiniUICommonNodeClass)
local main_speed_datingCtrl, main_speed_datingModel, main_speed_datingView = GetInst("MiniUIManager"):GetMVC("main_speed_datingAutoGen")

function main_speed_datingAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_speed_datingAutoGen", {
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

function main_speed_datingAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_speed_datingAutoGen:onHide()
  self.ctrl:Reset()
end

function main_speed_datingAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_speed_datingCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_return, UIEventType_Click, function(obj, context)
    if self.Btn_returnClick then
      self:Btn_returnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_quick_match, UIEventType_Click, function(obj, context)
    if self.Btn_quick_matchClick then
      self:Btn_quick_matchClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.checked1, UIEventType_Click, function(obj, context)
    if self.Checked1Click then
      self:Checked1Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.checked2, UIEventType_Click, function(obj, context)
    if self.Checked2Click then
      self:Checked2Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.checked3, UIEventType_Click, function(obj, context)
    if self.Checked3Click then
      self:Checked3Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.checked4, UIEventType_Click, function(obj, context)
    if self.Checked4Click then
      self:Checked4Click(obj, context)
    end
  end)
end

function main_speed_datingView:GetHandleNodes()
  self.widgets = {}
  self.widgets.loader_bg_speed_dating = self.root:getChild("m1_loader_bg_speed_dating")
  self.widgets.loader_img_bg_card = self.root:getChild("m1_loader_img_bg_card")
  self.widgets.btn_return = self.root:getChild("btn_return")
  self.widgets.title_quantity = self.root:getChild("m1_title_quantity")
  self.widgets.btn_quick_match = self.root:getChild("btn_quick_match")
  self.widgets.loader_amusement_park = self.root:getChild("m1_loader_amusement_park")
  self.widgets.checked1 = self.root:getChild("m1_checked1")
  self.widgets.loader_camping = self.root:getChild("m1_loader_camping")
  self.widgets.checked2 = self.root:getChild("m1_checked2")
  self.widgets.loader_school = self.root:getChild("m1_loader_school")
  self.widgets.checked3 = self.root:getChild("m1_checked3")
  self.widgets.loader_lawn_festival = self.root:getChild("m1_loader_lawn_festival")
  self.widgets.checked4 = self.root:getChild("m1_checked4")
end
