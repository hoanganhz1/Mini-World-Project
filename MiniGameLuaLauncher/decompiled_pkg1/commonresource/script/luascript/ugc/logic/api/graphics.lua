if not class then
  return
end
return class.define("ApiGraphics", {
  constructor = function(self)
    self.Mini = wrapper.stub
  end,
  makeGraphicsText = function(self, title, font, apha, itype, autoWrap)
    if not title then
      return nil
    end
    if autoWrap == nil then
      autoWrap = 1
    end
    local data = {}
    data.title = title
    data.fontsize = font
    data.apha = apha
    data.itype = itype
    data.Type = GRAPHICS.GRAPHICS_HORNBOOK
    data.autoWrap = autoWrap
    return data
  end,
  makeflotageText = function(self, title, font, itype)
    if not title then
      return nil
    end
    local data = {}
    data.title = title
    data.fontsize = font
    data.itype = itype
    data.Type = GRAPHICS.GRAPHICS_SUSPENDBOOK
    return data
  end,
  makeGraphicsProgress = function(self, v1, v2, color, itype)
    if not color then
      return nil
    end
    if type(color) == "string" then
      color = tonumber(color, 16)
    end
    color = color or 16777215
    local data = {
      curvalue = v1,
      maxvalue = v2,
      color = color,
      itype = itype,
      Type = GRAPHICS.GRAPHICS_PROGRESS
    }
    return data
  end,
  makeGraphicsArrowToPos = function(self, x, y, z, size, color, itype)
    if not color then
      return nil
    end
    if type(color) == "string" then
      color = tonumber(color, 16)
    end
    color = color or 16777215
    size = size or 1
    local data = {
      pos = {
        x = x,
        y = y,
        z = z
      },
      size = size,
      color = color,
      id = itype,
      Type = GRAPHICS.GRAPHICS_ARROW_POS
    }
    return data
  end,
  makeGraphicsLineToPos = function(self, x, y, z, size, color, itype)
    if not color then
      return nil
    end
    if type(color) == "string" then
      color = tonumber(color, 16)
    end
    color = color or 16777215
    size = size or 1
    local data = {
      pos = {
        x = x,
        y = y,
        z = z
      },
      size = size,
      color = color,
      id = itype,
      Type = GRAPHICS.GRAPHICS_LINE_POS
    }
    return data
  end,
  makeGraphicsSurfaceToPos = function(self, x, y, z, size, color, itype)
    if not color then
      return nil
    end
    if type(color) == "string" then
      color = tonumber(color, 16)
    end
    color = color or 16777215
    size = size or 1
    local data = {
      pos = {
        x = x,
        y = y,
        z = z
      },
      size = size,
      color = color,
      id = itype,
      Type = GRAPHICS.GRAPHICS_SURFACE_POS
    }
    return data
  end,
  makeGraphicsArrowToActor = function(self, objid, size, color, itype)
    if not color then
      return nil
    end
    if type(color) == "string" then
      color = tonumber(color, 16)
    end
    color = color or 16777215
    size = size or 1
    local data = {
      objid = objid,
      size = size,
      color = color,
      id = itype,
      Type = GRAPHICS.GRAPHICS_ARROW_ACTOR
    }
    return data
  end,
  makeGraphicsLineToActor = function(self, objid, size, color, itype)
    if not color then
      return nil
    end
    if type(color) == "string" then
      color = tonumber(color, 16)
    end
    color = color or 16777215
    size = size or 1
    local data = {
      objid = objid,
      size = size,
      color = color,
      id = itype,
      Type = GRAPHICS.GRAPHICS_LINE_ACTOR
    }
    return data
  end,
  makeGraphicsSurfaceToActor = function(self, objid, size, color, itype)
    if not color then
      return nil
    end
    if type(color) == "string" then
      color = tonumber(color, 16)
    end
    color = color or 16777215
    size = size or 1
    local data = {
      objid = objid,
      size = size,
      color = color,
      id = itype,
      Type = GRAPHICS.GRAPHICS_SURFACE_ACTOR
    }
    return data
  end,
  makeGraphicsImage = function(self, imgid, scale, apha, itype)
    if not imgid or not itype then
      return
    end
    apha = apha or 0
    scale = scale or 1
    local data = {
      imgid = imgid,
      scale = scale,
      apha = apha,
      id = itype,
      Type = GRAPHICS.GRAPHICS_IMAGE
    }
    return data
  end,
  createGraphicsTxtByPos = function(self, x, y, z, graphicInfo, x2, y2)
    if not (graphicInfo ~= nil and x and y) or not z then
      return ErrorCode.FAILED
    end
    return self.Mini.graphics.createGraphicsTxtByPos(x, y, z, graphicInfo, x2, y2)
  end,
  createGraphicsTxtByActor = function(self, objid, graphicInfo, dir, offest, x2, y2)
    if not (graphicInfo ~= nil and dir) or not offest then
      return ErrorCode.FAILED
    end
    return self.Mini.graphics.createGraphicsTxtByActor(objid, graphicInfo, dir, offest, x2, y2)
  end,
  createflotageTextByPos = function(self, x, y, z, graphicInfo, x2, y2)
    if not (graphicInfo ~= nil and x and y) or not z then
      return ErrorCode.FAILED
    end
    return self.Mini.graphics.createflotageTextByPos(x, y, z, graphicInfo, x2, y2)
  end,
  createflotageTextByActor = function(self, objid, graphicInfo, dir, offest, x2, y2)
    if not (graphicInfo ~= nil and dir) or not offest then
      return ErrorCode.FAILED
    end
    return self.Mini.graphics.createflotageTextByActor(objid, graphicInfo, dir, offest, x2, y2)
  end,
  createGraphicsProgressByPos = function(self, x, y, z, graphicInfo, x2, y2)
    if not (graphicInfo ~= nil and x and y) or not z then
      return ErrorCode.FAILED
    end
    return self.Mini.graphics.createGraphicsProgressByPos(x, y, z, graphicInfo, x2, y2)
  end,
  createGraphicsProgressByActor = function(self, objid, graphicInfo, dir, offest, x2, y2)
    if not (graphicInfo ~= nil and dir) or not offest then
      return ErrorCode.FAILED
    end
    return self.Mini.graphics.createGraphicsProgressByActor(objid, graphicInfo, dir, offest, x2, y2)
  end,
  removeGraphicsByPos = function(self, x, y, z, itype, graphType)
    if not (x and y and z and itype) or not graphType then
      return ErrorCode.FAILED
    end
    return self.Mini.graphics.removeGraphicsByPos(x, y, z, itype, graphType)
  end,
  removeGraphicsByObjID = function(self, objid, itype, graphType)
    if not (objid and itype) or not graphType then
      return ErrorCode.FAILED
    end
    return self.Mini.graphics.removeGraphicsByObjID(objid, itype, graphType)
  end,
  updateGraphicsTextById = function(self, graphid, title, fontsize, apha)
    return self.Mini.graphics.updateGraphicsTextById(graphid, title, fontsize, apha)
  end,
  updateGraphicsProgressById = function(self, graphid, val1, val2)
    return self.Mini.graphics.updateGraphicsProgressById(graphid, val1, val2)
  end,
  createGraphicsArrowByActorToPos = function(self, objid, info, dir, offset)
    return self.Mini.graphics.createGraphicsArrowByActorToPos(objid, info, dir, offset)
  end,
  createGraphicsArrowByActorToActor = function(self, objid, info, dir, offset)
    return self.Mini.graphics.createGraphicsArrowByActorToActor(objid, info, dir, offset)
  end,
  createGraphicsArrowByPosToPos = function(self, x, y, z, info)
    local pos = {
      x = x,
      y = y,
      z = z
    }
    return self.Mini.graphics.createGraphicsArrowByPosToPos(pos, info)
  end,
  createGraphicsArrowByPosToActor = function(self, x, y, z, info)
    local pos = {
      x = x,
      y = y,
      z = z
    }
    return self.Mini.graphics.createGraphicsArrowByPosToActor(pos, info)
  end,
  createGraphicsLineByActorToPos = function(self, objid, info, dir, offset)
    return self.Mini.graphics.createGraphicsLineByActorToPos(objid, info, dir, offset)
  end,
  createGraphicsLineByActorToActor = function(self, objid, info, dir, offset)
    return self.Mini.graphics.createGraphicsLineByActorToActor(objid, info, dir, offset)
  end,
  createGraphicsLineByPosToPos = function(self, x, y, z, info)
    local pos = {
      x = x,
      y = y,
      z = z
    }
    return self.Mini.graphics.createGraphicsLineByPosToPos(pos, info)
  end,
  createGraphicsLineByPosToActor = function(self, x, y, z, info)
    local pos = {
      x = x,
      y = y,
      z = z
    }
    return self.Mini.graphics.createGraphicsLineByPosToActor(pos, info)
  end,
  createGraphicsSurfaceByActorToPos = function(self, objid, info, dir, offset)
    return self.Mini.graphics.createGraphicsSurfaceByActorToPos(objid, info, dir, offset)
  end,
  createGraphicsSurfaceByActorToActor = function(self, objid, info, dir, offset)
    return self.Mini.graphics.createGraphicsSurfaceByActorToActor(objid, info, dir, offset)
  end,
  createGraphicsSurfaceByPosToPos = function(self, x, y, z, info)
    local pos = {
      x = x,
      y = y,
      z = z
    }
    return self.Mini.graphics.createGraphicsSurfaceByPosToPos(pos, info)
  end,
  createGraphicsSurfaceByPosToActor = function(self, x, y, z, info)
    local pos = {
      x = x,
      y = y,
      z = z
    }
    return self.Mini.graphics.createGraphicsSurfaceByPosToActor(pos, info)
  end,
  snycGraphicsInfo2Client = function(self)
    return self.Mini.graphics.snycGraphicsInfo2Client()
  end,
  findGraphics = function(self, x, y, z, playerid, itype)
    return self.Mini.graphics.findGraphics(x, y, z, playerid, itype)
  end,
  createGraphicsImageByPos = function(self, x, y, z, info, x2, y2)
    return self.Mini.graphics.createGraphicsImageByPos(x, y, z, info, x2, y2)
  end,
  createGraphicsImageByActor = function(self, objid, info, dir, offest, x2, y2)
    return self.Mini.graphics.createGraphicsImageByActor(objid, info, dir, offest, x2, y2)
  end
}, class.Base)
