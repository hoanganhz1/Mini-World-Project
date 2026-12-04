if not class then
  return
end
return class.define("Engine", {
  cimages = {},
  cimage_load = function(self, name)
    if not self.cimages[name] then
      self.cimages[name] = LuaInterface:loadImage(name)
    end
    if self.cimages[name] then
      return ErrorCode.OK, "load image ok"
    else
      return ErrorCode.FAILED, "load image failed"
    end
  end,
  cimage_unload = function(self, name)
    local img = self.cimages[name]
    if img then
      self.cimages[name] = LuaInterface:unloadImage(name)
    end
    return ErrorCode.OK, "unload image ok"
  end
}, class.ServiceBase)
