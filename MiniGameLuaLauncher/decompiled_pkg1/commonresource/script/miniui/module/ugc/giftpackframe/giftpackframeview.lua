local GiftPackFrameView = ClassEx("GiftPackFrameView", ClassList.UIBaseView)

function GiftPackFrameView:Create(param)
  return ClassList.GiftPackFrameView.new(param)
end

function GiftPackFrameView:Init(param)
end

function GiftPackFrameView:InitView()
  self.root:SetFrameStrata(FS_HIGH)
  self.root:SetFrameLevel(1200)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.widgets.giftPackFrameCostDesc = self.root:getChild("GiftPackFrameCostDesc")
  self.widgets.giftPackFrameTitleBkg = self.root:getChild("GiftPackFrameTitleBkg")
  self.widgets.giftPackFrameTitleBkgTitle = self.root:getChildByPath("GiftPackFrameTitleBkg.Title")
  self.widgets.giftPackFrameOpenBtnName = self.root:getChildByPath("GiftPackFrameOpenBtn.Name")
  self.widgets.giftPackFrameOpenAllBtnName = self.root:getChildByPath("GiftPackFrameOpenAllBtn.Name")
  self.widgets.giftPackFrameItemListPlane = self.widgets.giftPackFrameItemList:getChildAt(0)
end

function GiftPackFrameView:addEventListener(obj, eventType, ctrlFuncName)
  self.tEventListenerMap = self.tEventListenerMap or {}
  self.tEventListenerMap[obj] = self.tEventListenerMap[obj] or {}
  self.tEventListenerMap[obj][eventType] = self.tEventListenerMap[obj][eventType] or {}
  local evtKey = GetInst("MiniUIEventDispatcher"):addEventListener(obj, eventType, function(obj, context)
    local ctrl = GetInst("GiftPackFrameMgr"):GetCtrl()
    if ctrl and ctrl[ctrlFuncName] then
      local func = ctrl[ctrlFuncName]
      func(ctrl, obj, context)
    end
  end)
  table.insert(self.tEventListenerMap[obj][eventType], evtKey)
end

function GiftPackFrameView:clearEventListener()
  if not self.tEventListenerMap then
    return
  end
  for obj, objEvtMap in pairs(self.tEventListenerMap) do
    for eventType, evtKeys in pairs(objEvtMap) do
      for index, evtKey in ipairs(evtKeys) do
        GetInst("MiniUIEventDispatcher"):removeEventListener(obj, evtKey)
      end
    end
  end
  self.tEventListenerMap = {}
end
