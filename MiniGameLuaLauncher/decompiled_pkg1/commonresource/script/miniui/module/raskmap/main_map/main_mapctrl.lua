local pixelmapCtrl = Class("pixelmapCtrl", ClassList.UIBaseCtrl)
pixelmapCtrl.__private = {}
local __private = pixelmapCtrl.__private

function pixelmapCtrl:Create(param)
  return ClassList.pixelmapCtrl.new(param)
end

function pixelmapCtrl:Init(param)
  self.super:Init(param)
  self.m_firstShow = true
  self.m_langConifg = {
    moreMarkerTip = GetS(80233),
    coord = GetS(532),
    height = GetS(533),
    addMarkTipTitle = GetS(80231),
    addMarkTipTitle2 = GetS(80209),
    addMarkTipContent = GetS(80232),
    name = GetS(153),
    icon = GetS(80218),
    marked = GetS(80234),
    sure = GetS(80222),
    trace = GetS(80219),
    untrace = GetS(80221),
    delete = GetS(80220)
  }
  self.m_Graphs = {}
end

function pixelmapCtrl:Start()
  __private.initMulLangForConstNode(self)
  __private.regClickListen(self)
  self.super:Start()
  if not self.m_pixmapLogic then
    self.m_pixmapLogic = ClassList.PixelMapShowLogic.new({
      ctrl = self,
      model = self.model,
      view = self.view
    })
    self.m_markerLogic = ClassList.PixelMapMarkerLogic.new({
      ctrl = self,
      model = self.model,
      view = self.view
    })
  end
  self.m_pixmapLogic:Start()
  self.m_markerLogic:Start()
  self:StandbyReport("SCREEN_MAP_2D", "-", "view", nil)
end

function pixelmapCtrl:FGUIHandleEvent(eventName)
  if eventName == "GIE_MINIMAP_CHANGE" then
  end
end

function pixelmapCtrl:GetCurrentSceneWH()
  local scence = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  return scence:getWidth(), scence:getHeight()
end

function pixelmapCtrl:OnRemove()
  self.m_pixmapLogic:OnRemove()
  self.m_markerLogic:OnRemove()
  self.m_Graphs = {}
end

function pixelmapCtrl:AddChildToMap(pNode, pBlockX, pBlockY, pOrder)
  self.m_pixmapLogic:AddChild(pNode, pBlockX, pBlockY, pOrder)
end

function pixelmapCtrl:MoveMapBlockPosToScreenCenterAction(pBlockX, pBlockZ, pCallBack)
  self.m_pixmapLogic:MoveMapBlockPosToScreenCenterAction(pBlockX, pBlockZ, pCallBack)
end

function pixelmapCtrl:BlockPos2ScreenPos(pX, pZ)
  return self.m_pixmapLogic:BlockPos2ScreenPos(pX, pZ)
end

function pixelmapCtrl:SceenPos2BlockPos(pX, pZ)
  return self.m_pixmapLogic:SceenPos2BlockPos(pX, pZ)
end

function pixelmapCtrl:OnMapChange(pType, pParam)
  self.m_markerLogic:OnMapChange(pType, pParam)
end

function pixelmapCtrl:OnESCCall()
  self.m_markerLogic:OnESCCall()
end

function pixelmapCtrl:Btn_closeClick(obj, context)
  self:StandbyReport("SCREEN_MAP_2D", "Close", "click", nil)
  PixelMapInterface:HideMiniMap()
end

function pixelmapCtrl:Btn_3dMapClick(obj, context)
  self:StandbyReport("SCREEN_MAP_2D", "3DButton", "click", nil)
  CompassOpenMap_OnClick()
  PixelMapInterface:HideCompass()
end

function __private:regClickListen()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.mm_Btn_3dMap, UIEventType_Click, function(obj, context)
    self:Btn_3dMapClick()
  end)
end

function pixelmapCtrl:StandbyReport(cID, oID, event, eventTb)
  local reportWorldParam = {}
  local luaTable = {}
  local statue, standby1, standby2, standby3 = userTaskReportGetWorldParam2(reportWorldParam, luaTable)
  local publictab = {
    game_session_id = get_game_session_id(),
    cid = reportWorldParam.worldid,
    ctype = reportWorldParam.ctype,
    standby1 = standby1,
    standby2 = standby2,
    standby3 = standby3
  }
  local endtab = {}
  if eventTb == nil then
    endtab = publictab
  elseif eventTb ~= nil then
    endtab = publictab
    endtab.standby4 = eventTb.standby4
    endtab.standby5 = eventTb.standby5
    endtab.standby6 = eventTb.standby6
  end
  standReportEvent("1003", cID, oID, event, endtab)
end

function __private:initMulLangForConstNode()
  self.view.root:getChildByPath("popups_question.title_01"):setText(self.m_langConifg.addMarkTipTitle)
  self.view.root:getChildByPath("popups_question.title_content"):setText(self.m_langConifg.addMarkTipContent)
  self.view.root:getChildByPath("popups_addpoint.title_name"):setText(self.m_langConifg.name)
  self.view.root:getChildByPath("popups_addpoint.title_pattern"):setText(self.m_langConifg.icon)
  self.view.root:getChildByPath("popups_addpoint.n42.title"):setText(self.m_langConifg.sure)
  self.view.root:getChildByPath("popups_addpoint.n40.title"):setText(self.m_langConifg.trace)
  self.view.root:getChildByPath("popups_addpoint.cancelTraceBtn.title"):setText(self.m_langConifg.untrace)
  self.view.root:getChildByPath("popups_addpoint.n41.title"):setText(self.m_langConifg.delete)
  self.view.root:getChildByPath("popups_point.track.title"):setText(self.m_langConifg.trace)
  self.view.root:getChildByPath("popups_point.nottrack.title"):setText(self.m_langConifg.untrace)
end

function pixelmapCtrl:RefMapGraphs(infos)
  if infos then
    self.m_Graphs = infos
    for k, v in pairs(self.m_Graphs) do
      self.m_pixmapLogic:newShape(v.name, v.isshow, v.itype)
    end
  end
end

function pixelmapCtrl:updateCircle(shapeid, cx, cz, r)
  if self.m_Graphs[shapeid] then
    self.m_pixmapLogic:updateCircle(self.m_Graphs[shapeid].name, cx, cz, r, self.m_Graphs[shapeid].color)
  end
end

function pixelmapCtrl:updateLine(shapeid, sx, sz, ex, ez)
  if self.m_Graphs[shapeid] then
    self.m_pixmapLogic:updateLine(self.m_Graphs[shapeid].name, sx, sz, ex, ez, self.m_Graphs[shapeid].color)
  end
end

function pixelmapCtrl:updateRectangle(shapeid, sx, sz, w, h)
  if self.m_Graphs[shapeid] then
    self.m_pixmapLogic:updateRectangle(self.m_Graphs[shapeid].name, sx, sz, w, h, self.m_Graphs[shapeid].color)
  end
end

function pixelmapCtrl:showShape(shapeid, showflag)
  if self.m_Graphs[shapeid] then
    self.m_Graphs[shapeid].isshow = showflag
    self.m_pixmapLogic:showShape(self.m_Graphs[shapeid].name, showflag)
  end
end

function pixelmapCtrl:newShape(shapeid, type, isshow, r, g, b, a)
  if self.m_Graphs[shapeid] then
    return
  end
  local tdata = {
    itype = type,
    isshow = isshow,
    color = {
      r = r / 255,
      g = g / 255,
      b = b / 255,
      a = a / 255
    },
    id = shapeid,
    name = "graph_" .. shapeid
  }
  self.m_Graphs[tdata.id] = tdata
  self.m_pixmapLogic:newShape(tdata.name, isshow, type)
  return tdata.id
end

function pixelmapCtrl:deleteShape(shapeid)
  if self.m_Graphs[shapeid] then
    self.m_pixmapLogic:deleteShape(self.m_Graphs[shapeid].name)
    self.m_Graphs[shapeid] = nil
  end
end
