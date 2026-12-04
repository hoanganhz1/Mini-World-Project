if not class then
  return
end
return class.define("MapMark", {
  newShape = function(self, type, isshow, r, g, b, a, shapeid)
    type = tonumber(type)
    shapeid = tonumber(shapeid)
    isshow = isshow == true or false
    r = tonumber(r) or 255
    g = tonumber(g) or 255
    b = tonumber(b) or 255
    a = tonumber(a) or 255
    if shapeid and PixelMapInterface and type then
      PixelMapInterface:newShape(shapeid, type, isshow, r, g, b, a)
      return ErrorCode.OK, shapeid
    end
    return ErrorCode.FAILED
  end,
  deleteShape = function(self, shapeid)
    shapeid = tonumber(shapeid)
    if PixelMapInterface and shapeid then
      PixelMapInterface:deleteShape(shapeid)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  setShapeColor = function(self, shapeid, r, g, b, a)
    shapeid = tonumber(shapeid)
    r = tonumber(r) or 255
    g = tonumber(g) or 255
    b = tonumber(b) or 255
    a = tonumber(a) or 255
    if PixelMapInterface and shapeid then
      PixelMapInterface:setShapeColor(shapeid, r, g, b, a)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  showShape = function(self, shapeid, showflag)
    shapeid = tonumber(shapeid)
    showflag = showflag == true or false
    if PixelMapInterface and shapeid then
      PixelMapInterface:showShape(shapeid, showflag)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  updateLine = function(self, shapeid, sx, sz, ex, ez)
    shapeid = tonumber(shapeid)
    sx = tonumber(sx) * 100 + 50
    sz = tonumber(sz) * 100 + 50
    ex = tonumber(ex) * 100 + 50
    ez = tonumber(ez) * 100 + 50
    if PixelMapInterface and shapeid then
      PixelMapInterface:updateLine(shapeid, sx, sz, ex, ez)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  updateRectangle = function(self, shapeid, sx, sz, w, h)
    shapeid = tonumber(shapeid)
    sx = tonumber(sx) * 100 + 50
    sz = tonumber(sz) * 100 + 50
    w = tonumber(w) * 100
    h = tonumber(h) * 100
    if PixelMapInterface and shapeid then
      PixelMapInterface:updateRectangle(shapeid, sx, sz, w, h)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  updateCircle = function(self, shapeid, cx, cz, r)
    shapeid = tonumber(shapeid)
    cx = tonumber(cx) * 100 + 50
    cz = tonumber(cz) * 100 + 50
    r = tonumber(r) * 100
    if PixelMapInterface and shapeid and cx and cz and r then
      PixelMapInterface:updateCircle(shapeid, cx, cz, r)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end
}, class.ServiceBase)
