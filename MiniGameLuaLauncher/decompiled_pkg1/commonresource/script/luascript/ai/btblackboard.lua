if not BTClass then
  assert(false)
  return
end
local BTBlackboardClass = BTClass:Class("BTBlackboard")

function BTBlackboardClass:constructor(btreeid, defid, cfg, bbname, blackboard)
  self.btreeid = btreeid
  self.bbname = bbname
  self.this = blackboard
  self.timerkeys = {}
  self.keyname = {}
  self:LoadData(cfg, defid)
end

function BTBlackboardClass:destructor()
  local this = self.this
  for _, key in ipairs(self.timerkeys) do
    self:DeletTimer(key)
  end
  if self.keyname and next(self.keyname) ~= nil then
    for k, v in pairs(self.keyname) do
      local ok, luadata = this:GetDataLua(k, nil)
      if luadata then
        local valtype = luadata:GetType()
        if valtype == BTLuaDataType_Area then
          local ok, oldvalue = BTDataDecodeLuaData(luadata)
          if oldvalue and oldvalue.areaid > 0 then
            self:Decrement(SSClassVar.VARTYPE.AREAINS, oldvalue.areaid)
          end
        elseif valtype == BTLuaDataType_ArrayArea then
          local arr = self:GetData(k)
          if arr then
            for i = 1, #arr do
              if arr[i].areaid and arr[i].areaid > 0 then
                self:Decrement(SSClassVar.VARTYPE.AREAINS, arr[i].areaid)
              end
            end
          end
        end
      end
    end
  end
  self.btreeid = nil
  self.bbname = nil
  self.this = nil
  self.timerkeys = {}
  self.keyname = {}
end

function BTBlackboardClass:LoadData(cfg, defid)
  if type(cfg) ~= "table" then
    return false
  end
  local bbinfo = BehaviorTree_GetTempBB(defid)
  if bbinfo then
    self.this:AIEditInitByBTBlackboard(bbinfo.bb)
    self.keyname = bbinfo.keyname
    self.timerkeys = bbinfo.timerkeys
    for _, key in ipairs(self.timerkeys) do
      local ok, luadata = self.this:GetDataLua(key, nil)
      if ok and luadata then
        local ss_miniTimer = BTService:GetSSObj("MiniTimer")
        local ret, timerid
        ret, timerid = ss_miniTimer:createTimer(name)
        if ret ~= ErrorCode.OK then
          timerid = 0
        end
        luadata:SetValue_Timer(timerid)
      end
    end
  else
    for _, cell in ipairs(cfg) do
      local key = cell.key
      local bbtype = cell.type
      local value = cell.value
      local name = cell.name
      if type(key) == "string" and type(bbtype) == "number" then
        local ret = self:CreateData(key, bbtype, value, name)
        if not ret then
          print("BT ERROR : blackboard load failed! key=" .. tostring(key) .. ", type=" .. tostring(bbtype))
        elseif value then
          self:SetData(key, value)
        end
        if bbtype == BTLuaDataType_Timer then
          table.insert(self.timerkeys, key)
        end
        self.keyname[key] = name
      end
    end
    if defid then
      local bbinf = {}
      local tempbb = BTCreator:CreateTempBlackboard()
      tempbb:AIEditInitByBTBlackboard(self.this)
      bbinf.bb = tempbb
      bbinf.keyname = self.keyname[key]
      bbinf.timerkeys = self.timerkeys
      BehaviorTree_AddTempBB(defid, bbinf)
    end
  end
  return true
end

function BTBlackboardClass:CreateData(key, valtype, value, name)
  local this = self.this
  if not this or not this.CreateData then
    return false
  end
  local luadata = this:GetTempLuaData()
  if not luadata then
    return false
  end
  local ok = BTDataEncodeLuaData(luadata, valtype, value, true, name)
  ok = ok and this:CreateData(key, luadata)
  if not ok then
    print("BT ERROR! blackboard create bb data failed! key=" .. tostring(key) .. ", valtype=" .. tostring(valtype) .. ", value=", value)
  end
  return ok
end

function BTBlackboardClass:DestroyData(key)
  local this = self.this
  if this and this.DestroyData then
    self:DeletTimer(key)
    return this:DestroyData(key)
  end
  return false
end

function BTBlackboardClass:DeletTimer(key)
  local this = self.this
  if this then
    local ok, luadata = this:GetDataLua(key, nil)
    if ok and luadata then
      local valtype = luadata:GetType()
      if valtype == BTLuaDataType_Timer then
        local timer = luadata:GetValue_Timer()
        local timerid = timer._timerid
        local ss_miniTimer = BTService:GetSSObj("MiniTimer")
        ss_miniTimer:deleteTimer(timerid)
      end
    end
  end
end

function BTBlackboardClass:GetName(key)
  return self.keyname[key]
end

function BTBlackboardClass:GetGroupRandomValue(key)
  local this = self.this
  if not this then
    return nil
  end
  local ok, luadata = this:GetDataLua(key, nil)
  if not ok then
    return nil
  end
  if not luadata then
    print("BT ERROR! blackboard get GetGroupRandomValue failed! -1- key=" .. tostring(key))
    return nil
  end
  local lenth = self:GetGroupDataSize(luadata)
  if lenth <= 0 then
    return nil
  end
  local rand = tostring(os.time()):reverse():sub(1, 7)
  math.randomseed(rand)
  local index = math.random(1, lenth)
  return self:GetGroupDataByIndex(key, index)
end

function BTBlackboardClass:GetGroupDataByIndex(key, index)
  local this = self.this
  if not this then
    return nil
  end
  local ok, luadata = this:GetDataLua(key, nil)
  if not ok then
    return nil
  end
  if not luadata then
    print("BT ERROR! blackboard get GetGroupRandomValue failed! -1- key=" .. tostring(key))
    return nil
  end
  return self:GetGroupData(luadata, index)
end

function BTBlackboardClass:SetData(key, value)
  local this = self.this
  if not this then
    return false
  end
  local ok, luadata = this:GetDataLua(key, nil)
  if not ok then
    return false
  end
  if not luadata then
    print("BT ERROR! blackboard set bb data failed! -1- key=" .. tostring(key) .. ", value=", value)
    return false
  end
  local valtype = luadata:GetType()
  ok = BTDataEncodeLuaData(luadata, valtype, value)
  if not ok then
    print("BT ERROR! blackboard set bb data failed! -2- key=" .. tostring(key) .. ", valtype=" .. tostring(valtype) .. ", value=", value)
    return false
  end
  ok = this:SetDataLua(key, luadata)
  if not ok then
    print("BT ERROR! blackboard set bb data failed! -3- key=" .. tostring(key) .. ", valtype=" .. tostring(valtype) .. ", value=", value)
    return false
  end
  return ok
end

function BTBlackboardClass:SetGroupDataByIndex(key, index, value)
  local this = self.this
  if not this then
    return false
  end
  local ok, luadata = this:GetDataLua(key, nil)
  if not ok then
    return false
  end
  if not luadata then
    print("BT ERROR! blackboard set bb SetGroupDataByIndex failed! -1- key=" .. tostring(key) .. ",index = ", index, ", value=", value)
    return false
  end
  ok = self:SetGroupData(luadata, index, value)
  if not ok then
    print("BT ERROR! blackboard set bb SetGroupDataByIndex failed! -1- key=" .. tostring(key) .. ",index = ", index, ", value=", value)
    return false
  end
  ok = this:SetDataLua(key, luadata)
  if not ok then
    print("BT ERROR! blackboard set bb SetGroupDataByIndex failed! -1- key=" .. tostring(key) .. ",index = ", index, ", value=", value)
    return false
  end
  return ok
end

function BTBlackboardClass:SetGroupData(luadata, index, value)
  local valtype = luadata:GetType()
  if valtype == BTLuaDataType_ArrayNumber then
    local arr = luadata:GetValue_ArrNumber()
    local size = arr._size
    if index > size then
      luadata:SetValue_ArrayNumber(index)
    end
    if type(value) == "number" then
      return luadata:SetValue_ArrayNumber_ByIndex(index - 1, value)
    end
  elseif valtype == BTLuaDataType_ArrayItem then
    local arr = luadata:GetValue_ArrItem()
    local size = arr._size
    if index > size then
      luadata:SetValue_ArrayItem(index)
    end
    if type(value) == "table" and value.itemid and value.num then
      local isgroup = false
      if value.isgroup ~= nil then
        isgroup = value.isgroup
      end
      return luadata:SetValue_ArrayItem_ByIndex(index - 1, value.itemid, value.num, isgroup)
    end
  elseif valtype == BTLuaDataType_ArrayObject then
    local arr = luadata:GetValue_ArrObject()
    local size = arr._size
    if index > size then
      luadata:SetValue_ArrayObject(index)
    end
    if type(value) == "table" and value.objid then
      return luadata:SetValue_ArrayObject_ByIndex(index - 1, value.objid)
    elseif type(value) == "table" and value.actor then
      return luadata:SetValue_ArrayObject_ByIndex(index - 1, value.actor)
    elseif type(value) == "number" then
      return luadata:SetValue_ArrayObject_ByIndex(index - 1, value)
    end
  elseif valtype == BTLuaDataType_ArrayString then
    if luadata.Get_ArrStringSize then
      local size = luadata:Get_ArrStringSize()
      if index > size then
        luadata:SetValue_ArrayString(index)
      end
    else
      local arr = luadata:GetValue_ArrString()
      local size = arr._size
      if index > size then
        luadata:SetValue_ArrayString(index)
      end
    end
    if type(value) == "string" and string.len(value) < 256 then
      return luadata:SetValue_ArrayString_ByIndex(index - 1, value)
    end
  elseif valtype == BTLuaDataType_ArrayBool then
    local arr = luadata:GetValue_ArrayBool()
    local size = arr._size
    if index > size then
      luadata:SetValue_ArrayBool(index)
    end
    if type(value) == "bool" then
      return luadata:SetValue_ArrayBool_ByIndex(index - 1, value)
    end
  elseif valtype == BTLuaDataType_ArrayPlayer then
    local arr = luadata:GetValue_ArrPlayer()
    local size = arr._size
    if index > size then
      luadata:SetValue_ArrayPlayer(index)
    end
    if type(value) == "table" and value.uin then
      return luadata:SetValue_ArrayPlayer_ByIndex(index - 1, value.uin)
    elseif type(value) == "number" then
      return luadata:SetValue_ArrayPlayer_ByIndex(index - 1, value)
    end
  elseif valtype == BTLuaDataType_ArrayVector3 then
    local arr = luadata:GetValue_ArrVecror3()
    local size = arr._size
    if index > size then
      luadata:SetValue_ArrayVector3(index)
    end
    if type(value) == "table" and value.x and value.y and value.z then
      local x, y, z = tonumber(value.x) or 0, tonumber(value.y) or 0, tonumber(value.z) or 0
      return luadata:SetValue_ArrayVector3_ByIndex(index - 1, x, y, z)
    end
  elseif valtype == BTLuaDataType_ArrayArea then
    local arr = luadata:GetValue_ArrayArea()
    local size = arr._size
    if index > size then
      luadata:SetValue_ArrayArea(index)
    end
    if type(value) == "table" and value.areaid then
      return luadata:SetValue_ArrayArea_ByIndex(index - 1, value.areaid)
    elseif type(value) == "number" then
      return luadata:SetValue_ArrayArea_ByIndex(index - 1, value)
    end
  elseif valtype == BTLuaDataType_ArrayActorType then
    local arr = luadata:GetValue_ArrayType()
    local size = arr._size
    if index > size then
      luadata:SetValue_ArrayActorType(index)
    end
    if type(value) == "table" and value.actorid then
      return luadata:SetValue_ArrayType_ByIndex(index - 1, value.value.actorid)
    elseif type(value) == "number" then
      return luadata:SetValue_ArrayType_ByIndex(index - 1, value)
    end
  elseif valtype == BTLuaDataType_ArrayBlockType then
    local arr = luadata:GetValue_ArrayType()
    local size = arr._size
    if index > size then
      luadata:SetValue_ArrayBlockType(index)
    end
    if type(value) == "table" and value.blockid then
      return luadata:SetValue_ArrayType_ByIndex(index - 1, value.blockid)
    elseif type(value) == "number" then
      return luadata:SetValue_ArrayType_ByIndex(index - 1, value)
    end
  elseif valtype == BTLuaDataType_ArrayItemType then
    local arr = luadata:GetValue_ArrayType()
    local size = arr._size
    if index > size then
      luadata:SetValue_ArrayItemType(index)
    end
    if type(value) == "table" and value.itemid then
      return luadata:SetValue_ArrayType_ByIndex(index - 1, value.itemid)
    elseif type(value) == "number" then
      return luadata:SetValue_ArrayType_ByIndex(index - 1, value)
    end
  elseif valtype == BTLuaDataType_ArrayEffectType then
    local arr = luadata:GetValue_ArrayType()
    local size = arr._size
    if index > size then
      luadata:SetValue_ArrayEffectType(index)
    end
    if type(value) == "table" and value.effectid then
      return luadata:SetValue_ArrayType_ByIndex(index - 1, value.itemid)
    elseif type(value) == "number" then
      return luadata:SetValue_ArrayType_ByIndex(index - 1, value)
    end
  elseif valtype == BTLuaDataType_ArrayTimer then
    local arr = luadata:GetValue_ArrayTimer()
    local size = arr._size
    if index > size then
      luadata:SetValue_ArrayTimer(index)
    end
    if type(value) == "table" and value.timerid then
      return luadata:SetValue_ArrayTimer_ByIndex(index - 1, value.timerid)
    elseif type(value) == "number" then
      return luadata:SetValue_ArrayTimer_ByIndex(index - 1, value)
    end
  end
  return false
end

function BTBlackboardClass:GetGroupDataSize(luadata)
  local valtype = luadata:GetType()
  local size = 0
  if valtype == BTLuaDataType_ArrayNumber then
    local arr = luadata:GetValue_ArrNumber()
    if arr then
      size = arr._size
    end
  elseif valtype == BTLuaDataType_ArrayItem then
    local arr = luadata:GetValue_ArrItem()
    if arr then
      size = arr._size
    end
  elseif valtype == BTLuaDataType_ArrayObject then
    local arr = luadata:GetValue_ArrObject()
    if arr then
      size = arr._size
    end
  elseif valtype == BTLuaDataType_ArrayString then
    if luadata.Get_ArrStringSize then
      size = luadata:Get_ArrStringSize()
    else
      local arr = luadata:GetValue_ArrString()
      if arr then
        size = arr._size
      end
    end
  elseif valtype == BTLuaDataType_ArrayBool then
    local arr = luadata:GetValue_ArrayBool()
    if arr then
      size = arr._size
    end
  elseif valtype == BTLuaDataType_ArrayPlayer then
    local arr = luadata:GetValue_ArrPlayer()
    if arr then
      size = arr._size
    end
  elseif valtype == BTLuaDataType_ArrayVector3 then
    local arr = luadata:GetValue_ArrVecror3()
    if arr then
      size = arr._size
    end
  elseif valtype == BTLuaDataType_ArrayArea then
    local arr = luadata:GetValue_ArrayArea()
    if arr then
      size = arr._size
    end
  elseif valtype == BTLuaDataType_ArrayActorType then
    local arr = luadata:GetValue_ArrayType()
    if arr then
      size = arr._size
    end
  elseif valtype == BTLuaDataType_ArrayBlockType then
    local arr = luadata:GetValue_ArrayType()
    if arr then
      size = arr._size
    end
  elseif valtype == BTLuaDataType_ArrayItemType then
    local arr = luadata:GetValue_ArrayType()
    if arr then
      size = arr._size
    end
  elseif valtype == BTLuaDataType_ArrayEffectType then
    local arr = luadata:GetValue_ArrayType()
    if arr then
      size = arr._size
    end
  elseif valtype == BTLuaDataType_ArrayTimer then
    local arr = luadata:GetValue_ArrayTimer()
    if arr then
      size = arr._size
    end
  end
  return size
end

function BTBlackboardClass:GetGroupData(luadata, index)
  local valtype = luadata:GetType()
  local size = 0
  if valtype == BTLuaDataType_ArrayNumber then
    local arr = luadata:GetValue_ArrNumber()
    if arr then
      local size = arr._size
      if size > index - 1 then
        return arr._arr[index - 1] or 0
      end
    end
  elseif valtype == BTLuaDataType_ArrayItem then
    local arr = luadata:GetValue_ArrItem()
    if arr then
      size = arr._size
      if size > index - 1 then
        local iteminfo = arr._arr[index - 1]
        local itemid = iteminfo and iteminfo._itemid or 0
        local num = iteminfo and iteminfo._num or 1
        local isgroup = iteminfo and iteminfo._isgroup and true or false
        local result = {
          itemid = itemid,
          num = num,
          isgroup = isgroup
        }
        return result
      end
    end
  elseif valtype == BTLuaDataType_ArrayObject then
    local arr = luadata:GetValue_ArrObject()
    if arr then
      size = arr._size
      if size > index - 1 then
        local objinfo = arr._arr[index - 1]
        local objid = objinfo and objinfo._objid or 0
        local result = {objid = objid}
        return result
      end
    end
  elseif valtype == BTLuaDataType_ArrayString then
    if luadata.Get_ArrStringSize then
      local size = luadata:Get_ArrStringSize()
      if size > index - 1 then
        local result = luadata:Get_ArrStringByIndex(index - 1)
        result = result or ""
        return result
      end
    else
      local arr = luadata:GetValue_ArrString()
      if arr then
        size = arr._size
        if size > index - 1 then
          local result
          if arr._arr[index - 1] then
            if arr._arr[index - 1]._str then
              result = arr._arr[index - 1]._str
            else
              result = arr._arr[index - 1]
            end
          else
            result = ""
          end
          return result
        end
      end
    end
  elseif valtype == BTLuaDataType_ArrayBool then
    local arr = luadata:GetValue_ArrayBool()
    if arr then
      size = arr._size
      if size > index - 1 then
        local result = arr._arr[index - 1]
        return result
      end
    end
  elseif valtype == BTLuaDataType_ArrayPlayer then
    local arr = luadata:GetValue_ArrPlayer()
    if arr then
      size = arr._size
      if size > index - 1 then
        local playerinfo = arr._arr[index - 1]
        local result = {
          uin = playerinfo._uin or 0
        }
        return result
      end
    end
  elseif valtype == BTLuaDataType_ArrayVector3 then
    local arr = luadata:GetValue_ArrVecror3()
    if arr then
      size = arr._size
      if size > index - 1 then
        local vectorinfo = arr._arr[index - 1]
        local result = {
          x = vectorinfo._x or 0,
          y = vectorinfo._y or 0,
          z = vectorinfo._z or 0
        }
        return result
      end
    end
  elseif valtype == BTLuaDataType_ArrayArea then
    local arr = luadata:GetValue_ArrayArea()
    if arr then
      size = arr._size
      if size > index - 1 then
        local areainfo = arr._arr[index - 1]
        local result = {
          areaid = areainfo._areaid or 0
        }
        return result
      end
    end
  elseif valtype == BTLuaDataType_ArrayActorType then
    local arr = luadata:GetValue_ArrayType()
    if arr then
      size = arr._size
      if size > index - 1 then
        local actorinfo = arr._arr[index - 1]
        local result = {
          actorid = actorinfo._type or 0
        }
        return result
      end
    end
  elseif valtype == BTLuaDataType_ArrayBlockType then
    local arr = luadata:GetValue_ArrayType()
    if arr then
      size = arr._size
      if size > index - 1 then
        local blockinfo = arr._arr[index - 1]
        local result = {
          blockid = blockinfo._type or 0
        }
        return result
      end
    end
  elseif valtype == BTLuaDataType_ArrayItemType then
    local arr = luadata:GetValue_ArrayType()
    if arr then
      size = arr._size
      if size > index - 1 then
        local iteminfo = arr._arr[index - 1]
        local result = {
          itemid = iteminfo._type or 0
        }
        return result
      end
    end
  elseif valtype == BTLuaDataType_ArrayEffectType then
    local arr = luadata:GetValue_ArrayType()
    if arr then
      size = arr._size
      if size > index - 1 then
        local effectinfo = arr._arr[index - 1]
        local result = {
          effectid = effectinfo._type or 0
        }
        return result
      end
    end
  elseif valtype == BTLuaDataType_ArrayTimer then
    local arr = luadata:GetValue_ArrayTimer()
    if arr then
      size = arr._size
      if size > index - 1 then
        local timerinfo = arr._arr[index - 1]
        local result = {
          timerid = timerinfo._timerid or 0
        }
        return result
      end
    end
  end
  return nil
end

function BTBlackboardClass:GetData(key)
  local this = self.this
  if not this then
    return nil
  end
  local ok, luadata = this:GetDataLua(key, nil)
  if not ok then
    return nil
  end
  if not luadata then
    print("BT ERROR! blackboard get bb data failed! -1- key=" .. tostring(key))
    return nil
  end
  local ok, data = BTDataDecodeLuaData(luadata)
  if not ok then
    print("BT ERROR! blackboard get bb data failed! -2- key=" .. tostring(key) .. ", valtype=" .. tostring(luadata:GetType()))
    return nil
  end
  return data
end

function BTBlackboardClass:GetSize()
  local this = self.this
  if not this then
    return 0
  end
  return this:DataSize()
end

function BTBlackboardClass:GetDataByIndex(index)
  local this = self.this
  if not this then
    return nil
  end
  local ok, luadata = this:GetDataLuaByIndex(index, nil)
  if not ok then
    return nil
  end
  if not luadata then
    print("BT ERROR! blackboard get bb data failed! -1- key=" .. tostring(index))
    return nil
  end
  local ok, data = BTDataDecodeLuaData(luadata)
  if not ok then
    print("BT ERROR! blackboard get bb data failed! -2- key=" .. tostring(index) .. ", valtype=" .. tostring(luadata:GetType()))
    return nil
  end
  return data
end
