local DataCenterWorkDetailAutoGen = Class("DataCenterWorkDetailAutoGen", ClassList.MiniUICommonNodeClass)
local DataCenterWorkDetailCtrl, DataCenterWorkDetailModel, DataCenterWorkDetailView = GetInst("MiniUIManager"):GetMVC("DataCenterWorkDetailAutoGen")

function DataCenterWorkDetailAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("DataCenterWorkDetailAutoGen", {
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

function DataCenterWorkDetailAutoGen:onShow()
  self.ctrl:Refresh()
end

function DataCenterWorkDetailAutoGen:onHide()
  self.ctrl:Reset()
end

function DataCenterWorkDetailAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function DataCenterWorkDetailCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_btnReturn, UIEventType_Click, function(obj, context)
    if self.M_btnReturnClick then
      self:M_btnReturnClick(obj, context)
    end
  end)
end

function DataCenterWorkDetailView:GetHandleNodes()
  self.widgets = {}
  self.widgets.m_btnReturn = self.root:getChild("m_btnReturn")
end
