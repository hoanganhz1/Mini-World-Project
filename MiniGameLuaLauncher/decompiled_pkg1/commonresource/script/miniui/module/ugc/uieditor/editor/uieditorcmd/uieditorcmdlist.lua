local UIEditorCmdList = ClassEx("UIEditorCmdList", ClassList.UIEditorCmdBase)

function UIEditorCmdList:InitData()
  if self.params.cmdList then
    for i = 1, #self.params.cmdList do
      self.params.cmdList[i]:InitData()
    end
  end
end

function UIEditorCmdList:Execute()
  if self.params.cmdList then
    for i = 1, #self.params.cmdList do
      self.params.cmdList[i]:Execute()
    end
  end
end

function UIEditorCmdList:Revoke()
  if self.params.cmdList then
    for i = #self.params.cmdList, 1, -1 do
      self.params.cmdList[i]:Revoke()
    end
  end
end
