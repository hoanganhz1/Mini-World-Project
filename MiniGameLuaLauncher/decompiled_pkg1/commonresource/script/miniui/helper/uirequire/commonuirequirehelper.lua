local CommonUIRequireHelper = Class("CommonUIRequireHelper")

function CommonUIRequireHelper:Init()
end

function CommonUIRequireHelper:RegisterUIModuleRequires()
  self.uiModules = {}
  table.insert(self.uiModules, {
    name = "UGCSceneEditor"
  })
  return self.uiModules
end
