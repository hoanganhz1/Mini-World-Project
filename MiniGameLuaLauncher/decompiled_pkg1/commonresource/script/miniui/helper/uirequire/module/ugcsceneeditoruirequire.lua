local UGCSceneEditorUIRequire = Class("UGCSceneEditorUIRequire")

function UGCSceneEditorUIRequire:Init()
end

function UGCSceneEditorUIRequire:GetStartLoadingRequires()
  local list = {}
  return list
end

function UGCSceneEditorUIRequire:GetEnterLobbyRequires()
  local list = {
    "miniui/module/ugc/sidebar/ResourceSidebarUIHelper.lua"
  }
  return list
end

function UGCSceneEditorUIRequire:GetMapLoadingRequires()
  local list = {}
  return list
end

function UGCSceneEditorUIRequire:GetUIModuleRequires()
  local list = {}
  return list
end

function UGCSceneEditorUIRequire:GetUIModuleExtraRequires()
  return nil
end
