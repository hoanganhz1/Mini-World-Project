local MusicOpCompAutoGen = Class("MusicOpCompAutoGen", ClassList.MiniUICommonNodeClass)
local MusicOpCompCtrl, MusicOpCompModel, MusicOpCompView = GetInst("MiniUIManager"):GetMVC("MusicOpCompAutoGen")

function MusicOpCompAutoGen:init(param)
  if self.firstInit == nil then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("MusicOpCompAutoGen", {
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

function MusicOpCompAutoGen:onShow()
  self.ctrl:Refresh()
end

function MusicOpCompAutoGen:onHide()
  self.ctrl:Reset()
end

function MusicOpCompAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function MusicOpCompCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.musicPlayModeBtn, UIEventType_Click, function(obj, context)
    if self.MusicPlayModeBtnClick then
      self:MusicPlayModeBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.musicPreinstallBtn, UIEventType_Click, function(obj, context)
    if self.MusicPreinstallBtnClick then
      self:MusicPreinstallBtnClick(obj, context)
    end
  end)
end

function MusicOpCompView:GetHandleNodes()
  self.widgets = {}
  self.widgets.musicPlayModeBtn = self.root:getChild("musicPlayModeBtn")
  self.widgets.musicPreinstallBtn = self.root:getChild("musicPreinstallBtn")
  self.widgets.musicPreinstallBtnTips = self.widgets.musicPreinstallBtn:getChild("tips")
end
