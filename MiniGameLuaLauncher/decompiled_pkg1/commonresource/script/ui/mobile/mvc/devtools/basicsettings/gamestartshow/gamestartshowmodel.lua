local GameStartShowModel = Class("GameStartShowModel", ClassList.UIBaseModel)

function GameStartShowModel:Create(param)
  return ClassList.GameStartShowModel.new(param)
end

function GameStartShowModel:Init(param)
  self.data = {}
  self.curPage = 1
end

function GameStartShowModel:InitMapData()
  if not WorldMgr then
    return
  end
  local mgr = WorldMgr:getBaseSettingManager()
  if not mgr then
    return
  end
  self.data = {}
  self.curPage = 1
  local size = mgr:getMapIntroSize()
  for index = 1, size do
    self.data[index] = mgr:getMapIntro(index - 1)
  end
end

function GameStartShowModel:GetNextPage()
  if self.curPage >= #self.data then
    return 0
  end
  return self.curPage + 1
end

function GameStartShowModel:GetPrevPage()
  if self.curPage <= 1 then
    return 0
  end
  return self.curPage - 1
end

function GameStartShowModel:SetCurrPage(page)
  self.curPage = page
end

function GameStartShowModel:CurPage()
  return self.curPage
end

function GameStartShowModel:GetIntroData(page)
  if 0 < page and page <= #self.data then
    return self.data[page]
  end
end

function GameStartShowModel:GetPageSize()
  if self.data then
    return #self.data
  end
  return 0
end
