if not class then
  return
end
class.define("TriggerUI", {
  CustomAnim = {
    MOVETO = 1,
    MOVEBY = 2,
    SCALETO = 3,
    SCALEBY = 4,
    ROTATETO = 5,
    ROTATEBY = 6
  },
  constructor = function(self)
  end,
  getElementID = function(self, uiID, elementid)
    if not elementid then
      return ""
    end
    local data = StringSplit(elementid, "_")
    if data and data[1] == uiID then
      return elementid
    end
    return ""
  end,
  MakeUITextAnim = function(self, animid, time)
    return {
      animid = animid,
      time = time or 0,
      mode = 2
    }
  end,
  setText = function(self, playerid, uiid, elementid, text, info)
    info = info or {
      animid = 0,
      time = 0,
      mode = 2
    }
    return GameVM.Customui:setText(playerid, uiid, elementid, text, info.animid, info.time, info.mode)
  end,
  setTexture = function(self, playerid, uiid, elementid, url)
    return GameVM.Customui:setTexture(playerid, uiid, elementid, url)
  end,
  setSize = function(self, playerid, uiid, elementid, width, height)
    return GameVM.Customui:setSize(playerid, uiid, elementid, width, height)
  end,
  setFontSize = function(self, playerid, uiid, elementid, size)
    return GameVM.Customui:setFontSize(playerid, uiid, elementid, size)
  end,
  setColor = function(self, playerid, uiid, elementid, color)
    return GameVM.Customui:setColor(playerid, uiid, elementid, color)
  end,
  showElement = function(self, playerid, uiid, elementid, effectid, time)
    return GameVM.Customui:showElement(playerid, uiid, elementid, effectid, time)
  end,
  hideElement = function(self, playerid, uiid, elementid, effectid, time)
    return GameVM.Customui:hideElement(playerid, uiid, elementid, effectid, time)
  end,
  rotateElement = function(self, playerid, uiid, elementid, rotate)
    return GameVM.Customui:rotateElement(playerid, uiid, elementid, rotate)
  end,
  setAlpha = function(self, playerid, uiid, elementid, alpha)
    return GameVM.Customui:setAlpha(playerid, uiid, elementid, alpha)
  end,
  setState = function(self, playerid, uiid, pageIndex, effectid, time)
    return GameVM.Customui:setState(playerid, uiid, pageIndex, effectid, time)
  end,
  setPosition = function(self, playerid, uiid, elementid, x, y)
    return GameVM.Customui:setPosition(playerid, uiid, elementid, x, y)
  end,
  getItemIcon = function(self, itemid)
    local ret, id = GameVM.Customui:getItemIcon(itemid)
    if ret == ErrorCode.OK then
      return id
    end
  end,
  getMonsterObjIcon = function(self, objid)
    local ret, id = GameVM.Customui:getMonsterObjIcon(objid)
    if ret == ErrorCode.OK then
      return id
    end
  end,
  getMonsterIcon = function(self, actorid)
    local ret, id = GameVM.Customui:getMonsterIcon(actorid)
    if ret == ErrorCode.OK then
      return id
    end
  end,
  getStatusIcon = function(self, buffid)
    local ret, id = GameVM.Customui:getStatusIcon(buffid)
    if ret == ErrorCode.OK then
      return id
    end
  end,
  getBlockIcon = function(self, blockid)
    local ret, id = GameVM.Customui:getBlockIcon(blockid)
    if ret == ErrorCode.OK then
      return id
    end
  end,
  getRoleIcon = function(self, playerid)
    local ret, id = GameVM.Customui:getRoleIcon(playerid)
    if ret == ErrorCode.OK then
      return id
    end
  end,
  getShuctIcon = function(self, playerid, ix)
    local ret, id = GameVM.Customui:getShuctIcon(playerid, ix)
    if ret == ErrorCode.OK then
      return id
    end
  end,
  MakeSmoothMoveTo = function(self, time, x, y)
    return {
      type = self.CustomAnim.MOVETO,
      time = time or 0,
      x = x or 0,
      y = y or 0
    }
  end,
  MakeSmoothMoveBy = function(self, time, dir, isadd, len)
    local x, y
    if dir == "x" then
      x = (isadd == 1 or isadd == 3) and len or -len
    else
      y = (isadd == 1 or isadd == 3) and len or -len
    end
    local itype = self.CustomAnim.MOVEBY
    if isadd == 3 then
      itype = self.CustomAnim.MOVETO
      return {
        type = itype,
        time = time or 0,
        x = x,
        y = y
      }
    else
      return {
        type = itype,
        time = time or 0,
        x = x or 0,
        y = y or 0
      }
    end
  end,
  MakeSmoothScaleTo = function(self, time, w, h)
    return {
      type = self.CustomAnim.SCALETO,
      time = time or 0,
      w = w or 0,
      h = h or 0
    }
  end,
  MakeSmoothScaleBy = function(self, time, dir, isadd, len)
    local w, h
    if dir == "w" then
      w = (isadd == 1 or isadd == 3) and len or -len
    else
      h = (isadd == 1 or isadd == 3) and len or -len
    end
    local itype = self.CustomAnim.SCALEBY
    if isadd == 3 then
      itype = self.CustomAnim.SCALETO
      return {
        type = itype,
        time = time or 0,
        w = w,
        h = h
      }
    else
      return {
        type = itype,
        time = time or 0,
        w = w or 0,
        h = h or 0
      }
    end
  end,
  MakeSmoothRotateTo = function(self, time, angle)
    return {
      type = self.CustomAnim.ROTATETO,
      time = time or 0,
      angle = angle or 0
    }
  end,
  MakeSmoothRotateBy = function(self, time, isadd, angle)
    angle = angle or 0
    local itype = self.CustomAnim.ROTATEBY
    if isadd == 3 then
      itype = self.CustomAnim.ROTATETO
    end
    angle = (isadd == 1 or isadd == 3) and angle or -angle
    return {
      type = itype,
      time = time or 0,
      angle = angle or 0
    }
  end,
  PlaySmoothAnim = function(self, playerid, uiid, elementid, info)
    if info.type then
      print(playerid, uiid, elementid, info)
      if info.type == self.CustomAnim.MOVETO then
        GameVM.Customui:SmoothMoveTo(playerid, uiid, elementid, info.time, info.x, info.y)
      elseif info.type == self.CustomAnim.MOVEBY then
        GameVM.Customui:SmoothMoveBy(playerid, uiid, elementid, info.time, info.x, info.y)
      elseif info.type == self.CustomAnim.SCALETO then
        GameVM.Customui:SmoothScaleTo(playerid, uiid, elementid, info.time, info.w, info.h)
      elseif info.type == self.CustomAnim.SCALEBY then
        GameVM.Customui:SmoothScaleBy(playerid, uiid, elementid, info.time, info.w, info.h)
      elseif info.type == self.CustomAnim.ROTATETO then
        GameVM.Customui:SmoothRotateTo(playerid, uiid, elementid, info.time, info.angle)
      elseif info.type == self.CustomAnim.ROTATEBY then
        GameVM.Customui:SmoothRotateBy(playerid, uiid, elementid, info.time, info.angle)
      end
    end
  end,
  MakeElementAnim = function(self, animid, time, mode)
    return {
      animid = animid,
      time = time or 0,
      mode = mode
    }
  end,
  PlayAnim = function(self, playerid, uiid, elementid, info)
    GameVM.Customui:PlayElementAnim(playerid, uiid, elementid, info.animid, info.time, info.mode)
  end,
  StopAnim = function(self, playerid, uiid, elementid)
    GameVM.Customui:StopAnim(playerid, uiid, elementid)
  end
}, class.Base)
