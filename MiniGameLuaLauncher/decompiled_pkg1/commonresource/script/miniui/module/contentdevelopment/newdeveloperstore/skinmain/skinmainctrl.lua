local SkinMainCtrl = Class("SkinMainCtrl", ClassList.UIBaseCtrl)

function SkinMainCtrl:Create(param)
  return ClassList.SkinMainCtrl.new(param)
end

function SkinMainCtrl:Init(param)
  self.super:Init(param)
  self.define.STORE_TYPE = {
    EDIT = 1,
    PLAY = 2,
    STASH = 3
  }
  self.define.PRODUCT_STORE_STATE = {
    UP_LOAD = 1,
    DOWN_LOAD = 2,
    CENSOR = 3,
    PASS = 4,
    UNPASS = 5,
    HIDDEN = 6,
    PRECENSOR = 7
  }
  self.define.SALE_TYPE = GetInst("NewDeveloperStoreSkinDataHelper").define.SALE_TYPE
  self.define.SALE_STRING = GetInst("NewDeveloperStoreSkinDataHelper").define.SALE_STRING
  self.define.CENSOR_STATE = GetInst("NewDeveloperStoreSkinDataHelper").define.CENSOR_STATE
  self.define.VIEW_STATE = GetInst("NewDeveloperStoreSkinDataHelper").define.VIEW_STATE
  self.define.SWAP_STATE = {
    NONE = 0,
    CUR_CLICK_SWAP = 1,
    CAN_BE_SWAP = 2,
    NO_SELECT = 3
  }
  self.define.STORE_SHOW_TYPE = {
    LIST = 0,
    EMPTY_EDIT = 1,
    EMPTY_PLAY = 2
  }
  self.define.STASH_LIST_TYPE = {FULL_SCREEN = 0, HAS_TAB_MENU = 1}
  self.define.LIST_ITEM_BUTTON_STATE = {
    BUY = 0,
    USE = 1,
    USING = 2
  }
  self.storeMode = param.storeMode or self.define.STORE_TYPE.PLAY
end

function SkinMainCtrl:Start()
  self.super:Start()
  self.view:InitView()
  g_LuaEvent:addEvent(ET.HTTP_GET_SKIN_PRODUCT_CFG_RESP, handler(self, self.OnGetSkinProductCfgResp))
  g_LuaEvent:addEvent(ET.DEVELOPER_STORE_SKIN_PROP_LIST_CHANGE, handler(self, self.OnSkinProductsChange))
  g_LuaEvent:addEvent(ET.DEVELOPER_STORE_REFRESH_SKIN_LIST, handler(self, self.OnRefreshSkinList))
  g_LuaEvent:addEvent(ET.DEVELOPER_STORE_SKIN_SORT_LIST, handler(self, self.OnSkinItemSortClick))
  SandboxLua.eventDispatcher:CreateEvent(nil, "ModelDownloadFinish")
  self.modelHandler = SandboxLua.eventDispatcher:SubscribeEvent(nil, "ModelDownloadFinish", function(context)
    local param = context:GetParamData()
    local modelfile = param.modelfile
    local modeltype = param.modeltype
    self:OnRefreshSkinList()
  end)
end

function SkinMainCtrl:Refresh()
  self.super:Refresh()
  local param = self.model:GetIncomingParam()
  self.view:RefreshView(param)
  if param and param.bNoRefresh then
    self:OnRefreshSkinList()
    SandboxLua.eventDispatcher:Emit(nil, "DEV_NUMRESH", MNSandbox.SandboxContext():SetData_Number("fromtype", 3))
  else
    GetInst("NewDeveloperStoreSkinDataHelper"):ReqGetSkinProductCfg()
  end
end

function SkinMainCtrl:Reset()
  self.super:Reset()
end

function SkinMainCtrl:Remove()
  self.super:Reset()
  g_LuaEvent:removeEvent(ET.HTTP_GET_SKIN_PRODUCT_CFG_RESP)
  g_LuaEvent:removeEvent(ET.DEVELOPER_STORE_SKIN_PROP_LIST_CHANGE)
  g_LuaEvent:removeEvent(ET.DEVELOPER_STORE_REFRESH_SKIN_LIST)
  g_LuaEvent:removeEvent(ET.DEVELOPER_STORE_SKIN_SORT_LIST)
  SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "ModelDownloadFinish", self.modelHandler)
end

function SkinMainCtrl:ListViewClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local listview = self.view.widgets.listview_props
  local idx = listview:getChildIndex(item)
  local readIndex = listview:childIndexToItemIndex(idx) + 1
  local itemData = GetInst("NewDeveloperStoreSkinDataHelper"):GetSkinProductByIdx(readIndex)
  if not itemData then
    return
  end
  if not GetInst("NewDeveloperStoreSkinUIHelper"):IsSkinResExist(itemData) then
    ShowGameTipsWithoutFilter(GetS(23005))
    return
  end
  GetInst("NewDeveloperStoreSkinDataHelper"):SetCurClickItem(itemData)
  if IsDeveloperStoreModeEdit() then
    if GetInst("NewDeveloperStoreSkinDataHelper"):GetItemCensorState(itemData) == self.define.CENSOR_STATE.CENSOR then
      ShowGameTipsWithoutFilter(GetS(23233))
      return
    end
    GetInst("NewDeveloperStoreSkinUIHelper"):OpenSkinItemSetFrame(itemData.modelInfo, itemData)
  else
    if GetInst("NewDeveloperStoreSkinDataHelper"):GetItemCensorState(itemData) == self.define.CENSOR_STATE.UNPASS then
      ShowGameTipsWithoutFilter(GetS(23236))
      return
    end
    GetInst("NewDeveloperStoreSkinUIHelper"):OpenSkinItemDetailFrame(itemData)
  end
  if IsDeveloperStoreModePlay() then
    standReportEvent("6001", "PROP_AVATAT", "StoreCard", "click", {
      cid = GetMapIdAndUin() or 0,
      slot = readIndex,
      standby1 = itemData.product_id
    })
  elseif IsDeveloperStoreModeStash() then
    standReportEvent("6001", "PROP_WAREHOUSE", "StoreCard", "click", {
      cid = GetMapIdAndUin() or 0,
      slot = readIndex,
      standby1 = itemData.product_id
    })
  end
end

function SkinMainCtrl:ListViewItemRenderer(comp, idx, obj)
  local luaIdx = idx + 1
  local itemData = GetInst("NewDeveloperStoreSkinDataHelper"):GetSkinProductByIdx(luaIdx)
  if not itemData then
    return
  end
  self.view:OnSkinPropItemRenderer(obj, luaIdx, itemData)
end

function SkinMainCtrl:FGUIHandleEvent(eventName)
end

function SkinMainCtrl:AddButtonClick()
  GetInst("NewDeveloperStoreSkinUIHelper"):OpenLibModelSelector()
  standReportEvent("6002", "PROP_AVATAT", "AvatarAdd", "click", {
    cid = GetMapIdAndUin() or 0
  })
end

function SkinMainCtrl:OnGetSkinProductCfgResp(param)
  local num = GetInst("NewDeveloperStoreSkinDataHelper"):GetSkinProductNum()
  self.view:RefreshPropList(num)
  if IsDeveloperStoreModeEdit() then
    SetDeveloperStoreSkinSortBtnVisible(1 < num)
  else
    local uin = AccountManager:getUin()
    local isHost = CurWorld and not CurWorld:isRemoteMode()
    if isHost then
      GetInst("NewDeveloperStoreSkinUIHelper"):RefreshUsingSkin(uin)
    else
      SandboxLuaMsg.sendToHost("PB_USE_SKIN_CH", {uin = uin})
    end
  end
  SandboxLua.eventDispatcher:Emit(nil, "DEV_NUMRESH", MNSandbox.SandboxContext():SetData_Number("fromtype", 3))
end

function SkinMainCtrl:OnSkinProductsChange(param)
  if IsDeveloperStoreModeEdit() then
    DeveloperStoreDealSubmintButtonShow()
    local num = GetInst("NewDeveloperStoreSkinDataHelper"):GetSkinProductNum()
    SetDeveloperStoreSkinSortBtnVisible(1 < num)
  end
  self:OnRefreshSkinList()
end

function SkinMainCtrl:OnRefreshSkinList()
  local num = GetInst("NewDeveloperStoreSkinDataHelper"):GetSkinProductNum()
  self.view:RefreshPropList(num)
end

function SkinMainCtrl:TabStashSkinClick(param)
end

function SkinMainCtrl:TabStashItemClick(param)
  self.view.widgets.tab_item:setSelected(false)
  DeveloperStoreSetStashTabVisible(true)
  DeveloperStoreSetStashTabItemSelected()
  GetInst("NewDeveloperStoreInterface"):HideCurrentFrom()
  standReportEvent("6001", "PROP_WAREHOUSE", "WaresTag", "click", {
    cid = GetMapIdAndUin() or 0
  })
  standReportEvent("6001", "PROP_WAREHOUSE", "WaresTag", "view", {
    cid = GetMapIdAndUin() or 0
  })
end

function SkinMainCtrl:OnSkinItemSortClick()
  self.view:SwitchSortState()
end
