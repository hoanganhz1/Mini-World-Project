local VisualCodeCanvasListModel = Class("VisualCodeCanvasListModel", ClassList.UIBaseModel)

function VisualCodeCanvasListModel:Create(param)
  return ClassList.VisualCodeCanvasListModel.new(param)
end

function VisualCodeCanvasListModel:Init(param)
  self.super:Init(param)
  self.data.actorId = param.id or "testActorId"
  self.data._isInitData = false
  self.data.ids = {}
  self.data.listNum = 0
  self.data.curWorkSpaceId = 0
end

function VisualCodeCanvasListModel:InitActorData()
  if not self.data._isInitData then
    self.data._isInitData = true
    self.data.curActor = GetInst("VisualCodeUIHelper"):GetVCActor()
    self.data.actorId = self.data.curActor:GetId()
  end
end

function VisualCodeCanvasListModel:LoadActorWorkSpaces()
  self:InitActorData()
  local vcActor = self.data.curActor
  local num = vcActor:GetWorkspaceCount()
  local workSpaceList = {}
  for i = 1, num do
    local tmpWorkSpace = vcActor:GetWorkspaceByIndex(i)
    if not vcActor:IsInDeletedWorkspaceIds(tmpWorkSpace.id) then
      table.insert(workSpaceList, tmpWorkSpace)
    end
  end
  table.sort(workSpaceList, function(a, b)
    return a.modifyTime > b.modifyTime
  end)
  local workSpaceIds = {}
  for index, value in ipairs(workSpaceList) do
    table.insert(workSpaceIds, value.id)
  end
  table.insert(workSpaceIds, 1, 0)
  self.data.listNum = #workSpaceIds + 1
  self.data.ids = workSpaceIds
  self.data.curWorkSpaceId = vcActor.curWorkspaceId
end

function VisualCodeCanvasListModel:GetWorkSpaceInfo(id)
  if not self.data.curActor then
    return 0
  end
  return self.data.curActor:GetWorkspaceById(id)
end

function VisualCodeCanvasListModel:CreateWorkSpaceAndChoose()
  local actor = self.data.curActor
  local workSpace = actor:CreateWorkspace()
  if workSpace then
    local ok = actor:SelectWorkspace(workSpace.id)
    local name = GetInst("VisualCodeUIHelper"):GetNewWorkSpaceName()
    if name then
      actor:SetWorkspaceName(workSpace.id, name)
    end
    GetInst("VCWorkSpaceMgr"):SaveMainWorkspace()
    actor:Save()
    if not ok then
      print("SelectWorkspace not ok!")
    end
    GetInst("UGCCommon"):UGCStandReportEvent("5011", "MINI_CODEGROUP_GROUPOPERATION", "AddGroup", "click", {standby1 = "create"})
    print("VisualCodeCanvasListModel CreateWorkSpaceAndChoose: " .. workSpace.id)
  else
    print("CreateWorkspace not ok!")
  end
end

function VisualCodeCanvasListModel:ChooseActorWorkSpace(workSpaceId)
  local actor = self.data.curActor
  if not actor:SelectWorkspace(workSpaceId) then
    print("ChooseActorWorkSpace not ok!" .. workSpaceId)
  else
    print("ChooseActorWorkSpace :" .. workSpaceId)
  end
end

function VisualCodeCanvasListModel:DeleteActorWorkSapce(workSpaceId)
  local actor = self.data.curActor
  if not actor:DeleteWorkspace(workSpaceId) then
    print("DeleteActorWorkSapce not ok!" .. workSpaceId)
  end
end
