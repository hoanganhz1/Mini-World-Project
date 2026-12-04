local GameHallMainAutoGen = Class("GameHallMainAutoGen", ClassList.MiniUICommonNodeClass)
local GameHallMainCtrl, GameHallMainModel, GameHallMainView = GetInst("MiniUIManager"):GetMVC("GameHallMainAutoGen")

function GameHallMainAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("GameHallMainAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function GameHallMainAutoGen:onShow()
  self.ctrl:Refresh()
  local ret = GetInst("MiniUIGuideMgr"):U1CheckGuide({
    SceneId = EGuideScene.MultiLobby
  }, true)
  if ret then
    local guideStepData = GetInst("MiniUIGuideMgr"):GetCurGuideData()
    if guideStepData.GuideId == EGuideId.Multi_Focus_SmallGame_V2 or guideStepData.GuideId == EGuideId.Multi_Focus_MapCard_V2 then
      DebugGuideLog("[GameHallMainAutoGen:onShow]\233\156\128\232\166\129\231\173\137\229\190\133\229\156\176\229\155\190\229\136\151\232\161\168\231\154\132\230\184\178\230\159\147 GuideId=", guideStepData.GuideId)
      GetInst("MiniUIGuideMgr"):AddGuideBlock(2, function()
        if not guideStepData then
          DebugGuideLog("\232\129\148\230\156\186\229\164\167\229\142\133-\232\182\133\230\151\182\229\164\132\231\144\134 guideStepData is nil")
        end
        if GetInst("MiniUIGuideMgr"):IsU1GuideRunning() then
          local curGuideData = GetInst("MiniUIGuideMgr"):GetCurGuideData()
          if curGuideData then
            DebugGuideLog("\232\129\148\230\156\186\229\164\167\229\142\133-\232\182\133\230\151\182\229\164\132\231\144\134 \229\189\147\229\137\141\230\156\137\229\188\149\229\175\188\230\137\167\232\161\140ing GuideId=", curGuideData.GuideId)
          end
          return
        end
        DebugGuideLog("\232\129\148\230\156\186\229\164\167\229\142\133-\232\182\133\230\151\182\229\164\132\231\144\134 GuideId=", guideStepData.GuideId)
        local node = self.ctrl:getGuideTarget(guideStepData.GuideId)
        if not node then
          local guideId, sceneId
          if guideStepData then
            guideId = guideStepData.GuideId
            sceneId = guideStepData.SceneId
          end
          GetInst("MiniUIGuideMgr"):SkipCurGuideStep({SceneId = sceneId})
          GetInst("MiniUIGuideMgr"):SkipMainV2MultiGuide(sceneId, guideId)
        else
          DebugGuideLog("\232\129\148\230\156\186\229\164\167\229\142\133-\232\182\133\230\151\182\229\164\132\231\144\134 \232\138\130\231\130\185\229\143\136\230\156\137\228\186\134 \231\187\167\231\187\173\229\188\149\229\175\188")
          GetInst("MiniUIGuideMgr"):ContinueCurGuide()
        end
      end)
    else
      GetInst("MiniUIGuideMgr"):ContinueCurGuide()
    end
  end
  LastOpenLobbyBaseUI = "GameHallMain"
end

function GameHallMainAutoGen:onHide()
  self.ctrl:Reset()
end

function GameHallMainAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function GameHallMainCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.tablist, UIEventType_ClickItem, function(obj, context)
    if self.TablistClickItem then
      self:TablistClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.tablist, "GList.itemRenderer", function(comp, idx, obj)
    if self.TablistItemRenderer then
      self:TablistItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.breturn, UIEventType_Click, function(obj, context)
    if self.BreturnClick then
      self:BreturnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.last, UIEventType_Click, function(obj, context)
    if self.LastClick then
      self:LastClick(obj, context)
    end
    GetInst("MiniUIGuideMgr"):FinishCurGuideStep({
      SceneId = EGuideScene.MultiLobby
    })
  end)
end

function GameHallMainView:GetHandleNodes()
  self.widgets = {}
  self.widgets.tablist = self.root:getChild("tablist")
  self.widgets.breturn = self.root:getChild("m1_breturn")
  self.widgets.last = self.root:getChild("m1_last")
  self.widgets.tabBg = self.root:getChild("tabBg")
  self.guideTarget = {}
  self.guideTarget.Recent = self.widgets.last
  self.guideTarget.RecentTab = self.widgets.last
end

function GameHallMainCtrl:getGuideTarget(guideId)
  local targetNode = self.view:getGuideTargetNode(guideId)
  if targetNode then
    return targetNode
  end
  local curPage = self.view.currentPage
  if curPage then
    local contentPageCtrl = self.view:GetPageCodeCtrl(curPage)
    if not contentPageCtrl then
      DebugGuideLog("[GameHallMainCtrl:getGuideTarget]contentPageCtrl is nil, curPage=", curPage)
      return
    end
    targetNode = contentPageCtrl:getGuideTargetNode(guideId)
    if targetNode then
      return targetNode
    end
    local code = contentPageCtrl.view:GetPageCode(0)
    if code then
      return code.ctrl:getGuideTargetNode(guideId)
    end
  end
  return nil
end

function GameHallMainCtrl:doCreateMultiRoom()
  local curPage = self.view.currentPage
  if curPage then
    local contentPageCtrl = self.view:GetPageCodeCtrl(curPage)
    contentPageCtrl:Btn_createClick()
  end
end

function GameHallMainCtrl:appearMultiLobbyUI(enable, uiType)
  self.view:displayNode({isDisplay = enable, uiType = uiType})
end
