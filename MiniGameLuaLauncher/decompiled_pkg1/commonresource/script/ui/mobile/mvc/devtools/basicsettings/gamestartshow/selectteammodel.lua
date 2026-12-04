local SelectTeamModel = Class("SelectTeamModel", ClassList.UIBaseModel)

function SelectTeamModel:Create(param)
  return ClassList.SelectTeamModel.new(param)
end

function SelectTeamModel:Init(param)
  self.teamData = {}
end

function SelectTeamModel:GetTeamId(id)
  return self.teamData[id].teamId
end

function SelectTeamModel:GetTeamNum(id)
  return self.teamData[id].choiceNum
end

function SelectTeamModel:GetTeamData(id)
  return self.teamData[id]
end

function SelectTeamModel:AllTeamData()
  return self.teamData
end

function SelectTeamModel:InitTeamData()
  self.teamData = {}
  local teamMgr = WorldMgr:getBaseSettingManager()
  for index = 1, 6 do
    local enable = teamMgr:getTeamEnable(index)
    if enable then
      local data = {}
      data.teamId = index
      data.name = teamMgr:getTeamName(index)
      data.playerNum = teamMgr:getTeamPlayerNum(index)
      table.insert(self.teamData, data)
    end
  end
end
