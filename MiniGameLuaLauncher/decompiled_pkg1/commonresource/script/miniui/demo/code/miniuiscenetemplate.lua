local MiniUISceneTemplate = Class("MiniUISceneTemplate")

function MiniUISceneTemplate:init()
  self.scene = nil
end

function MiniUISceneTemplate:reset()
  self.scene = nil
end

function MiniUISceneTemplate:load(param)
  self.scene = UIScene:create()
  Director:getInstance():replaceScene(self.scene)
end

function MiniUISceneTemplate:continueInit(param)
  local _groot = self.scene:getRoot()
  _groot:SetFrameStrata(FS_MEDIUM)
  _groot:SetFrameLevel(1000)
end

function MiniUISceneTemplate:addCloseButton()
  local _groot = self.scene:getRoot()
  if not _groot then
    return
  end
  local closeButton = UIPackage:createObject("MainMenu", "CloseButton")
  closeButton:setPosition(_groot:getWidth() - closeButton:getWidth() - 10, _groot:getHeight() - closeButton:getHeight() - 10)
  closeButton:addRelation(_groot, Right_Right_RelationType)
  closeButton:addRelation(_groot, Bottom_Bottom_RelationType)
  closeButton:setSortingOrder(100000)
  GetInst("MiniUIEventDispatcher"):addEventListener(closeButton, UIEventType_Click, function(obj, context)
    OnMiniUISceneCloseButtonClick()
  end)
  _groot:addChild(closeButton)
end

function OnMiniUISceneCloseButtonClick()
  if GetInst("MiniUISceneMgr").currentSceneClass == GetInst("MiniUISceneMgr").sceneMap.MenuScene then
    GetInst("MiniUISceneMgr"):loadScene("")
    ShowMiniLobby()
  else
    GetInst("MiniUISceneMgr"):loadScene("MenuScene")
  end
end
