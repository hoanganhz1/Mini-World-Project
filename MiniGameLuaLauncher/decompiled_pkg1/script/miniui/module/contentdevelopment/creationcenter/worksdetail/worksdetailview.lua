local WorksDetailView = Class("WorksDetailView", ClassList.UIBaseView)

function WorksDetailView:Create(param)
  return ClassList.WorksDetailView.new(param)
end

function WorksDetailView:Init(param)
  self.super:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function WorksDetailView:InitView(worldid, workInfo)
  self.widgets.mapNameBtn:setText("0")
  self.widgets.playCount:setText("0")
  self.widgets.likeNum:setText("0")
  self.widgets.dislikeNum:setText("0")
  self.widgets.collectNum:setText("0")
  self.widgets.rewardNum:setText("0")
  self.widgets.shareNum:setText("0")
  local mapDesc = AccountManager:findWorldDesc(worldid)
  self:InitBtnGroup(mapDesc, worldid)
  if not workInfo then
    return
  end
  if workInfo.name then
    self.widgets.mapNameBtn:setText(workInfo.name)
  elseif mapDesc and mapDesc.worldname then
    self.widgets.mapNameBtn:setText(mapDesc.worldname)
  end
  if workInfo.play_count then
    local playStr = GetInst("CreationCenterInterface"):FormatNumStr(workInfo.play_count)
    self.widgets.playCount:setText(playStr)
  end
  if workInfo.praise then
    local prsStr = GetInst("CreationCenterInterface"):FormatNumStr(workInfo.praise)
    self.widgets.likeNum:setText(prsStr)
  end
  if workInfo.dislike then
    local dskStr = GetInst("CreationCenterInterface"):FormatNumStr(workInfo.dislike)
    self.widgets.dislikeNum:setText(dskStr)
  end
  if workInfo.collect then
    local cltStr = GetInst("CreationCenterInterface"):FormatNumStr(workInfo.collect)
    self.widgets.collectNum:setText(cltStr)
  end
  if workInfo.block then
    local blkStr = GetInst("CreationCenterInterface"):FormatNumStr(workInfo.block)
    self.widgets.rewardNum:setText(blkStr)
  end
  if workInfo.share then
    local shrStr = GetInst("CreationCenterInterface"):FormatNumStr(workInfo.share)
    self.widgets.shareNum:setText(shrStr)
  end
end

function WorksDetailView:InitBtnGroup(mapDesc, worldid)
  self.widgets.moreDataBtn:setVisible(false)
  self.widgets.selfRoomBtn:setVisible(false)
  self.widgets.appealBtn:setVisible(false)
  self.widgets.backupBtn:setVisible(false)
  self.widgets.unshelveBtn:setVisible(false)
  self.widgets.deleteBtn:setVisible(false)
  local mapState = GetInst("CreationCenterInterface"):GetMapState(worldid)
  if mapState ~= 2 and mapState ~= 3 then
    self.widgets.backupBtn:setVisible(true)
    standReportEvent("5", "MINI_CREATIONCENTER_MANAGEMENT_2", "Recovery", "view")
  end
  if mapState == nil then
    self.widgets.deleteBtn:setVisible(true)
    standReportEvent("5", "MINI_CREATIONCENTER_MANAGEMENT_2", "Delete", "view")
  end
  if not mapState then
    return
  end
  self.widgets.moreDataBtn:setVisible(true)
  if mapState == 0 or mapState == 1 or mapState == 2 or mapState == 3 or mapState == 4 then
    self.widgets.unshelveBtn:setVisible(true)
    standReportEvent("5", "MINI_CREATIONCENTER_MANAGEMENT_2", "TakeOff", "view")
  end
  if mapState == 4 then
    self.widgets.appealBtn:setVisible(true)
    standReportEvent("5", "MINI_CREATIONCENTER_MANAGEMENT_2", "Appeal", "view")
  end
  if mapState == 3 then
    self.widgets.moreDataBtn:setVisible(false)
  end
  if mapDesc and not GetInst("lobbyDataManager"):IsDownLoadMapArchive(mapDesc) and (mapDesc.open == 0 or mapDesc.open ~= 0 and (mapState == 5 or mapState == 6)) then
    self.widgets.moreDataBtn:setVisible(false)
  end
end
