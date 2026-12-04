local TeamupArchiveSelectorModel = Class("TeamupArchiveSelectorModel", ClassList.UIBaseModel)

function TeamupArchiveSelectorModel:Create(param)
  return ClassList.TeamupArchiveSelectorModel.new(param)
end

function TeamupArchiveSelectorModel:Init(param)
  self.super:Init(param)
  self:Reset()
end

function TeamupArchiveSelectorModel:Reset()
  self.data.m_curMode = self.define.mode.member
  self.data.m_recommendMaps = {}
  self.data.m_owids = {}
  self.data.m_worldid = {}
end

function TeamupArchiveSelectorModel:Refresh()
  local param = self:GetIncomingParam() or {}
  self.data.m_curMode = param.isLeader and self.define.mode.leader or self.define.mode.member
  self.data.m_recommendMaps = param.maps or {}
end

function TeamupArchiveSelectorModel:CurMode()
  return self.data.m_curMode
end

function TeamupArchiveSelectorModel:RecommendMaps()
  return self.data.m_recommendMaps
end

function TeamupArchiveSelectorModel:SetWorldid(wid, bolClear)
  if bolClear then
    self.data.m_worldid[wid] = nil
    return
  end
  if self.data.m_worldid[wid] == nil then
    self.data.m_worldid[wid] = wid
  end
end

function TeamupArchiveSelectorModel:GetWorldid(wid)
  if wid and self.data.m_worldid[wid] ~= nil then
    return true
  end
  return false
end

function TeamupArchiveSelectorModel:SetOwid(owid, bolClear)
  if bolClear then
    self.data.m_owids[owid] = nil
    return
  end
  if self.data.m_owids[owid] == nil then
    self.data.m_owids[owid] = owid
  end
end

function TeamupArchiveSelectorModel:GetOwid(owid)
  if owid and self.data.m_owids[owid] ~= nil then
    return true
  end
  return false
end
