local MsgGroupModel = Class("MsgGroupModel", ClassList.UIBaseModel)

function MsgGroupModel:Create(param)
  return ClassList.MsgGroupModel.new(param)
end

function MsgGroupModel:Init(param)
  self.super:Init(param)
  self.pageID = 0
  self.msgData = {}
  self.reSort = true
  self.tabReports = {}
end

function MsgGroupModel:GetMsgData()
  self:SetreSortValue(false)
  local list, id_list = self:OrganizeData()
  self.msgData.origin = list
  self.msgData.id_format = id_list
  return self.msgData
end

function MsgGroupModel:GetMsgTitleCount()
  local list = self:GetMsgData()
  return #list.origin
end

function MsgGroupModel:GetPageTabItemDataByIndex(idx)
  local list = self:GetMsgData()
  return list.origin[idx]
end

function MsgGroupModel:SetreSortValue(value)
  self.reSort = value
end

function MsgGroupModel:GetPageListMsgItemIndex(idx)
  local page = self:GetCurPageID()
  local data = GetInst("MessageCenterDataMgr"):GetChannelMsgListItemByIndex(page, idx)
  return data
end

function MsgGroupModel:SetCurPageID(id)
  self.pageID = id
end

function MsgGroupModel:GetCurPageID()
  return self.pageID
end

function MsgGroupModel:SetCurPageIdx(idx)
  self.pageIdx = idx
end

function MsgGroupModel:GetCurPageIdx()
  return self.pageIdx or 1
end

function MsgGroupModel:SetTopTabIdx(idx)
  self.topTabIdx = idx
end

function MsgGroupModel:GetTopTabIdx()
  return self.topTabIdx
end

function MsgGroupModel:OrganizeData()
  local tabIdx = self:GetTopTabIdx()
  local titlelist = GetInst("MessageCenterDataMgr"):GetTreeSubChannels(tabIdx, true)
  local isDeveloper = GetInst("MessageCenterDataMgr"):GetIsDeveloper()
  local sortlist = {}
  local id_list = {}
  for i, v in ipairs(titlelist or {}) do
    table.insert(sortlist, v)
    id_list[v.title_id] = v
  end
  return sortlist, id_list
end

function MsgGroupModel:CheckTabReport(id)
  local lastValue = self.tabReports[tostring(id)]
  self.tabReports[tostring(id)] = true
  return lastValue
end
