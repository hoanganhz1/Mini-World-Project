function UGCModeGame_Enter()
  print("call UGC UGCModeGame_Enter=============")
  
  SurviveGame_Enter()
  if not UGCModeMgr or UGCModeMgr:IsEditing() then
  end
  GetInst("UGCCommon"):EnterUGCWorld()
end

function SceneEditorGameTestProject()
  print("SceneEditorGameTestProject:")
  local worldid = CurWorld:getOWID()
  GetInst("SceneEditorProjectManager"):EnterWorld(worldid)
  local TempProject = GetInst("SceneEditorProjectManager"):CreateProject(SceneEditorProjectLibType.Scene)
  TempProject:SetName("TestProject")
  GetInst("SceneEditorProjectManager"):SaveProject(TempProject)
  local TempProject1 = GetInst("SceneEditorProjectManager"):GetProjectById(SceneEditorProjectLibType.Scene, TempProject:GetId())
  local Name = TempProject1:GetName()
  print("SceneEditorGame_Enter_Name = ", Name)
  local Node1 = TempProject1:CreateEmptyNode()
  Node1:SetName("Node1")
  local Node1_1 = TempProject1:CreateEmptyNode(Node1, ENTENUM.OBJECT_TYPE.BLOCKS)
  Node1_1:SetName("Node1_1")
  local Node1_2 = TempProject1:CreateEmptyNode(Node1)
  Node1_2:SetName("Node1_2")
  GetInst("SceneEditorProjectManager"):SaveProject(TempProject1)
  local xxx = 1
end

function SceneEditorOpenWorldProject()
  local worldid = CurWorld:getOWID()
  GetInst("SceneEditorProjectManager"):EnterWorld(worldid)
  local curProject
  local curNum = GetInst("SceneEditorProjectManager"):GetProjectCount(SceneEditorProjectLibType.Scene)
  if curNum <= 0 then
    curProject = GetInst("SceneEditorProjectManager"):CreateProject(SceneEditorProjectLibType.Scene)
    curProject:SetName("newProject")
  else
    curProject = GetInst("SceneEditorProjectManager"):GetProjectByIndex(SceneEditorProjectLibType.Scene, 1)
  end
  print("SceneEditorOpenWorldProject project:", curProject:GetId())
  GetInst("SceneEditorProjectManager"):OpenProject(SceneEditorProjectLibType.Scene, curProject:GetId())
  return curProject
end

function UGCModeGame_Quit()
  if IsUGCEditMode() and GetNewGameReportHitABtest() == false then
    reportGameExitNativeCall()
  end
  print("call SceneEditorGame_Quit=============")
  SurviveGame_Quit()
  SceneEditorUIInterface:RemoveNode()
  GetInst("SceneEditorProjectManager"):LeaveWorld()
  local AILibDBManager = GetInst("AILibDBManager")
  if AILibDBManager then
    AILibDBManager:ResetIndex()
  end
end

function IsUGCEditMode()
  if ClientGameMgr:getCurGame() and ClientGameMgr:getCurGame():getName() == "UGCModeGame" then
    return true
  end
  return false
end

function IsUGCEditing()
  if UGCModeMgr and UGCModeMgr:IsEditing() then
    return true
  end
  return false
end

function IsUGCEditingHighMode()
  if UGCModeMgr and UGCModeMgr:IsEditing() and ClientGameMgr:getCurGame() and ClientGameMgr:getCurGame().GetGameType and ClientGameMgr:getCurGame():GetGameType() == UGCGAMETYPE_HIGH then
    return true
  end
  return false
end

function IsUGCRunning()
  if UGCModeMgr and UGCModeMgr:IsRunning() then
    return true
  end
  return false
end
