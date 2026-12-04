local MiniUIUploadMapPanel = Class("MiniUIUploadMapPanel", ClassList.MiniUICommonNodeClass)
F12_RELOAD("MiniUIUploadMapPanel")

function MiniUIUploadMapPanel:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.model = ClassList.MiniUIUploadMapPanelModel:new()
  self.view = ClassList.MiniUIUploadMapPanelView:new()
  self.view.rootNode = self.rootNode
  self.view.owner = self
end

function MiniUIUploadMapPanel:init(_param)
  if not self.rootNode then
    return
  end
  self.model:init()
  self.view:init()
end

function MiniUIUploadMapPanel:onShow()
  standReportEvent("419", "MINI_AUTO_UPLOAD_1", "-", "view")
  self.view:onShow({
    needUploadMapList = self.model:getMapList()
  })
end

function MiniUIUploadMapPanel:onHide()
end

function MiniUIUploadMapPanel:onRemove()
end

function MiniUIUploadMapPanel:onClosePanel()
  if GetInst("MiniUIManager"):IsShown("MiniUIUploadMapPanel") then
    GetInst("MiniUIManager"):CloseUI("MiniUIUploadMapPanel")
  end
end

function MiniUIUploadMapPanel:onStartUpload(_worldId)
  threadpool:work(function()
    threadpool:wait(0)
    if GetInst("UploadMapMgr"):WhetherUploadMap(_worldId) then
      GetInst("UploadMapMgr"):StartUploadMap(_worldId, true)
      GetInst("UploadMapMgr"):RecordEvent(_worldId, "419", "MINI_AUTO_UPLOAD_1", "Start", "click")
    end
  end)
end

function MiniUIUploadMapPanel:onPauseUpload(_worldId)
  GetInst("UploadMapMgr"):PauseUploadMap(_worldId)
  GetInst("UploadMapMgr"):RecordEvent(_worldId, "419", "MINI_AUTO_UPLOAD_1", "Pause", "click")
end

function MiniUIUploadMapPanel:onCancelUpload(_worldId)
  GetInst("UploadMapMgr"):CancelUploadMap(_worldId)
  GetInst("UploadMapMgr"):RecordEvent(_worldId, "419", "MINI_AUTO_UPLOAD_1", "Cancel", "click")
end

function MiniUIUploadMapPanel:onAddUnUploadMaps()
  local list = GetInst("UploadMapMgr"):GetUnUpLoadMapList()
  if list then
    local function callback(btn)
      if btn == "left" then
        threadpool:work(function()
          threadpool:wait(0)
          
          DebugUploadMap("\228\184\138\230\138\165\228\186\139\228\187\182-sid=419 ,cid=MINI_AUTO_UPLOAD_1 ,compId=Addall ,evtCode=click")
          standReportEvent("419", "MINI_AUTO_UPLOAD_1", "Addall", "click")
          GetInst("UploadMapMgr"):AutoUploadMapList(list)
        end)
      elseif btn == "right" then
      end
    end
    
    local cnt = 0
    for i, v in ipairs(list) do
      if not self:getUIData(v.worldId) then
        cnt = cnt + 1
      end
    end
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common_universe"
    })
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/uploadmapv2"
    })
    GetInst("MiniUIManager"):OpenUI("main_mapupload", "miniui/miniworld/uploadmapv2", "MiniUIUploadMapAskDlg", {uploadCount = cnt, callback = callback})
  end
end

function MiniUIUploadMapPanel:onUpdateUI(_worldId, _status, _param)
  local costTime = _param and _param.costTime or -1
  self.view:updateDisplay({
    worldId = _worldId,
    status = _status,
    process = _param and _param.process or 0,
    mapName = _param and _param.mapName or "",
    costTime = costTime
  })
end

function MiniUIUploadMapPanel:addUIData(_worldId, _data)
  self.model:addUIData(_worldId, _data)
end

function MiniUIUploadMapPanel:removeUIData(_worldId)
  self.model:removeUIData(_worldId)
end

function MiniUIUploadMapPanel:getUIData(_worldId)
  return self.model:getUIData(_worldId)
end
