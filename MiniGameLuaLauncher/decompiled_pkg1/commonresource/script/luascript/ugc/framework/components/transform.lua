local Transform = ComponentClass("Transform")
Transform.displayName = "\229\159\186\231\161\128"
SexEnum = Mini.Enum({MAN = "\231\148\183", WOMAN = "\229\165\179"})
Transform.propertys = {
  position = {
    type = Mini.Vec3,
    default = Mini.Vec3(0, 0, 0),
    displayName = UGCTools.GetS(14523),
    minValue = {
      x = -(math.pow(2, 31) - 1),
      y = 0,
      z = -(math.pow(2, 31) - 1)
    },
    maxValue = {
      x = math.pow(2, 31) - 1,
      y = math.pow(2, 31) - 1,
      z = math.pow(2, 31) - 1
    },
    style = ComponentUIStyle.Vector3Input,
    format = "%.0f",
    isNotSave = true,
    stride = 1,
    Get = function(self)
      return self:GetPosition()
    end,
    Set = function(self, value)
      if type(value) == "table" or type(value) == "userdata" then
        self:SetPosition(value.x, value.y, value.z)
      end
    end,
    sort = 1
  },
  scale = {
    type = Mini.Vec3,
    default = Mini.Vec3(1, 1, 1),
    displayName = UGCTools.GetS(25008),
    style = ComponentUIStyle.Vector3Input,
    format = "%.2f",
    minValue = {
      x = 0.1,
      y = 0.1,
      z = 0.1
    },
    maxValue = {
      x = 999,
      y = 999,
      z = 999
    },
    stride = 0.1,
    isNotSave = true,
    Get = function(self)
      return self:GetScale()
    end,
    Set = function(self, value)
      if type(value) == "table" or type(value) == "userdata" then
        self:SetScale(value.x, value.y, value.z)
      end
    end,
    sort = 3
  },
  rotation = {
    type = Mini.Vec3,
    default = Mini.Vec3(0, 0, 0),
    displayName = UGCTools.GetS(307009),
    isNotSave = true,
    style = ComponentUIStyle.Vector3Input,
    format = "%.0f",
    stride = 1,
    Get = function(self)
      return self:GetRotationEuler()
    end,
    Set = function(self, value)
      if type(value) == "table" or type(value) == "userdata" then
        self:SetRotationEuler(value.x, value.y, value.z)
      end
    end,
    sort = 2
  },
  scaleSwitch = {
    type = Mini.Bool,
    default = false,
    displayName = UGCTools.GetS(120015),
    sort = 4
  }
}

function Transform:OnStart()
end

function Transform:GetPosition()
  if self.gameObject then
    return self.gameObject:GetPosition()
  end
end

function Transform:SetPosition(x, y, z)
  if self.gameObject then
    self.gameObject:SetPosition(x, y, z)
  end
end

function Transform:GetWorldPosition()
  if self.gameObject then
    return self.gameObject:GetWorldPosition()
  end
end

function Transform:SetWorldPosition(x, y, z)
  if self.gameObject then
    self.gameObject:SetWorldPosition(x, y, z)
  end
end

function Transform:SetScale(x, y, z)
  if self.gameObject then
    self.gameObject:SetScale(x, y, z)
  end
end

function Transform:GetScale()
  if self.gameObject then
    return self.gameObject:GetScale()
  end
end

function Transform:GetRotationEuler()
  if self.gameObject then
    return self.gameObject:GetRotationEuler()
  end
end

function Transform:SetRotationEuler(x, y, z)
  if self.gameObject then
    self.gameObject:SetRotationEuler(x, y, z)
  end
end

function Transform:SetWorldRotationEuler(x, y, z)
  if self.gameObject then
    self.gameObject:SetWorldRotationEuler(x, y, z)
  end
end

function Transform:GetRotation()
  if self.gameObject then
    return self.gameObject:GetLocalRotationEuler()
  end
end

function Transform:SetRotation(x, y, z, w)
  if self.gameObject then
    self.gameObject:SetRotation(x, y, z, w)
  end
end
