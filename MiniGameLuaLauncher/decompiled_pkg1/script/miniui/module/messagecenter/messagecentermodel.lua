local MessageCenterModel = Class("MessageCenterModel", ClassList.UIBaseModel)

function MessageCenterModel:Create(param)
  return ClassList.MessageCenterModel.new(param)
end

function MessageCenterModel:Init(param)
  self.super:Init(param)
  self:InitTabListItem()
  self.secTabList = {}
  self.tabReports = {}
end

function MessageCenterModel:InitTabListItem()
  local tabList = {
    [self.define.pageType.SYS_MSG] = {
      title = GetS(9310002),
      group = 1,
      typeIdx = self.define.pageType.SYS_MSG
    },
    [self.define.pageType.INTER_MSG] = {
      title = GetS(9310003),
      group = 1,
      typeIdx = self.define.pageType.INTER_MSG
    },
    [self.define.pageType.MAIL] = {
      title = GetS(4080),
      group = 0,
      typeIdx = self.define.pageType.MAIL
    }
  }
  local sortlist = {}
  local treeTab = GetInst("MessageCenterDataMgr"):GetMsgCenterTabTreeCfg()
  for k, v in pairs(treeTab) do
    local title = GetInst("MessageCenterDataMgr"):GetTabTitle(v.id)
    tabList[tonumber(v.id)].sort = v.sort
    if title then
      tabList[tonumber(v.id)].title = title
    end
    table.insert(sortlist, tabList[tonumber(v.id)])
  end
  table.sort(sortlist, function(a, b)
    return a.sort < b.sort
  end)
  self:SetTabListItem(sortlist)
end

function MessageCenterModel:SetTabListItem(list)
  self.topTabList = list
end

function MessageCenterModel:GetTabListItem()
  return self.topTabList
end

function MessageCenterModel:GetTabListItemByIndex(idx)
  return self.topTabList[idx]
end

function MessageCenterModel:SetSecTabListItemByIndex(list)
  self.secTabList = list
end

function MessageCenterModel:GetSecTabListItemByIndex(idx)
  return self.secTabList[idx]
end

function MessageCenterModel:SetTabListSelIdx(idx)
  self.tabSelIdx = idx
end

function MessageCenterModel:GetTabListSelIdx()
  return self.tabSelIdx
end

function MessageCenterModel:CheckTabReport(id)
  local lastValue = self.tabReports[tostring(id)]
  self.tabReports[tostring(id)] = true
  return lastValue
end
