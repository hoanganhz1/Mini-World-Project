local FullMapAndMiniBeansShareAutoGen = Class("FullMapAndMiniBeansShareAutoGen", ClassList.MiniUICommonNodeClass)
local FullMapAndMiniBeansShareCtrl, FullMapAndMiniBeansShareModel, FullMapAndMiniBeansShareView = GetInst("MiniUIManager"):GetMVC("FullMapAndMiniBeansShareAutoGen")

function FullMapAndMiniBeansShareAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("FullMapAndMiniBeansShareAutoGen", {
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

function FullMapAndMiniBeansShareAutoGen:onShow()
  self.ctrl:Refresh()
end

function FullMapAndMiniBeansShareAutoGen:onHide()
  self.ctrl:Reset()
end

function FullMapAndMiniBeansShareAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function FullMapAndMiniBeansShareCtrl:RegisterUIEvents()
end

function FullMapAndMiniBeansShareView:GetHandleNodes()
  self.widgets = {}
  self.widgets.typeCtrl = self.root:getController("m1_typeCtrl")
  self.widgets.back = self.root:getChild("m1_Back")
  self.widgets.authorId = self.root:getChild("m1_AuthorId")
  self.widgets.author = self.root:getChild("m1_Author")
  self.widgets.qrcLabel = self.root:getChild("m2_QrcLabel")
  self.widgets.qrc = self.root:getChild("m1_Qrc")
  self.widgets.shareLeft = self.root:getChild("m2_ShareLeft")
  self.widgets.ico = self.root:getChildByPath("n49.m2_Ico")
  self.widgets.icoFrame = self.root:getChildByPath("n49.m2_IcoFrame")
  self.widgets.shareLabel = self.root:getChild("m2_ShareLabel")
  self.widgets.shareRight = self.root:getChild("m2_ShareRight")
  self.widgets.miniBeansLeft = self.root:getChild("m2_MiniBeansLeft")
  self.widgets.miniBeansRight = self.root:getChild("m2_MiniBeansRight")
  self.widgets.miniBeansLabel = self.root:getChild("m2_MiniBeansLabel")
  self.widgets.titleDesc = self.root:getChild("m2_TitleDesc")
end
