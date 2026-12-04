local ResourceShopItemDetailModel = Class("ResourceShopItemDetailModel", ClassList.UIBaseModel)

function ResourceShopItemDetailModel:Create(param)
  return ClassList.ResourceShopItemDetailModel.new(param)
end

function ResourceShopItemDetailModel:Init()
  self:Reset()
end

function ResourceShopItemDetailModel:Reset()
  self.data.showType = self.define.showType.none
  self.data.createType = self.define.createType.none
  self.data.itemInfo = {
    src_list = "",
    bq1 = "",
    bq2 = "",
    bq3 = "",
    type = "1",
    open = "1",
    name = "",
    desc = "",
    thumb_index = "0"
  }
  self.data.tempSelectTagIds = {}
  self.data.otherData = {}
end

function ResourceShopItemDetailModel:OrganizeData()
  ResetResShopZipDir()
  local incomingParam = self:GetIncomingParam()
  if incomingParam then
    if incomingParam.showType then
      self:SetShowType(incomingParam.showType)
    end
    if incomingParam.createType then
      self:SetCreateType(incomingParam.createType)
    end
    if incomingParam.otherData then
      self:SetOtherData(incomingParam.otherData)
    end
    if incomingParam.itemInfo then
      self:SetItemInfo(incomingParam.itemInfo)
      local selfUin = AccountManager:getUin()
      if selfUin == incomingParam.itemInfo.uin then
        self:SetItemInfoByKey("isConcerned", true)
      elseif CanFollowPlayer(incomingParam.itemInfo.uin) then
        self:SetItemInfoByKey("isConcerned", false)
      else
        self:SetItemInfoByKey("isConcerned", true)
      end
      self:SetItemInfoByKey("prizeStatus", incomingParam.itemInfo.prizeStatus or 0)
      local isCollected = GetInst("ResourceService"):GoodsIsSelfCollection(incomingParam.itemInfo.uin .. "_" .. incomingParam.itemInfo.id)
      self:SetItemInfoByKey("isCollected", isCollected)
      local resDownloadStates = {}
      local reslist = GetInst("ResourceService"):GetSkuResourceInfo(incomingParam.itemInfo.uin .. "_" .. incomingParam.itemInfo.id)
      local states = GetInst("ResourceDataManager"):CheckResLocalStatus(reslist)
      for i = 1, #incomingParam.itemInfo.list_detail do
        local aResourceId = incomingParam.itemInfo.list_detail[i].id
        if not string.find(aResourceId, "_") then
          resDownloadStates[incomingParam.itemInfo.uin .. "_" .. aResourceId] = SkuDownloadStatus.Download
        else
          resDownloadStates[aResourceId] = SkuDownloadStatus.Download
        end
      end
      for k, v in pairs(states) do
        if not string.find(k, "_") then
          resDownloadStates[incomingParam.itemInfo.uin .. "_" .. k] = SkuDownloadStatus.AlreadyDownload
        else
          resDownloadStates[k] = SkuDownloadStatus.AlreadyDownload
        end
      end
      self:SetItemInfoByKey("resDownloadStates", resDownloadStates)
    end
  end
end

function ResourceShopItemDetailModel:SetShowType(showType)
  self.data.showType = showType
  self.define.curShowType = showType
end

function ResourceShopItemDetailModel:GetShowType()
  return self.data.showType
end

function ResourceShopItemDetailModel:SetCreateType(createType)
  self.data.createType = createType
end

function ResourceShopItemDetailModel:GetCreateType()
  return self.data.createType
end

function ResourceShopItemDetailModel:SetOtherData(otherData)
  self.data.otherData = otherData
end

function ResourceShopItemDetailModel:GetOtherData()
  return self.data.otherData
end

function ResourceShopItemDetailModel:SetItemInfo(itemInfo)
  self.data.itemInfo = copy_table(itemInfo)
end

function ResourceShopItemDetailModel:SetItemInfoByKey(key, value)
  self.data.itemInfo[key] = value
end

function ResourceShopItemDetailModel:GetItemInfo()
  return self.data.itemInfo
end

function ResourceShopItemDetailModel:ClearTempSelectTagIds()
  self.data.tempSelectTagIds = {}
end

function ResourceShopItemDetailModel:AddTempSelectTagId(tagId)
  for i = 1, self.define.maxTagNum do
    if not self.data.tempSelectTagIds[i] or self.data.tempSelectTagIds[i] == 0 then
      self.data.tempSelectTagIds[i] = tagId
      break
    end
  end
end

function ResourceShopItemDetailModel:DelTempSelectTagId(tagId)
  local key = 0
  for k, v in pairs(self.data.tempSelectTagIds) do
    if v == tagId then
      key = k
      break
    end
  end
  if key ~= 0 then
    table.remove(self.data.tempSelectTagIds, key)
  end
end

function ResourceShopItemDetailModel:IsTagIdInTempTagIds(tagId)
  local isIn = false
  for k, v in pairs(self.data.tempSelectTagIds) do
    if v == tagId then
      isIn = true
      break
    end
  end
  return isIn
end

function ResourceShopItemDetailModel:GetTempSelectTagCount()
  local count = 0
  for k, v in pairs(self.data.tempSelectTagIds) do
    if 0 < v then
      count = count + 1
    end
  end
  return count
end

function ResourceShopItemDetailModel:GetTempSelectTagIds()
  return self.data.tempSelectTagIds
end
