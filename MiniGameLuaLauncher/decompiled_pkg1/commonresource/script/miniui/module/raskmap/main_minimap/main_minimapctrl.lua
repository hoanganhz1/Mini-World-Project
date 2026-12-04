local main_minimapCtrl = ClassEx("main_minimapCtrl", ClassList.UIBaseCtrl)

function main_minimapCtrl:Create(param)
  return ClassList.main_minimapCtrl.new(param)
end

function main_minimapCtrl:Init(param)
  self.m_Graphs = {}
end

function main_minimapCtrl:Start()
  local param = {
    parent = self,
    model = self.model
  }
  self.view:initUi(param)
end

function main_minimapCtrl:Refresh()
  getglobal("Compass"):Hide()
end

function main_minimapCtrl:Reset()
end

function main_minimapCtrl:OnRemove()
  self.view:OnRemove()
  self.m_Graphs = {}
end

function main_minimapCtrl:FGUIHandleEvent(eventName)
end

function main_minimapCtrl:SetMapRotEnable(enable)
  self.view:SetMapRotEnable(enable)
end

function main_minimapCtrl:GetMapRotEnable()
  return self.view:GetMapRotEnable()
end

function main_minimapCtrl:GetAllTriggerGraphsInfo()
  return self.m_Graphs
end

function main_minimapCtrl:updateCircle(shapeid, cx, cz, r)
  if self.m_Graphs[shapeid] then
    self.view:updateCircle(self.m_Graphs[shapeid].name, cx, cz, r, self.m_Graphs[shapeid].color)
  end
end

function main_minimapCtrl:updateLine(shapeid, sx, sz, ex, ez)
  if self.m_Graphs[shapeid] then
    self.view:updateLine(self.m_Graphs[shapeid].name, sx, sz, ex, ez, self.m_Graphs[shapeid].color)
  end
end

function main_minimapCtrl:updateRectangle(shapeid, sx, sz, w, h)
  if self.m_Graphs[shapeid] then
    self.view:updateRectangle(self.m_Graphs[shapeid].name, sx, sz, w, h, self.m_Graphs[shapeid].color)
  end
end

function main_minimapCtrl:showShape(shapeid, showflag)
  if self.m_Graphs[shapeid] then
    self.m_Graphs[shapeid].isshow = showflag
    self.view:showShape(self.m_Graphs[shapeid].name, showflag)
  end
end

function main_minimapCtrl:newShape(shapeid, type, isshow, r, g, b, a)
  if self.m_Graphs[shapeid] then
    return nil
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
  self.view:newShape(tdata.name, isshow, type)
  return tdata.id
end

function main_minimapCtrl:deleteShape(shapeid)
  if self.m_Graphs[shapeid] then
    self.view:deleteShape(self.m_Graphs[shapeid].name)
    self.m_Graphs[shapeid] = nil
  end
end

function main_minimapCtrl:setShapeColor(shapeid, r, g, b, a)
  if self.m_Graphs[shapeid] then
    self.m_Graphs[shapeid].color = {
      r = r / 255,
      g = g / 255,
      b = b / 255,
      a = a / 255
    }
    self.view:updateColor(self.m_Graphs[shapeid].name, self.m_Graphs[shapeid].color)
  end
end
