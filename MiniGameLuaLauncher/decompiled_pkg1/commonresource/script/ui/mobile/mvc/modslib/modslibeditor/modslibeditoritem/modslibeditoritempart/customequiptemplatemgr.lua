local CustomEquipTemplateMgr = Class("CustomEquipTemplateMgr")
local instance

function CustomEquipTemplateMgr:GetInst()
  if instance == nil then
    instance = ClassList.CustomEquipTemplateMgr.instance()
  end
  return instance
end

function CustomEquipTemplateMgr:Init()
  self.define = {}
  self.define.TemplateCfg = {
    {
      itemID = 12226,
      partList = {
        {
          nAnchorID = 106,
          x = 0,
          y = 33,
          z = -61,
          yaw = 0,
          pitch = 95,
          roll = 0,
          scaleX = 0.9,
          scaleY = 1.2,
          scaleZ = 0.9
        }
      }
    },
    {
      itemID = 12227,
      partList = {
        {
          nAnchorID = 105,
          x = -19,
          y = 11,
          z = -59,
          yaw = 0,
          pitch = 95,
          roll = 0,
          scaleX = 0.5,
          scaleY = 0.6,
          scaleZ = 0.6
        }
      }
    },
    {
      itemID = 12228,
      partList = {
        {
          nAnchorID = 108,
          x = -11,
          y = 9,
          z = -39,
          yaw = 0,
          pitch = 95,
          roll = 0,
          scaleX = 0.4,
          scaleY = 0.4,
          scaleZ = 0.6
        }
      }
    },
    {
      itemID = 12229,
      partList = {
        {
          nAnchorID = 102,
          x = -17,
          y = 17,
          z = -37,
          yaw = 0,
          pitch = 90,
          roll = 0,
          scaleX = 0.5,
          scaleY = 0.5,
          scaleZ = 0.5
        },
        {
          nAnchorID = 103,
          x = -14,
          y = 18,
          z = -37,
          yaw = 0,
          pitch = 90,
          roll = 0,
          scaleX = 0.5,
          scaleY = 0.5,
          scaleZ = 0.5
        }
      }
    },
    {
      itemID = 12230,
      partList = {
        {
          nAnchorID = 1105,
          x = 39,
          y = 40,
          z = -53,
          yaw = -90,
          pitch = 180,
          roll = 90,
          scaleX = 0.4,
          scaleY = 0.4,
          scaleZ = 0.3
        }
      }
    }
  }
  self.define.EmptyCfg = {
    {
      slotID = 8,
      anchorList = {
        106,
        106,
        106
      }
    },
    {
      slotID = 9,
      anchorList = {
        105,
        110,
        111
      }
    },
    {
      slotID = 10,
      anchorList = {
        112,
        113,
        108
      }
    },
    {
      slotID = 11,
      anchorList = {
        102,
        103,
        102
      }
    },
    {
      slotID = 16,
      anchorList = {
        1105,
        1105,
        1105
      }
    }
  }
end

function CustomEquipTemplateMgr:GetPartListByItemID(itemID)
  for i = 1, #self.define.TemplateCfg do
    if itemID == self.define.TemplateCfg[i].itemID then
      local partList = self.define.TemplateCfg[i].partList
      return partList
    end
  end
  return nil
end

function CustomEquipTemplateMgr:GetAnchorListBySlotID(slotID)
  for i = 1, #self.define.EmptyCfg do
    if self.define.EmptyCfg[i].slotID == slotID then
      return self.define.EmptyCfg[i].anchorList
    end
  end
  return nil
end
