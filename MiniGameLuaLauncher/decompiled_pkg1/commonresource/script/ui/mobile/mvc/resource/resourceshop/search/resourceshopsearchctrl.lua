local ResourceShopSearchCtrl = Class("ResourceShopSearchCtrl", ClassList.UIBaseCtrl)

function ResourceShopSearchCtrl:Create(param)
  return ClassList.ResourceShopSearchCtrl.new(param)
end

function ResourceShopSearchCtrl:Init(param)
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
  self.define.PlayerInfoCard_LifeTag = "ResourceShopSearchCtrl"
end

function ResourceShopSearchCtrl:Start()
end

function ResourceShopSearchCtrl:RegistEvtListener()
  self:UnRegistEvtListener()
  self.sanboxEvtListener = {}
  local infoCardMgr = GetInst("PlayerInfoCardMgr")
  local evtListenCfg = {
    {
      evtName = infoCardMgr:CreateSandboxEvent(infoCardMgr.def_coreEvt.FuncBtn_Click, self.define.PlayerInfoCard_LifeTag),
      funcName = "SandboxHandler_PlayerInfoCard_FuncBtnClick"
    }
  }
  for index, evtCfg in ipairs(evtListenCfg or {}) do
    if "table" == type(evtCfg) and evtCfg.evtName and "function" == type(self[evtCfg.funcName]) then
      local function evtCb(context)
        if self.view and not tolua.isnull(self.view.root) and self.view.root:IsShown() and context then
          local paramData = context:GetParamData()
          
          self[evtCfg.funcName](self, paramData)
        end
      end
      
      local listener = SandboxLua.eventDispatcher:SubscribeEvent(nil, evtCfg.evtName, evtCb)
      if listener then
        table.insert(self.sanboxEvtListener, {
          evtName = evtCfg.evtName,
          listener = listener
        })
      end
    end
  end
end

function ResourceShopSearchCtrl:UnRegistEvtListener()
  for index, value in ipairs(self.sanboxEvtListener or {}) do
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, value.evtName, value.listener)
  end
  local infoCardMgr = GetInst("PlayerInfoCardMgr")
  self.sanboxEvtListener = {}
  infoCardMgr:DestroySandboxEvent(infoCardMgr.def_coreEvt.FuncBtn_Click, self.define.PlayerInfoCard_LifeTag)
end

function ResourceShopSearchCtrl:SandboxHandler_PlayerInfoCard_FuncBtnClick(paramData)
  paramData = paramData or {}
  if paramData.btnType == GetInst("PlayerInfoCardMgr").def_funcBtn.PlayerCenter then
    self:Jump2PlayerCenter(paramData.uin)
  end
end

function ResourceShopSearchCtrl:Refresh()
  self:OpenHistoryFrame()
  self:RegistEvtListener()
end

function ResourceShopSearchCtrl:Reset()
  self:UnRegistEvtListener()
end

function ResourceShopSearchCtrl:OpenHistoryFrame()
  local historyList = GetInst("CommSearchToolbarCtrl"):GetSearchHistory()
  self.view:OpenHistoryFrame(historyList)
end

function ResourceShopSearchCtrl:DeleteHistoryBtnClick()
  local strType = MessageBoxEx(1, "", GetS(21822))
  if strType and strType == "ok" then
    GetInst("CommSearchToolbarCtrl"):CleanSearchHistory()
    local historyList = GetInst("CommSearchToolbarCtrl"):GetSearchHistory()
    self.view:UpdateHistoryList(historyList)
  end
end

function ResourceShopSearchCtrl:WorkSapceDetailOnClick()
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

function ResourceShopSearchCtrl:AuthorItemEnterBtnClick()
  local index = this:GetParentFrame():GetClientID()
  local profile = self.model:GetProfileByIndex(index)
  local uin = profile and profile.uin or 0
  self.data.curAuthorDetailFrameUin = uin
  self:OpenAuthorFrame(profile)
  self:UpdateFollowBtnState(uin)
  self:UpdateSelfDetailGoodsList(uin)
end

function ResourceShopSearchCtrl:OpenAuthorFrame(profile)
  self.view:OpenAuthorFrame(profile)
end

function ResourceShopSearchCtrl:UpdateSelfDetailGoodsList(uin)
  local valid_goodsIDList = {}
  if uin and 0 < uin then
    valid_goodsIDList = GetInst("ResourceService"):ReqGoodsDetailListByUin(uin)
  end
  self.model:SetCurAuthorGoodsIDList(valid_goodsIDList)
  local goodsIDList = self.view:DistinguishedFromType(valid_goodsIDList)
  self.model:SetCurAuthorGoodsListByType(goodsIDList[1], goodsIDList[2])
  self.view:UpdateSelfDetailGoodsList(valid_goodsIDList)
end

function ResourceShopSearchCtrl:AuchorFrameBackClick()
  self.view:CloseAuthorFrame()
end

function ResourceShopSearchCtrl:FollowBtnClick()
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

function ResourceShopSearchCtrl:UpdateFollowBtnState(uin, bHaveFollowed)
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

function ResourceShopSearchCtrl:ResultFrameBackClick()
  local historyList = GetInst("CommSearchToolbarCtrl"):GetSearchHistory()
  GetInst("CommSearchToolbarCtrl"):ClearContent()
  self.view:ClearEditBox()
  self.view:CloseResultFrame()
  self.view:OpenHistoryFrame(historyList)
end

function ResourceShopSearchCtrl:AuthorItemHeadOnClick()
  local index = this:GetParentFrame():GetClientID()
  local profile = self.model:GetProfileByIndex(index)
  local uin = profile and profile.uin or 0
  self:HeadObjClickLogic(uin, this)
end

function ResourceShopSearchCtrl:AuthorDetailFrameHeadOnClick()
  self:HeadObjClickLogic(self.data.curAuthorDetailFrameUin, this)
end

function ResourceShopSearchCtrl:HeadObjClickLogic(uin, node)
  if uin and 0 < uin and node then
    if not isAbroadEvn() and GetInst("mainDataMgr"):AB_PlayerInfoCard() then
      local infoCardMgr = GetInst("PlayerInfoCardMgr")
      infoCardMgr:ShowByParamOldUIObj({
        lifeTag = self.define.PlayerInfoCard_LifeTag,
        uin = uin,
        showMode = infoCardMgr.def_mode.Whole,
        funcBtns = {
          {
            type = infoCardMgr.def_funcBtn.PlayerCenter,
            hock = true
          },
          {
            type = infoCardMgr.def_funcBtn.AddFriend,
            hock = false
          },
          {
            type = infoCardMgr.def_funcBtn.PrivateChat,
            hock = false
          },
          {
            type = infoCardMgr.def_funcBtn.SendGift,
            hock = false
          }
        },
        showRoleLabel = true,
        fromPage = infoCardMgr.def_fromPage.ResourceShop,
        supportSelf = true
      }, node, infoCardMgr.def_direction.right, {x = 0, y = 0})
    else
      self:Jump2PlayerCenter(uin)
    end
  end
end

function ResourceShopSearchCtrl:Jump2PlayerCenter(uin)
  if 0 < uin then
    PEC_FromJumpFrameName = "ResourceShopSearch"
    GetInst("UIManager"):Hide("ResourceShopSearch")
    GetInst("UIManager"):Hide("ResourceShop")
    SearchPlayerByUin(uin)
  end
end

function ResourceShopSearchCtrl:GetItemParam(itemIndex)
  print("ResourceShopFirstPageCtrl:GetItemParam: itemIndex = ", itemIndex)
  local param = {}
  local id = 0
  itemIndex = itemIndex - 1
  if getglobal("ResourceShopSearchAuthorDetail"):IsShown() then
    id = self.model:GetGoodsIDByIndex(2, itemIndex)
  else
    id = self.model:GetGoodsIDByIndex(1, itemIndex)
  end
  param.id = id
  return param
end

function ResourceShopSearchCtrl:GetListItemBySkuId(skuid)
  local nPageType = 1
  if getglobal("ResourceShopSearchAuthorDetail"):IsShown() or self.define.saveSearchType == self.define.SearchType.author then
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

function ResourceShopSearchCtrl:OnSearchResultDisplay(nType, strContent, resultList)
  self.define.saveSearchType = nType
  self.model:SetSearchResult(nType, resultList)
  self.view:OpenResultFrame(nType, strContent, resultList)
end

function ResourceShopSearchCtrl:RefreshBtnOnClick()
  print("callback:ResourceShopSearchCtrl:ReflashBtnOnClick:")
  GetInst("CommSearchToolbarCtrl"):RefreshResult()
end

function ResourceShopSearchCtrl:DeleteItem(skuid)
  self.model:DeleteGoodsById(skuid)
  if getglobal("ResourceShopSearchAuthorDetail"):IsShown() then
    self.view:UpdateSelfDetailGoodsList(self.model:GetCurAuthorGoodsIDList())
  else
    self.view:UpdateGoodsList("", self.model:GetCurSearchGoodsIDResult())
  end
end

function ResourceShopSearchCtrl:Label_OnClicked()
  local id = this:GetClientID()
  local icon = getglobal(this:GetName() .. "Icon")
  local icon2 = getglobal(this:GetName() .. "Icon2")
  self.view:IsShowList(id, icon, icon2)
end

local CommSearchToolbarCtrl = Class("CommSearchToolbarCtrl")
local instance

function CommSearchToolbarCtrl:GetInst()
  if instance == nil then
    instance = ClassList.CommSearchToolbarCtrl.instance()
  end
  return instance
end

function CommSearchToolbarCtrl:Init()
  self.define = {}
  self.define.SearchType = {}
  self.define.SearchPageTabIndex = 3
  self.define.SearchType.author = 1
  self.define.SearchType.goodsId = 2
  self.maxHistoryNum = 20
  self.history_key = "ResourceShopSearchHistory"
  self.data = {}
  self.data.m_isOpen = false
  self.data.m_curItemIdx = 1
  self.data.m_curContent = ""
  self.data.curRootFrameName = ""
  self.data.lastClickTimestamp = 0
  self.searchTypeAutoJudge = false
  self.INT_MAX = 2047483647
end

function CommSearchToolbarCtrl:SetSearchTypeAutoJudge(value)
  self.searchTypeAutoJudge = value
end

function CommSearchToolbarCtrl:updateSearchBarEditHintText()
  local editHint = getglobal("ResourceShopSearchBarEditDefault")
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

function CommSearchToolbarCtrl:FrameClick()
  self.listFrame:Hide()
  self.data.m_isOpen = false
end

function CommSearchToolbarCtrl:TypeSelectOnClick()
  local DropBtnUI = "ResourceShopSearchBarTypeSelect"
  GetInst("CommDropDownListCtrl"):Open(DropBtnUI, self.data.m_curItemIdx)
end

function CommSearchToolbarCtrl:DropListItemOnClick(index)
  local id = index
  self.data.m_curItemIdx = id
  self:updateSearchBarEditHintText()
end

function CommSearchToolbarCtrl:SearchBtnOnClick(content, nSearchType)
  local editbox = getglobal("ResourceShopSearchBarEdit")
  standReportEvent("35", "MINI_RESOURCESHOP_MAIN_1", "Search1", "click")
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
      getglobal("ResourceShopSearchBarTypeSelectName"):SetText(textList[self.data.m_curItemIdx])
    end
  end
  local nType = self.data.m_curItemIdx
  self.data.m_curContent = content
  if nil == content or "" == content then
    ShowGameTips(GetS(21739), 3)
    return
  end
  if not isPureNumber(content) and DefMgr:checkFilterString(content) then
    ShowGameTipsWithoutFilter(GetS(9200101), 3)
    editbox:Clear()
    return
  end
  if false == self:CanSearchOrRefreshBtnClick() then
    print("\230\133\162\231\130\185\229\132\191\231\130\185\229\135\187!")
    return
  end
  GetInst("UIManager"):GetCtrl("ResourceShop"):TabBtnClicked(self.define.SearchPageTabIndex)
  if content and "" ~= content then
    self:AddRecoed2History(nType, content)
    self:HandleSearch(nType, content)
  end
end

function CommSearchToolbarCtrl:RefreshBtnOnClick()
  if false == self:CanSearchOrRefreshBtnClick() then
    print("\230\133\162\231\130\185\229\132\191\231\130\185\229\135\187!")
    return
  end
  GetInst("UIManager"):GetCtrl("ResourceShop"):RefreshBtnOnClick()
end

function CommSearchToolbarCtrl:HistoryItemClick()
  local id = this:GetClientID()
  local historyList = self:GetSearchHistory()
  local record = historyList[id]
  self:HandleSearch(record.nType, record.strContent)
end

function CommSearchToolbarCtrl:HandleSearch(nType, content)
  local resultList = {}
  if nType == self.define.SearchType.author then
    resultList = self:HandleSearchAuthor(content)
  elseif nType == self.define.SearchType.goodsId then
    resultList = self:HandleSearchGoodsId(content)
  end
  GetInst("UIManager"):GetCtrl("ResourceShopSearch"):OnSearchResultDisplay(nType, content, resultList)
end

function CommSearchToolbarCtrl:RefreshResult()
  if self.data.m_curContent and "" ~= self.data.m_curContent then
    self:HandleSearch(self.data.m_curItemIdx, self.data.m_curContent)
  end
end

function CommSearchToolbarCtrl:ClearContent()
  self.data.m_curContent = ""
end

function CommSearchToolbarCtrl:HandleSearchAuthor(content)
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

function CommSearchToolbarCtrl:HandleSearchGoodsId(content)
  print("HandleSearchGoodsId:")
  local resultList = {}
  local resultList = GetInst("ResourceService"):ReqSearchGoodsList(content)
  print("HandleSearchGoodsId:end:")
  return resultList
end

function CommSearchToolbarCtrl:HandleSearchGoodsName(content)
  local resultList = GetInst("ResourceService"):ReqSearchGoodsByName(content)
  return resultList
end

function CommSearchToolbarCtrl:AddRecoed2History(nType, strContent)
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

function CommSearchToolbarCtrl:CleanSearchHistory()
  local key = self.history_key
  cache = {}
  setkv(key, cache)
end

function CommSearchToolbarCtrl:GetSearchHistory()
  local key = self.history_key
  local cache = getkv(key) or {}
  return cache
end

function CommSearchToolbarCtrl:CanSearchOrRefreshBtnClick()
  local curTime = os.time()
  if curTime - self.data.lastClickTimestamp > 1 then
    self.data.lastClickTimestamp = curTime
    return true
  end
  return false
end
