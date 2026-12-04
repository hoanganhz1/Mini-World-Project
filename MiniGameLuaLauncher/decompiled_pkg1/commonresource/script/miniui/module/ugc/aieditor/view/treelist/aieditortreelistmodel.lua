local AIEditorTreeListModel = ClassEx("AIEditorTreeListModel")

function AIEditorTreeListModel:Create(param)
  return ClassList.AIEditorTreeListModel.new(param)
end

function AIEditorTreeListModel:Init(param)
  print("AIEditorTreeListModel:init")
  self.incomingParam = param.incomingParam or {}
  self._dataAdapter = GetInst("AIDataAdapter")
  self._data = {}
end

function AIEditorTreeListModel:getData(filterText)
  local ret = {}
  local aiProjectManager = GetInst("AIProjectManager")
  local helper = GetInst("AIEditorUIHelper")
  local curLib = helper:GetCurLib()
  local projects = GetInst("AIProjectManager"):GetLib(curLib) or {}
  for i = 1, #projects do
    local project = projects[i]
    if not filterText or string.find(project.Name, filterText) then
      table.insert(ret, self:ConverProject(project))
    end
  end
  self._data = ret
  return ret
end

function AIEditorTreeListModel:GetCurListData()
  return self._data
end

function AIEditorTreeListModel:ConverProject(project)
  local ret = {}
  local uuid = project:GetUUID()
  ret.uuid = uuid
  ret.name = project.Name
  ret.isSelected = GetInst("AIEditorUIHelper"):IsChooseTheProject(project)
  ret.actorList = GetInst("AILibDBManager"):GetProjectBindedActor(uuid)
  ret.bindtext = ""
  if #ret.actorList == 1 then
    local actorId = ret.actorList[1].actorid
    local def = ModEditorMgr:getMonsterDefById(actorId) or MonsterCsv:get(actorId)
    if def then
      ret.bindtext = def.Name
    end
    ret.color = {
      r = 141,
      g = 145,
      b = 158
    }
  elseif #ret.actorList > 1 then
    ret.bindtext = "\231\187\145\229\174\154\229\164\154\228\184\170\229\174\158\228\190\139"
    ret.color = {
      r = 51,
      g = 205,
      b = 255
    }
  else
    ret.bindtext = "\230\156\170\231\187\145\229\174\154\229\174\158\228\190\139"
    ret.color = {
      r = 233,
      g = 85,
      b = 59
    }
  end
  ret.bindNum = #ret.actorList
  return ret
end
