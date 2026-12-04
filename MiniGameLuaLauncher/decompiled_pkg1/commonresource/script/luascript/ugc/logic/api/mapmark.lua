if not class then
  return
end
return class.define("ApiMapMark", {
  constructor = function(self)
    self.Mini = wrapper.stub
  end,
  newShape = function(self, type, isshow, r, g, b, a, shapeid)
    return self.Mini.mapmark.newShape(type, isshow, r, g, b, a, shapeid)
  end,
  deleteShape = function(self, shapeid)
    return self.Mini.mapmark.deleteShape(shapeid)
  end,
  setShapeColor = function(self, shapeid, r, g, b)
    return self.Mini.mapmark.setShapeColor(shapeid, r, g, b)
  end,
  showShape = function(self, shapeid, showflag)
    return self.Mini.mapmark.showShape(shapeid, showflag)
  end,
  updateLine = function(self, shapeid, sx, sz, ex, ez)
    return self.Mini.mapmark.updateLine(shapeid, sx, sz, ex, ez)
  end,
  updateRectangle = function(self, shapeid, sx, sz, w, h)
    return self.Mini.mapmark.updateRectangle(shapeid, sx, sz, w, h)
  end,
  updateCircle = function(self, shapeid, cx, cz, r)
    return self.Mini.mapmark.updateCircle(shapeid, cx, cz, r)
  end
}, class.Base)
