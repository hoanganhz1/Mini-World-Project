local MiniWorksMainModel = Class("MiniWorksMainModel", ClassList.UIBaseModel)

function MiniWorksMainModel:Create(param)
  return ClassList.MiniWorksMainModel.new(param)
end

function MiniWorksMainModel:Init()
  self.data.listinfo = {
    {size = 0},
    {size = 0},
    {size = 0}
  }
  self.data.curIndex = 1
  self.data.lastTime = 0
  self.data.endTime = 0
  self.data.isScrolling = false
  self.data.scrollTime = 1
  self.data.redtagRecord = {}
  self.data.morebtnRedtagKey = "miniworksmorebtn"
  self.data.freshBtnRecord = {}
  self.data.freshBtnRedtagKey = "miniworksfreshbtn"
end

function MiniWorksMainModel:SetCurPicIndex(index)
  local picList = GetInst("MiniWorksService"):GetDetailDataInfo("picInfoData", "picList")
  if not picList or #picList == 0 or index < 1 or index > #picList then
    return
  end
  self.data.curIndex = index
end

function MiniWorksMainModel:GetCurPicIndex()
  return self.data.curIndex
end

function MiniWorksMainModel:CheckTime(nowtime)
  if self.data.scrollTime > 0 then
    self.data.scrollTime = self.data.scrollTime - 1
  else
    self.data.isScrolling = false
  end
  if self.data.lastTime == nowtime then
    return false
  end
  self.data.lastTime = nowtime
  if nowtime >= self.data.endTime then
    return true
  end
  return false
end

function MiniWorksMainModel:SetEndTime(endtime)
  self.data.endTime = endtime
end

function MiniWorksMainModel:SetScroll(b)
  self.data.isScrolling = b
  self.data.scrollTime = b and 1 or 0
end

function MiniWorksMainModel:IsScroll()
  return self.data.isScrolling
end

function MiniWorksMainModel:GetListSize(commendType)
  if commendType > #self.data.listinfo then
    return 0
  end
  return self.data.listinfo[commendType].size
end

function MiniWorksMainModel:SetListSize(commendType, size)
  if commendType > #self.data.listinfo then
    return
  end
  self.data.listinfo[commendType].size = size
end

function MiniWorksMainModel:GetMoreBtnRedTagStateByType(strType)
  local key = self.data.morebtnRedtagKey
  local cache = getkv(key)
  local state = false
  if cache and cache[strType] then
    state = true
  end
  return state
end

function MiniWorksMainModel:SetMoreBtnRedTagStateByType(strType)
  local key = self.data.morebtnRedtagKey
  local cache = getkv(key) or {}
  if cache and cache[strType] then
    return
  end
  cache[strType] = true
  setkv(key, cache)
end

function MiniWorksMainModel:GetFreshBtnRedTagStateByType(strType)
  local key = self.data.freshBtnRedtagKey
  local cache = getkv(key)
  local state = false
  if cache and cache[strType] then
    state = true
  end
  return state
end

function MiniWorksMainModel:SetFreshBtnRedTagStateByType(strType)
  local key = self.data.freshBtnRedtagKey
  local cache = getkv(key) or {}
  if cache and cache[strType] then
    return
  end
  cache[strType] = true
  setkv(key, cache)
end
