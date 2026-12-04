local MessageOptionModel = Class("MessageOptionModel", ClassList.UIBaseModel)

function MessageOptionModel:Create(param)
  return ClassList.MessageOptionModel.new(param)
end

function MessageOptionModel:Init(param)
  self.super:Init(param)
end

function MessageOptionModel:GetCfgStaticData()
  local cfg = GetInst("MessageCenterDataMgr"):GetOptionCfg()
  local cloneCfg = deep_copy_table(cfg)
  for i, v in ipairs(cloneCfg) do
    if v.subItem then
      local subCounts = #v.subItem
      for iSub = subCounts, 1, -1 do
        local id = v.subItem[iSub].title_id
        if not GetInst("MessageCenterDataMgr"):GetTabPushCloseEnable(id) then
          table.remove(v.subItem, iSub)
        end
      end
    end
  end
  return cloneCfg
end

function MessageOptionModel:GetTypeStaticDataByIndex(nType, idx)
  local cfg = self:GetCfgStaticData()
  local itemArr = {}
  for i, v in ipairs(cfg or {}) do
    if v.title_id == nType then
      itemArr = v.subItem
      break
    end
  end
  return itemArr[idx], #itemArr
end
