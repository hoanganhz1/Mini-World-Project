if not class then
  return
end
return class.define("Item", {
  constructor = function(self)
    self.itemlist = {}
    self.projectilelist = {}
  end,
  getActorByObjid = function(self, objid)
    if not objid then
      return ErrorCode.FAILED
    end
    objid = objid and tonumber(objid)
    local actor
    if objid == 0 then
      return ErrorCode.FAILED
    else
      actor = CurWorld:getActorMgr():findActorByWID(objid)
    end
    if actor then
      return ErrorCode.OK, actor
    else
      return ErrorCode.FAILED
    end
  end,
  getItemName = function(self, itemid)
    itemid = tonumber(itemid)
    if not itemid then
      return ErrorCode.FAILED
    end
    local itemdef = DefMgr:getItemDef(itemid)
    if itemdef then
      return ErrorCode.OK, itemdef.Name
    end
    return ErrorCode.FAILED
  end,
  randomItemID = function(self)
    if #self.itemlist == 0 then
      local num = ItemDefCsv:getNum()
      for i = 0, num - 1 do
        if 10100 <= i and i <= 10111 or i == 10114 then
        else
          local def = ItemDefCsv:get(i)
          if def and 1 <= def.TriggerType and def.TriggerType <= 12 and def.ScriptMasking ~= 1 then
            table.insert(self.itemlist, def.ID)
          end
        end
      end
    end
    local size = #self.itemlist
    if 0 < size then
      local ss = tostring(os.time() + math.random(90000)):reverse():sub(1, 6)
      math.randomseed(tonumber(ss))
      local idx = math.random(size)
      local itemid = self.itemlist[idx]
      return ErrorCode.OK, itemid
    end
    return ErrorCode.FAILED
  end,
  randomProjectileID = function(self)
    if #self.projectilelist == 0 then
      local num = ProjectileDefCsv:getNum()
      for i = 1, num do
        local def = ProjectileDefCsv:getByIndex(i - 1)
        if def and 0 < def.ID then
          table.insert(self.projectilelist, def.ID)
        end
      end
    end
    local size = #self.projectilelist
    if 0 < size then
      local ss = tostring(os.time() + math.random(90000)):reverse():sub(1, 6)
      math.randomseed(tonumber(ss))
      local idx = math.random(size)
      local itemid = self.projectilelist[idx]
      return ErrorCode.OK, itemid
    end
    return ErrorCode.FAILED
  end,
  getItemDesc = function(self, itemid)
    itemid = tonumber(itemid)
    if not itemid then
      return ErrorCode.FAILED
    end
    local itemdef = DefMgr:getItemDef(itemid)
    if itemdef then
      return ErrorCode.OK, itemdef.Desc
    end
    return ErrorCode.FAILED
  end,
  GetAttr = function(self, itemid, attr)
    itemid = tonumber(itemid)
    if not itemid then
      return ErrorCode.FAILED, 0
    end
    local value = 0
    if attr == ITEMATTR.ATTACK then
      local tooldef = DefMgr:getToolDef(itemid)
      if tooldef then
        if tooldef.AttackType == 0 or tooldef.AttackType == 1 then
          value = tooldef.Attacks[tooldef.AttackType]
        else
          value = 0
        end
      else
        local gundef = DefMgr:getGunDef(itemid)
        if gundef then
          value = gundef.Attack
        end
      end
    elseif attr == ITEMATTR.STACKMAX then
      local itemdef = DefMgr:getItemDef(itemid)
      value = itemdef and itemdef.StackMax or 0
    elseif attr == ITEMATTR.SHORTDEFENSE then
      local tooldef = DefMgr:getToolDef(itemid)
      value = tooldef and tooldef.Armors[0] or 0
    elseif attr == ITEMATTR.LONGDEFENSE then
      local tooldef = DefMgr:getToolDef(itemid)
      value = tooldef and tooldef.Armors[1] or 0
    elseif attr == ITEMATTR.EXPLODEDEFENSE then
      local tooldef = DefMgr:getToolDef(itemid)
      value = tooldef and tooldef.Armors[2] or 0
    elseif attr == ITEMATTR.FIREDEFENSE then
      local tooldef = DefMgr:getToolDef(itemid)
      value = tooldef and tooldef.Armors[4] or 0
    elseif attr == ITEMATTR.POISONDEFENSE then
      local tooldef = DefMgr:getToolDef(itemid)
      value = tooldef and tooldef.Armors[5] or 0
    elseif attr == ITEMATTR.WITHERDEFENSE then
      local tooldef = DefMgr:getToolDef(itemid)
      value = tooldef and tooldef.Armors[6] or 0
    elseif attr == ITEMATTR.DURATION then
      local tooldef = DefMgr:getToolDef(itemid)
      value = tooldef and tooldef.Duration or 0
    elseif attr == ITEMATTR.FIREINTERVAL then
      local gundef = DefMgr:getGunDef(itemid)
      value = gundef and gundef.FireInterval or 0
    elseif attr == ITEMATTR.MAGAZINES then
      local gundef = DefMgr:getGunDef(itemid)
      value = gundef and gundef.Magazines or 0
    end
    return ErrorCode.OK, value
  end,
  playAct = function(self, objid, animid, playmode)
    local tdata = {}
    table.insert(tdata, "dropitem")
    table.insert(tdata, objid)
    table.insert(tdata, animid)
    table.insert(tdata, playmode)
    local ret = ScriptSupportTask:sendTaskToPlayer(0, SSTASKID.ITEM_PLAY_ANIM, tdata)
    if ret then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end
}, class.ServiceBase)
