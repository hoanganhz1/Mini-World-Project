if not class then
  return
end
return class.define("SSCustomUI", {
  getPlayerByUin = function(self, objid)
    local player
    objid = tonumber(objid)
    if objid then
      if objid == 0 then
        player = CurMainPlayer
      elseif WorldMgr and WorldMgr.getPlayerByUin then
        player = WorldMgr:getPlayerByUin(objid)
      elseif CurWorld then
        player = CurWorld:getActorMgr():findPlayerByUin(objid)
      end
    end
    if player then
      return ErrorCode.OK, player
    else
      return ErrorCode.FAILED
    end
  end,
  isValidTarget = function(self, objid)
    objid = objid or 0
    if objid == 0 then
      return true
    else
      local ret, player = self:getPlayerByUin(objid)
      if player then
        return true
      end
    end
    return false
  end,
  setText = function(self, objid, uiid, elementid, text, animid, time, mode)
    if self:isValidTarget(objid) and uiid and elementid and text then
      local tdata = {}
      tdata[1] = elementid
      local transtr, oldText = WorldStringTranslateMgr:splitProtoContent(text)
      tdata[2] = oldText
      tdata[6] = transtr
      if type(animid) == "number" and type(time) == "number" and type(mode) == "number" and 0 < time and animid ~= 0 then
        tdata[3] = animid
        tdata[4] = time
        tdata[5] = mode
        local ret = ScriptSupportTask:sendTaskToPlayer(objid, SSTASKID.CUSTOMUI_ANIMEFFECT, tdata)
        if ret then
          return ErrorCode.OK
        end
      else
        local ret = ScriptSupportTask:sendTaskToPlayer(objid, SSTASKID.CUSTOMUI_SETTEXT, tdata)
        if ret then
          return ErrorCode.OK
        end
      end
    end
    return ErrorCode.FAILED
  end,
  setTexture = function(self, objid, uiid, elementid, url)
    if self:isValidTarget(objid) and uiid and elementid and url then
      local tdata = {}
      tdata[1] = elementid
      tdata[2] = url
      local ret = ScriptSupportTask:sendTaskToPlayer(objid, SSTASKID.CUSTOMUI_SETTEXTURE, tdata)
      if ret then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  setSize = function(self, objid, uiid, elementid, width, height)
    if self:isValidTarget(objid) and uiid and elementid and width and height then
      local tdata = {}
      tdata[1] = elementid
      tdata[2] = width
      tdata[3] = height
      local ret = ScriptSupportTask:sendTaskToPlayer(objid, SSTASKID.CUSTOMUI_SETSIZE, tdata)
      if ret then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  setFontSize = function(self, objid, uiid, elementid, size)
    if self:isValidTarget(objid) and uiid and elementid and size then
      local tdata = {}
      tdata[1] = elementid
      tdata[2] = size
      local ret = ScriptSupportTask:sendTaskToPlayer(objid, SSTASKID.CUSTOMUI_SETFONTSIZE, tdata)
      if ret then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  setColor = function(self, objid, uiid, elementid, color)
    if self:isValidTarget(objid) and uiid and elementid and color then
      local tdata = {}
      tdata[1] = elementid
      tdata[2] = color
      local ret = ScriptSupportTask:sendTaskToPlayer(objid, SSTASKID.CUSTOMUI_SETCOLOR, tdata)
      if ret then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  showElement = function(self, objid, uiid, elementid, effectid, time)
    if self:isValidTarget(objid) and uiid and elementid then
      local tdata = {}
      tdata[1] = elementid
      if type(time) == "number" and type(effectid) == "number" and 0 < time and effectid ~= 0 then
        tdata[2] = effectid
        tdata[3] = time
        tdata[4] = 2
        local ret = ScriptSupportTask:sendTaskToPlayer(objid, SSTASKID.CUSTOMUI_ANIMEFFECT, tdata)
        if ret then
          return ErrorCode.OK
        end
      else
        tdata[2] = 1
        local ret = ScriptSupportTask:sendTaskToPlayer(objid, SSTASKID.CUSTOMUI_SHOWELEMENT, tdata)
        if ret then
          return ErrorCode.OK
        end
      end
    end
    return ErrorCode.FAILED
  end,
  hideElement = function(self, objid, uiid, elementid, effectid, time)
    if self:isValidTarget(objid) and uiid and elementid then
      local tdata = {}
      tdata[1] = elementid
      if type(time) == "number" and type(effectid) == "number" and 0 < time and effectid ~= 0 then
        tdata[2] = effectid
        tdata[3] = time
        tdata[4] = 2
        local ret = ScriptSupportTask:sendTaskToPlayer(objid, SSTASKID.CUSTOMUI_ANIMEFFECT, tdata)
        if ret then
          return ErrorCode.OK
        end
      else
        tdata[2] = 0
        local ret = ScriptSupportTask:sendTaskToPlayer(objid, SSTASKID.CUSTOMUI_SHOWELEMENT, tdata)
        if ret then
          return ErrorCode.OK
        end
      end
    end
    return ErrorCode.FAILED
  end,
  rotateElement = function(self, objid, uiid, elementid, rotate)
    if self:isValidTarget(objid) and uiid and elementid and rotate then
      local tdata = {}
      tdata[1] = elementid
      tdata[2] = rotate
      local ret = ScriptSupportTask:sendTaskToPlayer(objid, SSTASKID.CUSTOMUI_ROTATEELEMENT, tdata)
      if ret then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  setAlpha = function(self, objid, uiid, elementid, alpha)
    if self:isValidTarget(objid) and uiid and elementid and alpha then
      local tdata = {}
      tdata[1] = elementid
      tdata[2] = alpha
      local ret = ScriptSupportTask:sendTaskToPlayer(objid, SSTASKID.CUSTOMUI_SETELEMENTALPHA, tdata)
      if ret then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  setState = function(self, objid, uiid, pageIndex, effectid, time)
    if type(pageIndex) == "string" and self:isValidTarget(objid) then
      local ix = string.find(pageIndex, "-")
      if not ix then
        return ErrorCode.FAILED
      end
      if type(time) ~= "number" or type(effectid) ~= "number" or time < 0 then
        return ErrorCode.FAILED
      end
      local tdata = {}
      local tab = {}
      tab[1] = string.sub(pageIndex, 1, ix - 1)
      tab[2] = string.sub(pageIndex, ix + 1)
      if tab and tab[1] and tab[2] then
        if tab[2] ~= "" then
          tdata[2] = tab[2]
        else
          return ErrorCode.FAILED
        end
      else
        return ErrorCode.FAILED
      end
      tdata[1] = uiid
      if 0 < time and 0 <= effectid then
        tdata[3] = effectid
        tdata[4] = time
        tdata[5] = 2
        local ret = ScriptSupportTask:sendTaskToPlayer(objid, SSTASKID.CUSTOMUI_ANIMEFFECT, tdata)
        if ret then
          ScriptSupportTask:_ResetMergeMsg(objid, SSTASKID.CUSTOMUI_ANIMEFFECT, tdata)
          ScriptSupportTask:_ResetMergeMsg(objid, SSTASKID.CUSTOMUI_SETELEMENTSTATE, tdata)
          return ErrorCode.OK
        end
      elseif 0 < #tdata then
        local ret = ScriptSupportTask:sendTaskToPlayer(objid, SSTASKID.CUSTOMUI_SETELEMENTSTATE, tdata)
        if ret then
          ScriptSupportTask:_ResetMergeMsg(objid, SSTASKID.CUSTOMUI_SETELEMENTSTATE, tdata)
          ScriptSupportTask:_ResetMergeMsg(objid, SSTASKID.CUSTOMUI_ANIMEFFECT, tdata)
          return ErrorCode.OK
        end
      end
    end
    return ErrorCode.FAILED
  end,
  setPosition = function(self, objid, uiid, elementid, x, y)
    if self:isValidTarget(objid) and uiid and elementid and x and y then
      local tdata = {}
      tdata[1] = elementid
      tdata[2] = x
      tdata[3] = y
      local ret = ScriptSupportTask:sendTaskToPlayer(objid, SSTASKID.CUSTOMUI_SETELEMENTPOSITION, tdata)
      if ret then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  getRoleIcon = function(self, playerid)
    local ret, player = self:getPlayerByUin(playerid)
    if player then
      return ErrorCode.OK, "uin_" .. playerid
    end
    return ErrorCode.FAILED
  end,
  getShuctIcon = function(self, playerid, ix)
    ix = ix and tonumber(ix)
    if isTypeError("number", ix) then
      return ErrorCode.FAILED
    end
    ix = math.floor(ix)
    if ix < 1 and 8 < ix then
      return ErrorCode.FAILED
    end
    local ret, player = self:getPlayerByUin(playerid)
    if player then
      local backpack = player:getBackPack()
      if backpack then
        local itemid = backpack:getGridItem(ix - 1 + SHORTCUT_START_INDEX)
        if 0 < itemid then
          return ErrorCode.OK, itemid
        end
      end
    end
    return ErrorCode.FAILED
  end,
  SmoothMoveTo = function(self, playerid, uiid, elementid, time, x, y)
    if _G.isTypeError("number", playerid, time) then
      return ErrorCode.FAILED
    end
    if _G.isTypeError("string", uiid, elementid) then
      return ErrorCode.FAILED
    end
    if uiid == "" or elementid == "" then
      return ErrorCode.FAILED
    end
    local tdata = {}
    tdata[1] = elementid
    tdata[2] = 50001
    tdata[3] = time
    tdata[4] = {x = x, y = y}
    local ret = ScriptSupportTask:sendTaskToPlayer(playerid, SSTASKID.CUSTOMUI_SMOOTHANIM, tdata)
    if ret then
      return ErrorCode.OK
    end
  end,
  SmoothMoveBy = function(self, playerid, uiid, elementid, time, x, y)
    if _G.isTypeError("number", playerid, time, x, y) then
      return ErrorCode.FAILED
    end
    if _G.isTypeError("string", uiid, elementid) then
      return ErrorCode.FAILED
    end
    if uiid == "" or elementid == "" or x == 0 and y == 0 or time < 0 then
      return ErrorCode.FAILED
    end
    local tdata = {}
    tdata[1] = elementid
    tdata[2] = 50002
    tdata[3] = time
    tdata[4] = {x = x, y = y}
    local ret = ScriptSupportTask:sendTaskToPlayer(playerid, SSTASKID.CUSTOMUI_SMOOTHANIM, tdata)
    if ret then
      return ErrorCode.OK
    end
  end,
  SmoothScaleTo = function(self, playerid, uiid, elementid, time, w, h)
    if _G.isTypeError("number", playerid, time) then
      return ErrorCode.FAILED
    end
    if _G.isTypeError("string", uiid, elementid) then
      return ErrorCode.FAILED
    end
    if uiid == "" or elementid == "" or time < 0 then
      return ErrorCode.FAILED
    end
    local tdata = {}
    tdata[1] = elementid
    tdata[2] = 50003
    tdata[3] = time
    tdata[4] = {w = w, h = h}
    local ret = ScriptSupportTask:sendTaskToPlayer(playerid, SSTASKID.CUSTOMUI_SMOOTHANIM, tdata)
    if ret then
      return ErrorCode.OK
    end
  end,
  SmoothScaleBy = function(self, playerid, uiid, elementid, time, w, h)
    if _G.isTypeError("number", playerid, time, w, h) then
      return ErrorCode.FAILED
    end
    if _G.isTypeError("string", uiid, elementid) then
      return ErrorCode.FAILED
    end
    if uiid == "" or elementid == "" or w == 0 and h == 0 or time < 0 then
      return ErrorCode.FAILED
    end
    local tdata = {}
    tdata[1] = elementid
    tdata[2] = 50004
    tdata[3] = time
    tdata[4] = {w = w, h = h}
    local ret = ScriptSupportTask:sendTaskToPlayer(playerid, SSTASKID.CUSTOMUI_SMOOTHANIM, tdata)
    if ret then
      return ErrorCode.OK
    end
  end,
  SmoothRotateTo = function(self, playerid, uiid, elementid, time, angle)
    if _G.isTypeError("number", playerid, time, angle) then
      return ErrorCode.FAILED
    end
    if _G.isTypeError("string", uiid, elementid) then
      return ErrorCode.FAILED
    end
    if uiid == "" or elementid == "" or time < 0 then
      return ErrorCode.FAILED
    end
    local tdata = {}
    tdata[1] = elementid
    tdata[2] = 50005
    tdata[3] = time
    tdata[4] = angle
    local ret = ScriptSupportTask:sendTaskToPlayer(playerid, SSTASKID.CUSTOMUI_SMOOTHANIM, tdata)
    if ret then
      return ErrorCode.OK
    end
  end,
  SmoothRotateBy = function(self, playerid, uiid, elementid, time, angle)
    if _G.isTypeError("number", playerid, time, angle) then
      return ErrorCode.FAILED
    end
    if _G.isTypeError("string", uiid, elementid) then
      return ErrorCode.FAILED
    end
    if uiid == "" or elementid == "" or time < 0 or angle == 0 then
      return ErrorCode.FAILED
    end
    local tdata = {}
    tdata[1] = elementid
    tdata[2] = 50006
    tdata[3] = time
    tdata[4] = angle
    local ret = ScriptSupportTask:sendTaskToPlayer(playerid, SSTASKID.CUSTOMUI_SMOOTHANIM, tdata)
    if ret then
      return ErrorCode.OK
    end
  end,
  PlayElementAnim = function(self, playerid, uiid, elementid, animid, time, mode)
    if _G.isTypeError("number", playerid, time, animid, mode) then
      return ErrorCode.FAILED
    end
    if _G.isTypeError("string", uiid, elementid) then
      return ErrorCode.FAILED
    end
    if uiid == "" or elementid == "" or time < 0 then
      return ErrorCode.FAILED
    end
    local tdata = {}
    tdata[1] = elementid
    tdata[2] = animid
    tdata[3] = time
    tdata[4] = mode
    local ret = ScriptSupportTask:sendTaskToPlayer(playerid, SSTASKID.CUSTOMUI_ANIMEFFECT, tdata)
    if ret then
      return ErrorCode.OK
    end
  end,
  StopAnim = function(self, playerid, uiid, elementid, itype)
    if _G.isTypeError("number", playerid) then
      return ErrorCode.FAILED
    end
    if _G.isTypeError("string", uiid, elementid) then
      return ErrorCode.FAILED
    end
    if uiid == "" or elementid == "" then
      return ErrorCode.FAILED
    end
    itype = itype or 1
    local tdata = {}
    tdata[1] = elementid
    tdata[2] = itype
    tdata[3] = 1
    tdata[4] = 1
    local ret = ScriptSupportTask:sendTaskToPlayer(playerid, SSTASKID.CUSTOMUI_SMOOTHANIM, tdata)
    if ret then
      return ErrorCode.OK
    end
  end
}, class.ServiceBase)
