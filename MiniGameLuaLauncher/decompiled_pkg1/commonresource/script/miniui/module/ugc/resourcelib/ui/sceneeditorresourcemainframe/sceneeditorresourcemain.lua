local SceneEditorResourceMain = ClassEx("SceneEditorResourceMain")

function SceneEditorResourceMain:Create(param)
  return ClassList.SceneEditorResourceMain.new(param)
end

function SceneEditorResourceMain:Init(param)
  self.root = param.view.root
end

function SceneEditorResourceMain:Refresh()
end

function SceneEditorResourceMain:Reset()
end
