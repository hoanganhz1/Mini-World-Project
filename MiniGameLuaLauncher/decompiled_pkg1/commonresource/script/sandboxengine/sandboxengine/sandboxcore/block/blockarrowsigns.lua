local BaseClsName = "BlockBase"
local BlockArrowSigns = SandboxClass:Class("BlockArrowSigns", BaseClsName)

function BlockArrowSigns:destroy()
  self._superList[BaseClsName].destroy(self)
  BlockUtil:OGRE_RELEASE(self.m_Mtl)
end

function BlockArrowSigns:constructor(root)
  self._superList[BaseClsName].constructor(self, root)
end

function ArrowNotice_OnUse(player, world, x, y, z, dir)
  local placedir = player:getCurPlaceDir()
  local blockdata = world:getBlockData(x, y, z)
  local blockdir = bit.band(blockdata, 3)
  local toolId = player:getCurToolID()
  local blockid = world:getBlockID(x, y, z)
  local itemid1 = 0
  local itemid2 = 0
  local nx, ny, nz = NeighborBlock(x, y, z, dir)
  local face = ReverseDirection(dir)
  if toolId == BLOCK_SIGNS_ARROW or toolId == BLOCK_SIGNS_ARROW_HANG then
    itemid1 = BLOCK_SIGNS_ARROW
    itemid2 = BLOCK_SIGNS_ARROW_HANG
  else
    itemid1 = math.floor(toolId / 2) * 2
    itemid2 = itemid1 + 1
  end
  local ret = 1
  if dir == DIR_POS_Y then
    world:setBlockAll(nx, ny, nz, itemid1, ReverseDirection(placedir))
    world:setBlockAll(nx, ny + 1, nz, itemid1, 4)
    player:shortcutItemUsed()
    player:playBlockPlaceSound(itemid1, nx, ny, nz)
    ret = 0
    return true, ret
  elseif dir ~= DIR_NEG_Y then
    player:placeBlock(itemid2, nx, ny, nz, face)
    player:playBlockPlaceSound(itemid2, nx, ny, nz)
    ret = 0
    return true, ret
  end
  return false, ret
end

local angleList = {
  -90,
  90,
  180,
  0
}
local xOffsets = {
  -10,
  10,
  0,
  0
}
local yOffsets = {
  0,
  0,
  0,
  0
}
local zOffsets = {
  0,
  0,
  -10,
  10
}
local dir = 0
local x, y, z, angle, xOffset, yOffset, zOffset
local localCfg = {
  initCfg = {
    fontsize = 30,
    rectw = 320,
    recth = 150,
    realw = 80,
    realh = 40
  },
  backCfg = {
    x = 0,
    y = 1,
    z = 0,
    xOffset = {
      -23,
      23,
      0,
      0
    },
    yOffset = {
      0,
      0,
      0,
      0
    },
    zOffset = {
      0,
      0,
      -22,
      22
    },
    angle = {
      87.8,
      -92.2,
      -2.2,
      178.8
    }
  },
  dirAngleList = {
    -87.8,
    92.2,
    182.2,
    2.2
  },
  xOffsets = {
    -31,
    30,
    0,
    0
  },
  yOffsets = {
    50,
    50,
    50,
    50
  },
  zOffsets = {
    0,
    0,
    -31,
    30
  },
  dirAngleList1 = {
    -87.8,
    92.2,
    182.2,
    2.2
  },
  xOffsets1 = {
    11,
    -11,
    0,
    0
  },
  yOffsets1 = {
    175,
    175,
    175,
    175
  },
  zOffsets1 = {
    0,
    0,
    11,
    -11
  },
  yOffsets2 = {
    35,
    35,
    35,
    35
  },
  font_color = {
    r = 255,
    g = 0,
    b = 0
  }
}

function BlockArrowSigns_LoadArrowSignsCfg(idx, bFreestand, isUpBlock)
  local cfg = localCfg
  if cfg then
    if not bFreestand then
      angleList = cfg.dirAngleList
      xOffsets = cfg.xOffsets
      yOffsets = cfg.yOffsets
      zOffsets = cfg.zOffsets
    else
      angleList = cfg.dirAngleList1
      xOffsets = cfg.xOffsets1
      yOffsets = cfg.yOffsets1
      zOffsets = cfg.zOffsets1
      if isUpBlock then
        yOffsets = cfg.yOffsets2
      end
    end
    if cfg.backCfg then
      x = cfg.backCfg.x
      y = cfg.backCfg.y
      z = cfg.backCfg.z
      xOffset = cfg.backCfg.xOffset
      yOffset = cfg.backCfg.yOffset
      zOffset = cfg.backCfg.zOffset
      angle = cfg.backCfg.angle
    end
  end
  dir = idx + 1
  return xOffsets[dir], yOffsets[dir], zOffsets[dir], angleList[dir]
end

function BlockArrowSigns_GetArrowFontInitCfg()
  local fontsize = 12
  local rectw = 130
  local recth = 75
  local realw = 40
  local realh = 20
  local cfg = localCfg
  if cfg and cfg.initCfg then
    fontsize = cfg.initCfg.fontsize
    rectw = cfg.initCfg.rectw
    recth = cfg.initCfg.recth
    realw = cfg.initCfg.realw
    realh = cfg.initCfg.realh
  end
  return fontsize, rectw, recth, realw, realh
end

function BlockArrowSigns_GetTextBackCfg()
  return x, y, z, xOffset[dir], yOffset[dir], zOffset[dir], angle[dir]
end

function BlockArrowSigns_GetArrowFontColor()
  local r = 255
  local g = 255
  local b = 255
  local cfg = localCfg
  if cfg and cfg.font_color then
    r = cfg.font_color.r
    g = cfg.font_color.g
    b = cfg.font_color.b
  end
  return r, g, b
end
