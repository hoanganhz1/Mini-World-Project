local StarStationInfoFrameAutoGen = Class("StarStationInfoFrameAutoGen", ClassList.MiniUICommonNodeClass)
local StarStationInfoFrameCtrl, StarStationInfoFrameModel, StarStationInfoFrameView = GetInst("MiniUIManager"):GetMVC("StarStationInfoFrameAutoGen")

function StarStationInfoFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("StarStationInfoFrameAutoGen", {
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

function StarStationInfoFrameAutoGen:onShow()
  self.ctrl:Refresh()
end

function StarStationInfoFrameAutoGen:onHide()
  self.ctrl:Reset()
  if not IsUGCEditing() and CurMainPlayer and not CurMainPlayer:isSightMode() then
    CurMainPlayer:setSightMode(true)
  end
end

function StarStationInfoFrameAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
  if CurMainPlayer and not CurMainPlayer:isSightMode() then
    CurMainPlayer:setSightMode(true)
  end
end

function StarStationInfoFrameCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.leaveBtn, UIEventType_Click, function(obj, context)
    if CurMainPlayer and CurMainPlayer.standUpFromChair then
      CurMainPlayer:standUpFromChair()
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.chooseBtn, UIEventType_Click, function(obj, context)
    GetInst("StarStationManager"):closeStarStationView(3)
    local param = {
      readOnly = false,
      starStationID = self.model.starStationID
    }
    GetInst("StarStationManager"):openStarStationView(1, param)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.resumeTransferBtn, UIEventType_Click, function(obj, context)
    self.model:setStatus(STARSTATION_TRANSFERING)
    local gCabinPos = GetInst("StarStationManager"):getCabinPos()
    StarStationTransferMgr:updateStarStationCabinStatus(self.model.starStationID, gCabinPos.x, gCabinPos.y, gCabinPos.z, self.model.status)
    self:Refresh()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.quitTransferBtn, UIEventType_Click, function(obj, context)
    local gCabinPos = GetInst("StarStationManager"):getCabinPos()
    StarStationTransferMgr:removeUnfinishedTransferRecord(self.model.starStationID, gCabinPos.x, gCabinPos.y, gCabinPos.z)
    self.model:setStatus(STARSTATION_ACTIVATED)
    StarStationTransferMgr:updateStarStationCabinStatus(self.model.starStationID, gCabinPos.x, gCabinPos.y, gCabinPos.z, self.model.status)
    self:Refresh()
  end)
end

function StarStationInfoFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.leaveBtn = self.root:getChild("n6")
  self.widgets.chooseBtn = self.root:getChild("n7")
  self.widgets.title = self.root:getChild("n3")
  self.widgets.content = self.root:getChild("n4")
  self.widgets.countDown = self.root:getChild("n8")
  self.widgets.resumeTransferBtn = self.root:getChild("n9")
  self.widgets.quitTransferBtn = self.root:getChild("n10")
end
