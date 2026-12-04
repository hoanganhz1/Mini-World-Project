local MiniClubInterface = Class("MiniClubInterface")
local instance

function MiniClubInterface:GetInst()
  if instance == nil then
    instance = ClassList.MiniClubInterface.instance()
  end
  return instance
end

function MiniClubInterface:Init()
  self.particleName = "particles/miniclud_dj.ent"
  self.allData = {}
end

function MiniClubInterface:SetIsMiniClub(isMiniClub)
  self.isMiniClub = isMiniClub
end

function MiniClubInterface:IsMiniClub()
  return self.isMiniClub
end

function MiniClubInterface:SetMiniClubKey(mapId)
  if CurWorld then
    local worldid = CurWorld:getOWID()
    self.worldid = worldid
    print("--wzlog--worldid:", self.worldid)
    print("--wzlog--mapId1:", mapId)
    if mapId then
      self.mapid = mapId + 1
    else
      local mid = CurWorld:getCurMapID() or 0
      self.mapid = mid + 1
    end
    print("--wzlog--mapId2:", self.mapid)
    self.miniClubKey = "mclubv1"
  end
end

function MiniClubInterface:SetCurBlockId(blockId)
  self.blockSetData = self.allData[self.mapid]
  self.blockSetData.blockId = blockId
end

function MiniClubInterface:SetCurBlockAreaData(areaId, areaName)
  self.blockSetData = self.allData[self.mapid]
  self.blockSetData.areaId = areaId
  self.blockSetData.areaName = areaName
end

function MiniClubInterface:GetCurBlockAreaData()
  self.blockSetData = self.allData[self.mapid]
  if not self.blockSetData then
    return nil, nil
  end
  return self.blockSetData.areaId, self.blockSetData.areaName
end

function MiniClubInterface:AddSetDataToBlock(data)
  if not self.blockSetData.setData then
    self.blockSetData.setData = {}
  end
  table.insert(self.blockSetData.setData, data)
end

function MiniClubInterface:GetBlockSetDataByIdx(idx)
  if self.blockSetData.setData then
    return self.blockSetData.setData[idx]
  else
    return nil
  end
end

function MiniClubInterface:DelBlockSetDataByIdx(idx)
  if self.blockSetData.setData then
    table.remove(self.blockSetData.setData, idx)
  end
end

function MiniClubInterface:ModifyBlockSetDataByIdx(idx, sdata)
  if self.blockSetData.setData then
    self.blockSetData.setData[idx] = sdata
  end
end

function MiniClubInterface:GetCurBlockSetData()
  self.blockSetData = self.allData[self.mapid]
  return self.blockSetData.setData
end

function MiniClubInterface:SetAllData(data)
  self.allData = data
  if not self.allData then
    self.allData = {}
  end
  if not self.allData[self.mapid] then
    self.allData[self.mapid] = {}
  end
  self.blockSetData = self.allData[self.mapid]
end

function MiniClubInterface:GetCurBlockAllData()
  self.blockSetData = self.allData[self.mapid]
  return self.blockSetData
end

function MiniClubInterface:isAreaBindClub(areaId)
  if self.mapid and self.allData then
    self.blockSetData = self.allData[self.mapid]
  end
  if self.blockSetData and self.blockSetData.areaId == areaId then
    return true
  else
    return false
  end
end

function MiniClubInterface:SaveBlockData()
  self:WriteFile(self.allData)
end

function MiniClubInterface:LoadBlockData(mapId)
  self.worldid = nil
  self.miniClubKey = nil
  self.allData = {}
  self:SetMiniClubKey(mapId)
  local ret, data = self:ReadFile()
  if ret and data then
    self:SetAllData(data)
  else
    if self.mapid and not self.allData[self.mapid] then
      self.allData[self.mapid] = {}
    end
    self.blockSetData = self.allData[self.mapid]
  end
end

function MiniClubInterface:GetFilePath()
  if self.miniClubKey then
    return "data/w" .. self.worldid .. "/" .. self.miniClubKey
  else
    return nil
  end
end

function MiniClubInterface:WriteFile(tabledata)
  local filepath = self:GetFilePath()
  if filepath == nil or tabledata == nil then
    return
  end
  local ok, jsonstr = pcall(JSON.encode, JSON, tabledata)
  if ok and jsonstr and xxtea then
    local b64string = xxtea.encrypt(jsonstr, string.len(jsonstr), "b64")
    gFunc_writeTxtFile(filepath, b64string)
  end
end

function MiniClubInterface:ReadFile()
  local filepath = self:GetFilePath()
  if filepath == nil then
    return
  end
  local b64string = gFunc_readTxtFile(filepath)
  if b64string == "" then
    return false, nil
  end
  if xxtea then
    local jsonStr = xxtea.decrypt(b64string, string.len(b64string), "b64")
    local ret, data = pcall(JSON.decode, JSON, jsonStr)
    return ret, data
  end
  return false, nil
end

function MiniClubInterface:AddMiniClubPos(blockId, x, y, z, dir)
  print("--wzlog--blockId:", blockId)
  self:LoadBlockData()
  self.blockSetData = self.allData[self.mapid]
  if self.blockSetData and not self.blockSetData.posList then
    self.blockSetData.posList = {}
  end
  if self.blockSetData.posList then
    self.blockSetData.posList[blockId] = {
      x,
      y,
      z,
      dir
    }
  end
  print("--wzlog--blockSetData:", self.blockSetData)
  self:SaveBlockData()
end

function MiniClubInterface:RemoveMiniClub(blockId, x, y, z, dir)
  if CurWorld then
    self.blockSetData = self.allData[self.mapid]
    if self.blockSetData and blockId and self.blockSetData.posList and self.blockSetData.posList[blockId] then
      CurWorld:stopParticleEffectOnPos(x, y, z, self.particleName)
      self.blockSetData.posList[blockId] = nil
      if self.blockSetData.posList and next(self.blockSetData.posList) == nil then
        self.blockSetData.areaId = 0
        self.blockSetData.areaId = nil
        self.blockSetData.areaName = nil
        self.blockSetData.setData = {}
      end
      self:SaveBlockData()
    end
  end
end

function MiniClubInterface:PlayAllMiniClubEffect()
  if CurWorld then
    if not self.blockSetData or not self.blockSetData.posList then
      self:LoadBlockData()
    end
    if self.blockSetData and self.blockSetData.posList then
      for _, pos in pairs(self.blockSetData.posList) do
        if pos and pos[1] and pos[2] and pos[3] and pos[4] then
          local bId = CurWorld:getBlockID(pos[1], pos[2], pos[3])
          local dir = pos[4]
          if bId == 780 and dir < 4 then
            CurWorld:stopParticleEffectOnPos(pos[1], pos[2], pos[3], self.particleName)
            local yaw = 0
            if dir == 0 then
              yaw = 90
            elseif dir == 1 then
              yaw = -90
            elseif dir == 2 then
              yaw = 0
            elseif dir == 3 then
              yaw = 180
            end
            local x, y, z = BlockCenterCoord(pos[1], pos[2], pos[3])
            CurWorld:getEffectMgr():playParticleEffectAsync(self.particleName, x, y, z, 0, yaw, 0, true)
          end
        end
      end
    end
  end
end

function MiniClubInterface:StopAllMiniClubEffect()
  if CurWorld then
    self.blockSetData = self.allData[self.mapid]
    if self.blockSetData and self.blockSetData.posList then
      for _, pos in pairs(self.blockSetData.posList) do
        if pos then
          CurWorld:stopParticleEffectOnPos(pos[1], pos[2], pos[3], self.particleName)
        end
      end
    end
  end
end

function MiniClubInterface:EnterAreaSwitchPlayer()
  if GetInst("QQMusicPlayerManager") and GetInst("MiniClubPlayerManager") then
    if GetInst("QQMusicPlayerManager"):GetOpenStatus() == 1 then
      GetInst("QQMusicPlayerManager"):SetMusicVolume(0, true)
      GetInst("QQMusicPlayerManager"):HideUI()
    end
    GetInst("MiniClubPlayerManager"):OpenUI()
    local ctrl = GetInst("MiniClubPlayerManager"):GetController()
    if ctrl and ctrl.components and ctrl.components.buoyNode then
      local buttonVoice = ctrl.components.buoyNode.rootNode:getChild("buttonVoice")
      if buttonVoice then
        local buttonVoiceController = buttonVoice:getController("ButtonVoice")
        if buttonVoiceController and buttonVoiceController:getSelectedIndex() == 0 then
          GetInst("MiniClubPlayerManager"):SetMusicVolume(1)
        end
      end
    end
    if MiniClubMusicIns then
      MiniClubMusicIns:SynData()
    end
  end
end

function MiniClubInterface:OutAreaSwitchPlayer()
  if GetInst("QQMusicPlayerManager") and GetInst("MiniClubPlayerManager") then
    GetInst("MiniClubPlayerManager"):SetMusicVolume(0, true)
    GetInst("MiniClubPlayerManager"):HideUI()
    if GetInst("QQMusicPlayerManager"):GetOpenStatus() == 1 then
      GetInst("QQMusicPlayerManager"):ShowUI()
      local ctrl = GetInst("QQMusicPlayerManager"):GetController()
      if ctrl and ctrl.components and ctrl.components.buoyNode then
        local buttonVoice = ctrl.components.buoyNode.rootNode:getChild("buttonVoice")
        if buttonVoice then
          local buttonVoiceController = buttonVoice:getController("ButtonVoice")
          if buttonVoiceController and buttonVoiceController:getSelectedIndex() == 0 then
            GetInst("QQMusicPlayerManager"):SetMusicVolume(1)
          end
        end
      end
    end
  end
end

function GetMiniClubAreaId(mapId)
  GetInst("MiniClubInterface"):LoadBlockData(mapId)
  local areaId = GetInst("MiniClubInterface"):GetCurBlockAreaData()
  return areaId or 0
end

function RemoveBlock(x, y, z, dir)
  local blockId = string.format("%s_%s_%s_miniclub", x, y, z)
  GetInst("MiniClubInterface"):RemoveMiniClub(blockId, x, y, z, dir)
end

function GetMiniClubAwardSet()
  GetInst("MiniClubInterface"):LoadBlockData()
  local blockSetData = GetInst("MiniClubInterface"):GetCurBlockAllData()
  return blockSetData.setData
end
