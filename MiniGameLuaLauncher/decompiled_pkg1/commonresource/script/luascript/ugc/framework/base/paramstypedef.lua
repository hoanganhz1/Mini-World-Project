local function ParamClass(className, defineMetTb, newMetTb)
  local curClass = {}
  
  curClass.__className_ = className
  
  local function getInstance(...)
    local instance = {}
    if newMetTb and newMetTb.__index and newMetTb.__newindex then
      local privateData = {}
      local met = {}
      
      function met.__index(t, key)
        return newMetTb.__index(t, key, privateData, curClass)
      end
      
      function met.__newindex(t, key, val)
        newMetTb.__newindex(t, key, val, privateData)
      end
      
      local function handler(obj, method)
        return function(...)
          return method(obj, ...)
        end
      end
      
      for key, value in pairs(curClass) do
        if type(value) == "function" then
          instance[key] = handler(privateData, value)
        end
      end
      setmetatable(instance, met)
    else
      newMetTb = newMetTb or {}
      newMetTb.__index = curClass
      setmetatable(instance, newMetTb)
    end
    if instance.Init then
      instance.Init(instance, ...)
    end
    return instance
  end
  
  defineMetTb = defineMetTb or {}
  defineMetTb.__call = defineMetTb.__call or function(cls, ...)
    return getInstance(...)
  end
  setmetatable(curClass, defineMetTb)
  return curClass
end

ScriptParamType = {
  Number = 1,
  String = 3,
  Bool = 4,
  Vec2 = 5,
  Vec3 = 6,
  Color = 7,
  Enum = 8,
  Array = 9,
  GroupView = 10,
  CheckList = 11,
  Area = 12,
  Model = 13,
  Material = 14,
  CustomMsg = 15,
  Action = 16,
  PathPoint = 17
}

function CreateParamsDef()
  local MiniDef = {}
  local String = ParamClass("String", {
    __call = function(cls, value)
      return value or ""
    end
  })
  
  function String:ToTable()
    return nil
  end
  
  function String.Serialize(value)
    if type(value) == "string" then
      return value
    end
  end
  
  function String.UnSerialize(value)
    if type(value) == "string" then
      return value
    end
  end
  
  MiniDef.String = String
  local GroupView = ParamClass("GroupView", {
    __call = function(cls, ...)
      return nil
    end
  })
  
  function GroupView:ToTable()
    return nil
  end
  
  MiniDef.GroupView = GroupView
  local Number = ParamClass("Number", {
    __call = function(cls, value)
      return value or 0
    end
  })
  
  function Number:ToTable()
    return nil
  end
  
  function Number.Serialize(value)
    if type(value) == "number" then
      return value
    end
  end
  
  function Number.UnSerialize(value)
    if type(value) == "number" then
      return value
    end
  end
  
  MiniDef.Number = Number
  local Bool = ParamClass("Bool", {
    __call = function(cls, value)
      if value ~= nil then
        return value
      end
      return true
    end
  })
  
  function Bool:ToTable()
    return nil
  end
  
  function Bool.Serialize(value)
    if type(value) == "boolean" then
      return value
    end
  end
  
  function Bool.UnSerialize(value)
    if type(value) == "boolean" then
      return value
    end
  end
  
  MiniDef.Bool = Bool
  local Vec2 = ParamClass("Vec2", nil, {
    __add = function(mytable, newtable)
      return MiniDef.Vec2(mytable.x + newtable.x, mytable.y + newtable.y, mytable.z)
    end,
    __sub = function(mytable, newtable)
      return MiniDef.Vec2(mytable.x - newtable.x, mytable.y - newtable.y)
    end,
    __eq = function(mytable, newtable)
      return mytable.x == newtable.x and mytable.y == newtable.y
    end
  })
  MiniDef.Vec2 = Vec2
  
  function Vec2:Init(x, y)
    if type(x) == "table" then
      self.x = x.x or 0
      self.y = x.y or 0
    else
      self.x = x or 0
      self.y = y or 0
    end
  end
  
  function Vec2:ToTable()
    if self.x == nil or self.y == nil then
      return nil
    end
    return {
      x = self.x,
      y = self.y
    }
  end
  
  function Vec2.Serialize(value)
    if type(value) == "table" and value.x and value.y then
      return {
        value.x,
        value.y
      }
    end
  end
  
  function Vec2.UnSerialize(value)
    if type(value) == "table" and #value == 2 then
      return MiniDef.Vec2(value[1], value[2])
    end
  end
  
  local Vec3 = ParamClass("Vec3", nil, {
    __add = function(mytable, newtable)
      return MiniDef.Vec3(mytable.x + newtable.x, mytable.y + newtable.y, mytable.z + newtable.z)
    end,
    __sub = function(mytable, newtable)
      return MiniDef.Vec3(mytable.x - newtable.x, mytable.y - newtable.y, mytable.z - newtable.z)
    end,
    __eq = function(mytable, newtable)
      return mytable.x == newtable.x and mytable.y == newtable.y and mytable.z == newtable.z
    end,
    __mul = function(mytable, newtable)
      return MiniDef.Vec3(mytable.x * newtable.x, mytable.y * newtable.y, mytable.z * newtable.z)
    end,
    __div = function(mytable, newtable)
      return MiniDef.Vec3(mytable.x / newtable.x, mytable.y / newtable.y, mytable.z / newtable.z)
    end
  })
  MiniDef.Vec3 = Vec3
  
  function Vec3:Init(x, y, z)
    if type(x) == "table" then
      self.x = x.x or 0
      self.y = x.y or 0
      self.z = x.z or 0
    else
      self.x = x or 0
      self.y = y or 0
      self.z = z or 0
    end
  end
  
  function Vec3:Normalized()
    local len = self:Lenght()
    if 0 < len then
      self.x = self.x / len
      self.y = self.y / len
      self.z = self.z / len
    else
      self.x = 0
      self.y = 0
      self.z = 0
    end
  end
  
  function Vec3:Lenght()
    if self.x == 0 and self.y == 0 and self.z == 0 then
      return 0
    end
    return math.sqrt(self.x * self.x + self.y * self.y + self.z * self.z)
  end
  
  function Vec3:lerp(posOrigin, posTarget, t)
  end
  
  function Vec3:ToTable()
    if self.x == nil or self.y == nil or self.z == nil then
      return nil
    end
    return {
      x = self.x,
      y = self.y,
      z = self.z
    }
  end
  
  function Vec3.Serialize(value)
    if (type(value) == "table" or type(value) == "userdata") and value.x and value.y and value.z then
      return {
        value.x,
        value.y,
        value.z
      }
    end
  end
  
  function Vec3.UnSerialize(value)
    if type(value) == "table" and #value == 3 then
      return MiniDef.Vec3(value[1], value[2], value[3])
    end
  end
  
  local Color = ParamClass("Color", {
    __index = function(t, key)
      if key == "WHITE" then
        return MiniDef.Color(255, 255, 255, 255)
      elseif key == "BLACK" then
        return MiniDef.Color(0, 0, 0, 255)
      elseif key == "RED" then
        return MiniDef.Color(255, 0, 0, 255)
      elseif key == "GREEN" then
        return MiniDef.Color(0, 255, 0, 255)
      elseif key == "BLUE" then
        return MiniDef.Color(0, 0, 255, 255)
      elseif key == "YELLOW" then
        return MiniDef.Color(255, 255, 0, 255)
      elseif key == "ORANGE" then
        return MiniDef.Color(255, 165, 0, 255)
      end
    end
  })
  MiniDef.Color = Color
  
  function Color:Init(r, g, b, a)
    if type(r) == "table" then
      self.r = r.r or 255
      self.g = r.g or 255
      self.b = r.b or 255
      self.a = r.a or 255
    else
      self.r = r or 255
      self.g = g or 255
      self.b = b or 255
      self.a = a or 255
    end
  end
  
  function Color:ToTable()
    if self.r == nil or self.g == nil or self.b == nil or self.a == nil then
      return nil
    end
    return {
      r = self.r,
      g = self.g,
      b = self.b,
      a = self.a
    }
  end
  
  function Color.Serialize(value)
    if type(value) == "table" and value.r and value.g and value.b and value.a then
      return {
        value.r,
        value.g,
        value.b,
        value.a
      }
    end
  end
  
  function Color.UnSerialize(value)
    if type(value) == "table" and #value == 4 then
      return MiniDef.Color(value[1], value[2], value[3], value[4])
    end
  end
  
  function Color:IsValueOfType(value)
    if type(value) == "table" and value.r and value.g and value.b then
      return true
    end
    return false
  end
  
  local Enum = ParamClass("Enum")
  MiniDef.Enum = Enum
  
  function Enum:Init(tab)
    if type(tab) == "table" then
      local values = {}
      local t
      for key, value in pairs(tab) do
        t = type(value)
        if values[value] == nil and (t == "string" or t == "number") then
          self[key] = value
          values[value] = true
        end
      end
    end
  end
  
  function Enum:IsValue(value)
    for _, v in pairs(self) do
      if v == value then
        return true
      end
    end
    return false
  end
  
  function Enum:GetDefault()
    for _, v in pairs(self) do
      return v
    end
  end
  
  function Enum:ToTable()
    local def = {}
    local hasValue = false
    for k, v in pairs(self) do
      def[k] = v
      hasValue = true
    end
    if hasValue then
      return def
    end
  end
  
  function Enum.Serialize(value)
    local t = type(value)
    if t == "string" or t == "number" then
      return value
    end
  end
  
  function Enum.UnSerialize(value)
    local t = type(value)
    if t == "string" or t == "number" then
      return value
    end
  end
  
  local CheckList = ParamClass("CheckList")
  MiniDef.CheckList = CheckList
  
  function CheckList:Init(data)
    self.data = data or {}
  end
  
  function CheckList:IsCheck(key)
    return self.data[key] == true
  end
  
  function CheckList:SetCheck(key, isCheck)
    self.data[key] = isCheck
  end
  
  function CheckList:ToTable()
    return self.data
  end
  
  function CheckList.Serialize(value)
    if type(value) == "table" and value.ToTable then
      local data = value:ToTable()
      if data then
        for key, v in pairs(data) do
          if type(key) ~= "string" or type(v) ~= "boolean" then
            return
          end
        end
        return data
      end
    end
  end
  
  function CheckList.UnSerialize(value)
    if type(value) == "table" then
      return MiniDef.CheckList(value)
    end
  end
  
  local Area = ParamClass("Area")
  MiniDef.Area = Area
  
  function Area:Init(data)
    if data then
      self.beginPos = data[1]
      self.endPos = data[2]
    else
      self.beginPos = MiniDef.Vec3(0, 0, 0)
      self.endPos = MiniDef.Vec3(0, 0, 0)
    end
  end
  
  function Area:ToTable()
    if self.beginPos and self.endPos then
      return {
        {
          x = self.beginPos.x,
          y = self.beginPos.y,
          z = self.beginPos.z
        },
        {
          x = self.endPos.x,
          y = self.endPos.y,
          z = self.endPos.z
        }
      }
    end
  end
  
  local Model = ParamClass("Model", {
    __call = function(cls, ...)
      return nil
    end
  })
  MiniDef.Model = Model
  
  function Model:ToTable()
    return nil
  end
  
  function Model.Serialize(value)
    if type(value) == "string" then
      return value
    end
  end
  
  function Model.UnSerialize(value)
    return value
  end
  
  function Model:IsValueOfType(value)
    if type(value) == "string" then
      return true
    end
    return false
  end
  
  function Model:CreateDefault()
    return nil
  end
  
  local Material = ParamClass("Material", {
    __call = function(cls, ...)
      return nil
    end
  })
  MiniDef.Material = Material
  
  function Material:ToTable()
    return nil
  end
  
  function Material.Serialize(value)
    if type(value) == "string" then
      return value
    end
  end
  
  function Material.UnSerialize(value)
    return value
  end
  
  function Material:IsValueOfType(value)
    if type(value) == "string" then
      return true
    end
    return false
  end
  
  function Material:CreateDefault()
    return nil
  end
  
  local CustomMsg = ParamClass("CustomMsg", {
    __call = function(cls, ...)
      return nil
    end
  })
  MiniDef.CustomMsg = CustomMsg
  
  function CustomMsg:ToTable()
    return nil
  end
  
  function CustomMsg.Serialize(value)
    if type(value) == "string" then
      return value
    end
  end
  
  function CustomMsg.UnSerialize(value)
    return value
  end
  
  function CustomMsg:CreateDefault()
    return nil
  end
  
  function CustomMsg:IsValueOfType(value)
    if type(value) == "string" then
      return true
    end
    return false
  end
  
  local ArrayEventType = {
    Add = 1,
    Remove = 2,
    Edit = 3,
    Clear = 4
  }
  local Array = ParamClass("Array", nil, {
    __newindex = function(t, key, val, private)
      if type(key) == "number" then
        if private.itemType == nil or key <= 0 or key > private.size + 1 then
          return
        end
        key = math.floor(key)
        if val == nil or ParamHelper.IsValueOfType(private.itemType, val) then
          local ty = ArrayEventType.Edit
          if key > private.size then
            private.size = key
            ty = ArrayEventType.Add
          end
          private.list[key] = val
          if private.fn then
            private.fn(ty, key, val)
          end
        end
      else
        rawset(t, key, val)
      end
    end,
    __index = function(t, key, private, curClass)
      if type(key) == "number" then
        return private.list[key]
      else
        return curClass[key]
      end
    end
  })
  MiniDef.Array = Array
  Array.EventType = ArrayEventType
  
  function Array.Init(private, self, itemType, ...)
    if type(itemType) == "table" and itemType.itemType and type(itemType.list) == "table" and type(itemType.size) == "number" then
      local typ = ParamHelper.ParamEnumToType(itemType.itemType)
      if not typ then
        return
      end
      if typ == ScriptParamType.Enum or typ == ScriptParamType.Array or typ == ScriptParamType.GroupView or typ == ScriptParamType.CheckList then
        return
      end
      private.itemType = itemType.itemType
      private.size = itemType.size
      private.list = {}
      for i = 1, private.size do
        if itemType.list[i] ~= nil and itemType.list[i].default ~= nil then
          private.list[i] = typ(itemType.list[i].default)
        end
      end
      return
    end
    private.size = 0
    private.list = {}
    local vtype = ParamHelper.ParamTypeToEnum(itemType)
    if vtype == nil or vtype == ScriptParamType.Enum or vtype == ScriptParamType.Array or vtype == ScriptParamType.GroupView or vtype == ScriptParamType.CheckList then
      itemType = nil
    else
      private.itemType = vtype
      local n = select("#", ...)
      if 0 < n then
        private.size = n
        local tb = {
          ...
        }
        for i = 1, n do
          if tb[i] == nil or ParamHelper.IsValueOfType(private.itemType, tb[i]) then
            private.list[i] = tb[i]
          end
        end
      end
    end
  end
  
  function Array.GetItemType(private, self)
    return ParamHelper.ParamEnumToType(private.itemType)
  end
  
  function Array.Size(private)
    return private.size
  end
  
  function Array.Insert(private, self, value, index)
    if private.list and private.itemType and (value == nil or ParamHelper.IsValueOfType(private.itemType, value)) then
      if index ~= nil and type(index) == "number" then
        index = math.floor(index)
        if index <= 0 or index > private.size + 1 then
          return
        end
        local list = private.list
        if index <= private.size then
          for i = private.size, index, -1 do
            list[i + 1] = list[i]
          end
        end
        list[index] = value
      elseif value ~= nil then
        private.list[private.size + 1] = value
      end
      private.size = private.size + 1
      if private.fn then
        private.fn(ArrayEventType.Add, index or private.size, value)
      end
    end
  end
  
  function Array.Replace(private, self, index, value, triggerEvent)
    if private.list and private.itemType and (value == nil or ParamHelper.IsValueOfType(private.itemType, value)) and type(index) == "number" then
      index = math.floor(index)
      if index < 1 or index > private.size then
        return
      end
      private.list[index] = value
      if triggerEvent and private.fn then
        private.fn(ArrayEventType.Edit, index, value)
      end
    end
  end
  
  function Array.Remove(private, self, index)
    if private.list and type(index) == "number" and 0 < index and index <= private.size then
      index = math.floor(index)
      local list = private.list
      local value = list[index]
      if index < private.size then
        for i = index, private.size - 1 do
          list[i] = list[i + 1]
        end
      end
      list[private.size] = nil
      private.size = private.size - 1
      if private.fn then
        private.fn(ArrayEventType.Remove, index, value)
      end
      return value
    end
  end
  
  function Array.Clear(private, self)
    private.size = 0
    private.list = {}
    if private.fn then
      private.fn(ArrayEventType.Clear)
    end
  end
  
  function Array.AddEvent(private, self, fn)
    private.fn = fn
  end
  
  function Array.RemoveEvent(private, self)
    private.fn = nil
  end
  
  function Array.ToTable(private, self)
    if private.itemType == nil then
      return nil
    end
    local tb = {}
    tb.itemType = private.itemType
    tb.list = {}
    tb.size = private.size
    if private.size and private.size > 0 then
      local list = private.list
      for i = 1, private.size do
        if list[i] ~= nil and ParamHelper.IsValueOfType(private.itemType, list[i]) then
          if type(list[i]) == "table" and list[i].ToTable then
            tb.list[i] = {
              default = list[i]:ToTable()
            }
          else
            tb.list[i] = list[i]
          end
        end
      end
    end
    return tb
  end
  
  local ArraySerializePos = {
    itemType = 1,
    size = 2,
    list = 3,
    posMax = 3
  }
  
  function Array.Serialize(array)
    if not array or not array:GetItemType() then
      return
    end
    local itemType = array:GetItemType()
    local tb = {}
    tb[ArraySerializePos.itemType] = ParamHelper.ParamTypeToEnum(itemType)
    local size = array:Size()
    tb[ArraySerializePos.size] = size
    local listData = {}
    tb[ArraySerializePos.list] = listData
    if 0 < size then
      local value
      for i = 1, size do
        value = array[i]
        if value ~= nil and itemType.Serialize then
          listData[i] = itemType.Serialize(value)
        end
      end
    end
    return tb
  end
  
  function Array.UnSerialize(data)
    if data and #data == ArraySerializePos.posMax then
      local vtype = ParamHelper.ParamEnumToType(data[ArraySerializePos.itemType])
      if not vtype or not vtype.UnSerialize then
        return
      end
      local array = MiniDef.Array(ParamHelper.ParamEnumToType(data[ArraySerializePos.itemType]))
      local size = data[ArraySerializePos.size]
      if 0 < size then
        local list = data[ArraySerializePos.list]
        for i = 1, size do
          if list[i] then
            array:Insert(vtype.UnSerialize(list[i]))
          else
            array:Insert(nil)
          end
        end
      end
      return array
    end
  end
  
  local Action = ParamClass("Action")
  MiniDef.Action = Action
  Action.ActionType = {
    Line = 1,
    Circle = 2,
    Pendulum = 3,
    Path = 4,
    Scale = 5,
    ScaleAll = 6
  }
  Action.BeginType = {
    Now = 1,
    Msg = 2,
    PreActionBegin = 3,
    PreActionEnd = 4
  }
  Action.RelativeType = {Local = 1, World = 2}
  Action.GoBackType = {
    None = 1,
    ToBeginNow = 2,
    GoBack = 3,
    GoToBegin = 4
  }
  
  function Action:Init(data)
    data = data or {}
    self.displayName = data.displayName or UGCTools.GetS(300500) .. "1"
    if data.isEnable ~= nil then
      self.isEnable = data.isEnable
    else
      self.isEnable = true
    end
    if data.isLoop ~= nil then
      self.isLoop = data.isLoop
    else
      self.isLoop = true
    end
    if data.goBackType ~= nil then
      self.goBackType = data.goBackType
    else
      self.goBackType = self.GoBackType.GoBack
    end
    self.actionType = data.actionType or self.ActionType.Line
    self.speedX = data.speedX or 200
    self.speedY = data.speedY or 0
    self.speedZ = data.speedZ or 0
    self.angleX = data.angleX or 0
    self.angleY = data.angleY or 60
    self.angleZ = data.angleZ or 0
    self.runTime = data.runTime or 3
    self.distance = data.distance or 600
    self.delayTime = data.delayTime or 0
    self.endWaitTime = data.endWaitTime or 0
    self.startMsg = data.startMsg
    self.stopMsg = data.stopMsg
    self.beginType = data.beginType or self.BeginType.Now
    self.relativeType = data.relativeType or Action.RelativeType.Local
    self.scale = data.scale or 1
    self.scaleX = data.scaleX or 1
    self.scaleY = data.scaleY or 1
    self.scaleZ = data.scaleZ or 1
    if data.paths then
      self.paths = MiniDef.Array(data.paths)
    else
      self.paths = MiniDef.Array(MiniDef.PathPoint)
    end
    self.toFistTime = data.toFistTime or 1
  end
  
  function Action:ToTable()
    local data = {}
    data.isEnable = self.isEnable
    data.isLoop = self.isLoop
    data.goBackType = self.goBackType
    data.actionType = self.actionType
    data.speedX = self.speedX
    data.speedY = self.speedY
    data.speedZ = self.speedZ
    data.angleX = self.angleX
    data.angleY = self.angleY
    data.angleZ = self.angleZ
    data.runTime = self.runTime
    data.distance = self.distance
    data.delayTime = self.delayTime
    data.endWaitTime = self.endWaitTime
    data.startMsg = self.startMsg
    data.stopMsg = self.stopMsg
    data.beginType = self.beginType
    data.displayName = self.displayName
    data.relativeType = self.relativeType
    data.scale = self.scale
    data.scaleX = self.scaleX
    data.scaleY = self.scaleY
    data.scaleZ = self.scaleZ
    if self.paths then
      data.paths = self.paths:ToTable()
    end
    data.toFistTime = self.toFistTime
    return data
  end
  
  function Action:SetProperty(key, value, extraData)
    if self[key] == value then
      return
    end
    local handler = GetInst("SceneEditorMsgHandler")
    if handler then
      handler:dispatcher(SceneEditorUIDef.common.Preview_Notify_Stop_Action)
    end
    local oldValue = self[key]
    self[key] = value
    if key == "actionType" then
      if self.actionType == self.ActionType.Circle then
        self.goBackType = self.GoBackType.None
        self.angleX = 0
        self.angleY = 60
        self.angleZ = 0
      elseif self.actionType == self.ActionType.Pendulum then
        self.goBackType = self.GoBackType.GoBack
        self.angleX = 60
        self.angleY = 0
        self.angleZ = 0
      else
        self.goBackType = self.GoBackType.GoBack
      end
      if handler then
        local list
        if self.actionType == self.ActionType.Pendulum or self.actionType == self.ActionType.Circle then
          list = {
            {
              key = "angleX",
              value = self.angleX
            },
            {
              key = "angleY",
              value = self.angleY
            },
            {
              key = "angleZ",
              value = self.angleZ
            },
            {
              key = "goBackType",
              value = self.goBackType
            }
          }
        else
          list = {
            {
              key = "goBackType",
              value = self.goBackType
            }
          }
        end
        handler:dispatcher(SceneEditorUIDef.common.Notify_SceneNode_ArrayAttribute_Change, {extraData = extraData, list = list})
      end
    elseif value ~= nil and self.actionType == self.ActionType.Line then
      if key == "speedX" or key == "speedY" or key == "speedZ" then
        if 0 < self.runTime then
          self.distance = math.sqrt(self.speedX * self.speedX + self.speedY * self.speedY + self.speedZ * self.speedZ) * self.runTime
          if handler then
            handler:dispatcher(SceneEditorUIDef.common.Notify_SceneNode_ArrayAttribute_Change, {
              extraData = extraData,
              key = "distance",
              value = self.distance
            })
          end
        end
      elseif key == "runTime" then
        if self.speedX ~= 0 or self.speedY ~= 0 or self.speedZ ~= 0 then
          self.distance = math.sqrt(self.speedX * self.speedX + self.speedY * self.speedY + self.speedZ * self.speedZ) * self.runTime
          if handler then
            handler:dispatcher(SceneEditorUIDef.common.Notify_SceneNode_ArrayAttribute_Change, {
              extraData = extraData,
              key = "distance",
              value = self.distance
            })
          end
        end
      elseif key == "distance" then
        if oldValue == nil or oldValue <= 0 and self.runTime == 0 or self.speedX == 0 and self.speedY == 0 and self.speedZ == 0 then
          return
        end
        if value <= 0 then
          self.speedX = 0
          self.speedY = 0
          self.speedZ = 0
        else
          local n = value / oldValue
          self.speedX = self.speedX * n
          self.speedY = self.speedY * n
          self.speedZ = self.speedZ * n
        end
        if handler then
          handler:dispatcher(SceneEditorUIDef.common.Notify_SceneNode_ArrayAttribute_Change, {
            extraData = extraData,
            list = {
              {
                key = "speedX",
                value = self.speedX
              },
              {
                key = "speedY",
                value = self.speedY
              },
              {
                key = "speedZ",
                value = self.speedZ
              }
            }
          })
        end
      end
    end
  end
  
  function Action.Serialize(value)
    if type(value) ~= "table" then
      return
    end
    local data = {}
    data[1] = value.isEnable
    data[2] = value.isLoop
    data[3] = value.goBackType
    data[4] = value.actionType
    data[5] = value.speedX
    data[6] = value.speedY
    data[7] = value.speedZ
    data[8] = value.angleX
    data[9] = value.angleY
    data[10] = value.angleZ
    data[11] = value.runTime
    data[12] = value.distance
    data[13] = value.delayTime
    data[14] = value.endWaitTime
    data[15] = value.startMsg
    data[16] = value.stopMsg
    data[17] = value.beginType
    data[18] = value.displayName
    data[19] = value.relativeType
    data[20] = value.scale
    data[21] = value.scaleX
    data[22] = value.scaleY
    data[23] = value.scaleZ
    if value.paths then
      data[24] = MiniDef.Array.Serialize(value.paths)
    end
    data[25] = value.toFistTime
    return data
  end
  
  function Action.UnSerialize(value)
    if type(value) ~= "table" then
      return
    end
    local data = {}
    data.isEnable = value[1]
    data.isLoop = value[2]
    data.goBackType = value[3]
    data.actionType = value[4]
    data.speedX = value[5]
    data.speedY = value[6]
    data.speedZ = value[7]
    data.angleX = value[8]
    data.angleY = value[9]
    data.angleZ = value[10]
    data.runTime = value[11]
    data.distance = value[12]
    data.delayTime = value[13]
    data.endWaitTime = value[14]
    data.startMsg = value[15]
    data.stopMsg = value[16]
    data.beginType = value[17]
    data.displayName = value[18]
    data.relativeType = value[19]
    data.scale = value[20] or 1
    data.scaleX = value[21] or 1
    data.scaleY = value[22] or 1
    data.scaleZ = value[23] or 1
    data.toFistTime = value[25] or 1
    if type(data.goBackType) == "boolean" then
      if data.goBackType then
        data.goBackType = Action.GoBackType.GoBack
      else
        data.goBackType = Action.GoBackType.None
      end
    end
    Action.DealOldData(data)
    local action = MiniDef.Action(data)
    if value[24] then
      action.paths = MiniDef.Array.UnSerialize(value[24])
    end
    return action
  end
  
  function Action.DealOldData(data)
    if not data then
      return
    end
    if data.relativeType == nil then
      if data.actionType == Action.ActionType.Line then
        data.relativeType = Action.RelativeType.Local
      else
        data.relativeType = Action.RelativeType.World
      end
    end
    if type(data.isGoBack) == "boolean" and data.goBackType == nil then
      if data.isGoBack then
        data.goBackType = Action.GoBackType.GoBack
      else
        data.goBackType = Action.GoBackType.None
      end
      data.isGoBack = nil
    end
    if data.goBackType == nil then
      data.goBackType = Action.GoBackType.GoBack
    end
  end
  
  local PathPoint = ParamClass("PathPoint")
  MiniDef.PathPoint = PathPoint
  
  function PathPoint:Init(data)
    data = data or {}
    self.pos = Mini.Vec3(data.pos or {
      x = 300,
      y = 0,
      z = 0
    })
    self.time = data.time or 1
    self.displayName = data.displayName or UGCTools.GetS(300647) .. "1"
  end
  
  function PathPoint:ToTable()
    local data = {}
    data.pos = self.pos:ToTable()
    data.time = self.time
    data.displayName = self.displayName
    return data
  end
  
  function PathPoint.Serialize(value)
    if type(value) ~= "table" then
      return
    end
    local data = {}
    data[1] = value.time
    data[2] = MiniDef.Vec3.Serialize(value.pos)
    data[3] = value.displayName
    return data
  end
  
  function PathPoint.UnSerialize(value)
    if type(value) ~= "table" then
      return
    end
    local point = MiniDef.PathPoint()
    point.time = value[1]
    point.pos = MiniDef.Vec3.UnSerialize(value[2])
    point.displayName = value[3]
    return point
  end
  
  return MiniDef
end

Mini = CreateParamsDef()
local ParamTypeEnum = {
  [Mini.Vec2.__className_] = ScriptParamType.Vec2,
  [Mini.Vec3.__className_] = ScriptParamType.Vec3,
  [Mini.Color.__className_] = ScriptParamType.Color,
  [Mini.Array.__className_] = ScriptParamType.Array,
  [Mini.Enum.__className_] = ScriptParamType.Enum,
  [Mini.String.__className_] = ScriptParamType.String,
  [Mini.Bool.__className_] = ScriptParamType.Bool,
  [Mini.Number.__className_] = ScriptParamType.Number,
  [Mini.GroupView.__className_] = ScriptParamType.GroupView,
  [Mini.CheckList.__className_] = ScriptParamType.CheckList,
  [Mini.Area.__className_] = ScriptParamType.Area,
  [Mini.Model.__className_] = ScriptParamType.Model,
  [Mini.Material.__className_] = ScriptParamType.Material,
  [Mini.CustomMsg.__className_] = ScriptParamType.CustomMsg,
  [Mini.Action.__className_] = ScriptParamType.Action,
  [Mini.PathPoint.__className_] = ScriptParamType.PathPoint
}
local ParamTypeObj = {
  [ScriptParamType.Vec2] = Mini.Vec2,
  [ScriptParamType.Vec3] = Mini.Vec3,
  [ScriptParamType.Color] = Mini.Color,
  [ScriptParamType.Array] = Mini.Array,
  [ScriptParamType.Enum] = Mini.Enum,
  [ScriptParamType.String] = Mini.String,
  [ScriptParamType.Bool] = Mini.Bool,
  [ScriptParamType.Number] = Mini.Number,
  [ScriptParamType.GroupView] = Mini.GroupView,
  [ScriptParamType.CheckList] = Mini.CheckList,
  [ScriptParamType.Area] = Mini.Area,
  [ScriptParamType.Model] = Mini.Model,
  [ScriptParamType.Material] = Mini.Material,
  [ScriptParamType.CustomMsg] = Mini.CustomMsg,
  [ScriptParamType.Action] = Mini.Action,
  [ScriptParamType.PathPoint] = Mini.PathPoint
}
ParamHelper = {}

function ParamHelper.ParamTypeToEnum(param)
  if type(param) ~= "table" or not param.__className_ then
    return
  end
  return ParamTypeEnum[param.__className_]
end

function ParamHelper.ParamEnumToType(paramEnum)
  if paramEnum then
    return ParamTypeObj[paramEnum]
  end
end

function ParamHelper.IsValueOfType(valueType, value, enumDef)
  if valueType == nil or value == nil then
    return false
  end
  local paramType = ParamHelper.ParamEnumToType(valueType)
  if paramType then
    if valueType == ScriptParamType.String then
      return type(value) == "string"
    elseif valueType == ScriptParamType.Number then
      return type(value) == "number"
    elseif valueType == ScriptParamType.Bool then
      return type(value) == "boolean"
    elseif valueType == ScriptParamType.Enum then
      if enumDef then
        return enumDef:IsValue(value)
      end
    else
      if paramType.IsValueOfType then
        return paramType:IsValueOfType(value)
      end
      if type(value) == "table" then
        if rawget(value, "__className_") == nil then
          return paramType.__className_ == value.__className_
        else
          return false
        end
      end
    end
  end
  return false
end
