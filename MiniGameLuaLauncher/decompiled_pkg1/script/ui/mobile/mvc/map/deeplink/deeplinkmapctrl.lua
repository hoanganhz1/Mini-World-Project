local DeepLinkMapCtrl = Class("DeepLinkMapCtrl", ClassList.UIBaseCtrl)

function DeepLinkMapCtrl:Create(param)
  return ClassList.DeepLinkMapCtrl.new(param)
end

function DeepLinkMapCtrl:Init(param)
  self.mapInfo = nil
  self.mapId = 0
end

function DeepLinkMapCtrl:Start()
end

function DeepLinkMapCtrl:Refresh()
  self.mapInfo = nil
  self.view:clearShow()
  local mapId = t_autojump_service and t_autojump_service.deeplink.cid or 0
  local incomeMapId = self.model:GetIncomingParam()
  if incomeMapId and tonumber(incomeMapId) then
    mapId = incomeMapId
  end
  self.mapId = mapId
  ShowLoadLoopFrame(true)
  if t_autojump_service.deeplink.mapName then
    self.view:ShowMapName(t_autojump_service.deeplink.mapName)
  end
  self.model:findMapByRecommend(mapId, function(result)
    self.view:showSimpleMapInfo(result)
  end)
  self.model:GetMapInfoByMap(mapId, function(result)
    self.mapInfo = result
    local standby1 = self:GetReportParam(self.mapInfo)
    self.view:ShowMap(self.mapInfo, standby1)
    ShowLoadLoopFrame(false)
  end, function(callbackmapId)
    local ctrl = GetInst("UIManager"):GetCtrl("DeepLinkMap")
    if ctrl and ctrl.mapId == callbackmapId then
      ShowGameTips(GetS(50281))
      GetInst("UIManager"):Close("DeepLinkMap")
    end
  end)
end

function DeepLinkMapCtrl:Reset()
  t_autojump_service.deeplink.type = ""
end

function DeepLinkMapFrame_OnClick()
  GetInst("UIManager"):Close("DeepLinkMap")
  t_autojump_service.deeplink.type = ""
  t_autojump_service.deeplink.cid = 0
end

function DeepLinkMapCtrl:OnDeepLinkMapJoinClick()
  if self.mapInfo then
    standReportGameOpenMapParam.cid = t_autojump_service.deeplink.cid
    local standby1 = self:GetReportParam(self.mapInfo)
    t_autojump_service.deeplink.standby1 = standby1
    local deepLinkCid = t_autojump_service and t_autojump_service.deeplink.cid or 0
    standReportEvent("9999", "CHANNEL_USER_POP", "Join_button", "click", {
      cid = deepLinkCid,
      standby1 = standby1,
      standby2 = ""
    })
    JumpArchiveMap(self.mapInfo)
    GetInst("UIManager"):Close("DeepLinkMap")
    t_autojump_service.deeplink.type = ""
  end
end

function DeepLinkMapCtrl:GetReportParam(mapInfo)
  if not mapInfo then
    return ""
  end
  local worldDesc = AccountManager:findWorldDesc(mapInfo.WID or mapInfo.wid)
  local mapType = mapInfo.author_uin == AccountManager:getUin() and 1 or 2
  local gameMode = 1
  local gameLabel = worldDesc and worldDesc.gameLabel or 0
  if gameLabel == 0 then
    gameLabel = GetLabel2Owtype(worldDesc and worldDesc.worldtype or 0)
  end
  if gameLabel == 2 then
    gameMode = 1
  elseif gameLabel == 3 then
    gameMode = 2
  else
    gameMode = 3
  end
  local gameType = 1
  if AccountManager:getMultiPlayer() == 0 then
    gameType = 1
  elseif IsArchiveMapCollaborationMode() then
    gameType = 3
  else
    gameType = 2
  end
  return tostring(mapType .. gameType .. gameMode)
end

function ShowDeepLinkMapFrame()
  if not ClientCurGame:isInGame() then
    if ABTestMgr.HasABTestDataAccount() and DeepLinkAbTestResult() then
      print("\229\188\186\229\188\185\231\170\151\239\188\140\230\180\187\229\138\168\229\188\185\231\170\151\229\177\149\231\164\186\231\138\182\230\128\129=", getglobal("StrongPopup"):IsShown(), getglobal("ActivityMainFrame"):IsShown())
      if getglobal("StrongPopup"):IsShown() and GetInst("UIManager"):GetCtrl("StrongPopup") then
        GetInst("UIManager"):GetCtrl("StrongPopup"):CloseBtnClicked()
      end
      if getglobal("ActivityMainFrame"):IsShown() then
        ActivityMainCtrl:AntiActive()
      end
      GetInst("UIManager"):Open("DeepLinkMap")
    end
  elseif t_autojump_service and t_autojump_service.deeplink and t_autojump_service.deeplink.deep_link_value then
    t_autojump_service.deeplink.type = ""
    t_autojump_service.deeplink.cid = 0
  end
end

function ShowDeepLinkMapFrameByShare()
  if not ClientCurGame:isInGame() then
    local mapId = t_autojump_service and t_autojump_service.deeplink.cid or 0
    if mapId ~= 0 then
      local function callback_success(infos)
        print("\229\188\186\229\188\185\231\170\151\239\188\140\230\180\187\229\138\168\229\188\185\231\170\151\229\177\149\231\164\186\231\138\182\230\128\129=", getglobal("StrongPopup"):IsShown(), getglobal("ActivityMainFrame"):IsShown())
        
        if getglobal("StrongPopup"):IsShown() and GetInst("UIManager"):GetCtrl("StrongPopup") then
          GetInst("UIManager"):GetCtrl("StrongPopup"):CloseBtnClicked()
        end
        if getglobal("ActivityMainFrame"):IsShown() then
          ActivityMainCtrl:AntiActive()
        end
        GetInst("UIManager"):Close("DeepLinkMap")
        GetInst("UIManager"):Open("DeepLinkMap", mapId)
      end
      
      local function callback_failed(mapId)
        ShowGameTips(GetS(50281))
      end
      
      ReqMapInfo({mapId}, function(infos)
        if infos and 0 < #infos then
          callback_success(infos[1])
        elseif callback_failed then
          callback_failed(mapId)
        end
      end)
    end
  elseif t_autojump_service and t_autojump_service.deeplink and t_autojump_service.deeplink.deep_link_value then
    t_autojump_service.deeplink.type = ""
    t_autojump_service.deeplink.cid = 0
  end
end

function DeepLinkAbTestResult()
  if ABTestMgr.IsABHitExpAccount then
    return ABTestMgr.IsABHitExpAccount("exp_oversea_gf_home_deeplink")
  end
  return false
end

function CheckNeedShowDeepLinkMap()
  print("\229\177\149\231\164\186deeplink\229\188\185\231\170\151", t_autojump_service.deeplink.type, t_autojump_service.deeplink.cid)
  if t_autojump_service.deeplink.type == "deeplink" then
    if t_autojump_service.deeplink.cid then
      ShowDeepLinkMapFrame()
    end
    if t_autojump_service and t_autojump_service.deeplink and t_autojump_service.deeplink.af_status == "Non-organic" then
      ExternalRecommendSetReportPublicParamByDeepLink(t_autojump_service.deeplink)
    end
  end
end
