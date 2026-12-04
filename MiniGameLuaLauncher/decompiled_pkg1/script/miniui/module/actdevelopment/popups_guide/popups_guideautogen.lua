local popups_guideAutoGen = Class("popups_guideAutoGen", ClassList.MiniUICommonNodeClass)
local popups_guideCtrl, popups_guideModel, popups_guideView = GetInst("MiniUIManager"):GetMVC("popups_guideAutoGen")

function popups_guideAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("popups_guideAutoGen", {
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

function popups_guideAutoGen:onShow()
  self.ctrl:Refresh()
end

function popups_guideAutoGen:onHide()
  self.ctrl:Reset()
end

function popups_guideAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function popups_guideCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_adventure, UIEventType_Click, function(obj, context)
    if self.Btn_adventureClick then
      self:Btn_adventureClick(obj, context)
    end
  end)
end

function popups_guideView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_adventure = self.root:getChild("btn_adventure")
  self.widgets.btn_txt = self.widgets.btn_adventure:getChildByPath("n1")
  self.widgets.text_title = self.root:getChild("text_title")
  self.widgets.text_content = self.root:getChild("text_content")
  self.widgets.loader_letter = self.root:getChild("loader_letter")
end
