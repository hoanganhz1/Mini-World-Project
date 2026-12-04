local main_postcardAutoGen = Class("main_postcardAutoGen", ClassList.MiniUICommonNodeClass)
local main_postcardCtrl, main_postcardModel, main_postcardView = GetInst("MiniUIManager"):GetMVC("main_postcardAutoGen")

function main_postcardAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_postcardAutoGen", {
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

function main_postcardAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_postcardAutoGen:onHide()
  self.ctrl:Reset()
end

function main_postcardAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_postcardCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_start, UIEventType_Click, function(obj, context)
    if self.Btn_startClick then
      self:Btn_startClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_detail, UIEventType_Click, function(obj, context)
    if self.Btn_detailClick then
      self:Btn_detailClick(obj, context)
    end
  end)
end

function main_postcardView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.btn_start = self.root:getChild("n9")
  self.widgets.btn_detail = self.root:getChild("n12")
  self.widgets.mapIco = self.root:getChildByPath("mapIco")
  self.widgets.avatar = self.root:getChildByPath("avatar")
  self.widgets.nickname = self.root:getChildByPath("nickname")
  self.widgets.content = self.root:getChildByPath("content")
end
