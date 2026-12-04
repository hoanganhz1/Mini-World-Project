local StarStationStarTravelFrameAutoGen = Class("StarStationStarTravelFrameAutoGen", ClassList.MiniUICommonNodeClass)
local StarStationStarTravelFrameCtrl, StarStationStarTravelFrameModel, StarStationStarTravelFrameView = GetInst("MiniUIManager"):GetMVC("StarStationStarTravelFrameAutoGen")

function StarStationStarTravelFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("StarStationStarTravelFrameAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.ctrl:Refresh()
  self.firstInit = nil
end

function StarStationStarTravelFrameAutoGen:onShow()
end

function StarStationStarTravelFrameAutoGen:onHide()
  self.ctrl:Reset()
end

function StarStationStarTravelFrameAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function StarStationStarTravelFrameCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.topTitleM_btn_close, UIEventType_Click, function(obj, context)
    GetInst("StarStationManager"):closeStarStationView(1)
    if CurMainPlayer and CurMainPlayer:isSittingInStarStationCabin() and self.model.stationId ~= -1 then
      local param = {
        status = STARSTATION_ACTIVATED,
        starStationID = self.model.stationId
      }
      GetInst("StarStationManager"):openStarStationView(3, param)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_confrimBtn, UIEventType_Click, function(obj, context)
    if self.M_confrimBtnClick then
      self:M_confrimBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_mainFrameM_leftList, UIEventType_ClickItem, function(obj, context)
    if self.M_mainFrameM_leftListClickItem then
      self:M_mainFrameM_leftListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.m_mainFrameM_leftList, "GList.itemRenderer", function(comp, idx, obj)
    if self.M_mainFrameM_leftListItemRenderer then
      self:M_mainFrameM_leftListItemRenderer(comp, idx, obj)
    end
  end)
  self.view.widgets.m_mainFrameM_leftList:setNumItems(3)
end

function StarStationStarTravelFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.topTitleM_btn_close = self.root:getChildByPath("topTitle.m_btn_close")
  self.widgets.m_confrimBtn = self.root:getChild("m_confrimBtn")
  self.widgets.m_mainFrameM_leftList = self.root:getChildByPath("m_mainFrame.m_leftList")
  self.widgets.transferTip = self.root:getChildByPath("transferTip")
  self.widgets.m_mapPic = self.root:getChildByPath("m_mainFrame.m_mapPic")
  self.widgets.m_tip = self.root:getChildByPath("m_mainFrame.m_tip")
end
