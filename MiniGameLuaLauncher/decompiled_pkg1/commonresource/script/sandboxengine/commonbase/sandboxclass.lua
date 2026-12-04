_G.SandboxClass = {}
SandboxClass.__index = SandboxClass

local function InitDefault(class)
  function class:new(...)
    local ins = {
      _constructor_super = {}
    }
    setmetatable(ins, {__index = self})
    self.constructor(ins, ...)
    return ins
  end
  
  function class:delete()
    self:destructor()
  end
end

function SandboxClass:Class(classname, super)
  if self[classname] then
    return self[classname]
  end
  local class = {
    _classname = classname,
    _super = {},
    _superList = {}
  }
  InitDefault(class)
  if super then
    local supertype = type(super)
    if supertype == "string" then
      class._superList[super] = self[super]
      super = self[super]
      supertype = type(super)
    end
    if supertype == "table" then
      class._super = setmetatable({}, {
        __index = function(t, k)
          local v = super[k]
          if not v then
            return nil
          end
          if k == "constructor" then
            return function(u, ...)
              u._constructor_super = u._constructor_super or {}
              u._constructor_super[classname] = true
              v(u, ...)
            end
          elseif k == "destructor" then
            return function(u)
              u._constructor_super = u._constructor_super or {}
              if u._constructor_super[classname] then
                u._constructor_super[classname] = false
                v(u)
              end
            end
          end
          return v
        end,
        __newindex = function(t, k, v)
        end
      })
      for key, value in pairs(super._superList or {}) do
        class._superList[key] = value
      end
    end
  end
  local classinfo = {
    constructor = function(u, ...)
      local super = class._super
      local constructor = super and super.constructor
      if constructor then
        constructor(u, ...)
      end
    end,
    destructor = function(u)
      local super = class._super
      local destructor = super and super.destructor
      if destructor then
        destructor(u)
      end
    end
  }
  setmetatable(class, {
    __index = function(t, k)
      local v = classinfo[k]
      if v ~= nil then
        return v
      end
      return class._super[k]
    end,
    __newindex = function(t, k, v)
      if k == "destructor" then
        function classinfo.destructor(u)
          v(u)
          
          local super = class._super
          local destructor = super and super.destructor
          if destructor then
            destructor(u)
          end
        end
      else
        classinfo[k] = v
      end
    end
  })
  self[classname] = class
  return class
end

function SandboxClass:Release(classname)
  self[classname] = nil
end
