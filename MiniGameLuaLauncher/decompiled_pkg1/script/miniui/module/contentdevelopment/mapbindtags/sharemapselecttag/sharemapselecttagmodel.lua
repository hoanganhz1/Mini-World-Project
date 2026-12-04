local ShareMapSelectTagModel = Class("ShareMapSelectTagModel", ClassList.UIBaseModel)

function ShareMapSelectTagModel:Create(param)
  return ClassList.ShareMapSelectTagModel.new(param)
end

function ShareMapSelectTagModel:Init(param)
  self.super:Init(param)
end

function ShareMapSelectTagModel:Refresh()
  local param = self:GetIncomingParam() or {}
  self.maxSelectedCnt = 7
  self:InitArg(param.label, param.data, param.selected, param.createtime, param.worldtype)
end

function ShareMapSelectTagModel:GetCurMapCreateTime()
  local param = self:GetIncomingParam() or {}
  return param.createtime
end

function ShareMapSelectTagModel:GetCurMapWorldType()
  local param = self:GetIncomingParam() or {}
  return param.worldtype
end

function ShareMapSelectTagModel:CheckWorldType(curtype, worldtype)
  if worldtype == "" then
    return true
  end
  curtype = tostring(curtype)
  local allow = string.split(worldtype, ",")
  for i, v in ipairs(allow) do
    if curtype == v then
      return false
    end
  end
  return true
end

function ShareMapSelectTagModel:CheckCreateTime(curtime, createtime)
  if createtime == 0 then
    return true
  end
  if createtime <= curtime then
    return true
  end
  return false
end

function ShareMapSelectTagModel:InitArg(label, data, selected, createtime, worldtype)
  self.tagSelectData = selected or {}
  self.tagPoolData = {}
  self.maxSelectedCnt = tonumber(data.tag_max_count) or 7
  if data.activityTags and #data.activityTags > 0 then
    local param = {
      title = GetS(28936),
      tags = {}
    }
    for index, value in ipairs(data.activityTags) do
      if value.status == 0 and self:CheckCreateTime(createtime, value.map_create_time) and self:CheckWorldType(worldtype, value.world_type) then
        local temp = copy_table(value)
        temp.id = value.tag_id
        if not temp.level then
          temp.level = 2
        end
        table.insert(param.tags, temp)
      end
    end
    table.insert(self.tagPoolData, param)
  end
  if data.labelTags and 0 < #data.labelTags then
    local wfTags = {
      title = GetS(28953),
      groups = {}
    }
    for index, value in ipairs(data.labelTags) do
      if value.tags and next(value.tags) then
        local data = {
          title = value.label_content or "",
          tags = {}
        }
        for _, tag in ipairs(value.tags) do
          if tag.status == 0 then
            local temp = copy_table(tag)
            temp.id = tag.tag_id
            temp.tag_id = nil
            if not temp.level then
              temp.level = 1
            end
            table.insert(data.tags, temp)
          end
        end
        if 0 < #data.tags then
          if value.label_id == label then
            table.insert(wfTags.groups, 1, data)
          else
            table.insert(wfTags.groups, data)
          end
        end
      end
    end
    if 0 < #wfTags.groups then
      table.insert(self.tagPoolData, wfTags)
    end
  end
  if data.otherTags and 0 < #data.otherTags then
    for index, value in ipairs(data.otherTags) do
      if value.tags and next(value.tags) then
        local data = {
          title = value.content or "",
          tags = {}
        }
        for _, tag in ipairs(value.tags) do
          if tag.status == 0 then
            local temp = copy_table(tag)
            temp.id = tag.tag_id
            temp.tag_id = nil
            if not temp.level then
              temp.level = 1
            end
            table.insert(data.tags, temp)
          end
        end
        if 0 < #data.tags then
          table.insert(self.tagPoolData, data)
        end
      end
    end
  end
end

function ShareMapSelectTagModel:GetSelectedData()
  self.tagSelectData.max = self.maxSelectedCnt
  return self.tagSelectData
end

function ShareMapSelectTagModel:GetSureSelectedData()
  local temp = copy_table(self.tagSelectData or {})
  temp.max = nil
  return temp
end

function ShareMapSelectTagModel:GetTagPoolData()
  return self.tagPoolData
end

function ShareMapSelectTagModel:IsSelectedFull()
  return #self.tagSelectData >= self.maxSelectedCnt
end

function ShareMapSelectTagModel:GetMaxLimit()
  return self.maxSelectedCnt or 7
end

function ShareMapSelectTagModel:TransTagInfo(tagInfo)
  if tagInfo and tagInfo.content then
    if tagInfo.content and tagInfo.id then
      return tagInfo
    else
      for index, oneData in ipairs(self.tagPoolData or {}) do
        if oneData.tags and #oneData.tags > 0 then
          for index, tag in ipairs(oneData.tags) do
            if tag.content == tagInfo.content then
              return tag
            end
          end
        elseif oneData.groups and 0 < #oneData.groups then
          for index, group in ipairs(oneData.groups) do
            if group.tags and #group.tags > 0 then
              for index, tag in ipairs(group.tags) do
                if tag.content == tagInfo.content then
                  return tag
                end
              end
            end
          end
        end
      end
      return tagInfo
    end
  end
end

function ShareMapSelectTagModel:SetTagSelected(tagInfo, selected)
  tagInfo = self:TransTagInfo(tagInfo)
  if tagInfo and tagInfo.content then
    if selected then
      if #self.tagSelectData >= self.maxSelectedCnt then
        ShowGameTips(GetS(28954))
        return
      end
      for index, temp in ipairs(self.tagSelectData) do
        if tagInfo.id and tagInfo.id == temp.id then
          return
        end
        if tagInfo.content == temp.content then
          return
        end
      end
      table.insert(self.tagSelectData, tagInfo)
      return true
    else
      local changed = false
      for index = #self.tagSelectData, 1, -1 do
        temp = self.tagSelectData[index]
        if tagInfo.id and tagInfo.id == temp.id then
          table.remove(self.tagSelectData, index)
          changed = true
        elseif tagInfo.content == temp.content then
          table.remove(self.tagSelectData, index)
          changed = true
        end
      end
      return changed
    end
  end
end

function ShareMapSelectTagModel:GetTagSelected(tagInfo)
  if tagInfo and tagInfo.content then
    for index, temp in ipairs(self.tagSelectData) do
      if tagInfo.id and tagInfo.id == temp.id then
        return true
      end
      if tagInfo.content == temp.content then
        return true
      end
      if tagInfo.level and tagInfo.level == 2 and temp.level and temp.level == 2 then
        return false, temp
      end
    end
  end
  return false
end

function ShareMapSelectTagModel:GetSureCallBack()
  local param = self:GetIncomingParam() or {}
  local cb = param.sureCallBack
  if "function" ~= type(cb) then
    function cb()
    end
  end
  return cb
end
