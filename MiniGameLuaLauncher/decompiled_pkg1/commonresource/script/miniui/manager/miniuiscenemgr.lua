local MiniUISceneMgr = Class("MiniUISceneMgr")
local instance

function MiniUISceneMgr:GetInst()
  if instance == nil then
    instance = ClassList.MiniUISceneMgr.instance()
  end
  return instance
end

function MiniUISceneMgr:Init()
  self.currentSceneClass = nil
  self.sceneMap = {}
  self.LuaSupport = LuaSupport:getInstance()
end

function MiniUISceneMgr:getLuaSupport()
  return self.LuaSupport
end

function MiniUISceneMgr:loadScene(sceneName, param)
  self:quitCurrentScene()
  local sceneCode = ClassList[sceneName or ""]
  if sceneCode then
    if not self.sceneMap[sceneName] then
      self.sceneMap[sceneName] = sceneCode.new(param)
    end
    self.currentSceneClass = self.sceneMap[sceneName]
    self.currentSceneClass:load(param)
    self.currentSceneClass:continueInit(param)
    if self.currentSceneClass.addCloseButton then
      self.currentSceneClass:addCloseButton()
    end
  else
    Director:getInstance():replaceScene(nil)
  end
end

function MiniUISceneMgr:getSceneInst(sceneName)
  return self.sceneMap[sceneName]
end

function MiniUISceneMgr:quitCurrentScene()
  GetInst("MiniUIManager"):removeAllUI()
  local root = self:getCurrentSceneRootNode()
  if root then
    root:removeChildren()
  end
  if self.currentSceneClass then
    self.currentSceneClass:reset()
    self.currentSceneClass = nil
  end
end

function MiniUISceneMgr:getCurrentSceneRootNode()
  if self.currentSceneClass and self.currentSceneClass.scene then
    return self.currentSceneClass.scene:getRoot()
  end
  return nil
end
