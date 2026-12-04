local MidiMusicAutoGen = Class("MidiMusicAutoGen", ClassList.MiniUICommonNodeClass)
local MidiMusicCtrl, MidiMusicModel, MidiMusicView = GetInst("MiniUIManager"):GetMVC("MidiMusicAutoGen")

function MidiMusicAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("MidiMusicAutoGen", {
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

function MidiMusicAutoGen:onShow()
  self.ctrl:Refresh()
end

function MidiMusicAutoGen:onHide()
  self.ctrl:Reset()
end

function MidiMusicAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function MidiMusicCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_TopButtonClose, UIEventType_Click, function(obj, context)
    if self.M_TopButtonCloseClick then
      self:M_TopButtonCloseClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_listMidiList, UIEventType_ClickItem, function(obj, context)
    if self.M_listMidiListClickItem then
      self:M_listMidiListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.m_listMidiList, "GList.itemRenderer", function(comp, idx, obj)
    if self.M_listMidiListItemRenderer then
      self:M_listMidiListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_PlayingPlay, UIEventType_Click, function(obj, context)
    if self.M_PlayingPlayClick then
      self:M_PlayingPlayClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_buttomPlay, UIEventType_Click, function(obj, context)
    if self.M_buttomPlayClick then
      self:M_buttomPlayClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_Add, UIEventType_Click, function(obj, context)
    if self.M_AddClick then
      self:M_AddClick(obj, context)
    end
  end)
end

function MidiMusicView:GetHandleNodes()
  self.widgets = {}
  self.widgets.m_TopButtonClose = self.root:getChildByPath("m_Top.buttonClose")
  self.widgets.m_listMidiList = self.root:getChildByPath("m_list.midiList")
  self.widgets.m_PlayingPlay = self.root:getChildByPath("m_Playing.play")
  self.widgets.m_buttomPlay = self.root:getChildByPath("m_buttom.play")
  self.widgets.m_Add = self.root:getChild("m_Add")
end
