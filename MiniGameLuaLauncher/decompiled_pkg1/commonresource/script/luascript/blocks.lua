function OpenWindowOnBlock(blockid, x, y, z)
  OpenCraftUIByBlockId(blockid)
  
  OpenFuseTableByBlockId(blockid)
  if blockid == 794 then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/adventure",
      "miniui/miniworld/common",
      "miniui/miniworld/c_ingame",
      "miniui/miniworld/c_login"
    })
    GetInst("MiniUIManager"):OpenUI("PotFrame", "miniui/miniworld/adventure/", "PotFrameAutoGen", {
      level = 1,
      x = x,
      y = y,
      z = z
    })
  elseif blockid == 795 then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/adventure",
      "miniui/miniworld/common",
      "miniui/miniworld/c_ingame",
      "miniui/miniworld/c_login"
    })
    GetInst("MiniUIManager"):OpenUI("PotFrame", "miniui/miniworld/adventure/", "PotFrameAutoGen", {
      level = 2,
      x = x,
      y = y,
      z = z
    })
  end
  if blockid == 802 or blockid == 798 or blockid == 799 or blockid == 968 or blockid == 973 or blockid == 978 then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/compose"
    })
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/c_innerCommon"
    })
    GetInst("MiniUIManager"):OpenUI("main_furnace", "miniui/miniworld/compose", "MiniUIFurnaceMain", {itemId = blockid})
  end
  local frame
  if blockid == 1143 then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/adventure",
      "miniui/miniworld/common",
      "miniui/miniworld/c_ingame",
      "miniui/miniworld/c_login"
    })
    GetInst("MiniUIManager"):OpenUI("EditBookFrame", "miniui/miniworld/adventure/", "EditBookFrameAutoGen", {})
  elseif CurWorld:isCreativeMode() then
    return
  end
end

function CraftingTable_OnClick(x, y, z, toolid)
  if not CurWorld:isCreativeMode() then
    return true
  end
  return true
end

function EnchantTable_OnClick(x, y, z, toolid)
  if not CurWorld:isCreativeMode() then
    enchantframe = getglobal("EnchantFrame")
    Enchant_Type = 2
    enchantframe:Show()
    return true
  end
  return true
end

function Anvil_OnClick(x, y, z, toolid)
  if not CurWorld:isCreativeMode() then
    repairframe = getglobal("RepairFrame")
    UIFrameMgr:frameShow(repairframe)
    return true
  end
  return true
end

function Furnace_OnClick(x, y, z, toolid)
  return false
end

function StorageBox_OnClick(x, y, z, toolid)
  return false
end

function TreasureBox_OnClick(x, y, z, toolid)
  if not CurWorld:isCreativeMode() then
    blockdata = CurWorld:getBlockData(x, y, z)
    if blockdata >= 4 then
      return true
    end
    dir = blockdata % 4
    CurAttachedStorage = CurWorld:getContainerMgr():getStorageBox(x, y, z)
    CurAttachedStorage:append(nil)
    ClientBackpack:attachContainer(CurAttachedStorage)
    UIFrameMgr:frameShow(StorageBoxFrame)
    return true
  end
  return true
end

local BlockRemoveCullingCfg = {
  [0] = true,
  [11] = true,
  [12] = true,
  [133] = 134,
  [134] = 133,
  [500] = true,
  range = {
    [{3, 6}] = true,
    [{100, 101}] = {
      100,
      101,
      102,
      103
    },
    [{102, 103}] = 101,
    [{1120, 1135}] = true,
    [104] = {
      400,
      401,
      402,
      403,
      404,
      405,
      406,
      101,
      107
    },
    [124] = {
      407,
      536,
      6
    },
    [116] = 445,
    [118] = 446,
    [106] = 448,
    [116] = {
      448,
      401,
      447
    }
  }
}

local function syncBlockRemoveConfigRange()
  local range = BlockRemoveCullingCfg.range
  if not range or type(range) ~= "table" then
    return
  end
  for key, val in pairs(range) do
    if type(key) == "table" then
      local min = key[1]
      local max = key[2]
      if type(min) == "number" and type(max) == "number" and min < max then
        for i = min, max do
          BlockRemoveCullingCfg[i] = BlockRemoveCullingCfg[i] or val
        end
      end
    end
  end
  BlockRemoveCullingCfg.range = nil
end

function CullingBlockRemoveConfig(oldid, newid)
  syncBlockRemoveConfigRange()
  local val = BlockRemoveCullingCfg[oldid]
  if val then
    local valtype = type(val)
    if valtype == "boolean" then
      return true
    elseif valtype == "number" then
      return val == newid
    elseif valtype == "table" then
      for _, blockid in ipairs(val) do
        if blockid == newid then
          return true
        end
      end
    end
  end
  return false
end

function CustomModelPlaceMob(modeltype)
  if modeltype == 0 then
    return true
  elseif modeltype == 50 then
    return true
  elseif modeltype == 100 then
    return true
  end
  return false
end

local flowerpots = {
  [928] = true,
  [929] = true,
  [946] = true,
  [947] = true,
  [948] = true
}

function isBlockNoNeedDir(blockid)
  if IsColorBlock(blockid) then
    return true
  end
  if flowerpots[blockid] then
    return true
  end
  return false
end
