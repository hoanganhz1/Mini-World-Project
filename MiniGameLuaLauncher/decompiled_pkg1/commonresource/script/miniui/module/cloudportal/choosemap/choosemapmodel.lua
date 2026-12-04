local ChooseMapModel = Class("ChooseMapModel", ClassList.UIBaseModel)

function ChooseMapModel:Create(param)
  return ClassList.ChooseMapModel.new(param)
end

function ChooseMapModel:Init(param)
  self.super:Init(param)
  self.maplist = {}
  self.selectIndex = -1
end

function ChooseMapModel:SetSelectedIndex(index)
  self.selectIndex = index
end

function ChooseMapModel:GetSelectedIndex()
  return self.selectIndex
end

function ChooseMapModel:GetSelectedMap()
  if self.selectIndex >= 0 then
    return self.maplist[self.selectIndex + 1]
  end
end

function ChooseMapModel:RefreshData(callback)
  local searchKey = AccountManager:getUin()
  threadpool:work(function()
    local SearchService = GetInst("SearchPlatformService")
    if isAbroadEvn() then
      SearchService = GetInst("NSearchPlatformService")
    end
    local mapinfos = SearchService:RequestSearchMapByUinSync(searchKey, false, true)
    local commService = GetInst("CommentSystemService")
    if isAbroadEvn() and GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MultiPlayer) then
      commService = GetInst("CommentSystemServiceNew")
    end
    for idx, mapinfo in ipairs(mapinfos) do
      local mapIsValid = commService:CheckMapValid(mapinfo.owid)
      if mapIsValid then
        self.maplist[#self.maplist + 1] = mapinfo
      end
    end
    if callback then
      callback()
    end
  end)
end

function ChooseMapModel:ResetData()
  self.maplist = {}
end

function ChooseMapModel:GetMapSize()
  return #self.maplist
end

function ChooseMapModel:GetMapData(index)
  return self.maplist[index]
end
