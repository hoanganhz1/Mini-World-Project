local GameVmInterface = {}

function GameVmInterface:OnEnterWorld()
  self.m_motionclass = 4000
end

function GameVmInterface:OnLeaveWorld()
end

function GameVmInterface:OnPlayerLeave(uin)
  local mgr = self:__GetGlobalDataMgr()
  if mgr then
    mgr:ClearPlayerData(uin)
  end
end

function GameVmInterface:OnChangeGameMode()
end

function GameVmInterface:SetTransmitFlag(info)
  self.m_TransmitPlayerFlag = info
end

function GameVmInterface:GetTransmitFlag()
  return self.m_TransmitPlayerFlag
end

function GameVmInterface:__GetGlobalDataMgr(uin)
  local mgr
  if TriggerScriptMgr then
    mgr = TriggerScriptMgr:GetSingletonPtr():GetGlobalDataMgr()
  end
  return mgr
end

function GameVmInterface:__findPlayer(uin)
  if CurWorld then
    uin = tonumber(uin)
    local player = CurWorld:getActorMgr():findPlayerByUin(uin)
    return player
  end
end

function GameVmInterface:GetPlayerHandData()
  return {}
end

function GameVmInterface:SetPlayerHandData(data)
end

function GameVmInterface:PlayHandAct(uin, animid, playmode)
  self:__GetGlobalDataMgr():PlayHandAct(uin, animid, playmode)
end

function GameVmInterface:BlockPlayAct(px, py, pz, animid, playmode)
  if playmode < 0 or 2 < playmode then
    playmode = 0
  end
  local containerMgr = CurWorld:getContainerMgr()
  if containerMgr then
    local targetPos = WCoord()
    targetPos.x = px
    targetPos.y = py
    targetPos.z = pz
    local container = containerMgr:getContainer(targetPos)
    if container and container:getObjType() == 55 then
      container = tolua.cast(container, "ContainerFullyCustomModel")
      if container then
        local def = DefMgr:getTriggerActDef(animid)
        if def then
          animid = def.ActID
          container:PlayAnim(animid, playmode)
          if playmode == 0 or playmode == 2 then
            self:__GetGlobalDataMgr():SetBlockAnimData(px, py, pz, animid, playmode)
          end
        end
      end
    end
  end
end

function GameVmInterface:SetPlayerShortcutItemEffect(playerid, itemid, name, scale)
  if not (name and name ~= "" and itemid) or itemid <= 0 then
    return false
  end
  local player = self:__findPlayer(playerid)
  if player then
    local back = player:getBackPack()
    if 0 < back:getItemCountInNormalPack(itemid) then
      local ix = player:getShortcutStartIndex()
      for i = ix, ix + 7 do
        local grid = back:index2Grid(i)
        if grid and grid:getItemID() == itemid then
          grid:AddEffect(name, scale)
          if player:getCurShortcut() == i - ix then
            self:__GetGlobalDataMgr():RefreshWeaponItemEffect(playerid, 0)
          end
        end
      end
    end
  end
  return false
end

function GameVmInterface:SetPlayerShortcutIxEffect(playerid, name, scale)
  if not name or name == "" then
    return false
  end
  local player = self:__findPlayer(playerid)
  if player then
    local ix = player:getCurShortcut() + player:getShortcutStartIndex()
    local back = player:getBackPack()
    if back:getGridItem(ix) > 0 then
      local grid = back:index2Grid(ix)
      if grid then
        grid:AddEffect(name, scale)
      end
      self:__GetGlobalDataMgr():RefreshWeaponItemEffect(playerid, 0)
    end
  end
  return false
end

function GameVmInterface:StopPlayerShortcutItemEffect(playerid, itemid, name)
  if not (name and name ~= "" and itemid) or itemid <= 0 then
    return false
  end
  local player = self:__findPlayer(playerid)
  if player then
    local back = player:getBackPack()
    if 0 < back:getItemCountInNormalPack(itemid) then
      local ix = player:getShortcutStartIndex()
      for i = ix, ix + 7 do
        local grid = back:index2Grid(i)
        if grid and grid:getItemID() == itemid then
          grid:RemoveEffect(name)
          if player:getCurShortcut() == i - ix then
            self:__GetGlobalDataMgr():RefreshWeaponItemEffect(playerid, 3)
          end
        end
      end
    end
  end
  return false
end

function GameVmInterface:StopPlayerShortcutIxEffect(playerid, name)
  if not name or name == "" then
    return false
  end
  local player = self:__findPlayer(playerid)
  if player then
    local ix = player:getCurShortcut() + player:getShortcutStartIndex()
    local back = player:getBackPack()
    if back:getGridItem(ix) > 0 then
      local grid = back:index2Grid(ix)
      if grid then
        grid:RemoveEffect(name)
        self:__GetGlobalDataMgr():RefreshWeaponItemEffect(playerid, 3)
      end
    end
  end
  return false
end

function GameVmInterface:SetMobileVibrateWithTimeAndAmplitude(time, amplitude)
  if time and amplitude then
    self:__GetGlobalDataMgr():SetMobileVibrateWithTimeAndAmplitude(time, amplitude)
  end
end

function GameVmInterface:StopGameVibrate()
  if self:__GetGlobalDataMgr().StopGameVibrate then
    self:__GetGlobalDataMgr():StopGameVibrate()
  end
end

function GameVmInterface:OpenDevSkin(tdata)
  if not tdata or not next(tdata) then
    return
  end
  gOpenDeveloperStoreFrom = OPEN_DEVSTORE_FROM.UiTrigger
  if tdata.skin and (tdata.itype == 2 or tdata.itype == 1) then
    local function openskin()
      local itemData = GetInst("NewDeveloperStoreSkinDataHelper"):GetSkininfoBymodelID(tdata.skin)
      
      if itemData then
        if GetInst("NewDeveloperStoreSkinDataHelper"):GetItemCensorState(itemData) ~= 2 then
          ShowGameTips(GetS(20343), 3)
          return
        end
      else
        return
      end
      gDeveloperStoreType = 2
      if tdata.itype == 2 then
        GetInst("NewDeveloperStoreSkinDataHelper"):SetCurClickItem(itemData)
        GetInst("NewDeveloperStoreSkinUIHelper"):OpenSkinItemDetailFrame(itemData)
      elseif tdata.itype == 1 then
        local param = {
          disableOperateUI = true,
          skin = tdata.skin,
          recommend = tdata.desc,
          fromid = tdata.msg
        }
        threadpool:work(function(param)
          if GetInst("MiniUIManager"):IsShown("TriggerAdInMapAutoGen") then
            GetInst("MiniUIManager"):CloseUI("TriggerAdInMapAutoGen")
          end
          if GetInst("MiniUIManager"):GetCtrl("TopPurchaseInMap") then
            GetInst("MiniUIManager"):GetCtrl("TopPurchaseInMap"):ResetGoodInfo(param)
          else
            SceneEditorUIInterface:OpenUI("TopPurchaseInMap", "miniui/miniworld/ugc_topPurchaseInMap", "TopPurchaseInMapAutoGen", param)
          end
        end, param)
      end
    end
    
    local itemData = GetInst("NewDeveloperStoreSkinDataHelper"):GetSkininfoBymodelID(tdata.skin)
    if itemData then
      openskin()
    else
      GetInst("NewDeveloperStoreSkinDataHelper"):ReqGetSkinProductCfg(function()
        openskin()
      end)
    end
  elseif tdata.itype == 3 then
    if ClientCurGame and not ClientCurGame:isInGame() then
      return
    end
    GetInst("NewDeveloperStoreInterface"):InitInfo(function()
      gDeveloperStoreType = 2
      gSelectPropType = 2
      GetInst("DevelopStoreDataManager"):SetStoreGroupTypeMapByScreen(nil)
      GetInst("DevelopStoreDataManager"):SetStoreShopName(nil)
      GetInst("DevelopStoreDataManager"):SetHidePropType({
        Skin = true,
        Buy = false,
        Exchange = false,
        Welfare = false,
        Vip = false
      })
      if not getglobal("DeveloperStoreSkuFrame"):IsShown() then
        getglobal("DeveloperStoreSkuFrame"):Show()
      end
      GetInst("NewDeveloperStoreInterface"):OPenFrom(3)
    end)
  end
end

function GameVmInterface:TriggerStateAttr(tdata)
  if not tdata or not next(tdata) then
    return
  end
  local itype = tdata[1]
  if tdata[2] then
    if itype == "actorattr" then
      self:__GetGlobalDataMgr():SwitchActorSettingAtt(tdata[2].id, tdata[2].attr, tdata[2].switch and true or false)
      if CurWorld then
        local player = CurWorld:getActorMgr():findPlayerByUin(tdata[2].id)
        if player then
          if ActorComponentCallModule then
            ActorComponentCallModule(player, "ActionAttrStateComponent", "setActionAttrState", tdata[2].attr, tdata[2].switch and true or false)
          else
            player:setActionAttrState(tdata[2].attr, tdata[2].switch and true or false)
          end
        end
      end
    elseif itype == "blockattr" then
      self:__GetGlobalDataMgr():SwitchBlockSettingAtt(tdata[2].id, tdata[2].attr, tdata[2].switch and true or false)
      if CurWorld then
        CurWorld:setBlockSettingAtt(tdata[2].id, tdata[2].attr, tdata[2].switch and true or false)
      end
    elseif itype == "allattrstate" then
      local datas = json2table(tdata[2])
      if datas and next(datas) then
        for k, v in pairs(datas) do
          if k == "blockattr" then
            for i = 1, #v do
              self:__GetGlobalDataMgr():SetBlockSettingAtt(v[i].id, v[i].attr)
            end
          elseif itype == "actorattr" then
          end
        end
      end
    elseif itype == "mobattr" and CurWorld then
      local actor = CurWorld:getActorMgr():findActorByWID(tdata[2].id)
      if actor and ActorComponentCallModule then
        ActorComponentCallModule(actor, "ActionAttrStateComponent", "setActionAttrState", tdata[2].attr, tdata[2].switch and true or false)
      end
    end
  end
end

function GameVmInterface:OpenDevStudioProduct(tdata)
  if not tdata or not next(tdata) then
    return
  end
  if tdata.product_id and tdata.itype == 4 then
    local function openStudioProduct()
      gDeveloperStoreType = 2
      
      local param = {
        disableOperateUI = true,
        product_id = tdata.product_id,
        recommend = tdata.desc,
        fromid = tdata.msg
      }
      if tdata.isStudio ~= nil and tdata.goodsNum ~= nil then
        param.isStudio = tdata.isStudio
        param.goodsNum = tdata.goodsNum
      end
      threadpool:work(function(param)
        if GetInst("MiniUIManager"):IsShown("TriggerAdInMapAutoGen") then
          GetInst("MiniUIManager"):CloseUI("TriggerAdInMapAutoGen")
        end
        if GetInst("MiniUIManager"):GetCtrl("TopPurchaseInMap") then
          GetInst("MiniUIManager"):GetCtrl("TopPurchaseInMap"):ResetGoodInfo(param)
        else
          MiniLog("Studio Open UI TopPurchaseInMapAutoGen")
          SceneEditorUIInterface:OpenUI("TopPurchaseInMap", "miniui/miniworld/ugc_topPurchaseInMap", "TopPurchaseInMapAutoGen", param)
        end
      end, param)
    end
    
    GetInst("NewDeveloperStoreSkinDataHelper"):ReqGetDevStoreStudioProducts(function()
      MiniLog("Studio enter openStudioProduct func")
      openStudioProduct()
    end, tdata.isStudio, tdata.goodsNum, tdata.product_id)
  end
end

function GameVmInterface:TransmitPlayer(tdata)
  if tdata.mapId then
    local mapid = tdata.mapId
    mapid = tonumber(mapid)
    if type(mapid) ~= "number" or mapid == 0 then
      ShowGameTips(GetS(300432))
      return
    end
    if mapid == WorldMgr:getFromWorldID() then
      ShowGameTips(GetS(300428))
      return
    end
    
    local function RespMapInfo(aMaps, userdata)
      threadpool:work(function()
        local mapName = aMaps and aMaps[1] and aMaps[1].name
        if not mapName or mapName == "" then
          ShowGameTips(GetS(300432))
          return
        end
        local data = {mapId = mapid, mapName = mapName}
        local jstr = table2json(data)
        OpenEnterComfirm(jstr, true, true)
      end)
    end
    
    ReqMapInfo({mapid}, RespMapInfo)
  elseif tdata.roomid and tdata.code then
    if tdata.code == 0 then
      do
        local roominfo = ""
        local mode = 0
        if AccountManager:getMultiPlayer() == 0 then
          mode = 1
          roominfo = "_"
        elseif ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() then
          mode = 3
          local acount = GetClientInfo():getEnterParam("account") or 0
          local roomid = GetClientInfo():getEnterParam("room_id") or ""
          if acount and roomid then
            roominfo = "" .. acount .. "_" .. roomid
          end
        else
          mode = 2
          roominfo = "_"
        end
        roominfo = roominfo .. "#" .. tdata.roomid .. "#" .. (WorldMgr and WorldMgr:getFromWorldID() or 0) .. "#" .. tdata.aid
        local itype = "1"
        if tdata.roomtype and tdata.roomtype ~= "" then
          itype = "2"
          local curmapid = WorldMgr and WorldMgr:getFromWorldID() or 0
          if tdata.aid ~= tostring(curmapid) then
            itype = "4"
          end
          tdata.roomtype = nil
        end
        standReportEvent("5012", "MINI_ADVANCEDMODEDEPLAY_MAINSCENE", "TransferAPI", "trans_start", {
          standby1 = itype,
          standby2 = roominfo,
          standby3 = mode
        })
        self:SetTransmitFlag({itype = itype, info = roominfo})
      end
      local telContent = {
        ret = tdata.code,
        mapinfo = tdata
      }
      startMapTeleport(telContent)
    else
      ShowGameTips(GetS(300427), 3)
    end
  end
end

function GameVmInterface:ReceiveDisplayBoardForToHost(param)
  local boardmgr = TriggerObjLibMgr:getDisplayBoardMgr()
  if not boardmgr then
    return ErrorCode.FAILED
  end
  for i = 1, #param[2] do
    local data = param[2][i]
    if data then
      local def = boardmgr:createDisplayBoardDef()
      def.visible = data[1]
      def.startPosX = data[2]
      def.startPosY = data[3]
      def.startPosZ = data[4]
      def.endPosX = data[5]
      def.endPosY = data[6]
      def.endPosZ = data[7]
      def.uuid = data[8]
      def.mapid = data[9]
      def.width = data[10]
      def.height = data[11]
      def.rotationX = data[12]
      def.rotationY = data[13]
      def.rotationZ = data[14]
      def.directionX = data[15]
      def.directionY = data[16]
      def.directionZ = data[17]
      def.type = data[18]
      def.videoType = data[19]
      def.pathOrLink = data[20]
      def.alphaPlate = data[21]
      def.colorPlateR = data[22]
      def.colorPlateG = data[23]
      def.colorPlateB = data[24]
      def.scaleType = data[25]
      def.alignType = data[26]
      if data[27] ~= nil then
        def.commonProperty = data[27]
      else
        def.commonProperty = 1
      end
      boardmgr:createDisplayBoardByDef(def)
    end
  end
end

_G.GameVmInterface = GameVmInterface
