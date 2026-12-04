local CreationTipCtrl = Class("CreationTipCtrl", ClassList.UIBaseCtrl)

function CreationTipCtrl:Create(param)
  return ClassList.CreationTipCtrl.new(param)
end

function CreationTipCtrl:Init(param)
  self.super:Init(param)
end

function CreationTipCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function CreationTipCtrl:Refresh()
  self.super:Refresh()
  self.view:RfreshView(self.model:GetWorldDesc())
  self:StandbyReport("MINI_CREATIONCENTER_RENEW", "-", "view")
end

function CreationTipCtrl:Reset()
  self.super:Reset()
end

function CreationTipCtrl:Remove()
  self.super:Reset()
end

function CreationTipCtrl:FGUIHandleEvent(eventName)
end

function CreationTipCtrl:CloseSelf(isContinue)
  local cb = self.model:GetCloseBack()
  local nv = self.view:GetNever()
  local wid = self.model:GetWorldid()
  GetInst("MiniUIManager"):CloseUI("CreationTipAutoGen")
  cb(nv, wid, isContinue)
end

function CreationTipCtrl:ContinueClick()
  local worldInfo = self.model:GetWorldDesc()
  self:StandbyReport("MINI_CREATIONCENTER_RENEW", "Renew", "click")
  if not worldInfo then
    return
  end
  if worldInfo and worldInfo.openpushtype >= 3 then
    ShowGameTips(GetS(15), 3)
    return
  end
  local rpt13 = worldInfo.worldtype
  if AccountManager.setForceOpenWorldType then
    local worldtype = worldInfo.worldtype
    if worldtype == 3 then
      AccountManager:setForceOpenWorldType(worldInfo.worldid, 1)
      rpt13 = 1
    elseif worldtype == 5 then
      AccountManager:setForceOpenWorldType(worldInfo.worldid, 4)
      rpt13 = 4
    end
  end
  standReportGameOpenParam = {
    sceneid = "5",
    cardid = "MINI_CREATIONCENTER_RENEW",
    compid = "Renew",
    cid = worldInfo.worldid,
    standby1 = "11" .. rpt13
  }
  local myself = self
  local tempMainMenuInfo = {}
  
  local function succCb()
  end
  
  tempMainMenuInfo.EnterMainMenuBy = "standalone"
  tempMainMenuInfo.FromEndGame = true
  local cInterface = GetInst("CreationCenterInterface")
  if cInterface and cInterface:GetNewCreationCenterIsOpen() then
    local mCtrl = GetInst("MiniUIManager"):GetCtrl("WorksManage")
    if mCtrl then
      tempMainMenuInfo.EnterWorldId = mCtrl:GetCurSelectId(worldInfo)
      tempMainMenuInfo.MainFilter = mCtrl:CurMainFilterType()
      tempMainMenuInfo.SubFilter = mCtrl:CurSubType()
    end
    tempMainMenuInfo.EnterMainMenuBy = "MiniWork"
    tempMainMenuInfo.WorksManageOpen = true
  end
  if cInterface and cInterface:GetCreationCenter2IsOpen() then
    local mCtrl = GetInst("MiniUIManager"):GetCtrl("CreationCenterMain")
    if mCtrl and mCtrl.view then
      local worksCtrl = mCtrl.view:GetPageCodeCtrl(TabIndexEnum.CREATIVE_MANAGE)
      if worksCtrl then
        tempMainMenuInfo.EnterWorldId = worksCtrl:GetCurSelectId(worldInfo)
        tempMainMenuInfo.MainFilter = worksCtrl:CurMainFilterType()
        tempMainMenuInfo.SubFilter = worksCtrl:CurSubType()
      end
    end
    tempMainMenuInfo.EnterMainMenuBy = "CreationCenter"
    tempMainMenuInfo.CreationCenterWorksOpen = true
    
    function succCb()
      if cInterface.EnterGameCloseCreationCenterFrames then
        cInterface:EnterGameCloseCreationCenterFrames()
      end
    end
  end
  RequestEnterWorld(worldInfo.worldid, false, function(succeed)
    if succeed then
      for key, value in pairs(tempMainMenuInfo) do
        EnterMainMenuInfo[key] = value
      end
      pcall(succCb)
      if worldInfo then
        GetInst("lobbyDataManager"):AddLastEditTime(worldInfo.worldid, os.time())
      end
      EnterWorld_ExtraSet("", 1)
      HideLobby()
      myself:CloseSelf(true)
      ShowLoadingFrame()
      ns_ma.ma_play_map_set_enter({where = "single"})
      statisticsGameEvent(8006, "%d", worldInfo.worldType)
    end
  end)
end

function CreationTipCtrl:CloseTouchObjClick()
  self:CloseSelf(false)
end

function CreationTipCtrl:NeverAginTouchObjClick()
  self:StandbyReport("MINI_CREATIONCENTER_RENEW", "Ignore", "click")
  self.view:SetNever(not self.view:GetNever())
end

function CreationTipCtrl:StandbyReport(cID, oID, event, eventTb)
  GetInst("GameHallToolInterface"):StandbyReport("5", cID, oID, event, eventTb)
end
