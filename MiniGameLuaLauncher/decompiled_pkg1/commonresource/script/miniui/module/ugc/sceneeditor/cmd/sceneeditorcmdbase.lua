local SceneEditorCmdBase = ClassEx("SceneEditorCmdBase")

function SceneEditorCmdBase:Init(param)
  self._dataCenter = GetInst("SceneEditorUIDataCenter")
  self._msgHandler = GetInst("SceneEditorMsgHandler")
  self._cmdData = {}
  self.isEnable = true
  self.notAddCmdList = false
  if type(param) == "table" then
    if param.notAddCmdList ~= nil then
      self.notAddCmdList = param.notAddCmdList
    end
    if param.isEnable ~= nil then
      self.isEnable = param.isEnable
    end
  end
end

function SceneEditorCmdBase:Execute()
end

function SceneEditorCmdBase:Revoke()
end

function SceneEditorCmdBase:Remove()
  self._cmdData = {}
end

function SceneEditorCmdBase:Enable()
  return self.isEnable
end

function SceneEditorCmdBase:NotAdd()
  return self.notAddCmdList
end
