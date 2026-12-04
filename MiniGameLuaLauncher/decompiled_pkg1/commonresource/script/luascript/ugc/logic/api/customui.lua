if not class then
  return
end
return class.define("ApiCustomui", {
  iconBase = 1000000,
  iconCfg = {
    item = 1,
    block = 2,
    actor = 3,
    status = 4,
    role = 5,
    avator = 6
  },
  constructor = function(self)
    self.Mini = wrapper.stub
  end,
  setText = function(self, playerid, uiid, elementid, text, animid, time, mode)
    animid = animid or 0
    time = time or 0
    mode = mode or 0
    return self.Mini.Customui.setText(playerid, uiid, elementid, text, animid, time, mode)
  end,
  setTexture = function(self, playerid, uiid, elementid, url)
    return self.Mini.Customui.setTexture(playerid, uiid, elementid, url)
  end,
  setSize = function(self, playerid, uiid, elementid, width, height)
    return self.Mini.Customui.setSize(playerid, uiid, elementid, width, height)
  end,
  setFontSize = function(self, playerid, uiid, elementid, size)
    return self.Mini.Customui.setFontSize(playerid, uiid, elementid, size)
  end,
  setColor = function(self, playerid, uiid, elementid, color)
    return self.Mini.Customui.setColor(playerid, uiid, elementid, color)
  end,
  showElement = function(self, playerid, uiid, elementid, effectid, time)
    effectid = effectid or 0
    time = time or 0
    return self.Mini.Customui.showElement(playerid, uiid, elementid, effectid, time)
  end,
  hideElement = function(self, playerid, uiid, elementid, effectid, time)
    effectid = effectid or 0
    time = time or 0
    return self.Mini.Customui.hideElement(playerid, uiid, elementid, effectid, time)
  end,
  rotateElement = function(self, playerid, uiid, elementid, rotate)
    return self.Mini.Customui.rotateElement(playerid, uiid, elementid, rotate)
  end,
  setAlpha = function(self, playerid, uiid, elementid, alpha)
    return self.Mini.Customui.setAlpha(playerid, uiid, elementid, alpha)
  end,
  setState = function(self, playerid, uiid, pageIndex, effectid, time)
    effectid = effectid or -1
    time = time or 0
    return self.Mini.Customui.setState(playerid, uiid, pageIndex, effectid, time)
  end,
  setPosition = function(self, playerid, uiid, elementid, x, y)
    return self.Mini.Customui.setPosition(playerid, uiid, elementid, x, y)
  end,
  getItemIcon = function(self, itemid)
    if not itemid or itemid <= 0 then
      return ErrorCode.FAILED
    end
    return ErrorCode.OK, self.iconCfg.item * self.iconBase + itemid
  end,
  getMonsterObjIcon = function(self, objid)
    local ret, actorid = GameVM.Creature:getActorID(objid)
    if ret == ErrorCode.OK then
      return self:getMonsterIcon(actorid)
    end
    return ErrorCode.FAILED
  end,
  getMonsterIcon = function(self, actorid)
    if not actorid or actorid <= 0 then
      return ErrorCode.FAILED
    end
    return ErrorCode.OK, self.iconCfg.actor * self.iconBase + actorid
  end,
  getStatusIcon = function(self, buffid)
    if not buffid or buffid <= 0 then
      return ErrorCode.FAILED
    end
    return ErrorCode.OK, self.iconCfg.status * self.iconBase + buffid
  end,
  getBlockIcon = function(self, blockid)
    if not blockid or blockid <= 0 then
      return ErrorCode.FAILED
    end
    return ErrorCode.OK, self.iconCfg.block * self.iconBase + blockid
  end,
  getRoleIcon = function(self, playerid)
    local ret, id = self.Mini.Customui.getRoleIcon(playerid)
    if ret == ErrorCode.OK then
      return ErrorCode.OK, id
    end
    return ErrorCode.FAILED
  end,
  getShuctIcon = function(self, playerid, ix)
    local ret, id = self.Mini.Customui.getShuctIcon(playerid, ix)
    if ret == ErrorCode.OK then
      return self:getItemIcon(id)
    end
    return ErrorCode.FAILED
  end,
  getSize = function(self, playerid, uiid, elementid)
    return self.Mini.Customui.getSize(playerid, uiid, elementid)
  end,
  getAngle = function(self, playerid, uiid, elementid)
    return self.Mini.Customui.getAngle(playerid, uiid, elementid)
  end,
  SmoothMoveTo = function(self, playerid, uiid, elementid, time, x, y)
    return self.Mini.Customui.SmoothMoveTo(playerid, uiid, elementid, time, x, y)
  end,
  SmoothMoveBy = function(self, playerid, uiid, elementid, time, x, y)
    return self.Mini.Customui.SmoothMoveBy(playerid, uiid, elementid, time, x, y)
  end,
  SmoothScaleTo = function(self, playerid, uiid, elementid, time, w, h)
    return self.Mini.Customui.SmoothScaleTo(playerid, uiid, elementid, time, w, h)
  end,
  SmoothScaleBy = function(self, playerid, uiid, elementid, time, w, h)
    return self.Mini.Customui.SmoothScaleBy(playerid, uiid, elementid, time, w, h)
  end,
  SmoothRotateTo = function(self, playerid, uiid, elementid, time, angle)
    return self.Mini.Customui.SmoothRotateTo(playerid, uiid, elementid, time, angle)
  end,
  SmoothRotateBy = function(self, playerid, uiid, elementid, time, angle)
    return self.Mini.Customui.SmoothRotateBy(playerid, uiid, elementid, time, angle)
  end,
  PlayElementAnim = function(self, playerid, uiid, elementid, animid, time, mode)
    return self.Mini.Customui.PlayElementAnim(playerid, uiid, elementid, animid, time, mode)
  end,
  StopAnim = function(self, playerid, uiid, elementid)
    return self.Mini.Customui.StopAnim(playerid, uiid, elementid)
  end
}, class.Base)
