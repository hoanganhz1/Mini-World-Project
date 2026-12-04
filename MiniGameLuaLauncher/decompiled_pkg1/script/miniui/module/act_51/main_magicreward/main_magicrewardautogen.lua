local main_magicRewardAutoGen = Class("main_magicRewardAutoGen", ClassList.MiniUICommonNodeClass)
local main_magicRewardCtrl, main_magicRewardModel, main_magicRewardView = GetInst("MiniUIManager"):GetMVC("main_magicRewardAutoGen")

function main_magicRewardAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_magicRewardAutoGen", {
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

function main_magicRewardAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_magicRewardAutoGen:onHide()
  self.ctrl:Reset()
end

function main_magicRewardAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_magicRewardCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_yellow_confirm, UIEventType_Click, function(obj, context)
    if self.Btn_yellow_confirmClick then
      self:Btn_yellow_confirmClick(obj, context)
    end
  end)
end

function main_magicRewardView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_yellow_confirm = self.root:getChild("btn_yellow_confirm")
  self.widgets.loader_props = self.root:getChild("loader_props")
  self.widgets.title_amount = self.root:getChild("title_amount")
  self.widgets.title_propsname = self.root:getChild("title_props_name")
end
