local localTestToolAutoGen = Class("localTestToolAutoGen", ClassList.MiniUICommonNodeClass)
local localTestToolCtrl, localTestToolModel, localTestToolView = GetInst("MiniUIManager"):GetMVC("localTestToolAutoGen")

function localTestToolAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("localTestToolAutoGen", {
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

function localTestToolAutoGen:onShow()
  self.ctrl:Refresh()
end

function localTestToolAutoGen:onHide()
  self.ctrl:Reset()
end

function localTestToolAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function localTestToolCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_close, UIEventType_Click, function(obj, context)
    if self.M_closeClick then
      self:M_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_run, UIEventType_Click, function(obj, context)
    if self.M_runClick then
      self:M_runClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_clear, UIEventType_Click, function(obj, context)
    if self.M_clearClick then
      self:M_clearClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_paste, UIEventType_Click, function(obj, context)
    if self.M_pasteClick then
      self:M_pasteClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_social, UIEventType_Click, function(obj, context)
    if self.M_socialClick then
      self:M_socialClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_team, UIEventType_Click, function(obj, context)
    if self.M_teamClick then
      self:M_teamClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_mm, UIEventType_Click, function(obj, context)
    local pos = self.view.widgets.comp:getPosition()
    pos.x = -1 * pos.x - 1000
    self.view.widgets.comp:setPosition(pos.x, pos.y)
  end)
end

function localTestToolView:GetHandleNodes()
  self.widgets = {}
  self.widgets.m_mm = self.root:getChild("m_mm")
  self.widgets.m_close = self.root:getChild("m_close")
  self.widgets.comp = self.root:getChild("comp")
  self.widgets.m_run = self.widgets.comp:getChild("m_run")
  self.widgets.m_clear = self.widgets.comp:getChild("m_clear")
  self.widgets.m_social = self.widgets.comp:getChild("m_social")
  self.widgets.m_team = self.widgets.comp:getChild("m_team")
  self.widgets.m_paste = self.widgets.comp:getChild("m_paste")
  self.widgets.m_input = self.widgets.comp:getChild("n11"):getChild("m_input")
  self.widgets.m_tips = self.widgets.comp:getChild("n12"):getChild("m_input")
end
