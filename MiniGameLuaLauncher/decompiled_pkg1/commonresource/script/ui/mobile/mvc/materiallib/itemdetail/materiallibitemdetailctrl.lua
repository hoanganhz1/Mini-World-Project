local MaterialLibItemDetailCtrl = Class("MaterialLibItemDetailCtrl", ClassList.UIBaseCtrl)

function MaterialLibItemDetailCtrl:Create(param)
  return ClassList.MaterialLibItemDetailCtrl.new(param)
end

function MaterialLibItemDetailCtrl:Init(param)
  self.define.showType = {
    none = 0,
    create = 1,
    lookUp = 2,
    edit = 3
  }
  self.define.createType = {
    none = 0,
    model = SkuType.model,
    plugin = SkuType.plugin,
    bluePrint = SkuType.bluePrint
  }
  self.define.createTypeName = {
    none = 0,
    model = 16102,
    plugin = 4058,
    bluePrint = 16103
  }
  self.define.templateType = {
    none = 0,
    likes = 1,
    authorName = 2,
    resourceList = 3,
    desc = 4,
    fillDesc = 5,
    tagList = 6,
    costType = 7,
    agreement = 8,
    adSwitch = 9,
    inPlugin = 10
  }
  self.define.centerPanel = {
    node = {
      {
        {
          typeIndex = self.define.templateType.resourceList,
          normalHeight = 107,
          extraHeight = 75
        },
        {
          typeIndex = self.define.templateType.costType,
          normalHeight = 75
        },
        {
          typeIndex = self.define.templateType.adSwitch,
          normalHeight = 82
        },
        {
          typeIndex = self.define.templateType.fillDesc,
          normalHeight = 271
        },
        {
          typeIndex = self.define.templateType.tagList,
          normalHeight = 75
        },
        {
          typeIndex = self.define.templateType.inPlugin,
          normalHeight = 65
        }
      },
      {
        {
          typeIndex = self.define.templateType.likes,
          normalHeight = 58
        },
        {
          typeIndex = self.define.templateType.authorName,
          normalHeight = 68
        },
        {
          typeIndex = self.define.templateType.resourceList,
          normalHeight = 107,
          extraHeight = 75
        },
        {
          typeIndex = self.define.templateType.desc,
          normalHeight = 48,
          extraHeight = 22
        },
        {
          typeIndex = self.define.templateType.tagList,
          normalHeight = 75
        },
        {
          typeIndex = self.define.templateType.inPlugin,
          normalHeight = 65
        }
      },
      {
        {
          typeIndex = self.define.templateType.resourceList,
          normalHeight = 107,
          extraHeight = 75
        },
        {
          typeIndex = self.define.templateType.costType,
          normalHeight = 75
        },
        {
          typeIndex = self.define.templateType.adSwitch,
          normalHeight = 82
        },
        {
          typeIndex = self.define.templateType.fillDesc,
          normalHeight = 271
        },
        {
          typeIndex = self.define.templateType.tagList,
          normalHeight = 75
        },
        {
          typeIndex = self.define.templateType.inPlugin,
          normalHeight = 65
        }
      }
    },
    resourceListTitle = GetS(100010) .. "(%d/%d)",
    resourceMaxNum = 10,
    resourceRowNum = 6
  }
  self.define.selectTagView = {
    title = GetS(16255),
    tips = GetS(16256) .. "\239\188\136%d/%d\239\188\137",
    tagWidth = 85,
    tagHeight = 55,
    tagOffsetX = 55,
    titleOffsetX = 15,
    titleOffsetY = 35
  }
  self.define.maxTagNum = 3
  self.define.sensitiveWordTips = GetS(121)
  self.define.copyTips = GetS(739)
  self.define.inReviewTips = GetS(16264)
  self.define.reviewFailedTips = GetS(16266)
  self.define.prizeState = {
    none = 0,
    like = 1,
    unLike = 2
  }
  self.define.prizeTips = {
    unDownload = GetS(16303),
    isSelf = GetS(16304),
    alreadyPrized = GetS(16305)
  }
  self.define.disableTips = GetS(3460)
  self.define.resourceShopTitle = GetS(16110)
  self.define.resourceShopReportId = 109
  self.define.downloadFgWidth = 409
  self.define.downloadingTips = 16224
  self.define.unSelectResource = 16245
  self.define.unFillNameOrDesc = 16259
  self.define.unSelectTag = 16360
  self.define.unInputCostNum = 16375
  self.define.canNotConcernSelf = 16312
  self.define.alreadyConcerned = 4752
  self.define.enableConfirmTipsId = 16257
  self.define.agreementTipsId = 16122
  self.define.agreementTitleId = 3838
  self.define.agreementContentId = 16137
  self.define.unAgreeTipsId = 16320
  self.define.uploadFailedId = 16261
  self.define.downTypeName = {
    block = 3931,
    actor = 3932,
    item = 3933,
    crafting = 1231,
    furnace = 1230,
    plot = 11006,
    status = 9550
  }
  self.define.downTypeCount = 7
  self.define.curDownType = 0
  self.define.pluginData = {}
  self.define.pluginUuid = ""
  self.define.curShowType = self.define.showType.create
  self.define.curItemId = ""
  self.define.pluginResLegal = true
  self.define.itemInfoBeforeEdit = nil
end

function MaterialLibItemDetailCtrl:Start()
  self.view:CreateTemplates()
  self.view.root:setUpdateTime(0.05)
end

function MaterialLibItemDetailCtrl:Refresh()
  self.model:OrganizeData()
  local showType = self.model:GetShowType()
  local createType = self.model:GetCreateType()
  local itemInfo = self.model:GetItemInfo()
  local otherData = self.model:GetOtherData()
  if createType == self.define.createType.plugin then
    self.define.pluginData = {}
    self.define.pluginUuid = ""
    self:LoadPluginData(otherData)
    local isUpdating = GetInst("ResourceDataManager"):IsSelfPluginPackageInUpdating(itemInfo)
    if isUpdating and itemInfo.pluginInfolist_update then
      local ok, json = pcall(JSON.decode, JSON, itemInfo.pluginInfolist_update)
      if ok then
        self.define.pluginData = json
      end
    elseif itemInfo.pluginInfolist then
      local ok, json = pcall(JSON.decode, JSON, itemInfo.pluginInfolist)
      if ok then
        self.define.pluginData = json
      end
    end
  end
  if itemInfo.uin and itemInfo.id then
    self.define.curItemId = itemInfo.uin .. "_" .. itemInfo.id
  end
  self.view:InitPanel(showType, createType, itemInfo, otherData)
  
  local function callback(itemId, prizeStatus)
    self.model:SetItemInfoByKey("prizeStatus", prizeStatus)
    local itemInfo = self.model:GetItemInfo()
    self.view:UpdateCenterPanel(showType, createType, itemInfo, otherData)
  end
  
  if itemInfo.uin and itemInfo.id then
    GetInst("ResourceService"):ReqSkuPrizeStatus(self.define.curItemId, callback)
  end
  self.view:ShieldListView(true)
  if createType == self.define.createType.model then
    self:StartRollingLoadResIcon()
  end
end

function MaterialLibItemDetailCtrl:Reset()
  self.model:Reset()
  self.view:ShieldListView(false)
  self:StopRollingLoadResIcon()
end

function MaterialLibItemDetailCtrl:LoadPluginData(otherData)
  if otherData and otherData.pluginData then
    self.model:SetItemInfoByKey("name", otherData.name)
    self.model:SetItemInfoByKey("type", self.define.createType.plugin)
    self.define.pluginUuid = otherData.uuid
    self.define.pluginResLegal = true
    if otherData.pluginData then
      self.define.pluginData = otherData.pluginData
      self.define.pluginResLegal = otherData.pluginResLegal
    end
    self:LoadPluginRes(otherData.shopId)
  end
end

function MaterialLibItemDetailCtrl:StartRollingLoadResIcon()
  local function load()
    local itemInfo = self.model:GetItemInfo()
    
    self.view:loadResIcon(itemInfo, self.model:GetShowType())
  end
  
  threadpool:delay(5, function()
    self.define.rollingLoadResSeq = threadpool:timer(2592000, 5, load, nil)
  end)
end

function MaterialLibItemDetailCtrl:StopRollingLoadResIcon()
  threadpool:kick(self.define.rollingLoadResSeq)
end

function MaterialLibItemDetailCtrl:SetGridItemIcon(itemIcon, data)
  self.view:SetGridItemIcon(itemIcon, data)
end

function MaterialLibItemDetailCtrl:CloseBtnClicked()
  local incomingParam = self.model:GetIncomingParam()
  if incomingParam and incomingParam.callback then
    incomingParam.callback()
  end
  local tipsCtrl = GetInst("UIManager"):GetCtrl("MaterialLibItemTips")
  if tipsCtrl then
    tipsCtrl:CloseBtnClicked()
  end
  local ctrl = GetInst("UIManager"):GetCtrl("MaterialLibModel")
  if ctrl then
    ctrl:CloseBtnClicked()
  end
  GetInst("UIManager"):Close(self.define.uiName)
  local isFromLobby = GetInst("ResourceDataManager"):GetIsFromLobby()
  if isFromLobby == ResourceCenterOpenFrom.FromMap and not ClientCurGame:isOperateUI() then
    ClientCurGame:setOperateUI(true)
  end
end

function MaterialLibItemDetailCtrl:TagBtnClicked()
  local showType = self.model:GetShowType()
  local itemInfo = self.model:GetItemInfo()
  local createType = self.model:GetCreateType()
  if showType == self.define.showType.lookUp then
    local ctrl = GetInst("UIManager"):GetCtrl("MaterialLib")
    if ctrl and ctrl.JumpToKindFixedLabel then
      local tagIndex = this:GetClientID()
      local tagId = tonumber(itemInfo["bq" .. tagIndex])
      ctrl:JumpToKindFixedLabel(tagId, createType)
    end
    self:CloseBtnClicked()
  else
    local isSelectTag = self.view:IsSelectTag()
    if not isSelectTag then
      self:SetTempTagIds()
      local tempSelectTagIds = self.model:GetTempSelectTagIds()
      local tags = GetInst("ResourceConfig"):GetCfgByKey("resourceTags")
      for i = 1, #tags do
        local aTags = tags[i]
        if aTags.id == createType then
          self.view:ShowSelectTagView(aTags.tags, tempSelectTagIds)
          break
        end
      end
    else
      local tempTagCount = self.model:GetTempSelectTagCount()
      local tagId = this:GetClientID()
      if 0 < tagId then
        local isIn = self.model:IsTagIdInTempTagIds(tagId)
        if not isIn then
          if tempTagCount < self.define.maxTagNum then
            self.model:AddTempSelectTagId(tagId)
            self.view:SelectTag(this, true, tempTagCount + 1)
          end
        else
          self.model:DelTempSelectTagId(tagId)
          self.view:SelectTag(this, false, tempTagCount - 1)
        end
      end
    end
  end
end

function MaterialLibItemDetailCtrl:SetTempTagIds()
  self.model:ClearTempSelectTagIds()
  local itemInfo = self.model:GetItemInfo()
  if itemInfo then
    if itemInfo.bq1 and itemInfo.bq1 ~= "" then
      self.model:AddTempSelectTagId(tonumber(itemInfo.bq1))
    end
    if itemInfo.bq2 and itemInfo.bq2 ~= "" then
      self.model:AddTempSelectTagId(tonumber(itemInfo.bq2))
    end
    if itemInfo.bq3 and itemInfo.bq3 ~= "" then
      self.model:AddTempSelectTagId(tonumber(itemInfo.bq3))
    end
  end
end

function MaterialLibItemDetailCtrl:IsSelectedTag()
  local itemInfo = self.model:GetItemInfo()
  local isSelected = false
  if itemInfo then
    if itemInfo.bq1 and itemInfo.bq1 ~= "" then
      isSelected = true
    end
    if itemInfo.bq2 and itemInfo.bq2 ~= "" then
      isSelected = true
    end
    if itemInfo.bq3 and itemInfo.bq3 ~= "" then
      isSelected = true
    end
  end
  return isSelected
end

function MaterialLibItemDetailCtrl:SetTagIds()
  local tempSelectTagIds = self.model:GetTempSelectTagIds()
  local index = 0
  for i = 1, self.define.maxTagNum do
    self.model:SetItemInfoByKey("bq" .. i, "")
  end
  for k, v in pairs(tempSelectTagIds) do
    if k <= self.define.maxTagNum then
      index = index + 1
      self.model:SetItemInfoByKey("bq" .. index, tostring(v))
    end
  end
end

function MaterialLibItemDetailCtrl:SelectTagCloseBtnClicked()
  self.view:HideSelectTagView()
end

function MaterialLibItemDetailCtrl:SelectTagConfirmBtnClicked()
  self:SetTagIds()
  local showType = self.model:GetShowType()
  local createType = self.model:GetCreateType()
  local itemInfo = self.model:GetItemInfo()
  local otherData = self.model:GetOtherData()
  self.view:UpdateCenterPanel(showType, createType, itemInfo, otherData)
  self.view:HideSelectTagView()
end

function MaterialLibItemDetailCtrl:EnableSaleBtnClicked()
  local itemInfo = self.model:GetItemInfo()
  
  local function callback(itemId)
    print("\228\184\138\230\158\182\230\136\144\229\138\159: " .. itemId)
    self:CloseBtnClicked()
    if GetInst("UIManager"):GetCtrl("MaterialLibMine").AddItemCallback then
      GetInst("UIManager"):GetCtrl("MaterialLibMine"):AddItemCallback(itemId)
    end
  end
  
  if itemInfo.src_list == "" and itemInfo.type == self.define.createType.model then
    ShowGameTips(GetS(self.define.unSelectResource))
  elseif IsEmptyString(itemInfo.name) or IsEmptyString(itemInfo.desc) then
    ShowGameTips(GetS(self.define.unFillNameOrDesc))
  elseif CheckFilterString(itemInfo.name) or CheckFilterString(itemInfo.desc) then
    ShowGameTips(self.define.sensitiveWordTips)
  elseif not self:IsSelectedTag() then
    ShowGameTips(GetS(self.define.unSelectTag))
  elseif self:IsInputCostNum() then
    ShowGameTips(GetS(self.define.unInputCostNum))
  elseif itemInfo.type == self.define.createType.plugin and not self.define.pluginResLegal then
    ShowGameTips(GetS(self.define.uploadFailedId))
  else
    local function loopMessageBox(isShowAgree)
      MessageBox(5, GetS(self.define.enableConfirmTipsId), function(btn)
        if btn == "left" then
          local isAgree = self.view:IsAgree()
          
          if isAgree then
            GetInst("ResourceService"):ReqPreUploadSku(itemInfo, callback)
          else
            ShowGameTips(GetS(self.define.unAgreeTipsId))
            threadpool:delay(0.01, function()
              loopMessageBox(false)
            end)
          end
        end
        self.view:ShowAgreement(false)
      end)
      self.view:ShowAgreement(true, isShowAgree)
    end
    
    loopMessageBox(true)
  end
end

function MaterialLibItemDetailCtrl:LoadPluginRes(shopId)
  self.model:SetItemInfoByKey("src_list", shopId)
  self.define.curItemId = shopId
  self.model:SetItemInfoByKey("thumb_index", "1")
  self.model:SetItemInfoByKey("uuid", self.define.pluginUuid)
  local ok, jsonstr = pcall(JSON.encode, JSON, self.define.pluginData)
  if ok then
    self.model:SetItemInfoByKey("pluginInfolist", jsonstr)
  end
end

function MaterialLibItemDetailCtrl:DiscardBtnClicked()
  local itemInfo = self.model:GetItemInfo()
  
  local function callback()
    self:CloseBtnClicked()
  end
  
  GetInst("UIManager"):GetCtrl("MaterialLib"):ItemDeleteBtnClicked(itemInfo.uin .. "_" .. itemInfo.id, callback)
end

function MaterialLibItemDetailCtrl:ResourceBtnClicked()
  local showType = self.model:GetShowType()
  if showType == self.define.showType.create then
    local resList = self.model:GetItemInfo().src_list
    resList = utils.split(resList, ",")
    
    local function callback(resTable)
      self:SelectRes(resTable)
    end
    
    GetInst("UIManager"):Open("ResourceCenterSelectFolder", {
      textTitle = GetS(16249),
      restype = CUSTOM_MODEL_TYPE,
      uitype = ResourceCenterSelectFolderUIType.SelectResource,
      selectRes = resList,
      callback = callback
    })
  else
    local itemIndex = this:GetClientID()
    if self.view:GetChooseItemIndex() ~= itemIndex then
      local itemInfo = self.model:GetItemInfo()
      local resId = self.view:GetChooseItemResId(self.model:GetShowType(), itemIndex, itemInfo)
      local downloadState = GetSkuDownloadStatus(resId)
      if downloadState and downloadState == SkuDownloadStatus.Downloading then
        ShowGameTips(GetS(16316))
      else
        self.view:ShowChooseItem(itemIndex)
        
        local function callback(state)
          if state == 4 then
            self.view:ShowChooseItem(-1)
          end
        end
        
        local param = {}
        param.itemInfo = itemInfo
        param.resId = resId
        param.curIndex = itemIndex
        param._callback = callback
        if getglobal("MaterialLibModel"):IsShown() then
          local ctrl = GetInst("UIManager"):GetCtrl("MaterialLibModel")
          if ctrl then
            ctrl.model:SetIncomingParam(param)
            ctrl:Refresh()
          end
        else
          GetInst("UIManager"):Open("MaterialLibModel", param)
        end
      end
    end
  end
end

function MaterialLibItemDetailCtrl:SelectRes(resList)
  local src_list = ""
  for i = 1, #resList do
    aRes = resList[i]
    src_list = src_list .. aRes
    if i ~= #resList then
      src_list = src_list .. ","
    end
  end
  self.model:SetItemInfoByKey("src_list", src_list)
  self.model:SetItemInfoByKey("thumb_index", "1")
  local showType = self.model:GetShowType()
  local creatType = self.model:GetCreateType()
  local itemInfo = self.model:GetItemInfo()
  self.view:UpdateTopPanel(showType, creatType, itemInfo)
  self.view:UpdateCenterPanel(showType, creatType, itemInfo)
end

function MaterialLibItemDetailCtrl:NameEditBoxFocusLost()
  local text = this:GetText()
  if CheckFilterString(text) then
    ShowGameTips(self.define.sensitiveWordTips)
  end
  self.model:SetItemInfoByKey("name", text)
end

function MaterialLibItemDetailCtrl:FillDescEditBoxFocusLost()
  local text = this:GetText()
  if CheckFilterString(text) then
    ShowGameTips(self.define.sensitiveWordTips)
  end
  self.model:SetItemInfoByKey("desc", text)
end

function MaterialLibItemDetailCtrl:ChangeIconBtnClicked()
  local showType = self.model:GetShowType()
  local creatType = self.model:GetCreateType()
  local itemInfo = self.model:GetItemInfo()
  local resList = itemInfo.src_list
  resList = utils.split(resList, ",")
  local selectResIndex = tonumber(itemInfo.thumb_index)
  if selectResIndex < #resList then
    selectResIndex = selectResIndex + 1
  else
    selectResIndex = 1
  end
  self.model:SetItemInfoByKey("thumb_index", tostring(selectResIndex))
  itemInfo = self.model:GetItemInfo()
  self.view:UpdateTopPanel(showType, creatType, itemInfo)
end

function MaterialLibItemDetailCtrl:CollectBtnClicked()
  local showType = self.model:GetShowType()
  local creatType = self.model:GetCreateType()
  local itemInfo = self.model:GetItemInfo()
  local exData = {
    standby1 = itemInfo.type,
    cid = tostring(G_GetFromMapid())
  }
  standReportEvent("5", "MINI_CREATIONCENTER_RESOURCEDETAIL_1", "Favorite", "click", exData)
  
  local function callback()
    self.model:SetItemInfoByKey("isCollected", not itemInfo.isCollected)
    local itemInfo = self.model:GetItemInfo()
    local skuInfoCache = GetInst("ResourceService"):GetData("shop", "skuInfoCache")
    local itemId = "" .. itemInfo.uin .. "_" .. itemInfo.id
    if skuInfoCache and skuInfoCache[itemId] then
      itemInfo.collect = skuInfoCache[itemId].collect
    end
    self.view:UpdateTopPanel(showType, creatType, itemInfo)
    local ctrl = GetInst("UIManager"):GetCtrl("MaterialLib"):GetCurCtrl()
    if ctrl and ctrl.UpdateCurPageView then
      ctrl:UpdateCurPageView()
    end
  end
  
  local isCollected
  if itemInfo.isCollected then
    isCollected = true
  end
  GetInst("UIManager"):GetCtrl("MaterialLib"):ItemCollectBtnClicked(itemInfo.uin .. "_" .. itemInfo.id, isCollected, callback)
end

function MaterialLibItemDetailCtrl:CopyIdBtnClicked()
  local itemInfo = self.model:GetItemInfo()
  local text = "" .. getShortUin(itemInfo.uin)
  GetClientInfo():clickCopy(text)
  ShowGameTipsWithoutFilter(text .. " " .. self.define.copyTips)
end

function MaterialLibItemDetailCtrl:ConcernBtnClicked()
  local itemInfo = self.model:GetItemInfo()
  if GetInst("ResourceDataManager"):ItemOwnerIsSelf(itemInfo) then
    ShowGameTips(GetS(self.define.canNotConcernSelf))
  elseif itemInfo.isConcerned then
    ShowGameTips(GetS(self.define.alreadyConcerned))
  else
    ReqFollowPlayer(itemInfo.uin, true)
    self.model:SetItemInfoByKey("isConcerned", true)
    local showType = self.model:GetShowType()
    local creatType = self.model:GetCreateType()
    local itemInfo = self.model:GetItemInfo()
    self.view:UpdateCenterPanel(showType, creatType, itemInfo)
  end
end

function MaterialLibItemDetailCtrl:LikeBtnClicked()
  self:PrizeItem(true)
end

function MaterialLibItemDetailCtrl:UnLikeBtnClicked()
  self:PrizeItem(false)
end

function MaterialLibItemDetailCtrl:PrizeItem(isLike)
  local showType = self.model:GetShowType()
  local creatType = self.model:GetCreateType()
  local itemInfo = self.model:GetItemInfo()
  
  local function callback(itemId, prizeStatus)
    self.model:SetItemInfoByKey("prizeStatus", prizeStatus)
    local curLikeNum = itemInfo.ding or 0
    local curUnLikeNum = itemInfo.cai or 0
    self.model:SetItemInfoByKey("ding", curLikeNum)
    self.model:SetItemInfoByKey("cai", curUnLikeNum)
    local itemInfo = self.model:GetItemInfo()
    self.view:UpdateCenterPanel(showType, creatType, itemInfo)
  end
  
  if GetInst("ResourceDataManager"):ItemOwnerIsSelf(itemInfo) then
    ShowGameTips(self.define.prizeTips.isSelf)
  else
    local downloadState = GetSkuDownloadStatus(itemInfo.uin .. "_" .. itemInfo.id)
    if downloadState and downloadState == SkuDownloadStatus.AlreadyDownload then
      if itemInfo.prizeStatus ~= 0 then
        ShowGameTips(self.define.prizeTips.alreadyPrized)
      else
        local prizeStatus = 0
        if isLike then
          prizeStatus = self.define.prizeState.like
        else
          prizeStatus = self.define.prizeState.unLike
        end
        GetInst("ResourceService"):ReqSetSkuPrizeStatus(itemInfo.uin .. "_" .. itemInfo.id, prizeStatus, callback)
      end
    else
      ShowGameTips(self.define.prizeTips.unDownload)
    end
  end
end

function MaterialLibItemDetailCtrl:AuthorSearchBtnClicked()
  local itemInfo = self.model:GetItemInfo()
  local authorUin = itemInfo.uin
  GetInst("MaterialLibCommSearchToolbarCtrl"):SearchBtnOnClick(authorUin, 1)
  self:CloseBtnClicked()
end

function MaterialLibItemDetailCtrl:DisableSaleBtnClicked()
  local itemInfo = self.model:GetItemInfo()
  
  local function callback()
    self:CloseBtnClicked()
  end
  
  GetInst("UIManager"):GetCtrl("MaterialLib"):ItemDisableSaleBtnClicked(itemInfo.uin .. "_" .. itemInfo.id, callback)
end

function MaterialLibItemDetailCtrl:CancelUpdateBtnClicked()
  local itemInfo = self.model:GetItemInfo()
  
  local function callback()
    local ctrl = GetInst("UIManager"):GetCtrl("MaterialLibMine")
    if ctrl and ctrl.RefreshBtnClick then
      ctrl:RefreshBtnClick("", nil, true)
    end
    self:CloseBtnClicked()
  end
  
  GetInst("ResourceService"):ReqCancelUpdateSku(itemInfo.uin .. "_" .. itemInfo.id, callback)
end

function MaterialLibItemDetailCtrl:DeleteBtnClicked()
  local itemInfo = self.model:GetItemInfo()
  
  local function callback()
    self:CloseBtnClicked()
  end
  
  GetInst("UIManager"):GetCtrl("MaterialLib"):ItemDeleteBtnClicked(itemInfo.uin .. "_" .. itemInfo.id, callback)
end

function MaterialLibItemDetailCtrl:ReEnableSaleBtnClicked()
  local itemInfo = self.model:GetItemInfo()
  
  local function callback()
    self:CloseBtnClicked()
  end
  
  GetInst("UIManager"):GetCtrl("MaterialLib"):ItemReEnableSaleBtnClicked(itemInfo.uin .. "_" .. itemInfo.id, callback)
end

function MaterialLibItemDetailCtrl:ReTryBtnClicked()
  local itemInfo = self.model:GetItemInfo()
  
  local function callback()
    self:CloseBtnClicked()
  end
  
  GetInst("UIManager"):GetCtrl("MaterialLib"):ItemReTryBtnClicked(itemInfo.uin .. "_" .. itemInfo.id, callback)
end

function MaterialLibItemDetailCtrl:ReTryUploadBtnClicked()
  local itemInfo = self.model:GetItemInfo()
  
  local function callback()
    self:CloseBtnClicked()
  end
  
  GetInst("UIManager"):GetCtrl("MaterialLib"):ItemReTryUploadBtnClicked(itemInfo.uin .. "_" .. itemInfo.id, callback)
end

function MaterialLibItemDetailCtrl:UpdateSaleBtnClicked()
  local itemInfo = self.model:GetItemInfo()
  
  local function callback()
    local ctrl = GetInst("UIManager"):GetCtrl("MaterialLibMine")
    if ctrl and ctrl.RefreshBtnClick then
      ctrl:RefreshBtnClick("", nil, true)
    end
    self:CloseBtnClicked()
  end
  
  local detailData = itemInfo.list_detail[1]
  if detailData and detailData.uuid then
    GetInst("ResourceService"):UpdatePluginPackageShopItemResource(detailData.uuid, callback)
  end
end

function MaterialLibItemDetailCtrl:UpdateBtnClicked()
  local itemInfo = self.model:GetItemInfo()
  
  local function callback(rspItemId, resData)
    self:DownloadCallback(rspItemId, resData)
  end
  
  GetInst("UIManager"):GetCtrl("MaterialLib"):ItemUpdateBtnClicked(itemInfo.uin .. "_" .. itemInfo.id, callback)
end

function MaterialLibItemDetailCtrl:DownloadBtnClicked()
  local itemInfo = self.model:GetItemInfo()
  local exData = {
    standby1 = itemInfo.type,
    cid = tostring(G_GetFromMapid())
  }
  standReportEvent("5", "MINI_CREATIONCENTER_RESOURCEDETAIL_1", "DownloadButton", "click", exData)
  
  local function callback(rspItemId, resData)
    self:DownloadCallback(rspItemId, resData)
  end
  
  GetInst("UIManager"):GetCtrl("MaterialLib"):ItemDownloadBtnClicked(itemInfo.uin .. "_" .. itemInfo.id, callback)
end

function MaterialLibItemDetailCtrl:DownloadCallback(rspItemId, resData)
  if not (self.model:GetItemInfo() and self.model:GetItemInfo().uin) or not self.model:GetItemInfo().id then
    return
  end
  local itemId = self.model:GetItemInfo().uin .. "_" .. self.model:GetItemInfo().id
  if itemId ~= rspItemId then
    return
  end
  if type(resData) == "table" then
    print("\229\155\158\232\176\131\228\184\139\232\189\189\232\191\155\229\186\166")
    print(resData)
    local resId = resData.resid
    local resProgress = resData.progress
    if resId and resProgress then
      local itemInfo = GetInst("ResourceService"):GetSkuInfo(rspItemId)
      itemInfo.isCollected = GetInst("ResourceService"):GoodsIsSelfCollection(rspItemId)
      local reslist = GetInst("ResourceService"):GetSkuResourceInfo(rspItemId)
      local states = GetInst("ResourceDataManager"):CheckResLocalStatus(reslist)
      itemInfo.resDownloadStates = {}
      for i = 1, #itemInfo.list_detail do
        local aResourceId = itemInfo.list_detail[i].id
        if not string.find(aResourceId, "_") then
          itemInfo.resDownloadStates[itemInfo.uin .. "_" .. aResourceId] = SkuDownloadStatus.Download
        else
          itemInfo.resDownloadStates[aResourceId] = SkuDownloadStatus.Download
        end
      end
      for k, v in pairs(states) do
        if not string.find(k, "_") then
          itemInfo.resDownloadStates[itemInfo.uin .. "_" .. k] = SkuDownloadStatus.AlreadyDownload
        else
          itemInfo.resDownloadStates[k] = SkuDownloadStatus.AlreadyDownload
        end
      end
      if not string.find(resId, "_") then
        itemInfo.resDownloadStates[itemInfo.uin .. "_" .. resId] = SkuDownloadStatus.Downloading
      else
        itemInfo.resDownloadStates[resId] = SkuDownloadStatus.Downloading
      end
      self.model:SetItemInfo(itemInfo)
    end
  else
    print("\229\155\158\232\176\131\228\184\139\232\189\189\229\174\140\230\136\144")
    local itemInfo = GetInst("ResourceService"):GetSkuInfo(rspItemId)
    itemInfo.isCollected = GetInst("ResourceService"):GoodsIsSelfCollection(rspItemId)
    local reslist = GetInst("ResourceService"):GetSkuResourceInfo(rspItemId)
    local states = GetInst("ResourceDataManager"):CheckResLocalStatus(reslist)
    itemInfo.resDownloadStates = {}
    for i = 1, #itemInfo.list_detail do
      local aResourceId = itemInfo.list_detail[i].id
      if not string.find(aResourceId, "_") then
        itemInfo.resDownloadStates[itemInfo.uin .. "_" .. aResourceId] = SkuDownloadStatus.Download
      else
        itemInfo.resDownloadStates[aResourceId] = SkuDownloadStatus.Download
      end
    end
    for k, v in pairs(states) do
      if not string.find(k, "_") then
        itemInfo.resDownloadStates[itemInfo.uin .. "_" .. k] = SkuDownloadStatus.AlreadyDownload
      else
        itemInfo.resDownloadStates[k] = SkuDownloadStatus.AlreadyDownload
      end
    end
    self.model:SetItemInfo(itemInfo)
  end
  local showType = self.model:GetShowType()
  local creatType = self.model:GetCreateType()
  local itemInfo = self.model:GetItemInfo()
  print("xxxxxxxxxxxxxxxxxxxxxxxxx")
  print(itemInfo)
  self.view:InitPanel(showType, creatType, itemInfo)
  self.view:UpdateChooseItem()
end

function MaterialLibItemDetailCtrl:ConserveEditBtnClicked()
  local itemInfo = self.model:GetItemInfo()
  local goodId = itemInfo.uin .. "_" .. itemInfo.id
  
  local function callback()
    ShowGameTips(GetS(3940), 3)
    local ctrl = GetInst("UIManager"):GetCtrl("MaterialLibMine")
    if ctrl and ctrl.RefreshBtnClick then
      ctrl:RefreshBtnClick("", nil, true)
    end
    self:CloseBtnClicked()
  end
  
  if IsEmptyString(itemInfo.desc) then
    ShowGameTips(GetS(self.define.unFillNameOrDesc))
  elseif CheckFilterString(itemInfo.desc) then
    ShowGameTips(self.define.sensitiveWordTips)
  elseif not self:IsSelectedTag() then
    ShowGameTips(GetS(self.define.unSelectTag))
  else
    local info = {
      uin_goods_id = goodId,
      bq1 = itemInfo.bq1,
      bq2 = itemInfo.bq2,
      bq3 = itemInfo.bq3,
      desc = itemInfo.desc
    }
    GetInst("ResourceService"):reqEditSkuInfo(info, callback)
  end
end

function MaterialLibItemDetailCtrl:MoreHandleBtnClicked()
  local itemInfo = self.model:GetItemInfo()
  local createType = self.model:GetCreateType()
  local status = GetSkuStatus(itemInfo.uin .. "_" .. itemInfo.id)
  if GetInst("ResourceDataManager"):ItemOwnerIsSelf(itemInfo) then
    self.view:ShowMoreHandlePanel(true, createType, itemInfo.open, status)
  else
    self.view:ShowMoreHandlePanel(false, createType, itemInfo.open, status)
  end
end

function MaterialLibItemDetailCtrl:BackBtnClicked()
  if self.define.itemInfoBeforeEdit and type(self.define.itemInfoBeforeEdit) == "table" then
    self.model:SetItemInfo(self.define.itemInfoBeforeEdit)
    local showType = self.define.showType.lookUp
    local itemInfo = self.model:GetItemInfo()
    local createType = self.model:GetCreateType()
    self.model:SetShowType(showType)
    self.view:UpdateCenterPanel(showType, createType, itemInfo)
    self.view:UpdateBottomPanel(showType, createType, itemInfo)
  else
    self:CloseBtnClicked()
  end
end

function MaterialLibItemDetailCtrl:ReportBtnClicked()
  local itemInfo = self.model:GetItemInfo()
  GetInst("ReportManager"):OpenReportView({
    tid = GetInst("ReportManager"):GetTidTypeTbl().resource_shop,
    op_uin = itemInfo.uin,
    nickname = itemInfo.nickname,
    uin_goods_id = itemInfo.uin .. "_" .. itemInfo.id
  })
end

function MaterialLibItemDetailCtrl:ShareBtnClicked()
  ShowGameTips(self.define.disableTips)
end

function MaterialLibItemDetailCtrl:EditBtnClicked()
  self:MoreHandleBtnClicked()
  local showType = self.define.showType.edit
  local itemInfo = self.model:GetItemInfo()
  local createType = self.model:GetCreateType()
  self.define.itemInfoBeforeEdit = copy_table(itemInfo)
  self.model:SetShowType(showType)
  self.view:UpdateCenterPanel(showType, createType, itemInfo)
  self.view:UpdateBottomPanel(showType, createType, itemInfo)
end

function MaterialLibItemDetailCtrl:ItemIDBtnCopyIdBtnClicked()
  self:CopyItemIdBtnClicked()
end

function MaterialLibItemDetailCtrl:CopyItemIdBtnClicked()
  local itemInfo = self.model:GetItemInfo()
  local text = "" .. itemInfo.uin .. "_" .. itemInfo.id
  GetClientInfo():clickCopy(text)
  ShowGameTipsWithoutFilter(text .. " " .. self.define.copyTips)
end

function MaterialLibItemDetailCtrl:AgreementContentBtnClicked()
  GetInst("UIManager"):Open("CommonHelp", {
    textTitle = GetS(self.define.agreementTitleId),
    textContent = GetS(self.define.agreementContentId)
  })
end

function MaterialLibItemDetailCtrl:AgreementCheckBtnClicked()
  self.view:ShowAgree()
end

function MaterialLibItemDetailCtrl:ResourceBtn_OnUpdate()
  self.view:UpdateUI_WaterMark_UI(self.model:GetShowType())
end

function MaterialLibItemDetailCtrl:IsInConfigUinList(uin)
  uin = uin or AccountManager:getUin()
  if ns_version.resource_shop_switch and ns_version.resource_shop_switch.goods_price_uin_list then
    local uinlist = utils.split(ns_version.resource_shop_switch.goods_price_uin_list, ",") or {}
    for i = 1, #uinlist do
      if uinlist[i] and tonumber(uinlist[i]) == tonumber(uin) then
        return true
      end
    end
  elseif loadDeveloperInfo then
    return g_DeveloperInfo and true or false
  end
  return false
end

function MaterialLibItemDetailCtrl:CostTypeBtnClick()
  local selfLevel = getCreateLevel() or 0
  selfLevel = 0 < selfLevel and selfLevel or 0
  if selfLevel == 0 then
    return
  end
  local code, ret = self:OpenSelectCostView()
  local selectCostTypeDef = GetInst("ResourceDataManager").define.selectCostType
  if code == ErrorCode.OK and ret and selectCostTypeDef[ret] then
    self.model:SetItemInfoByKey("fee_type", selectCostTypeDef[ret])
    self:CleanCostNum()
    local showType = self.model:GetShowType()
    local creatType = self.model:GetCreateType()
    local itemInfo = self.model:GetItemInfo()
    local otherData = self.model:GetOtherData()
    self.view:UpdateTopPanel(showType, creatType, itemInfo, otherData)
    self.view:UpdateCenterPanel(showType, creatType, itemInfo)
  end
end

function MaterialLibItemDetailCtrl:OpenSelectCostView()
  local thread_event = "SelectCostType"
  
  local function Onclose(ret)
    threadpool:notify(thread_event, ErrorCode.OK, ret)
  end
  
  local param = {close_Callback = Onclose}
  self.view:OpenSelectCostView(param)
  local code, ret = threadpool:wait(thread_event, 10000000)
  print(code, ret)
  return code, ret
end

function MaterialLibItemDetailCtrl:CloseCostTypeView()
  self.view:CloseSelectCostView()
end

function MaterialLibItemDetailCtrl:OptionBtnClick()
  local type = this:GetClientString()
  self.view:CloseSelectCostView(type)
end

function MaterialLibItemDetailCtrl:CostEditBoxFocusLost()
  local text = this:GetText()
  local num = tonumber(text) or 0
  local showType = self.model:GetShowType()
  local creatType = self.model:GetCreateType()
  local itemInfo = self.model:GetItemInfo()
  local otherData = self.model:GetOtherData()
  local selfLevel = getCreateLevel() or 0
  selfLevel = 0 < selfLevel and selfLevel or 0
  local selfCreatorDef = GetInst("ResourceDataManager").define.creatorDef[selfLevel]
  if selfCreatorDef then
    local selectCostTypeDef = GetInst("ResourceDataManager").define.selectCostType
    local costTypeCfg = selectCostTypeDef.cfg[itemInfo.fee_type or 0] or {}
    if selfCreatorDef["goods_" .. costTypeCfg.key] then
      local max = selfCreatorDef["goods_" .. costTypeCfg.key].max
      local min = selfCreatorDef["goods_" .. costTypeCfg.key].min
      if num < min then
        this:SetText(min)
        num = min
      elseif max < num then
        this:SetText(max)
        num = max
      end
    end
  else
    num = 0
  end
  self.model:SetItemInfoByKey("costNum", tostring(num))
  self.view:UpdateTopPanel(showType, creatType, itemInfo, otherData)
end

function MaterialLibItemDetailCtrl:CleanCostNum()
  getglobal("MaterialLibItemDetailCenterSlidingcostTypeEditBox"):SetText("")
  self.model:SetItemInfoByKey("costNum", nil)
end

function MaterialLibItemDetailCtrl:IsInputCostNum()
  local selectCostTypeDef = GetInst("ResourceDataManager").define.selectCostType
  local itemInfo = self.model:GetItemInfo()
  local isInput = false
  if itemInfo and itemInfo.fee_type and itemInfo.fee_type ~= selectCostTypeDef.free and (not itemInfo.costNum or itemInfo.costNum == "") then
    isInput = true
  end
  return isInput
end

function MaterialLibItemDetailCtrl:AdSwitchBtnClick()
  local itemInfo = self.model:GetItemInfo()
  local showType = self.model:GetShowType()
  local creatType = self.model:GetCreateType()
  self.model:SetItemInfoByKey("ads", itemInfo.ads == 1 and 0 or 1)
  itemInfo = self.model:GetItemInfo()
  self.view:UpdateCenterPanel(showType, creatType, itemInfo)
end

function MaterialLibItemDetailCtrl:UnlockCallBack()
  local showType = self.model:GetShowType()
  local creatType = self.model:GetCreateType()
  local itemInfo = self.model:GetItemInfo()
  self.view:UpdateBottomPanel(showType, creatType, itemInfo)
end

function MaterialLibItemDetailCtrl:UnlockBtnClicked()
  local itemInfo = self.model:GetItemInfo()
  local exData = {
    standby1 = itemInfo.type,
    standby2 = itemInfo.fee_type,
    cid = tostring(G_GetFromMapid())
  }
  standReportEvent("5", "MINI_CREATIONCENTER_RESOURCEDETAIL_1", "Purchase", "click", exData)
  
  local function callback(rspItemId, resData)
    self:UnlockCallBack()
  end
  
  GetInst("UIManager"):GetCtrl("MaterialLib"):ItemBuyBtnClicked(itemInfo.uin .. "_" .. itemInfo.id, nil, callback)
end

function MaterialLibItemDetailCtrl:ShowADBtnClicked()
  if GetClientInfo() and GetClientInfo():getApiId() == 5 then
    ShowGameTips(GetS(100512), 3)
    return
  end
  local itemInfo = self.model:GetItemInfo()
  
  local function adFinishCallBack()
    local function callback(rspItemId, resData)
      self:UnlockCallBack()
    end
    
    GetInst("UIManager"):GetCtrl("MaterialLib"):ItemBuyBtnClicked(itemInfo.uin .. "_" .. itemInfo.id, 1, callback)
  end
  
  OnReqWatchADByResourceShopUnlockGoods(adFinishCallBack)
end

function MaterialLibItemDetailCtrl:DownBtnClicked()
  self.view:UpdateDownPanel()
end

function MaterialLibItemDetailCtrl:DownPanelClicked()
  self.view:HideDownPanel()
end

function MaterialLibItemDetailCtrl:DownTypeBtnClicked()
  local index = this:GetClientID()
  if self.define.curDownType ~= index then
    self.view:UpdateDownTypeBtn(index)
  end
end

function MaterialLibItemDetailCtrl:CenterSliding_OnMouseMove()
  self.view:SetDownPanelPos()
end

function MaterialLibItemDetailCtrl:showItemInfoTips(idx, parent)
  if self.define.pluginData[self.define.curDownType] then
    local data = self.define.pluginData[self.define.curDownType][idx]
    if not data.typeName or data.typeName == "" then
      local tName = {
        self.define.downTypeName.block,
        self.define.downTypeName.actor,
        self.define.downTypeName.item,
        self.define.downTypeName.crafting,
        self.define.downTypeName.furnace,
        self.define.downTypeName.actor,
        self.define.downTypeName.status
      }
      local typeName = ""
      if tName[self.define.curDownType] then
        typeName = GetS(tName[self.define.curDownType])
      end
      data.typeName = typeName
    end
    if idx > PluginResMaxCount then
      data.isMore = true
    end
    GetInst("UIManager"):Open("MaterialLibItemTips")
    GetInst("UIManager"):GetCtrl("MaterialLibItemTips"):setTipsInfo(data, parent)
  end
end

function MaterialLibItemDetailCtrl:MaterialLibPluginGridTemplate_OnClick()
  local idx = this:GetClientID()
  self:showItemInfoTips(idx, this)
end

function MaterialLibItemDetailCtrl:MaterialLibPluginGridTemplate_OnMouseDown()
  local idx = this:GetClientID()
  self.view:UpdatePluginItemCheck(idx)
end

function MaterialLibItemDetailCtrl:MaterialLibPluginGridTemplate_OnMouseUp()
  local idx = this:GetClientID()
end

function MaterialLibItemDetailCtrl:MaterialLibPluginGridTemplate_OnMouseDownUpdate()
end

function MaterialLibItemDetailCtrl:MaterialLibPluginGridTemplate_OnClick_PC()
  local idx = this:GetClientID() + 1
end

function MaterialLibItemDetailCtrl:MaterialLibPluginGridTemplate_OnMouseDown_PC()
  local idx = this:GetClientID()
  self.view:UpdatePluginItemCheck(idx)
end

function MaterialLibItemDetailCtrl:MaterialLibPluginGridTemplate_OnMouseUp_PC()
end

function MaterialLibItemDetailCtrl:MaterialLibPluginGridTemplate_OnMouseEnter_PC()
  if getglobal("MaterialLibItemTips"):GetClientID() > 0 then
    return
  end
  local idx = this:GetClientID()
  self:showItemInfoTips(idx, this)
end

function MaterialLibItemDetailCtrl:MaterialLibPluginGridTemplate_OnMouseLeave_PC()
  if getglobal("MaterialLibItemTips"):GetClientID() > 0 then
    return
  end
  GetInst("UIManager"):Close("MaterialLibItemTips")
end

function MaterialLibItemDetailCtrl:ImportBtnClicked()
  local itemInfo = self.model:GetItemInfo()
  if itemInfo and itemInfo.list_detail and itemInfo.list_detail[1] and itemInfo.list_detail[1].uuid then
    GetInst("UIManager"):GetCtrl("MaterialLib"):ItemImportBtnClicked(itemInfo.list_detail[1].uuid)
  end
end
