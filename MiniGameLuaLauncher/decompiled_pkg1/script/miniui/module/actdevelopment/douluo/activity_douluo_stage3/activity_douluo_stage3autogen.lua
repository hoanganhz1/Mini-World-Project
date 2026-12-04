local activity_douluo_stage3AutoGen = Class("activity_douluo_stage3AutoGen", ClassList.MiniUICommonNodeClass)
local activity_douluo_stage3Ctrl, activity_douluo_stage3Model, activity_douluo_stage3View = GetInst("MiniUIManager"):GetMVC("activity_douluo_stage3AutoGen")

function activity_douluo_stage3AutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("activity_douluo_stage3AutoGen", {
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

function activity_douluo_stage3AutoGen:onShow()
  self.ctrl:Refresh()
end

function activity_douluo_stage3AutoGen:onHide()
  self.ctrl:Reset()
end

function activity_douluo_stage3AutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function activity_douluo_stage3Ctrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_video, UIEventType_Click, function(obj, context)
    if self.Btn_videoClick then
      self:Btn_videoClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_game, UIEventType_Click, function(obj, context)
    if self.Btn_gameClick then
      self:Btn_gameClick(obj, context)
    end
  end)
end

function activity_douluo_stage3View:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_video = self.root:getChild("btn_video")
  self.widgets.time = self.root:getChild("m1_time")
  self.widgets.x = self.root:getChild("m1_x")
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.btn_game = self.root:getChild("btn_game")
  self.widgets.image_title = self.root:getChild("image_title")
end
