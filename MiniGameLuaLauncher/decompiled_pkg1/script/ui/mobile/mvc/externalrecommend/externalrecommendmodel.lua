local ExternalRecommendModel = Class("ExternalRecommendModel", ClassList.UIBaseModel)

function ExternalRecommendModel:Create(param)
  return ClassList.ExternalRecommendModel.new(param)
end

function ExternalRecommendModel:Init()
  self.data.currentMap = nil
  self.data.incomingParam = nil
end

function ExternalRecommendModel:GetCurrentMap()
  if not self.data.currentMap then
    print("\229\189\147\229\137\141\229\191\171\230\137\139\230\142\168\232\141\144\233\161\181\229\156\176\229\155\190\228\191\161\230\129\175\228\184\186\231\169\186")
  end
  return self.data.currentMap
end

function ExternalRecommendModel:SetCurrentMap(map)
  if not map then
    print("\228\188\160\229\133\165\231\154\132\229\191\171\230\137\139\230\142\168\232\141\144\233\161\181\229\156\176\229\155\190\228\191\161\230\129\175\228\184\186\231\169\186")
  end
  self.data.currentMap = map
end

function ExternalRecommendModel:ResetCurrentMap()
  self.data.currentMap = nil
end

function ExternalRecommendModel:GetParam()
  if not self.data.incomingParam then
    print("\229\143\130\230\149\176\228\184\186\231\169\186")
  end
  return self.data.incomingParam
end

function ExternalRecommendModel:SetParam(param)
  if not param then
    print("\229\143\130\230\149\176\228\184\186\231\169\186")
  end
  self.data.incomingParam = param
end

function ExternalRecommendModel:ResetParam()
  self.data.incomingParam = nil
end
