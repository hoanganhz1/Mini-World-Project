local IceFieldAnchorPlayModel = Class("IceFieldAnchorPlayModel", ClassList.UIBaseModel)

function IceFieldAnchorPlayModel:Create(param)
  return ClassList.IceFieldAnchorPlayModel.new(param)
end

function IceFieldAnchorPlayModel:Init(param)
  self.super:Init(param)
end

function IceFieldAnchorPlayModel:SetAnchorList(list)
  local toprooms = {}
  local otherrooms = {}
  for i, v in pairs(list) do
    if v.cfgs.sortIndex and v.cfgs.sortIndex > 0 then
      table.insert(toprooms, v)
    else
      table.insert(otherrooms, v)
    end
  end
  table.sort(toprooms, function(a, b)
    return a.cfgs.sortIndex < a.cfgs.sortIndex
  end)
  table.sort(otherrooms, function(a, b)
    local counta = a.room.player_count or 0
    local countb = b.room.player_count or 0
    return counta > countb
  end)
  for i, v in pairs(otherrooms) do
    table.insert(toprooms, v)
  end
  self.list = toprooms
  return self.list
end

function IceFieldAnchorPlayModel:GetAnchorList()
  return self.list
end
