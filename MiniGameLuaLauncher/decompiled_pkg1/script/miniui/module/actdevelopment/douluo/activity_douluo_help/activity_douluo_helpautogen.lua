local activity_douluo_helpAutoGen = Class("activity_douluo_helpAutoGen", ClassList.MiniUICommonNodeClass)
local activity_douluo_helpCtrl, activity_douluo_helpModel, activity_douluo_helpView = GetInst("MiniUIManager"):GetMVC("activity_douluo_helpAutoGen")

function activity_douluo_helpAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("activity_douluo_helpAutoGen", {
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

function activity_douluo_helpAutoGen:onShow()
  self.ctrl:Refresh()
end

function activity_douluo_helpAutoGen:onHide()
  self.ctrl:Reset()
end

function activity_douluo_helpAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function activity_douluo_helpCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.frameClosebtn, UIEventType_Click, function(obj, context)
    if self.FrameClosebtnClick then
      self:FrameClosebtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_yellow, UIEventType_Click, function(obj, context)
    if self.Btn_yellowClick then
      self:Btn_yellowClick(obj, context)
    end
  end)
end

function activity_douluo_helpView:GetHandleNodes()
  self.widgets = {}
  self.widgets.frameClosebtn = self.root:getChildByPath("frame.closebtn")
  self.widgets.content = self.root:getChild("m1_content")
  self.widgets.btn_yellow = self.root:getChild("btn_yellow")
end
