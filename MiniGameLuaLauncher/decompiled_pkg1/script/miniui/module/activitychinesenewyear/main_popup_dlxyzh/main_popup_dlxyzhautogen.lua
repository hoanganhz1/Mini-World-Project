local main_popup_dlxyzhAutoGen = Class("main_popup_dlxyzhAutoGen", ClassList.MiniUICommonNodeClass)
local main_popup_dlxyzhCtrl, main_popup_dlxyzhModel, main_popup_dlxyzhView = GetInst("MiniUIManager"):GetMVC("main_popup_dlxyzhAutoGen")

function main_popup_dlxyzhAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_popup_dlxyzhAutoGen", {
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

function main_popup_dlxyzhAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_popup_dlxyzhAutoGen:onHide()
  self.ctrl:Reset()
end

function main_popup_dlxyzhAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_popup_dlxyzhCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.frameClosebtn, UIEventType_Click, function(obj, context)
    if self.FrameClosebtnClick then
      self:FrameClosebtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_lightup, UIEventType_Click, function(obj, context)
    if self.Btn_lightupClick then
      self:Btn_lightupClick(obj, context)
    end
  end)
end

function main_popup_dlxyzhView:GetHandleNodes()
  self.widgets = {}
  self.widgets.frameClosebtn = self.root:getChildByPath("frame.closebtn")
  self.widgets.btn_lightup = self.root:getChild("btn_lightup")
  self.widgets.fireNum = self.widgets.btn_lightup:getChild("r_title_number")
  self.widgets.fireNumRed = self.widgets.btn_lightup:getChild("r_title_number_red")
  self.widgets.icon = self.root:getChild("loader_item")
  self.widgets.awardNum = self.root:getChild("r_title_number1")
end
