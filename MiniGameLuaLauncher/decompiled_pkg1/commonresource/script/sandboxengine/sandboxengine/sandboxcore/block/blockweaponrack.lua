local BaseClsName = "BlockBase"
local BlockWeaponRack = SandboxClass:Class("BlockWeaponRack", BaseClsName)

function BlockWeaponRack:destroy()
  self._superList[BaseClsName].destroy(self)
  BlockUtil:OGRE_RELEASE(self.m_Mtl)
end

function BlockWeaponRack:constructor(root)
  self._superList[BaseClsName].constructor(self, root)
end

local localCfg = {
  getForwardOffset = function(itemid, dir)
    local offset = 35
    return offset
  end,
  getStrafingOffset = function(itemid, dir)
    local strafing_offset = 0
    return strafing_offset
  end,
  getUpOffset = function(itemid, dir)
    local offset = 0
    if itemid == 11061 then
      offset = 450
    end
    if itemid == 12012 then
      offset = 450
    end
    if itemid == 12003 then
      offset = 450
    end
    if itemid == 12005 then
      offset = 450
    end
    if itemid == 11569 then
      offset = -300
    end
    if itemid == 12304 then
      offset = 450
    end
    if itemid == 11580 then
      offset = -300
    end
    if itemid == 11581 then
      offset = -300
    end
    if itemid == 11582 then
      offset = -300
    end
    if itemid == 11583 then
      offset = -300
    end
    if itemid == 11584 then
      offset = -300
    end
    if itemid == 11585 then
      offset = -300
    end
    if itemid == 11667 then
      offset = -300
    end
    if itemid == 11034 then
      offset = 100
    end
    if itemid == 11035 then
      offset = -100
    end
    return offset
  end,
  getScale = function(itemid, dir)
    local scale = 1.2
    if itemid == 11014 then
      scale = 1.35
    end
    if itemid == 11015 then
      scale = 1.35
    end
    if itemid == 11021 then
      scale = 1.4
    end
    if itemid == 11022 then
      scale = 1.4
    end
    if itemid == 11023 then
      scale = 1.4
    end
    if itemid == 11024 then
      scale = 1.4
    end
    if itemid == 11025 then
      scale = 1.4
    end
    if itemid == 11062 then
      scale = 1.4
    end
    if itemid == 11056 then
      scale = 0.07
    end
    if itemid == 11061 then
      scale = 1.7
    end
    if itemid == 11230 then
      scale = 2.5
    end
    if itemid == 12316 then
      scale = 2
    end
    if itemid == 12010 then
      scale = 1.8
    end
    if itemid == 12012 then
      scale = 1.7
    end
    if itemid == 12003 then
      scale = 1.7
    end
    if itemid == 12005 then
      scale = 1.7
    end
    if itemid == 12009 then
      scale = 1.7
    end
    if itemid == 12004 then
      scale = 1.9
    end
    if itemid == 12013 then
      scale = 1.9
    end
    if itemid == 11569 then
      scale = 1.9
    end
    if itemid == 11613 then
      scale = 1.9
    end
    if itemid == 11614 then
      scale = 1.9
    end
    if itemid == 11615 then
      scale = 1.9
    end
    if itemid == 11616 then
      scale = 1.9
    end
    if itemid == 12301 then
      scale = 2.5
    end
    if itemid == 12302 then
      scale = 2.5
    end
    if itemid == 12303 then
      scale = 2.5
    end
    if itemid == 12304 then
      scale = 1.7
    end
    if itemid == 12305 then
      scale = 1.7
    end
    if itemid == 12306 then
      scale = 1.7
    end
    if itemid == 12307 then
      scale = 1.7
    end
    if itemid == 12309 then
      scale = 1.7
    end
    if itemid == 12310 then
      scale = 1.7
    end
    if itemid == 12281 then
      scale = 1.5
    end
    if itemid == 12589 then
      scale = 1.5
    end
    if itemid == 11580 then
      scale = 2.9
    end
    if itemid == 11581 then
      scale = 2.9
    end
    if itemid == 11582 then
      scale = 2.9
    end
    if itemid == 11583 then
      scale = 2.9
    end
    if itemid == 11584 then
      scale = 2.9
    end
    if itemid == 11585 then
      scale = 2.9
    end
    if itemid == 11667 then
      scale = 2.9
    end
    if itemid == 11668 then
      scale = 2.5
    end
    if itemid == 11035 then
      scale = 1.6
    end
    if itemid == 12001 then
      scale = 2.3
    end
    if itemid == 12002 then
      scale = 2.1
    end
    if itemid == 12063 then
      scale = 1.9
    end
    if itemid == 12829 then
      scale = 0.1
    end
    if itemid == 12317 then
      scale = 1.7
    end
    if itemid == 12318 then
      scale = 1.7
    end
    if itemid == 12319 then
      scale = 1.7
    end
    if itemid == 12721 then
      scale = 1.5
    end
    if 540001 <= itemid and itemid <= 540565 then
      scale = 0.1
    end
    return scale
  end,
  getPitch = function(itemid, dir)
    local pitch = 0
    local gundef = DefMgr:getGunDef(itemid)
    if gundef then
      pitch = -90
    end
    if itemid == 11005 then
      pitch = -90
    end
    if itemid == 11015 then
      pitch = -80
    end
    if itemid == 11061 then
      pitch = -180
    end
    if itemid == 12012 then
      pitch = -180
    end
    if itemid == 12003 then
      pitch = -180
    end
    if itemid == 12005 then
      pitch = -180
    end
    if itemid == 12304 then
      pitch = -180
    end
    if itemid == 12283 then
      pitch = -90
    end
    if itemid == 12284 then
      pitch = -90
    end
    if itemid == 12288 then
      pitch = -90
    end
    if itemid == 12294 then
      pitch = -90
    end
    if itemid == 12721 then
      pitch = -60
    end
    if itemid == 12722 then
      pitch = -60
    end
    if itemid == 12723 then
      pitch = -60
    end
    if itemid == 12724 then
      pitch = -60
    end
    if itemid == 12725 then
      pitch = -60
    end
    return pitch
  end,
  getYaw = function(itemid, dir)
    local arr = {
      90,
      -90,
      0,
      180
    }
    return arr[dir + 1]
  end,
  getItemFaceYaw = function(self, itemid, dir)
    local yaw = self.getYaw(itemid, dir)
    yaw = yaw + 90
    if itemid == 12063 then
      yaw = yaw + 90
    end
    if itemid == 12301 then
      yaw = yaw + 90
    end
    if itemid == 12302 then
      yaw = yaw + 90
    end
    if itemid == 12303 then
      yaw = yaw + 90
    end
    if itemid == 12305 then
      yaw = yaw + 90
    end
    if itemid == 12306 then
      yaw = yaw + 60
    end
    if itemid == 12307 then
      yaw = yaw + 60
    end
    if itemid == 12309 then
      yaw = yaw - 90
    end
    if itemid == 12310 then
      yaw = yaw - 90
    end
    if itemid == 12317 then
      yaw = yaw - 90
    end
    if itemid == 12318 then
      yaw = yaw - 90
    end
    if itemid == 12319 then
      yaw = yaw - 90
    end
    if itemid == 12281 then
      yaw = yaw - 90
    end
    if itemid == 12283 then
      yaw = yaw + 90
    end
    if itemid == 12589 then
      yaw = yaw - 90
    end
    if itemid == 11031 then
      yaw = yaw - 90
    end
    if itemid == 11032 then
      yaw = yaw - 90
    end
    if itemid == 11033 then
      yaw = yaw - 90
    end
    if itemid == 11034 then
      yaw = yaw - 90
    end
    if itemid == 11035 then
      yaw = yaw - 90
    end
    if itemid == 11056 then
      yaw = yaw - 90
    end
    if itemid == 12829 then
      yaw = yaw - 90
    end
    if 540001 <= itemid and itemid <= 540565 then
      yaw = yaw - 90
    end
    return yaw
  end,
  getForwardOffset2 = function(itemid, dir, itemIdx)
    local offset = 35
    return offset
  end,
  getStrafingOffset2 = function(itemid, dir, itemIdx)
    local strafing_offset = 0
    if 0 < itemIdx then
      return strafing_offset + 20
    end
    return strafing_offset - 20
  end,
  getUpOffset2 = function(itemid, dir, itemIdx)
    local offset = 0
    if 0 < itemIdx then
      if itemid == 11061 then
        offset = 450
      end
      if itemid == 12012 then
        offset = 450
      end
      if itemid == 12003 then
        offset = 450
      end
      if itemid == 12005 then
        offset = 450
      end
      if itemid == 11569 then
        offset = -300
      end
      if itemid == 12304 then
        offset = 450
      end
      if itemid == 11580 then
        offset = -300
      end
      if itemid == 11581 then
        offset = -300
      end
      if itemid == 11582 then
        offset = -300
      end
      if itemid == 11583 then
        offset = -300
      end
      if itemid == 11584 then
        offset = -300
      end
      if itemid == 11585 then
        offset = -300
      end
      if itemid == 11667 then
        offset = -300
      end
      if itemid == 11034 then
        offset = 100
      end
      if itemid == 11035 then
        offset = -100
      end
      return offset
    end
    if itemid == 11061 then
      offset = 450
    end
    if itemid == 12012 then
      offset = 450
    end
    if itemid == 12003 then
      offset = 450
    end
    if itemid == 12005 then
      offset = 450
    end
    if itemid == 11569 then
      offset = -300
    end
    if itemid == 12304 then
      offset = 450
    end
    if itemid == 11580 then
      offset = -300
    end
    if itemid == 11581 then
      offset = -300
    end
    if itemid == 11582 then
      offset = -300
    end
    if itemid == 11583 then
      offset = -300
    end
    if itemid == 11584 then
      offset = -300
    end
    if itemid == 11585 then
      offset = -300
    end
    if itemid == 11667 then
      offset = -300
    end
    if itemid == 11034 then
      offset = 100
    end
    if itemid == 11035 then
      offset = -100
    end
    return offset
  end,
  getScale2 = function(itemid, dir, itemIdx)
    local scale = 1.2
    if 0 < itemIdx then
      if itemid == 11014 then
        scale = 1.35
      end
      if itemid == 11015 then
        scale = 1.35
      end
      if itemid == 11021 then
        scale = 1.4
      end
      if itemid == 11022 then
        scale = 1.4
      end
      if itemid == 11023 then
        scale = 1.4
      end
      if itemid == 11024 then
        scale = 1.4
      end
      if itemid == 11025 then
        scale = 1.4
      end
      if itemid == 11062 then
        scale = 1.4
      end
      if itemid == 11056 then
        scale = 0.07
      end
      if itemid == 11061 then
        scale = 1.7
      end
      if itemid == 11230 then
        scale = 2.5
      end
      if itemid == 12316 then
        scale = 2
      end
      if itemid == 12010 then
        scale = 1.8
      end
      if itemid == 12012 then
        scale = 1.7
      end
      if itemid == 12003 then
        scale = 1.7
      end
      if itemid == 12005 then
        scale = 1.7
      end
      if itemid == 12009 then
        scale = 1.7
      end
      if itemid == 12004 then
        scale = 1.9
      end
      if itemid == 12013 then
        scale = 1.9
      end
      if itemid == 11569 then
        scale = 1.9
      end
      if itemid == 11613 then
        scale = 1.9
      end
      if itemid == 11614 then
        scale = 1.9
      end
      if itemid == 11615 then
        scale = 1.9
      end
      if itemid == 11616 then
        scale = 1.9
      end
      if itemid == 12301 then
        scale = 2.5
      end
      if itemid == 12302 then
        scale = 2.5
      end
      if itemid == 12303 then
        scale = 2.5
      end
      if itemid == 12304 then
        scale = 1.7
      end
      if itemid == 12305 then
        scale = 1.7
      end
      if itemid == 12306 then
        scale = 1.7
      end
      if itemid == 12307 then
        scale = 1.7
      end
      if itemid == 12309 then
        scale = 1.7
      end
      if itemid == 12310 then
        scale = 1.7
      end
      if itemid == 12281 then
        scale = 1.5
      end
      if itemid == 12589 then
        scale = 1.5
      end
      if itemid == 11580 then
        scale = 2.9
      end
      if itemid == 11581 then
        scale = 2.9
      end
      if itemid == 11582 then
        scale = 2.9
      end
      if itemid == 11583 then
        scale = 2.9
      end
      if itemid == 11584 then
        scale = 2.9
      end
      if itemid == 11585 then
        scale = 2.9
      end
      if itemid == 11667 then
        scale = 2.9
      end
      if itemid == 11668 then
        scale = 2.5
      end
      if itemid == 11035 then
        scale = 1.6
      end
      if itemid == 12001 then
        scale = 2.3
      end
      if itemid == 12002 then
        scale = 2.1
      end
      if itemid == 12063 then
        scale = 1.9
      end
      if itemid == 12829 then
        scale = 0.1
      end
      if itemid == 12317 then
        scale = 1.7
      end
      if itemid == 12318 then
        scale = 1.7
      end
      if itemid == 12319 then
        scale = 1.7
      end
      if itemid == 12721 then
        scale = 1.5
      end
      if 540001 <= itemid and itemid <= 540565 then
        scale = 0.1
      end
      return scale
    end
    if itemid == 11014 then
      scale = 1.35
    end
    if itemid == 11015 then
      scale = 1.35
    end
    if itemid == 11021 then
      scale = 1.4
    end
    if itemid == 11022 then
      scale = 1.4
    end
    if itemid == 11023 then
      scale = 1.4
    end
    if itemid == 11024 then
      scale = 1.4
    end
    if itemid == 11025 then
      scale = 1.4
    end
    if itemid == 11062 then
      scale = 1.4
    end
    if itemid == 11056 then
      scale = 0.07
    end
    if itemid == 11061 then
      scale = 1.7
    end
    if itemid == 11230 then
      scale = 2.5
    end
    if itemid == 12316 then
      scale = 2
    end
    if itemid == 12010 then
      scale = 1.8
    end
    if itemid == 12012 then
      scale = 1.7
    end
    if itemid == 12003 then
      scale = 1.7
    end
    if itemid == 12005 then
      scale = 1.7
    end
    if itemid == 12009 then
      scale = 1.7
    end
    if itemid == 12004 then
      scale = 1.9
    end
    if itemid == 12013 then
      scale = 1.9
    end
    if itemid == 11569 then
      scale = 1.9
    end
    if itemid == 11613 then
      scale = 1.9
    end
    if itemid == 11614 then
      scale = 1.9
    end
    if itemid == 11615 then
      scale = 1.9
    end
    if itemid == 11616 then
      scale = 1.9
    end
    if itemid == 12301 then
      scale = 2.5
    end
    if itemid == 12302 then
      scale = 2.5
    end
    if itemid == 12303 then
      scale = 2.5
    end
    if itemid == 12304 then
      scale = 1.7
    end
    if itemid == 12305 then
      scale = 1.7
    end
    if itemid == 12306 then
      scale = 1.7
    end
    if itemid == 12307 then
      scale = 1.7
    end
    if itemid == 12309 then
      scale = 1.7
    end
    if itemid == 12310 then
      scale = 1.7
    end
    if itemid == 12281 then
      scale = 1.5
    end
    if itemid == 12589 then
      scale = 1.5
    end
    if itemid == 11580 then
      scale = 2.9
    end
    if itemid == 11581 then
      scale = 2.9
    end
    if itemid == 11582 then
      scale = 2.9
    end
    if itemid == 11583 then
      scale = 2.9
    end
    if itemid == 11584 then
      scale = 2.9
    end
    if itemid == 11585 then
      scale = 2.9
    end
    if itemid == 11667 then
      scale = 2.9
    end
    if itemid == 11668 then
      scale = 2.5
    end
    if itemid == 11035 then
      scale = 1.6
    end
    if itemid == 12001 then
      scale = 2.3
    end
    if itemid == 12002 then
      scale = 2.1
    end
    if itemid == 12063 then
      scale = 1.9
    end
    if itemid == 12829 then
      scale = 0.1
    end
    if itemid == 12317 then
      scale = 1.7
    end
    if itemid == 12318 then
      scale = 1.7
    end
    if itemid == 12319 then
      scale = 1.7
    end
    if itemid == 12721 then
      scale = 1.5
    end
    if 540001 <= itemid and itemid <= 540565 then
      scale = 0.1
    end
    return scale
  end,
  getPitch2 = function(itemid, dir, itemIdx)
    local pitch = 0
    if 0 < itemIdx then
      if itemid == 11005 then
        pitch = -90
      end
      if itemid == 11015 then
        pitch = -80
      end
      if itemid == 11061 then
        pitch = -180
      end
      if itemid == 12012 then
        pitch = -180
      end
      if itemid == 12003 then
        pitch = -180
      end
      if itemid == 12005 then
        pitch = -180
      end
      if itemid == 12304 then
        pitch = -180
      end
      if itemid == 12283 then
        pitch = -90
      end
      if itemid == 12284 then
        pitch = -90
      end
      if itemid == 12288 then
        pitch = -90
      end
      if itemid == 12294 then
        pitch = -90
      end
      if itemid == 12721 then
        pitch = -60
      end
      if itemid == 12722 then
        pitch = -60
      end
      if itemid == 12723 then
        pitch = -60
      end
      if itemid == 12724 then
        pitch = -60
      end
      if itemid == 12725 then
        pitch = -60
      end
      return pitch
    end
    local gundef = DefMgr:getGunDef(itemid)
    if gundef then
      pitch = -90
    end
    if itemid == 11005 then
      pitch = -90
    end
    if itemid == 11015 then
      pitch = -80
    end
    if itemid == 11061 then
      pitch = -180
    end
    if itemid == 12012 then
      pitch = -180
    end
    if itemid == 12003 then
      pitch = -180
    end
    if itemid == 12005 then
      pitch = -180
    end
    if itemid == 12304 then
      pitch = -180
    end
    if itemid == 12283 then
      pitch = -90
    end
    if itemid == 12284 then
      pitch = -90
    end
    if itemid == 12288 then
      pitch = -90
    end
    if itemid == 12294 then
      pitch = -90
    end
    if itemid == 12721 then
      pitch = -60
    end
    if itemid == 12722 then
      pitch = -60
    end
    if itemid == 12723 then
      pitch = -60
    end
    if itemid == 12724 then
      pitch = -60
    end
    if itemid == 12725 then
      pitch = -60
    end
    return pitch
  end,
  getYaw2 = function(itemid, dir, itemIdx)
    local arr = {
      90,
      -90,
      0,
      180
    }
    return arr[dir + 1]
  end,
  getItemFaceYaw2 = function(self, itemid, dir, itemIdx)
    local yaw = self.getYaw(itemid, dir)
    yaw = yaw + 90
    if 0 < itemIdx then
      if itemid == 12063 then
        yaw = yaw + 90
      end
      if itemid == 12301 then
        yaw = yaw + 90
      end
      if itemid == 12302 then
        yaw = yaw + 90
      end
      if itemid == 12303 then
        yaw = yaw + 90
      end
      if itemid == 12305 then
        yaw = yaw + 90
      end
      if itemid == 12306 then
        yaw = yaw + 60
      end
      if itemid == 12307 then
        yaw = yaw + 60
      end
      if itemid == 12309 then
        yaw = yaw - 90
      end
      if itemid == 12310 then
        yaw = yaw - 90
      end
      if itemid == 12317 then
        yaw = yaw - 90
      end
      if itemid == 12318 then
        yaw = yaw - 90
      end
      if itemid == 12319 then
        yaw = yaw - 90
      end
      if itemid == 12281 then
        yaw = yaw - 90
      end
      if itemid == 12283 then
        yaw = yaw + 90
      end
      if itemid == 12589 then
        yaw = yaw - 90
      end
      if itemid == 11031 then
        yaw = yaw - 90
      end
      if itemid == 11032 then
        yaw = yaw - 90
      end
      if itemid == 11033 then
        yaw = yaw - 90
      end
      if itemid == 11034 then
        yaw = yaw - 90
      end
      if itemid == 11035 then
        yaw = yaw - 90
      end
      if itemid == 11056 then
        yaw = yaw - 90
      end
      if itemid == 12829 then
        yaw = yaw - 90
      end
      if 540001 <= itemid and itemid <= 540565 then
        yaw = yaw - 90
      end
      return yaw
    end
    if itemid == 12063 then
      yaw = yaw + 90
    end
    if itemid == 12301 then
      yaw = yaw + 90
    end
    if itemid == 12302 then
      yaw = yaw + 90
    end
    if itemid == 12303 then
      yaw = yaw + 90
    end
    if itemid == 12305 then
      yaw = yaw + 90
    end
    if itemid == 12306 then
      yaw = yaw + 60
    end
    if itemid == 12307 then
      yaw = yaw + 60
    end
    if itemid == 12309 then
      yaw = yaw - 90
    end
    if itemid == 12310 then
      yaw = yaw - 90
    end
    if itemid == 12317 then
      yaw = yaw - 90
    end
    if itemid == 12318 then
      yaw = yaw - 90
    end
    if itemid == 12319 then
      yaw = yaw - 90
    end
    if itemid == 12281 then
      yaw = yaw - 90
    end
    if itemid == 12283 then
      yaw = yaw + 90
    end
    if itemid == 12589 then
      yaw = yaw - 90
    end
    if itemid == 11031 then
      yaw = yaw - 90
    end
    if itemid == 11032 then
      yaw = yaw - 90
    end
    if itemid == 11033 then
      yaw = yaw - 90
    end
    if itemid == 11034 then
      yaw = yaw - 90
    end
    if itemid == 11035 then
      yaw = yaw - 90
    end
    if itemid == 11056 then
      yaw = yaw - 90
    end
    if itemid == 12829 then
      yaw = yaw - 90
    end
    if 540001 <= itemid and itemid <= 540565 then
      yaw = yaw - 90
    end
    return yaw
  end
}

function BlockWeaponRack_LoadDynamicCfg(itemid, dir, isDoubleWeapon, itemIdx)
  local yaw = 0
  local pitch = 0
  local itemFaceYaw = 0
  local forward_offset = 0
  local strafing_offset = 0
  local up_offset = 0
  local scale = 0
  local cfg = localCfg
  if cfg then
    if isDoubleWeapon then
      yaw = cfg.getYaw2(itemid, dir, itemIdx)
      pitch = cfg.getPitch2(itemid, dir, itemIdx)
      scale = cfg.getScale2(itemid, dir, itemIdx)
      forward_offset = cfg.getForwardOffset2(itemid, dir, itemIdx)
      strafing_offset = cfg.getStrafingOffset2(itemid, dir, itemIdx)
      up_offset = cfg.getUpOffset2(itemid, dir, itemIdx)
      itemFaceYaw = cfg:getItemFaceYaw2(itemid, dir, itemIdx)
    else
      yaw = cfg.getYaw(itemid, dir)
      pitch = cfg.getPitch(itemid, dir)
      scale = cfg.getScale(itemid, dir)
      forward_offset = cfg.getForwardOffset(itemid, dir)
      strafing_offset = cfg.getStrafingOffset(itemid, dir)
      up_offset = cfg.getUpOffset(itemid, dir)
      itemFaceYaw = cfg:getItemFaceYaw(itemid, dir)
    end
  end
  return yaw, pitch, forward_offset, up_offset, scale, strafing_offset, itemFaceYaw
end
