local ArchiveInfoFrameExModel = Class("ArchiveInfoFrameExModel", ClassList.UIBaseModel)

function ArchiveInfoFrameExModel:Create(param)
  return ClassList.ArchiveInfoFrameExModel.new(param)
end

function ArchiveInfoFrameExModel:Init()
  self.data.curPicIndex = 0
  self.like = false
  self.dislike = false
  self.tagCache = {}
end

function ArchiveInfoFrameExModel:GetCurPicIndex()
  return self.data.curPicIndex
end

function ArchiveInfoFrameExModel:SetCurPicIndex(picIndex)
  self.data.curPicIndex = picIndex
end

function ArchiveInfoFrameExModel:SetParam(param)
end

function ArchiveInfoFrameExModel:SetArchiveWorldDesc(ArchiveWorldDesc)
  self.data.ArchiveWorldDesc = ArchiveWorldDesc
  if not ArchiveWorldDesc then
    return
  end
  ArchiveWorldDescWorldId = ArchiveWorldDesc.worldid
end

function ArchiveInfoFrameExModel:GetArchiveWorldDesc()
  return self.data.ArchiveWorldDesc
end

function ArchiveInfoFrameExModel:SetCurArchiveMap(CurArchiveMap)
  self.data.CurArchiveMap = CurArchiveMap
end

function ArchiveInfoFrameExModel:GetCurArchiveMap()
  return self.data.CurArchiveMap
end

function ArchiveInfoFrameExModel:SetCurArchiveMapOptions(CurArchiveMapOptions)
  self.data.CurArchiveMapOptions = CurArchiveMapOptions
end

function ArchiveInfoFrameExModel:GetCurArchiveMapOptions()
  return self.data.CurArchiveMapOptions
end

function ArchiveInfoFrameExModel:SetCurArchiveConnoisseurUin(CurArchiveConnoisseurUin)
  self.data.CurArchiveConnoisseurUin = CurArchiveConnoisseurUin
end

function ArchiveInfoFrameExModel:GetCurArchiveConnoisseurUin()
  return self.data.CurArchiveConnoisseurUin
end

function ArchiveInfoFrameExModel:SetMiniWorksMap_CommentNumForOnce(MiniWorksMap_CommentNumForOnce)
  self.data.MiniWorksMap_CommentNumForOnce = MiniWorksMap_CommentNumForOnce
end

function ArchiveInfoFrameExModel:GetMiniWorksMap_CommentNumForOnce()
  return self.data.MiniWorksMap_CommentNumForOnce
end

function ArchiveInfoFrameExModel:SetMiniWorksMapShare_CurrentWid(MiniWorksMapShare_CurrentWid)
  self.data.MiniWorksMapShare_CurrentWid = MiniWorksMapShare_CurrentWid
end

function ArchiveInfoFrameExModel:GetMiniWorksMapShare_CurrentWid()
  return self.data.MiniWorksMapShare_CurrentWid
end

function ArchiveInfoFrameExModel:SetMiniWorksMapShare_CurrentMap(MiniWorksMapShare_CurrentMap)
  self.data.MiniWorksMapShare_CurrentMap = MiniWorksMapShare_CurrentMap
end

function ArchiveInfoFrameExModel:GetMiniWorksMapShare_CurrentMap()
  return self.data.MiniWorksMapShare_CurrentMap
end

function ArchiveInfoFrameExModel:SetWorkSpaceInfo(info)
  self.data.WorkSpaceInfo = info
end

function ArchiveInfoFrameExModel:GetWorkSpaceInfo()
  return self.data.WorkSpaceInfo
end

function ArchiveInfoFrameExModel:SetLike(isLike)
  self.like = isLike
end

function ArchiveInfoFrameExModel:GetLike()
  return self.like
end

function ArchiveInfoFrameExModel:SetDislike(isLike)
  self.dislike = isLike
end

function ArchiveInfoFrameExModel:GetDislike()
  return self.dislike
end

function ArchiveInfoFrameExModel:GetEnterSecRoomMode(CurArchiveMap)
  if CurArchiveMap then
    if CurArchiveMap.worldtype == 9 then
      return 0
    else
      return GetInst("lobbyInterface"):GetEnterSecRoomMode(CurArchiveMap.owid)
    end
  end
  return 0
end

function ArchiveInfoFrameExModel:SetDownAutoJumpCreate(value)
  self.downAutoJumpCreate = value
end

function ArchiveInfoFrameExModel:GetDownAutoJumpCreate(value)
  return self.downAutoJumpCreate
end

function ArchiveInfoFrameExModel:SetTagCache(tags)
  self.tagCache = {}
  if "table" == type(tags) then
    local interface = GetInst("MapBindTagsInterface")
    local slot = 1
    for index, tag in ipairs(tags or {}) do
      if interface:IsTagCanShow(tag) then
        local temp = table.clone(tag)
        temp.rptInfo = {
          slot = slot + 1,
          cid = temp.id,
          standby1 = temp.content,
          standby2 = interface:GetTagRptBy2(temp)
        }
        table.insert(self.tagCache, temp)
        slot = slot + 1
      end
    end
    table.sort(self.tagCache, function(a, b)
      return interface:GetTagSortValue(a) > interface:GetTagSortValue(b)
    end)
  end
end

function ArchiveInfoFrameExModel:GetTagCache()
  return self.tagCache
end

function ArchiveInfoFrameExModel:GetTagCacheById(id)
  if id and id ~= "" then
    local idstr = tostring(id)
    for index, tag in ipairs(self.tagCache) do
      if tostring(tag.id) == idstr then
        return tag
      end
    end
  end
end

function ArchiveInfoFrameExModel:GetIsBanReport()
  print("IsBanReport incomingParam= ", self.data.incomingParam.isBanReport)
  return self.data.incomingParam.isBanReport
end
