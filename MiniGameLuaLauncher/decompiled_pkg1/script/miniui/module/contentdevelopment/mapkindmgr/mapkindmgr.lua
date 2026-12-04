local MapKindMgr = Class("MapKindMgr")
local instance

function MapKindMgr:GetInst()
  if instance == nil then
    instance = ClassList.MapKindMgr.instance()
  end
  return instance
end

function MapKindMgr:Init()
  self.define = {}
  self.define.mapKinds = {
    {id = 1, nameId = 427},
    {id = 2, nameId = 418},
    {id = 3, nameId = 419},
    {id = 4, nameId = 420},
    {id = 5, nameId = 421},
    {id = 6, nameId = 422},
    {id = 7, nameId = 423},
    {id = 8, nameId = 3027},
    {id = 9, nameId = 7570},
    {id = 10, nameId = 320000},
    {id = 11, nameId = 320001},
    {id = 12, nameId = 320002}
  }
  self.define.useMapKindIds = {
    [1] = {
      1,
      2,
      3,
      4,
      5,
      6,
      7,
      8,
      9,
      10,
      11,
      12
    },
    [2] = {
      1,
      4,
      7,
      10,
      3,
      2,
      6,
      5,
      11,
      12,
      8
    },
    [3] = {
      2,
      3,
      4,
      5,
      6,
      7,
      8,
      10,
      11,
      12
    },
    [4] = {
      3,
      4,
      5,
      6,
      7,
      10,
      11,
      12
    }
  }
  self.define.mapKindIcons = {
    [1] = {
      size = 24,
      iconName = {
        "icon_adv_mini.png",
        "icon_adv_mini.png",
        "icon_create_mini.png",
        "icon_battle_mini.png",
        "icon_elec_mini.png",
        "icon_puzzle_mini.png",
        "icon_run_mini.png",
        "icon_other_mini.png",
        "icon_video_mini.png",
        "icon_simul_mini.png",
        "icon_runfor_mini.png",
        "icon_sports_mini.png"
      },
      iconPushedName = {
        "icon_adv_mini_d.png",
        "icon_adv_mini_d.png",
        "icon_create_mini_d.png",
        "icon_battle_mini_d.png",
        "icon_elec_mini_d.png",
        "icon_puzzle_mini_d.png",
        "icon_run_mini_d.png",
        "icon_other_mini_d.png",
        "icon_video_mini_d.png",
        "icon_simul_mini_d.png",
        "icon_runfor_mini_d.png",
        "icon_sports_mini_d.png"
      }
    },
    [2] = {
      size = 52,
      iconName = {
        "icon_all_n.png",
        "icon_adv_n.png",
        "icon_create_n.png",
        "icon_battle_n.png",
        "icon_elec_n.png",
        "icon_puzzle_n.png",
        "icon_run_n.png",
        "icon_other_n.png",
        "icon_video_n.png",
        "icon_simul_n.png",
        "icon_runfor_n.png",
        "icon_sports_n.png"
      },
      iconPushedName = {
        "icon_all_n.png",
        "icon_adv_n.png",
        "icon_create_n.png",
        "icon_battle_n.png",
        "icon_elec_n.png",
        "icon_puzzle_n.png",
        "icon_run_n.png",
        "icon_other_n.png",
        "icon_video_n.png",
        "icon_simul_n.png",
        "icon_runfor_n.png",
        "icon_sports_n.png"
      }
    },
    [3] = {
      size = 44,
      iconName = {
        "icon_all_d.png",
        "icon_adv_d.png",
        "icon_create_d.png",
        "icon_battle_d.png",
        "icon_elec_d.png",
        "icon_puzzle_d.png",
        "icon_run_d.png",
        "icon_other_d.png",
        "icon_video_d.png",
        "icon_simul_d.png",
        "icon_runfor_d.png",
        "icon_sports_d.png"
      },
      iconPushedName = {
        "icon_all_d.png",
        "icon_adv_d.png",
        "icon_create_d.png",
        "icon_battle_d.png",
        "icon_elec_d.png",
        "icon_puzzle_d.png",
        "icon_run_d.png",
        "icon_other_d.png",
        "icon_video_d.png",
        "icon_simul_d.png",
        "icon_runfor_d.png",
        "icon_sports_d.png"
      }
    }
  }
end

function MapKindMgr:GetMapKinds(useType, iconType)
  if not useType or tonumber(useType) < 1 or tonumber(useType) > #self.define.useMapKindIds then
    return nil
  end
  if not iconType or tonumber(iconType) < 1 or tonumber(iconType) > #self.define.mapKindIcons then
    return nil
  end
  local mapKinds = {}
  local useMapKindId = self.define.useMapKindIds[useType]
  local mapKindIcon = self.define.mapKindIcons[iconType]
  for i = 1, #useMapKindId do
    local id = useMapKindId[i]
    for j = 1, #self.define.mapKinds do
      local tmpMapKind = self.define.mapKinds[j]
      if tmpMapKind.id == id then
        local mapKind = deep_copy_table(tmpMapKind)
        mapKind.size = mapKindIcon.size
        mapKind.iconName = mapKindIcon.iconName[j]
        mapKind.iconPushedName = mapKindIcon.iconPushedName[j]
        table.insert(mapKinds, mapKind)
        break
      end
    end
  end
  return mapKinds
end

function MapKindMgr:IdConvert(id, worldType)
  if id ~= nil then
    id = tonumber(id)
    if id < 0 then
      id = 8
    elseif id == 0 then
      id = GetLabel2Owtype(worldType)
    elseif 100 < id then
      id = id - 100
    end
  else
    id = 8
  end
  return id
end

function MapKindMgr:ShowKind(id, useType, iconType, worldType, label, icon, iconPushed)
  if id ~= nil and useType ~= nil and iconType ~= nil then
    id = self:IdConvert(id, worldType)
    local mapKinds = self:GetMapKinds(useType, iconType)
    if mapKinds ~= nil then
      local mapKind
      for i = 1, #mapKinds do
        if mapKinds[i].id == id then
          mapKind = mapKinds[i]
          break
        end
      end
      if mapKind ~= nil then
        if label then
          if label.SetText then
            label:SetText(GetS(mapKind.nameId))
          elseif label.setText then
            label:setText(GetS(mapKind.nameId))
          end
        end
        if icon then
          if icon.SetTexUV and icon.SetSize then
            icon:SetTexUV(mapKind.iconName)
            icon:SetSize(mapKind.size, mapKind.size)
          elseif icon.setIcon and icon.setSize then
            UIPackage:addPackage("miniui/miniworld/IconMapLabel")
            icon:setIcon("ui://IconMapLabel/" .. string.gsub(mapKind.iconName, ".png$", ""))
            icon:setSize(mapKind.size, mapKind.size)
          end
        end
        if iconPushed then
          if iconPushed.SetTexUV and iconPushed.SetSize then
            iconPushed:SetTexUV(mapKind.iconPushedName)
            iconPushed:SetSize(mapKind.size, mapKind.size)
          elseif iconPushed.setIcon and iconPushed.setSize then
            UIPackage:addPackage("miniui/miniworld/IconMapLabel")
            iconPushed:setIcon("ui://IconMapLabel/" .. string.gsub(mapKind.iconPushedName, ".png$", ""))
            iconPushed:setSize(mapKind.size, mapKind.size)
          end
        end
      end
    end
  end
end

function MapKindMgr:GetKindName(id, worldType)
  id = self:IdConvert(id, worldType)
  local mapKinds = self.define.mapKinds
  for i = 1, #self.define.mapKinds do
    local aMapKind = self.define.mapKinds[i]
    if aMapKind.id == id then
      return GetS(aMapKind.nameId)
    end
  end
  return GetS(3027)
end
