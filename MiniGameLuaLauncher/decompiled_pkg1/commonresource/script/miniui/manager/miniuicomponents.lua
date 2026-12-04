local MiniUIComponents = Class("MiniUIComponents", ClassList.MiniUIFunction)
local instance
local VarConfig = {
  GList = {
    itemRenderer = {
      reg = "Reg_GList_itemRenderer",
      unreg = "Unreg_GList_itemRenderer"
    },
    itemProvider = {
      reg = "Reg_GList_itemProvider",
      unreg = "Unreg_GList_itemProvider"
    }
  },
  GTree = {
    treeNodeRender = {
      reg = "Reg_GTree_treeNodeRender",
      unreg = "Unreg_GTree_treeNodeRender"
    },
    treeNodeWillExpand = {
      reg = "Reg_GTree_treeNodeWillExpand",
      unreg = "Unreg_GTree_treeNodeWillExpand"
    }
  },
  Transition = {
    play = {
      reg = "Reg_Transition_play",
      unreg = "Unreg_Transition_play"
    },
    setHook = {
      reg = "Reg_Transition_setHook",
      unreg = "Unreg_Transition_setHook"
    }
  },
  GTweener = {
    onUpdate = {
      reg = "Reg_GTweener_onUpdate",
      unreg = "Unreg_GTweener_onUpdate"
    },
    onStart = {
      reg = "Reg_GTweener_onStart",
      unreg = "Unreg_GTweener_onStart"
    },
    onComplete = {
      reg = "Reg_GTweener_onComplete",
      unreg = "Unreg_GTweener_onComplete"
    }
  },
  GMovieClip = {
    setPlaySettings = {
      reg = "Reg_GMovieClip_setPlaySettings",
      unreg = "Unreg_GMovieClip_setPlaySettings"
    }
  }
}

function MiniUIComponents:GetInst()
  instance = instance or ClassList.MiniUIComponents.instance()
  return instance
end

function MiniUIComponents:Init()
  self.luaUIComponents = GetInst("MiniUISceneMgr"):getLuaSupport():GetLuaUIComponents()
  self.regList = {}
end

local function getConfig(funcpath)
  local flist = utils.split(funcpath, ".")
  local cfg = VarConfig
  local idx = 1
  while flist[idx] do
    cfg = cfg[flist[idx]]
    if not cfg then
      return
    end
    idx = idx + 1
  end
  return cfg
end

function MiniUIComponents:run(...)
  self:setCallback(...)
end

function MiniUIComponents:setCallback(obj, funcpath, callback, ...)
  local cfg = getConfig(funcpath)
  if not cfg or not obj then
    return
  end
  local func_reg = cfg.reg and self.luaUIComponents[cfg.reg]
  local newindex = self:newCount()
  if not func_reg then
    return
  end
  self.regList[funcpath] = newindex
  ClassList.MiniUIFunction.setCallback(self, newindex, callback, funcpath)
  func_reg(self.luaUIComponents, obj, newindex, ...)
end

function MiniUIComponents:setCallbackNew(obj, funcpath, callback, ...)
  local cfg = getConfig(funcpath)
  if not cfg or not obj then
    return
  end
  local func_reg = cfg.reg and self.luaUIComponents[cfg.reg]
  local newindex = self:newCount()
  if not func_reg then
    return
  end
  self.regList[funcpath] = newindex
  ClassList.MiniUIFunction.setCallback(self, newindex, callback, funcpath)
  func_reg(self.luaUIComponents, obj, newindex, ...)
  return newindex
end

function MiniUIComponents:setCallbackWithCaller(obj, funcpath, callback, caller, ...)
  local function callbackByCaller(...)
    callback(caller, ...)
  end
  
  self:setCallback(obj, funcpath, callbackByCaller, ...)
end

function MiniUIComponents:clearCallback(obj, funcpath, ...)
  if not funcpath then
    return
  end
  local cfg = getConfig(funcpath)
  if not cfg or not obj then
    return
  end
  local func_unreg = cfg.unreg and self.luaUIComponents[cfg.unreg]
  if func_unreg then
    func_unreg(self.luaUIComponents, obj)
  end
  local key = self.regList[funcpath]
  if key then
    self:clearCallback(key)
  end
end

function MiniUIComponents_response(key, ...)
  return GetInst("MiniUIComponents"):response(key, ...)
end

function MiniUIComponents:response(key, ...)
  return self:runCallback(key, ...)
end
