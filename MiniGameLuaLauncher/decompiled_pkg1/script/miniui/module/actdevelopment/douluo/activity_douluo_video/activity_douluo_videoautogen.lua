local activity_douluo_videoAutoGen = Class("activity_douluo_videoAutoGen", ClassList.MiniUICommonNodeClass)
local activity_douluo_videoCtrl, activity_douluo_videoModel, activity_douluo_videoView = GetInst("MiniUIManager"):GetMVC("activity_douluo_videoAutoGen")

function activity_douluo_videoAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("activity_douluo_videoAutoGen", {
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

function activity_douluo_videoAutoGen:onShow()
  self.ctrl:Refresh()
end

function activity_douluo_videoAutoGen:onHide()
  self.ctrl:Reset()
end

function activity_douluo_videoAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function activity_douluo_videoCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_play, UIEventType_Click, function(obj, context)
    if self.Btn_playClick then
      self:Btn_playClick(obj, context)
    end
  end)
end

function activity_douluo_videoView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.btn_play = self.root:getChild("btn_play")
  self.widgets.loader_video = self.root:getChild("loader_video")
  self.widgets.title = self.root:getChild("title_info01")
end
