local newSleepNoticeFrameAutoGen = Class("newSleepNoticeFrameAutoGen", ClassList.MiniUICommonNodeClass)
local newSleepNoticeFrameCtrl, newSleepNoticeFrameModel, newSleepNoticeFrameView = GetInst("MiniUIManager"):GetMVC("newSleepNoticeFrameAutoGen")

function newSleepNoticeFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("newSleepNoticeFrameAutoGen", {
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
  self.m_timer = nil
  
  local function __update()
    self.ctrl:Start()
  end
  
  self.m_timer = GetInst("MiniUIScheduler"):regPrivate(self.root, __update, 0.5, -1, nil, false)
end

function newSleepNoticeFrameAutoGen:onShow()
  self.ctrl:Refresh()
end

function newSleepNoticeFrameAutoGen:onHide()
  self.ctrl:Reset()
end

function newSleepNoticeFrameAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
  GetInst("MiniUIScheduler"):unreg(self.m_timer)
end

function newSleepNoticeFrameCtrl:RegisterUIEvents()
end

function newSleepNoticeFrameView:GetHandleNodes()
  self.widgets = {}
end
