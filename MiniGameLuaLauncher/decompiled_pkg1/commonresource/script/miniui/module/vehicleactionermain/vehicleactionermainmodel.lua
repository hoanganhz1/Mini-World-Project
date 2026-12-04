local vehicleActionerMainModel = Class("vehicleActionerMainModel", ClassList.UIBaseModel)

function vehicleActionerMainModel:Create(param)
  return ClassList.vehicleActionerMainModel.new(param)
end

function vehicleActionerMainModel:Init(param)
  self.super:Init(param)
  self.data.perRunTime = 5
  self.data.BanMap = {}
  self.data.CurRowBtnName = ""
  self.data.CurFrameRowBtnName = ""
end

function vehicleActionerMainModel:InitData(...)
  self.data.BanList = {}
  self.data.BanMap = {}
  self.data.LoopRunning = false
  self.data.perRunTime = 5
  self.data.ColumnNum = 8
  self.data.LineNum = 64
  self.data.DataStruct = {}
  self.data.CurUnitBtn = {
    x = 1,
    y = 1,
    id = 1010,
    value = 0
  }
  self.data.CurRowBtnName = ""
  self.data.CurFrameRowBtnName = ""
end

function vehicleActionerMainModel:UpdateData(jsonstr)
  local ActionerData = JSON:decode(jsonstr)
  if ActionerData and "table" == type(ActionerData) then
    self.data.LoopRunning = ActionerData.loopstate
    self.data.perRunTime = string.format("%.1f", tonumber(ActionerData.runtime))
    local banstr = ActionerData.bantable
    if banstr and banstr ~= "" then
      local banlist = split(banstr, ",")
      if 0 < #banlist then
        for i = 1, #banlist do
          if tonumber(banlist[i]) then
            local idx = tonumber(banlist[i]) + 1
            self:AddBanLine(idx)
          end
        end
      end
    end
    local idstr = ActionerData.idtable
    local actionstr = ActionerData.actiontable
    local posstr = ActionerData.postable
    if posstr and posstr ~= "" and idstr and idstr ~= "" and actionstr and actionstr ~= "" then
      local idlist = split(idstr, ",")
      local poslist = split(posstr, ",")
      local actionlist = split(actionstr, ",")
      for i = 1, #idlist do
        if tonumber(idlist[i]) then
          local Id = tonumber(idlist[i])
          local x = tonumber(poslist[i * 3 - 2])
          local y = tonumber(poslist[i * 3 - 1])
          local z = tonumber(poslist[i * 3])
          local part = {
            id = Id,
            x = x,
            y = y,
            z = z,
            val = {}
          }
          for j = 1, self.define.MAX_LINE_NUM do
            table.insert(part.val, 0)
          end
          table.insert(self.data.DataStruct, part)
        end
      end
      if actionlist == nil or #actionlist - 1 ~= self.define.MAX_LINE_NUM * (#idlist - 1) then
        print("idstr and actionstr error!")
        return
      else
        for i = 1, #actionlist do
          if tonumber(actionlist[i]) then
            local column, line = self:FindActionByIndex(i)
            self.data.DataStruct[column].val[line] = tonumber(actionlist[i])
          end
        end
      end
    end
  end
end

function vehicleActionerMainModel:AddBanLine(value)
  table.insert(self.data.BanList, value)
  self.data.BanMap[value] = self.define.BanState.Baned
end

function vehicleActionerMainModel:DeleteBanLine(value)
  for i = 1, #self.data.BanList do
    if self.data.BanList[i] == value then
      table.remove(self.data.BanList, i)
      break
    end
  end
  self.data.BanMap[value] = self.define.BanState.Active
end

function vehicleActionerMainModel:FindActionByIndex(index)
  local column
  local temp = math.floor(index / self.define.MAX_LINE_NUM)
  if index == temp * self.define.MAX_LINE_NUM then
    column = temp
  else
    column = temp + 1
  end
  local line = math.mod(index, self.define.MAX_LINE_NUM)
  if line == 0 then
    line = self.define.MAX_LINE_NUM
  end
  return column, line
end

function vehicleActionerMainModel:UpdateUnitBtnInfo(column, line, val)
  self.data.DataStruct[column].val[line] = val
  if column == self.data.CurUnitBtn.x and line == self.data.CurUnitBtn.y then
    self.data.CurUnitBtn.value = val
  end
end

function vehicleActionerMainModel:ResetData()
  self.data.BanList = {}
  self.data.BanMap = {}
  for i = self.define.DEFAULT_LINE_NUM + 1, self.define.MAX_LINE_NUM do
    table.insert(self.data.BanList, i)
    self.data.BanMap[i] = self.define.BanState.Baned
  end
  self.data.LoopRunning = false
  self.data.perRunTime = 5
  for i = 1, #self.data.DataStruct do
    for j = 1, self.define.MAX_LINE_NUM do
      self.data.DataStruct[i].val[j] = 0
    end
  end
end

return vehicleActionerMainModel
