local UIRequireHelper = Class("UIRequireHelper")

function UIRequireHelper:Init()
end

function UIRequireHelper:RegisterUIModuleRequires()
  self.uiModules = {}
  table.insert(self.uiModules, {name = "Common"})
  table.insert(self.uiModules, {name = "Login"})
  table.insert(self.uiModules, {name = "Lobby"})
  table.insert(self.uiModules, {name = "WorldList"})
  table.insert(self.uiModules, {name = "Room"})
  table.insert(self.uiModules, {name = "MiniWorks"})
  table.insert(self.uiModules, {
    name = "Socialization"
  })
  table.insert(self.uiModules, {name = "HomeLand"})
  table.insert(self.uiModules, {name = "Shop"})
  table.insert(self.uiModules, {
    name = "PlayerCenter"
  })
  table.insert(self.uiModules, {name = "Activity"})
  table.insert(self.uiModules, {name = "InGame"})
  table.insert(self.uiModules, {
    name = "MessageCenter"
  })
  table.insert(self.uiModules, {name = "TeamUp"})
  table.insert(self.uiModules, {name = "Friend"})
  table.insert(self.uiModules, {
    name = "ContentDevelopment"
  })
  table.insert(self.uiModules, {
    name = "ActDevelopment"
  })
  return self.uiModules
end
