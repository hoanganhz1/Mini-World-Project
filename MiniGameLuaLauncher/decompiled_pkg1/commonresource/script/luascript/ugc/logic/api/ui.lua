if not class then
  return
end
return class.define("ApiUI", {
  constructor = function(self)
    self.Mini = wrapper.stub
  end,
  list = function(self, opt)
    return ErrorCode.OK, list
  end,
  show = function(self, name)
    print("uimgr show:" .. name)
    self.Mini.ui.show(name)
  end,
  hide = function(self, name)
    if name == nil then
      print("------hide name is nil-------")
    end
    print("uimgr hide:" .. name)
    self.Mini.ui.hide(name)
  end,
  reg = function(self, name)
  end,
  block = function(self, key)
  end,
  load = function(self, path)
  end,
  xmllist = function(self)
    return self.Mini.ui.xmllist()
  end,
  makedummy = function(self, name)
  end,
  setGBattleUI = function(self, name, value)
    return self.Mini.ui.setGBattleUI(name, value)
  end,
  world2RadarPos = function(self, x, y)
    return self.Mini.ui.world2RadarPos(x, y)
  end,
  world2RadarDist = function(self, length)
    return self.Mini.ui.world2RadarDist(length)
  end,
  setMinimapRenderMode = function(self, mode)
    return self.Mini.ui.setMinimapRenderMode(mode)
  end,
  setShapeLine = function(self, uiname, p1x, p1y, p2x, p2y)
    return self.Mini.ui.setShapeLine(uiname, p1x, p1y, p2x, p2y)
  end,
  setShapeCircle = function(self, uiname, x, y, radius)
    return self.Mini.ui.setShapeCircle(uiname, x, y, radius)
  end,
  ShowScreenEffect = function(self, type, isloop, incspeed, bshow)
    return self.Mini.ui.ShowScreenEffect(type, isloop, incspeed, bshow)
  end,
  Print2Wnd = function(self, ...)
    return self.Mini.ui.Print2Wnd(...)
  end,
  Print2WndWithTag = function(self, tag, ...)
    return self.Mini.ui.Print2WndWithTag(tag, ...)
  end,
  InitPrintData = function(self)
    return self.Mini.ui.InitPrintData()
  end
}, class.Base)
