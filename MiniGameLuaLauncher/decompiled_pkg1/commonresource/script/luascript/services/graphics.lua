if not class then
  return
end
return class.define("graphics", {
  constructor = function(self)
  end,
  createGraphicsTxtByPos = function(self, x, y, z, info, x2, y2)
    x2 = x2 or 0
    y2 = y2 or 0
    if _G.isTypeError("table", info) or _G.isTypeError("number", x, y, z, x2, y2, info.itype, info.fontsize) then
      return ErrorCode.FAILED
    end
    local title = info.title
    if not title then
      return ErrorCode.FAILED
    end
    local itype = info.itype
    local fontsize = info.fontsize > 80 and 80 or info.fontsize
    local apha = info.apha or 100
    apha = 100 < apha and 100 or apha
    x, y, z = math.floor(x), math.floor(y), math.floor(z)
    if get_game_env() < 10 then
      title = DefMgr:filterString(title)
    end
    info.autoWrap = info.autoWrap or 1
    if GraphicsManager and GraphicsManager.createGraphicsTextByPos and title then
      local objid = GraphicsManager:createGraphicsTextByPos(x, y, z, title, fontsize, itype, apha, x2, y2, info.autoWrap)
      if objid and 0 < objid then
        return ErrorCode.OK, objid
      end
    end
    return ErrorCode.FAILED
  end,
  createGraphicsTxtByActor = function(self, objid, info, dir, offest, x2, y2)
    x2 = x2 or 0
    y2 = y2 or 0
    if _G.isTypeError("table", info, dir) or _G.isTypeError("number", objid, offest, x2, y2, info.itype, info.fontsize, dir.x, dir.y, dir.z) then
      return ErrorCode.FAILED
    end
    local title = info.title
    if not title then
      return ErrorCode.FAILED
    end
    local itype = info.itype
    local fontsize = info.fontsize > 80 and 80 or info.fontsize
    local apha = info.apha or 100
    local dx = dir.x * offest
    local dy = dir.y * offest
    local dz = dir.z * offest
    apha = 100 < apha and 100 or apha
    if get_game_env() < 10 then
      title = DefMgr:filterString(title)
    end
    info.autoWrap = info.autoWrap or 1
    if GraphicsManager and GraphicsManager.createGraphicsTextByObjId and title then
      local objid = GraphicsManager:createGraphicsTextByObjId(objid, title, fontsize, itype, apha, dx, dy, dz, 1, x2, y2, info.autoWrap)
      if objid and 0 < objid then
        return ErrorCode.OK, objid
      end
    end
    return ErrorCode.FAILED
  end,
  createflotageTextByPos = function(self, x, y, z, info, x2, y2)
    x2 = x2 or 0
    y2 = y2 or 0
    if _G.isTypeError("table", info) or _G.isTypeError("number", x, y, z, x2, y2, info.itype, info.fontsize) then
      return ErrorCode.FAILED
    end
    local title = info.title
    if not title then
      return ErrorCode.FAILED
    end
    local itype = info.itype
    local fontsize = info.fontsize > 80 and 80 or info.fontsize
    x, y, z = math.floor(x), math.floor(y), math.floor(z)
    if get_game_env() < 10 then
      title = DefMgr:filterString(title)
    end
    if GraphicsManager and GraphicsManager.createFloatingTextByPos and title then
      local objid = GraphicsManager:createFloatingTextByPos(x, y, z, title, fontsize, itype, x2, y2)
      if objid and 0 < objid then
        return ErrorCode.OK, objid
      end
    elseif CurWorld and CurWorld.createFloatingTextByPos and title then
      local objid = CurWorld:createFloatingTextByPos(x, y, z, title, fontsize, itype, x2, y2)
      if objid and 0 < objid then
        return ErrorCode.OK, objid
      end
    end
    return ErrorCode.FAILED
  end,
  createflotageTextByActor = function(self, objid, info, dir, offest, x2, y2)
    x2 = x2 or 0
    y2 = y2 or 0
    if _G.isTypeError("table", info, dir) or _G.isTypeError("number", objid, offest, x2, y2, info.itype, info.fontsize, dir.x, dir.y, dir.z) then
      return ErrorCode.FAILED
    end
    local title = info.title
    if not title then
      return ErrorCode.FAILED
    end
    local itype = info.itype
    local fontsize = info.fontsize > 80 and 80 or info.fontsize
    local dx = dir.x * offest
    local dy = dir.y * offest
    local dz = dir.z * offest
    if get_game_env() < 10 then
      title = DefMgr:filterString(title)
    end
    if GraphicsManager and GraphicsManager.createFloatingTextByObj and title then
      local objid = GraphicsManager:createFloatingTextByObj(objid, title, fontsize, itype, dx, dy, dz, 1, x2, y2)
      if objid and 0 < objid then
        return ErrorCode.OK, objid
      end
    elseif CurWorld and CurWorld.createFloatingTextByObj and title then
      local objid = CurWorld:createFloatingTextByObj(objid, title, fontsize, itype, dx, dy, dz, 1, x2, y2)
      if objid and 0 < objid then
        return ErrorCode.OK, objid
      end
    end
    return ErrorCode.FAILED
  end,
  createGraphicsProgressByPos = function(self, x, y, z, info, x2, y2)
    x2 = x2 or 0
    y2 = y2 or 0
    if _G.isTypeError("table", info) or _G.isTypeError("number", x, y, z, x2, y2, info.itype, info.color, info.curvalue, info.maxvalue) then
      return ErrorCode.FAILED
    end
    local curvalue = info.curvalue
    local maxvalue = info.maxvalue
    local color = info.color
    local itype = info.itype
    x, y, z = math.floor(x), math.floor(y), math.floor(z)
    if GraphicsManager and GraphicsManager.createGraphicsProgressByPos then
      local objid = GraphicsManager:createGraphicsProgressByPos(x, y, z, curvalue, maxvalue, color, itype, x2, y2)
      if objid and 0 < objid then
        return ErrorCode.OK, objid
      end
    elseif CurWorld and CurWorld.createGraphicsProgressByPos then
      local objid = CurWorld:createGraphicsProgressByPos(x, y, z, curvalue, maxvalue, color, itype, x2, y2)
      if objid and 0 < objid then
        return ErrorCode.OK, objid
      end
    end
    return ErrorCode.FAILED
  end,
  createGraphicsProgressByActor = function(self, objid, info, dir, offest, x2, y2)
    x2 = x2 or 0
    y2 = y2 or 0
    if _G.isTypeError("table", info, dir) or _G.isTypeError("number", objid, offest, x2, y2, info.itype, info.curvalue, info.maxvalue, dir.x, dir.y, dir.z) then
      return ErrorCode.FAILED
    end
    local curval = info.curvalue
    local maxval = info.maxvalue
    local color = info.color or 16711680
    local itype = info.itype
    local dx = dir.x * offest
    local dy = dir.y * offest
    local dz = dir.z * offest
    if GraphicsManager and GraphicsManager.createGraphicsProgressByObjId then
      local id = GraphicsManager:createGraphicsProgressByObjId(objid, curval, maxval, color, itype, dx, dy, dz, 1, x2, y2)
      if 0 < id then
        return ErrorCode.OK, id
      end
    elseif CurWorld and CurWorld.createGraphicsProgressByObjId then
      local id = CurWorld:createGraphicsProgressByObjId(objid, curval, maxval, color, itype, dx, dy, dz, 1, x2, y2)
      if 0 < id then
        return ErrorCode.OK, id
      end
    end
    return ErrorCode.FAILED
  end,
  removeGraphicsByPos = function(self, x, y, z, itype, graphType)
    if _G.isTypeError("number", x, y, z, itype, graphType) then
      return ErrorCode.FAILED
    end
    x, y, z = math.floor(x), math.floor(y), math.floor(z)
    if GraphicsManager and GraphicsManager.removeGraphicsByPos then
      GraphicsManager:removeGraphicsByPos(x, y, z, itype, graphType)
      return ErrorCode.OK
    elseif CurWorld and CurWorld.removeGraphicsByPos then
      CurWorld:removeGraphicsByPos(x, y, z, itype, graphType)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  removeGraphicsByObjID = function(self, objid, itype, graphType)
    if _G.isTypeError("number", objid, itype, graphType) then
      return ErrorCode.FAILED
    end
    if GraphicsManager and GraphicsManager.removeGraphicsByObjID then
      GraphicsManager:removeGraphicsByObjID(objid, itype, graphType)
      return ErrorCode.OK
    elseif CurWorld and CurWorld.removeGraphicsByObjID then
      CurWorld:removeGraphicsByObjID(objid, itype, graphType)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  updateGraphicsTextById = function(self, graphid, title, fontsize, apha)
    if _G.isTypeError("number", graphid) then
      return ErrorCode.FAILED
    end
    if not title then
      title = ""
    elseif get_game_env() < 10 then
      title = DefMgr:filterString(title)
    end
    if GraphicsManager and GraphicsManager.updateGraphicsTextById and title then
      GraphicsManager:updateGraphicsTextById(graphid, title, fontsize or -1, apha or -1)
      return ErrorCode.OK
    elseif CurWorld and CurWorld.updateGraphicsTextById and title then
      CurWorld:updateGraphicsTextById(graphid, title, fontsize or -1, apha or -1)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  updateGraphicsProgressById = function(self, graphid, val1, val2)
    if _G.isTypeError("number", graphid) then
      return ErrorCode.FAILED
    end
    if GraphicsManager and GraphicsManager.updateGraphicsProgressById then
      GraphicsManager:updateGraphicsProgressById(graphid, val1 or -1, val2 or -1, -1)
      return ErrorCode.OK
    elseif CurWorld and CurWorld.updateGraphicsProgressById then
      CurWorld:updateGraphicsProgressById(graphid, val1 or -1, val2 or -1, -1)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  createGraphicsArrowByActorToPos = function(self, objid, info, dir, offset)
    if _G.isTypeError("table", info, dir, info.pos) or _G.isTypeError("number", objid, offset, dir.x, dir.y, dir.z, info.size, info.color, info.id) then
      return ErrorCode.FAILED
    end
    local x = info.pos.x or 0
    local y = info.pos.y or 0
    local z = info.pos.z or 0
    local size = info.size or 1
    size = math.max(0, math.floor(size * 100))
    local color = info.color or 16777215
    local id = info.id or 1
    local dx = dir.x * offset
    local dy = dir.y * offset
    local dz = dir.z * offset
    if GraphicsManager and GraphicsManager.createGraphicsArrow then
      GraphicsManager:createGraphicsArrow(0, objid, 0, x, y, z, size, color, id, dx, dy, dz)
      return ErrorCode.OK
    elseif CurWorld and CurWorld.createGraphicsArrow then
      CurWorld:createGraphicsArrow(0, objid, 0, x, y, z, size, color, id, dx, dy, dz)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  createGraphicsArrowByActorToActor = function(self, objid, info, dir, offset)
    if _G.isTypeError("table", info, dir) or _G.isTypeError("number", objid, offset, dir.x, dir.y, dir.z, info.size, info.color, info.id, info.objid) then
      return ErrorCode.FAILED
    end
    local targetObjid = info.objid or 0
    local size = info.size or 1
    size = math.max(0, math.floor(size * 100))
    local color = info.color or 16777215
    local id = info.id or 1
    local dx = dir.x * offset
    local dy = dir.y * offset
    local dz = dir.z * offset
    if GraphicsManager and GraphicsManager.createGraphicsArrow then
      GraphicsManager:createGraphicsArrow(1, objid, targetObjid, 0, 0, 0, size, color, id, dx, dy, dz)
      return ErrorCode.OK
    elseif CurWorld and CurWorld.createGraphicsArrow then
      CurWorld:createGraphicsArrow(1, objid, targetObjid, 0, 0, 0, size, color, id, dx, dy, dz)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  createGraphicsArrowByPosToPos = function(self, pos, info)
    if _G.isTypeError("table", info, pos, info.pos) or _G.isTypeError("number", info.size, info.color, info.id) then
      return ErrorCode.FAILED
    end
    local x = info.pos.x or 0
    local y = info.pos.y or 0
    local z = info.pos.z or 0
    local size = info.size or 1
    size = math.max(0, math.floor(size * 100))
    local color = info.color or 16777215
    local id = info.id or 1
    local srcx = pos.x or 0
    local srcy = pos.y or 0
    local srcz = pos.z or 0
    if GraphicsManager and GraphicsManager.createGraphicsArrow then
      GraphicsManager:createGraphicsArrow(2, 0, 0, x, y, z, size, color, id, srcx, srcy, srcz)
      return ErrorCode.OK
    elseif CurWorld and CurWorld.createGraphicsArrow then
      CurWorld:createGraphicsArrow(2, 0, 0, x, y, z, size, color, id, srcx, srcy, srcz)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  createGraphicsArrowByPosToActor = function(self, pos, info)
    if _G.isTypeError("table", info, pos) or _G.isTypeError("number", info.size, info.color, info.id, info.objid) then
      return ErrorCode.FAILED
    end
    local targetObjid = info.objid or 0
    local size = info.size or 1
    size = math.max(0, math.floor(size * 100))
    local color = info.color or 16777215
    local id = info.id or 1
    local srcx = pos.x or 0
    local srcy = pos.y or 0
    local srcz = pos.z or 0
    if GraphicsManager and GraphicsManager.createGraphicsArrow then
      GraphicsManager:createGraphicsArrow(3, 0, targetObjid, 0, 0, 0, size, color, id, srcx, srcy, srcz)
      return ErrorCode.OK
    elseif CurWorld and CurWorld.createGraphicsArrow then
      CurWorld:createGraphicsArrow(3, 0, targetObjid, 0, 0, 0, size, color, id, srcx, srcy, srcz)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  createGraphicsLineByActorToPos = function(self, objid, info, dir, offset)
    if _G.isTypeError("table", info, dir, info.pos) or _G.isTypeError("number", info.size, info.color, info.id, dir.x, dir.y, dir.z, offset) then
      return ErrorCode.FAILED
    end
    local x = info.pos.x or 0
    local y = info.pos.y or 0
    local z = info.pos.z or 0
    local size = info.size or 1
    size = math.max(0, math.floor(size * 100))
    local color = info.color or 16777215
    local id = info.id or 1
    local dx = dir.x * offset
    local dy = dir.y * offset
    local dz = dir.z * offset
    if GraphicsManager and GraphicsManager.createGraphicsLine then
      GraphicsManager:createGraphicsLine(0, objid, 0, x, y, z, size, color, id, dx, dy, dz)
      return ErrorCode.OK
    elseif CurWorld and CurWorld.createGraphicsLine then
      CurWorld:createGraphicsLine(0, objid, 0, x, y, z, size, color, id, dx, dy, dz)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  createGraphicsLineByActorToActor = function(self, objid, info, dir, offset)
    if _G.isTypeError("table", info, dir) or _G.isTypeError("number", info.objid, info.size, info.color, info.id, dir.x, dir.y, dir.z, offset, objid) then
      return ErrorCode.FAILED
    end
    local targetObjid = info.objid or 0
    local size = info.size or 1
    size = math.max(0, math.floor(size * 100))
    local color = info.color or 16777215
    local id = info.id or 1
    local dx = dir.x * offset
    local dy = dir.y * offset
    local dz = dir.z * offset
    if GraphicsManager and GraphicsManager.createGraphicsLine then
      GraphicsManager:createGraphicsLine(1, objid, targetObjid, 0, 0, 0, size, color, id, dx, dy, dz)
      return ErrorCode.OK
    elseif CurWorld and CurWorld.createGraphicsLine then
      CurWorld:createGraphicsLine(1, objid, targetObjid, 0, 0, 0, size, color, id, dx, dy, dz)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  createGraphicsLineByPosToPos = function(self, pos, info)
    if _G.isTypeError("table", info, pos, info.pos) or _G.isTypeError("number", info.size, info.color, info.id) then
      return ErrorCode.FAILED
    end
    local x = info.pos.x or 0
    local y = info.pos.y or 0
    local z = info.pos.z or 0
    local size = info.size or 1
    size = math.max(0, math.floor(size * 100))
    local color = info.color or 16777215
    local id = info.id or 1
    local srcx = pos.x or 0
    local srcy = pos.y or 0
    local srcz = pos.z or 0
    if GraphicsManager and GraphicsManager.createGraphicsLine then
      GraphicsManager:createGraphicsLine(2, 0, 0, x, y, z, size, color, id, srcx, srcy, srcz)
      return ErrorCode.OK
    elseif CurWorld and CurWorld.createGraphicsLine then
      CurWorld:createGraphicsLine(2, 0, 0, x, y, z, size, color, id, srcx, srcy, srcz)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  createGraphicsLineByPosToActor = function(self, pos, info)
    if _G.isTypeError("table", info, pos) or _G.isTypeError("number", info.size, info.color, info.id, info.objid) then
      return ErrorCode.FAILED
    end
    local targetObjid = info.objid or 0
    local size = info.size or 1
    size = math.max(0, math.floor(size * 100))
    local color = info.color or 16777215
    local id = info.id or 1
    local srcx = pos.x or 0
    local srcy = pos.y or 0
    local srcz = pos.z or 0
    if GraphicsManager and GraphicsManager.createGraphicsLine then
      GraphicsManager:createGraphicsLine(3, 0, targetObjid, 0, 0, 0, size, color, id, srcx, srcy, srcz)
      return ErrorCode.OK
    elseif CurWorld and CurWorld.createGraphicsLine then
      CurWorld:createGraphicsLine(3, 0, targetObjid, 0, 0, 0, size, color, id, srcx, srcy, srcz)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  createGraphicsSurfaceByActorToPos = function(self, objid, info, dir, offset)
    if _G.isTypeError("table", info, dir, info.pos) or _G.isTypeError("number", info.size, info.color, info.id, dir.x, dir.y, dir.z, offset, objid) then
      return ErrorCode.FAILED
    end
    local x = info.pos.x or 0
    local y = info.pos.y or 0
    local z = info.pos.z or 0
    local size = info.size or 1
    size = math.max(0, math.floor(size * 100))
    local color = info.color or 16777215
    local id = info.id or 1
    local dx = dir.x * offset
    local dy = dir.y * offset
    local dz = dir.z * offset
    if GraphicsManager and GraphicsManager.createGraphicsSurface then
      GraphicsManager:createGraphicsSurface(0, objid, 0, x, y, z, size, color, id, dx, dy, dz)
      return ErrorCode.OK
    elseif CurWorld and CurWorld.createGraphicsSurface then
      CurWorld:createGraphicsSurface(0, objid, 0, x, y, z, size, color, id, dx, dy, dz)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  createGraphicsSurfaceByActorToActor = function(self, objid, info, dir, offset)
    if _G.isTypeError("table", info, dir) or _G.isTypeError("number", info.objid, info.size, info.color, info.id, dir.x, dir.y, dir.z, offset, objid) then
      return ErrorCode.FAILED
    end
    local targetObjid = info.objid or 0
    local size = info.size or 1
    size = math.max(0, math.floor(size * 100))
    local color = info.color or 16777215
    local id = info.id or 1
    local dx = dir.x * offset
    local dy = dir.y * offset
    local dz = dir.z * offset
    if GraphicsManager and GraphicsManager.createGraphicsSurface then
      GraphicsManager:createGraphicsSurface(1, objid, targetObjid, 0, 0, 0, size, color, id, dx, dy, dz)
      return ErrorCode.OK
    elseif CurWorld and CurWorld.createGraphicsSurface then
      CurWorld:createGraphicsSurface(1, objid, targetObjid, 0, 0, 0, size, color, id, dx, dy, dz)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  createGraphicsSurfaceByPosToPos = function(self, pos, info)
    if _G.isTypeError("table", info, pos, info.pos) or _G.isTypeError("number", info.size, info.color, info.id) then
      return ErrorCode.FAILED
    end
    local x = info.pos.x or 0
    local y = info.pos.y or 0
    local z = info.pos.z or 0
    local size = info.size or 1
    size = math.max(0, math.floor(size * 100))
    local color = info.color or 16777215
    local id = info.id or 1
    local srcx = pos.x or 0
    local srcy = pos.y or 0
    local srcz = pos.z or 0
    if GraphicsManager and GraphicsManager.createGraphicsSurface then
      GraphicsManager:createGraphicsSurface(2, 0, 0, x, y, z, size, color, id, srcx, srcy, srcz)
      return ErrorCode.OK
    elseif CurWorld and CurWorld.createGraphicsSurface then
      CurWorld:createGraphicsSurface(2, 0, 0, x, y, z, size, color, id, srcx, srcy, srcz)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  createGraphicsSurfaceByPosToActor = function(self, pos, info)
    if _G.isTypeError("table", info, pos) or _G.isTypeError("number", info.size, info.color, info.id, info.objid) then
      return ErrorCode.FAILED
    end
    local targetObjid = info.objid or 0
    local size = info.size or 1
    size = math.max(0, math.floor(size * 100))
    local color = info.color or 16777215
    local id = info.id or 1
    local srcx = pos.x or 0
    local srcy = pos.y or 0
    local srcz = pos.z or 0
    if GraphicsManager and GraphicsManager.createGraphicsSurface then
      GraphicsManager:createGraphicsSurface(3, 0, targetObjid, 0, 0, 0, size, color, id, srcx, srcy, srcz)
      return ErrorCode.OK
    elseif CurWorld and CurWorld.createGraphicsSurface then
      CurWorld:createGraphicsSurface(3, 0, targetObjid, 0, 0, 0, size, color, id, srcx, srcy, srcz)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  snycGraphicsInfo2Client = function(self)
    if GraphicsManager and GraphicsManager.SnycGraphicsData then
      GraphicsManager:SnycGraphicsData()
      return ErrorCode.OK
    end
    if CurWorld and CurWorld.SnycGraphicsData then
      CurWorld:SnycGraphicsData()
      return ErrorCode.OK
    end
  end,
  replaceAllGraphics = function(self, srcObjid, desObjid)
    if _G.isTypeError("number", srcObjid, desObjid) then
      return ErrorCode.FAILED
    end
    if GraphicsManager and GraphicsManager.replaceAllGraphics then
      GraphicsManager:replaceAllGraphics(srcObjid, desObjid)
      return ErrorCode.OK
    end
    if CurWorld and CurWorld.replaceAllGraphics then
      CurWorld:replaceAllGraphics(srcObjid, desObjid)
      return ErrorCode.OK
    end
  end,
  findGraphics = function(self, x, y, z, playerid, itype)
    if _G.isTypeError("number", x, y, z, playerid, itype) then
      return ErrorCode.FAILED
    end
    x, y, z = math.floor(x), math.floor(y), math.floor(z)
    if CurWorld and CurWorld.findGraphics and CurWorld:findGraphics(x, y, z, playerid, itype) then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  createGraphicsImageByPos = function(self, x, y, z, info, x2, y2)
    if _G.isTypeError("table", info) or _G.isTypeError("number", x, y, z, info.id) then
      return ErrorCode.FAILED
    end
    x2 = x2 or 0
    y2 = y2 or 0
    local imgid = info.imgid
    if not imgid then
      return ErrorCode.FAILED
    end
    local itype = info.id
    local apha = info.apha or 100
    apha = 100 < apha and 100 or apha
    local scale = info.scale or 1
    x, y, z = math.floor(x), math.floor(y), math.floor(z)
    if GraphicsManager and GraphicsManager.createGraphicsImageByPos then
      local objid = GraphicsManager:createGraphicsImageByPos(x, y, z, imgid, scale, apha, itype, x2, y2, true, -1)
      if objid and 0 < objid then
        return ErrorCode.OK, objid
      end
    end
    return ErrorCode.FAILED
  end,
  createGraphicsImageByActor = function(self, objid, info, dir, offest, x2, y2)
    if _G.isTypeError("table", info, dir) or _G.isTypeError("number", objid, offest, info.id, info.scale, info.apha, dir.x, dir.y, dir.z) then
      return ErrorCode.FAILED
    end
    local imgid = info.imgid
    if not imgid then
      return ErrorCode.FAILED
    end
    local itype = info.id
    local apha = info.apha or 100
    apha = 100 < apha and 100 or apha
    local scale = info.scale or 1
    x2 = x2 or 0
    y2 = y2 or 0
    if GraphicsManager and GraphicsManager.createGraphicsImageByActor then
      local objid = GraphicsManager:createGraphicsImageByActor(objid, imgid, scale, apha, itype, dir.x, dir.y, dir.z, offest, x2, y2, true, -1)
      if objid and 0 < objid then
        return ErrorCode.OK, objid
      end
    end
    return ErrorCode.FAILED
  end
}, class.ServiceBase)
