local RankModel = Class("RankModel", ClassList.UIBaseModel)

function RankModel:Create(param)
  return ClassList.RankModel.new(param)
end

function RankModel:Init(param)
  self.super:Init(param)
end

function RankModel:GetRankData(index)
  if self.datas and index ~= nil then
    return self.datas[index]
  end
end

function RankModel:GetRankTabData()
  local tb = {}
  if self.datas then
    for _, value in ipairs(self.datas) do
      local name = value.cfg.name
      if isAbroadEvn() then
        local transtr = WorldStringTranslateMgr:getTransStrByKey(17, "gamerule_rankset_" .. value.cfg.id, name)
        name = transtr and transtr ~= "" and transtr or name
      end
      table.insert(tb, name)
    end
  end
  return tb
end

function RankModel:GetRankenable()
  return self.rankenable == 1
end

function RankModel:SetRankenable(rankenable)
  self.rankenable = rankenable
end

function RankModel:SetAllRankDatas(datas)
  self.datas = datas
end

function RankModel:GetIsInitData()
  return self.datas ~= nil
end

function RankModel:GetPlayerSelfInfo(index)
  local uin
  if CurMainPlayer then
    uin = CurMainPlayer:getUin()
  end
  local infos = self:GetRankData(index)
  if infos.cfg.classify == MapRankClassify.Player then
    if infos.cfg.scope == MapRankScope.Cloud then
      if infos.playerInfo then
        return infos.playerInfo
      end
    elseif infos.data then
      for i = 1, #infos.data do
        if infos.data[i].uin == uin then
          return {
            index = i,
            name = infos.data[i].name,
            value = infos.data[i].value
          }
        end
      end
    end
  elseif infos.cfg.classify == MapRankClassify.Team then
    local player = ClientCurGame:getPlayerByUin(uin)
    local teamId = player:getTeam()
    if infos.data then
      for i = 1, #infos.data do
        if infos.data[i].id == teamId then
          return {
            index = i,
            value = infos.data[i].value
          }
        end
      end
    end
  elseif infos.data then
    for i = 1, #infos.data do
      if infos.data[i].player then
        for j = 1, #infos.data[i].player do
          if infos.data[i].player[j].uin == uin then
            return {
              index = j,
              name = infos.data[i].player[j].name,
              value = infos.data[i].value
            }
          end
        end
      end
    end
  end
end
