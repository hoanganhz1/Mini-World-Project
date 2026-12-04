local FullMapDescShareAutoGen = Class("FullMapDescShareAutoGen", ClassList.MiniUICommonNodeClass)
local FullMapDescShareCtrl, FullMapDescShareModel, FullMapDescShareView = GetInst("MiniUIManager"):GetMVC("FullMapDescShareAutoGen")

function FullMapDescShareAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("FullMapDescShareAutoGen", {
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

function FullMapDescShareAutoGen:onShow()
  self.ctrl:Refresh()
end

function FullMapDescShareAutoGen:onHide()
  self.ctrl:Reset()
end

function FullMapDescShareAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function FullMapDescShareCtrl:RegisterUIEvents()
end

function FullMapDescShareView:GetHandleNodes()
  self.widgets = {}
  self.widgets.author = self.root:getChildByPath("n52.m2_Author")
  self.widgets.authorId = self.root:getChildByPath("n52.m2_AuthorId")
  self.widgets.qrc = self.root:getChildByPath("n52.m2_Qrc")
  self.widgets.qrcLabel = self.root:getChildByPath("n52.m2_QrcLabel")
  self.widgets.ico = self.root:getChildByPath("n52.n81.m2_Ico")
  self.widgets.icoFrame = self.root:getChildByPath("n52.n81.m2_IcoFrame")
  self.widgets.style = self.root:getChildByPath("n52.n82"):getController("m2_style")
  self.widgets.map = self.root:getChildByPath("n52.n82.m2_Map")
  self.widgets.mapIco = self.root:getChildByPath("n52.n82.m2_MapIco")
  self.widgets.like = self.root:getChildByPath("n52.n82.m2_like")
  self.widgets.likeLeft = self.root:getChildByPath("n52.n82.m2_title1")
  self.widgets.likeRight = self.root:getChildByPath("n52.n82.m2_title2")
  self.widgets.down = self.root:getChildByPath("n52.n82.m2_down")
  self.widgets.shareLeft = self.root:getChildByPath("n52.n82.n95")
  self.widgets.shareRight = self.root:getChildByPath("n52.n82.n97")
end
