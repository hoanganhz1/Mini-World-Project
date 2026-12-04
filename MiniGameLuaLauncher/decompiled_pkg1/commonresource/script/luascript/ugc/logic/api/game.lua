if not class then
  return
end
return class.define("ApiGame", {
  constructor = function(self, id, x, y, z)
    self.wrapper = wrapper
    self.Mini = self.wrapper.stub
  end,
  doGameEnd = function(self)
    return self.Mini.game.doGameEnd()
  end,
  dispatchEvent = function(self, msgid, params)
    return self.Mini.game.dispatchEvent(msgid, params)
  end,
  getDefString = function(self, id, ...)
    return self.Mini.game.getDefString(id, ...)
  end,
  setScriptVar = function(self, index, val)
    return self.Mini.game.setScriptVar(index, val)
  end,
  getScriptVar = function(self, index)
    return self.Mini.game.getScriptVar(index)
  end,
  sendScriptVars2Client = function(self)
    return self.Mini.game.sendScriptVars2Client()
  end,
  addRenderGlobalEffect = function(self, path, effectid)
    return self.Mini.game.addRenderGlobalEffect(path, effectid)
  end,
  removeRenderGlobalEffect = function(self, effectid)
    return self.Mini.game.removeRenderGlobalEffect(effectid)
  end,
  setRenderGlobalEffectPos = function(self, effectid, x, y, z)
    return self.Mini.game.setRenderGlobalEffectPos(effectid, x, y, z)
  end,
  setRenderGlobalEffectScale = function(self, effectid, scalex, scaley, scalez)
    return self.Mini.game.setRenderGlobalEffectScale(effectid, scalex, scaley, scalez)
  end,
  msgBox = function(self, msg)
    return self.Mini.game.msgBox(msg)
  end,
  splitStr = function(self, str, mark)
    if type(str) == "string" and type(mark) == "string" then
      local a = {}
      for k in string.gmatch(str, "[^" .. mark .. "]+") do
        table.insert(a, k)
      end
      return ErrorCode.OK, a
    end
    return ErrorCode.FAILED
  end,
  getStringInJson = function(self, str, key)
    if type(str) == "string" and key then
      local a = _G.json2table(str)
      return ErrorCode.OK, a[key]
    end
    return ErrorCode.FAILED
  end
}, class.Base)
