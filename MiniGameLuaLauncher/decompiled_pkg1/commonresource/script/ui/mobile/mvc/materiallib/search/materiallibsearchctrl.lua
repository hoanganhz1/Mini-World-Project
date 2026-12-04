local MaterialLibSearchCtrl = Class("MaterialLibSearchCtrl", ClassList.UIBaseCtrl)

function MaterialLibSearchCtrl:Create(param)
  return ClassList.MaterialLibSearchCtrl.new(param)
end

function MaterialLibSearchCtrl:Init(param)
  self.define.SearchType = {}
  self.define.SearchType.author = 1
  self.define.SearchType.goodsId = 2
  self.define.maxHistoryNum = 20
  self.define.maxAuthorItemNum = 50
  self.define.maxGoodsItemNum = 20
  self.define.maxSelfGoodsNum = 50
  self.data = {}
  self.data.curAuthorDetailFrameUin = 0
  self.define.saveSearchType = 0
end

function MaterialLibSearchCtrl:Start()
  local function callbackItemClick(index)
    GetInst("MaterialLibCommSearchToolbarCtrl"):DropListItemOnClick(index)
  end
  
  local param = {
    callbackItemClick = callbackItemClick,
    DropBtnUI = "MaterialLibSearchSearchBarTypeSelect",
    list = {
      GetS(16234),
      GetS(16404)
    }
  }
  GetInst("CommDropDownListCtrl"):Register(param)
end

function MaterialLibSearchCtrl:Refresh()
  self:OpenHistoryFrame()
  GetInst("MaterialLibCommSearchToolbarCtrl").define.SearchPageIsOpen = true
  local ctrl = GetInst("UIManager"):GetCtrl("MaterialLib")
  if ctrl then
    GetInst("MaterialLibCommSearchToolbarCtrl").define.LastPageTabIndex = ctrl.model:GetTabIndex()
  end
end

function MaterialLibSearchCtrl:OpenHistoryFrame()
  local historyList = GetInst("MaterialLibCommSearchToolbarCtrl"):GetSearchHistory()
  self.view:OpenHistoryFrame(historyList)
end

function MaterialLibSearchCtrl:DeleteHistoryBtnClick()
  local strType = MessageBoxEx(1, "", GetS(21822))
  if strType and strType == "ok" then
    GetInst("MaterialLibCommSearchToolbarCtrl"):CleanSearchHistory()
    local historyList = GetInst("MaterialLibCommSearchToolbarCtrl"):GetSearchHistory()
    self.view:UpdateHistoryList(historyList)
  end
end

function MaterialLibSearchCtrl:WorkSapceDetailOnClick()
  local index = this:GetParentFrame():GetClientID()
  local profile = self.model:GetProfileByIndex(index)
  local uin = profile and profile.uin or 0
  local infos = self.model:GetWorkSpaceInfos()
  if infos and infos[uin] and infos[uin].workSpaceId then
    GetInst("WorkSpaceInterface"):ShowWorkSpace(1, infos[uin].workSpaceId)
  else
    ShowGameTips("\230\156\170\232\142\183\229\143\150\229\183\165\228\189\156\229\174\164id")
  end
end

function MaterialLibSearchCtrl:AuthorItemEnterBtnClick()
  local index = this:GetParentFrame():GetClientID()
  local profile = self.model:GetProfileByIndex(index)
  local uin = profile and profile.uin or 0
  local exData = {uid = uin}
  standReportEvent("5", "MINI_CREATIONCENTER_SEARCHRESULT_1", "CreatorCard", "click", exData)
  self.data.curAuthorDetailFrameUin = uin
  self:OpenAuthorFrame(profile)
  self:UpdateFollowBtnState(uin)
  self:UpdateSelfDetailGoodsList(uin)
end

function MaterialLibSearchCtrl:OpenAuthorFrame(profile)
  self.view:OpenAuthorFrame(profile)
end

function MaterialLibSearchCtrl:UpdateSelfDetailGoodsList(uin)
  local valid_goodsIDList = {}
  if uin and 0 < uin then
    valid_goodsIDList = GetInst("ResourceService"):ReqGoodsDetailListByUin(uin)
  end
  self.model:SetCurAuthorGoodsIDList(valid_goodsIDList)
  local goodsIDList = self.view:DistinguishedFromType(valid_goodsIDList)
  self.model:SetCurAuthorGoodsListByType(goodsIDList[1], goodsIDList[2])
  self.view:UpdateSelfDetailGoodsList(valid_goodsIDList)
  local exData = {
    uid = uin,
    standby2 = #valid_goodsIDList == 0 and 0 or 1
  }
  standReportEvent("5", "MINI_CREATIONCENTER_SEARCHRESULT_1", "CreatorDetails", "view", exData)
end

function MaterialLibSearchCtrl:AuchorFrameBackClick()
  self.view:CloseAuthorFrame()
end

function MaterialLibSearchCtrl:FollowBtnClick()
  if GetInst("CommUIInterfaceCtrl"):CanButtonBeClicked(1) then
    local profile = self.model:GetCurOpendDetailProfile()
    local uin = profile and profile.uin or 0
    local bCanFollow = CanFollowPlayer(uin)
    local bHaveFollowed = false
    if bCanFollow then
      ReqFollowPlayer(uin, true)
      bHaveFollowed = true
    else
      ReqFollowPlayer(uin, false)
      bHaveFollowed = false
    end
    self:UpdateFollowBtnState(uin, bHaveFollowed)
  end
end

function MaterialLibSearchCtrl:UpdateFollowBtnState(uin, bHaveFollowed)
  local bCanFollow = true
  local friendData = GetFriendDataByUin(uin)
  if friendData then
    bCanFollow = false
  else
    bCanFollow = true
  end
  if uin == AccountManager:getUin() then
    bCanFollow = false
  end
  if nil == bHaveFollowed then
    local playerData = GetFlowingPlayerData(uin)
    if playerData then
      bHaveFollowed = true
    else
      bHaveFollowed = false
    end
  end
  self.view:UpdateFollowBtnState(bCanFollow, bHaveFollowed)
end

function MaterialLibSearchCtrl:ResultFrameBackClick()
  local historyList = GetInst("MaterialLibCommSearchToolbarCtrl"):GetSearchHistory()
  GetInst("MaterialLibCommSearchToolbarCtrl"):ClearContent()
  self.view:ClearEditBox()
  self.view:CloseResultFrame()
  self.view:OpenHistoryFrame(historyList)
end

function MaterialLibSearchCtrl:AuthorItemHeadOnClick()
  local index = this:GetParentFrame():GetClientID()
  local profile = self.model:GetProfileByIndex(index)
  local uin = profile and profile.uin or 0
  self:Jump2PlayerCenter(uin)
end

function MaterialLibSearchCtrl:AuthorDetailFrameHeadOnClick()
  self:Jump2PlayerCenter(self.data.curAuthorDetailFrameUin)
end

function MaterialLibSearchCtrl:Jump2PlayerCenter(uin)
  if 0 < uin then
    SearchPlayerByUin(uin)
  end
end

function MaterialLibSearchCtrl:GetItemParam(itemIndex)
  print("MaterialLibFirstPageCtrl:GetItemParam: itemIndex = ", itemIndex)
  local param = {}
  local id = 0
  itemIndex = itemIndex - 1
  if getglobal("MaterialLibSearchAuthorDetail"):IsShown() then
    id = self.model:GetGoodsIDByIndex(2, itemIndex)
  else
    id = self.model:GetGoodsIDByIndex(1, itemIndex)
  end
  param.id = id
  return param
end

function MaterialLibSearchCtrl:GetListItemBySkuId(skuid)
  local nPageType = 1
  if getglobal("MaterialLibSearchAuthorDetail"):IsShown() or self.define.saveSearchType == self.define.SearchType.author then
    nPageType = 2
  else
    nPageType = 1
  end
  local skuInfoCache = GetInst("ResourceService"):GetData("shop", "skuInfoCache")
  local itemInfo = skuInfoCache[skuid] or {}
  local index = self.model:GetIndexByGoodsID(nPageType, skuid, itemInfo.type)
  if 0 < index then
    return self.view:GetItemByIndex(nPageType, index, itemInfo.type)
  end
  return nil
end

function MaterialLibSearchCtrl:OnSearchResultDisplay(nType, strContent, resultList)
  self.define.saveSearchType = nType
  self.model:SetSearchResult(nType, resultList)
  self.view:OpenResultFrame(nType, strContent, resultList)
  local exData = {
    standby1 = nType == 1 and 2 or 1,
    standby2 = #resultList == 0 and 0 or 1
  }
  standReportEvent("5", "MINI_CREATIONCENTER_SEARCHRESULT_1", "-", "view", exData)
end

function MaterialLibSearchCtrl:RefreshBtnOnClick()
  print("callback:MaterialLibSearchCtrl:ReflashBtnOnClick:")
  GetInst("MaterialLibCommSearchToolbarCtrl"):RefreshResult()
end

function MaterialLibSearchCtrl:DeleteItem(skuid)
  self.model:DeleteGoodsById(skuid)
  if getglobal("MaterialLibSearchAuthorDetail"):IsShown() then
    self.view:UpdateSelfDetailGoodsList(self.model:GetCurAuthorGoodsIDList())
  else
    self.view:UpdateGoodsList("", self.model:GetCurSearchGoodsIDResult())
  end
end

function MaterialLibSearchCtrl:Label_OnClicked()
  local id = this:GetClientID()
  local icon = getglobal(this:GetName() .. "Icon")
  local icon2 = getglobal(this:GetName() .. "Icon2")
  self.view:IsShowList(id, icon, icon2)
end

local MaterialLibCommSearchToolbarCtrl = Class("MaterialLibCommSearchToolbarCtrl")
local instance

function MaterialLibCommSearchToolbarCtrl:GetInst()
  if instance == nil then
    instance = ClassList.MaterialLibCommSearchToolbarCtrl.instance()
  end
  return instance
end

function MaterialLibCommSearchToolbarCtrl:Init()
  self.define = {}
  self.define.SearchType = {}
  self.define.SearchPageTabIndex = 6
  self.define.SearchType.author = 1
  self.define.SearchType.goodsId = 2
  self.define.LastPageTabIndex = 1
  self.define.SearchPageIsOpen = false
  self.maxHistoryNum = 20
  self.history_key = "MaterialLibSearchHistory"
  self.data = {}
  self.data.m_isOpen = false
  self.data.m_curItemIdx = 1
  self.data.m_curContent = ""
  self.data.curRootFrameName = ""
  self.data.lastClickTimestamp = 0
  self.searchTypeAutoJudge = false
  self.INT_MAX = 2047483647
end

function MaterialLibCommSearchToolbarCtrl:SetSearchTypeAutoJudge(value)
  self.searchTypeAutoJudge = value
end

function MaterialLibCommSearchToolbarCtrl:updateSearchBarEditHintText()
  local editHint = getglobal("MaterialLibSearchBarEditDefault")
  if self.define.SearchPageIsOpen then
    editHint = getglobal("MaterialLibSearchSearchBarEditDefault")
  end
  if self.searchTypeAutoJudge then
    editHint:SetText(GetS(16212))
    return
  end
  local hintText = {
    GetS(16405),
    GetS(16406)
  }
  editHint:SetText(hintText[self.data.m_curItemIdx])
end

function MaterialLibCommSearchToolbarCtrl:FrameClick()
  self.listFrame:Hide()
  self.data.m_isOpen = false
end

function MaterialLibCommSearchToolbarCtrl:TypeSelectOnClick()
  local DropBtnUI = "MaterialLibSearchBarTypeSelect"
  if self.define.SearchPageIsOpen then
    DropBtnUI = "MaterialLibSearchSearchBarTypeSelect"
  end
  GetInst("CommDropDownListCtrl"):Open(DropBtnUI, self.data.m_curItemIdx)
end

function MaterialLibCommSearchToolbarCtrl:DropListItemOnClick(index)
  local id = index
  self.data.m_curItemIdx = id
  self:updateSearchBarEditHintText()
end

function MaterialLibCommSearchToolbarCtrl:SearchCloseBtnClick()
  self.define.SearchPageIsOpen = false
  GetInst("UIManager"):GetCtrl("MaterialLib"):TabBtnClicked(self.define.LastPageTabIndex)
end

function MaterialLibCommSearchToolbarCtrl:SearchBtnOnClick(content, nSearchType)
  local editbox = getglobal("MaterialLibSearchBarEdit")
  if self.define.SearchPageIsOpen then
    editbox = getglobal("MaterialLibSearchSearchBarEdit")
  end
  if self.searchTypeAutoJudge and content == nil and nSearchType == nil then
    content = editbox:GetText()
    local spos, epos, uin = string.find(content, "(%d+)")
    uin = spos == 1 and epos == #content and tonumber(uin) or 0
    if 1000 <= uin and uin <= self.INT_MAX then
      self.data.m_curItemIdx = 1
    else
      self.data.m_curItemIdx = 2
    end
  else
    content = content or editbox:GetText()
    if nSearchType then
      self.data.m_curItemIdx = nSearchType
      local textList = {
        GetS(16234),
        GetS(16404)
      }
      getglobal("MaterialLibSearchBarTypeSelectName"):SetText(textList[self.data.m_curItemIdx])
    end
  end
  local nType = self.data.m_curItemIdx
  self.data.m_curContent = content
  if nil == content or "" == content then
    ShowGameTips(GetS(21739), 3)
    return
  end
  if CheckFilterString(content) then
    return
  end
  if false == self:CanSearchOrRefreshBtnClick() then
    print("\230\133\162\231\130\185\229\132\191\231\130\185\229\135\187!")
    return
  end
  local exData = {
    standby1 = nType == 1 and 2 or 1
  }
  standReportEvent("5", "MINI_CREATIONCENTER_SEARCHRESULT_1", "Search", "click", exData)
  if not self.define.SearchPageIsOpen then
    self.define.LastPageTabIndex = GetInst("UIManager"):GetCtrl("MaterialLib").model:GetTabIndex()
    GetInst("UIManager"):GetCtrl("MaterialLib"):TabBtnClicked(self.define.SearchPageTabIndex)
    self.define.SearchPageIsOpen = true
    getglobal("MaterialLibSearchSearchBarEdit"):SetText(content)
    local textList = {
      GetS(16234),
      GetS(16404)
    }
    getglobal("MaterialLibSearchSearchBarTypeSelectName"):SetText(textList[nType])
  end
  if content and "" ~= content then
    self:AddRecoed2History(nType, content)
    self:HandleSearch(nType, content)
  end
end

function MaterialLibCommSearchToolbarCtrl:RefreshBtnOnClick()
  if false == self:CanSearchOrRefreshBtnClick() then
    print("\230\133\162\231\130\185\229\132\191\231\130\185\229\135\187!")
    return
  end
  GetInst("UIManager"):GetCtrl("MaterialLib"):RefreshBtnOnClick()
end

function MaterialLibCommSearchToolbarCtrl:HistoryItemClick()
  local id = this:GetClientID()
  local historyList = self:GetSearchHistory()
  local record = historyList[id]
  self:HandleSearch(record.nType, record.strContent)
end

function MaterialLibCommSearchToolbarCtrl:HandleSearch(nType, content)
  local resultList = {}
  if nType == self.define.SearchType.author then
    resultList = self:HandleSearchAuthor(content)
  elseif nType == self.define.SearchType.goodsId then
    resultList = self:HandleSearchGoodsId(content)
  end
  GetInst("UIManager"):GetCtrl("MaterialLibSearch"):OnSearchResultDisplay(nType, content, resultList)
end

function MaterialLibCommSearchToolbarCtrl:RefreshResult()
  if self.data.m_curContent and "" ~= self.data.m_curContent then
    self:HandleSearch(self.data.m_curItemIdx, self.data.m_curContent)
  end
end

function MaterialLibCommSearchToolbarCtrl:ClearContent()
  self.data.m_curContent = ""
end

function MaterialLibCommSearchToolbarCtrl:HandleSearchAuthor(content)
  local ret = GetInst("ResourceService"):ReqSearchAuthorList(content)
  local resultList = {}
  if ret and ret.ret == 0 then
    local data = ret.msg.data
    if 0 < #data then
      local uin_list = {}
      for i = 1, #data do
        if data[i].id then
          table.insert(uin_list, data[i].id)
        end
      end
      local str_uin_list = table.concat(uin_list, "-")
      local ret = GetInst("ResourceService"):ReqAuthorProfileBatch(str_uin_list)
      if ret and 0 < #ret then
        resultList = ret
        local isunregister = false
        for i = #resultList, 1, -1 do
          if resultList[i].profile and resultList[i].profile.unregister_time and 0 < resultList[i].profile.unregister_time then
            isunregister = true
            table.remove(resultList, i)
          end
        end
        if 0 < #resultList then
          local str_uin_list2 = table.concat(uin_list, ",")
          local ret = GetInst("ResourceService"):ReqAuthorBriefBatch(str_uin_list2)
          if ret and ret.ret == 0 then
            local goods_num_list = ret.data
            for i = 1, #resultList do
              local uin = resultList[i].uin
              resultList[i].profile.goods_num = goods_num_list[uin] and goods_num_list[uin].num or 0
            end
          end
        end
        if isunregister then
          ShowGameTips(GetS(9218), 3)
        end
      end
    end
  end
  return resultList
end

function MaterialLibCommSearchToolbarCtrl:HandleSearchGoodsId(content)
  print("HandleSearchGoodsId:")
  local resultList = {}
  local resultList = GetInst("ResourceService"):ReqSearchGoodsList(content)
  print("HandleSearchGoodsId:end:")
  return resultList
end

function MaterialLibCommSearchToolbarCtrl:HandleSearchGoodsName(content)
  local resultList = GetInst("ResourceService"):ReqSearchGoodsByName(content)
  return resultList
end

function MaterialLibCommSearchToolbarCtrl:AddRecoed2History(nType, strContent)
  if nType and strContent then
    local key = self.history_key
    local cache = getkv(key) or {}
    if cache and 0 < #cache then
      for i = 1, #cache do
        if nType == cache[i].nType and strContent == cache[i].strContent then
          print("\229\183\178\231\187\143\230\156\137\232\191\153\230\157\161\232\174\176\229\189\149:")
          return
        end
      end
    end
    local record = {}
    record.nType = nType
    record.strContent = strContent
    table.insert(cache, 1, record)
    if #cache > self.maxHistoryNum then
      local pos = #cache or 0
      table.remove(cache, pos)
    end
    setkv(key, cache)
  end
end

function MaterialLibCommSearchToolbarCtrl:CleanSearchHistory()
  local key = self.history_key
  cache = {}
  setkv(key, cache)
end

function MaterialLibCommSearchToolbarCtrl:GetSearchHistory()
  local key = self.history_key
  local cache = getkv(key) or {}
  return cache
end

function MaterialLibCommSearchToolbarCtrl:CanSearchOrRefreshBtnClick()
  local curTime = os.time()
  if curTime - self.data.lastClickTimestamp > 1 then
    self.data.lastClickTimestamp = curTime
    return true
  end
  return false
end
