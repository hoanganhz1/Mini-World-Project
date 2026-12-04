local mian_cardActivateAutoGen = Class("mian_cardActivateAutoGen", ClassList.MiniUICommonNodeClass)
local mian_cardActivateCtrl, mian_cardActivateModel, mian_cardActivateView = GetInst("MiniUIManager"):GetMVC("mian_cardActivateAutoGen")

function mian_cardActivateAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("mian_cardActivateAutoGen", {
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

function mian_cardActivateAutoGen:onShow()
  self.ctrl:Refresh()
end

function mian_cardActivateAutoGen:onHide()
  self.ctrl:Reset()
end

function mian_cardActivateAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function mian_cardActivateCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_goto, UIEventType_Click, function(obj, context)
    if self.Btn_gotoClick then
      self:Btn_gotoClick(obj, context)
    end
  end)
end

function mian_cardActivateView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_goto = self.root:getChild("btn_goto")
  self.widgets.loader_bg = self.root:getChild("loader_bg")
  self.widgets.loader_frame = self.root:getChild("loader_frame")
  self.widgets.award_tips = self.root:getChild("award_tips")
  self.widgets.award_bg_1 = self.root:getChildByPath("award_1.loader_bg")
  self.widgets.award_icon_1 = self.root:getChildByPath("award_1.loader_icon")
  self.widgets.award_num_1 = self.root:getChildByPath("award_1.label_count")
  self.widgets.award_bg_2 = self.root:getChildByPath("award_2.loader_bg")
  self.widgets.award_icon_2 = self.root:getChildByPath("award_2.loader_icon")
  self.widgets.award_num_2 = self.root:getChildByPath("award_2.label_count")
end
