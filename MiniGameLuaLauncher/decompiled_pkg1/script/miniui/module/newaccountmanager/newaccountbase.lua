local NewAccountBase = Class("NewAccountBase")

function NewAccountBase:Create(param)
  return ClassList.NewAccountBase.new(param)
end

function NewAccountBase:Init(param)
  self.param = param
  self.define = {}
  self.data = {}
  self.data.event = {}
end

function NewAccountBase:Log(key, value)
  print(self.className .. " " .. key, value)
end

function NewAccountBase:RegisterEvent(eventName, func)
  if self.data.event[eventName] == nil then
    self.data.event[eventName] = func
  end
end

function NewAccountBase:NotifyEvent(eventName, datas)
  local func = self.data.event[eventName]
  if func and type(func) == "function" then
    datas = datas or {}
    self:Log("NotifyEvent " .. eventName .. " = ", datas)
    func(self, eventName, datas)
  end
end
