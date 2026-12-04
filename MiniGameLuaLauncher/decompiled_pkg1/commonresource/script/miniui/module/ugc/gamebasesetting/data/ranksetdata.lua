_G.MapRankType = {
  Score = 1,
  Kill = 2,
  Die = 3,
  Varlib = 4
}
_G.MakRankSortType = {
  Up = 1,
  Down = 2,
  List = 3
}
_G.MapRankScope = {Single = 1, Cloud = 2}
_G.MapRankClassify = {
  Player = 1,
  Team = 2,
  All = 3
}
local MapRankSet = {
  rankenable = false,
  rankdata = {}
}
_G.RankSetData = {
  m_data = MapRankSet,
  datakey = "rankset",
  m_needsave = false,
  m_owid = 0
}

function RankSetData:GetRankEnable()
  return self.m_data.rankenable or 2
end

function RankSetData:SetRankEnable(enable)
  if self.m_data.rankenable ~= enable then
    self.m_data.rankenable = enable
    self.m_needsave = true
  end
end

function RankSetData:GetRankName(ix)
  return self.m_data.rankdata[ix] and self.m_data.rankdata[ix].name or "no title"
end

function RankSetData:SetRankName(ix, value)
  if self.m_data.rankdata[ix] then
    self.m_data.rankdata[ix].name = value or "no title"
    self.m_needsave = true
  end
end

function RankSetData:GetRankScope(ix)
  return self.m_data.rankdata[ix] and self.m_data.rankdata[ix].scope or MapRankScope.Single
end

function RankSetData:SetRankScope(ix, value)
  if self.m_data.rankdata[ix] then
    local value = value or MapRankScope.Single
    if self.m_data.rankdata[ix].scope ~= value then
      self.m_needsave = true
      self.m_data.rankdata[ix].scope = value
      if self.m_data.rankdata[ix].scope == MapRankScope.Cloud then
        if self.m_data.rankdata[ix].sorttype == MakRankSortType.List then
          self.m_data.rankdata[ix].sorttype = MakRankSortType.Down
        end
        if self.m_data.rankdata[ix].classify ~= MapRankClassify.Player then
          self.m_data.rankdata[ix].classify = MapRankClassify.Player
        end
        if self.m_data.rankdata[ix].content == MapRankType.Varlib then
          local breset = true
          if self.m_data.rankdata[ix].varid ~= 0 then
            local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns()
            local def = SSLibVar and SSLibVar:GetConfigById(self.m_data.rankdata[ix].varid)
            if def and def.scope == 2 and def.iscloud then
              breset = false
            end
          end
          if breset then
            self.m_data.rankdata[ix].content = MapRankType.Score
            self.m_data.rankdata[ix].varid = MapRankType.Score
          end
        end
      end
    end
  end
end

function RankSetData:GetRankContent(ix)
  return self.m_data.rankdata[ix] and self.m_data.rankdata[ix].content or MapRankType.Score
end

function RankSetData:SetRankContent(ix, value)
  if self.m_data.rankdata[ix] then
    self.m_data.rankdata[ix].content = value or MapRankType.Score
    if self.m_data.rankdata[ix].content ~= MapRankType.Varlib then
      self.m_data.rankdata[ix].varid = value or MapRankType.Score
    elseif self.m_data.rankdata[ix].varid < 1000 then
      self.m_data.rankdata[ix].varid = 0
    end
    self.m_needsave = true
  end
end

function RankSetData:GetRankSort(ix)
  return self.m_data.rankdata[ix] and self.m_data.rankdata[ix].sorttype or MakRankSortType.Up
end

function RankSetData:SetRankSort(ix, value)
  if self.m_data.rankdata[ix] then
    self.m_needsave = true
    self.m_data.rankdata[ix].sorttype = value or MakRankSortType.Up
  end
end

function RankSetData:GetShowSelf(ix)
  return self.m_data.rankdata[ix] and self.m_data.rankdata[ix].showself or 2
end

function RankSetData:SetShowSelf(ix, value)
  if self.m_data.rankdata[ix] then
    self.m_needsave = true
    self.m_data.rankdata[ix].showself = value or 2
  end
end

function RankSetData:GetRankClassify(ix)
  return self.m_data.rankdata[ix] and self.m_data.rankdata[ix].classify or MapRankClassify.Player
end

function RankSetData:SetRankClassify(ix, value)
  if self.m_data.rankdata[ix] then
    self.m_needsave = true
    self.m_data.rankdata[ix].classify = value or MapRankClassify.Player
    if self.m_data.rankdata[ix].classify ~= MapRankClassify.Player then
      self.m_data.rankdata[ix].showself = 2
    end
  end
end

function RankSetData:GetRankIconIx(ix)
  return self.m_data.rankdata[ix] and self.m_data.rankdata[ix].iconix or 1
end

function RankSetData:SetRankIconIx(ix, value)
  if self.m_data.rankdata[ix] then
    self.m_needsave = true
    self.m_data.rankdata[ix].iconix = value or 1
  end
end

function RankSetData:GetRankVarID(ix)
  return self.m_data.rankdata[ix] and self.m_data.rankdata[ix].varid or 0
end

function RankSetData:SetRankVarID(ix, value)
  if self.m_data.rankdata[ix] then
    self.m_needsave = true
    self.m_data.rankdata[ix].varid = value or 0
  end
end

function RankSetData:FullshData()
  if self.m_needsave then
    self.m_needsave = false
    local owid = G_GetFromMapid()
    if CSOWorldMgr and owid then
      if not CSOWorldMgr:findWDescExt(owid) then
        CSOWorldMgr:loadDescExt(owid)
      end
      local value = table2json(self.m_data)
      CSOWorldMgr:UpdateWDescExt(owid, self.datakey, value)
      CSOWorldMgr:saveWDescExtToFile(owid)
    end
  end
end

function RankSetData:OnLoadData(owid)
  owid = owid or G_GetFromMapid()
  if self.m_owid ~= owid then
    self.m_data.rankenable = false
    self.m_data.rankdata = {}
    self.m_owid = owid
    if CSOWorldMgr and owid then
      if not CSOWorldMgr:findWDescExt(owid) then
        CSOWorldMgr:loadDescExt(owid)
      end
      local str = CSOWorldMgr:GetWDescExtValue(owid, self.datakey)
      if str and str ~= "" then
        self.m_data = json2table(str)
      end
    end
  end
end

function RankSetData:GetRankInfo()
  local values = {}
  if self.m_data and self.m_data.rankdata then
    for k, v in pairs(self.m_data.rankdata) do
      v.ix = k
      table.insert(values, v)
    end
  end
  return values
end

function RankSetData:AddRankInfo()
  self.m_needsave = true
  if not self.m_data.rankdata then
    self.m_data.rankdata = {}
  end
  local uuid = "rank_"
  uuid = uuid .. os.time()
  uuid = uuid .. math.random(10000, 99999)
  local ix = #self.m_data.rankdata + 1
  table.insert(self.m_data.rankdata, {
    name = GetS(301088) .. ix,
    content = MapRankType.Kill,
    sorttype = MakRankSortType.Down,
    scope = MapRankScope.Single,
    classify = MapRankClassify.Player,
    iconix = 0,
    varid = MapRankType.Kill,
    id = uuid,
    showself = 2
  })
  self.m_data.rankdata[ix].ix = ix
end

function RankSetData:RemoveRankInfo(ix)
  if self.m_data.rankdata[ix] then
    table.remove(self.m_data.rankdata, ix)
    self.m_needsave = true
  end
end

function RankSetData:SetRankInfo(ix, info)
  if self.m_data.rankdata[ix] then
    self.m_data.rankdata[ix] = info
  end
end

function RankSetData:GetRankNameByID(id)
  if self.m_data and self.m_data.rankdata then
    for k, v in pairs(self.m_data.rankdata) do
      if id == v.id then
        return v.name
      end
    end
  end
  return ""
end

function RankSetData:GetRankIndex(id)
  if self.m_data and self.m_data.rankdata then
    for k, v in pairs(self.m_data.rankdata) do
      if id == v.id then
        return v.ix
      end
    end
  end
  return 1
end

function RankSetData:GetRankInfoByVarid(varid)
  if self.m_data and self.m_data.rankdata then
    for k, v in pairs(self.m_data.rankdata) do
      if varid == tostring(v.varid) and v.content == MapRankType.Varlib and v.scope == MapRankScope.Cloud then
        return v
      end
    end
  end
end
