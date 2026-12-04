local KeyDescriptionFramePageAutoGen = Class("KeyDescriptionFramePageAutoGen", ClassList.MiniUICommonNodeClass)
local KeyDescriptionFramePageCtrl, KeyDescriptionFramePageModel, KeyDescriptionFramePageView = GetInst("MiniUIManager"):GetMVC("KeyDescriptionFramePageAutoGen")

function KeyDescriptionFramePageAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("KeyDescriptionFramePageAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
    self.ctrl.view.widgets.pageName:setText(GenerateUBBStr(GetS(4958)))
    self.ctrl.view.widgets.text1:setText(GenerateUBBStr(GetS(4959)))
    self.ctrl.view.widgets.text2:setText(GenerateUBBStr(GetS(4966)))
    self.ctrl.view.widgets.text3:setText(GenerateUBBStr(GetS(4967)))
    self.ctrl.view.widgets.text4:setText(GenerateUBBStr(GetS(4968)))
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function KeyDescriptionFramePageAutoGen:onShow()
  self.ctrl:ResizeMask()
  self.ctrl:Refresh()
end

function KeyDescriptionFramePageAutoGen:onHide()
  self.ctrl:Reset()
end

function KeyDescriptionFramePageAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function KeyDescriptionFramePageCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_Close, UIEventType_Click, function(obj, context)
    AccelKey_F1()
  end)
end

function KeyDescriptionFramePageView:GetHandleNodes()
  self.widgets = {}
  self.widgets.BackGround = self.root:getChild("bg_BackGround")
  self.widgets.btn_Close = self.root:getChild("btn_Close")
  self.widgets.pageName = self.root:getChild("lbl_PageName")
  self.widgets.text1 = self.root:getChild("rbl_Text1")
  self.widgets.text2 = self.root:getChild("rbl_Text2")
  self.widgets.text3 = self.root:getChild("rbl_Text3")
  self.widgets.text4 = self.root:getChild("rbl_Text4")
end

function KeyDescriptionFramePageCtrl:ResizeMask()
  local scence = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  local width = scence:getWidth()
  local height = scence:getHeight()
  self.view.widgets.BackGround:setWidth(width)
  self.view.widgets.BackGround:setHeight(height)
end
