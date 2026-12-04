local VehicleDriveModeModel = Class("VehicleDriveModeModel", ClassList.UIBaseModel)

function VehicleDriveModeModel:Create(param)
  return ClassList.VehicleDriveModeModel.new(param)
end

function VehicleDriveModeModel:Init()
  self.Keys = {}
  self.overheatParts = {}
end

function VehicleDriveModeModel:InitData(...)
  self.Keys = {}
  self.overheatParts = {}
  self.sthrusterParts = {}
end

function VehicleDriveModeModel:Refresh(LinkParts)
  for i = 1, #LinkParts do
    local partId = tonumber(LinkParts[i].blockid)
    local keyId = tonumber(LinkParts[i].keyid)
    local keyindex = tonumber(LinkParts[i].index)
    local heatpercent = tonumber(LinkParts[i].heatpercent)
    local isthreshold = LinkParts[i].isthreshold
    local powerpercent = tonumber(LinkParts[i].powerpercent)
    local x = LinkParts[i].x
    local y = LinkParts[i].y
    local z = LinkParts[i].z
    local key = DefMgr:getPhysicsPartKeyDefByIndex(partId, keyindex - 1) or nil
    if key and (not GetClientInfo():isMobile() or GetClientInfo():isMobile() and 4 < keyId) then
      if self.Keys[keyId] == nil then
        self.Keys[keyId] = {}
      end
      table.insert(self.Keys[keyId], {
        PartId = partId,
        Def = key,
        Index = keyindex,
        x = x,
        y = y,
        z = z,
        Heatpercent = heatpercent,
        isThreshold = isthreshold,
        PowerPercent = powerpercent
      })
    end
  end
  local isExist = false
  self.overheatParts = {}
  self.sthrusterParts = {}
  for k, v in pairs(self.Keys) do
    if 0 < #v then
      local hasdata = false
      local temp = 1
      if v[temp].PowerPercent > 0 then
        hasdata = true
      end
      for i = 2, #v do
        if v[i].PowerPercent > 0 and v[i].PowerPercent > v[temp].PowerPercent then
          temp = i
          hasdata = true
        end
      end
      if hasdata then
        self.sthrusterParts[k] = temp
      else
        temp = 1
        for i = 2, #v do
          if v[i].isthreshold == v[temp].isThreshold and v[i].Heatpercent < v[temp].Heatpercent then
            temp = i
            hasdata = true
          elseif not v[i].isthreshold and v[temp].isThreshold then
            temp = i
            hasdata = true
          end
        end
        self.overheatParts[k] = temp
      end
    end
  end
end

function VehicleDriveModeModel:GetKeysData(...)
  return self.Keys
end

function VehicleDriveModeModel:GetKeyDataByIdx(index)
  return self.Keys[index]
end

function VehicleDriveModeModel:GetKeyBtnsNum(...)
  local count = 0
  if self.Key then
    for k, v in pairs(self.Keys) do
      count = count + 1
    end
  end
  return count
end

function VehicleDriveModeModel:GetoverheatParts(...)
  return self.overheatParts
end

function VehicleDriveModeModel:GetSThrusterParts(...)
  return self.sthrusterParts
end
