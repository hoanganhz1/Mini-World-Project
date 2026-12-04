local main_speed_dating_loadingAutoGen = Class("main_speed_dating_loadingAutoGen", ClassList.MiniUICommonNodeClass)
local main_speed_dating_loadingCtrl, main_speed_dating_loadingModel, main_speed_dating_loadingView = GetInst("MiniUIManager"):GetMVC("main_speed_dating_loadingAutoGen")

function main_speed_dating_loadingAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_speed_dating_loadingAutoGen", {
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

function main_speed_dating_loadingAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_speed_dating_loadingAutoGen:onHide()
  self.ctrl:Reset()
end

function main_speed_dating_loadingAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_speed_dating_loadingCtrl:RegisterUIEvents()
end

function main_speed_dating_loadingView:GetHandleNodes()
  self.widgets = {}
  self.widgets.loader_loading = self.root:getChild("m1_loader_loading")
  self.widgets.loading = self.root:getChildByPath("img_loading.m2_loading")
end
