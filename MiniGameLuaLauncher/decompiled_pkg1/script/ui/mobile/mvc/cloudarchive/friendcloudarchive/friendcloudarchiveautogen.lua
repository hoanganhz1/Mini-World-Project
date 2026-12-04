local FriendCloudArchiveAutoGen = Class("FriendCloudArchiveAutoGen", ClassList.MiniUICommonNodeClass)
local FriendCloudArchiveCtrl, FriendCloudArchiveModel, FriendCloudArchiveView = GetInst("MiniUIManager"):GetMVC("FriendCloudArchiveAutoGen")

function FriendCloudArchiveAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("FriendCloudArchiveAutoGen", {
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
  self.enableEscapeClose = true
end

function FriendCloudArchiveAutoGen:onShow()
  self.ctrl:Refresh()
end

function FriendCloudArchiveAutoGen:onHide()
  if self.ctrl then
    self.ctrl:Reset()
  end
end

function FriendCloudArchiveAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end
