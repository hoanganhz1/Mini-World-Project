local StarStationStarTravelFrameCtrl = Class("StarStationStarTravelFrameCtrl", ClassList.UIBaseCtrl)

function StarStationStarTravelFrameCtrl:Create(param)
  return ClassList.StarStationStarTravelFrameCtrl.new(param)
end

function StarStationStarTravelFrameCtrl:Init(param)
  self.super:Init(param)
end

function StarStationStarTravelFrameCtrl:Start()
  self.super:Start()
end

function StarStationStarTravelFrameCtrl:getCurArgs()
  local args = {
    idx = self.model.selectIdx
  }
  local curMapId = CurWorld and CurWorld:getCurMapID() or nil
  for i = 1, #StarInfoList do
    if curMapId == StarInfoList[i].id then
      self.model.curMapIdx = curMapId
      break
    end
  end
  local item = StarInfoList[self.model.selectIdx + 1]
  if item then
    args.bkg = item.bkgfile
    args.text = item.tip
  end
  args.mapId = self.model.curMapIdx
  args.readOnly = self.model.readOnly
  return args
end

function StarStationStarTravelFrameCtrl:Refresh()
  self.super:Refresh()
  self.view.widgets.transferTip:setVisible(false)
  self.view.widgets.m_mainFrameM_leftList:setNumItems(3)
  self.view:refreshLeftTab(self:getCurArgs())
  self.view:setReadOnly(self.model.readOnly)
end

function StarStationStarTravelFrameCtrl:Reset()
  self.super:Reset()
end

function StarStationStarTravelFrameCtrl:FGUIHandleEvent(eventName)
end

function StarStationStarTravelFrameCtrl:M_confrimBtnClick(obj, context)
  if not GetInst("StarStationManager"):checkCabinPos() then
    return
  end
  local destMapID = StarInfoList[self.model.selectIdx + 1].id
  local srcStarStationID = self.model.stationId
  local destMapLevel = GetMapLevelByMapId(destMapID)
  local gCabinPos = GetInst("StarStationManager"):getCabinPos()
  local cabinLevel = StarStationTransferMgr:getStarStationCabinLevel(srcStarStationID, gCabinPos.x, gCabinPos.y, gCabinPos.z)
  if destMapLevel > cabinLevel and self.model.selectIdx ~= self.model.curMapIdx then
    ShowGameTips(GetS(80032), 3)
    return
  end
  local destStarStationList = GetInst("StarStationManager"):GetDestStarStationTransferList(srcStarStationID, destMapID)
  if #destStarStationList == 0 then
    ShowGameTips(GetS(21497), 3)
    return
  end
  GetInst("StarStationManager"):closeStarStationView(1)
  local param = {
    destMapID = destMapID,
    srcStarStationID = srcStarStationID,
    destStarStationList = destStarStationList
  }
  GetInst("StarStationManager"):openStarStationView(2, param)
end

function StarStationStarTravelFrameCtrl:M_mainFrameM_leftListItemRenderer(comp, idx, obj)
  obj = tolua.cast(obj, "miniui.GComponent")
  obj:setName(idx)
  obj:getChild("btnText"):setText(GetS(80003 + idx))
  obj:getChild("n3"):setVisible(idx == index)
  obj:getChild("n4"):setVisible(idx == index)
end

function StarStationStarTravelFrameCtrl:M_mainFrameM_leftListClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GObject")
  if not item then
    return
  end
  local grid_index = tonumber(item:getName())
  if self.model.selectIdx ~= grid_index then
    self.model.selectIdx = grid_index
    self.view:refreshLeftTab(self:getCurArgs())
  end
end
