local MiniUIUploadMapTips = Class("MiniUIUploadMapTips", ClassList.MiniUICommonNodeClass)
F12_RELOAD("MiniUIUploadMapTips")

function MiniUIUploadMapTips:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.view = ClassList.MiniUIUploadMapTipsView:new()
  self.view.rootNode = self.rootNode
  self.view.owner = self
end

function MiniUIUploadMapTips:init(_param)
  if not self.rootNode then
    return
  end
  self.callback = _param.callback
  self.view:init({
    MapInfo = _param.MapInfo
  })
  self.enableEscapeClose = true
end

function MiniUIUploadMapTips:onShow()
  local isInGame = ClientCurGame and ClientCurGame:isInGame()
  standReportEvent("419", "MINI_AUTO_UPLOAD_2", "", "view", {
    standby1 = isInGame and 1 or 2
  })
end

function MiniUIUploadMapTips:onHide()
end

function MiniUIUploadMapTips:onRemove()
end

function MiniUIUploadMapTips:onClick(type)
  if GetInst("MiniUIManager"):IsShown("MiniUIUploadMapTips") then
    GetInst("MiniUIManager"):CloseUI("MiniUIUploadMapTips")
  end
  if self.callback then
    self.callback(type)
    if type == "OK" then
      standReportEvent("419", "MINI_AUTO_UPLOAD_2", "Cellular", "click")
    elseif type == "Later" then
      standReportEvent("419", "MINI_AUTO_UPLOAD_2", "Wifi", "click")
    elseif type == "Cancel" then
      standReportEvent("419", "MINI_AUTO_UPLOAD_2", "close", "click")
    end
  end
end
