local RoleAttrManager = Class("RoleAttrManager")
local instance

function RoleAttrManager:GetInst()
  if not instance then
    instance = ClassList.RoleAttrManager.instance()
  end
  return instance
end

function RoleAttrManager:Init()
  self.particles = "particles/hand2.ent"
  self.t_ExtractPropTag = {}
  self.BaseAttrGroupList = {
    {
      titleName = GetS(34179),
      itemListMaxNum = 4,
      itemList = {
        {
          PATTR = PATTR_ATTACKPHY,
          icon = {
            uvName = "icon_atk",
            w = "17",
            h = "17"
          },
          title = GetS(34180),
          basePoint = 100,
          detailItemMaxNum = 4,
          detailList = {
            {
              title = GetS(34233),
              basePoint = 100,
              increment = 10,
              nAttackType = ATTACK_PUNCH
            },
            {
              title = GetS(34234),
              basePoint = 100,
              increment = 10,
              nAttackType = ATTACK_RANGE
            },
            {
              title = GetS(34235),
              basePoint = 100,
              increment = 10,
              nAttackType = ATTACK_EXPLODE
            }
          }
        },
        {
          PATTR = PATTR_ATTACKELEM,
          icon = {
            uvName = "icon_matk",
            w = "12",
            h = "17"
          },
          title = GetS(34181),
          basePoint = 50,
          detailItemMaxNum = 4,
          detailList = {
            {
              title = GetS(34236),
              basePoint = 50,
              increment = 5,
              nAttackType = ATTACK_FIRE
            },
            {
              title = GetS(34237),
              basePoint = 50,
              increment = 5,
              nAttackType = ATTACK_POISON
            },
            {
              title = GetS(34238),
              basePoint = 50,
              increment = 5,
              nAttackType = ATTACK_WITHER
            }
          }
        }
      }
    },
    {
      titleName = GetS(34182),
      itemListMaxNum = 4,
      itemList = {
        {
          PATTR = PATTR_DEFPHY,
          icon = {
            uvName = "icon_def",
            w = "15",
            h = "17"
          },
          title = GetS(34183),
          basePoint = 100,
          detailItemMaxNum = 4,
          detailList = {
            {
              title = GetS(34239),
              basePoint = 100,
              increment = 10,
              nDefenseType = ATTACK_PUNCH
            },
            {
              title = GetS(34240),
              basePoint = 100,
              increment = 10,
              nDefenseType = ATTACK_RANGE
            },
            {
              title = GetS(34241),
              basePoint = 100,
              increment = 10,
              nDefenseType = ATTACK_EXPLODE
            }
          }
        },
        {
          PATTR = PATTR_DEFELEM,
          icon = {
            uvName = "icon_mdef",
            w = "15",
            h = "17"
          },
          title = GetS(34184),
          basePoint = 40,
          detailItemMaxNum = 4,
          detailList = {
            {
              title = GetS(34242),
              basePoint = 40,
              increment = 8,
              nDefenseType = ATTACK_FIRE
            },
            {
              title = GetS(34243),
              basePoint = 40,
              increment = 8,
              nDefenseType = ATTACK_POISON
            },
            {
              title = GetS(34244),
              basePoint = 40,
              increment = 8,
              nDefenseType = ATTACK_WITHER
            },
            {
              title = GetS(33060),
              basePoint = 40,
              increment = 8,
              nDefenseType = ATTACK_ICE
            }
          }
        }
      }
    },
    {
      titleName = GetS(34185),
      itemListMaxNum = 4,
      itemList = {
        {
          PATTR = PATTR_SPEED,
          icon = {
            uvName = "icon_dex",
            w = "14",
            h = "14"
          },
          title = GetS(34186),
          basePoint = 10,
          detailItemMaxNum = 4,
          detailList = {}
        }
      }
    }
  }
  self.RoleFrame_NeedEndDrag = true
end

function RoleAttrManager:GetParticles()
  return self.particles
end

function RoleAttrManager:AddExtractPropTag(id)
  self.t_ExtractPropTag[id] = true
  self:CheckBackpackBtnRedTag()
end

function RoleAttrManager:ClearExtractPropTag()
  self.t_ExtractPropTag = {}
end

function RoleAttrManager:CheckExtractPropTag(grid_index, redTag, type)
  if not ClientBackpack or not redTag then
    return
  end
  local itemId = ClientBackpack:getGridItem(grid_index)
  if type == "show" then
    if 0 < itemId and self.t_ExtractPropTag[itemId] then
      if redTag.Show then
        redTag:Show()
      elseif redTag.setVisible then
        redTag:setVisible(true)
      end
    elseif redTag.Hide then
      redTag:Hide()
    elseif redTag.setVisible then
      redTag:setVisible(false)
    end
  elseif type == "hide" and 0 < itemId and self.t_ExtractPropTag[itemId] then
    self.t_ExtractPropTag[itemId] = nil
    if redTag.Hide then
      redTag:Hide()
    elseif redTag.setVisible then
      redTag:setVisible(false)
    end
  end
end

function RoleAttrManager:CheckBackpackBtnRedTag()
  if not ClientBackpack then
    return
  end
  for i = 1, BACK_PACK_GRID_MAX do
    local grid_index = i + BACKPACK_START_INDEX - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    if self.t_ExtractPropTag[itemId] then
      getglobal("PlayMainFrameBackpackRedTag"):Show()
      return
    end
  end
  getglobal("PlayMainFrameBackpackRedTag"):Hide()
end

function RoleAttrManager:IsShown()
  return GetInst("MiniUIManager"):IsShown("RoleAttrFrame")
end

function RoleAttrManager:CloseRoleAttrFrame()
  GetInst("MiniUIManager"):CloseUI("RoleAttrFrameAutoGen")
end

function RoleAttrManager:IsOpenNewRoleFrame()
  return true
end

function RoleAttrManager:OpenRoleAttrFrame(idx)
  local packageList = {
    "miniui/miniworld/RoleAttrFrame",
    "miniui/miniworld/c_ingame",
    "miniui/miniworld/commonButton",
    "miniui/miniworld/common"
  }
  GetInst("MiniUIManager"):AddPackage(packageList)
  GetInst("MiniUIManager"):OpenUI("RoleAttrFrame", "miniui/miniworld/RoleAttrFrame", "RoleAttrFrameAutoGen", {idx = idx})
end

function RoleAttrManager:IsItemBan(itemId)
  if itemId and 0 < itemId and CheckAllServerBan(itemId) and 0 < AccountManager:getMultiPlayer() then
    return true
  end
  return false
end

function RoleAttrManager:IsItemBanByGridIndex(grid_index)
  if not ClientBackpack or not grid_index then
    return false
  end
  local itemId = ClientBackpack:getGridItem(grid_index)
  return self:IsItemBan(itemId)
end

function RoleAttrManager:GetBaseAttrGroupList()
  return self.BaseAttrGroupList
end

function RoleAttrManager:GetPlayerAttr()
  if CurMainPlayer then
    local playerAttr = CurMainPlayer:getPlayerAttrib()
    if playerAttr then
      return playerAttr
    end
  end
  return nil
end

function RoleAttrManager:GetBaseAttr(PATTR, DefenseType)
  local point = 0
  local playerAttr = self:GetPlayerAttr()
  if playerAttr then
    if PATTR == PATTR_DEFPHY then
      if DefenseType then
        point = playerAttr:getArmorPoint(DefenseType)
      else
        point = playerAttr:getArmorPoint(PHYSICS_ATTACK)
      end
    elseif PATTR == PATTR_DEFELEM then
      if DefenseType then
        point = playerAttr:getArmorPoint(DefenseType)
      else
        point = playerAttr:getArmorPoint(MAX_MAGIC_ATTACK)
      end
    else
      point = playerAttr:getPlayerBaseAttr(PATTR)
    end
  end
  if PATTR == PATTR_SPEED then
    point = playerAttr:getMoveSpeed()
    point = string.format("%.1f", point)
  end
  point = string.format("%.1f", point)
  return point
end

function RoleAttrManager:GetAttactIncrement(nType, basePoint)
  local sumPoint = 0
  local increment = 0
  local playerAttr = self:GetPlayerAttr()
  if playerAttr then
    sumPoint = playerAttr:getAttackPoint(nType)
    sumPoint = playerAttr:getAttackPointWithStatus(nType, sumPoint)
  end
  increment = sumPoint - basePoint
  return increment
end

function RoleAttrManager:GetDefenseIncrement(nType, basePoint)
  local sumPoint = 0
  local increment = 0
  local playerAttr = self:GetPlayerAttr()
  if playerAttr then
    sumPoint = playerAttr:getArmorPoint(nType)
    sumPoint = playerAttr:getAromrPointWithStatus(nType, sumPoint)
  end
  increment = sumPoint - basePoint
  return increment
end

function RoleAttrManager:UpdateBaseAttr()
  for i = 1, #self.BaseAttrGroupList do
    for j = 1, #self.BaseAttrGroupList[i].itemList do
      local itemCfg = self.BaseAttrGroupList[i].itemList[j]
      local basePoint = 0
      if itemCfg.PATTR then
        basePoint = self:GetBaseAttr(itemCfg.PATTR)
      end
      itemCfg.basePoint = basePoint
      if itemCfg.detailList then
        for k = 1, #itemCfg.detailList do
          itemCfg.detailList[k].basePoint = basePoint
          local increment = 0
          if itemCfg.detailList[k].nAttackType then
            increment = self:GetAttactIncrement(itemCfg.detailList[k].nAttackType, basePoint)
          elseif itemCfg.detailList[k].nDefenseType then
            increment = self:GetDefenseIncrement(itemCfg.detailList[k].nDefenseType, basePoint)
          end
          increment = string.format("%.1f", increment)
          increment = tonumber(increment)
          if math.abs(increment) == 0 then
            increment = 0
          end
          itemCfg.detailList[k].increment = increment
        end
      end
    end
  end
end

function RoleAttrManager:GetRoleFrameNeedEndDrag()
  return self.RoleFrame_NeedEndDrag
end

function RoleAttrManager:SetRoleFrameNeedEndDrag(needEndDrag)
  self.RoleFrame_NeedEndDrag = needEndDrag
end

function RoleAttrManager:GetSelectBackpackGrid()
  return selectBackpackGrid
end

function RoleAttrManager:SetSelectBackpackGrid(grid_index)
  selectBackpackGrid = grid_index
end

function RoleAttrManager:GetBSelectPaintGrid()
  return bSelectPaintGrid
end

function RoleAttrManager:SetBSelectPaintGrid(selectPaint)
  bSelectPaintGrid = selectPaint
end

function RoleAttrManager:GetSelectCreateItemId()
  return selectCreateItemId
end

function RoleAttrManager:SetSelectCreateItemId(selectItemId)
  selectCreateItemId = selectItemId
end

function RoleAttrManager:SetCurSelectGridIndex(grid_index)
  CurSelectGridIndex = grid_index
end

function RoleAttrManager:GetCurSelectGridIndex()
  return CurSelectGridIndex
end

return RoleAttrManager
